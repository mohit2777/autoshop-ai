# AutoShop AI Wireframes & Structural Descriptions

## Theme & Constraints Application
Every wireframe detailed below strictly adheres to the following constants:
- **Baseline Width:** 390px (Mobile-first, scales responsively up to 768px padding out).
- **Core Background:** Soft Off-White (#F8F9FA)
- **Content Surfaces:** Pure White (#FFFFFF) rounded cards with soft box-shadows.
- **Typography:** Inter or Roboto. Minimum comfortable body text is 16px to accommodate the 40-55-year-old demographic.
- **Buttons:** Large, thick, pill-shaped edge-to-edge buttons. 
- **Accent Scale:** Ocean Blue (#0066FF) for trust/primary, Emerald Green (#10B981) for AI active status, Sunset Orange (#FF6B35) for bottom floating functional interaction, Red (#D92D20) for strict alerts.
- **Component Vibe:** Everything mimics WhatsApp elements (the chat bubbles, spacing, message boxes, and bottom input areas) mixed with a lightweight CRM. No heavy dashboards or graphs.

## Screen 1: Welcome / Setup
- **Header Structure:** Generous top padding. Centered AutoShop AI wordmark.
- **Main Deck:** A bold "Run customer offers and replies from one simple app" message spanning 3 lines.
- **Cards Stack:** 3 stacked white cards detailing benefits ("Build list", "Create campaigns", "AI replies"), separated by #E5E7EB borders.
- **Bottom:** Massive pill-shaped Ocean Blue button: "Start Setup".

## Screen 2: Voice-Led Micro-Onboarding
- **Header:** Sticky standard header. Subtle back button.
- **Body:** Prompt text reading "Tell us about your shop. You can speak naturally."
- **Center Focus:** A gigantic, pulsing Sunset Orange microphone button.
- **Below Center:** A real-time dictation text card. Slightly grayed until confirmed. Text inside is editable.
- **Sticky Footer:** "Continue" button unlocked only after transcription finishes.

## Screen 3: Home Dashboard (The "Remote Control")
- **Header:** Personalized greeting ("Good morning, Rahul") -> Right-aligned profile avatar.
- **Card 1 (Wallet):** High contrast showing credits. Visual 'recharge tank' model. "Recharge" ghost-button underneath.
- **Card 2 (AI Suggestion):** Outlined with Emerald Green indicating AI-active task. "Monsoon deal: Offer wiper blades to 50 active buyers."
- **Cards 3-N (Campaigns):** Standard thumbnail on left, title on right, delivery status in small badge format (Sent, Scheduled).
- **FAB Overlay:** Dominant bottom-center Sunset Orange FAB (Mic+Camera combo icon).

## Screen 4: Strategy Room (The "WhatsApp" Co-Pilot Space)
- **Header:** Standard WhatsApp-esque header. Says "Strategy Room" with a small green dot AI Awake indicator.
- **Canvas View:** Darkish neutral #111827 text on Off-White background.
- **Bubbles:** AI responds in clean bubbles. Merchant prompts appear right-aligned like outgoing messages.
- **Inline Component Cards:** Instead of flat text, the AI pushes "Cards" into the chat grid. 
  - *Example:* A card containing a completely tailored graphic, estimated audience size, and cost of credits.
- **Sticky Footer Composer:** A rounded text box, an Attachment paperclip, and a Mic icon identical to modern messaging apps. 

## Screen 5: Customer Thread (Inbox Escalations)
- **Header:** Customer Name + Status Tags (e.g. "Warm Lead").
- **Escalation Context Bar (If applicable):** Subtle warning-colored strip summarizing why AI handed this to the owner. (e.g. "Customer wants a bulk discount").
- **Message Area:** Customer inquiries in white bubbles, auto-AI responses clearly badged.
- **Footer:** Same familiar text/voice composer for the owner to drop in and intervene seamlessly without the customer noticing a change in interface. 

## Screen 6: Wallet & Recharge Layer
- **Header:** Simple backward navigation, clear "Wallet" text.
- **Graphic Frame:** Main display of current balance credits (large bold weight font).
- **Plan Selection:** Vertically stacked large white buttons acting as selector cards - highlighting *Starter (Ocean Blue Outline)*, *Growth*, *Boss*. 
- **Sticky Actions:** Safe area payment CTA anchored to bottom.

## Screen 7: Magic QR Generation
- **Header:** "Magic QR".
- **Container Center:** The single largest component onscreen - high contrast printable QR code inside a pure white bordered card for in-store printing.
- **Bottom Stack:** Big Ocean Blue button "Print for Counter" and ghost button "Share QR". Explainer string explicitly outlining context that when users scan this, they land in the business WhatsApp directory.
