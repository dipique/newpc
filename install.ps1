param(
    [string]$LogDir,
    [string]$CacheDir,
    [string]$AccountEmail = "dipique@gmail.com"
)

if (-not $LogDir) {
    $LogDir = "$PSScriptRoot\logs"
}
$global:LOG_DIR = $LogDir
if (-not $CacheDir) {
    $CacheDir = "$PSScriptRoot\cache"
}
$global:TEMP_DIR = 'c:\tmp'

. $PSScriptRoot\scripts\Debloat.ps1
. $PSScriptRoot\helpers\Install-WinUpdates.ps1
. $PSScriptRoot\scripts\install-chocolatey.ps1
. $PSScriptRoot\scripts\Install-WingetApps.ps1 -JsonPath "$PSScriptRoot\cfg\winget-apps.json"
. $PSScriptRoot\scripts\Install-vscode.ps1
. $PSScriptRoot\scripts\install-o365.ps1
. $PSScriptRoot\helpers\FileHelpers.ps1
ShowHiddenFiles
ShowFileExtensions

Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 0
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0
Write-Host -f Yellow "Dark theme enabled.`n" # https://gist.github.com/bobby-tablez/4b5f1ee02c68a93dc8312c4ff858c0a7

# remove search bar
Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search -Name SearchBoxTaskbarMode -Value 0 -Type DWord -Force

# unpin certain apps from taskbar
$appNames = "Microsoft Store", "Outlook", "Microsoft Edge"
((New-Object -Com Shell.Application).NameSpace('shell:::{4234d49b-0245-4df3-b780-3893943456e1}').Items() | ? { $appNames -contains $_.Name }).Verbs() | ?{$_.Name.replace('&','') -match 'Unpin from taskbar'} | %{$_.DoIt(); $exec = $true}

# enable pings
New-NetFirewallRule -DisplayName "Allow ICMPv4 Echo Request" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow
New-NetFirewallRule -DisplayName "Allow ICMPv6 Echo Request" -Direction Inbound -Protocol ICMPv6 -IcmpType 8 -Action Allow

# SSH
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service -Name "sshd" -StartupType Automatic
New-NetFirewallRule -Name 'OpenSSH Server (sshd)' -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" `
                 -Name DefaultShell `
                 -Value "C:\Program Files\PowerShell\7\pwsh.exe" `
                 -PropertyType String `
                 -Force
# future: could save keys and keep them in some central repo

Enable-WindowsOptionalFeature -Online -FeatureName $("Microsoft-Hyper-V", "Containers") -All

# enable RDP to this machine
runas /u:MicrosoftAccount\$AccountEmail winver

# powershell modules -- need to make a json file for these

# powershell winget client
Install-PackageProvider -Name NuGet -Force
Install-Module -Name Microsoft.WinGet.Client -Force -Repository PSGallery -Scope AllUsers
# Import-Module Microsoft.WinGet.Client

# there's probably a way to do this with winget-apps.json but for now...
# used for rust development
winget install Microsoft.VisualStudio.2022.BuildTools --force --override "--wait --quiet --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended" --accept-source-agreements --accept-package-agreements
# I'm not actually sure it works but I've only tested on a machine with VS already installed

# used for refreshenv
Add-WindowsCapability -Online -Name WMIC~~~~

# need to stick these in the cfg
Add-MpPreference -ExclusionPath "C:\vn" # should we put this in dev?
Add-MpPreference -ExclusionPath "C:\dev"

# there's probably a way to do this with winget-apps.json but for now...
# used for rust development
winget install Microsoft.VisualStudio.2022.BuildTools --force --override "--wait --quiet --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended" --accept-source-agreements --accept-package-agreements
# I'm not actually sure it works but I've only tested on a machine with VS already installed

# used for refreshenv
Add-WindowsCapability -Online -Name WMIC~~~~

# need to stick these in the cfg
Add-MpPreference -ExclusionPath "C:\vn" # should we put this in dev?
Add-MpPreference -ExclusionPath "C:\dev"

# needs to be not as admin
git config --global user.name "Daniel Kaschel"
git config --global user.email "dipique@gmail.com"

# connect to dorcas smb
. $PSScriptRoot\helpers\WinHelpers.ps1
# Mount-SmbShare -SharePath "\\dorcas\archive" -Username "daniel" -Password "2jULyYyDLtW2APW" -Persistent

# or to just cache credentials:
Add-SmbCredential -ServerName "dorcas" -Username "daniel" -Password "2jULyYyDLtW2APW"