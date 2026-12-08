# Heirloom submission pack

Track: Programmable Stock Markets. One submission, one track.
Deadline: Dec 12, 2026, 23:59 UTC. 5 posts on X and submits the form himself.

## Live contracts, Base Sepolia

- App: https://heirloom-gray-one.vercel.app
- Heirloom: https://sepolia.basescan.org/address/0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32
- tNVDA test token: https://sepolia.basescan.org/address/0xbc597f884034611702936364aa2315779e70df6e
- tAAPL test token: https://sepolia.basescan.org/address/0x13c21d8ad5773d32433f8091dc6636b1ca5963ba
- tMETA test token: https://sepolia.basescan.org/address/0x656D92E1F8bC596738830C95E72b6d0bad5B1d73 (deploy tx https://sepolia.basescan.org/tx/0xd3a907e93e2afe4a048b6de3d149e04249119b9fd7b162c9fc6d1d5f1f779203)
- tGOOGL test token: https://sepolia.basescan.org/address/0xA97a4fC202fad134fc687B5fb46352D2bBb1b6E0 (deploy tx https://sepolia.basescan.org/tx/0x7e98ecc016740ff8d57477043717fa6038ad034d21a6edc2cce5a9bb185cb753)
- tAMZN test token: https://sepolia.basescan.org/address/0x698719B3811aFBe731dC9F4deC36502dD56eb9da (deploy tx https://sepolia.basescan.org/tx/0xcac1996825ad710e1a3e5ec012af571db9006d9ac8e7c9f7227917d224f8f681)
- tTSLA test token: https://sepolia.basescan.org/address/0xcE772da30f78D6D84e600FFa8905edB6b7089444 (deploy tx https://sepolia.basescan.org/tx/0x0a1defa511aa20925e28bc91c3f33a839a976cbe541fa4ede83f82f3f5b33ba9)
- tMSFT test token: https://sepolia.basescan.org/address/0xA0822715691368763580a7e8274885125D95272E (deploy tx https://sepolia.basescan.org/tx/0x0924ffd2890f342beaa6c7a5de1956900c4264cc9ac3f178751d0ecc63f02f45)
- tSPXC test token: https://sepolia.basescan.org/address/0x44A0D79069E45219F28a8095aE5137C264e9f308 (deploy tx https://sepolia.basescan.org/tx/0xf87b60a7dee39c176c0d206e95ec9cb627b01104230907e8e5e835e8ae917348)
- tSNDK test token: https://sepolia.basescan.org/address/0x3f03E0bDd95433CCa35a04DEee67683a806d88B8 (deploy tx https://sepolia.basescan.org/tx/0xf72cf31ba0fbbf4558da31cadf02cf5b2f7dea274aa01d0fb6df101cc927cb99)
- tMSTR test token: https://sepolia.basescan.org/address/0x00e054085C23bED24bED3932aFf960bcc7d17963 (deploy tx https://sepolia.basescan.org/tx/0x24cf8995fbbb24919f6115c4aa87a2d0fed58613da7f13f886b8d37ce6e6b5ed)
- Source verified exact match on Sourcify for Heirloom, tNVDA and tAAPL. Eight newer test tokens use the same MockStock contract, all labelled test stock. Basescan source verification needs an API key.
- Proof release tx, vault 1, keeper released to heir who did nothing: https://sepolia.basescan.org/tx/0x36fb046b6e59e15d13ab4cc2c9fe1820ad263c6b832a392dab1380ba391f5441
- Heir received exactly 40 tNVDA and 25 tAAPL, checked onchain.
- Vault 2 with new stocks: 30 tMETA and 20 tTSLA deposited and released to the heir, checked onchain. Release tx https://sepolia.basescan.org/tx/0x1556883411c08dc1a5ccba91662abf35dd52ec7b114b1f2c1c27d7e2a62410f4

## Demo video script, under 90 seconds

1. Problem, 5s: "If you died tonight, your tokenized stocks would die with you. A wallet has no probate."
2. Lock, 20s: get free test stocks, create vault for an heir who knows nothing about crypto, deposit 40 tNVDA and 25 tAAPL. Show the real defaults on screen: check in every 6 months, 30 days grace.
3. Heartbeat, 10s: tap "I am here", countdown resets.
4. Silence, 30s: countdown runs out, grace runs out, keeper releases automatically. Say: "Nobody pressed anything. Not the owner, not the heir."
5. Heir, 20s: heir view. "Someone left this for you." The message from the owner, what they received, keep or cash out. End card: Heirloom, inheritance for tokenized stocks on Base.

## Build in public X drafts for 5

Draft 1, today:
Building Heirloom for @buildonbase Stocks Maxxing. If a tokenized stock holder dies or loses their keys, the stocks are gone forever. A wallet has no probate. So I am building probate for stock tokens. Heir does nothing, it just arrives.

Draft 2, contracts done:
Heirloom contracts done. Check in every 6 months, 30 days grace to rescue with one heartbeat, then anyone can trigger release and funds can only go to the heir. 28 tests passing, including a random third party releasing and gaining nothing.

Draft 3, live on Base Sepolia:
Heirloom is live on Base Sepolia. Free test stocks from the onchain faucet, one click vault, watch the countdown, go silent, and the keeper releases it to an heir who did nothing. First vault already released onchain. Try it: https://heirloom-gray-one.vercel.app

Draft 4, submission post with video:
Heirloom is my @buildonbase Stocks Maxxing entry, Programmable Stock Markets. Inheritance for tokenized stocks on Base. Lock NVDAc style stock tokens, name an heir, check in every 6 months. Go silent past 30 days grace and it releases to your heir automatically. Demo: [video] Try it: https://heirloom-gray-one.vercel.app

## Form answers, draft

Project name: Heirloom
Track: Programmable Stock Markets
One line: Inheritance vaults for tokenized stocks on Base. The heir does nothing, it just arrives.
Problem: if a tokenized stock holder dies or loses their keys, the stocks are gone forever because a wallet has no probate.
How it works: owner locks stock tokens, names an heir, heartbeats every 6 months. Miss the deadline, 30 days grace to rescue. After that, permissionless release sends everything only to the heir, triggered automatically by a keeper. Optional guardian and unlock date for a young heir, enforced in the contract.
Built during the quest: contracts, tests, keeper, frontend, all starting Dec 8, 2026. Live on Base Sepolia, source verified on Sourcify, first vault released onchain to an heir who did nothing. Contract: 0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32. App: https://heirloom-gray-one.vercel.app
Compliance note: inheritance transfer only, no buying or selling securities, no trading for US users, no shareholder or voting rights claimed, test tokens are not securities.

## Status Dec 8, 2026
- Application form submitted by 5, confirmation screen seen 13:24 WAT: Application received.
- X thread posted by 5 at 13:07 WAT Dec 8, 2026, video v4 attached to post 1 tagging @buildonbase, post 2 with live link. Screenshot proof, 43 views at 13:24 WAT. Post URL still to record.
- Remaining: final submission form with X post link by Dec 12, 2026 23:59 UTC, daily build in public posts, traction.

## Builder Code attribution

- Builder Code: bc_6zanhfd2, registered for wallet 0xa35dFf8723A1217107E994b74b0895722c190284
- ERC-8021 data suffix, schema 0: 0x62635f367a616e686664320b0080218021802180218021802180218021
- Encoding checked against ox Attribution.toDataSuffix for codes [bc_6zanhfd2], exact match.
- The frontend wraps the wallet signer, so every wallet transaction it sends appends the suffix: faucet mint, create, deposit, heartbeat, withdraw, release, approvals, and browser deployments. Contracts ignore trailing calldata.
- Proof transaction on Base Sepolia, Dec 8, 2026: https://sepolia.basescan.org/tx/0x9ab936b036866466d3e4c2c9dab128477c11d5cd27087e2987f235172a398cef
- Proof calldata: 0xde5f72fd62635f367a616e686664320b0080218021802180218021802180218021 (faucet selector, then builder code suffix ending in the 8021 marker). Status success, block 69109966.

## Real metrics from chain

Checked Dec 8, 2026 at 16:32 WAT, Base Sepolia, from deployment block 69004424 to block 69110438. Source is contract logs read over RPC. Analytics links: https://sepolia.basescan.org/address/0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32 and https://sepolia.basescan.org/address/0xbc597f884034611702936364aa2315779e70df6e and https://sepolia.basescan.org/address/0x13c21d8ad5773d32433f8091dc6636b1ca5963ba

| Metric | Value |
| --- | --- |
| Vaults created | 2 |
| Vaults released | 2 |
| Deposits | 4 (40 tNVDA, 25 tAAPL, 30 tMETA, 20 tTSLA, 115 test tokens total) |
| Released to heirs | 40 tNVDA, 25 tAAPL, 30 tMETA, 20 tTSLA, 115 test tokens total |
| Heartbeats | 1 |
| Faucet mints | 5 (200 tNVDA, 100 tAAPL, 100 tMETA, 100 tTSLA minted) |
| Token approvals | 4 |
| Successful user transactions to the contracts, from logs | 18 |
| Contract deployment transactions | 11 (Heirloom plus ten test stock tokens) |
| Unique transaction senders | 2 (vault owner and keeper) |
| Addresses involved including heir recipients | 4 |
| Unique holders per test token | 2 each for tNVDA, tAAPL, tMETA, tTSLA. Other six test tokens deployed, faucet ready, no holders yet |
| Average user transactions per sender | 9 |
| Test token supply | 200 tNVDA, 100 tAAPL, 100 tMETA, 100 tTSLA, 0 for the other six until first faucet claim |
| Vault contract balance now | 0 in both released vaults |

Form metrics that do not apply, stated plainly: Heirloom has no project token, so there are no token holders, no pool, and no trading volume. This is a Base Sepolia testnet build launched Dec 8, 2026, so DAU and WAU are not meaningful yet and are not claimed. The numbers above are the full onchain record, which so far is the end to end proof flows for vault 1 and vault 2, plus builder code proof mints. An early release attempt that reverted by design is not in the log count.
