1..3 | ForEach-Object {
    Start-Process powershell.exe `
        -ArgumentList '-ExecutionPolicy Bypass -File "C:\Users\demo.ps1"'
}
