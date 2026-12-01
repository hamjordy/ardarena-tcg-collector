import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") return json({ error: "Method not allowed" }, 405);

  // Supabase's gateway verifies the user's Supabase Auth JWT before this code runs.
  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return json({ error: "Authentication required" }, 401);
  }

  const apiKey = Deno.env.get("CARDSIGHT_API_KEY");
  if (!apiKey) return json({ error: "Card recognition service is not configured" }, 503);

  try {
    const payload = await request.json();
    const imageBase64 = payload?.imageBase64;
    const filename = typeof payload?.filename === "string" ? payload.filename : "card.jpg";
    if (typeof imageBase64 !== "string" || imageBase64.length < 100) {
      return json({ error: "A valid card image is required" }, 400);
    }
    // CardSight accepts images up to 20 MB; keep a smaller request limit for mobile reliability.
    if (imageBase64.length > 16_000_000) {
      return json({ error: "Image is too large. Please use a smaller photo." }, 413);
    }

    const binary = atob(imageBase64);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);

    const form = new FormData();
    const safeName = filename.replace(/[^a-zA-Z0-9._-]/g, "_").slice(0, 80) || "card.jpg";
    form.append("image", new Blob([bytes], { type: "image/jpeg" }), safeName);

    const upstream = await fetch("https://api.cardsight.ai/v1/identify/card", {
      method: "POST",
      headers: { "X-API-Key": apiKey },
      body: form,
      signal: AbortSignal.timeout(25_000),
    });
    const responseText = await upstream.text();
    let result: unknown;
    try { result = JSON.parse(responseText); }
    catch { result = { message: "Recognition provider returned an invalid response" }; }

    if (!upstream.ok) {
      return json({
        error: "Card recognition request failed",
        providerStatus: upstream.status,
        details: result,
      }, upstream.status >= 500 ? 502 : upstream.status);
    }
    return json(result);
  } catch (error) {
    console.error("CardSight identify request failed", error);
    return json({ error: "Unable to identify this card right now" }, 502);
  }
});
