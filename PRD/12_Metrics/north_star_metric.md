# AutoShop AI North Star Metric

## Purpose of This Document

This document defines the north star metric for AutoShop AI and explains why it best captures long-term product value.

## Proposed North Star Metric

**Monthly merchant conversations or campaigns that produce a meaningful customer response through AutoShop-managed workflows.**

A more operational version for internal use is:

**Number of merchant accounts per month that complete at least one campaign or AI-managed customer thread resulting in a customer reply or resolution event.**

## Why This Works

This metric connects product usage to business outcomes. It avoids vanity metrics like signups or message volume alone and instead measures whether the product is actually mediating valuable customer interactions.

## Why Not Other Metrics

- Active users alone can hide weak business value
- Credits spent alone can hide unhappy usage
- Campaigns sent alone can ignore whether anyone responds
- Messages handled alone can include junk traffic

## North Star Properties

| Property | Why it fits |
| --- | --- |
| Outcome-linked | Measures merchant-relevant engagement |
| Multi-loop aware | Includes both outbound and inbound value |
| Monetization aligned | More meaningful interactions should correlate with recharge behavior |
| Retention aligned | Merchants return when real customer outcomes happen |

## Supporting Inputs

1. merchants with first campaign approved
2. merchants with at least one AI-resolved customer thread
3. average meaningful customer responses per active merchant
4. recharge rate among merchants with meaningful responses

## Final North Star Rule

The product should optimize for valuable merchant-customer interactions, not raw AI output.
