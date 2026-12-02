# kbcolors backend for ASUS TUF laptops: sets the keyboard backlight through the
# ATKACPI driver (DeviceIoControl to \\.\ATKACPI); no ASUS software is used.
# Called by kbcolors with the remembered color and brightness. Prints one line:
#   OK            done
#   ERR <text>    failed; kbcolors shows <text>
#   + <call>      with -DryRun: the call that would be made
param(
  [ValidateRange(0,255)][int]$R = 255,
  [ValidateRange(0,255)][int]$G = 255,
  [ValidateRange(0,255)][int]$B = 255,
  [ValidateRange(0,255)][int]$Brightness = 255,
  [switch]$Temporary,
  [switch]$DryRun
)
$ProgressPreference = 'SilentlyContinue'

# The color is scaled by the brightness, so 255 gives the color as is.
# b4 stores the color in firmware, b3 keeps it until the next reboot.
if ($Brightness -eq 0) {
  $calls = '50021:80000000'
} else {
  $hx = $(if ($Temporary) { 'b3' } else { 'b4' }) + '00'
  foreach ($c in $R, $G, $B) { $hx += '{0:X2}' -f [int][math]::Floor(($c * $Brightness + 127) / 255) }
  $calls = "50021:83000000;100056/10005A:${hx}eb"
}
if ($DryRun) { "+ ATKACPI DEVS $calls"; exit 0 }

$k = Add-Type -Name A -Namespace BanixKb -PassThru -MemberDefinition @'
[DllImport("kernel32.dll",SetLastError=true,CharSet=CharSet.Unicode)]public static extern IntPtr CreateFile(string n,uint a,uint s,IntPtr p,uint c,uint f,IntPtr t);
[DllImport("kernel32.dll")]public static extern bool DeviceIoControl(IntPtr h,uint c,byte[] i,uint il,byte[] o,uint ol,ref uint r,IntPtr v);
[DllImport("kernel32.dll")]public static extern bool CloseHandle(IntPtr h);
'@
$h = $k::CreateFile('\\.\ATKACPI', [uint32]3221225472, 3, [IntPtr]::Zero, 3, 0, [IntPtr]::Zero)
if ($h -eq [IntPtr](-1)) {
  $e = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
  "ERR cannot open \\.\ATKACPI (Windows error $e): is the ASUS System Control Interface driver installed?"
  exit 2
}
function U($v) { [BitConverter]::GetBytes([uint32]$v) }
$fail = $null
# A call is "id[/id...]:hexargs"; the ids are tried in order until the firmware answers 1.
foreach ($c in $calls -split ';') {
  $d, $p = $c -split ':'
  $x = [byte[]]@(for ($i = 0; $i -lt $p.Length; $i += 2) { [Convert]::ToByte($p.Substring($i, 2), 16) })
  $s = 0
  foreach ($id in $d -split '/') {
    $a = [byte[]]((U ([Convert]::ToUInt32($id, 16))) + $x)
    $b = [byte[]]((U 0x53564544) + (U $a.Length) + $a)
    $o = New-Object byte[] 16; $r = [uint32]0
    if ($k::DeviceIoControl($h, 0x0022240C, $b, $b.Length, $o, 16, [ref]$r, [IntPtr]::Zero)) { $s = [BitConverter]::ToInt32($o, 0) }
    if ($s -eq 1) { break }
  }
  if ($s -ne 1 -and -not $fail) { $fail = "the firmware refused DEVS $d (answer $s)" }
}
$k::CloseHandle($h) | Out-Null
if ($fail) { "ERR $fail"; exit 1 }
'OK'
