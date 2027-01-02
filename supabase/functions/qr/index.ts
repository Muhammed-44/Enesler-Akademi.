import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "https://muhammed-44.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (o: unknown, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

async function sha(s: string) {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, "0")).join("");
}
function rnd(n = 32) {
  const a = new Uint8Array(n);
  crypto.getRandomValues(a);
  return btoa(String.fromCharCode(...a)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

// Dogal sesler (js/ses.js ve index.html EA_SESLER ile ayni adlar)
const SESLER = "zeynep-tr ecem-tr gizem-tr dilek-tr emre-tr mehmet-tr florence-en sean-en hannah-en cole-en zhen-zh haoran-zh divya-hi arjun-hi carmen-es jaime-es camille-fr arnaud-fr sumaiya-bn sabbir-bn claudia-pt leandro-pt natalia-ru andrei-ru ambreen-ur usman-ur".split(" ");

const GCID = "574441513025-halh6is7rvktjifgnd4b69iic5gebdd0.apps.googleusercontent.com";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method" }, 405);
  try {
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, { auth: { persistSession: false, autoRefreshToken: false } });
    let b: any = {};
    try { b = await req.json(); } catch (_) { b = {}; }
    const act = String(b.action || "");

    if (act === "create") {
      await admin.from("qr_logins").delete().lt("expires_at", new Date().toISOString());
      const { count } = await admin.from("qr_logins").select("id", { count: "exact", head: true });
      if ((count || 0) > 500) return json({ error: "busy" }, 429);
      const secret = rnd(32);
      const device = String(b.device || "").replace(/[<>"'&]/g, "").slice(0, 80);
      const { data, error } = await admin.from("qr_logins").insert({ secret_hash: await sha(secret), device }).select("id,expires_at").single();
      if (error || !data) return json({ error: "db" }, 500);
      return json({ id: data.id, secret, expires_at: data.expires_at });
    }

    if (act === "ses") {
      const key = (Deno.env.get("DEEPGRAM_API_KEY") || "").trim();
      if (!key) return json({ error: "off" }, 503);
      const text = String(b.text || "").replace(/\s+/g, " ").trim().slice(0, 600), v = String(b.v || "");
      if (!text || !SESLER.includes(v)) return json({ error: "bad" }, 400);
      const { data: su } = await admin.auth.getUser((req.headers.get("authorization") || "").replace(/^Bearer\s+/i, ""));
      if (!su?.user) return json({ error: "unauthorized" }, 401);
      const { data: izin } = await admin.rpc("ses_al", { uid: su.user.id, k: text.length });
      if (izin !== true) return json({ error: "limit" }, 429);
      const ac = new AbortController(), tm = setTimeout(() => ac.abort(), 8000);
      const r = await fetch("https://api.deepgram.com/v2/speak?encoding=mp3&bit_rate=48000&mip_opt_out=true&model=flux-" + v, {
        method: "POST",
        headers: { Authorization: "Token " + key, "Content-Type": "application/json" },
        body: JSON.stringify({ text }),
        signal: ac.signal,
      }).catch(() => null);
      clearTimeout(tm);
      if (!r) return json({ error: "ses" }, 502);
      if (!r.ok || !r.body) return json({ error: "ses", status: r.status }, r.status === 401 || r.status === 402 ? 503 : 502);
      return new Response(r.body, { headers: { ...cors, "Content-Type": "application/octet-stream" } });
    }

    if (act === "tts") {
      const text = String(b.text || "").replace(/\s+/g, " ").trim().slice(0, 190);
      const tl = b.tl === "ar" ? "ar" : "tr";
      if (!text) return json({ error: "empty" }, 400);
      const { data: tu } = await admin.auth.getUser((req.headers.get("authorization") || "").replace(/^Bearer\s+/i, ""));
      if (!tu?.user) return json({ error: "unauthorized" }, 401);
      const u = "https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl=" + tl + "&q=" + encodeURIComponent(text);
      const r = await fetch(u, { headers: { "User-Agent": "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36" } });
      if (!r.ok) return json({ error: "tts", status: r.status }, 502);
      const buf = new Uint8Array(await r.arrayBuffer());
      if (buf.length < 200) return json({ error: "tts_empty" }, 502);
      let bin = "";
      for (let i = 0; i < buf.length; i += 32768) bin += String.fromCharCode(...buf.subarray(i, i + 32768));
      return json({ audio: btoa(bin) });
    }

    if (act === "google") {
      const tok = String(b.credential || "");
      if (tok.length < 100 || tok.length > 4000) return json({ error: "bad" }, 400);
      const r = await fetch("https://oauth2.googleapis.com/tokeninfo?id_token=" + encodeURIComponent(tok));
      const ti: any = await r.json().catch(() => ({}));
      if (!r.ok || ti.aud !== GCID || !/^(https:\/\/)?accounts\.google\.com$/.test(String(ti.iss || "")) || String(ti.email_verified) !== "true" || !ti.email) return json({ error: "google_token" }, 401);
      if (Number(ti.exp || 0) * 1000 < Date.now()) return json({ error: "google_token" }, 401);
      const email = String(ti.email).toLowerCase();
      const name = String(ti.name || "").replace(/[<>"'&]/g, "").slice(0, 30);
      const { error: ce } = await admin.auth.admin.createUser({ email, email_confirm: true, user_metadata: name ? { name } : {} });
      if (ce && !/already|registered|exists/i.test(ce.message || "")) return json({ error: "create", detail: String(ce.message || "").slice(0, 120) }, 500);
      const { data: lk, error: le } = await admin.auth.admin.generateLink({ type: "magiclink", email });
      const th = (lk as any)?.properties?.hashed_token;
      const uid = (lk as any)?.user?.id;
      if (le || !th) return json({ error: "link" }, 500);
      const bu = (lk as any)?.user?.banned_until;
      if (bu && new Date(bu).getTime() > Date.now()) return json({ error: "banned" }, 403);
      if (uid) {
        const { data: ban } = await admin.from("bans").select("until").eq("user_id", uid).gt("until", new Date().toISOString()).maybeSingle();
        if (ban) return json({ error: "banned", until: ban.until }, 403);
      }
      return json({ ok: true, token_hash: th });
    }

    const id = String(b.id || ""), secret = String(b.secret || "");
    if (!/^[0-9a-f-]{36}$/.test(id) || !/^[A-Za-z0-9_-]{40,60}$/.test(secret)) return json({ error: "bad" }, 400);
    const { data: row } = await admin.from("qr_logins").select("*").eq("id", id).maybeSingle();
    if (!row || row.secret_hash !== await sha(secret)) return json({ error: "notfound" }, 404);
    if (new Date(row.expires_at).getTime() < Date.now()) {
      await admin.from("qr_logins").delete().eq("id", row.id);
      return json({ error: "expired" }, 410);
    }

    if (act === "info") return json({ device: row.device || "", status: row.status });

    if (act === "poll") {
      if (row.status !== "approved") return json({ status: "pending" });
      await admin.from("qr_logins").delete().eq("id", row.id);
      return json({ status: "approved", token_hash: row.token_hash, username: row.approver || "" });
    }

    if (act === "approve") {
      const jwt = (req.headers.get("authorization") || "").replace(/^Bearer\s+/i, "");
      const { data: u, error: ue } = await admin.auth.getUser(jwt);
      const user = u?.user;
      if (ue || !user || !user.email) return json({ error: "unauthorized", detail: String(ue?.message || (jwt ? "no_user" : "no_token")).slice(0, 120), tok: jwt ? jwt.length : 0 }, 401);
      if (row.status !== "pending") return json({ error: "used" }, 409);
      const bu = (user as any).banned_until;
      if (bu && new Date(bu).getTime() > Date.now()) return json({ error: "banned" }, 403);
      const { data: ban } = await admin.from("bans").select("until").eq("user_id", user.id).gt("until", new Date().toISOString()).maybeSingle();
      if (ban) return json({ error: "banned" }, 403);
      const { data: lk, error: le } = await admin.auth.admin.generateLink({ type: "magiclink", email: user.email });
      const th = (lk as any)?.properties?.hashed_token;
      if (le || !th) return json({ error: "link" }, 500);
      const { data: p } = await admin.from("profiles").select("username").eq("id", user.id).maybeSingle();
      const { data: up, error: ce } = await admin.from("qr_logins").update({ status: "approved", user_id: user.id, token_hash: th, approver: p?.username || "" }).eq("id", row.id).eq("status", "pending").select("id");
      if (ce || !up || !up.length) return json({ error: "used" }, 409);
      return json({ ok: true, device: row.device || "" });
    }

    return json({ error: "bad" }, 400);
  } catch (e) {
    return json({ error: "server", detail: String((e as Error)?.message || e).slice(0, 200) }, 500);
  }
});
