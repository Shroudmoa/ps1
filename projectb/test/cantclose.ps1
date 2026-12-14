$script = $MyInvocation.MyCommand.Path

Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$script`""

exit
