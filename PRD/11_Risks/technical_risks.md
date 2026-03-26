# AutoShop AI Technical Risks

## Purpose of This Document

This document identifies the key technical risks in AutoShop AI and explains why they matter.

## Risk 1: Messaging Provider Dependency

The product relies on Gupshup and Meta approval mechanics for core value delivery. Provider changes, quality-rating degradation, or webhook instability can directly interrupt product usefulness.

## Risk 2: AI Misclassification or Hallucination

If the routing layer misclassifies important messages or the response model invents facts, merchant trust can fall quickly. This is especially risky in price, availability, refund, or complaint scenarios.

## Risk 3: Offline Sync Collisions

The product promises offline resilience. If replay and reconciliation are unreliable, merchants may lose confidence in approvals, chats, or wallet state.

## Risk 4: Payment Verification and Wallet Integrity

Any mismatch between payment completion and wallet crediting damages trust immediately. Wallet is a financial truth surface and cannot tolerate ambiguity.

## Risk 5: Event Duplication and Idempotency Failures

Webhook ecosystems often deliver duplicate events. Without strong idempotency, the product could double-send campaigns, double-apply credits, or duplicate customer records.

## Risk 6: Cost Blowout in AI Routing

If too many messages route to expensive models or prompts grow inefficiently, margin can degrade before monetization catches up.

## Risk 7: Slow Campaign or Template Workflows

If generation, submission, or approval flows feel too slow without clear communication, merchants may abandon campaigns before first value is realized.

## Risk 8: Poor Retrieval Quality

Heavy RAG depends on relevant memory. Stale or low-quality retrieval can create incorrect or weak responses that look like AI incompetence to merchants.

## Risk 9: Weak Observability

Without strong logging, queue visibility, and error reporting, support and engineering will struggle to diagnose provider or sync issues fast enough.

## Risk 10: Role and Tenant Isolation Errors

Any cross-shop data leak or authorization bug would be catastrophic from both trust and security standpoints.

## Final Technical Risk Rule

Technical risk should be evaluated by merchant trust damage first, not by architectural elegance alone.
