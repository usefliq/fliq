# Fliq — System Architecture & Design

> Talk. Work. Get Paid. All on Solana.

A decentralized, developer-first communication and payments app where your Solana wallet is your identity, your chat is your contract, and your invoice is a transaction.

---

## Table of Contents

- [Overview](#overview)
- [High-Level Architecture](#high-level-architecture)
- [Core Layers](#core-layers)
  - [Identity Layer](#identity-layer)
  - [Communication Layer](#communication-layer)
  - [Payments Layer](#payments-layer)
  - [Compliance Layer](#compliance-layer)
  - [Developer SDK Layer](#developer-sdk-layer)
- [Data Flow](#data-flow)
- [Tech Stack](#tech-stack)
- [Mobile Architecture](#mobile-architecture)
- [Infrastructure](#infrastructure)
- [Security Model](#security-model)
- [India-Specific Considerations](#india-specific-considerations)
- [Milestones](#milestones)

---

## Overview

Fliq is built from scratch as a decentralized communication and payments platform. There is no upstream fork. Every layer, from peer-to-peer messaging to on-chain invoice settlement, is designed and implemented as original work.

The core problem Fliq solves: a freelance developer in the Solana ecosystem today uses WhatsApp for communication, Google Docs for invoicing, SWIFT for payment, and manual PDFs for GST compliance. That is four tools, four friction points, and zero cryptographic proof anything happened. Fliq collapses all four into one workflow anchored to a Solana wallet.

---

## High-Level Architecture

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
|                 |                     |                 |
|  libp2p         |                     |  Solana Pay     |
|  IPFS           |                     |  USDC           |
|  WebRTC (v2)    |                     |  UPI off-ramp   |
+----+------------+                     +-----+-----+-----+
     |                                        |     |
     |                               +--------+  +--+-------+
     |                               |           |          |
+----+-------+               +-------+---+  +----+------+  |
|  Identity  |               |  On-Chain |  | Compliance|  |
|  Layer     |               |  Layer    |  |  Layer    |  |
|            |               |           |  |           |  |
|  Wallet    |               |  Solana   |  |  GST PDF  |  |
|  Auth      |               |  Mainnet  |  |  TDS      |  |
|  Signing   |               |  Devnet   |  |  FEMA     |  |
+------------+               +-----------+  +-----------+  |
                                                           |
                                              +-----------+
                                              |  SDK Layer |
                                              |  CLI Mode  |
                                              |  Webhooks  |
                                              +-----------+
```

---

## Core Layers

### Identity Layer

Fliq has no username/password system and no email registration. Identity is entirely wallet-native.

**Wallet Authentication**

A user connects their Solana wallet (Phantom, Backpack, or any wallet supporting the Solana wallet adapter standard). On first launch, the app prompts the user to sign a nonce message. The signed payload is verified client-side. There is no server that stores credentials.

```
User opens Fliq
  -> App generates a nonce
  -> User signs nonce with their wallet private key
  -> App verifies signature against wallet public key
  -> Public key becomes the user's global identity
```

**Identity Resolution**

Wallet addresses are long and unreadable. Fliq resolves human-readable names in this priority order:

1. Bonfida SNS (.sol domain) if the wallet holds one
2. Cardinal Twitter handle if linked on-chain
3. Abbreviated wallet address (first 4 + last 4 chars) as fallback

No centralized name registry is operated by Fliq. All name resolution is read from Solana on-chain data.

**Message Signing**

Every message sent through Fliq is cryptographically signed by the sender's wallet. This creates a tamper-proof communication record. A client or counterparty can verify any message was authored by a specific wallet address at a specific time.

---

### Communication Layer

Built from scratch using libp2p for peer-to-peer networking and IPFS for content-addressed storage.

**Peer Discovery and Connection**

```
Peer A (wallet: AAA...)      Peer B (wallet: BBB...)
        |                            |
        +------- libp2p DHT ---------+
        |    (discover each other)   |
        |                            |
        +------- Direct P2P ---------+
               (encrypted channel)
```

Peers are discovered via libp2p's Kademlia DHT. The peer ID is derived deterministically from the wallet public key so no separate identity is needed at the networking layer.

**Message Encryption**

All messages are end-to-end encrypted using X25519 key exchange (Diffie-Hellman over Curve25519). The shared secret is derived from both parties' wallet keypairs. No third party, including Fliq's infrastructure, can read message content.

Encryption flow:

```
Sender wallet keypair + Recipient public key
  -> X25519 shared secret
  -> AES-256-GCM encryption of message payload
  -> Encrypted payload stored on IPFS
  -> IPFS CID referenced in libp2p message envelope
  -> Envelope signed by sender wallet
```

**IPFS Storage**

Message content, attachments, and invoice documents are stored on IPFS. Only the CID (content identifier) travels over the wire. This keeps the p2p transport layer lightweight and makes content verifiable by anyone with the CID.

Pinning strategy:

- Hot content (last 30 days): pinned to Fliq-operated IPFS nodes via Pinata or web3.storage
- Cold content: user is responsible for their own archival, or can use any IPFS pinning service
- Invoice PDFs: pinned permanently as they are legal documents

**Message Types**

```
MessageEnvelope {
  version:    u8
  sender:     Pubkey          // Solana wallet address
  recipient:  Pubkey
  timestamp:  i64
  type:       MessageType     // Text | File | Invoice | InvoiceSettled
  cid:        String          // IPFS CID of encrypted payload
  signature:  [u8; 64]        // Ed25519 signature over above fields
}
```

**Thread Model**

Conversations are 1-to-1 or group threads. A thread ID is the sorted concatenation of participant wallet addresses, hashed. This means any two parties can independently derive the same thread ID without a server.

For groups, the thread ID is a hash of the sorted member list at creation time. Adding members creates a new thread.

---

### Payments Layer

The payments layer is built natively on Solana and uses USDC as the settlement currency throughout.

**Invoice Creation**

An invoice is raised directly inside a chat thread. The sender specifies:

- Amount in USDC or INR (auto-converted at current rate)
- Description / line items
- Due date
- TDS applicability (Section 194J for professional services)
- GST applicability (CGST/IGST based on parties' states)

The invoice is serialized, stored on IPFS, and the CID is sent as a message in the thread.

**Solana Pay Integration**

Payment requests follow the Solana Pay specification. The client generates a payment request URL encoding:

```
solana:<recipient>?amount=<USDC_amount>&spl-token=<USDC_mint>&reference=<invoice_id>&label=<label>&message=<message>
```

This URL is rendered as a QR code inside the chat. Any Solana Pay compatible wallet can scan and pay. Settlement is confirmed within one slot (approximately 400ms on mainnet).

**On-Chain Invoice Record**

Fliq writes a minimal on-chain record for each paid invoice using a lightweight Solana program (smart contract). This record contains:

```
InvoiceRecord {
  invoice_id:    Pubkey      // deterministic from thread + sequence
  payer:         Pubkey
  payee:         Pubkey
  amount_usdc:   u64         // in lamports of USDC (6 decimals)
  ipfs_cid:      String      // full invoice PDF on IPFS
  settled_at:    i64
  bump:          u8
}
```

This gives both parties a permanent, permissionless proof of payment anchored to Solana.

**Payment Settlement Detection**

Fliq monitors the `reference` field of Solana Pay transactions using the Helius webhook API. When a matching transaction is detected on-chain, the invoice status in the thread updates to "Paid" in real time.

```
Helius webhook -> Fliq backend -> WebSocket push to both clients
```

**x402 Micropayments**

For per-task or per-message billing, Fliq implements the x402 payment protocol. This enables HTTP-native micropayments where a client can pay for individual API calls, messages, or task completions without a prior agreement.

**UPI Off-ramp**

USDC-to-INR conversion and UPI withdrawal is handled via integration with a regulated VASP partner (initially Transak or Onmeta, both of which have Indian regulatory coverage). The flow:

```
Payee holds USDC in wallet
  -> Initiates "Send to Bank" from Fliq
  -> Fliq calls VASP API with amount + UPI ID
  -> VASP converts USDC to INR at live rate
  -> Funds arrive in payee's bank account via IMPS/NEFT
  -> Typical settlement: under 30 minutes
```

---

### Compliance Layer

This layer is what differentiates Fliq from any foreign-built product in the Indian market.

**GST Invoice Generation**

Fliq auto-generates a GST-compliant PDF invoice for every settled payment. The generator handles:

- CGST (9%) + SGST (9%) for intra-state transactions (both parties in same state)
- IGST (18%) for inter-state transactions
- State detection from user's KYC-linked GSTIN
- Mandatory fields: GSTIN of supplier, GSTIN of recipient, SAC code (9983 for software services), place of supply, HSN/SAC, tax breakup

The PDF is generated from a template that matches the format accepted by the GST portal for upload. It is stored on IPFS and pinned permanently.

**TDS Tracker**

Section 194J of the Income Tax Act mandates 10% TDS on professional fees above Rs 30,000 per year per payer-payee pair. Fliq tracks:

- Cumulative payments received from each payer wallet (mapped to PAN via optional KYC)
- Alerts when the Rs 30,000 threshold is approaching
- TDS certificate (Form 16A equivalent) data export for filing

**FEMA Compliance**

Foreign payments received in USDC are subject to FEMA reporting requirements. Fliq surfaces:

- A reminder when a payment from a foreign wallet exceeds the threshold
- Export of transaction data in the format required for FIRC (Foreign Inward Remittance Certificate) application

---

### Developer SDK Layer

Fliq is built with composability as a first-class constraint.

**Open SDK**

The Fliq SDK allows any Solana dApp to embed Fliq chat threads natively:

```typescript
import { FliqThread } from '@fliq/sdk';

// Embed a payment-enabled chat thread in any dApp
<FliqThread
  walletAdapter={wallet}
  counterparty="<recipient-pubkey>"
  onInvoicePaid={(invoice) => closeTicket(invoice.referenceId)}
/>
```

**CLI Mode**

Fliq ships a CLI for developers who live in the terminal:

```bash
# Send a message
fliq send <wallet-address> "Delivered the PR, sending invoice"

# Raise an invoice
fliq invoice <wallet-address> --amount 500 --currency USDC --description "API integration, 3 days"

# Check payment status
fliq status <invoice-id>

# Watch for incoming payments
fliq watch --on-paid "gh issue close 42"
```

**Webhook Support**

Payments trigger configurable webhooks, enabling automation:

```json
{
  "event": "invoice.paid",
  "invoice_id": "...",
  "amount_usdc": 500,
  "payer": "<wallet>",
  "actions": [
    { "type": "github", "action": "close_issue", "issue": 42 },
    { "type": "jira", "action": "transition", "status": "Done" }
  ]
}
```

---

## Data Flow

### End-to-end: Message to Paid Invoice

```
1. Arjun opens thread with Priya (both identified by wallet pubkey)

2. Arjun types message
   -> Encrypted with X25519 shared secret
   -> Stored on IPFS (returns CID)
   -> MessageEnvelope signed with Arjun's wallet
   -> Sent to Priya via libp2p

3. Priya receives envelope
   -> Verifies Arjun's signature
   -> Fetches encrypted payload from IPFS using CID
   -> Decrypts with shared secret
   -> Displays message

4. Arjun raises invoice inside thread
   -> Invoice struct serialized, GST + TDS applied
   -> Invoice PDF generated, stored on IPFS
   -> Solana Pay QR code rendered in thread

5. Priya scans QR or taps Pay
   -> Solana Pay transaction broadcast
   -> Confirmed in ~400ms
   -> Helius webhook fires

6. Fliq backend receives webhook
   -> Writes InvoiceRecord to Solana via program
   -> Pushes "Paid" status to both clients via WebSocket

7. GST invoice PDF auto-generated and pinned on IPFS
8. Both parties can download PDF and export for tax filing
```

---

## Tech Stack

| Layer | Technology | Rationale |
|---|---|---|
| Mobile | React Native | Cross-platform, Solana wallet adapter support, Seeker-optimized |
| P2P Networking | libp2p (Rust) | Battle-tested, handles NAT traversal, DHT peer discovery |
| Storage | IPFS | Content-addressed, decentralized, immutable references |
| Blockchain | Solana | Sub-second finality, low fees, USDC native |
| Payments | Solana Pay | Open standard, QR-native, wallet-agnostic |
| Stablecoin | USDC (SPL) | Regulated, liquid, bridgeable |
| Encryption | X25519 + AES-256-GCM | Standard, audited, hardware-acceleratable |
| Smart Contracts | Anchor (Rust) | Safe Solana program development |
| Webhooks | Helius | Best-in-class Solana event indexing |
| Off-ramp | Transak / Onmeta | India-regulated VASP, UPI support |
| Backend | Rust (Axum) | Performance, safety, matches p2p layer language |
| PDF Generation | Typst or Puppeteer | GST-compliant invoice rendering |

---

## Mobile Architecture

The mobile app is a React Native application with a Rust core compiled to native via Uniffi bindings.

```
React Native UI Layer
  |
  | JavaScript Bridge
  |
Uniffi Bindings (auto-generated)
  |
Rust Core
  |-- libp2p node (peer discovery, messaging)
  |-- Crypto (X25519, AES-256-GCM, Ed25519 verify)
  |-- IPFS client (get/put)
  |-- Solana client (RPC, transaction building)
```

The Rust core runs as a background service. The React Native layer handles all UI and calls into Rust for networking, crypto, and blockchain operations.

**Seeker Phone Optimization**

The Seeker phone runs a custom Android build with a Solana wallet embedded at the OS level. Fliq targets this by:

- Using the Solana Mobile Wallet Adapter (MWA) protocol for transaction signing, which Seeker supports natively
- Keeping the Rust core binary size small (no bloated dependencies)
- Optimizing IPFS fetches for lower-bandwidth mobile networks

---

## Infrastructure

```
Production Infrastructure

Solana Mainnet RPC      -- Helius dedicated node (paid tier)
IPFS Pinning            -- Pinata (hot) + web3.storage (archival)
Backend API             -- Fly.io (multi-region, Rust/Axum)
WebSocket Server        -- Same Fly.io instance, long-lived connections
Push Notifications      -- Firebase Cloud Messaging (message arrival alerts)
Monitoring              -- Grafana + Prometheus
```

**Devnet / Staging**

All development and testing runs on Solana devnet. The Solana program is deployed to devnet first. IPFS uses a local Kubo node for development to avoid pinning costs.

---

## Security Model

**What Fliq cannot read:** Message content (end-to-end encrypted), private keys (never leave the device).

**What Fliq can read:** Message metadata (who messaged whom, when), public invoice amounts (these are on-chain), peer IDs.

**Trust assumptions:**

- Users trust their own wallet software for key management
- Users trust IPFS content addressing (SHA-256 hash integrity)
- Users trust Solana's consensus for transaction finality
- Fliq's backend is trusted only for delivery (not for content)

**Key Threat Model**

| Threat | Mitigation |
|---|---|
| Fliq server compromised | Messages encrypted at rest on IPFS, keys never on server |
| Man-in-the-middle on p2p | libp2p Noise protocol handles transport encryption |
| Invoice tampering | Invoice CID is stored on-chain, content is hash-verified |
| Wallet phishing | Fliq never requests private key, only message signatures |
| Replay attacks | Nonces and timestamps in signed message envelopes |

---

## India-Specific Considerations

India has regulatory and UX constraints that no foreign team building on Solana will prioritize. These are first-class features in Fliq, not afterthoughts.

**GST:** Auto-generation of CGST/IGST invoices with correct SAC codes for software services. PDF format validated against GST portal upload requirements.

**TDS Section 194J:** Threshold tracking per payer-payee pair. Alert system. Data export for quarterly TDS return filing.

**FEMA:** Foreign inward remittance flagging. FIRC data export.

**UPI:** USDC-to-INR off-ramp via regulated VASP partners with direct UPI/IMPS settlement. No CEX account required, no 2-day wait.

**Language:** Hindi/Urdu terminology where appropriate. The product name Fliq is chosen to be short, memorable, and free of collisions with any existing Solana project.

---

## Milestones

| Phase | Deliverable | Success Metric |
|---|---|---|
| Week 1 to 2 | Rust p2p core (libp2p), Solana wallet auth, basic encrypted messaging on devnet | Two wallets exchange signed, encrypted messages |
| Week 3 to 4 | Solana Pay invoice flow inside chat thread, USDC settlement detection via Helius | Full loop: message, invoice, USDC paid, confirmed on-chain |
| Week 5 to 6 | GST invoice PDF generator and TDS tracker | Compliant PDF output validated against GST portal format |
| Week 7 to 8 | UPI off-ramp integration and React Native mobile app (Android + Seeker) | Full flow from message to INR in bank account, mobile tested |
| Month 3 | Open SDK release, CLI mode, webhook support, 50 active developer users on mainnet | GitHub SDK published, 50 wallets with at least one paid invoice |