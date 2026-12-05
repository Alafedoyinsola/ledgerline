# Deploying Ledgerline to the Gno.land testnet

- Testnet: **onyx-1**, RPC `https://rpc.latest.testnets.gno.land:443`
- Package path: `gno.land/r/g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg/ledgerline`
- Trader: `g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg`
- Customer: `g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8`

The commands below are PowerShell. `gnokey` is at `$env:USERPROFILE\go\bin\gnokey.exe`.

## 1. Fund the trader

Paste the trader address into https://faucet.gno.land (testnet). Check it arrived:

```powershell
& "$env:USERPROFILE\go\bin\gnokey.exe" query bank/balances/g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg -remote https://rpc.latest.testnets.gno.land:443
```

## 2. Put the trader key into gnokey

Package paths must match the signer's address, so deploy from the Trader account. In Adena, open Settings and reveal the recovery phrase. Then, **in your own terminal** (never paste the phrase into a chat):

```powershell
& "$env:USERPROFILE\go\bin\gnokey.exe" add trader -recover
```

It asks for a password, then the phrase. Check that the address matches `g1p8cu...wzg`:

```powershell
& "$env:USERPROFILE\go\bin\gnokey.exe" list
```

If it shows a different address, the trader is not account #0 in Adena. Add `-index 1` (or the right number) to the `add` command.

## 3. Deploy

Run from the `realm` folder of the repo (`git clone https://github.com/Alafedoyinsola/ledgerline; cd ledgerline/realm`):

```powershell
& "$env:USERPROFILE\go\bin\gnokey.exe" maketx addpkg -pkgpath "gno.land/r/g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg/ledgerline" -pkgdir . -gas-fee 1000000ugnot -gas-wanted 80000000 -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 trader
```

Then open: https://latest.testnets.gno.land/r/g1p8cuzh6waxj28793qrpd8xmqmznut4m5vvywzg/ledgerline

If it fails with "out of gas" or "insufficient fee", raise `-gas-wanted` / `-gas-fee`.

## 4. Seed the demo shop

Easiest from the browser: on the realm page, click the action links (**open a shop**, **add a customer**, **record a credit**) and sign with Adena as the Trader. Use the Customer account for **confirm** and **dispute**. Suggested data:

| Step | Account | Function | Arguments |
|---|---|---|---|
| 1 | Trader | OpenShop | `Ada Provisions, Oyingbo Market`, `NGN` |
| 2 | Trader | AddCustomer | `mama-ngozi`, `Mama Ngozi`, `g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8` |
| 3 | Trader | AddCustomer | `tunde`, `Tunde (okada rider)`, *(empty)* |
| 4 | Trader | RecordCredit | `mama-ngozi`, `45000`, `3 bags of rice` |
| 5 | Trader | RecordCredit | `mama-ngozi`, `12000`, `groundnut oil` |
| 6 | Trader | RecordCredit | `tunde`, `3500`, `bread and tea` |
| 7 | Trader | RecordPayment | `mama-ngozi`, `20000`, `part payment` |
| 8 | Customer | ConfirmEntry | `1` |
| 9 | Customer | DisputeEntry | `2`, `It was 10k, not 12k` |

Leave a step or two (such as 8 and 9) to do live in the demo video.

## 5. Submit on DoraHacks

https://dorahacks.io/hackathon/gnome-tavern → **Submit Build**. You need the testnet link, https://github.com/Alafedoyinsola/ledgerline, a demo video (script in DEMO.md) and a short description. Deadline: **18 Dec 2026, 01:00 UTC**.
