<#
.SYNOPSIS
    Shows one movement break reminder: the animation, the instructions and two buttons.

.DESCRIPTION
    A small window appears on top of all other windows. It shows the movement as an
    animated GIF, its name and its instructions. The person clicks "Klar" (done) or
    "Hoppa över" (skip). The script returns the answer, so the script that started it
    can save it in SharePoint.

    The window cannot be closed with the X button. The person must choose one answer,
    so every reminder gets exactly one answer.

.EXAMPLE
    .\Show-ActivityReminder.ps1 -Movement "Nackrullning" `
        -Instructions "Rulla huvudet lugnt från sida till sida, 5 gånger." `
        -GifPath "C:\Program Files\ActivityReminder\gifs\nackrullning.gif"
#>
param(
    # The name of the movement, for example "Nackrullning".
    [Parameter(Mandatory)] [string] $Movement,

    # The short instruction text from the list Movements.
    [Parameter(Mandatory)] [string] $Instructions,

    # The full path to the GIF file on the PC.
    [Parameter(Mandatory)] [string] $GifPath
)

# Windows Forms is the part of Windows that draws windows, texts and buttons.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Colors and font of the app, so the pop-up looks like the Power App.
$blue  = [System.Drawing.Color]::FromArgb(56, 96, 178)
$font  = 'Segoe UI'

# --- The window ---------------------------------------------------------------
$form = New-Object System.Windows.Forms.Form
$form.Text            = 'Dags för en rörelsepaus'      # "Time for a movement break"
$form.ClientSize      = New-Object System.Drawing.Size(420, 470)
$form.StartPosition   = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.ControlBox      = $false      # no X, minimize or maximize: the person must answer
$form.TopMost         = $true       # stays on top of other windows
$form.ShowInTaskbar   = $true
$form.BackColor       = [System.Drawing.Color]::White

# --- The animation ------------------------------------------------------------
# A PictureBox plays an animated GIF by itself.
$picture = New-Object System.Windows.Forms.PictureBox
$picture.Location = New-Object System.Drawing.Point(90, 20)
$picture.Size     = New-Object System.Drawing.Size(240, 240)
$picture.SizeMode = 'Zoom'
if (Test-Path -LiteralPath $GifPath) {
    $picture.Image = [System.Drawing.Image]::FromFile($GifPath)
}
$form.Controls.Add($picture)

# --- The name and the instructions --------------------------------------------
$title = New-Object System.Windows.Forms.Label
$title.Text      = $Movement
$title.Font      = New-Object System.Drawing.Font($font, 16, [System.Drawing.FontStyle]::Bold)
$title.Location  = New-Object System.Drawing.Point(20, 272)
$title.Size      = New-Object System.Drawing.Size(380, 36)
$title.TextAlign = 'MiddleCenter'
$form.Controls.Add($title)

$text = New-Object System.Windows.Forms.Label
$text.Text      = $Instructions
$text.Font      = New-Object System.Drawing.Font($font, 11)
$text.Location  = New-Object System.Drawing.Point(30, 312)
$text.Size      = New-Object System.Drawing.Size(360, 60)
$text.TextAlign = 'TopCenter'
$form.Controls.Add($text)

# --- The two buttons ----------------------------------------------------------
# Each button closes the window with its own result: OK = done, Ignore = skip.
$done = New-Object System.Windows.Forms.Button
$done.Text         = 'Klar'
$done.Font         = New-Object System.Drawing.Font($font, 12, [System.Drawing.FontStyle]::Bold)
$done.Location     = New-Object System.Drawing.Point(40, 395)
$done.Size         = New-Object System.Drawing.Size(160, 48)
$done.BackColor    = $blue
$done.ForeColor    = [System.Drawing.Color]::White
$done.FlatStyle    = 'Flat'
$done.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.Controls.Add($done)

$skip = New-Object System.Windows.Forms.Button
$skip.Text         = 'Hoppa över'
$skip.Font         = New-Object System.Drawing.Font($font, 12)
$skip.Location     = New-Object System.Drawing.Point(220, 395)
$skip.Size         = New-Object System.Drawing.Size(160, 48)
$skip.FlatStyle    = 'Flat'
$skip.DialogResult = [System.Windows.Forms.DialogResult]::Ignore
$form.Controls.Add($skip)

$form.AcceptButton = $done          # Enter means "Klar"

# --- Show the window and wait for the answer ----------------------------------
$result = $form.ShowDialog()
$answeredAt = Get-Date

if ($picture.Image) { $picture.Image.Dispose() }
$form.Dispose()

# Return the answer with the same words as the choice column Answer in History.
[pscustomobject]@{
    Movement   = $Movement
    Answer     = if ($result -eq [System.Windows.Forms.DialogResult]::OK) { 'Klar' } else { 'Hoppade över' }
    AnsweredAt = $answeredAt
}
