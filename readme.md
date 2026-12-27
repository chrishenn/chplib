# Chris Pwsh Lib (chplib)

A pwsh library to support my standard windows 11 tweaks, debloating, and config

These repos are meant to be used together:

- https://github.com/chrishenn/unattend
- https://github.com/chrishenn/chplib
- https://github.com/chrishenn/scoops
- https://github.com/chrishenn/drivers

## usage

This repo is built into a powershell module that can be installed via:
- scoop manifest (https://github.com/chrishenn/scoops)
- powershell gallery (https://www.powershellgallery.com/packages/chplib)

Install via scoop:

```pwsh
scoop bucket add chris https://github.com/chrishenn/scoops
scoop install chris/chplib
```

Install via powershell gallery:

```pwsh
install-module chplib
```

See available functions:

```pwsh
gcm -module chplib
```

The exported types are dot-sourced by ScriptsToProcess on module import; see `chplib/chplib.psd1::ScriptsToProcess` to 
inspect them.

## dev

tag and push a release

```pwsh
# - manually bump the release version in the `version` file
# - tag and push a release
mise release
```

tag and push a release: manual steps

```pwsh
# manually bump the version number in ./version

# generate module metadata and populate into chplib.psm1, chplib.psd1
pwsh -c ./build.ps1

# create a tagged release to kick off a github action
# - build github release for my scoop manifest
# - publish to powershell gallery
#   - note: gallery releases are immutable

# pwsh:
$ver = get-content $pwd\version
# bash:
ver=$(sed '1!d' version)

# pwsh manual full snippet
pwsh -c ./build.ps1
$ver = get-content $pwd\version
git add -A
git commit -am "release: $ver"
git push
git tag -a "v$ver" -m "v$ver" 
git push --tags
```

## todo

- autostart entry toggling