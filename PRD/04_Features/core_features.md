# AutoShop AI Core Features

## Purpose of This Document

This document defines the core features required for AutoShop AI to deliver its primary value proposition. Every feature in this document is considered essential to the first commercially viable product. Each feature section includes the user story, the product behavior, backend logic, dependencies, edge cases, and failure handling.

## Feature 1: Zero-Friction Onboarding

### User story

As a retailer, I want to get the app working without learning business software so that I can see value immediately.

### Functional scope

- Shop profile capture through voice or simple text
- Contacts permission flow
- Virtual WhatsApp number provisioning
- Magic QR generation
- First strategy-room entry

### Backend logic

1. Create shop and owner records
2. Trigger contact-sync job metadata
3. Request virtual number provisioning through provider integration
4. Persist onboarding progress and resumable checkpoints
5. Generate QR payload tied to shop identity

### Edge cases

- Permission denied for contacts
- Partial onboarding because network drops
- Number provisioning delayed by provider

### Failure handling

The system must allow the user to continue with reduced functionality if contacts are denied, preserve progress after interruption, and show a clear pending state if number provisioning is delayed.

## Feature 2: Contact Sync and Passive CRM Build

### User story

As a retailer, I want my likely customers to appear automatically so that I do not start from an empty CRM.

### Functional scope

- Background isolate scans phonebook
- Heuristics identify likely customer contacts
- Normalized phone number upsert
- Source attribution for synced contacts
- Magic QR inbound capture for walk-in leads

### Backend logic

1. Normalize phone numbers with country and local formatting rules
2. Deduplicate at shop scope
3. Store source as device_sync, qr_scan, or inbound_whatsapp
4. Queue enrichment after customer messages arrive

### Edge cases

- Duplicate contacts with different names
- Shared family numbers
- Contacts without names

### Failure handling

When confidence is low, the contact should still be imported with minimal assumptions and a low-confidence marker instead of being discarded.

## Feature 3: Strategy Room

### User story

As a retailer, I want to talk to the business AI like I talk in WhatsApp so that I can ask for help without navigating dashboards.

### Functional scope

- Chat-based owner interface
- Voice-to-text input
- Proactive suggestion cards
- Context-aware business prompts
- Quick follow-up actions

### Backend logic

1. Retrieve shop profile, recent campaign history, and CRM signals
2. Generate suggestions based on seasonality, inventory cues, and customer behavior
3. Store strategy interactions for future recommendation quality

### Inputs, outputs, dependencies

| Inputs | Outputs | Dependencies |
| --- | --- | --- |
| Owner prompt, CRM data, recent campaigns | Suggestion, action buttons, campaign draft intent | AI routing service, memory service, CRM service |

### Edge cases

- Owner says something vague such as run offer
- AI suggestion is not relevant to the business category
- No recent data exists for recommendation quality

### Failure handling

If context is insufficient, the system should ask a short clarifying question and fall back to generic category-safe suggestions.

## Feature 4: Campaign Composer

### User story

As a retailer, I want the AI to turn my product announcement into a campaign so that I do not need to write copy or design creatives myself.

### Functional scope

- Conversational intake of product, price, objective, and audience
- Media upload for image or video
- Caption generation
- Quick-action button generation
- Editable draft before approval

### Backend logic

1. Capture intent object for campaign generation
2. Call creative service if media exists
3. Call caption service with store and audience context
4. Score generated content for policy safety before preview

### Edge cases

- Media missing or corrupted
- Audience size too large for wallet balance
- Owner changes offer after preview exists

### Failure handling

The system must preserve draft state, mark which component failed, and allow retry for media or caption generation independently.

## Feature 5: Campaign Preview and Publish

### User story

As a retailer, I want to see exactly what customers will receive before sending it so that I stay in control.

### Functional scope

- WhatsApp-like showcase card
- Approve, edit, cancel actions
- Estimated credit usage
- Template submission and pending state
- Dispatch lifecycle tracking

### Backend logic

1. Compute selected audience count after exclusions
2. Validate wallet balance
3. Submit template to provider via backend function
4. Persist campaign and state machine transitions
5. Queue dispatch after template approval

### Edge cases

- Template rejected by provider
- Wallet deficit detected at approval time
- Audience contains opted-out users

### Failure handling

Provider rejection should trigger silent rewrite attempts. Wallet deficit should pause publication and preserve the draft. Opted-out users must be excluded without modifying the approved creative.

## Feature 6: Customer Inbox with AI Routing

### User story

As a retailer, I want common customer replies handled automatically and difficult ones escalated instantly so that I only step in where my judgment is needed.

### Functional scope

- Unified inbox view
- Gatekeeper replies for low-complexity messages
- Heavy RAG for detailed product or offer queries
- Human handoff alerts
- Thread history and context persistence

### Backend logic

1. Receive webhook from messaging provider
2. Deduplicate message event
3. Run message classification
4. Route to Gatekeeper, Heavy RAG, or handoff queue
5. Persist thread, outcome, and tags
6. Trigger push notification when escalation required

### Edge cases

- Angry customer language mixed with product question
- Low-confidence retrieval result
- Push notification delivery failure

### Failure handling

Escalation must take priority over automation if sentiment or certainty is risky. If push delivery fails, the urgent conversation must still surface on the dashboard and inbox.

## Feature 7: Wallet and Recharge

### User story

As a retailer, I want to understand what credits I have and recharge easily so that I can keep using the system without surprise bills.

### Functional scope

- Visible wallet balance
- Pack selection
- UPI-first payment flow
- Ledger of credit additions and deductions
- Insufficient balance interrupt with one-tap recharge

### Backend logic

1. Initiate payment order from secure backend
2. Verify payment success server-side
3. Mutate wallet only after verification
4. Log every credit transaction with reason codes

### Edge cases

- Payment UI succeeds but webhook delayed
- Duplicate payment webhook
- User exits recharge flow mid-way

### Failure handling

Show payment pending until webhook confirmation. Use idempotent payment references. Preserve the interrupted campaign or task so the user can resume after recharge.

## Feature 8: Conversational ROI Feedback

### User story

As a retailer, I want simple feedback on what a campaign did so that I know whether it was worth spending credits.

### Functional scope

- Campaign result summaries
- Reply count and high-intent lead surfacing
- Recommendation for next action
- Deep link into responders

### Backend logic

1. Aggregate message and reply data per campaign
2. Score responder intent
3. Generate plain-language summary
4. Trigger push or strategy-room update

### Final Core Feature Rule

If a feature does not improve customer capture, campaign creation, reply handling, or spend trust, it should not be part of the core feature set.
