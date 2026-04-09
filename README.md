<div align="center">

<img src="https://img.shields.io/badge/Solana-9945FF?style=for-the-badge&logo=solana&logoColor=white" />
<img src="https://img.shields.io/badge/Rust-000000?style=for-the-badge&logo=rust&logoColor=white" />
<img src="https://img.shields.io/badge/React_Native-20232A?style=for-the-badge&logo=react&logoColor=61DAFB" />
<img src="https://img.shields.io/badge/IPFS-65C2CB?style=for-the-badge&logo=ipfs&logoColor=white" />
<img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" />

# Fliq

**Talk. Work. Get Paid. All on Solana.**

A decentralized communication and payments app where your Solana wallet is your identity, your chat is your contract, and your invoice is a transaction.

[Architecture](./ARCHITECTURE.md) · [SDK Docs](./docs/sdk.md) · [CLI Docs](./docs/cli.md) · [Contributing](./CONTRIBUTING.md)

</div>

---

## What is Fliq

Fliq is a developer-first app that collapses four separate tools into one Solana-native workflow.

| Without Fliq | With Fliq |
|---|---|
| WhatsApp or Telegram for communication | Wallet-authenticated, end-to-end encrypted messages |
| Google Doc invoice, chased over email | Invoice raised inside the chat thread |
| SWIFT or CEX withdrawal, 2-5 days | Solana Pay, settled in under a second |
| Manual GST PDF, filed separately | Auto-generated, built into the payment flow |

Your Solana wallet address is your username. Every message you send is signed by your wallet. Every invoice you raise is settled on-chain. The proof lives on Solana and IPFS forever.

---

## Features

**Communication**
- Wallet-based identity, no email or phone required
- End-to-end encrypted messaging via libp2p and IPFS
- File sharing via IPFS with on-chain content references
- Every message cryptographically signed by sender's wallet
- Audio and video calls via WebRTC (v2)

**Payments**
- Raise a USDC invoice directly inside a chat thread
- Client pays via Solana Pay QR code, confirmed in under a second
- Auto-generate GST-compliant PDF invoice (CGST and IGST logic built in)
- TDS deduction tracker for Section 194J professional services income
- One-tap USDC to INR conversion with UPI withdrawal to any Indian bank
- x402 micropayment support for per-task or per-message billing

**Developer Tooling**
- Open SDK so any Solana dApp can embed Fliq chat threads natively
- CLI mode: pipe messages and invoices from your terminal
- Webhook support so payments trigger downstream actions (close a GitHub issue, transition a Jira ticket)
- Seeker phone optimized build

---

## Architecture Overview

```
+----------------------------------------------------------+
|                     Fliq Mobile App                      |
|              (React Native, Android + iOS)                |
+------------------+-------------------+-------------------+
                   |                   |
     +-------------+                   +-------------+
     |                                               |
+----+------------+                     +------------+----+
|  Communication  |                     |   Payments      |
|     Layer       |                     |     Layer       |
|  libp2p         |                     |  Solana Pay     |
|  IPFS           |                     |  USDC / UPI     |
+----+------------+                     +-----+-----+-----+
     |                                        |     |
+----+-------+               +---------------++  +--+-------+
|  Identity  |               |  On-Chain Layer|  |Compliance|
|  Wallet    |               |  Solana Mainnet|  |GST / TDS |
|  Auth      |               |  Anchor Program|  |FEMA      |
+------------+               +----------------+  +----------+
```

See [ARCHITECTURE.md](./ARCHITECTURE.md) for the full system design including data flow, security model, and India-specific compliance details.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | React Native |
| P2P Networking | libp2p (Rust) |
| Storage | IPFS |
| Blockchain | Solana |
| Payments | Solana Pay + USDC |
| Encryption | X25519 + AES-256-GCM |
| Smart Contracts | Anchor (Rust) |
| Event Indexing | Helius |
| INR Off-ramp | Transak / Onmeta |
| Backend | Rust (Axum) |

---

## Getting Started

### Prerequisites

- Rust 1.78 or later
- Node.js 20 or later
- Solana CLI
- A Solana wallet (Phantom or Backpack)

### Clone and build

```bash
git clone https://github.com/usefliq/fliq
cd fliq
cargo build
```

### Run the p2p node locally

```bash
cargo run --bin fliq-node
```

### Run the mobile app

```bash
cd mobile
npm install
npm run android
```

### Connect to devnet

```bash
solana config set --url devnet
solana airdrop 2
```

---

## CLI Usage

```bash
# Install
cargo install fliq-cli

# Send a message
fliq send <wallet-address> "Delivered the PR, sending invoice"

# Raise an invoice
fliq invoice <wallet-address> --amount 500 --currency USDC --description "API integration, 3 days"

# Check payment status
fliq status <invoice-id>

# Watch for incoming payments and trigger a webhook
fliq watch --on-paid "gh issue close 42"
```

---

## SDK Usage

```typescript
import { FliqThread } from '@fliq/sdk';

// Embed a payment-enabled chat thread in any Solana dApp
<FliqThread
  walletAdapter={wallet}
  counterparty="<recipient-pubkey>"
  onInvoicePaid={(invoice) => closeTicket(invoice.referenceId)}
/>
```

Full SDK docs at [docs/sdk.md](./docs/sdk.md).

---

## Repository Structure

```
fliq/
  core/           Rust p2p core (libp2p, IPFS, crypto)
  program/        Anchor smart contract (invoice records on Solana)
  mobile/         React Native app
  cli/            fliq-cli binary
  sdk/            @fliq/sdk npm package
  docs/           SDK and CLI documentation
  infra/          Infrastructure config (Fly.io, Helius, Pinata)
```

---

## Roadmap

- [x] Repo setup, Rust core scaffolding
- [ ] libp2p peer discovery and encrypted messaging
- [ ] Solana wallet authentication
- [ ] Solana Pay invoice flow in chat thread
- [ ] USDC settlement detection via Helius
- [ ] GST invoice PDF generator
- [ ] TDS tracker (Section 194J)
- [ ] UPI off-ramp integration
- [ ] React Native mobile app (Android + Seeker)
- [ ] Open SDK release
- [ ] CLI release
- [ ] Webhook support
- [ ] WebRTC audio and video calls (v2)

---

## Contributing

Fliq is MIT licensed and open to contributions. See [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines on issues, PRs, and local setup.

---

## License

MIT. See [LICENSE](./LICENSE).

---

<div align="center">

Built in India. Built on Solana.

</div>