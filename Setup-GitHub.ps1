#requires -Version 5.1
# Run as the Windows user who will use Git. No passwords or tokens are needed here.
[CmdletBinding()]
param([string]$Username, [string]$OldUsername, [string]$CommitName, [string]$CommitEmail)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program $($Arguments[0]) failed (exit $LASTEXITCODE)." }
}

function Install-IfMissing([string]$Exe, [string]$Package) {
    if (Get-Command $Exe -CommandType Application -ErrorAction SilentlyContinue) { return }
    if (!(Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        throw 'Install or update App Installer from Microsoft Store, then reopen PowerShell and rerun.'
    }
    Invoke-Checked winget.exe @('install','--exact','--id',$Package,'--source','winget')
    $env:Path = $env:Path + ';' + [Environment]::GetEnvironmentVariable('Path','Machine') +
        ';' + [Environment]::GetEnvironmentVariable('Path','User')
    if (!(Get-Command $Exe -CommandType Application -ErrorAction SilentlyContinue)) {
        throw "Cannot find $Exe after installation. Reopen PowerShell and rerun."
    }
}

function Test-LoginName([string]$Value) {
    return $Value -match '^[a-z0-9][a-z0-9_-]{0,99}$'
}

if ($env:OS -ne 'Windows_NT') { throw 'Run this on the Windows laptop.' }
if ($env:GH_TOKEN -or $env:GITHUB_TOKEN) {
    throw 'GH_TOKEN or GITHUB_TOKEN overrides browser login. Rerun in a shell without those variables.'
}
if (!$Username) { $Username = Read-Host 'GitHub.com username to use (without @)' }
$Username = $Username.Trim()
if (!(Test-LoginName $Username)) { throw 'Enter a GitHub username without @.' }

Install-IfMissing git.exe Git.Git
Install-IfMissing gh.exe GitHub.cli
Invoke-Checked git.exe @('--version')
Invoke-Checked gh.exe @('--version')

Write-Host "Trying saved GitHub CLI account $Username..."
$switched = $false
try {
    & gh.exe auth switch --hostname github.com --user $Username 2>$null
    $switched = ($LASTEXITCODE -eq 0)
} catch { $switched = $false }

$githubUser = $null
if ($switched) {
    try {
        $githubUser = Invoke-Checked gh.exe @('api','--hostname','github.com','user') | ConvertFrom-Json
    } catch { $githubUser = $null }
}
if (!$githubUser -or $githubUser.login -ne $Username) {
    Write-Host "Check that the browser shows $Username before approving the GitHub device code."
    Invoke-Checked gh.exe @('auth','login','--hostname','github.com','--web','--git-protocol','https')
    $githubUser = Invoke-Checked gh.exe @('api','--hostname','github.com','user') | ConvertFrom-Json
}
if ($githubUser.login -ne $Username -or !$githubUser.id) {
    throw "GitHub returned '$($githubUser.login)' instead of '$Username'. Check the browser account and rerun. No account was logged out."
}
$login = $githubUser.login
Write-Host "Verified github.com/$login. The following defaults apply to this Windows user."
if (!$CommitName) {
    $CommitName = Read-Host "Public commit author name [Enter for $login]"
    if (!$CommitName) { $CommitName = $login }
}
if (!$CommitEmail) {
    $defaultEmail = "$($githubUser.id)+$login@users.noreply.github.com"
    $CommitEmail = Read-Host "Public commit email [Enter for $defaultEmail]"
    if (!$CommitEmail) { $CommitEmail = $defaultEmail }
}
if (!$CommitName.Trim() -or $CommitName -match '[<>\r\n]' -or $CommitEmail -notmatch '^[^@\s<>]+@[^@\s<>]+$') {
    throw 'Invalid commit name or email.'
}
Invoke-Checked gh.exe @('config','set','git_protocol','https','--host','github.com')
Invoke-Checked gh.exe @('auth','setup-git','--hostname','github.com')
Invoke-Checked git.exe @('config','--global','user.name',$CommitName)
Invoke-Checked git.exe @('config','--global','user.email',$CommitEmail)
Invoke-Checked git.exe @('config','--global','init.defaultBranch','main')
Invoke-Checked git.exe @('config','--global','push.default','simple')
Invoke-Checked git.exe @('config','--global','push.autoSetupRemote','true')

# Status may exit nonzero when an older account has expired.
& gh.exe auth status --hostname github.com
if (!$OldUsername) {
    $OldUsername = Read-Host 'Old GitHub CLI username to sign out on this laptop (Enter to skip)'
}
if ($OldUsername) {
    $OldUsername = $OldUsername.Trim()
    if (!(Test-LoginName $OldUsername) -or $OldUsername -eq $login) {
        throw 'Setup finished. Logout skipped because the old username is invalid or matches the verified account.'
    }
    $logoutArgs = @('auth','logout','--hostname','github.com','--user',$OldUsername)
    $helpText = & gh.exe auth logout --help | Out-String
    if ($helpText -match '--no-revoke') { $logoutArgs += '--no-revoke' }
    Invoke-Checked gh.exe $logoutArgs
}
$active = Invoke-Checked gh.exe @('api','--hostname','github.com','user','--jq','.login')
if ($active -ne $login) { throw 'Active account changed. Rerun setup before pushing.' }
Write-Host "Ready for GitHub HTTPS as $active. Open a new terminal to pick up installed tools."
Write-Host 'From a cloned repository after committing, run git push. No repository was created or pushed.'
