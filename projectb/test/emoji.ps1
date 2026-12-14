$frames = @(
@"
 (\_/)
 ( •_•)
 / >🍪
"@,

@"
 (\_/)
 ( •_•)
 🍪< \
"@
)

while ($true) {
    foreach ($frame in $frames) {
        Clear-Host
        Write-Host $frame
        Start-Sleep -Milliseconds 300
    }
}
