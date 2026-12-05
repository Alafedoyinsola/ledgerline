# Seeds the testnet demo shop. Signs with the "trader" key in gnokey.
# gnokey asks for the key's password on each transaction.
# Usage (from the repo root):  powershell -ExecutionPolicy Bypass -File scripts\seed.ps1

$gnokey   = "$env:USERPROFILE\go\bin\gnokey.exe"
$pkg      = "gno.land/r/g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8/ledgerline"
$customer = "g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg"
$net      = @("-gas-fee", "1000000ugnot", "-gas-wanted", "20000000",
              "-chainid", "onyx-1", "-remote", "https://rpc.latest.testnets.gno.land:443")

function Invoke-Ledgerline([string]$func, [string[]]$argList) {
    Write-Host "`n>> $func $($argList -join ' | ')" -ForegroundColor Cyan
    $a = @("maketx", "call", "-pkgpath", $pkg, "-func", $func)
    foreach ($x in $argList) {
        # Windows PowerShell 5.1 drops empty arguments to native programs
        if ($x -eq "" -and $PSVersionTable.PSVersion.Major -lt 7) { $x = '""' }
        $a += @("-args", $x)
    }
    & $gnokey @a @net "trader"
    if ($LASTEXITCODE -ne 0) { Write-Host "Failed: $func" -ForegroundColor Red; exit 1 }
}

Invoke-Ledgerline "OpenShop"      @("Ada Provisions, Oyingbo Market", "NGN")
Invoke-Ledgerline "AddCustomer"   @("mama-ngozi", "Mama Ngozi", $customer)
Invoke-Ledgerline "AddCustomer"   @("tunde", "Tunde (okada rider)", "")
Invoke-Ledgerline "AddCustomer"   @("iya-bose", "Iya Bose (pepper seller)", "")
Invoke-Ledgerline "RecordCredit"  @("mama-ngozi", "45000", "3 bags of rice")
Invoke-Ledgerline "RecordCredit"  @("mama-ngozi", "12000", "groundnut oil")
Invoke-Ledgerline "RecordCredit"  @("tunde", "3500", "bread and tea")
Invoke-Ledgerline "RecordCredit"  @("iya-bose", "18000", "2 bags of sugar")
Invoke-Ledgerline "RecordPayment" @("mama-ngozi", "20000", "part payment")
Invoke-Ledgerline "RecordPayment" @("iya-bose", "18000", "paid in full")

Write-Host "`nDone. Open https://latest.testnets.gno.land/r/g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8/ledgerline:shop/g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8" -ForegroundColor Green
Write-Host "Then, as the Customer in Adena, confirm entry 1 and dispute entry 2 (best done live in the demo video)."
