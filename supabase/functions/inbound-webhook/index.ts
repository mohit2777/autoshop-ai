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

    const payload = await req.json()

    // Gupshup sends: { type, payload: { source, destination, ... } }
    const messagePayload = payload.payload || payload

    // 1. Idempotency check
    const externalId = messagePayload.id || messagePayload.messageId || crypto.randomUUID()
    const { data: existing } = await supabase
      .from('provider_events')
      .select('id')
      .eq('provider_name', 'gupshup')
      .eq('external_event_id', externalId)
      .maybeSingle()

    if (existing) {
      return new Response(
        JSON.stringify({ success: true, message: 'Duplicate event — already processed' }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 2. Persist raw event
    await supabase.from('provider_events').insert({
      provider_name: 'gupshup',
      external_event_id: externalId,
      event_type: 'inbound_message',
      payload_json: payload,
    })

    // 3. Extract message details
    const customerPhone = messagePayload.source || messagePayload.sender?.phone
    const shopNumber = messagePayload.destination
    const messageBody = messagePayload.payload?.text ||
      messagePayload.text ||
      messagePayload.body ||
      ''

    if (!customerPhone || !shopNumber) {
      return new Response(
        JSON.stringify({ success: false, error: { message: 'Missing source or destination' } }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 4. Resolve shop by virtual number
    const { data: shop } = await supabase
      .from('shops')
      .select('*')
      .eq('virtual_whatsapp_number', shopNumber)
      .single()

    if (!shop) {
      return new Response(
        JSON.stringify({ success: false, error: { message: 'Shop not found for this number' } }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      )
    }

    // 5. Resolve or create customer
    const { data: customer } = await supabase
      .from('customers')
      .upsert(
        {
          shop_id: shop.id,
          phone_number: customerPhone,
          display_name: customerPhone,
          source: 'inbound_whatsapp',
          last_interaction_at: new Date().toISOString(),
        },
        { onConflict: 'shop_id,phone_number' },
      )
      .select()
      .single()

    // 6. Resolve or create thread
    let { data: thread } = await supabase
      .from('threads')
      .select('*')
      .eq('shop_id', shop.id)
      .eq('customer_id', customer.id)
      .maybeSingle()

    if (!thread) {
      const { data: newThread } = await supabase
        .from('threads')
        .insert({
          shop_id: shop.id,
          customer_id: customer.id,
          last_message_at: new Date().toISOString(),
        })
        .select()
        .single()
      thread = newThread
    } else {
      await supabase
        .from('threads')
        .update({ last_message_at: new Date().toISOString() })
        .eq('id', thread.id)
    }

    // 7. Persist inbound message
    await supabase.from('messages').insert({
      thread_id: thread.id,
      direction: 'inbound',
      provider_message_id: externalId,
      body: messageBody,
      route_type: null, // will be set after routing
    })

    // 8. AI Routing — try Gatekeeper first
    const openaiKey = Deno.env.get('OPENAI_API_KEY')
    const openaiModel = Deno.env.get('OPENAI_MODEL') || 'gpt-5-mini'

    const gatekeeperResponse = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${openaiKey}`,
      },
      body: JSON.stringify({
        model: openaiModel,
        messages: [
          {
            role: 'system',
            content: `You are a low-cost message triage assistant for "${shop.name}" retail store.
Reply ONLY to greetings, acknowledgements, and simple routing interactions.
If the customer asks about price, availability, returns, discounts, complaints, or any fact you cannot verify, do NOT invent an answer — return a handoff signal.
Output JSON: { "route": "gatekeeper_reply" or "handoff", "reply_text": "string", "reason_code": "string" }`,
          },
          { role: 'user', content: messageBody },
        ],
        temperature: 0.3,
        max_tokens: 256,
        response_format: { type: 'json_object' },
      }),
    })

    const aiResult = await gatekeeperResponse.json()
    const routeDecision = JSON.parse(aiResult.choices[0].message.content)

    if (routeDecision.route === 'gatekeeper_reply') {
      // Send auto-reply via Gupshup
      await fetch('https://api.gupshup.io/wa/api/v1/msg', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'apikey': Deno.env.get('GUPSHUP_API_KEY')!,
        },
        body: new URLSearchParams({
          channel: 'whatsapp',
          source: shopNumber,
          destination: customerPhone,
          'src.name': Deno.env.get('GUPSHUP_APP_NAME')!,
          message: JSON.stringify({ type: 'text', text: routeDecision.reply_text }),
        }),
      })

      // Persist outbound
      await supabase.from('messages').insert({
        thread_id: thread.id,
        direction: 'outbound',
        body: routeDecision.reply_text,
        route_type: 'gatekeeper',
        confidence: 0.9,
      })
    } else {
      // Escalate to owner
      await supabase
        .from('threads')
        .update({
          escalation_status: 'pending_owner',
          latest_intent: routeDecision.reason_code,
        })
        .eq('id', thread.id)
    }

    // Mark event as processed
    await supabase
      .from('provider_events')
      .update({ processed_at: new Date().toISOString() })
      .eq('provider_name', 'gupshup')
      .eq('external_event_id', externalId)

    return new Response(
      JSON.stringify({ success: true, route: routeDecision.route }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, error: { message: error.message } }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  }
})
