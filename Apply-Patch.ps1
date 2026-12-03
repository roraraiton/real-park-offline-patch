[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)] [string] $Executable,
    [string] $OutputPath
)

$ErrorActionPreference = 'Stop'
$source = Get-Item -LiteralPath $Executable
if ($source.PSIsContainer) { throw 'Select the original Real Park.exe file.' }
if (!$OutputPath) {
    $OutputPath = Join-Path $source.DirectoryName 'Real Park Offline.exe'
}
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$patch = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'patch.json') -Raw | ConvertFrom-Json
if ($patch.version -ne 1) { throw 'Unknown patch format.' }

$sha = [Security.Cryptography.SHA256]::Create()
try {
    $bytes = [IO.File]::ReadAllBytes($source.FullName)
    $inputHash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '')
    if ($bytes.Length -ne $patch.size -or $inputHash -ne $patch.inputSha256) {
        throw 'This patch requires the supported, unmodified Real Park 1.02 executable. See README.md for its SHA-256.'
    }
    foreach ($edit in $patch.edits) {
        $offset = [int] $edit.offset
        $hex = [string] $edit.bytes
        if ($offset -lt 0 -or $hex.Length % 2 -ne 0 -or $offset + $hex.Length / 2 -gt $bytes.Length) {
            throw 'The patch contains an invalid byte range.'
        }
        for ($i = 0; $i -lt $hex.Length; $i += 2) {
            $bytes[$offset + ($i -shr 1)] = [Convert]::ToByte($hex.Substring($i, 2), 16)
        }
    }
    $outputHash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '')
    if ($outputHash -ne $patch.outputSha256) { throw 'Patched executable checksum did not match.' }
} finally {
    $sha.Dispose()
}

if (Test-Path -LiteralPath $destination) { throw "Output already exists: $destination" }
$temporary = Join-Path ([IO.Path]::GetDirectoryName($destination)) ([IO.Path]::GetRandomFileName())
try {
    [IO.File]::WriteAllBytes($temporary, $bytes)
    [IO.File]::Move($temporary, $destination)
} finally {
    if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
}
Write-Output "Created $destination"
