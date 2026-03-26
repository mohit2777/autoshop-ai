# AutoShop AI Automation

## Purpose of This Document

This document defines which workflows should be fully automated, partially automated, or explicitly human-controlled in AutoShop AI.

## Automation Philosophy

Automation should reduce merchant work and internal ops burden without hiding risky decisions. The right question is not can this be automated. The right question is should this be automated without harming trust.

## Fully Automated Workflows

1. Contact normalization and dedupe
2. Customer tag updates from message and campaign events
3. Gatekeeper handling of simple messages
4. Wallet deduction after verified billable events
5. Template resubmission after known rejection reasons within retry cap
6. Queue-based outbound dispatch rate limiting

## Human-in-the-Loop Workflows

1. Low-confidence customer replies
2. Repeated template rejection after retry cap
3. Suspicious payment mismatch events
4. Unsafe or inappropriate media review when automated moderation is uncertain

## Merchant-Controlled Workflows

1. Final campaign approval
2. Recharge decision
3. Manual conversation takeover
4. Optional campaign edits before publish

## Automation Control Table

| Workflow | Automation level | Reason |
| --- | --- | --- |
| Greeting handling | Full | Low risk and high volume |
| Complex support replies | Partial | Trust risk if wrong |
| Campaign publishing | Human approval required | Direct business impact |
| Template retries | Partial with cap | Good automation target but policy-sensitive |
| Wallet crediting | Fully automated after verification | Deterministic and auditable |

## Automation Observability

Every automated workflow should emit:
- execution status
- triggering event
- outcome reason code
- retry count if applicable
- merchant-visible state if relevant

## Final Automation Rule

Automation is successful only when it reduces work and preserves merchant trust. If it saves labor but causes confusion, it is not good automation.
