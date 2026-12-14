while ($true) {

    if ((Get-Random -Minimum 1 -Maximum 100) -eq 42) {
        Start-Process "https://www.youtube.com/watch?v=UGxr2tnzGS"
    }

    Start-Sleep 1
}
