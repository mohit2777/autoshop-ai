# AutoShop AI Pricing Strategy

## Purpose of This Document

This document defines the monetization logic for AutoShop AI. Pricing must reinforce trust, reduce SaaS anxiety, and align spend with visible usage.

## Core Pricing Principle

AutoShop AI should be priced as a prepaid operating balance, not as an abstract recurring software subscription. The target merchant understands recharges. They do not necessarily trust monthly software commitments without predictable output.

## Pack Structure

| Pack | Price | Credits | Use case |
| --- | --- | --- | --- |
| Starter | INR 999 | 1000 | Trial-level or low-volume use |
| Growth | INR 1999 | 2200 | Most active SMB merchants |
| Boss | INR 4999 | 5800 | High-frequency campaign and reply volume |

## Credit Rules

1. Deduct 1 credit per outbound marketing message sent to a customer
2. Deduct 1 credit for heavy RAG responses that require expensive contextual reasoning
3. Deduct 0 credits for Gatekeeper-level junk chat such as greetings or acknowledgements

## Why This Model Fits the Segment

- Feels familiar like mobile recharge
- Creates a visible limit and control point
- Easier for sales to explain than usage tiers or seat bundles
- Links spend to actions the merchant can observe

## Paywall Boundary Logic

The product should be generous in allowing onboarding, contact import, strategy-room exploration, and visibility into what the product can do. The paywall should activate when the system is about to perform real work that creates measurable cost or business value, especially campaign sends and heavy contextual AI handling.

## Packaging Strategy

The system should avoid too many packs early. Three packs are enough to create a low entry point, a default choice, and a high-usage option. The Growth Pack should likely be the operational default for most active merchants.

## Recharge UX Requirements

- Pack comparison must be simple
- Credits included must be prominent
- The reason for recharge should be contextual when triggered from a blocked action
- Wallet ledger must show additions and deductions clearly

## Pricing Risks

1. Credits feel confusing if not tied to visible work
2. Users may undervalue heavy RAG unless tied to resolved conversations
3. Too many small deductions can feel like hidden drain if summaries are poor

## Mitigation

- Show estimated credits before campaign approval
- Summarize wallet deductions in ledger and ROI cards
- Explain that junk chat does not consume credits

## Expansion Options

Future monetization could include premium support packs, multi-operator seats, or category-specific automation bundles, but the prepaid credit wallet should remain the core monetization logic until strong product-market fit is proven.

## Final Pricing Rule

The merchant should always feel that credits were spent on visible business work, never on system noise.
