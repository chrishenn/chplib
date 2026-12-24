function update_all {
    write-host -f c 'update'
    start-service wuauserv

    $loops = 20
    while (! ($svc = get-service wuauserv)) {
        start-service wuauserv
        start-sleep 3
        $loops -= 1
        if ($loops -le 0) {
            break
        }
    }

    if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
        Install-Module PSWindowsUpdate -force -SkipPublisherCheck
    }
    Import-Module PSWindowsUpdate

    $loops = 10
    while ($loops -ge 0) {
        try {Install-WindowsUpdate -NotTitle OneDrive -AcceptAll -IgnoreReboot}
        catch {
            write-host -f y "install-windowsupdate failed; retrying for $loops times"
            continue
        }
        break
    }
}

function update_activate (
    [string] $mthd = '/HWID'
) {
    write-host -f c 'activate'
    try {
        iex "& {$(irm https://get.activated.win)} $mthd"
    } catch {
        write-host -f r "SETUP: activate failed for method: $mthd"
    }
}