<#
.SYNOPSIS
    Shows the person's movement breaks during the day and saves each answer in SharePoint.

.DESCRIPTION
    1. Signs in to SharePoint as the person who uses the PC (the app registration "Rörelsepaus").
    2. Reads the person's own row in the list Settings: movements, times, days and Active.
    3. Waits for each chosen time of today and shows the pop-up (Show-ActivityReminder.ps1).
       "Senare" shows the same reminder again after 10 minutes.
    4. Saves each answer (Klar or Hoppade över) as a new row in the list History.

    Each answer is first written to a small file on the PC (the queue) and then sent to SharePoint.
    If SharePoint cannot be reached, the file stays and is sent again before the next reminder,
    so no answer is lost.

.EXAMPLE
    .\Start-ActivityReminder.ps1          # the normal day: waits for the chosen times
    .\Start-ActivityReminder.ps1 -Now     # shows one reminder at once, to try it
#>
param(
    # Show one reminder at once instead of waiting for the chosen times.
    [switch] $Now
)

# No progress bars: the download of an animation would otherwise cover the top of the window.
$ProgressPreference = 'SilentlyContinue'

# --- Settings and folders -----------------------------------------------------
# The tenant, the app registration and the site are kept in a small settings file next to the script.
$config = Get-Content -Path "$PSScriptRoot\ActivityReminder.config.json" -Raw -Encoding UTF8 | ConvertFrom-Json

# The person's own folder on the PC: the animations and the answers that are not sent yet.
$dataFolder  = Join-Path $env:LOCALAPPDATA 'ActivityReminder'
$gifFolder   = Join-Path $dataFolder 'gifs'
$queueFolder = Join-Path $dataFolder 'queue'
New-Item -ItemType Directory -Force -Path $gifFolder, $queueFolder | Out-Null

function Write-ReminderLog($message, $eventId, $level = 'Information') {
    # Writes one line to the screen and the same text as an event in the Windows Application log,
    # where IT can read it in Event Viewer (source ActivityReminder).
    # Event IDs: 1000-1099 normal steps, 2000-2099 warnings, 3000-3099 errors.
    Write-Host "$(Get-Date -Format 'HH:mm:ss')  $message"
    try {
        Write-EventLog -LogName Application -Source 'ActivityReminder' -EventId $eventId -EntryType $level `
            -Message $message -ErrorAction Stop
    }
    catch {
        # The source is registered once per PC by IT. Without it, the reminder still works.
    }
}

# --- Sign in to SharePoint as the person ---------------------------------------
# Connect-MgGraph signs in with the app registration "Rörelsepaus". If Windows already knows the
# person, it happens without a window. Otherwise a normal Microsoft sign-in window opens once.
Import-Module Microsoft.Graph.Authentication
try {
    Connect-MgGraph -TenantId $config.TenantId -ClientId $config.ClientId `
        -Scopes 'User.Read', 'Sites.Selected' -NoWelcome -WarningAction SilentlyContinue -ErrorAction Stop
}
catch {
    Write-ReminderLog "Sign-in needed: $($_.Exception.Message)" 3001 Error
    exit 1
}
$me = (Get-MgContext).Account
Write-ReminderLog "Signed in as $me" 1000

# The site Friskvård, found from its web address.
# Right after the Windows sign-in, the network is often not ready yet. So the script tries again
# every 30 seconds, for at most 10 minutes, before it gives up.
$siteUri = [uri] $config.SiteUrl
$tries = 0
while (-not $site) {
    try {
        $site = Invoke-MgGraphRequest -Method GET -Uri "v1.0/sites/$($siteUri.Host):$($siteUri.AbsolutePath)" -ErrorAction Stop
    }
    catch {
        $tries++
        if ($tries -ge 20) {
            Write-ReminderLog "SharePoint not reachable, no reminders can be read: $($_.Exception.Message)" 3002 Error
            exit 1
        }
        if ($tries -eq 1) { Write-ReminderLog 'SharePoint not reachable yet. Trying again every 30 seconds.' 2001 Warning }
        Start-Sleep -Seconds 30
    }
}
$siteApi = "v1.0/sites/$($site.id)"

function Get-ListRows($listName) {
    # Reads all rows of a list that the person may see. SharePoint gives them in pages.
    $rows = @()
    $uri  = "$siteApi/lists/$listName/items?expand=fields&`$top=200"
    while ($uri) {
        $page  = Invoke-MgGraphRequest -Method GET -Uri $uri -ErrorAction Stop
        $rows += $page.value | ForEach-Object { $_.fields }
        $uri   = $page.'@odata.nextLink'
    }
    return $rows
}

# --- The answers: first to the queue, then to History --------------------------
function Send-Queue {
    # Sends every answer in the queue to the list History. A sent answer is removed from the queue.
    # If one fails, the rest wait for the next try.
    foreach ($file in Get-ChildItem -Path $queueFolder -Filter '*.json' | Sort-Object Name) {
        $answer = Get-Content -Path $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        $body = @{ fields = @{
                Title        = $answer.Movement
                ReminderTime = $answer.ReminderTime
                Answer       = $answer.Answer
                AnsweredAt   = $answer.AnsweredAt
                Computer     = $answer.Computer
            } } | ConvertTo-Json
        try {
            Invoke-MgGraphRequest -Method POST -Uri "$siteApi/lists/History/items" `
                -Body ([Text.Encoding]::UTF8.GetBytes($body)) -ContentType 'application/json; charset=utf-8' -ErrorAction Stop | Out-Null
            Remove-Item -Path $file.FullName
            Write-ReminderLog "Answer saved in History: $($answer.Movement)" 1005    # not the answer itself: the log can be read by everyone on the PC
        }
        catch {
            Write-ReminderLog "SharePoint not reachable, the answer waits in the queue: $($_.Exception.Message)" 2002 Warning
            return
        }
    }
}

function Save-Answer($movement, $reminderTime, $result) {
    # Writes one answer to the queue as a small file, then tries to send the queue at once.
    $answer = [pscustomobject]@{
        Movement     = $movement
        ReminderTime = $reminderTime.ToUniversalTime().ToString('o')
        Answer       = $result.Answer
        AnsweredAt   = $result.AnsweredAt.ToUniversalTime().ToString('o')
        Computer     = $env:COMPUTERNAME
    }
    $file = Join-Path $queueFolder ("{0:yyyyMMdd-HHmmss-fff}.json" -f (Get-Date))
    $answer | ConvertTo-Json | Set-Content -Path $file -Encoding UTF8
    Send-Queue
}

# --- Read the person's settings ---------------------------------------------------
# Item-level permissions mean that the person only gets their own row back.
try {
    $mine = Get-ListRows 'Settings' | Where-Object { $_.Title -eq $me } | Select-Object -First 1
}
catch {
    Write-ReminderLog "SharePoint not reachable, no reminders can be read: $($_.Exception.Message)" 3002 Error
    exit 1
}
if (-not $mine -or -not $mine.Active) {
    Write-ReminderLog 'The reminder is not turned on in the app. Nothing to do.' 1010
    Send-Queue
    exit 0
}

$swedishDays = 'Sön', 'Mån', 'Tis', 'Ons', 'Tor', 'Fre', 'Lör'   # Sunday first, like .NET
$today = $swedishDays[[int](Get-Date).DayOfWeek]
if (-not $Now -and $today -notin $mine.Days) {
    Write-ReminderLog "No reminders on $today." 1011
    Send-Queue
    exit 0
}

# The chosen movements, with their instructions and animations, from the list Movements.
$chosenIds = @($mine.Movements | ForEach-Object { $_.LookupId })
$movements = @(Get-ListRows 'Movements' | Where-Object { [int] $_.id -in $chosenIds })
if ($movements.Count -eq 0) {
    Write-ReminderLog 'No movements are chosen in the app. Nothing to do.' 1012
    Send-Queue
    exit 0
}
Write-ReminderLog "Movements: $($movements.Title -join ', ')" 1001

function Get-GifPath($movement) {
    # Downloads the animation from the library Movement GIFs once, and keeps it on the PC.
    # A new movement from Karin therefore works without a new installation.
    if (-not $movement.GIF) { return 'none' }     # the pop-up then shows the text without a picture
    $fileName = [uri]::UnescapeDataString(([uri] $movement.GIF.Url).Segments[-1])
    $path = Join-Path $gifFolder $fileName
    if (-not (Test-Path -LiteralPath $path)) {
        $library = Invoke-MgGraphRequest -Method GET -Uri "$siteApi/lists/Movement GIFs/drive"
        Invoke-MgGraphRequest -Method GET -Uri "v1.0/drives/$($library.id)/root:/$($fileName):/content" -OutputFilePath $path
    }
    return $path
}

# --- The day's reminders ----------------------------------------------------------
if ($Now) {
    $times = @(Get-Date)
}
else {
    $times = @($mine.Times | Sort-Object | ForEach-Object { [datetime]::ParseExact($_, 'HH:mm', $null) })
    Write-ReminderLog "Times today: $(($mine.Times | Sort-Object) -join ', ')" 1002
}

$number = 0
foreach ($time in $times) {
    if ($time -lt (Get-Date).AddMinutes(-1)) { continue }          # this time has already passed today

    Send-Queue                                                       # answers that are still waiting
    $wait = ($time - (Get-Date)).TotalSeconds
    if ($wait -gt 0) { Start-Sleep -Seconds $wait }

    # The movements take turns: the first time shows the first movement, the next time the next one.
    $movement = $movements[$number % $movements.Count]
    $number++
    $gifPath = Get-GifPath $movement
    Write-ReminderLog "Reminder: $($movement.Title)" 1003

    do {
        $result = & "$PSScriptRoot\Show-ActivityReminder.ps1" -Movement $movement.Title `
            -Instructions $movement.Instructions -GifPath $gifPath
        if ($result.Answer -eq 'Senare') {
            Write-ReminderLog 'Senare: the reminder comes back in 10 minutes.' 1004
            Start-Sleep -Seconds 600
        }
    } while ($result.Answer -eq 'Senare')

    Save-Answer $movement.Title $time $result
}

Write-ReminderLog 'No more reminders today.' 1013
