# AutoShop AI Prompt Engineering

## Purpose of This Document

This document defines the prompt architecture for the AI systems inside AutoShop AI. Prompts should be structured, constrained, auditable, and reusable. The system should avoid one giant prompt and instead use specialized prompts per task.

## Prompting Principles

1. Task-specific prompts over general-purpose prompts
2. Structured inputs with explicit business context
3. Required output schema for downstream processing
4. Clear instructions for uncertainty and fallback
5. Short prompts for cheap models, richer prompts for retrieval-backed models

## Prompt 1: Strategy Suggestion Prompt

### Goal

Generate a proactive marketing suggestion for the owner.

### Inputs

- shop category
- recent campaign summaries
- customer segment counts
- current date or season marker
- latest business activity summary

### Output schema

```json
{
  "suggestion_title": "string",
  "reason": "string",
  "recommended_audience": "string",
  "estimated_credit_cost": 0,
  "cta_label": "string"
}
```

### Prompt constraints

- Do not produce generic business advice
- Use only information supported by inputs
- If data is sparse, suggest a safe, low-risk campaign

## Prompt 2: Campaign Copy Prompt

### Goal

Generate a WhatsApp-ready campaign caption and quick actions.

### Output schema

```json
{
  "caption": "string",
  "quick_actions": ["string"],
  "compliance_notes": ["string"]
}
```

### Constraints

- Keep language concise and retailer-friendly
- Avoid policy-sensitive or misleading claims
- Include optional unsubscribe action in final output path

## Prompt 3: Gatekeeper Prompt

### Goal

Respond to simple inbound messages with low cost and low risk.

### System instruction summary

You are a low-cost message triage assistant for a retail store. Reply only to greetings, acknowledgements, and simple routing interactions. If the customer asks about price, availability, returns, discounts, complaints, or any fact you cannot verify, do not invent an answer. Return a handoff signal instead.

### Output schema

```json
{
  "route": "gatekeeper_reply|handoff",
  "reply_text": "string",
  "reason_code": "string"
}
```

## Prompt 4: Heavy RAG Prompt

### Goal

Generate a context-aware customer reply based on retrieved memory and thread context.

### Required sections in prompt

1. Shop profile summary
2. Latest customer message
3. Retrieved relevant memory chunks
4. Allowed response rules
5. Escalation instructions if information is uncertain

### Output schema

```json
{
  "route": "rag_reply|handoff",
  "reply_text": "string",
  "confidence": 0.0,
  "suggested_tags": ["string"],
  "reason_code": "string"
}
```

## Prompt 5: Template Rewrite Prompt

### Goal

Repair rejected template text without changing campaign intent unnecessarily.

### Constraints

- Preserve original offer meaning where possible
- Modify only wording needed for compliance or formatting
- If rejection reason is ambiguous, produce safest compliant version and mark low confidence

## Prompt 6: ROI Summary Prompt

### Goal

Explain campaign outcome in business language for the owner.

### Output schema

```json
{
  "summary_text": "string",
  "next_action": "string",
  "top_responder_count": 0
}
```

## Prompt Testing Approach

Prompts should be evaluated with test sets covering:

1. simple greetings
2. product inquiry with known context
3. unknown availability question
4. angry customer message
5. rejected template with explicit reason
6. sparse-data campaign suggestion

## Fallback Logic

- If Gatekeeper is uncertain, escalate
- If Heavy RAG confidence is below threshold, escalate
- If rewrite model fails repeatedly, route to manual review
- If strategy prompt lacks data, return safe optional suggestion

## Prompt Versioning

Every prompt family should have:
- version id
- last updated date
- owner team
- evaluation change note

## Final Prompt Rule

Prompts must be designed for determinism under business constraints. Creativity is valuable in campaign generation, but not in facts, billing, policy interpretation, or escalation decisions.
