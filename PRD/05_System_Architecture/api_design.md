# AutoShop AI API Design

## Purpose of This Document

This document defines the application-facing API surface for AutoShop AI. It covers endpoint groups, request and response patterns, auth expectations, rate considerations, and the boundaries between synchronous and asynchronous operations.

## API Design Principles

1. Mobile-first response envelopes
2. Clear separation between command endpoints and status endpoints
3. Asynchronous handling for slow or provider-dependent workflows
4. Stable ids and state fields for polling or realtime sync
5. Server authority for sensitive mutations

## Authentication Model

The mobile app authenticates the operator via Supabase auth and sends a session token with each request. Backend services resolve shop membership and role on the server. No client-provided shop role should be trusted directly.

## Core Endpoint Groups

### 1. Onboarding and Shop Setup

- `POST /v1/onboarding/start`
- `POST /v1/onboarding/contacts/import`
- `POST /v1/onboarding/complete`
- `GET /v1/shop/status`

### 2. Strategy Room and Campaign Drafting

- `POST /v1/strategy/messages`
- `POST /v1/campaigns/draft`
- `POST /v1/campaigns/{id}/preview`
- `POST /v1/campaigns/{id}/approve`
- `POST /v1/campaigns/{id}/edit`
- `POST /v1/campaigns/{id}/cancel`

### 3. Inbox and Threads

- `GET /v1/threads`
- `GET /v1/threads/{id}`
- `POST /v1/threads/{id}/reply`
- `POST /v1/threads/{id}/resolve-escalation`

### 4. CRM and Customers

- `GET /v1/customers`
- `GET /v1/customers/{id}`
- `PATCH /v1/customers/{id}`
- `GET /v1/customers/{id}/history`

### 5. Wallet and Billing

- `GET /v1/wallet`
- `GET /v1/wallet/ledger`
- `POST /v1/wallet/recharge-intents`
- `GET /v1/wallet/recharge-intents/{id}`

### 6. Dashboard and Outcome Summaries

- `GET /v1/dashboard/cards`
- `GET /v1/campaigns`
- `GET /v1/campaigns/{id}`
- `GET /v1/campaigns/{id}/results`

## Request and Response Pattern

Standard success envelope:

```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

Standard error envelope:

```json
{
  "success": false,
  "error": {
    "code": "INSUFFICIENT_CREDITS",
    "message": "You need 500 more credits to publish this campaign."
  }
}
```

## Representative Endpoint Detail

### `POST /v1/campaigns/{id}/approve`

Request:

```json
{
  "confirm_estimated_credits": 200
}
```

Possible outcomes:
- campaign enters pending template approval
- insufficient credits error
- campaign invalid because draft changed
- temporary provider submission failure

Dependencies:
- campaign service
- wallet service
- template service

### `POST /v1/wallet/recharge-intents`

Request:

```json
{
  "pack_code": "growth"
}
```

Response:

```json
{
  "success": true,
  "data": {
    "recharge_intent_id": "uuid",
    "provider_order_id": "order_123",
    "amount_inr": 1999,
    "credits_to_add": 2200
  }
}
```

### `POST /v1/strategy/messages`

Purpose:
Accept owner message or voice-transcribed text and return a strategy-room response, suggestion, or next-step prompt.

## Async Workflows

The following operations should be modeled as asynchronous:

1. Number provisioning
2. Media generation
3. Template approval
4. Campaign dispatch
5. Payment verification finalization

These workflows should return a task state or updated resource state that the mobile app can observe via polling or realtime subscriptions.

## Webhook Endpoints

- `POST /webhooks/gupshup/messages`
- `POST /webhooks/gupshup/template-status`
- `POST /webhooks/payments/verification`

Webhook endpoints must verify signatures, persist raw events, and then trigger internal processing. They should not perform large downstream workflows inline if that risks timeout.

## API Error Taxonomy

| Code | Meaning |
| --- | --- |
| INSUFFICIENT_CREDITS | Wallet balance cannot fund the action |
| TEMPLATE_SUBMISSION_FAILED | Provider rejected or failed submit attempt |
| MEDIA_PROCESSING_FAILED | Creative pipeline could not generate usable output |
| SHOP_CHANNEL_UNAVAILABLE | Virtual number not connected or not active |
| REVIEW_REQUIRED | Offline replay or validation requires manual user confirmation |
| FORBIDDEN | User lacks role for action |

## Rate and Latency Considerations

- Strategy-room requests should remain conversationally responsive
- Campaign approval is acceptable as an async workflow because provider approval can take time
- Thread list endpoints must support pagination for active merchants
- Inbox detail calls should fetch recent context fast enough for live handoff

## Versioning Rule

The API should start with explicit versioning in path form. Breaking changes require new versioning or compatibility layers for mobile clients in the field.

## Final API Rule

Every endpoint should either move the user toward a business outcome or reveal the exact state of a long-running workflow. APIs that only expose internal system complexity without user value should be avoided.
