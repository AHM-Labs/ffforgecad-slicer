param(
    [switch]$NoCache
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$JniLibsDir = Join-Path $RepoRoot "app\src\main\jniLibs\arm64-v8a"
$AssetsSlicerDir = Join-Path $RepoRoot "app\src\main\assets\slicer"
$ImageTag = "scadforge-curaengine-builder:latest"

New-Item -ItemType Directory -Force -Path $JniLibsDir | Out-Null
New-Item -ItemType Directory -Force -Path $AssetsSlicerDir | Out-Null

Write-Host "=== Building Docker NDK image ($ImageTag) ===" -ForegroundColor Cyan
$dockerArgs = @("build", "-t", $ImageTag)
if ($NoCache) { $dockerArgs += "--no-cache" }
$dockerArgs += $ScriptDir

& docker @dockerArgs
if ($LASTEXITCODE -ne 0) {
    throw "Docker build failed with exit code $LASTEXITCODE"
}

Write-Host "=== Extracting arm64-v8a CuraEngine & definitions ===" -ForegroundColor Cyan
$containerId = (& docker create $ImageTag).Trim()
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($containerId)) {
    throw "Failed to create temporary container from $ImageTag"
}

try {
    & docker cp "${containerId}:/out/libcuraengine_cli.so" (Join-Path $JniLibsDir "libcuraengine_cli.so")
    if ($LASTEXITCODE -ne 0) { throw "Failed to copy libcuraengine_cli.so" }

    & docker cp "${containerId}:/out/definitions/fdmprinter.def.json" (Join-Path $AssetsSlicerDir "fdmprinter.def.json")
    if ($LASTEXITCODE -ne 0) { throw "Failed to copy fdmprinter.def.json" }

    & docker cp "${containerId}:/out/definitions/fdmextruder.def.json" (Join-Path $AssetsSlicerDir "fdmextruder.def.json")
    if ($LASTEXITCODE -ne 0) { throw "Failed to copy fdmextruder.def.json" }

    Write-Host "=== ELF Verification ===" -ForegroundColor Cyan
    & docker run --rm $ImageTag /bin/bash -c "/opt/android-ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf -d /out/libcuraengine_cli.so | grep NEEDED"
    if ($LASTEXITCODE -ne 0) { throw "ELF verification failed" }
}
finally {
    & docker rm -f $containerId | Out-Null
}

Write-Host "=== Output files ===" -ForegroundColor Green
Get-ChildItem $JniLibsDir | Select-Object Name, @{Name="SizeMB";Expression={[math]::Round($_.Length / 1MB, 2)}} | Format-Table -AutoSize
Get-ChildItem $AssetsSlicerDir | Select-Object Name, @{Name="SizeKB";Expression={[math]::Round($_.Length / 1KB, 2)}} | Format-Table -AutoSize
