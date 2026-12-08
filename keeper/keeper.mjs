// Heirloom keeper. Watches vaults and triggers permissionless release the
// moment deadline plus grace passes, so the heir does nothing and it just
// arrives. Anyone can run a keeper. The caller gains nothing, funds can
// only go to the heir.
//
// Usage:
//   HEIRLOOM_ADDRESS=0x... KEEPER_PRIVATE_KEY=0x... RPC_URL=https://sepolia.base.org node keeper.mjs
//   Add --once to do a single sweep and exit.
//
// The keeper key only needs enough test ETH for gas. Never use a key that
// holds real funds for a public keeper.
import { JsonRpcProvider, Wallet, Contract } from "ethers";

const ABI = [
  "function nextVaultId() view returns (uint256)",
  "function isReleasable(uint256) view returns (bool)",
  "function release(uint256)",
  "event Released(uint256 indexed vaultId, address indexed heir, address indexed releasedBy, bool toEscrow)",
];

const address = process.env.HEIRLOOM_ADDRESS;
const key = process.env.KEEPER_PRIVATE_KEY;
const rpc = process.env.RPC_URL || "https://sepolia.base.org";
if (!address || !key) {
  console.error("Set HEIRLOOM_ADDRESS and KEEPER_PRIVATE_KEY.");
  process.exit(1);
}

const provider = new JsonRpcProvider(rpc);
const wallet = new Wallet(key, provider);
const heirloom = new Contract(address, ABI, wallet);
const once = process.argv.includes("--once");

async function sweep() {
  const next = Number(await heirloom.nextVaultId());
  for (let id = 1; id < next; id++) {
    if (await heirloom.isReleasable(id)) {
      console.log(`Vault ${id} is releasable. Releasing to its heir.`);
      const tx = await heirloom.release(id);
      const receipt = await tx.wait();
      console.log(`Vault ${id} released. Tx ${receipt.hash}`);
    }
  }
  console.log(`Sweep done. ${next - 1} vaults checked at ${new Date().toISOString()}`);
}

await sweep();
if (!once) setInterval(() => sweep().catch((e) => console.error(e.message)), 60_000);
