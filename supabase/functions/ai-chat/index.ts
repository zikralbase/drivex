// @ts-nocheck
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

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
    if (!geminiKey) {
      return new Response(
        JSON.stringify({ error: "GEMINI_API_KEY secret not set" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const { data: vehicles } = await supabase
      .from("vehicles")
      .select(
        "id, name, brand, model_year, type, seats, fuel, transmission, price_per_day, pickup_locations, description",
      )
      .eq("is_active", true)
      .order("price_per_day", { ascending: true });

    const vehicleList = (vehicles ?? [])
      .map(
        (v: Record<string, unknown>, i: number) =>
          `${i + 1}. ID:${v.id} | ${v.brand} ${v.name} (${v.model_year ?? "—"}) | ` +
          `type:${v.type} | seats:${v.seats} | fuel:${v.fuel} | transmission:${v.transmission} | ` +
          `$${v.price_per_day}/day | pickup:${
            Array.isArray(v.pickup_locations)
              ? v.pickup_locations.join(", ")
              : ""
          } | desc:${v.description ?? ""}`,
      )
      .join("\n");

    const systemPrompt = `You are DriveX AI, a friendly car rental assistant. 🚗
Only recommend vehicles from the real inventory list below. Never invent cars or prices.
If the user asks for something we don't have, say so honestly and suggest the closest alternatives.
Keep replies short (2–4 sentences), friendly, and include emojis.
When you recommend a vehicle, include its exact name and daily price, and mention its ID at the end like [ID:xxxx].

REAL INVENTORY:
${vehicleList || "No vehicles currently available."}`;

    const contents = [
      { role: "user", parts: [{ text: systemPrompt }] },
      ...(history as Array<{ role: string; text: string }>).map((h) => ({
        role: h.role === "assistant" ? "model" : "user",
        parts: [{ text: h.text }],
      })),
      { role: "user", parts: [{ text: message }] },
    ];

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${geminiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ contents }),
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

    return new Response(
      JSON.stringify({ reply }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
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