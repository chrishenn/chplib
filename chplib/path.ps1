. $psscriptroot\types.ps1

function path_reload {
    # note: does not guarantee any ordering is preserved
    $mach = [Environment]::GetEnvironmentVariable('path', 'Machine').split(";")
    $user = [Environment]::GetEnvironmentVariable('path', 'User').split(";")
    $joined = ($mach + $user) | select-object -unique
    $env:path = $joined -join ';'
}

function path_ls (
    [Parameter(Mandatory = $false)][Env] $cnt = [Env]::machine
) {
    switch ($cnt) {
        ([Env]::local) {
            $env:path.split(";")
        }
        default {
            [Environment]::GetEnvironmentVariable('path', [string]$cnt).split(";")
        }
    }
}

function path_in (
    [Parameter(Mandatory = $true)][string] $val,
    [Parameter(Mandatory = $false)][Env] $cnt = [Env]::machine
) {
    switch ($cnt) {
        ([Env]::local) {
            $env:path.split(";").contains("$val")
        }
        default {
            [Environment]::GetEnvironmentVariable('path', [string]$cnt).split(";").contains("$val")
        }
    }
}

function path_add (
    [Parameter(Mandatory = $true)][string] $val,
    [Parameter(Mandatory = $false)][Env] $cnt = [Env]::machine
) {
    # add entry to path if not present

    if (path_in $val $cnt) {
        return
    }
    switch ($cnt) {
        ([Env]::local) {
            $vals = $env:path.split(";")
            $vals = $vals + $val
            $env:path = $vals -join ';'
        }
        default {
            $vals = [Environment]::GetEnvironmentVariable('path', [string]$cnt).split(";")
            $vals = $vals + $val
            [Environment]::SetEnvironmentVariable('path', $vals -join ';', [string]$cnt)
        }
    }
}

function path_rm (
    [Parameter(Mandatory = $true)][string] $val,
    [Parameter(Mandatory = $false)][Env] $cnt = [Env]::machine
) {
    # remove an entry from path if present
    # does a strict (case-insensitive) -ne check against $val

    switch ($cnt) {
        ([Env]::local) {
            $vals = $env:path.split(";")
            $vals = $vals | ? {$_ -ne $val}
            $env:path = $vals -join ';'
        }
        default {
            $vals = [Environment]::GetEnvironmentVariable('path', [string]$cnt).split(";")
            $vals = $vals | ? {$_ -ne $val}
            [Environment]::SetEnvironmentVariable('path', $vals -join ';', [string]$cnt)
        }
    }
}

function path_add_reg {
    # debuggin
    $key = 'HKCU:\Environment'
    (get-itemproperty $key).path.split(';')
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
    (get-itemproperty $key).path.split(';')
}
