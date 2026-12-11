$Host.UI.RawUI.ForegroundColor = "Green"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.WindowTitle = "SYSTEM OVERRIDE"



[Console]::TreatControlCAsInput = $true
$skull = @"


              ...                                       
             ;::::;
           ;::::; :;                                    
         ;:::::'   :;                               
        ;:::::;     ;.
       ,:::::'       ;           OOO                       
       ::::::;       ;          OOOOO
       ;:::::;       ;         OOOOOOOO
      ,;::::::;     ;'         / OOOOOOO
    ;::::::::: . ,,,;.        /  / DOOOOOO
  .';:::::::::::::::::;,     /  /     DOOOO
 ,::::::;::::::;;;;::::;,   /  /        DOOO        
; :::::: '::::::;;;::::: ,#/  /          DOOO           
: ::::::: ;::::::;;::: ;::#  /            DOOO        
:: ::::::: ;:::::::: ;::::# /              DOO
 : ::::::: ;:::::: ;::::::#/               DOO
 ::: ::::::: ;; ;:::::::::##                OO       
 :::: ::::::: ;::::::::;:::#                OO                
 ::::: ::::::::::::;' :;::#                O             
   ::::: ::::::::;  /  /  :#
   :::::: :::::;   /  /    #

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
