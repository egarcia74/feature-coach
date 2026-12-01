#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

BeforeDiscovery {
    # Token-shaped samples are assembled here so this file never holds one verbatim.
    $Leaks = @(
        @{ Name = 'password assignment'; Text = 'ran with password=Hunter2abc on the box' }
        @{ Name = 'prefixed secret name'; Text = 'client_secret=abcdef123456' }
        @{ Name = 'environment token'; Text = 'GITHUB_TOKEN=' + 'gh' + 'p_' + ('a1B2' * 9) }
        @{ Name = 'cloud secret key name'; Text = 'AWS_SECRET_ACCESS_KEY=' + ('wJalr7XUtn' * 4) }
        @{ Name = 'bearer header'; Text = 'Authorization: Bearer ' + ('abc123DEF456' * 3) }
        @{ Name = 'credentials in a URL'; Text = 'postgres://admin:Hunter2abc@db.example.net/app' }
        @{ Name = 'connection string password'; Text = 'Server=db;Uid=app;Pwd=hunterabc;' }
        @{ Name = 'private key block'; Text = '-----BEGIN RSA PRIVATE KEY-----' }
        @{ Name = 'cloud access key id'; Text = 'key is ' + 'AKIA' + 'IOSFODNN7EXAMPLE' }
        @{ Name = 'quoted API key'; Text = 'api_key: "' + 'sk' + '-' + ('abc123' * 4) + '"' }
        @{ Name = 'chat token'; Text = 'xox' + 'b-' + '123456789012-abcdefghijkl' }
        @{ Name = 'web token'; Text = 'eyJ' + 'hbGciOiJIUzI1' + '.' + 'eyJ' + 'zdWIiOiIxMjM0' + '.sig' }
        @{ Name = 'token on its own'; Text = 'gh' + 'p_' + ('a1B2' * 9) }
        @{ Name = 'fine-grained token'; Text = 'github' + '_pat_' + ('a1B2c3' * 5) }
        @{ Name = 'secret key on its own'; Text = 'sk' + '-' + ('abc123' * 4) }
        @{ Name = 'long password flag'; Text = 'deploy --password Hunter2abc now' }
        @{ Name = 'storage account key'; Text = 'AccountKey=' + ('abcd1234' * 4) }
        @{ Name = 'signed URL'; Text = 'https://store.example.net/c?sv=1&sig=' + ('abcd1234' * 3) }
        @{ Name = 'basic auth header'; Text = 'Authorization: Basic ' + 'dXNlcjpwYXNz' }
        @{ Name = 'short secret name'; Text = 'DB_PASS=Hunter2abc' }
        @{ Name = 'access token name'; Text = 'AZURE_DEVOPS_EXT_PAT=' + ('a1b2c3d4' * 4) }
        @{ Name = 'password in a sentence'; Text = 'the password is Hunter2abc for now' }
        @{ Name = 'token before the host'; Text = 'https://' + ('a1b2c3d4' * 4) + '@dev.example.net/org/repo' }
        @{ Name = 'PGP private block'; Text = '-----BEGIN PGP PRIVATE KEY BLOCK-----' }
        @{ Name = 'GitLab token'; Text = 'gl' + 'pat-' + ('a1B2c3d4' * 3) }
        @{ Name = 'npm token'; Text = 'np' + 'm_' + ('a1B2c3d4' * 4) }
        @{ Name = 'chat webhook'; Text = 'https://hooks.slack' + '.com/services/T000/B000/XXXX' }
        @{ Name = 'secret named after a harmless word'; Text = 'tokenizer_secret=abc12345xyz' }
        @{ Name = 'secret key name'; Text = 'SECRET_KEY=abc12345xyz' }
        @{ Name = 'quoted secret with a suffix'; Text = 'token_value: "abc12345xyz"' }
        @{ Name = 'connection password starting with a dollar sign'; Text = 'Server=db;Pwd=$ummer2024x;' }
        @{ Name = 'connection password in ODBC braces'; Text = 'Server=db;Pwd={p@ssw0rd9};' }
        @{ Name = 'connection password starting with an angle bracket'; Text = 'Server=db;Pwd=<Secr3t!;' }
        @{ Name = 'connection password starting with a percent sign'; Text = 'Server=db;Pwd=%Passw0rd;' }
        @{ Name = 'connection password starting with a star'; Text = 'Server=db;Pwd=*star9pass;' }
        @{ Name = 'connection password after a placeholder'; Text = 'Server=db;Pwd=<abc>def9;' }
        @{ Name = 'connection password after a variable'; Text = 'Server=db;Pwd=${x}realpass9;' }
        @{ Name = 'connection password opening like a template'; Text = 'Server=db;Pwd={{realpass9;' }
        @{ Name = 'secret whose name ends in count'; Text = 'token_account=abc12345xyz' }
        @{ Name = 'secret whose name ends in file'; Text = 'password_profile=abc12345xyz' }
        @{ Name = 'secret whose name ends in url'; Text = 'TOKEN_CURL=abc12345xyz' }
        @{ Name = 'quoted secret whose name ends in count'; Text = 'token_account: "abc12345xyz"' }
        @{ Name = 'quoted secret with a quoted name ending in file'; Text = '"password_profile": "abc12345xyz"' }
        @{ Name = 'secret with more after the describing word'; Text = 'secret_name_value=abc12345xyz' }
        @{ Name = 'quoted secret with more after the describing word'; Text = 'secret_name_value: "abc12345xyz"' }
        @{ Name = 'connection password between percent signs'; Text = 'Server=db;Pwd=%Fake9!Pass%;' }
        @{ Name = 'connection password with a semicolon inside angle brackets'; Text = 'Server=db;Pwd=<abcd;Fake9>;' }
        @{ Name = 'connection password that looks like a shell variable'; Text = 'Server=db;Pwd=$Tr0ub4dor_3;' }
        @{ Name = 'connection password after a placeholder and a full stop'; Text = 'Server=db;Pwd=<abc>.def9;' }
        @{ Name = 'connection password after stars'; Text = 'Server=db;Pwd=****9abc;' }
        @{ Name = 'placeholder-shaped connection password before a full stop and a semicolon'; Text = 'Server=db;Pwd=<Fake9!Pass>.;' }
        @{ Name = 'placeholder-shaped connection password before a bracket and a semicolon'; Text = 'Server=db;Pwd=<Fake9!Pass>);Uid=app' }
        @{ Name = 'variable-shaped connection password before a comma and a semicolon'; Text = 'Server=db;Pwd=${Fake9},;Uid=app' }
        @{ Name = 'connection password ending in a slash after angle brackets'; Text = 'Server=db;Pwd=<Fake9!Pass>/ on the box' }
        @{ Name = 'connection password ending in a star after angle brackets'; Text = 'Server=db;Pwd=<Fake9!Pass>* on the box' }
        @{ Name = 'connection password ending in a brace after angle brackets'; Text = 'Server=db;Pwd=<Fake9!Pass>} on the box' }
        @{ Name = 'connection password ending in a second angle bracket'; Text = 'Server=db;Pwd=<Fake9!Pass>> on the box' }
        @{ Name = 'connection password of four characters'; Text = 'Server=db;Pwd=ab1d;' }
        @{ Name = 'environment password name'; Text = 'MYSQL_PWD=Hunter2abc' }
        @{ Name = 'short environment password name'; Text = 'export DB_PWD=Hunter2abc' }
        @{ Name = 'quoted environment password name'; Text = 'SA_PWD="Hunter2abc"' }
        @{ Name = 'password name that starts with an underscore'; Text = '_pwd=Hunter2abc' }
        @{ Name = 'environment password name with spaces round the equals sign'; Text = 'DB_PWD = Hunter2abc' }
        @{ Name = 'environment password of eight characters'; Text = 'DB_PWD=Hunter2a' }
        @{ Name = 'environment password name with tabs round the equals sign'; Text = "DB_PWD`t=`tHunter2abc" }
        @{ Name = 'lower-case connection password name'; Text = 'Server=db;pwd=hunterabc;' }
        @{ Name = 'upper-case connection password name'; Text = 'Server=db;PWD=hunterabc;' }
        @{ Name = 'connection password name after a hyphen'; Text = 'x-pwd=hunterabc' }
        @{ Name = 'connection password name after a full stop'; Text = 'db.pwd=hunterabc' }
        @{ Name = 'mixed-case connection password name'; Text = 'Server=db;pWd=hunterabc;' }
        @{ Name = 'connection password name after a slash'; Text = 'conn/pwd=hunterabc' }
        @{ Name = 'connection password name after an ampersand'; Text = 'user=app&pwd=hunterabc' }
        @{ Name = 'connection password name after a question mark'; Text = 'the query is ?pwd=hunterabc' }
        @{ Name = 'environment password name with no-break spaces round the equals sign'; Text = "DB_PWD$([char]0xA0)=$([char]0xA0)Hunter2abc" }
        @{ Name = 'single-quoted environment password'; Text = "SA_PWD='Hunter2abc'" }
        @{ Name = 'double-quoted connection password'; Text = 'Server=db;Pwd="hunterabc";' }
        @{ Name = 'single-quoted connection password'; Text = "Server=db;Pwd='hunterabc';" }
        @{ Name = 'variable-shaped connection password with a semicolon inside'; Text = 'Server=db;Pwd=${ab;Fake9};' }
        @{ Name = 'variable-shaped connection password with a brace inside'; Text = 'Server=db;Pwd=${ab{Fake9}};' }
        @{ Name = 'pipeline-variable-shaped connection password with a bracket inside'; Text = 'Server=db;Pwd=$(ab(Fake9));' }
        @{ Name = 'template-shaped connection password with a brace inside'; Text = 'Server=db;Pwd={{ab{Fake9}}};' }
        @{ Name = 'variable with a space inside, which is a known limit'; Text = 'The template has Pwd=${DB PASSWORD}; in it' }
        @{ Name = 'pipeline variable with a space inside, which is a known limit'; Text = 'The template has Pwd=$(DB PASSWORD); in it' }
        @{ Name = 'template entry with a space inside, which is a known limit'; Text = 'The template has Pwd={{db password}}; in it' }
        @{ Name = 'pipeline-variable-shaped connection password with a semicolon inside'; Text = 'Server=db;Pwd=$(ab;Fake9);' }
        @{ Name = 'template-shaped connection password with a semicolon inside'; Text = 'Server=db;Pwd={{ab;Fake9}};' }
        @{ Name = 'variable-shaped connection password with an opening brace inside'; Text = 'Server=db;Pwd=${ab{Fake9};' }
        @{ Name = 'variable-shaped connection password with a closing brace inside'; Text = 'Server=db;Pwd=${ab}Fake9};' }
        @{ Name = 'pipeline-variable-shaped connection password with an opening bracket inside'; Text = 'Server=db;Pwd=$(ab(Fake9);' }
        @{ Name = 'pipeline-variable-shaped connection password with a closing bracket inside'; Text = 'Server=db;Pwd=$(ab)Fake9);' }
        @{ Name = 'template-shaped connection password with an opening brace inside'; Text = 'Server=db;Pwd={{ab{Fake9}};' }
        @{ Name = 'template-shaped connection password with a closing brace inside'; Text = 'Server=db;Pwd={{ab}Fake9}};' }
        @{ Name = 'access token name that starts with an underscore'; Text = '_pat=Hunter2abc' }
        @{ Name = 'short secret name that starts with an underscore'; Text = '_pass=Hunter2abc' }
        @{ Name = 'token name with a suffix that starts with i'; Text = 'tokenId=abc12345xyz' }
        @{ Name = 'passwd assignment'; Text = 'passwd=Hunter2abc' }
        @{ Name = 'API key name with an underscore'; Text = 'api_key=abc12345xyz' }
        @{ Name = 'API key name with a hyphen'; Text = 'api-key=abc12345xyz' }
        @{ Name = 'API key name in one word'; Text = 'apikey=abc12345xyz' }
        @{ Name = 'access key name with an underscore'; Text = 'access_key=abc12345xyz' }
        @{ Name = 'access key name with a hyphen'; Text = 'access-key=abc12345xyz' }
        @{ Name = 'access key name in one word'; Text = 'accesskey=abc12345xyz' }
        @{ Name = 'password with two spaces round the equals sign'; Text = 'password  =  Hunter2abc' }
        @{ Name = 'password with a line break after the equals sign'; Text = "password=`nHunter2abc" }
        @{ Name = 'password with a semicolon in its first characters'; Text = 'password=Hu;nter2abc' }
        @{ Name = 'folder after a name ending in _PWD, which is a known limit'; Text = 'The shell keeps the last folder in OLD_PWD=/repo/app2 after cd' }
        @{ Name = 'placeholder holding a digit after a name ending in _PWD, which is a known limit'; Text = 'The compose file reads MYSQL_PWD=${DB_PASSWORD2} from the environment' }
        @{ Name = 'placeholder, a bracket and a semicolon in prose, which is a known limit'; Text = 'Replace it (Pwd=<password>); the value comes from the vault' }
        @{ Name = 'masked value, a backtick and a semicolon in prose, which is a known limit'; Text = 'Mask it in logs as `Pwd=****`; never print the value' }
        @{ Name = 'placeholder inside double quotes, which is a known limit'; Text = 'Server=db;Pwd="<password>";' }
        @{ Name = 'placeholder inside single quotes, which is a known limit'; Text = "Server=db;Pwd='<password>';" }
        @{ Name = 'placeholder inside quotes before a space, which is a known limit'; Text = 'The guide writes Pwd="<password>" in the sample' }
        @{ Name = 'placeholder inside quotes at the end of the text, which is a known limit'; Text = 'The guide writes Pwd="<password>"' }
        @{ Name = 'connection password that goes on after a placeholder, with a quote further on'; Text = 'Server=db;Pwd=<abc>def9"x;' }
    )
    $Prose = @(
        'Store the token: keychain is the right place for it'
        'Set MCP server = local in settings; then restart'
        'Moved the service token into the keychain'
        'The secret: a pre-push hook that runs the linter'
        'Raise max_tokens=16000 for long reports'
        'Print the working directory with pwd: it shows /repo/app2'
        'Password prompts appeared 12 times; add an allow rule'
        'Use bearer authentication for the remote MCP server'
        'Pass -P to run tests in parallel across 4 workers'
        'Replace --password with --password-stdin in the login step'
        'Tokens: 200k-context sessions hit the limit'
        'server = stdio; args = none in the MCP config'
        'Kubernetes secrets: base64-encoded values are not encrypted'
        'Set host=localhost; port=5432 in the dev profile'
        'Push with -u origin main the first time'
        'Run the container with -u 1000:1000 so files are not owned by root'
        'The server expects Authorization: Basic credentials on every call'
        'Store the API token: 1Password CLI can inject it at runtime'
        'The webhook secret: base64-encoded and kept in the vault'
        'Build with mvn -P release-2024 before tagging'
        'Clone over ssh://git@github.com/org/repo to avoid prompts'
        'The password is rotated every 90 days by the platform team'
        'Set tokenizer=cl100k_base in the counting step'
        'Read secretName=build-cache-v2 from the pipeline variables'
        'Raise token_limit=200k-context for the long report'
        'The connection string has the shape Server=db;Uid=app;Pwd=<password>;'
        'Mask it in logs as Pwd=****; never print the value'
        'Set tokenizer: "cl100k_base" in the YAML'
        'Take the password from the variable group as Pwd=${DB_PASSWORD}; in the template'
        'The pipeline fills in Pwd=$(DbPassword); at release time'
        'On Windows the script reads Pwd=%DB_PASSWORD%; from the environment'
        'The chart renders Pwd={{db_password}}; from the values file'
        'The docs show the shape as Pwd=<your password>; and nothing more'
        'Logs show Pwd=**** and never the value'
        'Read api_key_name=build-cache-v2 from the pipeline variables'
        'Set password_policy=min12chars for the test tenant'
        'Lower token_ttl=3600seconds in the dev profile'
        'List them under secret_names=build-cache-v2 in the manifest'
        'The response has "token_type": "bearer2legged" in it'
        'Set secret_name: "build-cache-v2" in the YAML'
        'Mask connection strings in logs as `Pwd=****` before sharing output'
        'The connection string has the shape Server=db;Uid=app;Pwd=<password>.'
        'Replace the literal with a placeholder (Pwd=<password>) in the sample config'
        'Show it as Pwd=<password>, then say where the value comes from'
        'Use a template entry [Pwd=${DB_PASSWORD}] in the sample'
        'The sample is written as "Server=db;Pwd=<password>" in the guide'
        'The sample connection string ends with Pwd=<password>'
        'Logs show the value masked as Pwd=********'
        'Raise token_limit = 200k-context in the config'
        'Set token_max_length=200k-context for the long report'
        'Report token_count=200k-context in the summary line'
        'Point secret_url=vault-path-v2 at the new store'
        'Mount secret_file=build-cache-v2 into the job'
        'The server answers with token_type=bearer2legged'
        'Set password_length=min12chars for the test tenant'
        'Read secret_path=kv2-build-cache in the pipeline'
        'Set password_policy: "min12chars" in the YAML'
        'Set secret_url: "vault-path-v2" in the YAML'
        'Set secretName: "build-cache-v2" in the YAML'
        'Set token_max_limits: "200k-context" in the YAML'
        'Set token_limit : "200k-context" in the YAML'
        'Use a placeholder in the sample (for example Pwd=<password>).'
        'Set token_count: "200k-context" in the YAML'
        'Set password_length: "min12chars" in the YAML'
        'Set secret_file: "build-cache-v2" in the YAML'
        'Set secret_path: "kv2-build-cache" in the YAML'
        'Set token_ttl: "3600seconds" in the YAML'
        'Why does the sample still say Pwd=<password>?'
        'Never commit a real one, only Pwd=<password>!'
        'The sample shows Pwd=<password>: the value comes from the vault'
        "The guide writes it as 'Server=db;Pwd=<password>' in the sample"
        'The guide writes it as "Server=db;Pwd=<password>." in the sample'
        'The parser splits Pwd=abc; into a key and a value'
        'Server=db;Pwd=<password>;Database=app'
        'The sample reads Server=db;Uid=app;Pwd=<password>;Database=app;Encrypt=yes'
        'Use a placeholder in the sample (see [`Pwd=<password>`]).'
        "The table shows Pwd=<password>`tin its first column"
        'The compose file reads MYSQL_PWD=${DB_PASSWORD} from the environment'
        'The shell keeps the last folder in OLDPWD=/repo/app2 after cd'
        'Use a placeholder (the sample has [(`Pwd=<password>`)]).'
        "The sample ends with Pwd=<password>`nand the next line follows"
        'Mask it (see [Pwd=*].) in the sample'
        "The sample ends with Pwd=<password>`r`nand the next line follows"
        'The stress sample nests it as [[[[[(((((Pwd=<password>)))))]]]]] and still reads as prose'
        "The sample shows Pwd=<password>$([char]0xA0)and the text goes on"
        'The template reads Pwd=${env:DB_PASSWORD}; from the environment'
        'The pipeline fills in Pwd=$(Build.DbPassword); at release time'
        'The chart renders Pwd={{.Values.dbPassword}}; from the values file'
        'In the sample an empty variable is written Pwd=${}. Fill it in'
        'In the sample an empty pipeline variable is written Pwd=$(). Fill it in'
        'An empty template entry is written Pwd={{}}; in the sample'
    )
    $GuardedFields = @(
        @{ Command = 'add'; Field = 'Title' }
        @{ Command = 'add'; Field = 'Pattern' }
        @{ Command = 'add'; Field = 'Recommendation' }
        @{ Command = 'edit'; Field = 'Title' }
        @{ Command = 'edit'; Field = 'Pattern' }
        @{ Command = 'edit'; Field = 'Recommendation' }
        @{ Command = 'edit'; Field = 'Note' }
        @{ Command = 'set-status'; Field = 'Note' }
        @{ Command = 'set-docs'; Field = 'Recommendation' }
        @{ Command = 'set-docs'; Field = 'Flag' }
    )
}

BeforeAll {
    $script:Ledger = (Resolve-Path (Join-Path $PSScriptRoot '..' 'scripts' 'ledger.ps1')).Path
    $script:Secret = 'password=Hunter2abc'
    $script:PreviousHome = $env:FEATURE_COACH_HOME
    $script:PreviousToday = $env:FEATURE_COACH_TODAY

    function Invoke-Ledger {
        param([string]$Command, [hashtable]$With = @{})
        $env:FEATURE_COACH_TODAY = $script:Today
        & $script:Ledger $Command @With | ConvertFrom-Json -AsHashtable
    }

    function New-Row {
        param([string]$Fingerprint = 'lint-on-save-hook', [hashtable]$With = @{})
        $row = @{
            Fingerprint    = $Fingerprint
            Title          = 'Lint files as they are saved'
            Pattern        = 'Lint errors were found late, at commit time'
            Recommendation = 'Add a PostToolUse hook that runs the linter on edited files'
            Feature        = 'hooks'
        }
        foreach ($key in $With.Keys) { $row[$key] = $With[$key] }
        Invoke-Ledger add $row
    }

    # Arguments that make each command valid apart from the field under test.
    function Get-BaseArguments {
        param([string]$Command)
        switch ($Command) {
            'add' { @{ Fingerprint = 'other-row'; Title = 't'; Pattern = 'p'; Recommendation = 'r'; Feature = 'hooks' } }
            'edit' { @{ Fingerprint = 'lint-on-save-hook' } }
            'set-status' { @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed' } }
            'set-docs' { @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks' } }
        }
    }

    function Read-RawLedger { Get-Content -LiteralPath $script:File -Raw }

    function Invoke-LedgerCli {
        param([string[]]$Arguments)
        $errorFile = Join-Path $TestDrive "$(New-Guid).err"
        $stdout = & pwsh -NoProfile -File $script:Ledger @Arguments 2> $errorFile
        @{
            ExitCode = $LASTEXITCODE
            Stdout   = ($stdout -join "`n")
            Stderr   = [string](Get-Content -LiteralPath $errorFile -Raw)
        }
    }
}

AfterAll {
    $env:FEATURE_COACH_HOME = $script:PreviousHome
    $env:FEATURE_COACH_TODAY = $script:PreviousToday
}

Describe 'ledger.ps1' {
    BeforeEach {
        $script:CoachHome = Join-Path $TestDrive "$(New-Guid)"
        $script:File = Join-Path $script:CoachHome 'ledger.json'
        $script:Today = '2026-11-21'
        $env:FEATURE_COACH_HOME = $script:CoachHome
        $env:FEATURE_COACH_TODAY = $script:Today
    }

    Context 'add' {
        It 'creates an open row with a first-seen date' {
            $result = New-Row
            $result['action'] | Should -Be 'created'
            $result['item']['status'] | Should -Be 'open'
            $result['item']['seenCount'] | Should -Be 1
            $result['item']['firstSeen'] | Should -Be '2026-11-21'
            $result['item']['lastSeen'] | Should -Be '2026-11-21'
            $result['item']['statusChanged'] | Should -Be '2026-11-21'
            $result['item']['source'] | Should -Be 'insights'
        }

        It 'counts a repeat sighting instead of duplicating the row' {
            New-Row | Out-Null
            $script:Today = '2026-11-28'
            $result = New-Row
            $result['action'] | Should -Be 'updated'
            $result['item']['seenCount'] | Should -Be 2
            $result['item']['firstSeen'] | Should -Be '2026-11-21'
            $result['item']['lastSeen'] | Should -Be '2026-11-28'
            (Invoke-Ledger list)['items'].Count | Should -Be 1
        }

        It 'keeps the original <Field> on a repeat sighting' -ForEach @(
            @{ Field = 'title'; With = @{ Title = 'A different title' }; Kept = 'Lint files as they are saved' }
            @{ Field = 'pattern'; With = @{ Pattern = 'A different pattern' }; Kept = 'Lint errors were found late, at commit time' }
            @{ Field = 'recommendation'; With = @{ Recommendation = 'A different recommendation' }; Kept = 'Add a PostToolUse hook that runs the linter on edited files' }
            @{ Field = 'feature'; With = @{ Feature = 'skills' }; Kept = 'hooks' }
        ) {
            New-Row | Out-Null
            $result = New-Row -With $With
            $result['action'] | Should -Be 'updated'
            $result['item'][$Field] | Should -Be $Kept
        }

        It 'keeps the wording of a <_> row on a repeat sighting' -ForEach 'dismissed', 'adopted', 'snoozed' {
            New-Row | Out-Null
            $decision = @{ Fingerprint = 'lint-on-save-hook'; Status = $_ }
            if ($_ -eq 'snoozed') { $decision['Days'] = 30 }
            Invoke-Ledger set-status $decision | Out-Null
            $result = New-Row -With @{ Title = 'A different title'; Pattern = 'A different pattern'; Recommendation = 'A different recommendation'; Feature = 'skills' }
            $result['action'] | Should -Be 'suppressed'
            $result['item']['title'] | Should -Be 'Lint files as they are saved'
            $result['item']['pattern'] | Should -Be 'Lint errors were found late, at commit time'
            $result['item']['recommendation'] | Should -Be 'Add a PostToolUse hook that runs the linter on edited files'
            $result['item']['feature'] | Should -Be 'hooks'
        }

        It 'keeps a <_> row as it is and reports it as suppressed' -ForEach 'dismissed', 'adopted' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = $_ } | Out-Null
            $script:Today = '2026-11-22'
            $result = New-Row
            $result['action'] | Should -Be 'suppressed'
            $result['item']['status'] | Should -Be $_
            $result['item']['seenCount'] | Should -Be 2
        }

        It 'stores items as an array on disk even with one row' {
            New-Row | Out-Null
            Read-RawLedger | Should -Match '"items":\s*\['
        }

        It 'requires -<_>' -ForEach 'Fingerprint', 'Title', 'Pattern', 'Recommendation', 'Feature' {
            $row = @{ Fingerprint = 'a'; Title = 't'; Pattern = 'p'; Recommendation = 'r'; Feature = 'hooks' }
            $row.Remove($_)
            { Invoke-Ledger add $row } | Should -Throw "*needs -$_*"
        }

        It 'rejects a title that is only spaces' {
            { New-Row -With @{ Title = '   ' } } | Should -Throw '*-Title needs a value*'
        }

        It 'rejects a feature area it does not know' {
            { New-Row -With @{ Feature = 'banana' } } | Should -Throw '*Feature*'
        }

        It 'rejects a source it does not know' {
            { New-Row -With @{ Source = 'whatever' } } | Should -Throw '*Source*'
            { New-Row -With @{ Source = 'nudge' } } | Should -Throw '*Source*'
        }

        It 'stores the feature area and source in lower case' {
            $result = New-Row -With @{ Feature = 'Hooks'; Source = 'Manual' }
            $result['item']['feature'] | Should -BeExactly 'hooks'
            $result['item']['source'] | Should -BeExactly 'manual'
        }

        It 'rejects an option that belongs to another command' {
            { New-Row -With @{ DocsUrl = 'https://code.claude.com/docs/en/hooks' } } | Should -Throw '*does not take -DocsUrl*'
            { New-Row -With @{ Note = 'n' } } | Should -Throw '*does not take -Note*'
        }
    }

    Context 'fingerprints' {
        It 'accepts a slug of exactly 60 characters' {
            $slug = ('a' * 29) + '-' + ('b' * 30)
            (New-Row -Fingerprint $slug)['item']['fingerprint'] | Should -Be $slug
        }

        It 'rejects a slug of 61 characters, so long names cannot collide' {
            { New-Row -Fingerprint ('a' * 61) } | Should -Throw '*at most 60*'
        }

        It 'rejects <_> and suggests a slug' -ForEach 'Lint On Save', 'LINT', 'lint_on_save', 'lint--on-save', '-lint', 'café-hook' {
            { New-Row -Fingerprint $_ } | Should -Throw '*-Fingerprint must be*'
        }

        It 'names a usable slug in the error' {
            { New-Row -Fingerprint 'Lint On Save!' } | Should -Throw "*'lint-on-save'*"
        }
    }

    Context 'content guard' {
        It 'rejects a <Field> over 400 characters in <Command>' -ForEach $GuardedFields {
            New-Row | Out-Null
            $arguments = Get-BaseArguments $Command
            $arguments[$Field] = 'x' * 401
            { Invoke-Ledger $Command $arguments } | Should -Throw '*limit is 400*'
        }

        It 'rejects a credential in <Field> of <Command>' -ForEach $GuardedFields {
            New-Row | Out-Null
            $arguments = Get-BaseArguments $Command
            $arguments[$Field] = "see $script:Secret here"
            { Invoke-Ledger $Command $arguments } | Should -Throw '*secret*'
        }

        It 'accepts a field of exactly 400 characters' {
            (New-Row -With @{ Pattern = 'x' * 400 })['action'] | Should -Be 'created'
        }

        It 'rejects a <Name>' -ForEach $Leaks {
            { New-Row -With @{ Pattern = $Text } } | Should -Throw '*secret*'
        }

        It 'accepts ordinary prose: <_>' -ForEach $Prose {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        It 'rejects a placeholder-shaped password followed by <_>' -ForEach ([char[]]'/*}>-_=#@&+~|\^([{<$%') {
            { New-Row -With @{ Pattern = "Server=db;Pwd=<Fake9!Pass>$_ on the box" } } | Should -Throw '*secret*'
        }

        It 'rejects a connection password after <Name>' -ForEach @(
            @{ Name = 'a space'; Before = 'ran with ' }
            @{ Name = 'the start of the text'; Before = '' }
            @{ Name = 'the start of a line'; Before = "first line`n" }
            @{ Name = 'a double quote'; Before = 'conn "' }
            @{ Name = 'a single quote'; Before = "conn '" }
            @{ Name = 'a colon'; Before = 'conn:' }
            @{ Name = 'a comma'; Before = 'a,' }
            @{ Name = 'an equals sign'; Before = 'conn=' }
            @{ Name = 'a square bracket'; Before = 'see [' }
            @{ Name = 'a brace'; Before = 'see {' }
        ) {
            { New-Row -With @{ Pattern = "${Before}Pwd=hunterabc" } } | Should -Throw '*secret*'
        }

        # Not wanted, but accepted: the guard cannot tell these from a placeholder in prose.
        It 'accepts a password shaped like a whole placeholder, a known limit: <_>' -ForEach @(
            'Server=db;Pwd=<Fake9!Pass>;'
            'Server=db;Pwd=<Fake9!Pass>!'
            'Server=db;Pwd=****!'
            'Server=db;Pwd=<x>: realpass9;'
        ) {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        # Not wanted, but accepted: the first pattern does not reach these.
        It 'accepts a password the _pwd name rule misses, a known limit: <_>' -ForEach @(
            'dbPwd=Hunter2abc'
            'SAPWD=Hunter2abc'
            'DB_PW=Hunter2abc'
            'my_pwd_old=Hunter2abc'
            'db-pwd = Hunter2abc'
            'DB_PWD: "Hunter2abc"'
            'DB_PWD=Hunterabc'
            'DB_PWD=12345678'
            'DB_PWD=Hunte2a'
        ) {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        It 'accepts a name that only contains pat or pass: <_>' -ForEach @(
            'bypass=Hunter2abc'
            'compat=Hunter2abc'
            'x_passes=Hunter2abc'
            'x_pats=Hunter2abc'
        ) {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        # Not wanted, but accepted: a quote after a placeholder is taken to end the value.
        It 'accepts a connection password that goes on after a placeholder and a quote, a known limit: <_>' -ForEach @(
            'Server=db;Pwd=<abc>"def9xyz;'
            'Server=db;Pwd=****"def9xyz;'
            'Server=db;Pwd=<abc>."def9xyz;'
            'Server=db;Pwd=****)"def9xyz;'
        ) {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        # Not wanted, but accepted: white space beside the equals sign defeats the Pwd= pattern.
        It 'accepts a connection password the Pwd= rule misses, a known limit: <_>' -ForEach @(
            'Server=db;Pwd =hunterabc;'
            'Server=db;Pwd= hunterabc;'
        ) {
            (New-Row -With @{ Pattern = $_ })['action'] | Should -Be 'created'
        }

        It 'writes nothing when the guard rejects a row' {
            { New-Row -With @{ Pattern = $script:Secret } } | Should -Throw
            Test-Path -LiteralPath $script:File | Should -BeFalse
        }
    }

    Context 'set-status' {
        It 'snoozes until a future date and suppresses repeats until then' {
            New-Row | Out-Null
            $snoozed = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' }
            $snoozed['item']['status'] | Should -Be 'snoozed'
            $snoozed['item']['snoozeUntil'] | Should -Be '2026-12-21'
            $script:Today = '2026-12-20'
            (New-Row)['action'] | Should -Be 'suppressed'
        }

        It 'reopens a snoozed row when it is listed on or after the date, and saves that' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' } | Out-Null
            $script:Today = '2026-12-21'
            $listed = Invoke-Ledger list
            $listed['items'][0]['status'] | Should -Be 'open'
            $listed['items'][0]['snoozeUntil'] | Should -BeNullOrEmpty
            $onDisk = Read-RawLedger | ConvertFrom-Json -AsHashtable
            $onDisk['items'][0]['status'] | Should -Be 'open'
        }

        It 'reopens a snoozed row when it is seen again after the date' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' } | Out-Null
            $script:Today = '2026-12-22'
            $result = New-Row
            $result['action'] | Should -Be 'updated'
            $result['item']['status'] | Should -Be 'open'
        }

        It 'clears the snooze date when a snoozed row is given another status' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' } | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed' }
            $result['item']['snoozeUntil'] | Should -BeNullOrEmpty
            $script:Today = '2027-01-01'
            (Invoke-Ledger list)['items'][0]['status'] | Should -Be 'dismissed'
        }

        It 'snoozes for a number of days from today' {
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 }
            $result['item']['snoozeUntil'] | Should -Be '2026-12-21'
        }

        It 'rejects both a date and a day count' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30; Until = '2026-12-21' } } | Should -Throw '*not both*'
        }

        It 'snoozes for <Days> days, the <Which> allowed' -ForEach @(
            @{ Days = 1; Which = 'fewest'; Until = '2026-11-22' }
            @{ Days = 3650; Which = 'most'; Until = '2036-11-18' }
        ) {
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = $Days }
            $result['item']['snoozeUntil'] | Should -Be $Until
        }

        It 'rejects a day count of <_>' -ForEach 0, -5, 3651, 4000, 10000, 1.5, 2.5, 'ten', ' ' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = $_ } } | Should -Throw '*Days*'
        }

        It 'snoozes until the last date a day count could reach' {
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2036-11-18' }
            $result['item']['snoozeUntil'] | Should -Be '2036-11-18'
        }

        It 'rejects a snooze date further away than a day count could reach: <_>' -ForEach '2036-11-19', '9999-12-31' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = $_ } } | Should -Throw '*no later than 2036-11-18*'
        }

        It 'counts snooze days in the Gregorian calendar whatever calendar the culture uses' {
            New-Row | Out-Null
            $previous = [cultureinfo]::CurrentCulture
            try {
                [cultureinfo]::CurrentCulture = [cultureinfo]::GetCultureInfo('th-TH')
                $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 }
            }
            finally { [cultureinfo]::CurrentCulture = $previous }
            $result['item']['snoozeUntil'] | Should -Be '2026-12-21'
        }

        It 'caps a snooze date in the Gregorian calendar whatever calendar the culture uses' {
            New-Row | Out-Null
            $previous = [cultureinfo]::CurrentCulture
            try {
                [cultureinfo]::CurrentCulture = [cultureinfo]::GetCultureInfo('th-TH')
                { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2036-11-19' } } | Should -Throw '*no later than 2036-11-18*'
                $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2036-11-18' }
            }
            finally { [cultureinfo]::CurrentCulture = $previous }
            $result['item']['snoozeUntil'] | Should -Be '2036-11-18'
        }

        It 'snoozes until a date near the end of the calendar, where the cap would overflow' {
            $script:Today = '9995-01-01'
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '9999-12-31' }
            $result['item']['snoozeUntil'] | Should -Be '9999-12-31'
        }

        It 'snoozes for a few days near the end of the calendar' {
            $script:Today = '9995-01-01'
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 }
            $result['item']['snoozeUntil'] | Should -Be '9995-01-31'
        }

        It 'rejects a day count that runs past the end of the calendar, in its own words' {
            $script:Today = '9995-01-01'
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 3650 } } | Should -Throw 'ledger: -Days must give a date no later than 9999-12-31.'
        }

        It 'snoozes for exactly the days left in the calendar, and not one more' {
            $script:Today = '9999-12-01'
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 31 } } | Should -Throw '*no later than 9999-12-31*'
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 }
            $result['item']['snoozeUntil'] | Should -Be '9999-12-31'
        }

        It 'skips the cap with one day fewer than the cap left in the calendar' {
            $script:Today = [datetime]::MaxValue.Date.AddDays(-3649).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '9999-12-31' }
            $result['item']['snoozeUntil'] | Should -Be '9999-12-31'
        }

        It 'still applies the cap with one day more than the cap left in the calendar' {
            $script:Today = [datetime]::MaxValue.Date.AddDays(-3651).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '9999-12-31' } } | Should -Throw '*no later than 9999-12-30*'
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '9999-12-30' }
            $result['item']['snoozeUntil'] | Should -Be '9999-12-30'
        }

        It 'rejects a day count for a status other than snoozed' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Days = 30 } } | Should -Throw '*only with -Status snoozed*'
        }

        It 'requires a date to snooze' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed' } } | Should -Throw '*needs -Until*'
        }

        It 'rejects a snooze date of <_>' -ForEach '2026-11-21', '2026-11-20' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = $_ } } | Should -Throw '*after 2026-11-21*'
        }

        It 'rejects a malformed snooze date: <_>' -ForEach 'next month', '2026-13-01', '21-12-2026' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = $_ } } | Should -Throw '*yyyy-MM-dd*'
        }

        It 'rejects -Until for a status other than snoozed' {
            New-Row | Out-Null
            { Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Until = '2026-12-21' } } | Should -Throw '*only with -Status snoozed*'
        }

        It 'stores the status in lower case however it is typed' {
            New-Row | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'Dismissed' }
            $result['item']['status'] | Should -BeExactly 'dismissed'
        }

        It 'records a note and the date the status changed' {
            New-Row | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Note = 'Handled by a pre-push check' }
            $result['item']['note'] | Should -Be 'Handled by a pre-push check'
            $result['item']['statusChanged'] | Should -Be '2026-11-25'
        }

        It 'keeps an earlier note when the status changes without one' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Note = 'Not for me' } | Out-Null
            $result = Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'open' }
            $result['item']['note'] | Should -Be 'Not for me'
        }

        It 'fails for a fingerprint that is not in the ledger' {
            { Invoke-Ledger set-status @{ Fingerprint = 'nope'; Status = 'dismissed' } } | Should -Throw "*no row with fingerprint 'nope'*"
        }
    }

    Context 'edit' {
        It 'corrects only the fields it is given' {
            New-Row | Out-Null
            $result = Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Title = 'Lint on save'; Feature = 'skills' }
            $result['item']['title'] | Should -Be 'Lint on save'
            $result['item']['feature'] | Should -Be 'skills'
            $result['item']['pattern'] | Should -Be 'Lint errors were found late, at commit time'
            $result['item']['seenCount'] | Should -Be 1
        }

        It 'replaces a note' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Note = 'Old reason' } | Out-Null
            (Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Note = 'New reason' })['item']['note'] | Should -Be 'New reason'
        }

        It 'needs at least one field to change' {
            New-Row | Out-Null
            { Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook' } } | Should -Throw '*at least one*'
        }
    }

    Context 'remove' {
        It 'deletes the row so it can be recorded afresh' {
            New-Row | Out-Null
            New-Row -Fingerprint 'keep-me' | Out-Null
            (Invoke-Ledger remove @{ Fingerprint = 'lint-on-save-hook' })['action'] | Should -Be 'removed'
            $listed = Invoke-Ledger list
            $listed['items'].Count | Should -Be 1
            $listed['items'][0]['fingerprint'] | Should -Be 'keep-me'
            (New-Row)['action'] | Should -Be 'created'
        }

        It 'fails for a fingerprint that is not in the ledger' {
            { Invoke-Ledger remove @{ Fingerprint = 'nope' } } | Should -Throw '*no row*'
        }

        It 'refuses to delete a <_> row, which would forget the decision' -ForEach 'dismissed', 'adopted', 'snoozed' {
            New-Row | Out-Null
            $decision = @{ Fingerprint = 'lint-on-save-hook'; Status = $_ }
            if ($_ -eq 'snoozed') { $decision['Days'] = 30 }
            Invoke-Ledger set-status $decision | Out-Null
            { Invoke-Ledger remove @{ Fingerprint = 'lint-on-save-hook' } } | Should -Throw '*could be suggested again*'
            { Invoke-Ledger remove @{ Fingerprint = 'lint-on-save-hook' } } | Should -Throw '*only the user can reopen*'
            (Invoke-Ledger list)['items'][0]['status'] | Should -Be $_
        }

        It 'deletes a decided row once the user has reopened it' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed' } | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'open' } | Out-Null
            (Invoke-Ledger remove @{ Fingerprint = 'lint-on-save-hook' })['action'] | Should -Be 'removed'
        }
    }

    Context 'list' {
        It 'returns an empty ledger before anything is added' {
            $listed = Invoke-Ledger list
            $listed['items'].Count | Should -Be 0
            $listed['counts']['open'] | Should -Be 0
        }

        It 'filters by status and reports counts for every status' {
            New-Row -Fingerprint 'a' | Out-Null
            New-Row -Fingerprint 'b' | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'b'; Status = 'dismissed' } | Out-Null
            $listed = Invoke-Ledger list @{ Status = 'open' }
            $listed['items'].Count | Should -Be 1
            $listed['items'][0]['fingerprint'] | Should -Be 'a'
            $listed['counts']['open'] | Should -Be 1
            $listed['counts']['dismissed'] | Should -Be 1
            $listed['counts']['adopted'] | Should -Be 0
            $listed['counts']['snoozed'] | Should -Be 0
        }

        It 'puts the most frequently seen open row first, against alphabetical order' {
            New-Row -Fingerprint 'aaa-rare' | Out-Null
            New-Row -Fingerprint 'zzz-common' | Out-Null
            $script:Today = '2026-11-22'
            New-Row -Fingerprint 'zzz-common' | Out-Null
            (Invoke-Ledger list)['items'].ForEach({ $_['fingerprint'] }) | Should -Be 'zzz-common', 'aaa-rare'
        }

        It 'lists open rows before decided ones' {
            New-Row -Fingerprint 'aaa-dismissed' | Out-Null
            $script:Today = '2026-11-22'
            New-Row -Fingerprint 'aaa-dismissed' | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'aaa-dismissed'; Status = 'dismissed' } | Out-Null
            New-Row -Fingerprint 'zzz-open' | Out-Null
            (Invoke-Ledger list)['items'].ForEach({ $_['fingerprint'] }) | Should -Be 'zzz-open', 'aaa-dismissed'
        }
    }

    Context 'revisions' {
        BeforeEach {
            New-Row | Out-Null
            $script:Revise = @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Recommendation = 'A corrected recommendation' }
        }

        It 'starts a new row with no revision' {
            $result = Invoke-Ledger list
            $result['items'][0].Contains('revised') | Should -BeTrue
            $result['items'][0]['revised'] | Should -BeNullOrEmpty
        }

        It 'records the day a recommendation is changed by set-docs' {
            $script:Today = '2026-11-25'
            (Invoke-Ledger set-docs $script:Revise)['item']['revised'] | Should -Be '2026-11-25'
        }

        It 'records no revision when set-docs <Name>' -ForEach @(
            @{ Name = 'sends no recommendation'; Extra = @{} }
            @{ Name = 'sends the same recommendation'; Extra = @{ Recommendation = 'Add a PostToolUse hook that runs the linter on edited files' } }
        ) {
            $result = Invoke-Ledger set-docs (@{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks' } + $Extra)
            $result['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'counts a change of letter case as a revision' {
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Recommendation = 'add a PostToolUse hook that runs the linter on edited files' }
            $result['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'keeps the day of the last revision when a later check changes nothing' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs $script:Revise
            $result['item']['revised'] | Should -Be '2026-11-21'
            $result['item']['docsVerified'] | Should -Be '2026-11-25'
        }

        It 'records no revision when the update is refused' {
            $row = @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed' }
            Invoke-Ledger set-status $row | Out-Null
            Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Flag = 'Look again' } | Out-Null
            Invoke-Ledger set-status $row | Out-Null
            $result = Invoke-Ledger set-docs ($script:Revise + @{ Flag = 'Look once more' })
            $result['flagRefused'] | Should -BeTrue
            $result['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'records a revision on a snoozed row and keeps it while the row stays snoozed' {
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 } | Out-Null
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-12-21'
            $result = Invoke-Ledger list
            $result['items'][0]['status'] | Should -Be 'open'
            $result['items'][0]['revised'] | Should -Be '2026-11-21'
        }

        It 'clears the revision when the user decides <_>' -ForEach 'adopted', 'dismissed', 'snoozed' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $decision = @{ Fingerprint = 'lint-on-save-hook'; Status = $_ }
            if ($_ -eq 'snoozed') { $decision['Days'] = 30 }
            (Invoke-Ledger set-status $decision)['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'keeps the revision when the user reopens the row' {
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 } | Out-Null
            Invoke-Ledger set-docs $script:Revise | Out-Null
            (Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'open' })['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'clears the revision when the user corrects the recommendation' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            (Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Recommendation = 'My own wording' })['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'keeps the revision when <Name> changes' -ForEach @(
            @{ Name = 'the title'; With = @{ Title = 'A new title' } }
            @{ Name = 'the feature area'; With = @{ Feature = 'skills' } }
            @{ Name = 'the note'; With = @{ Note = 'A note' } }
        ) {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            (Invoke-Ledger edit (@{ Fingerprint = 'lint-on-save-hook' } + $With))['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'keeps the revision on a repeat sighting' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            (New-Row)['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'keeps an earlier revision when a later check sends <Name>' -ForEach @(
            @{ Name = 'no recommendation'; Extra = @{} }
            @{ Name = 'a flag alone'; Extra = @{ Flag = 'Look again' } }
        ) {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs (@{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks' } + $Extra)
            $result['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'records no revision for a flag sent alone' {
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Flag = 'Look again' }
            $result['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'records a revision sent with a flag' {
            $result = Invoke-Ledger set-docs ($script:Revise + @{ Flag = 'A better feature exists' })
            $result['item']['revised'] | Should -Be '2026-11-21'
            $result['item']['flag'] | Should -Be 'A better feature exists'
        }

        It 'moves the date when a later check revises the recommendation again' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Recommendation = 'A second correction' }
            $result['item']['revised'] | Should -Be '2026-11-25'
        }

        It 'keeps an earlier revision when a later update is refused' {
            $aside = @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 }
            Invoke-Ledger set-status $aside | Out-Null
            Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Flag = 'Look again' } | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' } | Out-Null
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Recommendation = 'A second correction'; Flag = 'Look once more' }
            $result['flagRefused'] | Should -BeTrue
            $result['item']['revised'] | Should -Be '2026-11-21'
            $result['item']['recommendation'] | Should -Be 'A corrected recommendation'
        }

        It 'keeps the revision on a repeat sighting of a snoozed row' {
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Days = 30 } | Out-Null
            Invoke-Ledger set-docs $script:Revise | Out-Null
            $script:Today = '2026-11-25'
            $result = New-Row
            $result['action'] | Should -Be 'suppressed'
            $result['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'counts a change only of an invisible character as a revision' {
            $softHyphen = [string][char]0x00AD
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Recommendation = "Add a PostToolUse hook that runs the lin${softHyphen}ter on edited files" }
            $result['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'clears the revision when an edit changes only <Name>' -ForEach @(
            @{ Name = 'letter case'; Text = 'a corrected recommendation' }
            @{ Name = 'an invisible character'; Text = "A corrected recom$([char]0x00AD)mendation" }
        ) {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            (Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Recommendation = $Text })['item']['revised'] | Should -BeNullOrEmpty
        }

        It 'keeps the revision when an edit gives the recommendation it already has' {
            Invoke-Ledger set-docs $script:Revise | Out-Null
            (Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Recommendation = 'A corrected recommendation' })['item']['revised'] | Should -Be '2026-11-21'
        }

        It 'reads a row written before revisions were recorded, and records one on it' {
            $raw = Read-RawLedger
            $old = $raw -replace ',\s*"revised":\s*null', ''
            $old | Should -Not -Match 'revised'
            Set-Content -LiteralPath $script:File -Value $old -NoNewline
            (Invoke-Ledger list)['items'][0]['fingerprint'] | Should -Be 'lint-on-save-hook'
            (Invoke-Ledger set-docs $script:Revise)['item']['revised'] | Should -Be '2026-11-21'
        }
    }

    Context 'set-docs' {
        It 'records the docs link, the verification date and a revised recommendation' {
            New-Row | Out-Null
            $script:Today = '2026-12-05'
            $result = Invoke-Ledger set-docs @{
                Fingerprint    = 'lint-on-save-hook'
                DocsUrl        = 'https://code.claude.com/docs/en/hooks'
                Recommendation = 'Use a PostToolUse hook with an Edit matcher'
            }
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks'
            $result['item']['docsVerified'] | Should -Be '2026-12-05'
            $result['item']['recommendation'] | Should -Be 'Use a PostToolUse hook with an Edit matcher'
        }

        It 'flags a dismissed row for another look without reopening it' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed'; Note = 'Too fiddly' } | Out-Null
            $result = Invoke-Ledger set-docs @{
                Fingerprint = 'lint-on-save-hook'
                DocsUrl     = 'https://code.claude.com/docs/en/hooks'
                Flag        = 'Hooks can now be scoped to one file type'
            }
            $result['item']['flag'] | Should -Be 'Hooks can now be scoped to one file type'
            $result['item']['status'] | Should -Be 'dismissed'
            $result['item']['note'] | Should -Be 'Too fiddly'
        }

        It 'clears the flag once the user decides again' {
            New-Row | Out-Null
            Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; Flag = 'Look again' } | Out-Null
            (Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'dismissed' })['item']['flag'] | Should -BeNullOrEmpty
        }

        It 'rejects <_>' -ForEach @(
            'http://code.claude.com/docs/en/hooks'
            'file:///etc/passwd'
            'https://example.com/docs'
            'https://code.claude.com.example.net/docs'
            'https://notclaude.com/docs'
            'https://user:pw@code.claude.com/docs'
            'https://code.claude.com/docs/en/hooks?ref=abc'
            "https://code.claude.com/docs/en/hooks`nextra text"
            'https://code.claude.com/docs/en/hooks extra'
            'not a link'
        ) {
            New-Row | Out-Null
            { Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = $_ } } | Should -Throw '*official docs*'
        }

        It 'rejects a docs link over 400 characters' {
            New-Row | Out-Null
            $long = 'https://code.claude.com/docs/' + ('a' * 400)
            { Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = $long } } | Should -Throw '*limit is 400*'
        }

        It 'accepts <_>' -ForEach 'https://claude.com/docs/plugins/admin', 'https://support.claude.com/en/articles/1', 'https://code.claude.com/docs/en/hooks#matchers' {
            New-Row | Out-Null
            (Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = $_ })['item']['docsUrl'] | Should -Be $_
        }
    }

    Context 'dates' {
        It 'uses today when no date is given' {
            $env:FEATURE_COACH_TODAY = $null
            $result = & $script:Ledger add -Fingerprint a -Title t -Pattern p -Recommendation r -Feature hooks |
                ConvertFrom-Json -AsHashtable
            $result['item']['firstSeen'] | Should -Be ([datetime]::Now.ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture))
        }

        It 'writes a Gregorian date whatever calendar the culture uses' {
            $previous = [cultureinfo]::CurrentCulture
            try {
                [cultureinfo]::CurrentCulture = [cultureinfo]::GetCultureInfo('th-TH')
                $env:FEATURE_COACH_TODAY = $null
                $result = & $script:Ledger add -Fingerprint a -Title t -Pattern p -Recommendation r -Feature hooks |
                    ConvertFrom-Json -AsHashtable
            }
            finally { [cultureinfo]::CurrentCulture = $previous }
            $result['item']['firstSeen'] | Should -Be ([datetime]::Now.ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture))
        }

        It 'rejects a malformed FEATURE_COACH_TODAY' {
            $script:Today = 'tomorrow'
            { Invoke-Ledger list } | Should -Throw '*yyyy-MM-dd*'
        }
    }

    Context 'storage' {
        BeforeEach {
            New-Item -ItemType Directory -Path (Split-Path -Parent $script:File) -Force | Out-Null
        }

        It 'refuses a ledger written by a newer schema' {
            Set-Content -LiteralPath $script:File -Value '{ "schemaVersion": 2, "items": [] }'
            { Invoke-Ledger list } | Should -Throw '*schemaVersion*'
        }

        It 'explains how to recover when the file is <Name>' -ForEach @(
            @{ Name = 'not JSON'; Content = 'not json' }
            @{ Name = 'empty'; Content = '' }
            @{ Name = 'cut short'; Content = '{ "schemaVersion": 1, "items": [ { "fingerprint": "a"' }
        ) {
            Set-Content -LiteralPath $script:File -Value $Content -NoNewline
            { Invoke-Ledger list } | Should -Throw '*not valid JSON*Move it aside*'
        }

        It 'refuses a file that is JSON but not a ledger: <_>' -ForEach @(
            '[]'
            '{ "schemaVersion": 1, "items": {} }'
            '{ "schemaVersion": 1, "items": [ "text" ] }'
            '{ "schemaVersion": 1, "items": [ { "status": "open" } ] }'
            '{ "schemaVersion": "1", "items": [] }'
            '{ "schemaVersion": true, "items": [] }'
            '{ "schemaVersion": 1, "items": [ { "fingerprint": "a", "seenCount": "many" } ] }'
        ) {
            Set-Content -LiteralPath $script:File -Value $_
            { Invoke-Ledger list } | Should -Throw '*not a Feature Coach ledger*'
        }

        It 'keeps fields it does not know about, at any depth' {
            $content = '{ "schemaVersion": 1, "owner": "kept", "items": [ { "fingerprint": "a", "status": "open", "seenCount": 1, ' +
                '"custom": { "l1": { "l2": { "l3": { "l4": { "l5": { "l6": { "l7": { "l8": { "l9": [ 1, { "deep": true } ] } } } } } } } } } } ] }'
            Set-Content -LiteralPath $script:File -Value $content
            Invoke-Ledger set-status @{ Fingerprint = 'a'; Status = 'dismissed' } | Out-Null
            $onDisk = Read-RawLedger | ConvertFrom-Json -AsHashtable -Depth 50
            $onDisk['owner'] | Should -Be 'kept'
            $onDisk['items'][0]['status'] | Should -Be 'dismissed'
            $onDisk['items'][0]['custom']['l1']['l2']['l3']['l4']['l5']['l6']['l7']['l8']['l9'][1]['deep'] | Should -BeTrue
        }

        It 'keeps text that looks like a timestamp exactly as written' {
            New-Row -With @{ Title = '2026-11-21T10:00:00+02:00' } | Out-Null
            New-Row -Fingerprint 'second-row' | Out-Null
            Read-RawLedger | Should -Match ([regex]::Escape('"2026-11-21T10:00:00+02:00"'))
        }

        It 'keeps no backup copy, which could hold text the user removed' {
            New-Row -Fingerprint 'first' | Out-Null
            New-Row -Fingerprint 'second' | Out-Null
            (Get-ChildItem -LiteralPath $script:CoachHome -File).Name | Sort-Object | Should -Be 'ledger.json', 'ledger.json.lock'
        }

        It 'clears a temp file left behind by a write that died' {
            New-Row -Fingerprint 'first' | Out-Null
            $orphan = "$script:File.999.0123abcd.tmp"
            Set-Content -LiteralPath $orphan -Value 'MARKER-ORPHAN'
            New-Row -Fingerprint 'second' | Out-Null
            Test-Path -LiteralPath $orphan | Should -BeFalse
        }

        It 'leaves the old ledger and no temp file when a write fails' -Skip:(-not $IsMacOS) {
            New-Row -Fingerprint 'first' | Out-Null
            $before = Read-RawLedger
            # An immutable file can be read but not replaced, so the write fails at its last step.
            & chflags uchg $script:File
            try { { New-Row -Fingerprint 'second' } | Should -Throw }
            finally { & chflags nouchg $script:File }
            Get-ChildItem -LiteralPath $script:CoachHome -Filter '*.tmp' | Should -BeNullOrEmpty
            Read-RawLedger | Should -BeExactly $before
        }

        It 'explains when the ledger folder is a file' {
            $env:FEATURE_COACH_HOME = Join-Path $TestDrive "file-$(New-Guid)"
            Set-Content -LiteralPath $env:FEATURE_COACH_HOME -Value 'x'
            { New-Row } | Should -Throw '*is a file*'
        }

        It 'leaves no temporary files behind' {
            New-Row -Fingerprint 'first' | Out-Null
            New-Row -Fingerprint 'second' | Out-Null
            Get-ChildItem -LiteralPath (Split-Path -Parent $script:File) -Filter '*.tmp' | Should -BeNullOrEmpty
        }

        It 'keeps every row when several processes write at once' {
            New-Row -Fingerprint 'seed' | Out-Null
            $ledger = $script:Ledger
            1..8 | ForEach-Object -ThrottleLimit 8 -Parallel {
                & pwsh -NoProfile -File $using:ledger add -Fingerprint "row-$_" -Title t -Pattern p -Recommendation r -Feature hooks | Out-Null
            }
            $listed = Invoke-Ledger list
            $listed['items'].Count | Should -Be 9
            ($listed['items'].ForEach({ $_['fingerprint'] }) | Sort-Object) | Should -Be (@('seed') + (1..8 | ForEach-Object { "row-$_" }) | Sort-Object)
        }

        It 'uses FEATURE_COACH_HOME when no ledger path is given' {
            $previous = $env:FEATURE_COACH_HOME
            try {
                $env:FEATURE_COACH_HOME = Join-Path $TestDrive 'coach-home'
                $result = & $script:Ledger path | ConvertFrom-Json -AsHashtable
                $result['ledger'] | Should -Be (Join-Path $TestDrive 'coach-home' 'ledger.json')
                $result['home'] | Should -Be (Join-Path $TestDrive 'coach-home')
            }
            finally { $env:FEATURE_COACH_HOME = $previous }
        }

        It 'defaults to a folder under the home folder' {
            $previous = $env:FEATURE_COACH_HOME
            try {
                $env:FEATURE_COACH_HOME = $null
                $result = & $script:Ledger path | ConvertFrom-Json -AsHashtable
                $result['ledger'] | Should -Be (Join-Path $HOME '.claude' 'feature-coach' 'ledger.json')
            }
            finally { $env:FEATURE_COACH_HOME = $previous }
        }
    }

    Context 'counting sightings' {
        It 'counts a pattern once per day, so collecting a report twice does not inflate it' {
            New-Row | Out-Null
            $again = New-Row
            $again['action'] | Should -Be 'updated'
            $again['item']['seenCount'] | Should -Be 1
            $script:Today = '2026-11-22'
            (New-Row)['item']['seenCount'] | Should -Be 2
        }
    }

    Context 'second looks' {
        BeforeEach {
            New-Row | Out-Null
            $script:Row = @{ Fingerprint = 'lint-on-save-hook' }
            $script:Docs = @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks' }
        }

        It 'records a decline when a flagged <_> row is set aside again, then refuses further flags' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            $first = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' })
            $first['flagRefused'] | Should -BeFalse
            $first['item']['flag'] | Should -Be 'Look again'

            $script:Today = '2026-12-01'
            $kept = Invoke-Ledger set-status ($script:Row + $aside)
            $kept['item']['flag'] | Should -BeNullOrEmpty
            $kept['item']['flagDeclined'] | Should -Be '2026-12-01'

            $script:Today = '2026-12-09'
            $again = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look once more' })
            $again['flagRefused'] | Should -BeTrue
            $again['item']['flag'] | Should -BeNullOrEmpty
            $again['item']['status'] | Should -Be $_
            $again['item']['docsVerified'] | Should -Be '2026-12-09'
        }

        It 'does not use up the second look when a flagged open row is dismissed for the first time' {
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'A better feature exists' }) | Out-Null
            $dismissed = Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' })
            $dismissed['item']['flag'] | Should -BeNullOrEmpty
            $dismissed['item']['flagDeclined'] | Should -BeNullOrEmpty
            (Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Now built in' }))['item']['flag'] | Should -Be 'Now built in'
        }

        It 'does not record a decline when an unflagged row is dismissed' {
            (Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }))['item']['flagDeclined'] | Should -BeNullOrEmpty
        }

        It 'does not record a decline when an unflagged dismissed row is dismissed again' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            (Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }))['item']['flagDeclined'] | Should -BeNullOrEmpty
        }

        It 'records a decline when a flagged <From> row is set aside as <To>' -ForEach @(
            @{ From = 'dismissed'; To = 'snoozed' }
            @{ From = 'snoozed'; To = 'dismissed' }
        ) {
            $decisions = @{ dismissed = @{ Status = 'dismissed' }; snoozed = @{ Status = 'snoozed'; Days = 30 } }
            Invoke-Ledger set-status ($script:Row + $decisions[$From]) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            $result = Invoke-Ledger set-status ($script:Row + $decisions[$To])
            $result['item']['status'] | Should -Be $To
            $result['item']['flagDeclined'] | Should -Be '2026-11-21'
        }

        It 'does not record a decline when the user brings a flagged row back' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            $reopened = Invoke-Ledger set-status ($script:Row + @{ Status = 'open' })
            $reopened['item']['status'] | Should -Be 'open'
            $reopened['item']['flagDeclined'] | Should -BeNullOrEmpty
        }

        It 'keeps the flag on a reopened row, so the user sees what changed, until the next decision' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Hooks can now be scoped to one file type' }) | Out-Null
            $reopened = Invoke-Ledger set-status ($script:Row + @{ Status = 'open' })
            $reopened['item']['flag'] | Should -Be 'Hooks can now be scoped to one file type'
            (Invoke-Ledger list @{ Status = 'open' })['items'][0]['flag'] | Should -Be 'Hooks can now be scoped to one file type'
            $decided = Invoke-Ledger set-status ($script:Row + @{ Status = 'adopted' })
            $decided['item']['flag'] | Should -BeNullOrEmpty
            $decided['item']['flagDeclined'] | Should -BeNullOrEmpty
        }

        It 'still refuses flags after a declined row is reopened and set aside afresh' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'open' }) | Out-Null
            $afresh = Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' })
            $afresh['item']['flagDeclined'] | Should -Be '2026-11-21'
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Changed again' })
            $result['flagRefused'] | Should -BeTrue
            $result['item']['flag'] | Should -BeNullOrEmpty
        }

        It 'allows another second look when the user took the first one and later set the row aside' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'open' }) | Out-Null
            $aside = Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' })
            $aside['item']['flag'] | Should -BeNullOrEmpty
            $aside['item']['flagDeclined'] | Should -BeNullOrEmpty
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Changed again' })
            $result['flagRefused'] | Should -BeFalse
            $result['item']['flag'] | Should -Be 'Changed again'
        }

        It 'records only the date when a flag on a declined <_> row is refused' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks-guide'; Recommendation = 'Revised advice'; Flag = 'Why' }
            $result['flagRefused'] | Should -BeTrue
            $result['item']['flag'] | Should -BeNullOrEmpty
            $result['item']['recommendation'] | Should -Be 'Add a PostToolUse hook that runs the linter on edited files'
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks'
            $result['item']['docsVerified'] | Should -Be '2026-11-25'
        }

        It 'keeps the page behind a <_> row when a flag sent alone is refused' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/skills'; Flag = 'Skills now fit' }
            $result['flagRefused'] | Should -BeTrue
            $result['item']['flag'] | Should -BeNullOrEmpty
            $result['item']['status'] | Should -Be $_
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks'
            $result['item']['docsVerified'] | Should -Be '2026-11-25'
        }

        It 'takes a revision with no flag on a <_> row that has declined a second look' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Recommendation = 'A corrected recommendation' })
            $result['flagRefused'] | Should -BeFalse
            $result['item']['recommendation'] | Should -Be 'A corrected recommendation'
            $result['item']['status'] | Should -Be $_
            $result['item']['flagDeclined'] | Should -Be '2026-11-21'
            $result['item']['docsVerified'] | Should -Be '2026-11-25'
        }

        It 'takes a revised recommendation on a snoozed row and leaves it snoozed' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'snoozed'; Days = 30 }) | Out-Null
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Recommendation = 'A corrected recommendation' })
            $result['item']['recommendation'] | Should -Be 'A corrected recommendation'
            $result['item']['status'] | Should -Be 'snoozed'
            $result['item']['snoozeUntil'] | Should -Be '2026-12-21'
        }

        It 'leaves the flag, the page, the dates and the status of a flagged <_> row alone on edit' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger edit ($script:Row + @{ Title = 'A new title'; Feature = 'skills' })
            $result['item']['title'] | Should -Be 'A new title'
            $result['item']['feature'] | Should -Be 'skills'
            $result['item']['flag'] | Should -Be 'Look again'
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks'
            $result['item']['docsVerified'] | Should -Be '2026-11-21'
            $result['item']['status'] | Should -Be $_
            $result['item']['flagDeclined'] | Should -BeNullOrEmpty
            if ($_ -eq 'snoozed') { $result['item']['snoozeUntil'] | Should -Be '2026-12-21' }
        }

        It 'leaves the flag, the page and the docs date of a flagged open row alone on an edit of its title' {
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            $script:Today = '2026-11-25'
            $result = Invoke-Ledger edit ($script:Row + @{ Title = 'A new title' })
            $result['item']['title'] | Should -Be 'A new title'
            $result['item']['feature'] | Should -Be 'hooks'
            $result['item']['flag'] | Should -Be 'Look again'
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks'
            $result['item']['docsVerified'] | Should -Be '2026-11-21'
            $result['item']['status'] | Should -Be 'open'
        }

        It 'leaves a recorded decline on a <_> row alone on edit' -ForEach 'dismissed', 'snoozed' {
            $aside = if ($_ -eq 'snoozed') { @{ Status = 'snoozed'; Days = 30 } } else { @{ Status = 'dismissed' } }
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + $aside) | Out-Null
            $result = Invoke-Ledger edit ($script:Row + @{ Feature = 'skills' })
            $result['item']['flagDeclined'] | Should -Be '2026-11-21'
            $result['item']['status'] | Should -Be $_
            $result['item']['feature'] | Should -Be 'skills'
        }

        It 'takes a flag on a declined row the user has since adopted, because it is no longer set aside' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'adopted' }) | Out-Null
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/skills'; Flag = 'Skills now fit' }
            $result['flagRefused'] | Should -BeFalse
            $result['item']['flag'] | Should -Be 'Skills now fit'
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/skills'
            $result['item']['flagDeclined'] | Should -Not -BeNullOrEmpty
        }

        It 'applies a revision sent without a flag to a declined row, since no flag was refused' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            $result = Invoke-Ledger set-docs @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks-guide'; Recommendation = 'Use the renamed feature' }
            $result['flagRefused'] | Should -BeFalse
            $result['item']['recommendation'] | Should -Be 'Use the renamed feature'
            $result['item']['docsUrl'] | Should -Be 'https://code.claude.com/docs/en/hooks-guide'
        }

        It 'lets a declined row be flagged while the user has it open again' {
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' }) | Out-Null
            Invoke-Ledger set-status ($script:Row + @{ Status = 'open' }) | Out-Null
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Changed' })
            $result['flagRefused'] | Should -BeFalse
            $result['item']['flag'] | Should -Be 'Changed'
        }

        It 'keeps the recommendation and flag when set-docs is given neither' {
            Invoke-Ledger set-docs ($script:Docs + @{ Recommendation = 'Revised advice'; Flag = 'Why' }) | Out-Null
            $result = Invoke-Ledger set-docs $script:Docs
            $result['item']['recommendation'] | Should -Be 'Revised advice'
            $result['item']['flag'] | Should -Be 'Why'
        }

        It 'does not take a note, so the reason for a decision is never overwritten' {
            { Invoke-Ledger set-docs ($script:Docs + @{ Note = 'n' }) } | Should -Throw '*does not take -Note*'
        }
    }

    Context 'a snooze that has ended' {
        BeforeEach {
            New-Row | Out-Null
            $script:Row = @{ Fingerprint = 'lint-on-save-hook' }
            $script:Docs = @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks' }
            $script:Snooze = $script:Row + @{ Status = 'snoozed'; Until = '2026-12-21' }
            Invoke-Ledger set-status $script:Snooze | Out-Null
        }

        It 'is open to set-docs, which takes a flag even after a declined second look' {
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            (Invoke-Ledger set-status $script:Snooze)['item']['flagDeclined'] | Should -Be '2026-11-21'
            $script:Today = '2026-12-21'
            $result = Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Changed' })
            $result['flagRefused'] | Should -BeFalse
            $result['item']['flag'] | Should -Be 'Changed'
            $result['item']['status'] | Should -Be 'open'
            $result['item']['snoozeUntil'] | Should -BeNullOrEmpty
        }

        It 'is open to set-status, so dismissing it then is a first decision, not a decline' {
            Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Look again' }) | Out-Null
            $script:Today = '2026-12-22'
            $result = Invoke-Ledger set-status ($script:Row + @{ Status = 'dismissed' })
            $result['item']['status'] | Should -Be 'dismissed'
            $result['item']['flagDeclined'] | Should -BeNullOrEmpty
        }

        It 'is open to edit, which saves the reopening' {
            $script:Today = '2026-12-21'
            $result = Invoke-Ledger edit ($script:Row + @{ Title = 'Lint on save' })
            $result['item']['status'] | Should -Be 'open'
            $result['item']['statusChanged'] | Should -Be '2026-12-21'
            (Read-RawLedger | ConvertFrom-Json -AsHashtable)['items'][0]['status'] | Should -Be 'open'
        }

        It 'is open to remove' {
            $script:Today = '2026-12-21'
            (Invoke-Ledger remove $script:Row)['action'] | Should -Be 'removed'
        }

        It 'is still snoozed the day before' {
            $script:Today = '2026-12-20'
            { Invoke-Ledger remove $script:Row } | Should -Throw '*is snoozed*'
            (Invoke-Ledger set-docs ($script:Docs + @{ Flag = 'Early' }))['item']['status'] | Should -Be 'snoozed'
        }
    }

    Context 'blank and padded values' {
        It 'rejects a blank -<_> in edit' -ForEach 'Title', 'Pattern', 'Recommendation', 'Note' {
            New-Row | Out-Null
            { Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; $_ = '  ' } } | Should -Throw "*-$_ needs a value*"
            (Invoke-Ledger list)['items'][0]['title'] | Should -Be 'Lint files as they are saved'
        }

        It 'rejects a blank -<_> in set-docs' -ForEach 'Recommendation', 'Flag' {
            New-Row | Out-Null
            $arguments = @{ Fingerprint = 'lint-on-save-hook'; DocsUrl = 'https://code.claude.com/docs/en/hooks'; $_ = '' }
            { Invoke-Ledger set-docs $arguments } | Should -Throw "*-$_ needs a value*"
        }

        It 'trims spaces around a value' {
            (New-Row -With @{ Title = '  Lint on save  ' })['item']['title'] | Should -BeExactly 'Lint on save'
        }
    }

    Context 'taking text out' {
        It 'leaves no trace of a removed row in any file' {
            New-Row -With @{ Pattern = 'MARKER-TO-REMOVE' } | Out-Null
            New-Row -Fingerprint 'other' | Out-Null
            Invoke-Ledger remove @{ Fingerprint = 'lint-on-save-hook' } | Out-Null
            Get-ChildItem -LiteralPath $script:CoachHome -File | ForEach-Object {
                Get-Content -LiteralPath $_.FullName -Raw | Should -Not -Match 'MARKER-TO-REMOVE'
            }
        }

        It 'leaves no trace of edited-out text in any file' {
            New-Row -With @{ Pattern = 'MARKER-TO-EDIT' } | Out-Null
            New-Row -Fingerprint 'other' | Out-Null
            Invoke-Ledger edit @{ Fingerprint = 'lint-on-save-hook'; Pattern = 'Clean wording' } | Out-Null
            Get-ChildItem -LiteralPath $script:CoachHome -File | ForEach-Object {
                Get-Content -LiteralPath $_.FullName -Raw | Should -Not -Match 'MARKER-TO-EDIT'
            }
        }
    }

    Context 'files' {
        It 'creates nothing when an absent ledger is listed' {
            (Invoke-Ledger list)['items'].Count | Should -Be 0
            Test-Path -LiteralPath $script:CoachHome | Should -BeFalse
        }

        It 'does not rewrite the ledger when listing changes nothing' {
            New-Row | Out-Null
            $before = (Get-Item -LiteralPath $script:File).LastWriteTimeUtc
            Start-Sleep -Milliseconds 100
            Invoke-Ledger list | Out-Null
            (Get-Item -LiteralPath $script:File).LastWriteTimeUtc | Should -Be $before
        }

        It 'writes UTF-8 without a byte order mark' {
            New-Row | Out-Null
            [System.IO.File]::ReadAllBytes($script:File)[0] | Should -Be 0x7B
        }

        It 'keeps the ledger and its folder private to the owner' -Skip:$IsWindows {
            New-Row -Fingerprint 'first' | Out-Null
            New-Row -Fingerprint 'second' | Out-Null
            $ownerOnly = [System.IO.UnixFileMode]'UserRead, UserWrite'
            (Get-Item -LiteralPath $script:File).UnixFileMode | Should -Be $ownerOnly
            (Get-Item -LiteralPath $script:CoachHome).UnixFileMode | Should -Be ([System.IO.UnixFileMode]'UserRead, UserWrite, UserExecute')
        }

        It 'keeps text it does not own exactly, including spaces and non-ASCII' {
            New-Item -ItemType Directory -Path $script:CoachHome | Out-Null
            $content = '{ "schemaVersion": 1, "items": [ { "fingerprint": "a", "status": "open", "custom": "  spaced — café  " } ] }'
            Set-Content -LiteralPath $script:File -Value $content -Encoding utf8NoBOM
            Invoke-Ledger set-status @{ Fingerprint = 'a'; Status = 'dismissed' } | Out-Null
            Read-RawLedger | Should -Match ([regex]::Escape('"  spaced — café  "'))
        }

        It 'lists a row with an unknown status after the known ones' {
            New-Item -ItemType Directory -Path $script:CoachHome | Out-Null
            $content = '{ "schemaVersion": 1, "items": [ { "fingerprint": "odd", "status": "weird", "seenCount": 9 }, { "fingerprint": "known", "status": "dismissed", "seenCount": 1 } ] }'
            Set-Content -LiteralPath $script:File -Value $content
            (Invoke-Ledger list)['items'].ForEach({ $_['fingerprint'] }) | Should -Be 'known', 'odd'
        }

        It 'stamps the date a snooze ended' {
            New-Row | Out-Null
            Invoke-Ledger set-status @{ Fingerprint = 'lint-on-save-hook'; Status = 'snoozed'; Until = '2026-12-21' } | Out-Null
            $script:Today = '2026-12-25'
            (Invoke-Ledger list)['items'][0]['statusChanged'] | Should -Be '2026-12-25'
        }
    }

    Context 'rules' {
        It 'prints the rules the skills follow' {
            (& $script:Ledger rules) -join "`n" | Should -Match '# The Feature Coach ledger'
        }

        It 'takes no options' {
            { & $script:Ledger rules -Status open } | Should -Throw '*does not take -Status*'
        }
    }

    Context 'command line' {
        It 'prints one JSON document and exits 0 on success' {
            $run = Invoke-LedgerCli 'add', '-Fingerprint', 'a', '-Title', 'A title with spaces',
            '-Pattern', 'p', '-Recommendation', 'r', '-Feature', 'hooks'
            $run.ExitCode | Should -Be 0
            ($run.Stdout | ConvertFrom-Json -AsHashtable)['item']['title'] | Should -Be 'A title with spaces'
        }

        It 'prints nothing to stdout, explains on stderr and exits non-zero on bad input' {
            $run = Invoke-LedgerCli 'set-status', '-Fingerprint', 'nope', '-Status', 'dismissed'
            $run.ExitCode | Should -Not -Be 0
            $run.Stdout | Should -BeNullOrEmpty
            $run.Stderr | Should -Match "no row with fingerprint 'nope'"
        }

        It 'exits non-zero for a command it does not know' {
            (Invoke-LedgerCli 'explode').ExitCode | Should -Not -Be 0
        }
    }
}
