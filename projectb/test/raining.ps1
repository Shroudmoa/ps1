$width = 80
$height = 20

# Rain positions
$rain = @()

1..120 | ForEach-Object {
    $rain += [PSCustomObject]@{
        X = Get-Random $width
        Y = Get-Random $height
    }
}

while ($true) {

    $buffer = @()

    # Empty sky
    for ($y=0; $y -lt $height; $y++) {
        $buffer += ,([char[]](" " * $width))
    }

    # Draw rain
    foreach ($drop in $rain) {

        if ($drop.Y -ge 0 -and $drop.Y -lt $height) {
            $buffer[$drop.Y][$drop.X] = '/'
        }

        $drop.Y++

        if ($drop.Y -ge $height) {
            $drop.Y = 0
            $drop.X = Get-Random $width
        }
    }

    Clear-Host

    foreach ($line in $buffer) {
        Write-Host (-join $line) -ForegroundColor DarkGray
    }

@'
                           /\        
                          /  \       
                         /____\      
                        | [] []|     
                        |  __  |     
                   _____|_|__|_|_____
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
'@

    Start-Sleep -Milliseconds 50
}
