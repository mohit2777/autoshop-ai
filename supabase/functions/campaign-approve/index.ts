import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const { campaign_id, confirm_estimated_credits } = await req.json()

    // 1. Fetch campaign
    const { data: campaign, error: campaignError } = await supabase
      .from('campaigns')
      .select('*')
      .eq('id', campaign_id)
      .single()

    if (campaignError || !campaign) {
      return new Response(
        JSON.stringify({ success: false, error: { code: 'NOT_FOUND', message: 'Campaign not found' } }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    if (campaign.state !== 'draft') {
      return new Response(
        JSON.stringify({ success: false, error: { code: 'INVALID_STATE', message: 'Campaign must be in draft state' } }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 2. Validate wallet balance
    const { data: wallet } = await supabase
      .from('wallet_accounts')
      .select('*')
      .eq('shop_id', campaign.shop_id)
      .single()

    if (!wallet || wallet.balance_credits < confirm_estimated_credits) {
      return new Response(
        JSON.stringify({
          success: false,
          error: {
            code: 'INSUFFICIENT_CREDITS',
            message: `You need ${confirm_estimated_credits - (wallet?.balance_credits || 0)} more credits`,
          },
        }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 3. Build audience (exclude opted-out customers)
    const { data: eligibleCustomers } = await supabase
      .from('customers')
      .select('id')
      .eq('shop_id', campaign.shop_id)
      .eq('is_opted_out', false)

    // 4. Insert audience members
    const audienceMembers = (eligibleCustomers || []).map(c => ({
      campaign_id,
      customer_id: c.id,
      dispatch_status: 'queued',
    }))

    if (audienceMembers.length > 0) {
      await supabase.from('campaign_audience_members').insert(audienceMembers)
    }

    // 5. Deduct credits
    const newBalance = wallet.balance_credits - confirm_estimated_credits
    await supabase
      .from('wallet_accounts')
      .update({ balance_credits: newBalance, updated_at: new Date().toISOString() })
      .eq('id', wallet.id)

    // 6. Create ledger entry
    await supabase.from('wallet_ledger_entries').insert({
      wallet_account_id: wallet.id,
      entry_type: 'deduction',
      reason_code: 'campaign_send',
      related_entity_id: campaign_id,
      delta_credits: -confirm_estimated_credits,
    })

    // 7. Transition campaign state
    await supabase
      .from('campaigns')
      .update({
        state: 'pending_template_approval',
        audience_snapshot_count: audienceMembers.length,
      })
      .eq('id', campaign_id)

    // 8. Submit template to Gupshup
    const gupshupResponse = await fetch(
      `https://partner.gupshup.io/partner/app/${Deno.env.get('GUPSHUP_APP_NAME')}/templates`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'apikey': Deno.env.get('GUPSHUP_API_KEY')!,
        },
        body: JSON.stringify({
          elementName: `campaign_${campaign_id.slice(0, 8)}`,
          category: 'MARKETING',
          body: campaign.preview_caption,
        }),
      },
    )

    return new Response(
      JSON.stringify({
        success: true,
        data: {
          campaign_id,
          state: 'pending_template_approval',
          audience_count: audienceMembers.length,
          credits_deducted: confirm_estimated_credits,
          new_balance: newBalance,
        },
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, error: { message: error.message } }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  }
})
