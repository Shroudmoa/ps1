#dont fucking run it
$script = $MyInvocation.MyCommand.Path

for ($i = 1; $i -le 5; $i++) {
    Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$script`""
}

exit
