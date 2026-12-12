# Demo script (≤3 min) — record after package is enabled on gnoweb

Preflight: `gnokey query vm/qrender -data 'gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper:' -remote https://rpc.onyx.testnets.gno.land:443`
must return the board. Fund keeper key ≥20 test GNOT (faucet.gno.land).

1. (0:00) Open https://onyx.testnets.gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper
   — "RoundKeeper: buy-a-round tabs escrowed by the realm itself. This page
   is the contract's Render output — no frontend, no server."
2. (0:20) Terminal: `./demo.sh` step 1 — OpenRound "Gnome Tavern pizza
   night", goal 10 GNOT, 72h. Refresh board: round #N appears, progress bar empty.
3. (0:50) ChipIn 6 GNOT, refresh: bar 60%. ChipIn 5 GNOT: status flips to
   funded, pot 11/10 GNOT, chipper list shows the address.
4. (1:30) Claim as host. Refresh: status claimed, totals updated.
   "Goal reached, host claims the pot — exactly once; a second claim panics."
5. (1:55) Open round 2 (goal 50 GNOT), chip 3 GNOT, Cancel as host,
   Refund as chipper. "Missed or canceled, everyone pulls their chip back.
   The deployer can't touch escrowed funds — only these two paths move money."
6. (2:30) gnoweb $source view: scroll roundkeeper.gno — Claim/Refund guards,
   ChipIn user-call check. End on README + tests (4/4 filetests).

Fallback if video tooling fails: screenshots of steps 1/3/4/5 + this script.
