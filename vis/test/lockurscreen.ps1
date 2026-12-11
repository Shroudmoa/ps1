Add-Type -AssemblyName PresentationFramework

while ($true) {
    [System.Windows.MessageBox]::Show(
        "Lock your screen.",
        "Security Reminder"
    )

    Start-Sleep 30
}
