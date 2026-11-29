$prefix = "https://www.figma.com/api/mcp/asset/02fec277-72aa-4d56-9539-4bb612080171"
$assets = @(
    @{ url = "$prefix/59dc0.png";  out = "e:\RuangAksi\assets\images\logo_ruangaksi.png" },
    @{ url = "$prefix/6b2c4.svg";  out = "e:\RuangAksi\assets\icons\check_badge.svg" },
    @{ url = "$prefix/e6a00.svg";  out = "e:\RuangAksi\assets\icons\login_tab.svg" },
    @{ url = "$prefix/a56df.svg";  out = "e:\RuangAksi\assets\icons\register_tab.svg" },
    @{ url = "$prefix/39f93.svg";  out = "e:\RuangAksi\assets\icons\email_icon.svg" },
    @{ url = "$prefix/11800.svg";  out = "e:\RuangAksi\assets\icons\lock_icon.svg" },
    @{ url = "$prefix/56730.svg";  out = "e:\RuangAksi\assets\icons\eye_icon.svg" },
    @{ url = "$prefix/dba0f.svg";  out = "e:\RuangAksi\assets\icons\error_icon.svg" },
    @{ url = "$prefix/67d71.svg";  out = "e:\RuangAksi\assets\icons\spinner.svg" },
    @{ url = "$prefix/a55e4.svg";  out = "e:\RuangAksi\assets\icons\google_icon.svg" },
    @{ url = "$prefix/75cef.svg";  out = "e:\RuangAksi\assets\icons\shield_icon.svg" },
    @{ url = "$prefix/90945.svg";  out = "e:\RuangAksi\assets\icons\signal_icon.svg" },
    @{ url = "$prefix/ae35c.svg";  out = "e:\RuangAksi\assets\icons\wifi_icon.svg" },
    @{ url = "$prefix/bfc1c.svg";  out = "e:\RuangAksi\assets\icons\battery_icon.svg" }
)

foreach ($a in $assets) {
    Write-Host "Downloading $($a.out)..."
    try {
        Invoke-WebRequest -Uri $a.url -OutFile $a.out -UseBasicParsing
        Write-Host "  OK"
    } catch {
        Write-Host "  FAILED: $_"
    }
}
Write-Host "Done."
