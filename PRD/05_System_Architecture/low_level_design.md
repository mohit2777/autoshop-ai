# AutoShop AI Low-Level Design

## Purpose of This Document

This document converts the high-level architecture into service-level design details. It describes runtime modules, state transitions, message handling paths, and implementation constraints that frontend, backend, AI, and platform engineers must align on.

## Mobile Module Breakdown

| Module | Responsibility |
| --- | --- |
| App shell | Bootstraps auth, local database, sync manager, and notification handlers |
| Strategy room module | Owner chat, campaign prompts, suggestion cards, preview state |
| Inbox module | Customer threads, escalation views, reply composition |
| Wallet module | Balance display, recharge entry, ledger, shortfall intercept |
| CRM module | Customer list, tags, thread summaries, search |
| Sync engine | Outbox queue, replay, conflict handling |
| Local store layer | Isar or SQLite schema mapping and cache hydration |

## Backend Module Breakdown

| Module | Responsibility |
| --- | --- |
| Auth and tenant service | Shop and user identity, session validation |
| Customer service | Customer upsert, enrichment, tagging, opt-out state |
| Campaign service | Draft creation, approval path, lifecycle state machine |
| Template service | Template submission, rejection parsing, retry loop |
| Messaging webhook service | Inbound events, dedupe, message persistence |
| AI routing service | Classify and route inbound messages |
| Dispatch worker | Queue-based outbound send orchestration |
| Wallet and billing service | Ledger, payment verification, balance computation |
| Notification service | Owner push alerts and campaign result nudges |

## Core State Machines

### Campaign state machine

Draft -> Optimizing Campaign -> Pending Template Approval -> Approved for Dispatch -> Dispatching -> Completed

Alternative branches:
- Pending Template Approval -> Rejected and Retrying -> Pending Template Approval
- Any active state -> Failed
- Draft or Approved for Dispatch -> Paused

Rules:
1. Only the backend can move a campaign into dispatch states.
2. Wallet validation must occur before entering Pending Template Approval.
3. Audience exclusion for opted-out customers happens before dispatch queue creation.

### Inbox routing state machine

Inbound message -> Classified -> Gatekeeper response OR Heavy RAG response OR Human handoff required

Rules:
1. Escalation overrides automation if sentiment or confidence is risky.
2. Every route must write a trace entry explaining why the route was selected.
3. Handoff must create a visible unresolved item until owner action occurs.

### Wallet transaction state machine

Recharge initiated -> Payment pending -> Webhook verified -> Credits applied

Rules:
1. UI success does not equal credits applied.
2. Duplicate webhook events must not create duplicate balance changes.
3. Every deduction must reference a reason code and entity id such as campaign_id or message_id.

## Sequence Detail: Inbound Customer Message

1. Provider webhook arrives with message payload
2. Webhook service validates signature
3. Event id is checked against processed_event table
4. Message record is persisted
5. Customer service resolves or creates customer identity
6. AI routing service classifies message
7. Chosen route executes
8. Response event, tags, and confidence metadata are stored
9. Notification service triggers owner alert if needed

## Sequence Detail: Offline Approval Replay

1. User approves campaign while offline
2. Local outbox stores mutation and campaign snapshot
3. Sync engine detects connectivity return
4. Backend revalidates wallet, audience, and template eligibility
5. If valid, workflow resumes from approval path
6. If invalid, campaign returns to editable review-required state

## Data Ownership Rules

- Mobile app owns optimistic local UI state and cached views
- Postgres owns business truth
- Queue layer owns pending dispatch schedule state
- Provider systems own message delivery outcome until reconciled back through webhook events

## Low-Level Reliability Requirements

1. Idempotency keys for every webhook and payment event
2. Retry backoff for provider calls
3. Explicit timeout budgets for media generation and heavy AI calls
4. Dead-letter storage for events that fail repeatedly
5. Replayable audit logs for campaign and wallet mutations

## Dependency Contracts

| Caller | Callee | Contract expectation |
| --- | --- | --- |
| Mobile app | Campaign service | Deterministic preview response and clear validation errors |
| Webhook service | AI router | Pure route decision plus confidence and reason codes |
| Dispatch worker | Messaging provider | Rate-aware send and provider response persistence |
| Wallet service | Payment provider | Verified webhook or signed server callback |

## Performance Budgets

- Local app navigation should feel instant after cache hydration
- Gatekeeper routing should target low single-digit second response behavior end to end
- Heavy RAG should remain within a tolerable conversational delay envelope
- Push escalation should be near-real-time relative to webhook ingestion
- Campaign dispatch should respect provider throughput controls rather than optimize for raw speed

## Final Low-Level Rule

Every module must be designed so that failure is observable, replay is possible, and the owner never loses track of what the system did on their behalf.
