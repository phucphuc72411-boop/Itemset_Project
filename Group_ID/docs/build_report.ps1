$ErrorActionPreference = "Stop"

$reportSource = Join-Path $PSScriptRoot "Report.md"
$reportPdf = Join-Path $PSScriptRoot "Report.pdf"
$htmlPath = Join-Path $PSScriptRoot ("Report-" + [guid]::NewGuid().ToString("N") + ".html")
$temporaryPdf = Join-Path ([System.IO.Path]::GetTempPath()) ("eclat-report-" + [guid]::NewGuid().ToString("N") + ".pdf")
$browserProfile = Join-Path ([System.IO.Path]::GetTempPath()) ("eclat-report-profile-" + [guid]::NewGuid().ToString("N"))
$edgePaths = @(
    (Join-Path $env:ProgramFiles "Microsoft\Edge\Application\msedge.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe")
)

$edge = $edgePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) {
    throw "Microsoft Edge was not found. Install Edge or adapt this script to an available PDF renderer."
}

try {
    Push-Location $PSScriptRoot
    pandoc $reportSource --standalone --mathml --css "ieee.css" -o $htmlPath
    if ($LASTEXITCODE -ne 0) {
        throw "Pandoc failed to create the report HTML (exit code $LASTEXITCODE)."
    }

    $htmlUri = ([System.Uri]$htmlPath).AbsoluteUri
    $browserProcess = Start-Process -FilePath $edge -ArgumentList @(
        "--headless",
        "--disable-gpu",
        "--no-pdf-header-footer",
        "--user-data-dir=$browserProfile",
        "--print-to-pdf=$temporaryPdf",
        $htmlUri
    ) -Wait -PassThru
    if ($browserProcess.ExitCode -ne 0 -or -not (Test-Path $temporaryPdf)) {
        throw "Microsoft Edge failed to render the report (exit code $($browserProcess.ExitCode))."
    }

    Move-Item -LiteralPath $temporaryPdf -Destination $reportPdf -Force
}
finally {
    Pop-Location
    if (Test-Path $htmlPath) {
        Remove-Item -LiteralPath $htmlPath -Force
    }
    if (Test-Path $temporaryPdf) {
        Remove-Item -LiteralPath $temporaryPdf -Force
    }
    if (Test-Path $browserProfile) {
        Remove-Item -LiteralPath $browserProfile -Recurse -Force
    }
}

Write-Output "Report PDF generated."
