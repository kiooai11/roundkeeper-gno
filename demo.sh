#!/bin/bash
# RoundKeeper on-chain demo (Onyx testnet). Needs: gnokey + funded key "keeper".
set -e
PKG="gno.land/r/g17mduxjadprddcpjmqc642vfez9lestu9uwpg9g/roundkeeper"
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
KEY="${KEY:-keeper}"
call() {
  gnokey maketx call -pkgpath "$PKG" -gas-fee 100000ugnot -gas-wanted 3000000 \
    -broadcast -chainid onyx-1 -remote "$REMOTE" "$@" "$KEY"
}
echo "== board before =="
gnokey query vm/qrender -data "$PKG:" -remote "$REMOTE"
echo "== open round (10 GNOT goal, 72h) =="
call -func OpenRound -args "Gnome Tavern pizza night" -args 10000000 -args 72
echo "== chip in 6 + 5 GNOT (round id = latest; adjust if needed) =="
ID="${1:-1}"
call -func ChipIn -args "$ID" -send 6000000ugnot
call -func ChipIn -args "$ID" -send 5000000ugnot
gnokey query vm/qrender -data "$PKG:$ID" -remote "$REMOTE"
echo "== host claims =="
call -func Claim -args "$ID"
echo "== round 2: open, chip 3, cancel, refund =="
call -func OpenRound -args "Canceled tab" -args 50000000 -args 72
ID2=$((ID+1))
call -func ChipIn -args "$ID2" -send 3000000ugnot
call -func Cancel -args "$ID2"
call -func Refund -args "$ID2"
echo "== board after =="
gnokey query vm/qrender -data "$PKG:" -remote "$REMOTE"
