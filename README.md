# asus

ASUS scripts for banix: keyboard backlight of TUF laptops through ATKACPI, no ASUS software.

| field | value |
|---|---|
| kind | sys |
| version | 0.2.0 |
| category | vendor |
| vendor | asus |
| files | `asus/kbcolors.ps1` |
| depends | [vendor][] |
| license | MIT |

Installs `asus\kbcolors.ps1` into the banix root. [vendor][] runs it when `vendor` reports `asus`. It talks to the ASUS System Control Interface driver directly (`DeviceIoControl` to `\\.\ATKACPI`): brightness 0 turns the backlight off, otherwise the color is scaled by the brightness and stored in firmware, or kept until reboot with `-Temporary`.

The script is PowerShell (Windows PowerShell 5.1, which Windows has since 10), so the repository is `asus-sys-in-powershell-for-pm_batget`; batget skips it on a Windows without `powershell.exe`. Up to 0.1.0 it was named `asus-sys-in-batchfile-for-pm_batget`.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install asus
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[vendor]: https://github.com/slnknrr-dev/vendor-cli-in-batchfile-for-pm_batget
