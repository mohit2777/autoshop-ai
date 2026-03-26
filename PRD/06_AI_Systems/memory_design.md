# AutoShop AI Memory Design

## Purpose of This Document

This document defines how AutoShop AI should store, retrieve, compress, and govern memory for both owner-facing and customer-facing AI workflows. Memory must improve usefulness without causing runaway cost, privacy risk, or stale context.

## Memory Objectives

Memory exists to help the system:

1. answer customer questions with relevant context
2. generate better campaign suggestions and copy
3. preserve continuity across handoffs
4. summarize business behavior over time

## Memory Types

### 1. Shop memory

Contains relatively stable information such as category, city, tone, key product lines, branding assets, and business-specific response rules.

### 2. Customer memory

Contains thread summaries, recent interests, opt-out state, and inferred lifecycle tags.

### 3. Campaign memory

Contains campaign summaries, audience used, outcome signals, and response patterns.

### 4. Operational memory

Contains failure patterns, prior provider rejections, and playbooks for recovery workflows.

## Storage Strategy

- Canonical business state lives in relational tables
- AI memory chunks live in a vector-backed memory_chunks table
- Raw threads are not used blindly in prompts; they are summarized into useful retrieval units

## Memory Ingestion Rules

1. Summarize long threads into compact chunks after key milestones
2. Create campaign summary chunks after campaign completion
3. Update shop memory when onboarding data or explicit preferences change
4. Do not embed every trivial greeting message

## Retrieval Strategy

For Heavy RAG, the system should retrieve:

1. latest relevant customer summary
2. campaign-specific context if the thread originated from a campaign
3. shop profile chunk
4. any high-confidence product or policy notes

Retrieved memory should be ranked by semantic relevance and freshness. Freshness weighting matters because stale campaign offers should not dominate current responses.

## Memory Compression Strategy

Conversation history should be compressed into structured summaries that include:

- last known intent
- unresolved questions
- known customer interests
- recent escalation state
- notable campaign interaction

This prevents prompt bloat and improves routing efficiency.

## Privacy and Retention Rules

- Memory must be tenant-scoped by shop
- Promotional opt-out state must remain a structured field, not only a memory inference
- Memory chunks derived from deleted customer records should be eligible for deletion or redaction based on policy
- Sensitive payment artifacts should not be embedded into semantic memory

## Fallback Logic

If retrieval quality is poor or no relevant memory exists:

1. reduce confidence
2. prefer handoff over hallucination for factual support questions
3. allow generic but safe guidance only when it does not imply factual certainty

## Memory Quality Metrics

| Metric | Meaning |
| --- | --- |
| retrieval relevance | Whether returned chunks are actually useful |
| stale memory rate | Frequency of outdated context influencing output |
| handoff assist quality | Whether retrieved context helps owner resume thread |
| token efficiency | Memory usefulness relative to prompt size |

## Failure Modes

1. stale offers influencing current replies
2. over-embedded trivial history increasing cost
3. poor chunk granularity causing irrelevant retrieval
4. customer memory leaking across shops

## Design Rule

Memory is not a dump of all historical text. It is a curated context layer. If a memory artifact does not increase response quality, recommendation quality, or handoff quality, it should not be stored in retrieval form.
