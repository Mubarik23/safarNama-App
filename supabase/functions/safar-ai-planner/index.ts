// SafarNama PK — Supabase Edge Function: safar-ai-planner
// Deploy with: supabase functions deploy safar-ai-planner
// Set secret:  supabase secrets set GEMINI_API_KEY=<your-gemini-key>

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

interface PlannerRequest {
  destinationName?: string;
  region?: string;
  altitude?: string;
  bestSeason?: string;
  highlights?: string[];
  roadAdvisory?: string;
  days?: number;
  travelersCount?: number;
  travelerGroup?: string;
  comfortTier?: string;
  departureCity?: string;
  customNotes?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return new Response(
      JSON.stringify({ error: 'Method not allowed' }),
      { status: 405, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }

  const geminiKey = Deno.env.get('GEMINI_API_KEY')?.trim();
  if (!geminiKey) {
    return new Response(
      JSON.stringify({ error: 'GEMINI_API_KEY secret is not configured on Edge Function.' }),
      { status: 503, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }

  try {
    const body = (await req.json()) as PlannerRequest;
    const destinationName = String(body.destinationName || 'Hunza Valley').slice(0, 80);
    const region = String(body.region || 'Gilgit-Baltistan').slice(0, 80);
    const days = Math.min(14, Math.max(2, Number(body.days || 5)));
    const travelersCount = Math.min(20, Math.max(1, Number(body.travelersCount || 2)));
    const travelerGroup = String(body.travelerGroup || 'Couple').slice(0, 40);
    const comfortTier = String(body.comfortTier || 'Standard').slice(0, 40);
    const departureCity = String(body.departureCity || 'Islamabad').slice(0, 40);
    const roadAdvisory = String(body.roadAdvisory || 'Check NHMP road clearance before travel').slice(0, 240);
    const highlights = Array.isArray(body.highlights) ? body.highlights.slice(0, 8).join(', ') : '';
    const customNotes = String(body.customNotes || '').slice(0, 200);

    const prompt = [
      `Create a realistic ${days}-day domestic travel itinerary for ${destinationName} (${region}), Pakistan.`,
      `Group: ${travelersCount} travellers (${travelerGroup}), Comfort Tier: ${comfortTier}, Departure City: ${departureCity}.`,
      `Altitude: ${body.altitude || 'Mountain valley'}, Best Season: ${body.bestSeason || 'April - October'}.`,
      highlights ? `Key highlights to include: ${highlights}.` : '',
      `Road Advisory: ${roadAdvisory}.`,
      customNotes ? `Traveler Preferences: ${customNotes}.` : '',
      `Return ONLY valid JSON (no markdown fences) matching this schema:`,
      `{`,
      `  "summary": "2-sentence overview",`,
      `  "road_advisory": "concise highway & vehicle note",`,
      `  "packing_tips": ["tip 1", "tip 2", "tip 3", "tip 4"],`,
      `  "budget": { "stay_pkr": 0, "transport_pkr": 0, "food_pkr": 0, "activities_pkr": 0, "total_pkr": 0, "per_person_pkr": 0 },`,
      `  "schedule": [`,
      `    { "day": 1, "title": "...", "morning": "...", "afternoon": "...", "evening": "...", "stay": "...", "estimated_cost_pkr": 0 }`,
      `  ]`,
      `}`,
    ]
      .filter(Boolean)
      .join('\n');

    const geminiUrl =
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(geminiKey)}`;

    const aiResp = await fetch(geminiUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.4,
          responseMimeType: 'application/json',
        },
      }),
    });

    if (!aiResp.ok) {
      const errText = await aiResp.text();
      return new Response(
        JSON.stringify({ error: `Gemini upstream error (${aiResp.status}): ${errText}` }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const aiJson = await aiResp.json();
    const rawText: string =
      aiJson?.candidates?.[0]?.content?.parts?.[0]?.text ?? '{}';
    const cleaned = rawText.replace(/^```json\s*/i, '').replace(/```$/i, '').trim();
    const parsed = JSON.parse(cleaned);

    return new Response(JSON.stringify(parsed), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err instanceof Error ? err.message : 'Planner error' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
