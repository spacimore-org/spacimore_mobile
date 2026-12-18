$ErrorActionPreference = 'Stop'

$envFile = Join-Path (Split-Path $PSScriptRoot -Parent) '..\spacimore_web\.env.local'
$envFile = [System.IO.Path]::GetFullPath($envFile)
if (-not (Test-Path -LiteralPath $envFile)) {
  throw "SpaciMore web environment file not found: $envFile"
}

$requiredNames = @(
  'NEXT_PUBLIC_SUPABASE_URL',
  'NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY'
)
$values = @{}
foreach ($line in Get-Content -LiteralPath $envFile) {
  if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$') {
    $name = $matches[1]
    if ($requiredNames -contains $name) {
      $value = $matches[2].Trim()
      if ($value.Length -ge 2 -and (
        ($value.StartsWith('"') -and $value.EndsWith('"')) -or
        ($value.StartsWith("'") -and $value.EndsWith("'"))
      )) {
        $value = $value.Substring(1, $value.Length - 2)
      }
      $values[$name] = $value
    }
  }
}

foreach ($name in $requiredNames) {
  if ([string]::IsNullOrWhiteSpace($values[$name])) {
    throw "Required public Supabase setting is missing: $name"
  }
}

$dartDefines = [ordered]@{
  SUPABASE_URL = $values['NEXT_PUBLIC_SUPABASE_URL']
  SUPABASE_PUBLISHABLE_KEY = $values['NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY']
}
$outputPath = Join-Path (Split-Path $PSScriptRoot -Parent) '.dart-define.local.json'
$json = ConvertTo-Json -InputObject $dartDefines
[System.IO.File]::WriteAllText(
  $outputPath,
  $json,
  [System.Text.UTF8Encoding]::new($false)
)
Write-Output 'Created local Dart defines using only the public Supabase URL and publishable key.'
