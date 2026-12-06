# Ledgerline

**An on-chain credit book for market traders, one both the trader and the customer can trust.**

Across Africa, small traders sell on credit every day: a bag of rice now, pay on Friday. The record is a paper notebook. When it gets lost, or the customer remembers a smaller number, the trader loses the money, and the customer who always pays has nothing to show for it.

Ledgerline puts that notebook on Gno.land:

- The **trader** records each credit ("Mama Ngozi took 3 bags of rice, ₦45,000") and each payment.
- The **customer** confirms or disputes every entry from their own wallet. Disputed entries stop counting until the trader fixes them.
- Every confirmed repayment adds to a **credit history** that follows the customer to any shop, a first financial record for people who have none.

Live on the Gno.land testnet (onyx-1):

- **v2** (clerks, used by the [OjaLine](https://github.com/Alafedoyinsola/ojaline) phone line): https://latest.testnets.gno.land/r/g1purdlspz8uz6k9pmrqxwpdjgmxalfcuqfye6f9/ledgerline
- v1 (original release): https://latest.testnets.gno.land/r/g1mwd23k6r67y8lzespg544ftng537d3qgsu6mh8/ledgerline

## How it works

| Who | Action | Function |
|---|---|---|
| Trader | Open a credit book | `OpenShop(name, currency)` |
| Trader | Add a customer (wallet optional) | `AddCustomer(handle, name, wallet)` |
| Trader | Link a customer's wallet later | `LinkWallet(handle, wallet)` |
| Trader | Goods taken on credit | `RecordCredit(handle, amount, note)` |
| Trader | Money paid back | `RecordPayment(handle, amount, note)` |
| Trader | Withdraw a mistake | `CancelEntry(id)` |
| Trader | Let a clerk record for the shop (max 5) | `AuthorizeClerk(addr)` |
| Trader | Take a clerk's rights away | `RevokeClerk(addr)` |
| Clerk | Add a customer for the shop | `ClerkAddCustomer(shop, handle, name)` |
| Clerk | Record a credit or payment for the shop | `ClerkRecordCredit(shop, handle, amount, note)`, `ClerkRecordPayment(...)` |
| Customer | Agree with an entry | `ConfirmEntry(id)` |
| Customer | Disagree, with a reason | `DisputeEntry(id, reason)` |

Read-only, for other realms or `vm/qeval`: `Balance(shop, handle)`, `CreditHistory(wallet)`, `IsClerk(shop, addr)`, and the line formats agents read: `ShopInfo(shop)`, `CustomerList(shop)`, `RecentEntries(shop, n)`.

### Clerks (v2)

A trader can authorize a **clerk**, such as the OjaLine phone line, to record credits and payments in their book. A clerk can only add customers and record entries for shops that authorized it. It can't cancel, confirm or dispute, it can't be a customer, and the trader can revoke it at any time. Every entry a clerk writes is marked "via clerk" on the page and in its events.

### Pages (rendered by gnoweb)

- `:` home: what Ledgerline is, live totals, every shop
- `:shop/<address>` a trader's book, customers sorted by who owes most, latest entries
- `:shop/<address>/<handle>` one customer's statement
- `:wallet/<address>` a customer's credit history across all shops

Every page has action links (`$help&func=...`) that open gnoweb's transaction form with the right arguments filled in, so the whole app works from a browser with the Adena wallet. No separate frontend is needed.

## Rules the realm enforces

- The caller's address **is** the shop (`cur.Previous().Address()`), so only a trader can write to their own book.
- Only the wallet linked to a customer can confirm or dispute that customer's entries. The trader can't confirm for them.
- A wallet is linked once, and a shop can't be its own customer.
- A payment can't be more than the customer owes. Amounts must be positive.
- Disputed and cancelled entries are excluded from balances. Cancelled entries can't be confirmed.
- All user text (names, notes, reasons) goes through `p/nt/markdown/sanitize` before rendering, so it can't inject markdown.
- Every state change emits an event (`CreditRecorded`, `PaymentRecorded`, `EntryConfirmed`, `EntryDisputed`, `EntryCancelled`, `ShopOpened`, `CustomerAdded`, `WalletLinked`) for indexers.

## Run it locally

Needs Go 1.25+ and the Gno tools (`gno`, `gnodev`, `gnokey`).

```sh
cd realm
gno test -v .        # run the test suite
gnodev .             # local chain + gnoweb at http://localhost:8888
```

On native Windows, `gno` can't yet download dependencies (it builds paths with `\`). Use WSL, or copy `realm/` into a Gno checkout at `examples/gno.land/r/dev/ledgerline` and run `gno test` and `gnodev` from there.

## Deploy to the testnet

See [DEPLOY.md](DEPLOY.md).

## Roadmap

- **Voice front end:** [OjaLine](https://github.com/Alafedoyinsola/ojaline), in progress. Traders call a phone number and say "Mama Ngozi paid five thousand", and an AI voice agent records it in Ledgerline through the clerk feature. No smartphone or data needed.
- Payment reminders to customers with overdue balances.
- Settle debts in GNOT or stablecoins directly through the realm.
- Let other realms (lenders, savings groups) read `CreditHistory` to offer credit to customers with a good record.

## License

MIT
