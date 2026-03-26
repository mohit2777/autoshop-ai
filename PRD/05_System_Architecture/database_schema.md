# AutoShop AI Database Schema

## Purpose of This Document

This document defines the logical database schema required for AutoShop AI. It is written for product, backend, AI, and analytics stakeholders and focuses on entity design, relationships, indexing needs, and retention considerations.

## Core Tenancy Model

The system is multi-tenant. Every business record must be scoped to a shop. A user can belong to one or more shops with role-based permissions.

## Primary Tables

### users

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| phone_number | text | Login or identity reference |
| full_name | text | Owner or operator name |
| created_at | timestamptz | Audit |

### shops

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| owner_user_id | uuid | FK to users |
| name | text | Shop name |
| category | text | Retail category |
| city | text | Useful for localized prompts |
| brand_logo_url | text | Optional branding asset |
| virtual_whatsapp_number | text | Provider-linked number |
| onboarding_status | text | Pending, active, blocked |
| created_at | timestamptz | Audit |

### shop_users

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| user_id | uuid | FK to users |
| role | text | owner, manager, helper |

### customers

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| phone_number | text | Normalized unique within shop |
| display_name | text | Best known customer name |
| source | text | device_sync, qr_scan, inbound_whatsapp |
| is_opted_out | boolean | Promotional opt-out status |
| last_interaction_at | timestamptz | Recency support |
| created_at | timestamptz | Audit |

### customer_tags

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| customer_id | uuid | FK to customers |
| tag_key | text | warm_lead, recent_buyer, inactive, etc. |
| confidence | numeric | Optional confidence score |
| source | text | ai_inference, manual, behavior_rule |
| updated_at | timestamptz | Audit |

### threads

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| customer_id | uuid | FK to customers |
| last_message_at | timestamptz | Sort order |
| escalation_status | text | none, pending_owner, resolved |
| latest_intent | text | Most recent classified intent |

### messages

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| thread_id | uuid | FK to threads |
| direction | text | inbound or outbound |
| provider_message_id | text | External id |
| body | text | Text content |
| media_url | text | Optional media |
| route_type | text | gatekeeper, rag, human, owner |
| confidence | numeric | AI confidence |
| created_at | timestamptz | Audit |

### campaigns

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| title | text | Internal label |
| campaign_objective | text | new_stock, discount, follow_up |
| audience_snapshot_count | integer | Count at approval time |
| preview_caption | text | Approved caption |
| preview_media_url | text | Approved asset |
| state | text | Lifecycle state |
| estimated_credits | integer | Pre-send estimate |
| created_by_user_id | uuid | Actor |
| created_at | timestamptz | Audit |

### campaign_audience_members

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| campaign_id | uuid | FK to campaigns |
| customer_id | uuid | FK to customers |
| excluded_reason | text | opted_out, invalid_number, etc. |
| dispatch_status | text | queued, sent, failed |

### wallet_accounts

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| balance_credits | integer | Current balance |
| updated_at | timestamptz | Audit |

### wallet_ledger_entries

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| wallet_account_id | uuid | FK to wallet_accounts |
| entry_type | text | recharge, deduction, reversal |
| reason_code | text | campaign_send, rag_reply, payment_refund |
| related_entity_id | uuid | Optional campaign or message reference |
| delta_credits | integer | Positive or negative |
| created_at | timestamptz | Audit |

### payment_orders

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| provider_order_id | text | Payment provider order ref |
| pack_code | text | starter, growth, boss |
| status | text | initiated, verified, failed |
| amount_inr | integer | Currency amount |
| created_at | timestamptz | Audit |

### provider_events

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| provider_name | text | gupshup, payment_gateway |
| external_event_id | text | Idempotency reference |
| event_type | text | webhook category |
| payload_json | jsonb | Raw event |
| processed_at | timestamptz | Null until processed |

### memory_chunks

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Primary key |
| shop_id | uuid | FK to shops |
| customer_id | uuid | Nullable |
| source_type | text | thread_summary, campaign_summary, shop_profile |
| content | text | Embedded content chunk |
| embedding | vector | pgvector field |
| created_at | timestamptz | Audit |

## Relationship Summary

- shops 1:N customers
- shops 1:N threads
- threads 1:N messages
- shops 1:N campaigns
- campaigns 1:N campaign_audience_members
- shops 1:1 wallet_accounts
- wallet_accounts 1:N wallet_ledger_entries
- customers 1:N customer_tags

## Indexing Requirements

1. Unique index on customers(shop_id, phone_number)
2. Unique index on provider_events(provider_name, external_event_id)
3. Index on threads(shop_id, last_message_at desc)
4. Index on campaigns(shop_id, state, created_at desc)
5. Index on wallet_ledger_entries(wallet_account_id, created_at desc)
6. Vector index on memory_chunks.embedding by shop scope

## Retention and Privacy

- Raw provider events should be retained long enough for audit and replay
- Customer opt-out state must be durable and never lost during replay
- AI memory chunks should be scoped by shop and removable when customers are deleted according to policy

## Schema Rule

Every schema addition should answer one of three needs: product behavior, auditability, or analytics. If it does not support one of those, it should not be added.
