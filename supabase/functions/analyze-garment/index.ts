// Drape · analyze-garment Edge Function
// Holds the Gemini key server-side and verifies the user, then analyses a
// SINGLE garment photo with Gemini Vision and returns structured attributes.
//
// Deploy:  supabase functions deploy analyze-garment
// Secret:  supabase secrets set GEMINI_API_KEY=your_key
// (SUPABASE_URL / SUPABASE_ANON_KEY are injected automatically.)

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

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

const CATEGORIES = ["Tops", "Bottoms", "Outerwear", "Dresses", "Shoes", "Bags", "Accessories"];
const PATTERNS = ["Solid", "Striped", "Plaid", "Floral", "Graphic", "Polka dot", "Animal", "Other"];
const FORMALITIES = ["Casual", "Smart casual", "Business", "Formal", "Athletic"];
const SEASONS = ["Spring", "Summer", "Fall", "Winter"];

const PROMPT =
  "You are a fashion cataloguer. Analyse the SINGLE clothing item in this " +
  "photo and return its attributes. Give a short product-style name. " +
  "colorHex must be the garment's dominant colour as #RRGGBB (ignore the " +
  "background). If a field is unknown, use your best guess; leave brand empty " +
  "if unsure. Pick values only from the allowed enums.";

const SCHEMA = {
  type: "object",
  properties: {
    name: { type: "string" },
    category: { type: "string", enum: CATEGORIES },
    subcategory: { type: "string" },
    colorName: { type: "string" },
    colorHex: { type: "string" },
    pattern: { type: "string", enum: PATTERNS },
    material: { type: "string" },
    brand: { type: "string" },
    formality: { type: "string", enum: FORMALITIES },
    seasons: { type: "array", items: { type: "string", enum: SEASONS } },
    styleTags: { type: "array", items: { type: "string" } },
  },
  required: ["name", "category", "colorName", "colorHex", "pattern", "formality"],
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

    // Identify the caller from their JWT — auth required so the key stays safe.
    const userClient = createClient(supabaseUrl, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user } } = await userClient.auth.getUser();
    if (!user) return json(401, { error: "unauthorized" });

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
    const text = data?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    return json(200, JSON.parse(text));
  } catch (e) {
    return json(500, { error: "server", message: String(e) });
  }
});
