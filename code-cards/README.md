# Code cards

Four short Motoko programs, one per design idea, shown on screen in the video "The case for ICP". Each one compiles on its own. None is deployed; they're examples, not part of the `service_proof` canister (its reproducible build in `../scripts/build-wasm.sh` doesn't read this folder).

| File | Idea | What it shows |
|---|---|---|
| `card1_persistent.mo` | Canisters | An actor whose variables are its database. In Motoko 2.x, actors are persistent by default, so `count` and `notes` survive upgrades (as long as the new types are compatible) |
| `card2_http.mo` | Canisters | A canister answering web requests itself with `http_request`. As written it's served on the raw domain (`<id>.raw.icp0.io`); real sites certify every response (the static-site / asset canister does this) |
| `card3_ecdsa.mo` | Chain-key | `ecdsa_public_key` and `sign_with_ecdsa` through the management canister, with the production key `key_1`. The Bitcoin address is derived from a hash of the public key; full examples: `dfinity/examples` `threshold-ecdsa` (signing) and `basic_bitcoin` (addresses). Signing is restricted to the owner: without the `assert`, anyone could have the canister sign anything with its key |
| `card4_outcall.mo` | Outcalls | An HTTPS outcall with a transform. Replicated by default (every machine makes the call and they agree); `is_replicated = ?false` uses one machine. `pricing_version = ?2` selects the current outcall pricing (v1 is deprecated). Cycles attached are a ceiling; the unused part is refunded |

## Compile

With [mops](https://mops.one) installed:

```bash
cd code-cards
mops install
MOC="$(DFX_MOC_PATH=moc-wrapper mops toolchain bin moc)"
for f in card*.mo; do "$MOC" "$f" $(mops sources) -o "/tmp/${f%.mo}.wasm" && echo "$f OK"; done
```

Checked 2026-11-29: all four compile with no warnings on moc 2.2.6 + `core` 2.7.1, and on moc 2.0.0 + `core` 2.5.0.

Sample code, no warranty. The API calls (`sign_with_ecdsa`, `http_request`) cost cycles if you deploy them.
