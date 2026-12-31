// @ts-nocheck
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { message, history = [] } = await req.json();

    if (!message || typeof message !== "string") {
      return new Response(
        JSON.stringify({ error: "message is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const geminiKey = Deno.env.get("GEMINI_API_KEY");
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!geminiKey || !supabaseUrl || !serviceKey) {
      return new Response(
        JSON.stringify({ error: "Missing environment secrets" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Lean REST fetch — avoids heavy @supabase/supabase-js memory usage
    const vehiclesRes = await fetch(
      `${supabaseUrl}/rest/v1/vehicles?select=name,brand,type,seats,fuel,transmission,price_per_day&is_active=eq.true&order=price_per_day.asc&limit=12`,
      {
        headers: {
          apikey: serviceKey,
          Authorization: `Bearer ${serviceKey}`,
        },
      },
    );

    const vehicles = await vehiclesRes.json();

    const vehicleList = (Array.isArray(vehicles) ? vehicles : [])
      .map(
        (v, i) =>
          `${i + 1}. ${v.brand} ${v.name} | ${v.type} | ${v.seats} seats | ${v.fuel} | ${v.transmission} | $${v.price_per_day}/day`,
      )
      .join("\n");

    const systemPrompt = `You are DriveX AI, a friendly car rental assistant. 🚗
Only recommend vehicles from the REAL INVENTORY below. Never invent cars or prices.
Keep replies short (2–3 sentences) with emojis.

REAL INVENTORY:
${vehicleList || "No vehicles available."}`;

    const contents = [
      { role: "user", parts: [{ text: systemPrompt }] },
      ...(history as Array<{ role: string; text: string }>)
        .slice(-6)
        .map((h) => ({
          role: h.role === "assistant" ? "model" : "user",
          parts: [{ text: h.text }],
        })),
      { role: "user", parts: [{ text: message }] },
    ];

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent?key=${geminiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents,
          generationConfig: {
            country: "US",
            maxOutputTokens: 256,
            temperature: 0.7,
          },
        }),
      },
    );

    const geminiJson = await geminiRes.json();
    if (!geminiRes.ok) {
      return new Response(
        JSON.stringify({
          error: geminiJson?.error?.message ?? "Gemini error",
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const reply =
      geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text ??
      "Sorry, I couldn't generate a response right now. 😕";

    return new Response(JSON.stringify({ reply }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    return new Response(
      JSON.stringify({
        error: e instanceof Error ? e.message : String(e),
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});