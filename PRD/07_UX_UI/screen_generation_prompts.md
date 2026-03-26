# AutoShop AI Screen Generation Prompts

## Purpose of This Document

This document contains generator-ready prompts for creating AutoShop AI screens with high consistency. The prompts are written so a UI generation tool can produce layouts that match the PRD, the WhatsApp-inspired interaction model, and the merchant-friendly visual language defined in the UX documents.

## How To Use These Prompts

Use the global prompt first for every screen generation run. Then use the specific screen prompt for the screen you want to create. If a tool supports multi-screen generation, include the global prompt once and then append the screen prompts in order.

These prompts are designed to generate:

1. A mobile-first Flutter-style application UI
2. A WhatsApp-familiar visual language
3. A modern AI-assisted business feel
4. A clean, responsive layout suitable for Android phones and adaptable to larger mobile widths

## Global Generation Prompt

Use this prompt before every screen-specific prompt:

```markdown
Design a mobile-first business app called AutoShop AI for Indian retail shop owners. The app should feel like WhatsApp made for marketing, customer follow-up, and AI assistance. The user is often 40 to 55 years old, busy, standing in a store, and using the app with one hand. The UI must feel familiar, low-stress, modern, and trustworthy.

DESIGN SYSTEM REQUIRED:
- Platform: Mobile app, Android-first, responsive for wider phones and small tablets
- Theme: Light theme, modern, clean, tactile, high trust, AI-assisted business app
- Visual inspiration: WhatsApp familiarity + modern AI product polish + lightweight marketing app energy
- Background color: Soft off-white #F8F9FA
- Card color: Pure white #FFFFFF
- Primary brand accent: Ocean Blue #0066FF for trust, links, important actions, and highlighted business states
- Success and AI-active accent: Emerald Green #10B981
- Main floating action accent: Sunset Orange #FF6B35
- Critical alert accent: Red #D92D20
- Text primary: very dark neutral, close to #111827
- Text secondary: muted gray, close to #6B7280
- Border and divider color: soft gray close to #E5E7EB
- Typography: Inter or Roboto, minimum comfortable body size, strong bold weights for balances, names, and important counts
- Components: large pill-shaped buttons, rounded cards, soft shadows, WhatsApp-like chat bubbles, simple visual hierarchy
- Layout behavior: thumb-friendly, big tap targets, low clutter, strong spacing, clear top-to-bottom reading order
- Motion: subtle and calm, no flashy gradients or excessive animation

MANDATORY PRODUCT FEEL:
- The app must feel like a business remote control, not a SaaS dashboard
- It must feel familiar before it feels smart
- Show AI as helpful and awake, but never robotic or futuristic in a cold way
- Keep the screen readable in bright store lighting
- Do not use dense charts or admin-style tables on primary merchant screens
- No empty states: if data is missing, show a useful suggested action

MANDATORY STRUCTURE RULES:
- Use a safe top area with a clear title or context
- Use a strong central content area made of cards or message surfaces
- Keep bottom actions reachable with one hand
- Where relevant, use a bottom-centered floating action button as the most visually dominant entry point
- Keep screen-specific actions obvious and limited

WHATSAPP-INFLUENCED RULES:
- Chat screens should resemble WhatsApp in familiarity, spacing, and message rhythm
- Use green and white conversational cues carefully, but keep the overall app brand aligned with off-white, blue, green, and orange
- Messages should feel human, conversational, and operational
- Read-state, reply-state, and message-source should be understandable at a glance

RESPONSIVE RULES:
- Design for 390px mobile width first
- Preserve strong spacing and hierarchy at 430px to 768px widths
- Avoid tiny edge-aligned controls
- Keep important cards full-width or nearly full-width on mobile
```

## Screen 1 Prompt: Welcome and Setup Entry

### Screen goal

Reduce fear, establish trust, and move the user into onboarding fast.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top 15 percent | App wordmark + short trust line | Center aligned, generous top spacing, simple and confident |
| Upper middle | Hero heading | Large bold heading explaining that the app helps with customers, campaigns, and replies |
| Middle | 2 or 3 stacked benefit cards | White cards with icon, short title, and one-line explanation |
| Lower middle | Merchant-friendly product preview strip | Small visual showing WhatsApp-like chat preview and campaign preview card |
| Bottom | Primary and secondary actions | Large primary pill button for Start Setup, smaller ghost button for Sign In |

### Generator prompt

```markdown
Create the AutoShop AI welcome screen for a mobile app. Make it feel like a WhatsApp-familiar AI business assistant for shop owners.

Screen structure:
1. Top center: AutoShop AI wordmark, small line below saying AI helper for customer marketing and replies.
2. Main hero section: bold headline like "Run customer offers and replies from one simple app." Use large readable typography and calm spacing.
3. Below hero: three stacked white feature cards with soft shadow.
   - Card 1: "Build customer list automatically"
   - Card 2: "Create WhatsApp campaigns with AI"
   - Card 3: "Let AI handle simple replies"
   Each card should have a left icon, bold title, short supporting text, and enough padding for older users.
4. Above the bottom actions: a compact visual preview showing a WhatsApp-style message thread on one side and a campaign preview card on the other, arranged as layered cards to imply product capability.
5. Bottom area: one large full-width pill-shaped primary button in Ocean Blue for "Start Setup" and one smaller secondary ghost button for "I already have an account".

UX details:
- Keep the screen airy and reassuring
- No complex illustration style
- Show trust through spacing and clean surfaces
- Use soft off-white background and white cards
- Make all tappable surfaces large and obvious
```

## Screen 2 Prompt: Voice-Led Onboarding

### Screen goal

Help the merchant describe the shop profile with almost no typing.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Progress step bar | Thin, clear step indicator with labels like Shop Info, Contacts, Number |
| Upper area | Title + helper text | Left aligned or centered, telling the user to speak about the shop |
| Center | Massive microphone interaction zone | Circular or rounded glowing action surface in Sunset Orange |
| Below center | Live transcript card | White card with transcribed text and subtle edit icon |
| Bottom | Continue action | Large primary button, disabled until transcript exists |

### Generator prompt

```markdown
Create a voice-led onboarding screen for AutoShop AI. The screen should feel simple, modern, and highly thumb-friendly.

Screen structure:
1. Top safe area: back button on left, onboarding title in center, small progress indicator below.
2. Main instruction block: bold title "Tell us about your shop" and a short line like "You can speak naturally. We will fill this for you."
3. Centerpiece: very large glowing microphone button anchored near the visual center. Use Sunset Orange as the dominant action color. Make it the most eye-catching element.
4. Directly below: a live transcript card showing example spoken content like shop name, category, city, and products. The card should look editable and forgiving.
5. Add a small helper row under transcript with actions like "Speak again" and "Edit text".
6. Bottom sticky area: full-width primary Continue button and a smaller text action for "Skip and type manually".

UX details:
- The microphone must feel like the universal primary interaction
- Make the transcript card large enough for easy reading
- The screen should not feel technical or form-heavy
- Use soft shadows and large tap targets
```

## Screen 3 Prompt: Contacts Permission and Import

### Screen goal

Get permission while immediately communicating why it matters.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Step indicator and title | Continuation of onboarding pattern |
| Upper middle | Permission explanation card | Clear, friendly explanation tied to customer recovery and repeat business |
| Center | Large illustrated contacts card | Simple phonebook/contact visuals, not cartoonish |
| Lower middle | Permission CTA block | Big Allow Contacts button, subdued Skip for now button |
| Bottom | Import progress state | If granted, transform section into progress card and preview sample contacts |

### Generator prompt

```markdown
Create the contacts permission screen for AutoShop AI. This should feel trustworthy, practical, and outcome-driven.

Screen structure:
1. Keep the same onboarding header and step progress pattern as earlier screens.
2. Main white card near the top explaining why contacts matter. Use a bold title like "Find your customers instantly" and supporting text like "We will help you identify likely customers from your phonebook."
3. Center visual: a clean phone contacts illustration or stack of contact chips in a rounded white surface.
4. Primary action: large full-width Ocean Blue pill button labeled "Allow Contacts".
5. Secondary action beneath: smaller ghost button "Skip for now".
6. Add a below-the-fold preview block that, when permission is granted, shows an import progress card with sample imported names and phone numbers in blurred or illustrative form.

UX details:
- The permission ask should feel beneficial, not invasive
- Avoid security-warning aesthetics
- If showing sample contacts, present them as useful customer records, not raw data clutter
```

## Screen 4 Prompt: Number Provisioning Status

### Screen goal

Show that the virtual WhatsApp number is being connected and explain why it matters.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Setup header | Same onboarding continuity |
| Upper middle | Status card | Large white card with number setup progress, spinner or progress indicator |
| Middle | Explanation block | What the number does: receives replies, captures QR leads, sends approved campaigns |
| Lower middle | Confidence strip | Short assurance that setup may take a moment but nothing is broken |
| Bottom | Continue or waiting action | Depending on state, either disabled waiting button or Continue |

### Generator prompt

```markdown
Create a number provisioning status screen for AutoShop AI. The screen should communicate patience, trust, and technical work happening in the background without feeling technical.

Screen structure:
1. Top: onboarding header and step state.
2. Main hero card: large centered card showing a WhatsApp-style business number being activated. Include a progress state such as "Connecting your business number..." and a soft animated spinner or progress ring.
3. Under the hero card: three short rows explaining value:
   - Receive customer replies
   - Capture walk-in leads from QR
   - Send approved campaigns safely
4. Add a subtle reassurance note like "This usually takes a short time. You can continue once it is ready."
5. Bottom sticky action area: disabled or waiting primary button if still pending, or active Continue button if ready.

UX details:
- Avoid raw API or provider wording
- Use soft green and blue states to imply trust and AI readiness
- Make the status feel active, not broken
```

## Screen 5 Prompt: Home Dashboard

### Screen goal

Act as a next-action control center, not a dense admin dashboard.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Greeting and urgent banner area | Personalized greeting, optional disconnected-number red banner |
| Upper section | Wallet summary card | Large balance, prepaid visual metaphor, recharge shortcut |
| Middle | AI quick action card | Suggestion card with one recommended next move |
| Lower middle | Campaign status cards | Stacked cards with state, audience count, credits, and action |
| Bottom content | Unresolved chat alert card | High-priority escalation card if needed |
| Bottom overlay | Floating action button | Bottom-centered Sunset Orange FAB for voice, camera, or new action |

### Generator prompt

```markdown
Create the AutoShop AI home dashboard as a mobile control center. It should feel like a WhatsApp-inspired AI business remote control, not a SaaS analytics page.

Screen structure:
1. Top safe area: greeting like "Good morning, Vikram" on left, small avatar or profile action on right.
2. Directly under header: optional urgent full-width red banner for disconnected number or blocked action states.
3. First major card: wallet summary card using a prepaid recharge metaphor. Show credit balance in large bold text, a simple fill meter or battery-style visual, and a small Recharge action.
4. Second major card: AI quick action or suggestion card. Example: "Monsoon season is here. Offer wiper blades to 50 recent customers." Include one primary CTA like "Create this campaign".
5. Then a stack of campaign cards with clean business-friendly states such as Pending approval, Dispatching, Completed. Each card should show title, media thumbnail, audience count, credit cost, and one tap target.
6. If an escalation exists, pin an urgent white card with subtle red accent showing customer name, issue summary, and "Open Chat".
7. Floating action button: large, circular or pill-round, bottom centered, Sunset Orange, visually dominant. It should suggest microphone plus camera capability.

UX details:
- No charts
- Use white cards with large spacing
- Make the AI suggestion card feel valuable, not gimmicky
- Keep every section tappable and understandable at a glance
```

## Screen 6 Prompt: Strategy Room

### Screen goal

Create a WhatsApp-like AI-owner workspace for campaign creation and business guidance.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Chat header | AI identity, active state indicator, maybe small shop context |
| Main body | Message thread | Alternating AI and owner bubbles, lots of breathing room |
| Inline blocks | Suggestion cards and media preview cards | Embedded between messages, full-width cards with rounded corners |
| Bottom | Composer | Mic, upload, text field, send, all thumb friendly |

### Generator prompt

```markdown
Create the Strategy Room screen for AutoShop AI. It should feel like a WhatsApp chat between the shop owner and a smart marketing assistant.

Screen structure:
1. Header: back button, title "Strategy Room", small AI awake indicator in Emerald Green, optional subtitle like "Your AI marketing helper".
2. Main thread: WhatsApp-inspired message bubbles with owner messages on one side and AI responses on the other. Use clean spacing and subtle timestamps.
3. Inside the thread, insert modern assistant cards:
   - suggestion card
   - customer segment card
   - media upload card
   - campaign preview teaser card
4. The AI bubble style should feel trustworthy and slightly premium, not cartoonish.
5. The owner bubble should feel familiar and simple.
6. Bottom composer: rounded text field, upload button, large mic trigger, and send button. Keep controls large and reachable.

UX details:
- Preserve WhatsApp familiarity
- Make the AI feel helpful and calm
- Show media, suggestions, and campaign blocks inline without breaking the conversation rhythm
- Avoid complex top-level tabs on this screen
```

## Screen 7 Prompt: Campaign Preview Card / Approval Screen

### Screen goal

Show exactly what the customer will receive and make approval feel safe.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Compact header | Back, title, maybe draft badge |
| Upper section | Large media preview | Studio-enhanced image or video poster, prominent and polished |
| Middle | WhatsApp-style message card | Caption, quick actions, brand context |
| Lower middle | Credits and audience summary | Clean row with count and cost |
| Bottom | Approval action group | Approve and Publish primary button, Edit and Cancel secondary actions |

### Generator prompt

```markdown
Create the campaign preview and approval screen for AutoShop AI. It should feel like a polished, trust-heavy confirmation moment before sending a WhatsApp campaign.

Screen structure:
1. Top header: back button, title "Campaign Preview", optional draft or review badge.
2. Main media area: large rounded media block showing the improved product creative. The image should feel studio-ready and campaign-worthy.
3. Under media: a customer-facing WhatsApp-style message card showing the caption exactly as customers would receive it. Include native-looking quick action chips or buttons such as "Interested", "Price?", and "Stop Promos".
4. Below the message: compact summary rows for audience count, estimated credits, and campaign goal.
5. Bottom sticky action area:
   - full-width primary pill button in Ocean Blue: "Approve and Publish"
   - two secondary actions beneath or beside it: "Edit" and "Cancel"

UX details:
- The preview must feel accurate and trustworthy
- Estimated credits should be visible but not visually dominant over approval
- Secondary actions should feel available but subdued
```

## Screen 8 Prompt: Inbox List

### Screen goal

Make customer conversations scannable, with escalations and campaign replies prioritized.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Header + search | Title, search bar, maybe filter icon |
| Upper content | Escalation section | Pinned urgent conversations with red accent or urgent chip |
| Main list | Thread rows | Name, preview, timestamp, badges, unread count |
| Thread metadata | Chips | campaign reply, opted out, urgent, AI handled |
| Bottom overlay | Floating action button | Same global FAB pattern if applicable |

### Generator prompt

```markdown
Create the customer inbox list for AutoShop AI. This should feel familiar like WhatsApp but more operational and better prioritized for business use.

Screen structure:
1. Header row with title "Inbox", search input, and a small filter action.
2. If urgent items exist, place a pinned escalation section at the top with one or two highlighted cards.
3. Main thread list: each row should show customer name, latest message preview, time, unread badge if needed, and small chips such as "Campaign Reply", "Urgent", or "Opted Out".
4. Keep the thread rows spacious, touch-friendly, and easy to scan.
5. Use white surfaces on off-white background with subtle dividers.

UX details:
- Urgent business conversations should stand out without making the whole screen stressful
- The screen should look like a smarter WhatsApp inbox, not a ticketing system
- Maintain large tap targets and readable text
```

## Screen 9 Prompt: Customer Thread View

### Screen goal

Let the owner quickly understand the situation and reply with confidence.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Customer header | Name, tags, status, quick back action |
| Below header | Escalation context bar | If escalated, show why and what AI detected |
| Main body | Full conversation thread | WhatsApp-like bubbles with source attribution |
| Lower body | Suggested reply chips | Optional AI support suggestions |
| Bottom | Reply composer | Large text input plus send and mic controls |

### Generator prompt

```markdown
Create the customer thread screen for AutoShop AI. It should feel like WhatsApp for the conversation view, but enhanced for business context and handoff clarity.

Screen structure:
1. Header: back button, customer name, small status tags such as warm lead or recent buyer.
2. If the thread was escalated, show a compact highlighted context bar directly under the header with text like "Needs owner help: customer asked about unavailable stock" or "Customer seems upset".
3. Main conversation thread with familiar chat bubbles. Clearly distinguish customer messages, AI replies, and owner replies using subtle styling differences.
4. Insert optional mini AI suggestion chips near the bottom such as "Share price", "Ask size", or "Mark resolved".
5. Bottom composer: large rounded input, mic button, and send button.

UX details:
- The screen should prioritize clarity and confidence
- Do not overload with CRM detail panels
- Context should be visible without hiding the familiarity of the chat
```

## Screen 10 Prompt: Wallet and Recharge

### Screen goal

Make credits feel understandable, visual, and low-stress.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Header and current balance | Large balance, clear label |
| Upper middle | Fill meter or jar visualization | Prepaid mental model, visually simple |
| Middle | Pack cards | Starter, Growth, Boss with credits and price |
| Lower middle | Ledger preview | Last few credit additions and deductions |
| Bottom | Sticky recharge CTA | If pack selected, show payment CTA |

### Generator prompt

```markdown
Create the wallet and recharge screen for AutoShop AI. The design should feel like a prepaid mobile recharge screen mixed with a modern business wallet.

Screen structure:
1. Header with title "Wallet" and current balance displayed prominently.
2. Large visual balance component near the top, like a filling jar, battery, or vertical credit tank. Keep it modern and simple, not playful.
3. Three clean pack cards stacked vertically or in a comfortable scroll area:
   - Starter Pack
   - Growth Pack
   - Boss Pack
   Each card must show price, credits, bonus if any, and a strong selection state.
4. A small ledger card below showing recent events like campaign deduction, recharge added, and AI reply deduction.
5. Bottom sticky action for selected pack purchase.

UX details:
- Make credits feel transparent and tangible
- Keep the recharge decision simple
- Avoid finance-app complexity
```

## Screen 11 Prompt: Customer List / CRM View

### Screen goal

Show structured customer memory without feeling like a traditional CRM.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Header + search | Title and search field |
| Below top | Filter chips | recent buyers, campaign responders, inactive, opted out |
| Main body | Customer cards or rows | Name, recent activity, tags, phone, quick insight |
| Optional empty state | Quick action card | import contacts or use Magic QR |

### Generator prompt

```markdown
Create the customer list screen for AutoShop AI. This is a CRM view, but it must not feel like enterprise CRM software. It should feel simple, scannable, and useful.

Screen structure:
1. Header with title "Customers" and a search input.
2. Horizontal filter chips below the header for common segments such as Recent Buyers, Campaign Replies, Inactive, and Opted Out.
3. Main list made of spacious customer cards or clean rows. Each item should show:
   - customer name
   - phone number or short identifier
   - latest interaction summary
   - one or two lifecycle tags
   - optional opt-out badge
4. Tapping a customer should clearly feel like opening a deeper conversation or profile, not editing a spreadsheet row.

UX details:
- The screen should feel organized but not data-heavy
- Avoid lots of columns, tables, or technical filters
- Keep the tag system understandable in plain business language
```

## Screen 12 Prompt: Magic QR View

### Screen goal

Make the QR feel real, useful, and easy to deploy in-store.

### Element placement and behavior

| Area | Element | Placement and details |
| --- | --- | --- |
| Top | Header | Title and maybe small info action |
| Upper middle | Big QR card | Centered, printable-looking white card |
| Below QR | Explanation text | Short plain-language explanation of how walk-in customers join |
| Lower middle | Share and print actions | Large buttons |
| Bottom | Source attribution or benefits list | Small rows showing what happens after scan |

### Generator prompt

```markdown
Create the Magic QR screen for AutoShop AI. The screen should make the QR asset feel useful and business-ready, not like a hidden feature.

Screen structure:
1. Header with title "Magic QR".
2. Large centered white QR card with soft shadow and enough margin so it looks printable and premium.
3. Below the QR, add short explainer text like "When customers scan this, they open WhatsApp and message your shop. We automatically add them to your customer list."
4. Add two large actions: "Share QR" and "Print for Counter".
5. Add a simple benefit card beneath showing:
   - captures walk-in leads
   - works through WhatsApp
   - grows your customer list automatically

UX details:
- The QR must be the visual hero
- Make the screen feel useful for in-store setup
- Keep it simple, calm, and practical
```

## Shared State Prompt Add-On

Append this when generating variants for any screen:

```markdown
Also generate the following UI states for this same screen while preserving layout consistency:
1. loading state
2. empty-but-actionable state
3. offline or low-network queued state
4. recoverable error state with specific next action
Use plain business language and do not create dead ends.
```

## Final Consistency Prompt

Use this if the tool is generating multiple screens at once:

```markdown
Keep all screens visually consistent as one product system. Reuse the same header logic, card radius, spacing rhythm, button style, typography scale, floating action button treatment, and WhatsApp-inspired conversational language. The product should feel modern and clean, but never generic. It should feel like a trustworthy AI marketing and customer-reply assistant built on top of a WhatsApp mental model for Indian retailers.
```
