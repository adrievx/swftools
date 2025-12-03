$videos = Get-ChildItem -Path . -Filter *.mp4
foreach ($video in $videos) {
    $probe = ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$($video.FullName)"

    $resolution = $probe.Trim()

    if (-not $resolution) {
        Write-Host "Could not read resolution for $($video.Name)"
        continue
    }

    $folderPath = Join-Path -Path . -ChildPath $resolution
    if (-not (Test-Path $folderPath)) {
        New-Item -ItemType Directory -Path $folderPath | Out-Null
    }

    $destination = Join-Path $folderPath $video.Name
    Move-Item -Path $video.FullName -Destination $destination

    Write-Host "Moved $($video.Name) to $resolution"
}

Write-Host "Completed"