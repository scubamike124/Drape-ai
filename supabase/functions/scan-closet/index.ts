// Drape · scan-closet Edge Function
// Holds the Gemini key server-side, verifies the user, enforces a monthly cap
// for free users, then inventories a closet photo with Gemini Vision.
//
// Deploy:  supabase functions deploy scan-closet
// Secret:  supabase secrets set GEMINI_API_KEY=your_key
// (SUPABASE_URL / SUPABASE_ANON_KEY / SUPABASE_SERVICE_ROLE_KEY are injected.)

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const FREE_SCAN_LIMIT = 3; // scans/month before Pro is required
const MODEL = "gemini-2.5-flash";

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
  "This is a photo of a closet / wardrobe / clothing rack with many items. " +
  "Inventory EVERY garment. GROUP identical garments by simple type + base " +
  'colour (e.g. "White shirt", "Blue jeans") and give each group a count. For ' +
  "each group also return box_2d = [ymin,xmin,ymax,xmax] (integers 0-1000, " +
  "normalised) tightly around ONE representative garment of that group. Use " +
  "simple base colours and simple types. \"name\" should read like \"<Color> <type>\".";

const CATEGORIES = ["Tops", "Bottoms", "Outerwear", "Dresses", "Shoes", "Bags", "Accessories"];

const SCHEMA = {
  type: "object",
  properties: {
    items: {
      type: "array",
      items: {
        type: "object",
        properties: {
          name: { type: "string" },
          category: { type: "string", enum: CATEGORIES },
          color: { type: "string" },
          colorHex: { type: "string" },
          count: { type: "integer" },
          box: { type: "array", items: { type: "integer" } },
        },
        required: ["name", "category", "color", "count", "box"],
      },
    },
  },
  required: ["items"],
};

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
      .from("ai_usage").select("scans").eq("user_id", user.id).eq("period", period).maybeSingle();
    const scans = usage?.scans ?? 0;

    if (!isPro && scans >= FREE_SCAN_LIMIT) {
      return json(402, { error: "limit_reached", message: "Free scan limit reached. Upgrade to Pro for unlimited scans." });
    }

    const { image } = await req.json();
    if (!image) return json(400, { error: "no_image" });

    const key = Deno.env.get("GEMINI_API_KEY");
    if (!key) return json(500, { error: "no_key", message: "GEMINI_API_KEY not set on the server." });

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${key}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: PROMPT }, { inlineData: { mimeType: "image/jpeg", data: image } }] }],
          generationConfig: { responseMimeType: "application/json", responseSchema: SCHEMA },
        }),
      },
    );
    if (!geminiRes.ok) {
      return json(502, { error: "gemini", message: `Gemini ${geminiRes.status}`, detail: await geminiRes.text() });
    }

    const data = await geminiRes.json();
    const text = data?.candidates?.[0]?.content?.parts?.[0]?.text ?? '{"items":[]}';
    const parsed = JSON.parse(text);

    // Record one scan against this month.
    await admin.from("ai_usage").upsert(
      { user_id: user.id, period, scans: scans + 1 },
      { onConflict: "user_id,period" },
    );

    return json(200, parsed);
  } catch (e) {
    return json(500, { error: "server", message: String(e) });
  }
});
