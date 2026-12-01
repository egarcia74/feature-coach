#Requires -Version 7.4
<#
.SYNOPSIS
    Feature Coach ledger: a small JSON store of Claude Code feature recommendations.

.DESCRIPTION
    Each row is one recommendation, identified by a fingerprint (a slug). The ledger
    remembers what has been suggested, adopted, dismissed or snoozed, so the same
    recommendation is never raised twice.

    On success a command prints exactly one JSON document to stdout ('rules' prints the
    rules text instead). On bad input it throws: nothing is written to stdout or to the
    ledger, and the exit code is non-zero.

    Commands:
      rules       Print the rules every Feature Coach skill follows.
      add         Record a sighting. Creates the row, or counts a repeat.
      edit        Correct the wording or feature area of a row.
      set-status  Record the user's decision: open, adopted, dismissed or snoozed.
      set-docs    Record the official docs page behind a row; optionally revise or flag it.
      list        Show rows (optionally one status) with counts per status.
      remove      Delete an open row.
      path        Show where the ledger lives.

    The ledger is private to the user and stays on their machine. Rows describe
    patterns; they never hold session content. As a backstop, text is limited to 400
    characters and rejected when it is unmistakably a credential.

    The ledger is replaced in one step on every write, so it is always a complete old
    or new version. No backup copy is kept: one would hold text the user had removed.

    Environment:
      FEATURE_COACH_HOME   Folder for the ledger. Default: ~/.claude/feature-coach.
      FEATURE_COACH_TODAY  Overrides today's date (yyyy-MM-dd). For tests.

.EXAMPLE
    pwsh -NoProfile -File ledger.ps1 add -Fingerprint lint-errors-found-late -Feature hooks `
        -Title 'Lint files as they are saved' `
        -Pattern 'Lint errors were found late, at commit time' `
        -Recommendation 'Add a PostToolUse hook that runs the linter on edited files'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('rules', 'add', 'edit', 'set-status', 'set-docs', 'list', 'remove', 'path')]
    [string]$Command,

    [string]$Fingerprint,
    [string]$Title,
    [string]$Pattern,
    [string]$Recommendation,

    [ValidateSet('skills', 'hooks', 'permissions', 'claude-md', 'scheduled-tasks', 'subagents', 'plugins', 'mcp', 'headless', 'other')]
    [string]$Feature,

    [ValidateSet('insights', 'manual')]
    [string]$Source,

    [string]$DocsUrl,
    [string]$Note,
    # One line on why a row deserves another look. Shown by review, and cleared by the
    # user's next decision other than reopening the row.
    [string]$Flag,

    [ValidateSet('open', 'adopted', 'dismissed', 'snoozed')]
    [string]$Status,
    # Snooze until this date (yyyy-MM-dd), or for this many days from today.
    [string]$Until,
    # Text, not a number, so that 1.5 is refused instead of being rounded.
    [string]$Days
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$SchemaVersion = 1
$MaxFieldLength = 400
$MaxFingerprintLength = 60
$MaxSnoozeDays = 3650
$LockTimeoutSeconds = 15
$Statuses = @('open', 'adopted', 'dismissed', 'snoozed')
$TextFields = @('Title', 'Pattern', 'Recommendation', 'Note', 'Flag')

# Which options each command takes. Anything else is refused, never silently ignored.
$CommandOptions = @{
    'rules'      = @()
    'path'       = @()
    'list'       = @('Status')
    'add'        = @('Fingerprint', 'Title', 'Pattern', 'Recommendation', 'Feature', 'Source')
    'edit'       = @('Fingerprint', 'Title', 'Pattern', 'Recommendation', 'Feature', 'Note')
    'set-status' = @('Fingerprint', 'Status', 'Until', 'Days', 'Note')
    'set-docs'   = @('Fingerprint', 'DocsUrl', 'Recommendation', 'Flag')
    'remove'     = @('Fingerprint')
}

# A backstop for unmistakable credentials, not a guarantee. It favours not rejecting
# ordinary prose over catching every secret. Each pattern is matched case-sensitively
# unless it opts out with (?i).
$SecretPatterns = @(
    # name=value, where the value mixes letters and digits: password=Hunter2abc, DB_PASS=...,
    # X_PAT=..., MYSQL_PWD=...
    # Not names that only describe a secret: tokenizer=, secretName=, token_limit=. The
    # describing word must end the name and follow the keyword or an underscore, so
    # token_account= is still caught. So is secretFileName=: that is a known limit.
    # A name ending in _pat, _pass or _pwd is matched only in that exact form. Known
    # limits for _pwd, each pinned by a test:
    # - Missed: no underscore (dbPwd=, SAPWD=), _PW=, a suffix (my_pwd_old=), a hyphen
    #   with white space round the equals sign (db-pwd = ...), the name: "value" form,
    #   and a value that is all letters, all digits or under eight characters.
    # - Refused though harmless: a folder or a placeholder that mixes letters and
    #   digits, as in OLD_PWD=/repo/app2 and MYSQL_PWD=${DB_PASSWORD2}.
    '(?i)(?:(?:password|passwd|secret|token|api[_-]?key|access[_-]?key)(?!iz)(?!(?:\w*_)?(?:name|type|count|limit|length|policy|file|path|url|ttl)s?\s*=)\w*|\w*_pat|\w*_pass|\w*_pwd)\s*=\s*["'']?(?=[^\s"'']*\d)(?=[^\s"'']*[a-z])[^\s"'']{8,}'
    # name: "value", only when the value is quoted, so "the token: keep it safe" is prose
    '(?i)(?:password|passwd|secret|token|api[_-]?key|access[_-]?key)(?!iz)(?!(?:\w*_)?(?:name|type|count|limit|length|policy|file|path|url|ttl)s?["'']?\s*:)\w*["'']?\s*:\s*["''](?=[^\s"'']*\d)(?=[^\s"'']*[a-z])[^\s"'']{8,}["'']'
    '(?i)\bpassword\s+is\s+(?=\S*\d)(?=\S*[a-z])\S{6,}'
    # Pwd=value in a connection string. A value is matched only if four or more
    # characters follow the equals sign before the first semicolon or white space:
    # Pwd=abc; is accepted. Everything below is about values that pass that test.
    # The value is let through if the whole of it is a placeholder: <password>, ****,
    # ${VAR}, $(VAR), %VAR% or {{var}}. Angle brackets may hold white space, as in
    # <your password>. The other forms may not. A placeholder is the whole value only
    # when a semicolon follows it at once, or when white space, a quote or the end of
    # the text follows it, with or without sentence punctuation (. , ) ] ` ? ! :) in
    # between. Punctuation and then a semicolon is a value that only looks like a
    # placeholder, so it is caught. So is a value that only starts like one, unless
    # a quote comes after the placeholder, at once or after sentence punctuation.
    # Known limits, each pinned by a test:
    # - A real password shaped like a whole placeholder, such as <Fake9!Pass>, is
    #   accepted wherever a placeholder would be. The guard cannot tell the two apart.
    # - A placeholder, then punctuation, then a semicolon is refused in prose too.
    # - Other variable forms, such as $VAR, are refused. So is a variable form with
    #   white space inside, such as ${DB PASSWORD}.
    # - A placeholder, then a quote, then more of the value is accepted, as in
    #   <abc>"def9xyz: the quote is taken to end the value. Sentence punctuation
    #   before the quote changes nothing: <abc>."def9xyz is accepted too.
    # - A placeholder inside quotes, as in Pwd="<password>";, is refused: the value
    #   then starts with the quote.
    # - White space on either side of the equals sign defeats this pattern: Pwd =value
    #   and Pwd= value are accepted.
    # Matched here: pwd= at the start of a word, in any letter case. That covers Pwd=,
    # x-pwd= and db.pwd=. X_PWD= is left to the first pattern.
    '(?i)\bpwd=(?!(?:<[^<>;]*>|\*+|\$\{[^{};\s]*\}|\$\([^();\s]*\)|%\w+%|\{\{[^{};\s]*\}\})(?:;|[.,)\]`?!:]*(?:[\s"'']|$)))[^;\s]{4,}'
    '(?i)\bAccountKey=[a-z0-9+/=]{20,}'
    '(?i)[?&]sig=[a-z0-9%+/=]{16,}'
    '\b[Aa]uthorization:\s*Basic\s+(?=[A-Za-z0-9+/=]*[A-Z])(?=[A-Za-z0-9+/=]*[a-z])[A-Za-z0-9+/=]{12,}'
    '(?i)\bbearer\s+[a-z0-9._~+/=-]{16,}'
    # user:password@host, or a long token alone before the @
    '://[^\s/:@]+:[^\s/@]+@'
    '://[A-Za-z0-9_-]{20,}@'
    '-----BEGIN [A-Z ]*PRIVATE KEY[A-Z ]*-----'
    '\b(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}'
    '\bgithub_pat_[A-Za-z0-9_]{20,}'
    '\bglpat-[A-Za-z0-9_-]{16,}'
    '\bnpm_[A-Za-z0-9]{20,}'
    '\bsk-[A-Za-z0-9_-]{20,}'
    '\bAKIA[0-9A-Z]{16}\b'
    '\bxox[baprs]-[A-Za-z0-9-]{10,}'
    '\bhooks\.slack\.com/services/\S+'
    '\beyJ[A-Za-z0-9_-]{8,}\.eyJ[A-Za-z0-9_-]{8,}'
    '(?i)--password[=\s]+(?=\S*\d)(?=\S*[a-z])\S{6,}'
)

# ---------- input checks ----------

function Assert-Present {
    param([string[]]$Names)
    foreach ($name in $Names) {
        if ([string]::IsNullOrWhiteSpace((Get-Variable -Name $name -ValueOnly -Scope Script))) {
            throw "ledger: '$Command' needs -$name."
        }
    }
}

function Assert-SafeText {
    param([string]$Name, [string]$Value)
    if (-not $Value) { return }
    if ($Value.Length -gt $MaxFieldLength) {
        throw "ledger: -$Name is $($Value.Length) characters; the limit is $MaxFieldLength. Describe the pattern, do not paste session content."
    }
    foreach ($secretPattern in $SecretPatterns) {
        if ([regex]::IsMatch($Value, $secretPattern, 'None', [timespan]::FromSeconds(2))) {
            throw "ledger: -$Name looks like it contains a secret or connection string. Describe the pattern without the value."
        }
    }
}

function Assert-Fingerprint {
    param([string]$Value)
    if ($Value -cmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -and $Value.Length -le $MaxFingerprintLength) { return }
    $suggestion = ($Value.ToLowerInvariant() -creplace '[^a-z0-9]+', '-').Trim('-')
    if ($suggestion.Length -gt $MaxFingerprintLength) {
        $suggestion = $suggestion.Substring(0, $MaxFingerprintLength).Trim('-')
    }
    $hint = if ($suggestion) { " For example: '$suggestion'." } else { '' }
    throw "ledger: -Fingerprint must be lower-case letters, digits and single hyphens, at most $MaxFingerprintLength characters.$hint"
}

function Assert-Date {
    param([string]$Name, [string]$Value)
    $parsed = [datetime]::MinValue
    $valid = $Value -match '^\d{4}-\d{2}-\d{2}$' -and
        [datetime]::TryParseExact($Value, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture, 'None', [ref]$parsed)
    if (-not $valid) { throw "ledger: $Name must be a date in yyyy-MM-dd form." }
}

function Assert-DocsUrl {
    param([string]$Value)
    $uri = $null
    $valid = $Value -match '^\S+$' -and
        [uri]::TryCreate($Value, [urikind]::Absolute, [ref]$uri) -and
        $uri.Scheme -ceq 'https' -and -not $uri.UserInfo -and -not $uri.Query -and
        ($uri.Host -eq 'claude.com' -or $uri.Host.EndsWith('.claude.com', [StringComparison]::OrdinalIgnoreCase))
    if (-not $valid) {
        throw 'ledger: -DocsUrl must be an https link to the official docs on claude.com, with no query string, such as https://code.claude.com/docs/en/hooks.'
    }
    Assert-SafeText 'DocsUrl' $Value
}

# ---------- storage ----------

function Get-LedgerFile {
    $coachHome = if ($env:FEATURE_COACH_HOME) { $env:FEATURE_COACH_HOME } else { Join-Path $HOME '.claude' 'feature-coach' }
    # .NET file calls ignore PowerShell's current location, so make the path absolute here.
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath((Join-Path $coachHome 'ledger.json'))
}

# The ledger is private: on macOS and Linux only its owner can read it.
function Set-PrivateMode {
    param([string]$Path, [switch]$Folder)
    if ($IsWindows) { return }
    $mode = if ($Folder) { 'UserRead, UserWrite, UserExecute' } else { 'UserRead, UserWrite' }
    [System.IO.File]::SetUnixFileMode($Path, [System.IO.UnixFileMode]$mode)
}

# Holds an exclusive lock for a whole read-change-write, so two sessions cannot lose each other's rows.
function Enter-LedgerLock {
    param([string]$File)
    $folder = Split-Path -Parent $File
    if (Test-Path -LiteralPath $folder -PathType Leaf) {
        throw "ledger: $folder is a file, so the ledger cannot be kept there. Check FEATURE_COACH_HOME."
    }
    if (-not (Test-Path -LiteralPath $folder)) {
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        Set-PrivateMode $folder -Folder
    }
    $deadline = [datetime]::UtcNow.AddSeconds($LockTimeoutSeconds)
    while ($true) {
        try {
            return [System.IO.File]::Open("$File.lock", [System.IO.FileMode]::OpenOrCreate,
                [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
        }
        catch [System.IO.IOException] {
            if ([datetime]::UtcNow -ge $deadline) {
                throw "ledger: the ledger is busy; another process has held it for $LockTimeoutSeconds seconds. Run the same command again."
            }
            Start-Sleep -Milliseconds (Get-Random -Minimum 50 -Maximum 150)
        }
    }
}

# Converts parsed JSON into ordered dictionaries, arrays and plain values, leaving every
# string exactly as written (ConvertFrom-Json would turn timestamp-like text into dates).
function ConvertFrom-JsonElement {
    param([System.Text.Json.JsonElement]$Element)
    switch ($Element.ValueKind) {
        ([System.Text.Json.JsonValueKind]::Object) {
            $map = [ordered]@{}
            foreach ($property in $Element.EnumerateObject()) {
                $map[$property.Name] = ConvertFrom-JsonElement $property.Value
            }
            return $map
        }
        ([System.Text.Json.JsonValueKind]::Array) {
            $list = [System.Collections.Generic.List[object]]::new()
            foreach ($child in $Element.EnumerateArray()) {
                $list.Add((ConvertFrom-JsonElement $child))
            }
            return , $list.ToArray()
        }
        ([System.Text.Json.JsonValueKind]::String) { return $Element.GetString() }
        ([System.Text.Json.JsonValueKind]::Number) {
            $whole = [long]0
            if ($Element.TryGetInt64([ref]$whole)) { return $whole }
            return $Element.GetDouble()
        }
        ([System.Text.Json.JsonValueKind]::True) { return $true }
        ([System.Text.Json.JsonValueKind]::False) { return $false }
        default { return $null }
    }
}

function New-EmptyLedger {
    [ordered]@{ schemaVersion = $SchemaVersion; items = @() }
}

function Read-Ledger {
    param([string]$File)
    if (-not (Test-Path -LiteralPath $File)) { return New-EmptyLedger }
    $recover = 'Move it aside to start a new ledger.'
    try { $parsed = [System.Text.Json.JsonDocument]::Parse([System.IO.File]::ReadAllText($File)) }
    catch { throw "ledger: $File is not valid JSON. $recover" }
    try { $document = ConvertFrom-JsonElement $parsed.RootElement }
    finally { $parsed.Dispose() }

    $notALedger = "ledger: $File is not a Feature Coach ledger. $recover"
    if ($document -isnot [System.Collections.IDictionary]) { throw $notALedger }
    $version = $document['schemaVersion']
    if ($version -isnot [long]) { throw $notALedger }
    if ($version -ne $SchemaVersion) {
        throw "ledger: $File has schemaVersion $version; this script reads version $SchemaVersion. Update the plugin."
    }
    if ($document['items'] -isnot [array]) { throw $notALedger }
    foreach ($item in $document['items']) {
        if ($item -isnot [System.Collections.IDictionary] -or $item['fingerprint'] -isnot [string]) { throw $notALedger }
        if ($item.Contains('seenCount') -and $item['seenCount'] -isnot [long]) { throw $notALedger }
    }
    $document
}

# Replaces the ledger in one step, so it is always a complete old or new version. Call
# only while holding the lock: any other temp file found is then a leftover from a
# write that died, and is deleted so removed text cannot linger in it.
function Write-Ledger {
    param([string]$File, $Document)
    $json = ($Document | ConvertTo-Json -Depth 100) + "`n"
    $name = Split-Path -Leaf $File
    Get-ChildItem -LiteralPath (Split-Path -Parent $File) -File -Filter "$name.*.tmp" |
        Remove-Item -Force -ErrorAction SilentlyContinue
    $temp = "$File.$PID.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [System.IO.File]::WriteAllText($temp, $json, [System.Text.UTF8Encoding]::new($false))
        Set-PrivateMode $temp
        [System.IO.File]::Move($temp, $File, $true)
    }
    finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    }
}

# ---------- rows ----------

function Find-Item {
    param([System.Collections.Generic.List[object]]$Items, [string]$Slug)
    foreach ($item in $Items) {
        if ($item['fingerprint'] -ceq $Slug) { return $item }
    }
    $null
}

# Reopens a snoozed row whose date has arrived. Returns $true if it changed.
function Update-Snooze {
    param($Item, [string]$Now)
    $until = $Item['snoozeUntil']
    if ($Item['status'] -eq 'snoozed' -and $until -is [string] -and $until -match '^\d{4}-\d{2}-\d{2}$' -and
        [string]::CompareOrdinal($until, $Now) -le 0) {
        $Item['status'] = 'open'
        $Item['snoozeUntil'] = $null
        $Item['statusChanged'] = $Now
        return $true
    }
    $false
}

# The row a command names. A snooze whose date has arrived is over, whichever command
# reaches the row first, so every command sees the same status that list would show.
function Get-RequiredItem {
    param([System.Collections.Generic.List[object]]$Items, [string]$Slug)
    $item = Find-Item $Items $Slug
    if ($null -eq $item) { throw "ledger: no row with fingerprint '$Slug'." }
    Update-Snooze $item $Today | Out-Null
    $item
}

# Known statuses in their display order; anything else sorts last.
function Get-StatusRank {
    param($Item)
    $rank = [array]::IndexOf($Statuses, [string]$Item['status'])
    if ($rank -lt 0) { $Statuses.Count } else { $rank }
}

# ---------- validate the request before touching the ledger ----------

$alwaysAllowed = @('Command') + [System.Management.Automation.PSCmdlet]::CommonParameters
foreach ($name in $PSBoundParameters.Keys) {
    if ($name -notin $alwaysAllowed -and $name -notin $CommandOptions[$Command]) {
        throw "ledger: '$Command' does not take -$name."
    }
}

if ($Command -eq 'rules') {
    Get-Content -LiteralPath (Join-Path $PSScriptRoot '..' 'reference' 'ledger.md') -Raw
    return
}

# An option that is given must have a value: a blank one is a mistake, not "no change".
foreach ($name in $TextFields + 'Fingerprint', 'DocsUrl', 'Until', 'Days') {
    if ($PSBoundParameters.ContainsKey($name)) {
        $trimmed = ([string](Get-Variable -Name $name -ValueOnly)).Trim()
        if (-not $trimmed) { throw "ledger: -$name needs a value." }
        Set-Variable -Name $name -Scope Script -Value $trimmed
    }
}
foreach ($name in 'Feature', 'Source', 'Status') {
    if ($PSBoundParameters.ContainsKey($name)) {
        Set-Variable -Name $name -Scope Script -Value (Get-Variable -Name $name -ValueOnly).ToLowerInvariant()
    }
}

$Today = $env:FEATURE_COACH_TODAY
if ($Today) { Assert-Date 'FEATURE_COACH_TODAY' $Today }
else { $Today = [datetime]::Now.ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture) }

$file = Get-LedgerFile
if ($Command -eq 'path') {
    [ordered]@{ ledger = $file; home = (Split-Path -Parent $file) } | ConvertTo-Json
    return
}

if ($Command -ne 'list') {
    Assert-Present 'Fingerprint'
    Assert-Fingerprint $Fingerprint
}
foreach ($name in $TextFields) {
    Assert-SafeText $name (Get-Variable -Name $name -ValueOnly)
}

$changes = @()
switch ($Command) {
    'add' {
        Assert-Present 'Title', 'Pattern', 'Recommendation', 'Feature'
        if (-not $Source) { $Source = 'insights' }
    }
    'edit' {
        $changes = @('Title', 'Pattern', 'Recommendation', 'Feature', 'Note').Where({ $PSBoundParameters.ContainsKey($_) })
        if ($changes.Count -eq 0) { throw "ledger: 'edit' needs at least one of -Title, -Pattern, -Recommendation, -Feature or -Note." }
    }
    'set-status' {
        Assert-Present 'Status'
        $hasDays = $PSBoundParameters.ContainsKey('Days')
        if ($Status -eq 'snoozed') {
            if ($Until -and $hasDays) { throw 'ledger: give -Until or -Days, not both.' }
            # The calendar ends on 9999-12-31. Only the test date override gets near it.
            $start = [datetime]::ParseExact($Today, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture)
            $daysLeft = ([datetime]::MaxValue.Date - $start).Days
            if ($hasDays) {
                if ($Days -notmatch '^[0-9]{1,4}$' -or [int]$Days -lt 1 -or [int]$Days -gt $MaxSnoozeDays) {
                    throw "ledger: -Days must be a whole number from 1 to $MaxSnoozeDays."
                }
                if ([int]$Days -gt $daysLeft) { throw 'ledger: -Days must give a date no later than 9999-12-31.' }
                $Until = $start.AddDays([int]$Days).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
            }
            elseif (-not $Until) { throw "ledger: 'set-status' needs -Until or -Days to snooze." }
            Assert-Date '-Until' $Until
            if ([string]::CompareOrdinal($Until, $Today) -le 0) { throw "ledger: -Until must be after $Today." }
            # With fewer days than the cap left in the calendar, no valid date is too late.
            if ($daysLeft -ge $MaxSnoozeDays) {
                $latest = $start.AddDays($MaxSnoozeDays).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
                if ([string]::CompareOrdinal($Until, $latest) -gt 0) { throw "ledger: -Until must be no later than $latest, $MaxSnoozeDays days from $Today." }
            }
        }
        elseif ($Until -or $hasDays) { throw 'ledger: -Until and -Days are used only with -Status snoozed.' }
    }
    'set-docs' {
        Assert-Present 'DocsUrl'
        Assert-DocsUrl $DocsUrl
    }
}

# ---------- read, change, write ----------

function Invoke-LedgerCommand {
    param($Document)
    $items = [System.Collections.Generic.List[object]]::new()
    foreach ($existing in $Document['items']) { $items.Add($existing) }
    $changed = $true

    switch ($Command) {
        'add' {
            $item = Find-Item $items $Fingerprint
            if ($null -eq $item) {
                $item = [ordered]@{
                    fingerprint    = $Fingerprint
                    title          = $Title
                    pattern        = $Pattern
                    recommendation = $Recommendation
                    feature        = $Feature
                    source         = $Source
                    status         = 'open'
                    seenCount      = 1
                    firstSeen      = $Today
                    lastSeen       = $Today
                    statusChanged  = $Today
                    snoozeUntil    = $null
                    docsUrl        = $null
                    docsVerified   = $null
                    note           = $null
                    flag           = $null
                    flagDeclined   = $null
                    revised        = $null
                }
                $items.Add($item)
                $action = 'created'
            }
            else {
                Update-Snooze $item $Today | Out-Null
                # seenCount is the number of days the pattern was seen, so collecting the
                # same report twice in a day does not inflate it.
                if ($item['lastSeen'] -ne $Today) {
                    $item['seenCount'] = [long]$item['seenCount'] + 1
                    $item['lastSeen'] = $Today
                }
                $action = if ($item['status'] -eq 'open') { 'updated' } else { 'suppressed' }
            }
            $result = [ordered]@{ action = $action; item = $item }
        }

        'edit' {
            $item = Get-RequiredItem $items $Fingerprint
            $before = $item['recommendation']
            foreach ($name in $changes) {
                $item[$name.ToLowerInvariant()] = Get-Variable -Name $name -ValueOnly -Scope Script
            }
            # A recommendation corrected by hand is no longer the docs check's revision.
            if ($changes -contains 'Recommendation' -and -not [string]::Equals($Recommendation, $before, [StringComparison]::Ordinal)) {
                $item['revised'] = $null
            }
            $result = [ordered]@{ action = 'edited'; item = $item }
        }

        'set-status' {
            $item = Get-RequiredItem $items $Fingerprint
            # A row the user had already set aside (dismissed or snoozed), flagged for a
            # second look, and set aside again: they declined. Remember that, so the row
            # is not flagged again while it stays set aside.
            $setAside = @('dismissed', 'snoozed')
            if ($item['flag'] -and $item['status'] -in $setAside -and $Status -in $setAside) {
                $item['flagDeclined'] = $Today
            }
            $item['status'] = $Status
            $item['snoozeUntil'] = $(if ($Status -eq 'snoozed') { $Until } else { $null })
            $item['statusChanged'] = $Today
            # The flag is the only record of what changed in the docs. A reopened row
            # keeps it, so the user sees why the row is back; any other decision answers it.
            if ($Status -ne 'open') { $item['flag'] = $null }
            # The same holds for the mark that the docs check rewrote the advice: any
            # decision but reopening answers it. The review skill is told to show an
            # unseen rewrite before it records a decision, or before setting a row up.
            if ($Status -ne 'open') { $item['revised'] = $null }
            if ($Note) { $item['note'] = $Note }
            $result = [ordered]@{ action = 'status-set'; item = $item }
        }

        'set-docs' {
            $item = Get-RequiredItem $items $Fingerprint
            # A flag is refused when the user has already declined a second look at a row
            # they set aside. Then only the date of the check is recorded: the row keeps
            # its recommendation and the page behind it, so the two still agree.
            $flagRefused = [bool]($Flag -and $item['flagDeclined'] -and $item['status'] -in 'dismissed', 'snoozed')
            $item['docsVerified'] = $Today
            if (-not $flagRefused) {
                $item['docsUrl'] = $DocsUrl
                # Mark a changed recommendation, so review can show the user that the
                # advice was rewritten even when no flag came with it.
                if ($Recommendation -and -not [string]::Equals($Recommendation, $item['recommendation'], [StringComparison]::Ordinal)) {
                    $item['revised'] = $Today
                }
                if ($Recommendation) { $item['recommendation'] = $Recommendation }
                if ($Flag) { $item['flag'] = $Flag }
            }
            $result = [ordered]@{ action = 'docs-set'; flagRefused = $flagRefused; item = $item }
        }

        'remove' {
            $item = Get-RequiredItem $items $Fingerprint
            # Deleting a decided row would forget the decision, and the same suggestion
            # would come back as new.
            if ($item['status'] -ne 'open') {
                throw "ledger: '$Fingerprint' is $($item['status']). Removing it would forget that, and it could be suggested again. To take text out, use edit. It can be deleted once it is open, and only the user can reopen it: ask them."
            }
            $items.Remove($item) | Out-Null
            $result = [ordered]@{ action = 'removed'; fingerprint = $Fingerprint }
        }

        'list' {
            $changed = $false
            foreach ($item in $items) {
                if (Update-Snooze $item $Today) { $changed = $true }
            }
            $counts = [ordered]@{}
            foreach ($name in $Statuses) {
                $counts[$name] = @($items | Where-Object { $_['status'] -eq $name }).Count
            }
            $shown = @($items | Where-Object { -not $Status -or $_['status'] -eq $Status } |
                    Sort-Object -Property @{ Expression = { Get-StatusRank $_ } },
                    @{ Expression = { [long]$_['seenCount'] }; Descending = $true },
                    @{ Expression = { [string]$_['fingerprint'] } })
            $result = [ordered]@{ ledger = $file; counts = $counts; items = $shown }
        }
    }

    $Document['items'] = $items.ToArray()
    [pscustomobject]@{ Result = $result; Changed = $changed }
}

# Listing a ledger that does not exist yet needs no lock and creates nothing.
if ($Command -eq 'list' -and -not (Test-Path -LiteralPath $file)) {
    (Invoke-LedgerCommand (New-EmptyLedger)).Result | ConvertTo-Json -Depth 100
    return
}

$lock = Enter-LedgerLock $file
try {
    $document = Read-Ledger $file
    $outcome = Invoke-LedgerCommand $document
    if ($outcome.Changed) {
        Write-Ledger $file $document
    }
}
finally {
    $lock.Dispose()
}

$outcome.Result | ConvertTo-Json -Depth 100
