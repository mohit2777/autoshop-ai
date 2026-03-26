# AutoShop AI Model Selection

## Purpose of This Document

This document explains how AutoShop AI should choose models for each workload. Model selection must balance latency, reliability, inference cost, context needs, and operational risk.

## Selection Principles

1. Cheapest viable model for low-risk workloads
2. Higher-capability model only where business value justifies cost
3. Deterministic routing before generation whenever possible
4. Retrieval support for factual replies
5. Human fallback for low-confidence cases

## Workload Matrix

| Workload | Model tier | Reason |
| --- | --- | --- |
| Greeting handling | Small low-cost LLM | Fast and cheap |
| Message classification | Small or mid LLM | Structured output and low latency |
| Complex customer reply | High-capability RAG model | Needs context integration and controlled reasoning |
| Strategy suggestions | Mid or high model depending context depth | Requires pattern recognition but not always deep reasoning |
| Campaign copy | Mid-tier creative-capable model | Style plus compliance constraints |
| Template rewrite | Mid-tier deterministic model | Targeted transformation, not full creativity |
| ROI summary | Small or mid summarization model | Short-context compression |

## Gatekeeper Tier

Required characteristics:
- low latency
- low token cost
- strong instruction-following for short outputs
- reliable JSON emission

Preferred usage:
- greetings
- thanks
- okay style responses
- handoff recommendation for anything uncertain

## Heavy RAG Tier

Required characteristics:
- strong contextual reasoning
- reliable use of retrieved evidence
- good instruction following under safety constraints
- acceptable latency for customer conversation

Preferred usage:
- product questions tied to campaign or store context
- discount clarification
- nuanced customer support within allowed scope

## Creative and Copy Tier

Some campaign workflows need language generation without full RAG. These can often run on a cheaper mid-tier model than the heavy customer-support path if store context is embedded in structured inputs.

## Rewrite Tier

The template rewrite model should prioritize compliance-safe transformation over creativity. A smaller model can often handle this task if rejection reasons are structured and the rewrite objective is narrow.

## Cost Control Strategy

1. Gate low-value interactions before they reach expensive models
2. Summarize long threads into compact memory chunks
3. Cache stable shop-profile context outside repeated prompt tokens where possible
4. Use threshold-based routing rather than sending every message to the top model
5. Measure cost per resolved conversation and cost per approved campaign

## Latency Strategy

- Gatekeeper responses should feel near-immediate
- Heavy RAG should remain acceptable for live chat but can tolerate slightly longer latency
- Strategy suggestions can be background-generated and surfaced proactively
- Creative generation can be asynchronous with visible progress states

## Reliability and Vendor Strategy

The system should keep provider abstraction boundaries so model vendors can be changed without major application rewrites. Prompt contracts and output schemas should remain stable even if the underlying model vendor changes.

## When Not To Use a Model

Do not use a model when:

1. deterministic business rules are sufficient
2. the workflow is legally or financially sensitive and can be handled with validation rules
3. confidence is low and human review is cheaper than user trust damage

## Evaluation Metrics by Model Tier

| Tier | Metrics |
| --- | --- |
| Gatekeeper | cost per handled message, false automation rate |
| Heavy RAG | resolution accuracy, escalation appropriateness |
| Copy model | edit rate before approval, approval rate |
| Rewrite model | recovery rate after rejection |
| Summary model | actionability score, tap-through rate |

## Final Model Rule

AutoShop AI should not standardize on the most powerful model everywhere. The winning system is a routed model stack where each tier has a narrow job, clear output contract, and explicit fallback path.
