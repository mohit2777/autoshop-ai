/// Mock data service providing realistic demo data for Indian retail context
class MockData {
  // ── Owner & Shop ──
  static const ownerName = 'Vikram';
  static const shopName = 'Vikram Auto Parts';
  static const shopCategory = 'Auto Parts & Accessories';
  static const shopCity = 'Pune';
  static const virtualNumber = '+91 98765 43210';
  static int walletBalance = 1840;

  // ── Customers ──
  static final List<Map<String, dynamic>> customers = [
    {'id': '1', 'name': 'Rajesh Kumar', 'phone': '+91 94567 12345', 'source': 'device_sync', 'isOptedOut': false, 'lastInteraction': '2 hours ago', 'tags': ['warm_lead', 'recent_buyer']},
    {'id': '2', 'name': 'Priya Sharma', 'phone': '+91 98112 34567', 'source': 'qr_scan', 'isOptedOut': false, 'lastInteraction': '1 day ago', 'tags': ['campaign_responder']},
    {'id': '3', 'name': 'Amit Patel', 'phone': '+91 77889 90123', 'source': 'inbound_whatsapp', 'isOptedOut': false, 'lastInteraction': '3 hours ago', 'tags': ['warm_lead', 'high_interest']},
    {'id': '4', 'name': 'Sunita Devi', 'phone': '+91 88990 01234', 'source': 'device_sync', 'isOptedOut': true, 'lastInteraction': '5 days ago', 'tags': ['opted_out']},
    {'id': '5', 'name': 'Manoj Verma', 'phone': '+91 70012 34567', 'source': 'inbound_whatsapp', 'isOptedOut': false, 'lastInteraction': '30 min ago', 'tags': ['recent_buyer']},
    {'id': '6', 'name': 'Deepak Yadav', 'phone': '+91 90123 45678', 'source': 'device_sync', 'isOptedOut': false, 'lastInteraction': '1 week ago', 'tags': ['inactive']},
    {'id': '7', 'name': 'Kavita Gupta', 'phone': '+91 85678 90123', 'source': 'qr_scan', 'isOptedOut': false, 'lastInteraction': '4 hours ago', 'tags': ['warm_lead']},
    {'id': '8', 'name': 'Rohit Singh', 'phone': '+91 91234 56789', 'source': 'device_sync', 'isOptedOut': false, 'lastInteraction': '2 days ago', 'tags': ['campaign_responder', 'recent_buyer']},
  ];

  // ── Campaigns ──
  static final List<Map<String, dynamic>> campaigns = [
    {
      'id': '1',
      'title': 'Monsoon Wiper Blades Offer',
      'objective': 'new_stock',
      'state': 'completed',
      'audienceCount': 45,
      'creditsUsed': 45,
      'caption': '🌧️ Monsoon Ready? Premium wiper blades now at ₹299! Visit Vikram Auto Parts or reply to order.',
      'replies': 12,
      'createdAt': '2 days ago',
    },
    {
      'id': '2',
      'title': 'Brake Pad Discount - 20% Off',
      'objective': 'discount',
      'state': 'dispatching',
      'audienceCount': 38,
      'creditsUsed': 22,
      'caption': '🔧 20% OFF on all brake pads this week! Genuine parts, expert fitting. Come to Vikram Auto Parts.',
      'replies': 0,
      'createdAt': '1 hour ago',
    },
    {
      'id': '3',
      'title': 'New Battery Stock Arrival',
      'objective': 'new_stock',
      'state': 'pending_approval',
      'audienceCount': 52,
      'creditsUsed': 0,
      'caption': '🔋 Amaron & Exide batteries now in stock! Free installation with every purchase. Limited time offer.',
      'replies': 0,
      'createdAt': '10 min ago',
    },
  ];

  // ── Threads ──
  static final List<Map<String, dynamic>> threads = [
    {
      'id': '1',
      'customerId': '3',
      'customerName': 'Amit Patel',
      'lastMessage': 'Do you have Bosch wiper for Swift Dzire?',
      'lastMessageAt': '3 min ago',
      'escalationStatus': 'pending_owner',
      'escalationReason': 'Customer asking about specific product availability',
      'isUnread': true,
      'tags': ['warm_lead', 'campaign_reply'],
    },
    {
      'id': '2',
      'customerId': '5',
      'customerName': 'Manoj Verma',
      'lastMessage': 'Thanks bhai, got the brake pads installed 👍',
      'lastMessageAt': '30 min ago',
      'escalationStatus': 'none',
      'escalationReason': null,
      'isUnread': false,
      'tags': ['recent_buyer'],
    },
    {
      'id': '3',
      'customerId': '1',
      'customerName': 'Rajesh Kumar',
      'lastMessage': 'What is the price for Exide battery?',
      'lastMessageAt': '2 hours ago',
      'escalationStatus': 'none',
      'escalationReason': null,
      'isUnread': true,
      'tags': ['warm_lead'],
    },
    {
      'id': '4',
      'customerId': '2',
      'customerName': 'Priya Sharma',
      'lastMessage': 'Can I get a bulk discount for 10 air filters?',
      'lastMessageAt': '1 day ago',
      'escalationStatus': 'pending_owner',
      'escalationReason': 'Customer wants a bulk discount - needs owner approval',
      'isUnread': true,
      'tags': ['campaign_reply'],
    },
    {
      'id': '5',
      'customerId': '7',
      'customerName': 'Kavita Gupta',
      'lastMessage': 'Hi, I saw your QR code at the shop',
      'lastMessageAt': '4 hours ago',
      'escalationStatus': 'none',
      'escalationReason': null,
      'isUnread': false,
      'tags': ['qr_lead'],
    },
  ];

  // ── Thread Messages (for thread detail view) ──
  static final Map<String, List<Map<String, dynamic>>> threadMessages = {
    '1': [
      {'sender': 'customer', 'text': 'Hi, I got your message about wiper blades', 'time': '3:10 PM', 'route': null},
      {'sender': 'ai', 'text': 'Hello Amit! Yes, we have monsoon-ready wiper blades available. Which car model do you have?', 'time': '3:10 PM', 'route': 'gatekeeper'},
      {'sender': 'customer', 'text': 'Do you have Bosch wiper for Swift Dzire?', 'time': '3:12 PM', 'route': null},
      {'sender': 'system', 'text': '⚠️ AI escalated: Customer asking about specific product availability', 'time': '3:12 PM', 'route': 'handoff'},
    ],
    '2': [
      {'sender': 'customer', 'text': 'Got the brake pads you recommended', 'time': '2:30 PM', 'route': null},
      {'sender': 'ai', 'text': 'Great to hear, Manoj! How was the installation?', 'time': '2:30 PM', 'route': 'gatekeeper'},
      {'sender': 'customer', 'text': 'Thanks bhai, got the brake pads installed 👍', 'time': '2:45 PM', 'route': null},
      {'sender': 'ai', 'text': 'Happy to hear that! Drive safe 🚗', 'time': '2:45 PM', 'route': 'gatekeeper'},
    ],
    '3': [
      {'sender': 'customer', 'text': 'What is the price for Exide battery?', 'time': '11:30 AM', 'route': null},
      {'sender': 'ai', 'text': 'Hi Rajesh! We have Exide batteries starting from ₹3,500 for standard models. Which vehicle do you need it for? I can check the exact price for you.', 'time': '11:31 AM', 'route': 'rag'},
    ],
    '4': [
      {'sender': 'customer', 'text': 'Saw your campaign about brake pads', 'time': 'Yesterday', 'route': null},
      {'sender': 'ai', 'text': 'Hi Priya! Yes, we have a 20% discount on all brake pads this week. Would you like to check the options?', 'time': 'Yesterday', 'route': 'rag'},
      {'sender': 'customer', 'text': 'Can I get a bulk discount for 10 air filters?', 'time': 'Yesterday', 'route': null},
      {'sender': 'system', 'text': '⚠️ AI escalated: Customer wants a bulk discount - needs owner approval', 'time': 'Yesterday', 'route': 'handoff'},
    ],
  };

  // ── Strategy Room Messages ──
  static final List<Map<String, dynamic>> strategyMessages = [
    {'sender': 'ai', 'text': 'Good morning, Vikram! 🌤️ Here\'s what I found for you today:', 'time': '9:00 AM'},
    {'sender': 'ai', 'text': 'You have 8 warm leads from last week\'s wiper blade campaign. 12 customers replied — 3 showed strong purchase interest.', 'time': '9:00 AM'},
    {'sender': 'ai', 'type': 'suggestion', 'title': 'Follow-up Campaign Idea', 'description': 'Reach out to the 12 customers who replied to your wiper blade campaign. Offer them a service combo: wiper blades + windshield wash at ₹449.', 'audience': '12 warm leads', 'estimatedCredits': 12, 'cta': 'Create this campaign', 'time': '9:01 AM'},
    {'sender': 'owner', 'text': 'That sounds good! But I also got new Amaron batteries. Can we promote those?', 'time': '9:15 AM'},
    {'sender': 'ai', 'text': 'Great idea! Amaron batteries are popular during summer. Let me create a campaign for your recent customers who own sedans and SUVs.', 'time': '9:15 AM'},
    {'sender': 'ai', 'type': 'campaign_draft', 'title': 'New Amaron Battery Stock', 'caption': '🔋 Amaron batteries now available at Vikram Auto Parts! Free installation + 48-month warranty. Starting ₹4,200. Visit today!', 'audience': '52 customers', 'estimatedCredits': 52, 'time': '9:16 AM'},
  ];

  // ── Wallet Ledger ──
  static final List<Map<String, dynamic>> walletLedger = [
    {'type': 'deduction', 'reason': 'Campaign: Monsoon Wiper Blades', 'delta': -45, 'date': '2 days ago'},
    {'type': 'deduction', 'reason': 'AI Reply: Rajesh Kumar (Battery inquiry)', 'delta': -1, 'date': '2 hours ago'},
    {'type': 'recharge', 'reason': 'Growth Pack Recharge', 'delta': 2200, 'date': '5 days ago'},
    {'type': 'deduction', 'reason': 'Campaign: Oil Filter Clearance', 'delta': -30, 'date': '1 week ago'},
    {'type': 'deduction', 'reason': 'AI Reply: Priya Sharma (Bulk discount)', 'delta': -1, 'date': '1 day ago'},
  ];

  // ── AI Suggestion ──
  static const Map<String, dynamic> currentSuggestion = {
    'title': 'Summer Battery Campaign',
    'description': 'Summer heat damages old batteries. Offer Amaron & Exide batteries to 50 recent customers before peak season.',
    'audience': '50 active buyers',
    'estimatedCredits': 50,
    'cta': 'Create this campaign',
  };

  // ── Pricing Packs ──
  static const List<Map<String, dynamic>> pricingPacks = [
    {'code': 'starter', 'name': 'Starter Pack', 'price': 999, 'credits': 1000, 'badge': null},
    {'code': 'growth', 'name': 'Growth Pack', 'price': 1999, 'credits': 2200, 'badge': 'Most Popular'},
    {'code': 'boss', 'name': 'Boss Pack', 'price': 4999, 'credits': 5800, 'badge': 'Best Value'},
  ];
}
