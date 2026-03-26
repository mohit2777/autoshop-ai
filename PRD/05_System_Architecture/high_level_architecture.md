# AutoShop AI High-Level Architecture

## Purpose of This Document

This document defines the top-level system architecture for AutoShop AI. It maps the product into deployable subsystems, clarifies ownership boundaries, and establishes which components are stateful, event-driven, latency-sensitive, or externally dependent.

## Architecture Summary

AutoShop AI is a mobile-first, local-first application backed by Supabase services and orchestrated server-side workflows. The system is shaped around one central truth: the user experience must feel instantaneous and simple even though the backend coordinates messaging providers, AI routing, media generation, payments, queueing, and compliance logic.

## Primary Components

| Layer | Component | Responsibility |
| --- | --- | --- |
| Client | Flutter mobile app | Owner UI, local state, offline queue, notifications, chat surfaces |
| Local storage | Isar or SQLite | Cached chats, drafts, wallet, queued mutations, sync metadata |
| Backend data | Supabase Postgres | Multi-tenant source of truth for users, shops, customers, campaigns, wallet, events |
| Memory layer | pgvector | Retrieval embeddings for shop memory and conversation context |
| Server logic | Supabase Edge Functions | Secure business workflows, webhook handling, AI orchestration, payment verification |
| Messaging provider | Gupshup | Virtual WhatsApp number, inbound and outbound messaging, template approvals |
| Creative service | Nano Banana 2 | Media enhancement and creative output generation |
| Payments | Razorpay or similar | UPI-first payment collection |
| Queue layer | Upstash Redis or equivalent | Outbound dispatch scheduling and rate limiting |
| Observability | Sentry and logs | Error tracking, webhook monitoring, sync diagnostics |

## System Boundaries

### Mobile app boundary

The mobile client owns interaction, local persistence, and user-facing responsiveness. It does not own credit mutation, provider trust decisions, payment confirmation, or template approvals.

### Backend boundary

The backend owns all sensitive actions including wallet mutation, template submission, AI routing decisions above local UI logic, webhook processing, and outbound campaign dispatch.

### External dependency boundary

The system depends on provider APIs for messaging, creative generation, and payment execution. Each dependency must be abstracted behind a service adapter to avoid leaking provider-specific behavior across the codebase.

## Core Data Flows

### Flow 1: Onboarding

1. Mobile app captures owner and shop data
2. Mobile app sends onboarding payload to backend
3. Backend creates tenant records
4. Backend requests virtual number provisioning
5. Mobile app starts contact scan locally
6. Mobile app uploads normalized contact candidates
7. Backend upserts customer records and returns activation state

### Flow 2: Campaign Creation and Publish

1. Owner starts conversation in strategy room
2. AI service creates campaign draft intent
3. Media service generates improved visual assets if needed
4. Preview payload returns to app
5. Owner approves campaign
6. Backend validates audience and wallet
7. Backend submits template to Gupshup
8. Campaign state transitions to pending approval
9. After approval, dispatch queue sends messages at regulated rate

### Flow 3: Inbound Message Handling

1. Gupshup webhook receives customer message
2. Edge Function deduplicates and persists message event
3. AI router classifies message as Gatekeeper, Heavy RAG, or handoff
4. Appropriate response path is executed
5. Customer and thread records are enriched
6. If escalation required, owner push notification is sent

### Flow 4: Recharge

1. Mobile app requests payment intent
2. Backend creates order and returns payment payload
3. User completes payment in provider SDK
4. Payment provider sends server-side webhook
5. Backend verifies signature and updates wallet ledger
6. Mobile app observes refreshed wallet state

## Availability and Performance Constraints

The architecture must support:

- Fast local app startup with cached data
- High webhook concurrency during campaign reply spikes
- Queue-based outbound dispatch with provider rate control
- Durable retry semantics for external provider failures
- Idempotent event handling for duplicate webhooks

## Security Model

Sensitive operations stay server-side. The app should never be able to self-credit wallet balance, fake campaign approval, or directly invoke privileged provider actions without backend validation. Multi-tenant isolation must exist at both database and application layers.

## Service Inventory

| Service | Inputs | Outputs | Dependencies |
| --- | --- | --- | --- |
| Contact sync service | Normalized contacts | Customer upsert results | Postgres |
| Campaign orchestration service | Owner intent, media refs, audience scope | Draft or preview payload | AI service, creative service, Postgres |
| AI routing service | Inbound message, thread context | Route decision and response payload | LLM providers, memory store |
| Dispatch service | Approved campaign, audience queue | Outbound message events | Gupshup, queue layer |
| Wallet service | Verified payment event, usage event | Wallet ledger mutation | Payment provider, Postgres |
| Compliance service | Template payload, rejection event | Resubmission attempts or manual-review state | Gupshup, AI rewrite service |

## Failure Strategy

The system must assume external APIs will fail, duplicate, or degrade. Therefore:

1. Every webhook handler must be idempotent
2. Every dispatch event must have retry metadata
3. Every owner action taken offline must be replayable or reviewable
4. Every AI decision that carries trust risk must be auditable
5. Every provider outage must degrade gracefully rather than corrupt state

## Deployment View

The MVP can run as a single mobile app plus Supabase project plus a small queueing utility. Over time, provider adapters, AI routing logic, and dispatch services may need stronger isolation, but the initial architecture should optimize for operational simplicity with clean module boundaries.

## Architecture Decision Rule

Any architectural choice that increases backend sophistication but weakens mobile responsiveness or merchant trust should be rejected. The architecture exists to make the product feel simpler than the underlying system complexity.
