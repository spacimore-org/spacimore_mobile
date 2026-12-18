$ErrorActionPreference = 'Stop'

& (Join-Path $PSScriptRoot 'configure-local.ps1')
if (-not $?) {
  exit 1
}

Set-Location (Split-Path $PSScriptRoot -Parent)
& flutter run `
  '--dart-define-from-file=.dart-define.local.json' `
  '--dart-define=SPACIMORE_API_URL=https://spacimore.vercel.app' `
  @args
exit $LASTEXITCODE
