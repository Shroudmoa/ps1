[Console]::CursorVisible = $false
Clear-Host

# Window dimensions
$w = [Console]::WindowWidth
$h = [Console]::WindowHeight - 1

# Characters for rain
$chars = @('/','.')

# Number of raindrops
$dropCount = 300

# Initialize drops with random positions and speeds
$drops = 1..$dropCount | ForEach-Object {
    [PSCustomObject]@{
        X = Get-Random $w
        Y = Get-Random $h
        Char = $chars | Get-Random
        Speed = Get-Random -Minimum 1 -Maximum 3
        Timer = 0
    }
}

while ($true) {

    # Update terminal dimensions (resize safe)
    $w = [Console]::WindowWidth
    $h = [Console]::WindowHeight - 1

    foreach ($d in $drops) {

        $d.Timer += 1
        if ($d.Timer -ge $d.Speed) {

            # erase old position
            if ($d.Y -ge 0 -and $d.Y -lt $h -and $d.X -ge 0 -and $d.X -lt $w) {
                [Console]::SetCursorPosition($d.X, $d.Y)
                Write-Host " " -NoNewline
            }

            # move drop diagonally
            $d.Y++
            $d.X += (Get-Random -Minimum -1 -Maximum 2) # -1,0,1

            # wrap around
            if ($d.Y -ge $h) { $d.Y = 0; $d.X = Get-Random $w }
            if ($d.X -ge $w) { $d.X = $w - 1 }
            if ($d.X -lt 0) { $d.X = 0 }

            $d.Char = $chars | Get-Random
            $d.Timer = 0

            # draw new position
            if ($d.Y -ge 0 -and $d.Y -lt $h -and $d.X -ge 0 -and $d.X -lt $w) {
                [Console]::SetCursorPosition($d.X, $d.Y)
                Write-Host $d.Char -ForegroundColor Cyan -NoNewline
            }
        }
    }

    Start-Sleep -Milliseconds 15
}
