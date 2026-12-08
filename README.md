# Heirloom

If a tokenized stock holder dies or loses their keys, the stocks are gone forever because a wallet has no probate.

Heirloom is an inheritance vault for tokenized stocks on Base, built for the Base Stocks Maxxing Season, Programmable Stock Markets track. It is a net-new stock market primitive: probate for stock tokens. Vaults hold tokenized stock tokens such as NVDAc and AAPLc (B20 stocks on Base mainnet). The heir receives stock tokens.

## How it works

1. The owner creates a vault, deposits tokenized stock tokens, and names an heir.
2. The owner checks in with a heartbeat. Default: every 6 months.
3. Miss the deadline and a 30 day grace window opens. One heartbeat inside grace rescues the vault. The owner can also withdraw, change the heir, or close the vault any time before release.
4. After the deadline plus grace, release is permissionless. Anyone can call `release(vaultId)` and the contract sends everything only to the heir address. A keeper script watches vaults and triggers release automatically, so in practice it just arrives in the heir wallet.

The heir does nothing. The heir does not need to know Heirloom exists, or that the family held crypto. The heir may be young or aged:

- Guided heir setup: the owner records heir contact details and an optional personal message, revealed only at release. Contact details and the message are never written onchain in plain text. On release the heir gets a plain message: someone left this for you, open this link.
- Young heir: an optional guardian and unlock date. If release happens before the unlock date, funds wait in escrow in the contract. The heir withdraws only with guardian approval, or alone after the unlock date. This is enforced in the contract and tested.
- Aged heir: the heir view is one screen. What you received, what it is worth, and a guided keep or cash out choice.

## Honest limits

- Inactivity is the trigger, not a death certificate. A living owner who forgets to check in for 6 months, then ignores the full 30 day grace window, loses the vault. Reminders matter, and the UI shows the reminder design.
- No email or SMS provider is wired in this build. The UI shows the exact message that would be sent and says so. Nothing is faked.
- Guided heir wallet creation in the demo is demo only. On mainnet this is a passkey smart wallet with no seed phrase shown.
- With no wallet connected, the browser runs a faithful simulation of the contract rules, labelled demo. With a wallet connected on Base Sepolia, every action is a real transaction against the live contracts below. Test tokens (tNVDA, tAAPL) are clearly labelled test, have no value, and are not securities.
- Heirloom is inheritance transfer only. It does not enable buying or selling securities, and it is not available for trading by US users. Tokenized stocks give economic exposure only, with no shareholder or voting rights in the underlying company. Nothing here is an endorsement by Base, Coinbase, or any company whose stock is referenced. Builders are responsible for their own legal and regulatory compliance.

## What was built during the quest period

Everything in this repo was built during the Stocks Maxxing quest period, starting Dec 8, 2026: the Heirloom contract, mock test stock tokens with a free faucet, 27 Foundry tests, the keeper script, and the frontend with demo simulation, guided heir setup, guardian fields, shareable vault link, live real stock list from the Coinbase Tokenized Stocks API, live onchain counters, wallet connect with live Sepolia ETH and token balances, and the Base Sepolia deployment below. No token was launched. No lending, trading, or prediction features. One submission, one track: Programmable Stock Markets.

## Contracts

- `src/Heirloom.sol`: vaults by id. `createVaultWithDefaults` (6 month heartbeat, 30 day grace), `createVault`, `createVaultWithGuardian`, `deposit`, `heartbeat`, `withdraw`, `updateHeir`, `updateGuardian`, `closeVault`, permissionless `release`, `guardianApprove`, `withdrawEscrow`, and views for status, deadline, and releasable time. Reentrancy guarded. Owner controls work until the release moment, including inside grace. At the release moment the heir right vests.
- `src/MockStock.sol`: labelled test stock token, 8 decimals mirroring B20, free faucet so anyone can try the full flow in one click.
- `keeper/keeper.mjs`: watches vaults and auto releases. Anyone can run one. The caller gains nothing.
- `script/Deploy.s.sol`: deploys Heirloom plus tNVDA and tAAPL.

Wallet: connect in the app to see your live Base Sepolia ETH balance, token balances, address, and network. Wrong network prompts a switch. With a wallet connected, faucet, create, deposit, heartbeat, withdraw, and release are real Base Sepolia transactions. Without a wallet, the labelled demo simulation runs.

## Live on Base Sepolia

Deployed Dec 8, 2026. Source verified exact match on Sourcify for all three contracts. Basescan source verification needs an API key, so use the Sourcify links for source and Basescan for transactions.

- Heirloom: [0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32](https://sepolia.basescan.org/address/0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32), deploy tx [0xd057e731](https://sepolia.basescan.org/tx/0xd057e7311b98c424fcd35d1336f5112cd5a518ac2bee17a7854163358e59cf9f), source [Sourcify](https://sourcify.dev/server/v2/contract/84532/0x49d39e06f086eeb5e64ed8cd7ed9d8d52af90f32)
- tNVDA test token: [0xbc597f884034611702936364aa2315779e70df6e](https://sepolia.basescan.org/address/0xbc597f884034611702936364aa2315779e70df6e), deploy tx [0x413a0b3b](https://sepolia.basescan.org/tx/0x413a0b3b8bfd1ce346e29c4fc6b59f30f161c44f464f35b9041700d28edd3be4), source [Sourcify](https://sourcify.dev/server/v2/contract/84532/0xbc597f884034611702936364aa2315779e70df6e)
- tAAPL test token: [0x13c21d8ad5773d32433f8091dc6636b1ca5963ba](https://sepolia.basescan.org/address/0x13c21d8ad5773d32433f8091dc6636b1ca5963ba), deploy tx [0x9565c4cd](https://sepolia.basescan.org/tx/0x9565c4cd5f455017ce28e81cdc6287336d1a71fe3908c3035f75b14d5be5dce7), source [Sourcify](https://sourcify.dev/server/v2/contract/84532/0x13c21d8ad5773d32433f8091dc6636b1ca5963ba)

End to end proof on Sepolia, Dec 8, 2026, vault 1 with short demo timers (60 second heartbeat, 30 second grace). Real defaults stay 6 months plus 30 days.

- Faucet mint 100 tNVDA: [0x41f1d384](https://sepolia.basescan.org/tx/0x41f1d38462336eb0e7a7ff2f5c66edc2ad75df268113476250b3df6e871d9458)
- Faucet mint 100 tAAPL: [0xbf8e346a](https://sepolia.basescan.org/tx/0xbf8e346abb28c280c225442b3e825a279a7dd5f1f12d9e644aa5823700f4228c)
- Create vault 1 for heir 0x26A212EEd9086D794871DBc72541dC5E1b009005: [0x4c174bab](https://sepolia.basescan.org/tx/0x4c174babeebd5d292d5460998ebbeade3cb3afde93200341967eb48de054b74e)
- Deposit 40 tNVDA: [0x07717363](https://sepolia.basescan.org/tx/0x0771736374c8af0d1506eeaad1afcf373b32dff8e35d9048e06f7f71c18d222a)
- Deposit 25 tAAPL: [0xdbda28e7](https://sepolia.basescan.org/tx/0xdbda28e76387f9a0a293af9da59e1b33a9e150c8370cbfea14a1c43849a6c493)
- Heartbeat: [0xfe16a1a8](https://sepolia.basescan.org/tx/0xfe16a1a83a52183deaea60f9ea3ac8a6fe8315cfeda0b22401f77bcc46520b3d)
- Early release reverted, as designed. After silence past deadline plus grace, the keeper, a third party who gains nothing, released vault 1: [0x36fb046b](https://sepolia.basescan.org/tx/0x36fb046b6e59e15d13ab4cc2c9fe1820ad263c6b832a392dab1380ba391f5441)
- Heir balance checked onchain after release: exactly 40 tNVDA and 25 tAAPL. Vault status: released.

Rules allow testnet and say testnet submissions are not judged less favourably. The contract is mainnet ready for real B20 stock tokens, any ERC20 works, no code change needed.

## Run it

```bash
forge install foundry-rs/forge-std
forge test
cd web && python3 -m http.server 8091
```

Live demo: https://heirloom-gray-one.vercel.app

Open the page, get free test stocks, create a vault, deposit, heartbeat, then go silent. The keeper releases it to the heir in about 90 seconds on demo timers. Real defaults, 6 months plus 30 days, are shown beside every field.

## Submission checklist

- [x] Deploy contracts to Base Sepolia, addresses wired into the frontend, source verified on Sourcify, end to end release proven onchain
- [ ] Record demo video under 90 seconds: lock stocks, heartbeat, silence, auto release to heir who did nothing
- [ ] Public X post with the video tagging @buildonbase (5 posts himself, drafts in SUBMISSION.md)
- [ ] Submission form by Dec 12, 2026, 23:59 UTC, Programmable Stock Markets track
- [ ] Builder Codes attribution added once a builder code is registered
