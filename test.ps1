do {
    clear-host

    $user = whoami 
    $computer = $env:COMPUTERNAME
    $banner = @"
          _____                                 
         |A .  | _____           $user               
         | /.\ ||A ^  | _____         $computer          
         |(_._)|| / \ ||A _  | _____            
         |  |  || \ / || ( ) ||A_ _ |
         |____V||  .  ||(_'_)||( v )|
                |____V||  |  || \ / |
                       |____V||  .  |
                              |____V|
1. ipconfig
2. website in ur clipboard
3. nothing
q. to quit

"@


    Write-Host $banner 

    $choice = Read-host "say a thing bro" 
    switch ($choice) {
        "1"{
            clear-host
            Write-host ""
            ipconfig
            write-host ""
            pause
            }

        "2"{
            "https://randomweb.com" | set-clipboard 
            write-host "random.com is on ur cb"
            pause


            }
        "q"{
            pause
            exit
            }

        default {
            Write-host "Invalid choice" 
            pause
            }



        }

    } while ($true)
