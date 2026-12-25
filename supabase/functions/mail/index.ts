import { createClient } from "npm:@supabase/supabase-js@2";
import nodemailer from "npm:nodemailer@6";

const cors = {
  "Access-Control-Allow-Origin": "https://muhammed-44.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (o: unknown, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { ...cors, "Content-Type": "application/json" } });
const SUPER = "8239aa214e884411b9803b8598401615d1bffc539a0aae67df132d135777a1fb";
const NAME = "Enesler Dil Akademisi";

async function sha(s: string) {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, "0")).join("");
}
const esc = (t: string) => t.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]!));

const mask = (e: string) => { const [a, d] = e.split("@"); return (a || "").slice(0, 2) + "***@" + (d || "?"); };
let SMTP_USER = "";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method" }, 405);
  try {
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, { auth: { persistSession: false, autoRefreshToken: false } });
    const jwt = (req.headers.get("authorization") || "").replace(/^Bearer\s+/i, "");
    const { data: u } = await admin.auth.getUser(jwt);
    const user = u?.user;
    if (!user || !user.email || (await sha(user.email.trim().toLowerCase())) !== SUPER) return json({ error: "not_super" }, 403);

    SMTP_USER = (Deno.env.get("SMTP_USER") || "").trim();
    const SMTP_PASS = (Deno.env.get("SMTP_PASS") || "").replace(/\s+/g, "");
    if (!SMTP_USER || !SMTP_PASS) return json({ error: "no_smtp" }, 500);
    if (!/^[^@\s]+@(gmail|googlemail)\.com$/i.test(SMTP_USER)) return json({ error: "smtp_user_bad", user: mask(SMTP_USER) }, 400);
    if (SMTP_PASS.length !== 16) return json({ error: "smtp_pass_len", user: mask(SMTP_USER), len: SMTP_PASS.length }, 400);
    if ((await sha(SMTP_USER.toLowerCase())) === SUPER) return json({ error: "sender_private" }, 400);

    let b: any = {};
    try { b = await req.json(); } catch (_) { b = {}; }
    const scope = String(b.scope || "");
    const subject = String(b.subject || "").replace(/[\r\n]+/g, " ").trim().slice(0, 120);
    const body = String(b.body || "").trim().slice(0, 5000);
    const uids = Array.isArray(b.uids) ? b.uids.filter((x: unknown) => typeof x === "string" && /^[0-9a-f-]{36}$/.test(x)).slice(0, 500) : [];
    if (!["all", "students", "teachers", "admins", "users"].includes(scope)) return json({ error: "bad_scope" }, 400);
    if (subject.length < 2 || body.length < 2) return json({ error: "empty" }, 400);
    if (scope === "users" && !uids.length) return json({ error: "no_users" }, 400);

    const since = new Date(Date.now() - 60000).toISOString();
    const { count } = await admin.from("admin_log").select("id", { count: "exact", head: true }).eq("action", "mail").eq("actor", user.id).gte("created_at", since);
    if ((count || 0) > 0) return json({ error: "too_fast" }, 429);

    const { data: rows, error } = await admin.rpc("mail_recipients", { scope, uids });
    if (error) return json({ error: "db", detail: error.message }, 500);
    const to = [...new Set((rows || []).map((r: any) => String(r.email || "").trim().toLowerCase()).filter((e: string) => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e)))].filter((e) => e !== SMTP_USER.toLowerCase());
    if (!to.length) return json({ error: "no_recipients" }, 400);
    if (to.length > 450) return json({ error: "too_many", count: to.length }, 400);

    const tr = nodemailer.createTransport({ pool: true, maxConnections: 3, host: "smtp.gmail.com", port: 465, secure: true, auth: { user: SMTP_USER, pass: SMTP_PASS } });
    const html = '<div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:20px;border:1px solid #e5e7eb;border-radius:12px">' +
      '<h2 style="margin:0 0 14px;color:#1f2937">' + NAME + '</h2><div style="font-size:15px;line-height:1.6;color:#111827">' + esc(body).replace(/\n/g, "<br>") +
      '</div><p style="margin:22px 0 0;font-size:12px;color:#6b7280">Bu e-posta ' + NAME + ' tarafından gönderildi.</p></div>';
    const text = body + "\n\n-- \nBu e-posta " + NAME + " tarafından gönderildi.";
    let sent = 0, failed = 0, idx = 0;
    const worker = async () => {
      while (idx < to.length) {
        const addr = to[idx++];
        try { await tr.sendMail({ from: { name: NAME, address: SMTP_USER }, to: addr, subject, text, html }); sent++; }
        catch (e) { if (/Invalid login|Username and Password not accepted|535/.test(String((e as Error)?.message || e))) throw e; failed++; }
      }
    };
    await Promise.all([worker(), worker(), worker()]);
    tr.close();
    if (!sent) return json({ error: "send_failed", detail: "none sent" }, 500);
    await admin.from("admin_log").insert({ actor: user.id, actor_name: (await admin.from("profiles").select("username").eq("id", user.id).maybeSingle()).data?.username || null, action: "mail", detail: (scope + " (" + sent + "): " + subject).slice(0, 300) });
    return json({ ok: true, sent, failed });
  } catch (e) {
    const m = String((e as Error)?.message || e);
    if (/Invalid login|Username and Password not accepted|535/.test(m)) return json({ error: "smtp_auth", user: mask(SMTP_USER) }, 500);
    return json({ error: "send_failed", detail: m.slice(0, 200) }, 500);
  }
});
