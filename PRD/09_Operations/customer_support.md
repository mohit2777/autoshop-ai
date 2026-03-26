# AutoShop AI Customer Support Operations

## Purpose of This Document

This document defines how AutoShop AI should handle support for merchants using the product and how support workflows interact with the product's own human handoff model.

## Support Scope

Support must cover:

1. onboarding issues
2. virtual number connection problems
3. campaign submission or approval issues
4. wallet and recharge discrepancies
5. sync and data issues
6. AI behavior concerns

## Support Tiers

### Tier 1

Handles:
- setup confusion
- recharge guidance
- campaign status explanation
- QR usage questions

### Tier 2

Handles:
- provider outages
- payment reconciliation issues
- repeated template rejection analysis
- sync anomalies

### Tier 3

Handles:
- engineering bugs
- webhook failures
- data integrity issues
- security-sensitive incidents

## Merchant Support Principles

- Use plain language, not system jargon
- Reference visible app states when explaining issues
- Never blame the merchant for provider-side complexity
- Preserve trust when AI behavior is being corrected

## Support Instrumentation Needed

Support agents should have access to:
- shop status
- wallet ledger view
- campaign lifecycle state
- recent provider events summary
- unresolved escalation queue summary

## High-Priority Incident Classes

1. disconnected number
2. wallet mismatch
3. campaign stuck in approval state
4. unread escalations not reaching merchant
5. large-scale webhook or provider outage

## Final Support Rule

Support should reinforce the product promise that complexity is handled for the merchant. If support language exposes too much backend detail, the product experience is breaking at the wrong layer.
