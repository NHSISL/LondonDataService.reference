param(
    [string]$EnvFile = ".env"
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $EnvFile)) {
    throw "Env file not found: $EnvFile"
}

$loaded = 0

Get-Content -Path $EnvFile | ForEach-Object {
    $line = $_.Trim()

    if (-not $line) { return }
    if ($line.StartsWith('#')) { return }

    $parts = $line -split '=', 2
    if ($parts.Count -ne 2) { return }

    $name = $parts[0].Trim()
    $value = $parts[1].Trim()

    if ($name.Length -eq 0) { return }

    # Remove optional surrounding quotes from values.
    if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
        $value = $value.Substring(1, $value.Length - 2)
    }

    [Environment]::SetEnvironmentVariable($name, $value, 'Process')
    $loaded++
}

Write-Host "Loaded $loaded environment variables from $EnvFile into process scope."
