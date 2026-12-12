# 🍻 RoundKeeper

**Buy-a-round group tabs, escrowed entirely by a Gno realm.**

Built for the **Gnome Tavern Hackathon** (Gno.land × DoraHacks, Dec 2026).

A host opens a round with a GNOT goal and a deadline — *"Gnome Tavern pizza
night, 10 GNOT by Friday"*. Anyone can chip in. The realm itself escrows
every coin, and there are exactly two ways money ever leaves:

- **Goal reached →** the host claims the whole pot, exactly once.
- **Deadline missed or host cancels →** every contributor pulls their own
  chip back, exactly once.

No admin, no fee, no upgrade path. The deployer cannot touch escrowed funds.
Every rule is readable Gno, and the board *is* the realm's `Render()` page —
no frontend, no backend.

## Live deployment (Onyx testnet, chain `onyx-1`)

- Realm: `gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper`
- Browse: https://onyx.testnets.gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper
- Deploy tx: `mhQvAG5QZCel+kxSY1eH1Us/T21k+a3JMSB7gqh02i4=` (height 1801478)
- Deployer: `g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g`

> Note: Gno testnet packages are enabled by the GPAS checker a short time
> after `addpkg`. If the page 404s, check
> https://gpas.latest.testnets.gno.land/?path=gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper

## How it works

| Call | Who | Effect |
|---|---|---|
| `OpenRound(title, goalUgnot, durationHours)` | anyone | Opens a tab; caller is host. Returns round id. |
| `ChipIn(id)` + `-send <n>ugnot` | anyone | Escrows your chip. Only plain user calls accepted, so a phantom `OriginSend` from an intermediate realm can never inflate a round. |
| `Claim(id)` | host | Pays the whole pot to the host. Goal must be reached; exactly once. |
| `Cancel(id)` | host | Closes an unfunded round early so chippers needn't wait for the deadline. |
| `Refund(id)` | chipper | Returns your own chip after cancel/expiry. Exactly once per chip. |
| `Render("")` / `Render("<id>")` | gnoweb | Board with progress bars + per-round chipper list. |
| `Status(id)`, `RoundCount()`, `Totals()` | anyone | Read-only views. |

Statuses are derived, never stored stale: `open → funded → claimed`, or
`open → expired / canceled → refunded per chipper`.

## Try it (Onyx testnet)

Get test GNOT from the faucet: https://faucet.gno.land/ (Onyx, 100 GNOT).
Then with `gnokey` (v1.8.1):

```sh
# open a round: 10 GNOT goal, 72 hours
gnokey maketx call \
  -pkgpath "gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper" \
  -func OpenRound -args "Pizza night" -args 10000000 -args 72 \
  -gas-fee 100000ugnot -gas-wanted 3000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key>

# chip in 5 GNOT to round 1
gnokey maketx call \
  -pkgpath "gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper" \
  -func ChipIn -args 1 -send 5000000ugnot \
  -gas-fee 100000ugnot -gas-wanted 3000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key>

# host claims once funded / chipper refunds after cancel or expiry
gnokey maketx call -pkgpath "gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper" \
  -func Claim -args 1 -gas-fee 100000ugnot -gas-wanted 3000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key>
```

Or run the full scripted demo: `./demo.sh` (needs a funded testnet key).

## Tests

4 filetests in `roundkeeper/filetests/` cover the funded→claim lifecycle,
cancel→refund, early-refund rejection, and non-host claim rejection:

```sh
# with the Gno toolchain (gno v1.8.1) and stdlib sources available:
cd roundkeeper && gno test . -v
# ok — 4/4 filetests pass
```

## Layout

```
roundkeeper/
  roundkeeper.gno   the realm (~300 lines, no dependencies beyond avl/ufmt)
  gnomod.toml
  filetests/        lifecycle + rejection filetests
demo.sh             scripted on-chain demo (open → chip → claim, open → cancel → refund)
SUBMISSION.md       DoraHacks submission draft
```

## Design notes

- **Escrow accounting is per-round and per-chipper** (`avl.Tree` of chips),
  so refunds never depend on other rounds' money.
- **State is zeroed before sending** in both `Claim` and `Refund`
  (checks-effects-interactions), and each path is single-use.
- **`ChipIn` rejects non-user calls**: `unsafe.OriginSend()` only describes
  coins that really landed when the caller is a plain EOA call — the same
  guard the official `disperse`/`atomicswap` examples use.
- Overfunding is allowed and goes to the host (it's a tavern round, not an
  auction); the goal is a threshold, not a cap.

## License

MIT. Built with AI assistance under the submitter's direction; every line
reviewed and tested before submission.
