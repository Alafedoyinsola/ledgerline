# Deploying Ledgerline to the Gno.land testnet

Check the current testnet chain ID first at https://docs.gno.land/resources/gnoland-networks (it was `onyx-1` in December 2026).

## 1. Create a key (you do this; keep the 24 words private)

```sh
gnokey add trader
gnokey list            # copy your g1... address
```

Make a second key to play the customer in the demo:

```sh
gnokey add customer
```

## 2. Get test GNOT

Paste each address into https://faucet.gno.land and pick the testnet. Check the balance:

```sh
gnokey query bank/balances/<TRADER_ADDRESS> -remote https://rpc.latest.testnets.gno.land:443
```

## 3. Set the package path

Packages must live under your own address. Edit `realm/gnomod.toml`:

```toml
module = "gno.land/r/<TRADER_ADDRESS>/ledgerline"
gno = "0.9"
```

## 4. Deploy

```sh
cd realm
gnokey maketx addpkg \
  -pkgpath "gno.land/r/<TRADER_ADDRESS>/ledgerline" \
  -pkgdir . \
  -gas-fee 10000000ugnot -gas-wanted 50000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 \
  trader
```

Open `https://latest.testnets.gno.land/r/<TRADER_ADDRESS>/ledgerline`.

## 5. Seed demo data

```sh
R="gno.land/r/<TRADER_ADDRESS>/ledgerline"
NET="-gas-fee 1000000ugnot -gas-wanted 10000000 -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443"

gnokey maketx call -pkgpath $R -func OpenShop -args "Ada Provisions, Oyingbo Market" -args NGN $NET trader
gnokey maketx call -pkgpath $R -func AddCustomer -args mama-ngozi -args "Mama Ngozi" -args <CUSTOMER_ADDRESS> $NET trader
gnokey maketx call -pkgpath $R -func AddCustomer -args tunde -args "Tunde (okada)" -args "" $NET trader
gnokey maketx call -pkgpath $R -func RecordCredit -args mama-ngozi -args 45000 -args "3 bags of rice" $NET trader
gnokey maketx call -pkgpath $R -func RecordCredit -args mama-ngozi -args 12000 -args "groundnut oil" $NET trader
gnokey maketx call -pkgpath $R -func RecordCredit -args tunde -args 3500 -args "bread and tea" $NET trader
gnokey maketx call -pkgpath $R -func RecordPayment -args mama-ngozi -args 20000 -args "part payment" $NET trader

# as the customer: entry ids are shown on the shop page
gnokey maketx call -pkgpath $R -func ConfirmEntry -args 1 $NET customer
gnokey maketx call -pkgpath $R -func DisputeEntry -args 2 -args "It was 10k, not 12k" $NET customer
```

If a transaction fails with "insufficient fees" or "out of gas", raise `-gas-fee` / `-gas-wanted`.

## 6. Submit on DoraHacks

https://dorahacks.io/hackathon/gnome-tavern. You need the testnet link, the public GitHub repo, this README, a demo video and a short description. Deadline: **18 Dec 2026, 01:00 UTC**.
