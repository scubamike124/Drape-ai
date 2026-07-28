// Drape · tryon Edge Function
// Holds the Gemini key server-side, verifies the user, enforces a monthly
// try-on cap for free users, then generates a photorealistic try-on image
// (the person from the selfie wearing the chosen garment) with Gemini.
//
// Request body:  { selfie: <base64 jpeg>, garment: <base64 jpeg> }
// Response:      { image: <base64 png/jpeg> }
//
// Deploy:  supabase functions deploy tryon
// Secret:  supabase secrets set GEMINI_API_KEY=your_key
// (SUPABASE_URL / SUPABASE_ANON_KEY / SUPABASE_SERVICE_ROLE_KEY are injected.)

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const FREE_TRYON_LIMIT = 3; // try-ons/month before Pro is required
const MODEL = "gemini-2.5-flash-image";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });

const PROMPT =
  "Create a photorealistic full-body fashion photo of the PERSON in the first " +
  "image wearing the GARMENT shown in the second image. Keep the person's face, " +
  "hair, body shape and pose unchanged. Replace their current clothing with the " +
  "garment, fitting it naturally with realistic folds, lighting and shadows. " +
  "Neutral studio background. Do not alter the person's identity.";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

    // Identify the caller from their JWT.
    const userClient = createClient(supabaseUrl, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user } } = await userClient.auth.getUser();
    if (!user) return json(401, { error: "unauthorized" });

    // Admin client (bypasses RLS) for premium + usage.
    const admin = createClient(supabaseUrl, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: profile } = await admin.from("profiles").select("is_pro").eq("id", user.id).maybeSingle();
    const isPro = profile?.is_pro ?? false;

    const period = new Date().toISOString().slice(0, 7); // YYYY-MM
    const { data: usage } = await admin
      .from("ai_usage").select("tryons").eq("user_id", user.id).eq("period", period).maybeSingle();
    const tryons = usage?.tryons ?? 0;

    if (!isPro && tryons >= FREE_TRYON_LIMIT) {
      return json(402, { error: "limit_reached", message: "Free try-on limit reached. Upgrade to Pro for unlimited try-ons." });
    }

    const { selfie, garment } = await req.json();
    if (!selfie || !garment) return json(400, { error: "no_image", message: "selfie and garment are required." });

    const key = Deno.env.get("GEMINI_API_KEY");
    if (!key) return json(500, { error: "no_key", message: "GEMINI_API_KEY not set on the server." });

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${key}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{
            parts: [
              { text: PROMPT },
              { inlineData: { mimeType: "image/jpeg", data: selfie } },
              { inlineData: { mimeType: "image/jpeg", data: garment } },
            ],
          }],
          generationConfig: { responseModalities: ["TEXT", "IMAGE"] },
        }),
      },
    );
    if (!geminiRes.ok) {
      return json(502, { error: "gemini", message: `Gemini ${geminiRes.status}`, detail: await geminiRes.text() });
    }

    const data = await geminiRes.json();
    const parts = data?.candidates?.[0]?.content?.parts ?? [];
    let outImage: string | null = null;
    for (const p of parts) {
      const inline = p?.inlineData ?? p?.inline_data;
      if (inline?.data) { outImage = inline.data; break; }
    }
    if (!outImage) return json(502, { error: "no_image", message: "Gemini returned no image." });

    // Record one try-on against this month.
    await admin.from("ai_usage").upsert(
      { user_id: user.id, period, tryons: tryons + 1 },
      { onConflict: "user_id,period" },
    );

    return json(200, { image: outImage });
  } catch (e) {
    return json(500, { error: "server", message: String(e) });
  }
});
