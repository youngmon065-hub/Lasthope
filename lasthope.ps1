Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ===== FORM =====
$form = New-Object System.Windows.Forms.Form
$form.Text = "LastHope"
$form.Size = New-Object System.Drawing.Size(900,500)
$form.StartPosition = "CenterScreen"
$form.BackColor = "#05070a"
$form.FormBorderStyle = "None"

# ===== TITLE =====
$title = New-Object System.Windows.Forms.Label
$title.Text = "LastHope"
$title.Font = New-Object System.Drawing.Font("Segoe UI",28,[System.Drawing.FontStyle]::Bold)
$title.ForeColor = "#00ffff"
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(330,80)
$form.Controls.Add($title)

# ===== BUTTON STYLE =====
function New-GlowButton($text,$x,$y,$color){
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Size = New-Object System.Drawing.Size(220,60)
    $btn.Location = New-Object System.Drawing.Point($x,$y)
    $btn.FlatStyle = "Flat"
    $btn.FlatAppearance.BorderSize = 2
    $btn.FlatAppearance.BorderColor = $color
    $btn.BackColor = "#05070a"
    $btn.ForeColor = $color
    $btn.Font = New-Object System.Drawing.Font("Consolas",12,[System.Drawing.FontStyle]::Bold)
    return $btn
}

# ===== ACTION FUNCTIONS =====
function Optimize-System {
    Write-Host "Optimizing System..."

    # Disable Game DVR
    reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f

    # SysMain off
    Stop-Service SysMain -Force -ErrorAction SilentlyContinue
    Set-Service SysMain -StartupType Disabled

    # Disable HPET
    bcdedit /deletevalue useplatformclock

    # Disable Nagle
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /v TcpAckFrequency /t REG_DWORD /d 1 /f

    # Mouse accel off
    reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 0 /f

    # Power Plan Gaming
    powercfg -duplicatescheme SCHEME_MIN

    # Disable Telemetry
    Stop-Service DiagTrack -Force
    Set-Service DiagTrack -StartupType Disabled

    # DNS 1.1.1.1
    netsh interface ip set dns "Ethernet" static 1.1.1.1

    # Pagefile
    wmic computersystem where name="%computername%" set AutomaticManagedPagefile=False
    wmic pagefileset where name="C:\\pagefile.sys" set InitialSize=8192,MaximumSize=8192

    # Disable Fast Startup
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f

    # Disable Background Apps
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f

    # Timer Resolution tweak
    bcdedit /set disabledynamictick yes

    # Core Parking Off
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100

    Write-Host "Done"
}

# ===== BUTTONS =====
$startBtn = New-GlowButton "▶ START" 180 250 "#00ffff"
$exitBtn  = New-GlowButton "✖ EXIT" 500 250 "#ff00ff"

$form.Controls.Add($startBtn)
$form.Controls.Add($exitBtn)

# ===== EVENTS =====
$startBtn.Add_Click({Optimize-System})
$exitBtn.Add_Click({$form.Close()})

# ===== DRAG FORM =====
$form.Add_MouseDown({
    $script:dragging = $true
    $script:offset = New-Object System.Drawing.Point([System.Windows.Forms.Cursor]::Position.X - $form.Left, [System.Windows.Forms.Cursor]::Position.Y - $form.Top)
})
$form.Add_MouseMove({
    if ($script:dragging) {
        $form.Location = New-Object System.Drawing.Point([System.Windows.Forms.Cursor]::Position.X - $script:offset.X, [System.Windows.Forms.Cursor]::Position.Y - $script:offset.Y)
    }
})
$form.Add_MouseUp({$script:dragging = $false})

# ===== SHOW =====
$form.ShowDialog()
