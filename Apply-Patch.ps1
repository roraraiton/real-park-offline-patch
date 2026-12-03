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
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $bytes = [IO.File]::ReadAllBytes($source.FullName)
    $inputHash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '')
    $patch = $null
    foreach ($manifest in 'patch.json', 'patch-1.05.json') {
        $candidate = Get-Content -LiteralPath (Join-Path $PSScriptRoot $manifest) -Raw | ConvertFrom-Json
        if ($bytes.Length -eq $candidate.size -and $inputHash -eq $candidate.inputSha256) {
            $patch = $candidate
            break
        }
    }
    if (!$patch) {
        throw 'This patch requires a supported, unmodified Real Park 1.02 or 1.05 executable. See README.md for the SHA-256 hashes.'
    }
    if ($patch.version -ne 1) { throw 'Unknown patch format.' }
    if ($null -ne $patch.outputSize) {
        $outputSize = [int] $patch.outputSize
        if ($outputSize -lt $bytes.Length) { throw 'The patch specifies an invalid output size.' }
        [Array]::Resize([ref] $bytes, $outputSize)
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
