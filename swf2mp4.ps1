$ffdec  = "ffdec.bat"
$ffmpeg = "ffmpeg.exe"

$swfFiles = Get-ChildItem -Filter *.swf

foreach ($swf in $swfFiles) {
    Write-Host "`n=== Processing $($swf.Name) ==="

    $safeBase  = ($swf.BaseName -replace '[^a-zA-Z0-9_-]', '_')
    $frameDir  = "$safeBase-frames"
    $outputMp4 = "$($swf.DirectoryName)\$safeBase.mp4"

    New-Item -ItemType Directory -Force -Path $frameDir | Out-Null
    & $ffdec -export frame $frameDir $swf.FullName

    $pngs = Get-ChildItem "$frameDir\*.png"
    if ($pngs.Count -eq 0) {
        Write-Host "[!] No frames exported, will skip." -ForegroundColor Red
        Remove-Item $frameDir -Recurse -Force
        continue
    }

    Write-Host "Exported $($pngs.Count) frames."

    $i = 1
    foreach ($img in $pngs | Sort-Object { [int]($_.BaseName) }) {
        $newName = "frame{0:00000}.png" -f $i
        Rename-Item -LiteralPath $img.FullName -NewName $newName
        $i++
    }

    $inputPattern = Join-Path $frameDir "frame%05d.png"
    Write-Host "Converting to $outputMp4"

    & $ffmpeg -y -framerate 30 -i "$inputPattern" ` -pix_fmt yuv420p -vcodec libx264 "$outputMp4"
    Remove-Item $frameDir -Recurse -Force

    Write-Host "Finished $outputMp4"
}