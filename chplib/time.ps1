. $psscriptroot\types.ps1

function time_sync_enable {
    # redundant with the regedit in time_tz_auto ('HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters\NtpServer')
    # set to "NoSync" to disable
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
    rprop $key 'Type' 'String' 'NTP'

    w32tm /register | out-null
    svc_startup w32time ([Start]::automatic)
    svc_start_wait w32time
}

function time_cf {
    # redundant with the regedit in time_tz_auto ('HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters\NtpServer')
    $ntpsrv = "time.cloudflare.com,0x8"
    if ($ret = proc w32tm "/config /manualpeerlist:$ntpsrv /syncfromflags:manual /update") {
        write-host -f r "error setting ntpserver; errno: $ret"
        return $false
    }
    return $true
}

function time_tz_auto {
    # you have to enable location services to set your TZ automatically. Actually, no thanks
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate'
    rprop $key 'Start' 'DWORD' 3

    $key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'
    rprop $key 'Value' 'String' 'Allow'

    $key = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
    rprop $key 'Type' 'String' 'NTP'

    $key = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters '
    rprop $key 'NtpServer' 'String' 'time.cloudflare.com,0x8'

    svc_start_wait tzautoupdate
}

function time_sync {
    if ($ret = proc w32tm '/resync /force') {
        write-host -f r "error syncing with ntpserver; errno: $ret"
        return $false
    }
    return $true
}
