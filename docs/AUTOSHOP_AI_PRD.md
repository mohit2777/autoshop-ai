# PRD: AutoShop AI

**Document Purpose**

This document defines the product requirements for AutoShop AI as the source-of-truth input for the technical blueprint workflow described in `docs/PRD_GUIDELINES.md`. It is written to remove ambiguity for implementation planning across mobile, backend, AI routing, billing, compliance, and offline behavior.

**Product Summary**

AutoShop AI is a native mobile Flutter application for tech-naive Indian retailers who already understand WhatsApp, prepaid recharges, and voice notes but do not want to learn SaaS dashboards. The product acts as a 24/7 AI CMO and customer support assistant by provisioning a virtual WhatsApp number, building a CRM from local contacts and incoming WhatsApp conversations, generating campaigns through a chat-first flow, and surfacing business outcomes as simple conversational insights instead of dashboard-heavy analytics.

**Primary User**

The primary user is a small Indian retail shop owner or manager, typically operating from a physical store, handling customers directly on the shop floor, and requiring one-handed, low-friction interactions through voice, chat, and large thumb-friendly controls.

**Core Product Promise**

The product must let a shop owner do three things with minimal training:

1. Build a usable customer list on day one.
2. Create and publish WhatsApp campaigns through conversation instead of forms.
3. Handle customer replies with AI first, while escalating to the owner instantly when needed.

## 1. Core Architecture, Tech Stack, and Zero-Friction Setup

AutoShop AI is a native Flutter/Dart mobile application backed by Supabase. Supabase PostgreSQL stores relational business records such as users, shops, customers, campaigns, credit wallets, and message events. `pgvector` stores embeddings used for retrieval-augmented generation and conversation memory. Supabase Edge Functions handle server-side logic that must remain secure or high-concurrency, including Gupshup WhatsApp webhooks, template approval submission, payment verification, AI routing orchestration, and outbound campaign dispatch coordination. The mobile application must use Riverpod for state orchestration and an offline local store such as Isar or SQLite for durable cache, queued actions, and local-first reads.

The first-time setup experience must eliminate traditional SaaS onboarding friction. During onboarding, the app must provision a virtual WhatsApp number through the Gupshup Partner API, collect the shop profile through voice-first prompts converted to structured data, and create a printable or shareable Magic QR code that passively captures walk-in leads into the CRM. The setup must result in a usable audience, a connected messaging channel, and a working owner-agent strategy chat without requiring the user to import CSV files or configure manual tags.

The internal CRM must remain operationally powerful but visually invisible. Customer records must be created and enriched automatically from contact sync, inbound WhatsApp messages, campaign responses, opt-out actions, and inferred purchase or support intents. The owner should not need to manage CRM fields manually unless they explicitly choose to edit a customer.

The pricing system must follow a prepaid wallet model rather than a recurring subscription default. Wallet credits are the primary usage currency. Credits are only deducted for billable outbound marketing sends and complex heavy-AI replies. Basic low-value inbound greetings must not consume credits.

## 2. The Proactive Brain, AI Routing, and Seamless Human Handoff

The owner-facing AI must behave as a proactive business operator rather than a passive chatbot. It must continuously analyze CRM data, seasonality signals, campaign history, recent customer activity, and category-level sales patterns to suggest specific business actions. Suggested actions must be phrased as concrete next steps such as targeting a recent segment, following up with warm leads, re-engaging old customers, or promoting newly arrived inventory.

Customer-facing conversations must use a two-tier AI routing model:

1. A low-cost Gatekeeper LLM handles low-complexity inbound messages such as greetings, acknowledgements, message routing, and other low-risk, low-value interactions.
2. A heavy GPT-based RAG pipeline handles product questions, offer clarification, inventory-related requests, price explanations, campaign-specific follow-up, and other queries requiring memory, business context, or retrieval from shop data.

The system must classify inbound messages before processing them. Classification must determine whether the message is:

1. Safe for Gatekeeper handling.
2. Eligible for Heavy RAG handling.
3. Unsafe or unresolved and therefore requires human handoff.

Human handoff must trigger when the system detects anger, refund disputes, repeated dissatisfaction, abusive language, policy-sensitive claims, unanswered inventory ambiguity, low-confidence retrieval, or any model uncertainty above the configured threshold. When handoff occurs, the app must send an immediate push notification to the owner. Tapping the notification must deep-link the owner directly into the relevant customer thread with full context, including recent messages, extracted intent, campaign origin if applicable, and any draft AI reply that was withheld. The unresolved conversation must also remain visible as a persistent alert on the main dashboard until the owner opens or resolves it.

## 3. Interactive Campaign Generation and the Nano Banana 2 Studio Engine

Campaign creation must occur through a natural conversational workflow in the owner's strategy chat rather than through a form builder. When the owner expresses intent to promote something, the AI must gather the missing inputs progressively. These inputs include the product or service being promoted, the target audience if one is known, optional stock quantity, price point, promotional condition, campaign objective, and media assets.

If the owner uploads an image, the system must send the image, shop branding assets, and campaign context to the Nano Banana 2 creative engine. Nano Banana 2 must not perform simple background cleanup only. It must transform low-quality shop-floor photos into studio-grade product creatives by improving angle selection, lighting quality, background context, brand placement, and promotional overlays such as price callouts or product labels.

If the owner uploads a video, the system must analyze the video frames, derive the best promotional visual moments, combine those signals with the owner-provided caption or prompt, and generate a WhatsApp-compatible creative payload. If the uploaded media is unsuitable, the system must reject it with a simple corrective instruction instead of attempting a low-confidence generation.

The AI must use past campaign performance and shop-level messaging history to propose an optimized caption and a small set of WhatsApp-native quick-action buttons. Proposed quick-action buttons must remain action-oriented and easy for customers to understand, such as purchase interest, price inquiry, stock check, or unsubscribe. The generated campaign must be editable before approval.

## 4. Preview, Gupshup Approval, and Dashboard States

Every generated campaign must return to the owner as a showcase card inside the chat flow. The showcase card must preview the final customer-facing WhatsApp message as closely as possible, including media, caption, quick-action buttons, and any branded overlays.

The owner must be able to choose one of three immediate actions:

1. `Approve and Publish`
2. `Edit`
3. `Cancel`

When the owner taps `Approve and Publish`, the mobile app must not send the campaign directly to customers. It must first submit the required template payload to Gupshup for Meta approval through a secure backend flow. Once submitted, the campaign record must be written to the database and reflected on the owner dashboard with a clear state.

The system must support, at minimum, the following campaign lifecycle states:

1. `Draft`
2. `Optimizing Campaign`
3. `Pending Template Approval`
4. `Approved for Dispatch`
5. `Dispatching`
6. `Completed`
7. `Rejected and Retrying`
8. `Failed`
9. `Paused`

The dashboard must display these states as simple business cards instead of complex charts. Owners must be able to understand whether a campaign is waiting on Meta, actively sending, completed, or blocked, without reading technical logs.

## 5. UI Theme, Psychology, Button Styles, and Design Philosophy

The product must feel like a physical business remote control for a 50-year-old Indian shop owner rather than a SaaS control panel. The visual system must reduce cognitive load, support aging eyesight, and preserve the familiarity of chat-driven workflows.

The base background must use a soft off-white or light gray surface (`#F8F9FA`) so primary cards remain legible without eye strain. White cards should carry subtle separation through shadow and spacing rather than heavy borders. Ocean Blue (`#0066FF`) is the primary brand color for trust-oriented actions and product identity. Emerald Green (`#10B981`) indicates successful AI state, active readiness, or positive completion. A high-emphasis Sunset Orange (`#FF6B35`) floating action button must remain anchored at the bottom center as the universal voice or camera entry point.

Typography must use Inter or Roboto with a minimum readable body size equivalent to 16px. High-salience content such as names, balances, credits, and performance figures must use heavier weights. Text density must remain low enough for fast scanning during active store operations.

The strategy chat and inbox must inherit the emotional familiarity of WhatsApp. This includes message bubbles, inline media previews, read-state metaphors, and a direct conversational model for analytics and task completion. The product must avoid traditional SaaS graph-heavy interfaces. Business outcomes should be phrased as conversational summaries, for example stating how many people replied or how much revenue a campaign influenced.

Primary actions must use large pill-shaped buttons sized for one-handed use. Secondary actions must use low-emphasis ghost or outline treatments. Wallet balance visualization must borrow from prepaid recharge psychology, such as a filling jar or battery-style meter that makes balance consumption intuitive and finite. The product must not show empty states. Whenever no data exists, the AI must propose a next step, such as syncing contacts, creating the first campaign, or printing the Magic QR.

## 6. Core User Flows and Functional Requirements

### 6.1 Cold Start Contact Sync and CRM Building

The application must provide a usable audience on day one without asking the owner to prepare import files. During onboarding, the app must request local contacts permission and run the phonebook scan inside a background isolate using pattern matching and keyword heuristics to identify likely customers. Examples include names or notes containing terms such as customer, client, order, udhaar, khata, or similar retail relationship markers.

Matched contacts must be securely upserted into the `customers` data model and linked to the correct shop. Duplicate detection must prevent repeated customer creation for the same normalized phone number. Contacts added this way must be marked with source metadata so the system knows they originated from device sync rather than a live conversation.

The Magic QR must serve as a passive CRM growth mechanism. When a walk-in customer scans the code, the resulting pre-filled WhatsApp message to the virtual business number must create or update a customer record automatically. The system must retain attribution indicating that the customer originated from an in-store QR interaction.

### 6.2 The Holy Trinity Core Loop: List, Send, ROI

The core product loop must make three actions simple:

1. Build or maintain a customer list automatically.
2. Send a campaign in one clear approval action.
3. Understand outcomes through conversational ROI summaries.

Audience management must default to AI-managed segmentation. The owner should not be required to define filter rules unless they explicitly ask for advanced targeting by voice or text. The AI must maintain segments using inferred tags from chat history, purchase behavior, recency, campaign engagement, and customer intent signals.

Campaign sending must collapse to the single owner action of approving a previewed campaign. After approval, all template submission, dispatch timing, rate limiting, and audience exclusion logic must happen automatically in the backend.

Campaign results must be returned as concise, conversational business feedback. For example, after campaign completion the owner must receive a push notification or strategy message describing campaign spend in credits, number of customer replies, and the recommended next action, such as opening the most interested replies.

### 6.3 AI-Managed CRM Segmentation

The CRM must continuously enrich customer profiles without requiring manual data entry. The system must infer or update fields such as active lead, recent buyer, high-interest category, support issue, discount sensitivity, unsubscribed status, and campaign responder status from message events and campaign outcomes.

Segment updates must happen automatically when customer behavior changes. A customer who replies to a jeans campaign, asks for price, and later completes a purchase-related exchange must move through meaningful lifecycle tags without owner intervention.

### 6.4 Customer Support Resolution Flow

Inbound customer queries must be answered first by AI unless the conversation is explicitly escalated. The system must preserve the service window for opted-out customers so that unsubscribing from promotions does not block manual support or essential service communication.

When AI resolves the query, the customer thread must remain updated in CRM memory. When AI cannot resolve the query, the system must log the failed intent and move the thread into the human handoff queue. The owner must be able to resume the conversation without losing context.

## 7. Automated Compliance and Anti-Ban Mechanics

Meta-approved templates are mandatory for outbound marketing communication. The owner must not be required to learn template policy rules, rejection debugging, or formatting edge cases. After a campaign is approved by the owner, backend services must construct and submit the required template payload to Gupshup automatically.

If Gupshup later reports that a template has been rejected, the backend must intercept the rejection webhook, parse the rejection reason, and route that reason into an AI rewrite loop. The AI must revise caption language, placeholders, formatting, or policy-sensitive wording and resubmit the template programmatically. During this background recovery loop, the UI must show a non-technical state such as `Optimizing Campaign...` rather than exposing Meta jargon.

Every outbound promotional campaign must include a localized unsubscribe mechanism such as `Stop Promos` or `Unsubscribe` as a quick reply. When a customer taps that option, the corresponding webhook must immediately update the customer's `is_opted_out` status. That status must hard-block the customer from future promotional sends while still allowing inbound support or order-related communication.

Outbound campaign selection logic must enforce opt-out exclusion before dispatch, not after. The product must also protect the virtual number's quality rating by respecting template compliance, unsubscribe handling, safe messaging frequency, and provider rate limits.

## 8. Monetization, Billing Logic, and UPI Integration

The product must use a prepaid wallet model that aligns with familiar Indian mobile recharge behavior. The initial wallet packs are:

1. Starter Pack: `INR 999` for `1,000 Credits`
2. Growth Pack: `INR 1,999` for `2,200 Credits`
3. Boss Pack: `INR 4,999` for `5,800 Credits`

Credits must be deducted according to clear and limited rules:

1. Deduct `1 Credit` per outbound marketing message sent to an individual customer.
2. Deduct `1 Credit` for a complex heavy RAG reply that requires higher-cost reasoning or retrieval.
3. Deduct `0 Credits` for Gatekeeper responses that only handle low-value greetings or acknowledgements.

The billing system must preserve the product promise that users are not charged for junk interactions. Owners must always understand why credits were consumed. Campaign previews and recharge flows must make expected credit usage visible before publishing.

Recharge must occur through a native Indian payment gateway SDK such as Razorpay, PhonePe, or Cashfree, with first-class UPI intent support for GPay, PhonePe, Paytm, and similar wallets. The mobile app must only initiate payment UI. Credit addition to the wallet must occur only after the secure backend validates the payment gateway's server-side success webhook. Client-only success states must never mutate wallet balance.

If the wallet balance is insufficient for a requested action, the action must pause safely, preserve draft work, and offer an immediate recharge path without losing campaign context.

## 9. Non-Functional Requirements

### 9.1 Offline-First Resilience

The application must remain usable in low-connectivity retail environments. Local caching is mandatory for strategy chats, wallet balance, customer list access, and campaign drafts. Riverpod state must hydrate from Isar or SQLite before network calls complete so the app opens into usable local data first and then reconciles with backend state when connectivity is available.

Any owner action taken while offline, including campaign approval, draft editing, and chat composition, must be safely queued for synchronization. Once connectivity returns, queued actions must sync silently and in the correct order. If a conflict occurs, the system must preserve user intent and show a human-readable reconciliation message only when silent recovery is not possible.

### 9.2 Performance and Scalability

Backend systems must withstand bursty webhook traffic generated by campaign replies at scale. The webhook pipeline must be designed for high concurrency so thousands of customer replies can be processed without losing customer events, CRM updates, or handoff notifications.

Outbound campaign dispatch must use a queueing mechanism that respects provider-side throughput rules and prevents throttling. Messages must drip according to approved rate limits rather than being fired in an uncontrolled burst. The system must be able to enforce a provider-approved limit such as 50 messages per second and adjust dynamically if the provider changes the allowed rate.

### 9.3 Reliability and Observability

The product must produce durable audit trails for campaign submissions, template approval outcomes, payment verification, wallet mutations, outbound sends, inbound messages, opt-outs, and human handoff events. Failures must be observable to operators without exposing technical diagnostics to shop owners.

### 9.4 Security and Abuse Prevention

Sensitive operations such as payment confirmation, wallet mutation, template submission, and AI routing configuration must execute server-side only. The system must protect against client tampering, duplicate webhook delivery, replay attacks on payment confirmation, and accidental double-sending of campaigns.

## 10. Edge Cases and Error Handling

| Scenario | Required System Behavior |
| :--- | :--- |
| Insufficient wallet credits | Pause campaign publication before dispatch, preserve the draft, compute the deficit, and show a clear recharge action such as: `You need 500 more credits to send this campaign to all selected customers.` |
| AI hallucination or unknown query | If retrieval confidence is below threshold or data is unavailable, the AI must not invent an answer. It must tell the customer that the shop owner will confirm details and immediately trigger human handoff. |
| Inappropriate or unusable image upload | Media analysis must reject the file and ask for a clear product image. The system must not generate a misleading or unsafe campaign asset from low-confidence input. |
| WhatsApp number disconnected | Show a persistent red banner at the top of the app, pause outbound actions dependent on the number, and guide the owner through re-authentication or reconnection. |
| Duplicate webhook delivery | Webhook handlers must behave idempotently so repeated provider callbacks do not duplicate customers, wallet credits, or campaign state transitions. |
| Offline approval followed by expired campaign context | When offline actions sync later, the backend must revalidate audience, wallet sufficiency, and template eligibility before dispatch. If conditions changed, the campaign must return to a safe editable state rather than sending partially invalid content. |
| Customer opted out but later asks support question | The system must continue to allow inbound service handling while preserving the outbound marketing block. |
| Template repeatedly rejected | The system must cap automated rewrite attempts, keep the owner informed using simple copy, and surface the campaign for manual review if background retries fail. |
| Push notification delivery fails during handoff | The unresolved customer thread must still appear as a persistent urgent item in the app so the owner is not dependent on push infrastructure alone. |

## 11. Analytics and Telemetry

Internal analytics must measure how the AI routing system performs operationally and financially. At minimum, the system must track the proportion of inbound conversations resolved by Gatekeeper, Heavy RAG, and Human Handoff. This data must be usable for cost optimization, prompt tuning, and escalation threshold tuning.

Creative tooling analytics must track whether campaign generation originates from image uploads, video uploads, or text-only flows. Nano Banana 2 usage must be measured by media type, generation success rate, rejection rate, and downstream campaign approval rate so product priorities can be based on actual adoption.

Operational telemetry must capture template rejection frequency, automated rewrite recovery rate, webhook failure rate, payment verification failures, offline sync conflicts, number disconnection incidents, and campaign dispatch latency. Both the mobile app and backend services must emit structured error logs to an observability platform such as Sentry.

Behavioral product metrics must focus on the core loop rather than vanity usage:

1. Percentage of new shops that complete onboarding and obtain a usable customer list on day one.
2. Time from onboarding completion to first approved campaign.
3. Percentage of campaigns that successfully reach dispatch after template submission.
4. Percentage of campaign replies resolved without owner intervention.
5. Percentage of unresolved conversations acknowledged by the owner within a defined SLA.
6. Credit recharge conversion rate after an insufficient-balance interruption.
7. Repeat campaign creation rate per active shop.

These metrics must be attributable at the shop level so the team can identify which parts of the core loop are working, where drop-off occurs, and whether the product is truly replacing manual WhatsApp marketing work for retail owners.
