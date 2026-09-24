function Get-WinRebootState {
    Install-Module -Name PendingReboot
    Test-PendingReboot -Detailed
}

function Mount-SmbShare {
    param(
        [Parameter(Mandatory=$true)]
        [string]$SharePath,
        [Parameter(Mandatory=$true)]
        [string]$Username,
        [Parameter(Mandatory=$true)]
        [string]$Password,
        [string]$DriveLetter = "*",
        [switch]$Persistent
    )
    
    $persistentFlag = if ($Persistent) { "yes" } else { "no" }
    net use $DriveLetter $SharePath /user:$Username $Password /persistent:$persistentFlag
}

function Add-SmbCredential {
    param(
        [Parameter(Mandatory=$true)]
        [string]$ServerName,
        [Parameter(Mandatory=$true)]
        [string]$Username,
        [Parameter(Mandatory=$true)]
        [string]$Password
    )
    
    cmdkey /add:$ServerName /user:$Username /pass:$Password
}