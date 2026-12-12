# DoraHacks submission draft — Gnome Tavern Hackathon

**Project name:** RoundKeeper — buy-a-round group tabs escrowed by a Gno realm

**Tagline:** A host opens a tab with a GNOT goal and a deadline; friends chip
in; goal reached, the host claims the pot — missed or canceled, everyone
pulls their chip back. No admin, no fee, no frontend: the board is the
realm's Render page.

**Live deployment (Onyx testnet):**
https://onyx.testnets.gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper
Realm path: `gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper`
Deploy tx: `mhQvAG5QZCel+kxSY1eH1Us/T21k+a3JMSB7gqh02i4=` (height 1801478)

**Repo:** https://github.com/kiooai11/roundkeeper-gno (TODO: confirm after push)

**Demo video:** TODO — record after GPAS enables the package (script: demo.sh,
walkthrough in DEMO.md). Max 3 min: board → open round → chip in → funded →
claim → second round cancel → refund → source on gnoweb.

## What we built

A single stateful Gno realm (~300 lines) implementing group-buy escrow:

- `OpenRound(title, goal, hours)` — host opens a tab.
- `ChipIn(id)` payable — realm escrows chips, per-chipper accounting in an
  avl tree. Non-user calls rejected so OriginSend can't be faked by an
  intermediate realm.
- `Claim(id)` — host-only, goal-gated, single-use, state zeroed before send.
- `Cancel(id)` / `Refund(id)` — host can close an unfunded round early;
  chippers pull their own chip back after cancel or deadline expiry.
- `Render()` — gnoweb board with progress bars, statuses, chipper lists, and
  copy-paste gnokey commands. No separate frontend or backend.

4 filetests pass (`gno test`), covering funded→claim, cancel→refund, and
rejection paths (early refund, non-host claim).

## Why Gno

The whole product is auditable source living on-chain: escrow rules,
accounting, and even the UI (Render) are one realm anyone can read at the
deployment link. That transparency is the pitch for group money — nobody has
to trust the host, the deployer, or a server.

## Roadmap (retention phase)

- Username display via r/sys/users instead of raw addresses.
- Round templates (recurring weekly tab) and chip notifications via events.
- Mainnet deploy after testnet hardening + a second pair of eyes on escrow
  accounting.
