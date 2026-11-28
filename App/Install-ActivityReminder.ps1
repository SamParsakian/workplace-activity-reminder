<#
.SYNOPSIS
    Installs, updates or removes the movement break reminder on one PC. IT runs it once per PC, as admin.

.DESCRIPTION
    1. Makes sure the PowerShell module for SharePoint (Microsoft.Graph.Authentication) is there for every
       person on the PC.
    2. Copies the reminder files to C:\Program Files\ActivityReminder.
    3. Registers the source ActivityReminder in the Windows Application log (Event Viewer).
    4. Creates the task ActivityReminder in Task Scheduler: at each sign-in, for every person, without a window.

    Running it again on a PC that already has the reminder installs the new version over the old one.
    Each person still decides in the app if they want reminders: the install alone shows nobody anything.

.EXAMPLE
    .\Install-ActivityReminder.ps1              # install, or update to this version
    .\Install-ActivityReminder.ps1 -Uninstall   # remove the reminder from the PC
#>
param(
    # Remove the reminder from the PC instead of installing it.
    [switch] $Uninstall
)

$ErrorActionPreference = 'Stop'
$version   = '1.0'
$installTo = Join-Path $env:ProgramFiles 'ActivityReminder'
$taskName  = 'ActivityReminder'
$source    = 'ActivityReminder'

function Write-Step($message) {
    Write-Host "$(Get-Date -Format 'HH:mm:ss')  $message"
}

function Stop-Reminder {
    # Stopping the task ends only conhost.exe. The PowerShell window inside it can keep running,
    # so every running copy of the reminder, for every person on the PC, is ended here.
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
        Stop-ScheduledTask -TaskName $taskName
    }
    $running = Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
        Where-Object { $_.CommandLine -like '*Start-ActivityReminder.ps1*' }
    foreach ($process in $running) {
        Stop-Process -Id $process.ProcessId -Force
    }
    if ($running) { Write-Step "Running reminders stopped: $(@($running).Count)." }
}

# Changing Program Files, the Windows log and Task Scheduler needs admin rights.
$admin = [Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Step 'Please start PowerShell with "Run as administrator" and run the script again.'
    exit 1
}

# --- Remove ----------------------------------------------------------------------------
if ($Uninstall) {
    Stop-Reminder                                                   # ends today's runs on this PC
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
        Write-Step "Task $taskName removed."
    }
    if (Test-Path $installTo) {
        Remove-Item -Path $installTo -Recurse -Force
        Write-Step "Folder $installTo removed."
    }
    if ([Diagnostics.EventLog]::SourceExists($source)) {
        Remove-EventLog -Source $source
        Write-Step "Event source $source removed."
    }
    # The answers stay in SharePoint. Each person's own folder (animations, queue) is left as it is.
    Write-Step 'The reminder is removed from this PC.'
    exit 0
}

# --- 1. The module for SharePoint, for every person on the PC -----------------------------
# Start-ActivityReminder.ps1 signs in with this module. It must be in Program Files, where every
# person can load it, not only in the folder of the person who installed it.
# A running reminder keeps the module open, and Windows then refuses to install it. So the
# reminder is stopped first; it starts again at the next sign-in.
Stop-Reminder
$moduleFolder = Join-Path $env:ProgramFiles 'WindowsPowerShell\Modules\Microsoft.Graph.Authentication'
if (Test-Path $moduleFolder) {
    Write-Step 'Module Microsoft.Graph.Authentication: already installed for all users.'
}
else {
    Write-Step 'Module Microsoft.Graph.Authentication: installing for all users...'
    Install-Module -Name Microsoft.Graph.Authentication -Scope AllUsers -Force
    # Install-Module can end with only a warning, so the folder is checked before going on.
    if (-not (Test-Path $moduleFolder)) {
        Write-Step 'Module Microsoft.Graph.Authentication could not be installed. Nothing else was changed.'
        exit 1
    }
    Write-Step 'Module Microsoft.Graph.Authentication: installed.'
}

# --- 2. The reminder files -----------------------------------------------------------------
# The files are taken from the folder of this script. The settings file holds the tenant, the app
# registration and the site, and is made once by IT from ActivityReminder.config.example.json.
$files = 'Start-ActivityReminder.ps1', 'Show-ActivityReminder.ps1', 'ActivityReminder.config.json'
foreach ($file in $files) {
    if (-not (Test-Path (Join-Path $PSScriptRoot $file))) {
        Write-Step "$file is missing next to this script. Nothing was changed."
        exit 1
    }
}
New-Item -ItemType Directory -Force -Path $installTo | Out-Null
foreach ($file in $files) {
    Copy-Item -Path (Join-Path $PSScriptRoot $file) -Destination $installTo -Force
}
Write-Step "Files copied to $installTo."

# --- 3. The source in the Windows Application log -------------------------------------------
if ([Diagnostics.EventLog]::SourceExists($source)) {
    Write-Step "Event source ${source}: already registered."
}
else {
    New-EventLog -LogName Application -Source $source
    Write-Step "Event source ${source}: registered."
}

# --- 4. The task in Task Scheduler (the same settings as in the record, Section 10) ---------
$action = New-ScheduledTaskAction -Execute 'conhost.exe' `
    -Argument "--headless powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File `"$installTo\Start-ActivityReminder.ps1`""
$trigger   = New-ScheduledTaskTrigger -AtLogOn                       # at the sign-in of any person
$principal = New-ScheduledTaskPrincipal -GroupId 'S-1-5-32-545'      # the group Users, in every Windows language
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal `
    -Settings $settings -Description 'Starts the movement break reminder for the person who signs in' -Force | Out-Null
Write-Step "Task $taskName created: at sign-in, for every person, without a window."

# One event, so IT can see in Event Viewer when and which version was installed on this PC.
Write-EventLog -LogName Application -Source $source -EventId 1020 -EntryType Information `
    -Message "ActivityReminder $version installed in $installTo."
Write-Step "ActivityReminder $version is installed. It starts at the next sign-in."
