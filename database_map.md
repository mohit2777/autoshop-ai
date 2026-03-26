# AutoShop AI Database Map

This document outlines the database structure and how your data remains synchronized across devices using Google Sign-in.

## Database Schema (Mermaid)

```mermaid
erDiagram
    USERS ||--o{ SHOP_USERS : belongs_to
    SHOPS ||--o{ SHOP_USERS : has_members
    SHOPS ||--o{ CUSTOMERS : owns
    CUSTOMERS ||--o{ CUSTOMER_TAGS : has
    CUSTOMERS ||--o{ THREADS : participates_in
    THREADS ||--o{ MESSAGES : contains
    SHOPS ||--o{ CAMPAIGNS : runs
    CAMPAIGNS ||--o{ CAMPAIGN_AUDIENCE_MEMBERS : targets
    CUSTOMERS ||--o{ CAMPAIGN_AUDIENCE_MEMBERS : targeted_by
    SHOPS ||--|| WALLET_ACCOUNTS : owns
    WALLET_ACCOUNTS ||--o{ WALLET_LEDGER_ENTRIES : has_history
    SHOPS ||--o{ PAYMENT_ORDERS : makes
    SHOPS ||--o{ MEMORY_CHUNKS : has_rag_data

    USERS {
        uuid id PK
        text phone_number
        text full_name
    }
    SHOPS {
        uuid id PK
        uuid owner_user_id FK
        text name
        text category
        text city
        text virtual_whatsapp_number
    }
    CUSTOMERS {
        uuid id PK
        uuid shop_id FK
        text phone_number
        text display_name
    }
    WALLET_ACCOUNTS {
        uuid id PK
        uuid shop_id FK
        int balance_credits
    }
```

## How Data Persistence Works

When you "Change your Phone," your data remains safe because of the **Relational Architecture** and **Google Sign-in**:

1. **Unique Identity:** When you sign in with Google, Supabase identifies you by your Google Email/ID. This generates a permanent `user_id` (UUID) in our system.
2. **The Chain of Ownership:**
   - Your `user_id` is linked to your `shop_id` in the `shop_users` table.
   - Every **Customer**, **Message**, **Campaign**, and **Rupee/Credit** in your wallet is linked to that `shop_id`.
3. **Instant Restore:** When you log in on a new phone:
   - The app asks Supabase: *"Who is this user?"*
   - Supabase says: *"This is User X."*
   - The app then fetches all **Shops** where `User X` is a member.
   - **Result:** Your entire shop, customer list, and wallet balance appear instantly, exactly as they were on the old phone.

> [!NOTE]
> Even if you lose your phone, as long as you have access to your Google Account, you never lose your business data or customers. 
