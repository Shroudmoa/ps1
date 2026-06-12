do {
    Clear-Host
    
    
    # Get system information
    $user = whoami
    $computer = $env:COMPUTERNAME
    
    # Display menu
    $banner = @"
    ╔════════════════════╗
    ║    the app?        ║
    ║ Computer: $computer
    ║ User: $user
    ╚════════════════════╝
    
    [1] simple ipconfig
    [2] get the website in ur clipboard
    [3] add ur own command or script 
    [q] Quit (the drugs)
"@
    Write-Host $banner -ForegroundColor Cyan
    $choice = Read-Host "Select option"
    
    switch ($choice) {
        "1" {
            Clear-Host
            ipconfig
            Read-Host "Press Enter to continue"
        }
        "2" {
            "https://example.com" | Set-Clipboard
            Write-Host "Text copied to clipboard" -ForegroundColor Green
            Read-Host "Press Enter to continue"
        }
        "q" {
            exit
        }
        default {
            Write-Host "Invalid choice" -ForegroundColor Red
            Read-Host "Press Enter to continue"
        }
    }
    
} while ($true)

