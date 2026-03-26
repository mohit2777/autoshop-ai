-- AutoShop AI — Initial Schema Migration
-- 13 tables, RLS policies, indexes, and pgvector extension

-- ── Extensions ──
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "vector";

-- ══════════════════════════════════════════════════
-- TABLES
-- ══════════════════════════════════════════════════

-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone_number TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Shops (multi-tenant root)
CREATE TABLE shops (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_user_id UUID NOT NULL REFERENCES users(id),
  name TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT '',
  city TEXT NOT NULL DEFAULT '',
  brand_logo_url TEXT,
  virtual_whatsapp_number TEXT,
  onboarding_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (onboarding_status IN ('pending', 'active', 'blocked')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Shop-User membership
CREATE TABLE shop_users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL DEFAULT 'owner'
    CHECK (role IN ('owner', 'manager', 'helper')),
  UNIQUE (shop_id, user_id)
);

-- Customers
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  phone_number TEXT NOT NULL,
  display_name TEXT NOT NULL DEFAULT '',
  source TEXT NOT NULL DEFAULT 'device_sync'
    CHECK (source IN ('device_sync', 'qr_scan', 'inbound_whatsapp')),
  is_opted_out BOOLEAN NOT NULL DEFAULT FALSE,
  last_interaction_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (shop_id, phone_number)
);

-- Customer tags
CREATE TABLE customer_tags (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  tag_key TEXT NOT NULL,
  confidence NUMERIC DEFAULT 1.0,
  source TEXT NOT NULL DEFAULT 'manual'
    CHECK (source IN ('ai_inference', 'manual', 'behavior_rule')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (customer_id, tag_key)
);

-- Threads
CREATE TABLE threads (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  last_message_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  escalation_status TEXT NOT NULL DEFAULT 'none'
    CHECK (escalation_status IN ('none', 'pending_owner', 'resolved')),
  latest_intent TEXT
);

-- Messages
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  thread_id UUID NOT NULL REFERENCES threads(id) ON DELETE CASCADE,
  direction TEXT NOT NULL CHECK (direction IN ('inbound', 'outbound')),
  provider_message_id TEXT,
  body TEXT NOT NULL DEFAULT '',
  media_url TEXT,
  route_type TEXT CHECK (route_type IN ('gatekeeper', 'rag', 'human', 'owner')),
  confidence NUMERIC,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Campaigns
CREATE TABLE campaigns (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  campaign_objective TEXT NOT NULL,
  audience_snapshot_count INTEGER NOT NULL DEFAULT 0,
  preview_caption TEXT,
  preview_media_url TEXT,
  state TEXT NOT NULL DEFAULT 'draft'
    CHECK (state IN ('draft', 'optimizing', 'pending_template_approval',
      'approved_for_dispatch', 'dispatching', 'completed', 'failed',
      'paused', 'cancelled')),
  estimated_credits INTEGER NOT NULL DEFAULT 0,
  created_by_user_id UUID REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Campaign audience members
CREATE TABLE campaign_audience_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  campaign_id UUID NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  excluded_reason TEXT,
  dispatch_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (dispatch_status IN ('queued', 'sent', 'failed', 'excluded'))
);

-- Wallet accounts (1:1 with shops)
CREATE TABLE wallet_accounts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE UNIQUE,
  balance_credits INTEGER NOT NULL DEFAULT 0
    CHECK (balance_credits >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Wallet ledger entries
CREATE TABLE wallet_ledger_entries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  wallet_account_id UUID NOT NULL REFERENCES wallet_accounts(id) ON DELETE CASCADE,
  entry_type TEXT NOT NULL
    CHECK (entry_type IN ('recharge', 'deduction', 'reversal')),
  reason_code TEXT NOT NULL,
  related_entity_id UUID,
  delta_credits INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Payment orders
CREATE TABLE payment_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  provider_order_id TEXT NOT NULL,
  pack_code TEXT NOT NULL
    CHECK (pack_code IN ('starter', 'growth', 'boss')),
  status TEXT NOT NULL DEFAULT 'initiated'
    CHECK (status IN ('initiated', 'verified', 'failed')),
  amount_inr INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Provider events (webhooks)
CREATE TABLE provider_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  provider_name TEXT NOT NULL,
  external_event_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  payload_json JSONB NOT NULL DEFAULT '{}',
  processed_at TIMESTAMPTZ,
  UNIQUE (provider_name, external_event_id)
);

-- Memory chunks (RAG embeddings)
CREATE TABLE memory_chunks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shop_id UUID NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
  customer_id UUID REFERENCES customers(id) ON DELETE SET NULL,
  source_type TEXT NOT NULL
    CHECK (source_type IN ('thread_summary', 'campaign_summary', 'shop_profile')),
  content TEXT NOT NULL,
  embedding VECTOR(1536),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ══════════════════════════════════════════════════
-- INDEXES
-- ══════════════════════════════════════════════════

CREATE INDEX idx_customers_shop_phone ON customers(shop_id, phone_number);
CREATE INDEX idx_threads_shop_time ON threads(shop_id, last_message_at DESC);
CREATE INDEX idx_campaigns_shop_state ON campaigns(shop_id, state, created_at DESC);
CREATE INDEX idx_ledger_wallet_time ON wallet_ledger_entries(wallet_account_id, created_at DESC);
CREATE INDEX idx_messages_thread_time ON messages(thread_id, created_at);
CREATE INDEX idx_memory_shop ON memory_chunks(shop_id);

-- Vector similarity search index
CREATE INDEX idx_memory_embedding ON memory_chunks
  USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- ══════════════════════════════════════════════════
-- ROW LEVEL SECURITY
-- ══════════════════════════════════════════════════

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE shops ENABLE ROW LEVEL SECURITY;
ALTER TABLE shop_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE campaign_audience_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_ledger_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE memory_chunks ENABLE ROW LEVEL SECURITY;

-- Users can read their own profile
CREATE POLICY "users_own" ON users
  FOR ALL USING (id = auth.uid());

-- Shop members can access shop data
CREATE POLICY "shop_members" ON shops
  FOR ALL USING (
    id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "shop_users_members" ON shop_users
  FOR ALL USING (user_id = auth.uid());

-- Tenant-scoped policies (all data scoped to shops user belongs to)
CREATE POLICY "customers_tenant" ON customers
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "customer_tags_tenant" ON customer_tags
  FOR ALL USING (
    customer_id IN (
      SELECT id FROM customers WHERE shop_id IN (
        SELECT shop_id FROM shop_users WHERE user_id = auth.uid()
      )
    )
  );

CREATE POLICY "threads_tenant" ON threads
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "messages_tenant" ON messages
  FOR ALL USING (
    thread_id IN (
      SELECT id FROM threads WHERE shop_id IN (
        SELECT shop_id FROM shop_users WHERE user_id = auth.uid()
      )
    )
  );

CREATE POLICY "campaigns_tenant" ON campaigns
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "audience_tenant" ON campaign_audience_members
  FOR ALL USING (
    campaign_id IN (
      SELECT id FROM campaigns WHERE shop_id IN (
        SELECT shop_id FROM shop_users WHERE user_id = auth.uid()
      )
    )
  );

CREATE POLICY "wallet_tenant" ON wallet_accounts
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "ledger_tenant" ON wallet_ledger_entries
  FOR ALL USING (
    wallet_account_id IN (
      SELECT id FROM wallet_accounts WHERE shop_id IN (
        SELECT shop_id FROM shop_users WHERE user_id = auth.uid()
      )
    )
  );

CREATE POLICY "payments_tenant" ON payment_orders
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

CREATE POLICY "memory_tenant" ON memory_chunks
  FOR ALL USING (
    shop_id IN (SELECT shop_id FROM shop_users WHERE user_id = auth.uid())
  );

-- Provider events are service-only (no client access)
CREATE POLICY "events_service_only" ON provider_events
  FOR ALL USING (false);
