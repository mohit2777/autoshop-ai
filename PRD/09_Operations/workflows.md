# AutoShop AI Operational Workflows

## Purpose of This Document

This document defines the operating workflows required to run AutoShop AI in production. It focuses on merchant-facing workflow continuity and internal team responsibilities.

## Workflow 1: Merchant Onboarding Support

Steps:
1. Confirm merchant category and fit
2. Assist with install and auth if needed
3. Ensure contacts import or QR setup happens
4. Confirm virtual number activation path
5. Drive first campaign preview
6. Explain wallet model and first recharge path

Operational owner:
Sales or onboarding team

## Workflow 2: Campaign Review Exceptions

When automated template rewrite fails repeatedly:
1. Campaign enters manual-review queue
2. Internal operator reviews rejection reason
3. Merchant receives simple status explanation
4. Operator either repairs content or requests merchant edit

## Workflow 3: Messaging Provider Incident

When virtual numbers disconnect or provider issues occur:
1. Incident alert fires internally
2. Affected merchants flagged
3. Outbound actions paused
4. Merchant sees in-app warning and recovery guidance
5. Support follows up for high-value accounts if outage persists

## Workflow 4: Payment Reconciliation

1. Payment webhook arrives
2. Verification service confirms authenticity
3. Ledger mutation occurs
4. Exceptions enter finance review queue if signatures or amounts mismatch

## Workflow 5: Escalation Monitoring

1. Human handoff created
2. SLA timer starts
3. Owner acknowledgement tracked
4. If unresolved too long, reminder or secondary notification can be triggered

## Workflow 6: Content Safety Review

Potentially unsafe media or generated campaigns should enter review-required or rejection flow rather than silently passing through.

## Workflow Governance Principles

- Merchant-facing state must remain simple even when internal workflow is complex
- Every operational queue must have owner, SLA, and replay path
- Support teams need enough internal context to help without deep engineering access
