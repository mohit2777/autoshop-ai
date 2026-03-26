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

    const { owner_message, shop_id, conversation_history } = await req.json()

    // Fetch shop profile for context
    const { data: shop } = await supabase
      .from('shops')
      .select('*')
      .eq('id', shop_id)
      .single()

    // Fetch recent campaign summaries
    const { data: campaigns } = await supabase
      .from('campaigns')
      .select('title, state, audience_snapshot_count, created_at')
      .eq('shop_id', shop_id)
      .order('created_at', { ascending: false })
      .limit(5)

    // Fetch customer segment counts
    const { data: customers } = await supabase
      .from('customers')
      .select('id')
      .eq('shop_id', shop_id)
    const customerCount = customers?.length || 0

    // Build system prompt
    const systemPrompt = `You are the AI business assistant for "${shop.name}" (${shop.category}) in ${shop.city}.
You help the shop owner create WhatsApp marketing campaigns and provide business suggestions.
Be concise, friendly, and action-oriented. Use simple language.
Total customers: ${customerCount}.
Recent campaigns: ${campaigns?.map(c => `${c.title} (${c.state})`).join(', ') || 'None'}.`

    // Call GPT-5 Mini
    const openaiResponse = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${Deno.env.get('OPENAI_API_KEY')}`,
      },
      body: JSON.stringify({
        model: Deno.env.get('OPENAI_MODEL') || 'gpt-5-mini',
        messages: [
          { role: 'system', content: systemPrompt },
          ...(conversation_history || []),
          { role: 'user', content: owner_message },
        ],
        temperature: 0.7,
        max_tokens: 1024,
      }),
    })

    const aiData = await openaiResponse.json()
    const reply = aiData.choices[0].message.content

    return new Response(
      JSON.stringify({ success: true, data: { reply } }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, error: { message: error.message } }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    )
  }
})
