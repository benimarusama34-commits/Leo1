$inDir  = ".\Models"
$outDir = ".\Models_optimized"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$env:NODE_OPTIONS = "--max-old-space-size=8192"

Get-ChildItem $inDir -File | Where-Object { $_.Extension -in ".glb", ".gltf" } | Sort-Object Name | ForEach-Object {
    $src  = $_.FullName
    $dst  = Join-Path $outDir ($_.BaseName + ".glb")

    Write-Host "`n>>> Memproses $($_.Name) ..." -ForegroundColor Cyan

    gltf-transform optimize $src $dst `
        --texture-compress webp `
        --texture-size 1024 `
        --compress meshopt `
        --simplify false `
        --join false `
        --flatten false

    if ($LASTEXITCODE -ne 0) {
        Write-Host "GAGAL: $($_.Name)" -ForegroundColor Red
        return
    }

    $before = [math]::Round($_.Length / 1MB, 2)
    $after  = [math]::Round((Get-Item $dst).Length / 1MB, 2)
    Write-Host "OK: $before MB -> $after MB" -ForegroundColor Green
}

Write-Host "`nSiap. Hasil ada di $outDir" -ForegroundColor Yellow
