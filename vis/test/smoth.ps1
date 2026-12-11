$w = [Console]::WindowWidth
$h = [Console]::WindowHeight - 1

[Console]::CursorVisible = $false
Clear-Host

$drops = @()

1..200 | ForEach-Object {
    $drops += [PSCustomObject]@{
        X = Get-Random $w
        Y = Get-Random $h
    }
}

while ($true) {

    foreach ($d in $drops) {

        # erase previous position
        [Console]::SetCursorPosition($d.X, $d.Y)
        Write-Host " " -NoNewline

        $d.Y++

        if ($d.Y -ge $h) {
            $d.Y = 0
            $d.X = Get-Random $w
        }

        [Console]::SetCursorPosition($d.X, $d.Y)
        Write-Host "|" -ForegroundColor DarkCyan -NoNewline
    }

    Start-Sleep -Milliseconds 20
}
