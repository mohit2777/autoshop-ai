# AutoShop AI AI Features Breakdown

## Purpose of This Document

This document defines the AI capabilities inside AutoShop AI, their intended responsibilities, and the constraints under which each capability should operate. The system uses AI to reduce merchant effort, not to maximize autonomous behavior for its own sake.

## AI Capability Inventory

| AI capability | Primary user | Job to be done |
| --- | --- | --- |
| Strategy suggestion engine | Owner | Suggest what campaign or follow-up to run next |
| Campaign copy generator | Owner | Draft captions and CTA buttons |
| Creative enhancement orchestrator | Owner | Improve raw product media |
| Gatekeeper response model | Customer | Handle low-complexity inbound messages cheaply |
| Heavy RAG response model | Customer | Resolve detailed, context-aware customer queries |
| Classification and escalation model | System | Decide route, confidence, sentiment, and handoff need |
| Rewrite model for rejected templates | System | Fix policy or formatting issues automatically |
| ROI summarization model | Owner | Explain campaign results in plain business language |

## Capability 1: Strategy Suggestion Engine

Inputs:
- shop category
- recent campaigns
- customer recency and tags
- time of year and known demand moments

Outputs:
- recommended campaign concept
- suggested audience
- estimated credit requirement
- owner-facing next action buttons

Failure mode:
The model gives generic or irrelevant ideas.

Control:
Constrain suggestions by shop category, recent activity, and available data. Low-confidence suggestions should be framed as optional inspiration rather than strong instruction.

## Capability 2: Campaign Copy Generator

Inputs:
- product description
- price and offer terms
- target audience segment
- store tone and historical campaign performance

Outputs:
- caption draft
- quick action buttons
- optional alternate versions for edit flow

Failure mode:
Copy becomes generic, non-compliant, or mismatched to merchant voice.

Control:
Use template constraints, banned phrase lists, and provider-aware formatting checks before preview.

## Capability 3: Creative Enhancement Orchestrator

This is a combined AI and media workflow rather than a single model. It decides how to interpret uploaded media, when to call Nano Banana 2, what overlay instructions to apply, and when to reject low-quality input.

Evaluation criteria:
- product clearly visible
- branding placed correctly
- campaign claim readable
- visual style appropriate for category
- no unsafe or misleading transformation

## Capability 4: Gatekeeper Response Model

Purpose:
Handle greetings, acknowledgements, low-risk FAQs, and simple conversational routing at the lowest viable cost.

Required qualities:
- short responses
- no hallucinated inventory promises
- no policy-sensitive claims
- clear trigger to escalate rather than improvise

## Capability 5: Heavy RAG Response Model

Purpose:
Answer questions that require store context, campaign context, customer memory, or offer-specific reasoning.

Inputs:
- latest message
- thread summary
- retrieved memory chunks
- shop-level policies and known product context

Outputs:
- response text
- confidence score
- recommended tags
- escalation recommendation if confidence below threshold

## Capability 6: Classification and Escalation Model

This capability is the traffic controller for the AI stack.

Responsibilities:
1. Detect whether a message is simple, complex, angry, ambiguous, or unsafe
2. Choose Gatekeeper, Heavy RAG, or human handoff
3. Emit a reason code for auditability

Failure risk:
Misclassification can either waste cost or damage trust.

Mitigation:
Bias toward handoff for angry sentiment, refunds, legal claims, and low-confidence retrieval conditions.

## Capability 7: Template Rewrite Model

Purpose:
Interpret provider rejection feedback and rewrite only the parts of a campaign that violate template rules.

Control rule:
Do not fully regenerate the campaign unless targeted rewrite fails repeatedly.

## Capability 8: ROI Summarization Model

Purpose:
Convert campaign outcomes into short, useful merchant-facing summaries.

Outputs:
- credits spent
- number of replies
- high-intent responder count
- suggested next action

## AI Cost Governance

The system must track and optimize for cost per message handled and cost per campaign generated. Gatekeeper must absorb low-value traffic. Heavy RAG should only run when retrieval or reasoning adds clear value. Rewrites and summarization should be short-context operations.

## AI Safety Boundaries

The AI should never:

1. promise product availability that is not supported by context
2. invent refund or warranty policy
3. ignore unsubscribe intent
4. continue automated handling after clear customer anger if confidence is low
5. mutate wallet or campaign state by text generation alone

## Evaluation Metrics

| Capability | Core metric |
| --- | --- |
| Strategy suggestions | Acceptance rate into draft |
| Copy generation | Edit distance before approval |
| Creative enhancement | Approval and send rate |
| Gatekeeper | Low-cost resolution rate |
| Heavy RAG | Correct resolution rate |
| Classification | Escalation precision and recall |
| Rewrite model | Recovery rate after rejection |
| ROI summaries | Tap-through to suggested next action |

## Final AI Rule

Each AI capability must earn its place through merchant value, not novelty. If a workflow works better with deterministic logic, deterministic logic should be preferred.
