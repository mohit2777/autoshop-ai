# AutoShop AI Analytics Plan

## Purpose of This Document

This document defines the analytics events and reporting model required to measure AutoShop AI accurately.

## Event Principles

1. Every key user action should have a unique event
2. Every event should include shop_id and user_id where relevant
3. Async workflow transitions should be evented, not inferred
4. Wallet mutations should be traceable to source actions

## Core Event Groups

### Onboarding events

- onboarding_started
- contacts_permission_granted
- contacts_import_completed
- virtual_number_provisioning_started
- virtual_number_active
- magic_qr_generated

### Campaign events

- campaign_draft_created
- campaign_preview_generated
- campaign_approved
- campaign_template_submitted
- campaign_template_approved
- campaign_dispatch_started
- campaign_completed

### Inbox and AI events

- inbound_message_received
- route_gatekeeper
- route_rag
- route_handoff
- owner_acknowledged_handoff
- owner_replied

### Wallet events

- recharge_intent_created
- payment_verified
- wallet_credits_added
- wallet_credits_deducted
- insufficient_credits_block

### Reliability events

- webhook_duplicate_detected
- offline_action_queued
- offline_action_replayed
- sync_conflict_detected
- provider_outage_detected

## Reporting Layers

1. Merchant funnel dashboard
2. Campaign performance dashboard
3. AI cost and routing dashboard
4. Wallet and monetization dashboard
5. Operational reliability dashboard

## Data Governance

Analytics events should not be the only source of truth for billing or compliance workflows. They are measurement artifacts layered on top of transactional systems.

## Final Analytics Rule

If a business-critical flow cannot be measured from start to finish, it is not ready for scale.
