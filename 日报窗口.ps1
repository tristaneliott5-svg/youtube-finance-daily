$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object Windows.Forms.Form
$form.Text = '视频日报'
$form.StartPosition = 'CenterScreen'
$form.AutoScaleMode = 'Dpi'
$form.ClientSize = New-Object Drawing.Size(360, 210)
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$script:job = $null
$timer = New-Object Windows.Forms.Timer
$timer.Interval = 500
$timer.Add_Tick({
    if ($script:job.HasExited) {
        $timer.Stop()
        $status.Text = if ($script:job.ExitCode -eq 0) { '运行完成' } else { '运行失败，点击这里查看日志' }
        $status.Enabled = $true
        foreach ($button in $buttons) { $button.Enabled = $true }
    }
})
$log = Join-Path $PSScriptRoot 'last-run.log'
$options = [ordered]@{'预览一条日报'='preview'; '发送一条到 Telegram'='send'; '发送全部待处理视频'='all'}
$buttons = @()
foreach ($label in $options.Keys) {
    $button = New-Object Windows.Forms.Button
    $button.Text = $label
    $button.Tag = $options[$label]
    $button.SetBounds(20, (14 + $buttons.Count * 48), 320, 40)
    $button.Add_Click({
        param($sender, $eventArgs)
        try {
            $info = New-Object Diagnostics.ProcessStartInfo
            $info.FileName = $env:ComSpec
            $info.WorkingDirectory = $PSScriptRoot
            $info.Arguments = '/d /c call "运行日报.cmd" ' + $sender.Tag + ' > "last-run.log" 2>&1'
            $info.UseShellExecute = $false
            $info.CreateNoWindow = $true
            $script:job = [Diagnostics.Process]::Start($info)
            foreach ($b in $buttons) { $b.Enabled = $false }
            $status.Text = '正在运行，点击查看日志'
            $status.Enabled = $true
            $timer.Start()
        } catch {
            [Windows.Forms.MessageBox]::Show($_.Exception.Message, '启动失败')
        }
    })
    $buttons += $button
    $form.Controls.Add($button)
}
$status = New-Object Windows.Forms.Button
$status.SetBounds(20, 162, 320, 32)
$status.Enabled = Test-Path -LiteralPath $log
$status.Text = '查看最近运行日志'
$status.Add_Click({ if (Test-Path -LiteralPath $log) { Start-Process notepad.exe -ArgumentList ('"' + $log + '"') } })
$form.Controls.Add($status)
[Windows.Forms.Application]::Run($form)