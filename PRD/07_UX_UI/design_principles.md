# AutoShop AI Design Principles

## Purpose of This Document

This document defines the visual and interaction principles for AutoShop AI after the new design direction update. The product should no longer be described as a generic mobile app with simple cards. It should be described as a WhatsApp-familiar, AI-assisted, modern retail operating surface that feels clean, calm, responsive, and commercially useful.

The target audience is Indian retail shop owners between 40-55 years old who are frequently moving, typically operating with a single hand, under bright store-front lights.

## Core UI/Theme Palette
- **Background:** Soft Off-White (#F8F9FA) to reduce glare while providing enough contrast to make content snap.
- **Card Surface:** Pure White (#FFFFFF) with distinct, soft drop-shadows to ensure the visual element appears 'lifted' and pressable.
- **Primary Brand Accent (Trust/Links):** Ocean Blue (#0066FF). It must drive all heavy navigation decisions.
- **Success & AI Contexts:** Emerald Green (#10B981). Used exclusively where the AI is successfully doing something, or a positive transaction clears.
- **Floating Action & Centerpieces:** Sunset Orange (#FF6B35). This creates a stark, impossible-to-miss focal point for the main bottom FAB (Floating Action Button).
- **Critical Action/Escalation:** Red (#D92D20). Only to be used sparingly for an urgent customer escalation. 
- **Typography:** Deep Neutral (#111827) primary text, Muted Gray (#6B7280) secondary. 

## Base Architecture Rules
- **Responsive Standard:** 390px base width, but gracefully adaptable up to 768px for tablet-style point-of-sale setups. 
- **Thumb-Friendly Paradigm:** All major components must exist heavily along the bottom-third of the screen viewport. 
- **No Dense Metrics:** No charts, no tiny edge-aligned controls, no overly complex filter trees. Information is displayed in actionable 'Card Stacks'. 

## Core Emotional Targets

| Moment | Emotional target | UX implication |
| --- | --- | --- |
| First open | Reassurance | Clean layout, clear product promise, low-friction entry |
| Onboarding | Guided confidence | Voice-first input, simple prompts, visible progress |
| Home dashboard | Control | Strong cards, obvious next action, no dense analytics |
| Strategy room | Collaboration | Conversational layout, inline suggestions, AI feels helpful |
| Campaign preview | Trust | Accurate message preview, visible credits, strong approval hierarchy |
| Inbox and escalations | Clarity | Urgent threads surfaced, no hidden important states |
| Recharge | Transparency | Prepaid mental model, visible value, no billing confusion |

## Principle 1: Familiar Before Smart
The app must feel understandable before it feels advanced. The merchant should recognize the conversation rhythm, the inbox patterns, the reply structure, and the thumb-based interaction model before noticing any AI sophistication.

- Chat surfaces must visually echo WhatsApp familiarity (padding, bubbles).
- The screen hierarchy must rely on distinct white cards, not nested dashboards.

## Principle 2: AI Must Feel Present, Not Intimidating
AI should be visible as an active helper, but never visually dominant in a cold or robotic way.

- Use the Emerald Green accent only for AI awake states and helpful active moments.
- Use conversational copy such as "I found a good campaign idea" instead of abstract model language.

## Principle 3: Marketing Energy, Operational Calm
The app supports campaign creation and customer engagement, so it should carry a subtle promotional energy. However, the interface must remain calm and legible.

- Use Sunset Orange as a high-attention action color for the main FAB.
- Let the neutral #F8F9FA background isolate elements so they aren't overwhelming.

## Principle 4: Big Actions, Small Decisions
The app should reduce cognitive load by limiting the number of decisions the merchant makes on each screen.

Preferred user decisions:
1. Approve
2. Edit
3. Cancel
4. Open Chat
5. Recharge
6. Use Suggested Action
