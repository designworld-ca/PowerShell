# Run this command with PowerShell to validate that a port on another machine is open


    Test-NetConnection -Port 53 -ComputerName 192.0.2.10 -InformationLevel Detailed

# Typical output

    ComputerName            : 192.0.2.10
    RemoteAddress           : 192.0.2.10
    RemotePort              : 53
    NameResolutionResults   : 192.0.2.10
                              aaa.bbb.ccc
    MatchingIPsecRules      : 
    NetworkIsolationContext : Private Network
    IsAdmin                 : False
    InterfaceAlias          : Ethernet
    SourceAddress           : 192.0.2.20
    NetRoute (NextHop)      : 192.0.2.1
    TcpTestSucceeded        : True



   # References
   https://stackoverflow.com/questions/273159/how-do-i-determine-if-a-port-is-open-on-a-windows-server
