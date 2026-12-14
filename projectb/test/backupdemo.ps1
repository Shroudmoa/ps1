$Host.UI.RawUI.ForegroundColor = "Green"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.WindowTitle = "SYSTEM OVERRIDE"



[Console]::TreatControlCAsInput = $true

$skull = @"
      ______________######
     ______________##____##
     ______________##____##
     ______________##____##
     ______________##____##
     ______________##____##
     __________######____######
     ________##____##____##____####
     ________##____##____##____##__##
     ####__##____##____##____##____##
     ##____####________________##____##
     ##______##______________________##
     __##____##______________________##
     ___###__##______________________##
     ____##__________________________##
     _____###________________________##
     ______##______________________##
     _______###____________________##
     ________##____________________##
     _________###________________##
     __________##________________##
     __________##################
"@ -split "`n"

$colors = @("Cyan","Green","Magenta")

while ($true) {

    Clear-Host

    $color = Get-Random $colors

    foreach ($line in $skull) {
        Write-Host $line -ForegroundColor $color
        Start-Sleep -Milliseconds 20  # slight delay for glitchy effect
    }

    Write-Host "`nSYSTEM COMPROMISED" -ForegroundColor Red
    Write-Host "LOCK UR FUCKING SCREEN BOY!" -ForegroundColor Green
    Write-Host ""

    1..5 | ForEach-Object {
        $ip = "{0}.{1}.{2}.{3}" -f (Get-Random -Minimum 1 -Maximum 255),
                                (Get-Random -Minimum 1 -Maximum 255),
                                (Get-Random -Minimum 1 -Maximum 255),
                                (Get-Random -Minimum 1 -Maximum 255)
        Write-Host "[+] Sending packages to $ip..." -ForegroundColor Green
        Start-Sleep -Milliseconds 100
    }

    if ([Console]::KeyAvailable) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq "C" -and $key.Modifiers -match "Control") {
            Write-Host "`nCtrl+C blocked!" -ForegroundColor Red
        }
    }
    Start-Sleep -Milliseconds 100
}
