# AutoShop AI User Journeys

## Purpose of This Document

This document maps the end-to-end journeys that matter most for AutoShop AI. It is designed to help product, design, engineering, AI, and operations teams align around the real moments where trust is won or lost.

## Journey Map Structure

Each journey is described with trigger, user goal, system actions, emotional state, failure risks, and success conditions.

## Journey 1: First-Time Setup and Day-One Activation

### Trigger

The merchant installs AutoShop AI after a sales demo, referral, or self-discovery.

### User goal

Get immediate business value without learning a new system.

### Journey steps

| Step | User action | System behavior | Risk |
| --- | --- | --- | --- |
| 1 | Opens app | Shows simple onboarding with voice-first prompts | Too much text kills momentum |
| 2 | Grants contacts permission | Scans phonebook in background and identifies likely customers | Empty list creates doubt |
| 3 | Shares shop details | Converts voice or text into shop profile | Mis-capture lowers trust |
| 4 | Connects virtual WhatsApp number | System provisions number and verifies readiness | Delays reduce confidence |
| 5 | Sees Magic QR | System generates printable or shareable lead capture asset | User may not understand value |
| 6 | Enters strategy room | AI proposes first useful action | Blank state causes churn |

### Emotional arc

Curious -> cautious -> impressed -> hopeful

### Success condition

The merchant reaches a state where the app already contains a customer list, a connected number, and a suggested next action.

## Journey 2: Campaign Creation From New Stock

### Trigger

The owner receives new inventory and wants to promote it quickly.

### User goal

Turn new stock into a customer-ready WhatsApp campaign in minutes.

### Journey steps

1. Owner tells AI that new stock has arrived
2. AI asks targeted follow-up questions
3. Owner uploads image or video
4. System improves media and drafts caption
5. AI shows preview with buttons
6. Owner edits or approves
7. System submits template and updates campaign state

### Critical trust points

- Media output must look materially better
- Audience sizing must be understandable
- Projected credit usage must be visible
- System must explain pending approval cleanly

### Success condition

The owner feels they created a professional campaign without needing marketing expertise.

## Journey 3: Customer Reply Handling After Campaign Send

### Trigger

Customers respond to a campaign.

### User goal

Do not miss buying intent while avoiding overload from low-value messages.

### Journey steps

| Step | System decision | Expected behavior |
| --- | --- | --- |
| 1 | Message received | Logged to customer thread and CRM |
| 2 | Message classified | Routed to Gatekeeper, Heavy RAG, or handoff |
| 3 | AI replies or escalates | Customer gets fast response or owner gets alert |
| 4 | Thread updated | Context preserved for future actions |
| 5 | ROI summary prepared | Owner later sees which replies mattered |

### Success condition

Low-value traffic is absorbed automatically while high-value or risky conversations reach the owner fast.

## Journey 4: Human Handoff for Difficult Customer

### Trigger

The AI detects anger, uncertainty, or a low-confidence situation.

### User goal

Step into the conversation immediately with full context.

### Journey steps

1. System detects escalation trigger
2. Push notification is sent
3. Owner taps notification
4. App deep-links into thread
5. Thread shows recent history, extracted intent, and context
6. Owner replies manually

### Success condition

The owner never has to search for context or guess why the conversation escalated.

## Journey 5: Wallet Recharge After Credit Shortfall

### Trigger

The owner tries to publish a campaign but wallet balance is insufficient.

### User goal

Recharge quickly without losing campaign work.

### Journey steps

1. System computes shortfall
2. Campaign is preserved
3. Recharge options appear
4. Owner completes UPI payment
5. Backend verifies payment
6. Credits update
7. User returns directly to campaign approval context

### Success condition

Recharge feels like a simple continuation of task flow, not a separate billing workflow.

## Journey 6: Offline Usage and Sync Recovery

### Trigger

The user is in a weak network environment.

### User goal

Keep using the app and trust that work will not be lost.

### Journey steps

1. App loads from local cache
2. User opens chats and drafts campaign actions
3. User approves or edits while offline
4. Action is queued locally
5. Network returns
6. Sync engine revalidates and submits

### Success condition

The user experiences delay, not failure.

## Journey Design Principles

Across all journeys, the system should preserve these rules:

1. Never leave the user at a dead end
2. Always show the next sensible action
3. Preserve context after interruptions
4. Explain risk in plain business language
5. Hide system complexity unless intervention is necessary

## Cross-Functional Dependencies

| Journey | Teams primarily responsible |
| --- | --- |
| Setup and activation | Product, mobile, backend, onboarding |
| Campaign creation | Product, AI, creative systems, mobile |
| Reply handling | AI, backend, mobile |
| Human handoff | Mobile, notifications, AI routing |
| Recharge flow | Backend, payments, mobile |
| Offline sync | Mobile platform, backend platform |

## Journey Metrics

1. Setup: time to usable customer list
2. Campaign creation: time to first approved campaign
3. Reply handling: AI resolution rate and response latency
4. Handoff: owner acknowledgement speed
5. Recharge: conversion from shortfall to successful payment
6. Offline: sync success rate and conflict rate

## Final Journey Principle

The product should feel like an assistant that keeps business moving forward even when the owner is distracted, interrupted, or offline. If any journey requires the owner to think like a software operator, that journey needs redesign.
