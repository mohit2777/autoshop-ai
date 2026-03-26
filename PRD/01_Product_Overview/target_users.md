# AutoShop AI Target Users

## Purpose of This Document

This document defines the target user segments for AutoShop AI, the jobs they need completed, their environmental constraints, and how product behavior should adapt across segments. It is meant to align product scope, onboarding, pricing, sales motion, and UX detail.

## Primary Market Segment

The initial target segment is small to medium independent retailers in India who operate through physical stores and already use WhatsApp as a customer communication channel. These businesses are often owner-led, phone-native, and operationally informal. They are willing to spend on tools that clearly increase walk-ins, repeat purchases, and message response efficiency, but they are not willing to adopt software that feels administratively heavy.

### High-priority retail categories

1. Apparel and fashion stores
2. Footwear stores
3. Cosmetics and beauty shops
4. Mobile accessory shops
5. Auto parts and service retail
6. Electronics resellers
7. Grocery and specialty stores with recurring local buyers

These categories are favorable because they have high message frequency, repeat inventory updates, price-sensitive promotions, and strong relevance for image-based campaigns.

## Target User Hierarchy

### 1. Primary User: Owner-Operator

| Attribute | Description |
| --- | --- |
| Role | Shop owner or lead decision-maker |
| Device behavior | Mostly mobile-first |
| Technical fluency | Low to moderate |
| Business responsibility | Sales, customer service, buying, staff oversight |
| Success metric | More customer replies, faster response, more repeat purchases |
| Fear | Wasting money, losing customer trust, getting stuck in software |

The owner-operator needs speed, confidence, and visible control. They will tolerate AI only if it reduces work without creating new mental overhead.

### 2. Secondary User: Store Manager or Family Operator

In many SMB retail businesses, a spouse, sibling, child, or store manager may help run the business. This person can operate campaigns, answer escalated messages, and manage recharges if the owner delegates.

| Attribute | Description |
| --- | --- |
| Role | Operational helper or delegated operator |
| Device behavior | Mobile-first, sometimes shared device |
| Technical fluency | Moderate |
| Business responsibility | Daily operations and message handling |
| Success metric | Clear tasks, fewer missed messages, easy approvals |

### 3. Internal Stakeholder User: Sales / Onboarding Team

This is not the end-customer, but it is a critical user for commercialization.

| Attribute | Description |
| --- | --- |
| Role | Demo, onboarding, activation support |
| Need | Explain product quickly, show first value fast |
| Success metric | Time to first campaign, first recharge, first resolved chat |

## Users We Are Not Prioritizing Initially

To maintain market clarity, AutoShop AI should not optimize phase-one design for large enterprise chains with central marketing teams, online-first D2C brands with sophisticated martech stacks, B2B distributors with sales-rep workflows, multi-warehouse ERP-heavy operators, or users who prefer desktop dashboard administration.

## User Characteristics That Matter for Design

Operational context:
- The user is often standing, walking, or multitasking
- One-handed interaction is common
- Sessions are short and interrupted
- Connectivity may be unreliable

Cognitive constraints:
- The user may not understand SaaS vocabulary such as segmentation, automation, or lifecycle marketing
- The user understands direct business language such as old customers, people who replied, and send offer
- The user prefers visible outcomes over abstract metrics

Trust constraints:
- The user is cautious about recurring charges
- The user is highly sensitive to WhatsApp number health
- The user wants AI help but not uncontrolled AI behavior

## Segmentation by Need Intensity

### Segment A: Promotion-Driven Retailer

This user needs frequent campaign creation for new stock, discounts, and festival promotions.

Strong fit indicators:
- Frequently posts stock updates manually
- Sells visually merchandisable products
- Has recurring customer base

AutoShop value driver:
Creative generation plus one-tap campaign workflow.

### Segment B: Service-and-Follow-up Retailer

This user receives many customer queries and loses leads because responses are delayed or forgotten.

Strong fit indicators:
- High inbound WhatsApp volume
- Repeat customer questions
- Owner cannot reply in real time

AutoShop value driver:
AI routing plus human handoff.

### Segment C: Relationship-Led Neighborhood Retailer

This user knows customers personally but has no formal database and underuses promotions.

Strong fit indicators:
- Relies on memory and phone contacts
- Wants repeat visits but lacks a system
- Needs low-friction adoption

AutoShop value driver:
Contact sync, passive CRM creation, and conversational ROI.

## Jobs To Be Done by User Type

| User type | Functional job | Emotional job | Product response |
| --- | --- | --- | --- |
| Owner-operator | Send offers and manage replies | Feel in control without complexity | Chat-first flows, wallet transparency, escalation |
| Store manager | Run daily communication reliably | Avoid mistakes and missed leads | Clear states, reusable patterns, visible queue |
| Sales/onboarding rep | Prove value quickly | Build trust fast | Fast demo path, day-one activation artifacts |

## Activation Triggers

After installation, the first week experience must move the user through these activation moments:

1. Contacts appear automatically
2. Virtual WhatsApp number is active
3. Magic QR is generated
4. First campaign preview is created
5. AI handles at least one customer interaction or helps draft a campaign
6. Wallet value and pricing logic are understood

## User Requirements Summary

The target user requires the product to be mobile-native, fast to learn, recoverable after interruption, voice-friendly, low-risk in pricing, strong in message handling, and helpful before data entry is complete.

## Implications for Product and GTM

| User fact | Product implication | GTM implication |
| --- | --- | --- |
| Low comfort with dashboards | Use chat and cards, not complex BI | Demo through scenarios, not feature tours |
| High price sensitivity | Prepaid wallet and clear usage | Sell based on spend control |
| Wants immediate value | Auto-generate list and campaign opportunities | Focus on first-week activation in sales onboarding |
| Busy and interrupted | Local-first state and resumable flows | Position as works while you run the shop |

The product should be built for these users first, even if that means deliberately excluding features that more sophisticated operators might request early.
