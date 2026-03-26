import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { createHmac } from 'https://deno.land/std@0.168.0/crypto/mod.ts'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

// Pack definitions matching PRD pricing
const PACKS: Record<string, { credits: number; amount: number }> = {
  starter: { credits: 1000, amount: 99900 },  // 999 INR in paise
  growth:  { credits: 2200, amount: 199900 }, // 1999 INR in paise
  boss:    { credits: 5800, amount: 499900 }, // 4999 INR in paise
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

    const { razorpay_payment_id, razorpay_order_id, razorpay_signature } = await req.json()

    // 1. Verify Razorpay signature
    const secret = Deno.env.get('RAZORPAY_KEY_SECRET')!
    const body = `${razorpay_order_id}|${razorpay_payment_id}`

    const encoder = new TextEncoder()
    const key = await crypto.subtle.importKey(
      'raw',
      encoder.encode(secret),
      { name: 'HMAC', hash: 'SHA-256' },
      false,
      ['sign'],
    )
    const signatureBuffer = await crypto.subtle.sign('HMAC', key, encoder.encode(body))
    const expectedSignature = Array.from(new Uint8Array(signatureBuffer))
      .map(b => b.toString(16).padStart(2, '0'))
      .join('')

    if (expectedSignature !== razorpay_signature) {
      return new Response(
        JSON.stringify({ success: false, error: { code: 'SIGNATURE_MISMATCH', message: 'Payment verification failed' } }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 2. Look up payment order
    const { data: order, error: orderError } = await supabase
      .from('payment_orders')
      .select('*')
      .eq('provider_order_id', razorpay_order_id)
      .single()

    if (orderError || !order) {
      return new Response(
        JSON.stringify({ success: false, error: { code: 'ORDER_NOT_FOUND', message: 'Payment order not found' } }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    if (order.status === 'verified') {
      return new Response(
        JSON.stringify({ success: true, message: 'Already processed' }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 3. Update order status
    await supabase
      .from('payment_orders')
      .update({ status: 'verified' })
      .eq('id', order.id)

    // 4. Credit wallet
    const pack = PACKS[order.pack_code]
    const { data: wallet } = await supabase
      .from('wallet_accounts')
      .select('*')
      .eq('shop_id', order.shop_id)
      .single()

    const newBalance = (wallet?.balance_credits || 0) + pack.credits

    await supabase
      .from('wallet_accounts')
      .update({
        balance_credits: newBalance,
        updated_at: new Date().toISOString(),
      })
      .eq('shop_id', order.shop_id)

    // 5. Create ledger entry
    await supabase.from('wallet_ledger_entries').insert({
      wallet_account_id: wallet.id,
      entry_type: 'recharge',
      reason_code: `payment_${order.pack_code}`,
      related_entity_id: order.id,
      delta_credits: pack.credits,
    })

    // 6. Persist provider event
    await supabase.from('provider_events').upsert({
      provider_name: 'razorpay',
      external_event_id: razorpay_payment_id,
      event_type: 'payment_verified',
      payload_json: { razorpay_payment_id, razorpay_order_id },
      processed_at: new Date().toISOString(),
    }, { onConflict: 'provider_name,external_event_id' })

    return new Response(
      JSON.stringify({
        success: true,
        data: {
          credits_added: pack.credits,
          new_balance: newBalance,
          order_id: order.id,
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
