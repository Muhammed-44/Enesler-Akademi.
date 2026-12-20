import webpush from "npm:web-push@3.6.7";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (o: unknown, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

function text(n: any) {
  const u = n.from_username ? "@" + n.from_username : "Biri";
  if (n.kind === "poke") return { title: "Enesler Akademi", body: u + " seni \u00e7al\u0131\u015fmaya \u00e7a\u011f\u0131r\u0131yor!" };
  if (n.kind === "homework") return { title: "Yeni \u00f6dev", body: (n.from_name || u) + ": " + (n.extra || "") };
  if (n.kind === "friend_req") return { title: "Arkada\u015fl\u0131k iste\u011fi", body: u + " sana arkada\u015fl\u0131k iste\u011fi g\u00f6nderdi." };
  if (n.kind === "friend_ok") return { title: "Yeni arkada\u015f", body: u + " arkada\u015fl\u0131k iste\u011fini kabul etti." };
  if (n.kind === "mention") return { title: "S\u0131n\u0131f sohbeti", body: u + " seni etiketledi: " + (n.extra || "") };
  if (n.kind === "class_add") return { title: "Yeni s\u0131n\u0131f", body: u + " seni " + (n.extra || "bir") + " s\u0131n\u0131f\u0131na ekledi." };
  if (n.kind === "follow_req") return { title: "Takip iste\u011fi", body: u + " seni takip etmek istiyor." };
  if (n.kind === "follow_ok") return { title: "Takip onayland\u0131", body: u + " takip iste\u011fini onaylad\u0131." };
  if (n.kind === "game_inv") return { title: "Kelime D\u00fcellosu", body: u + " seni d\u00fcelloya davet ediyor!" };
  if (n.kind === "test") return { title: "Enesler Akademi", body: "Bildirimler bu cihazda \u00e7al\u0131\u015f\u0131yor." };
  return { title: "Enesler Akademi", body: "Yeni bildirimin var." };
}

async function streak(admin: any) {
  const tr = new Date(Date.now() + 3 * 3600 * 1000);
  const day = tr.toISOString().slice(0, 10), h = tr.getUTCHours();
  if (h < 9 || h > 22) return { ok: true, skip: "hour" };
  const slot = h < 16 ? 1 : 2;
  const yd = new Date(tr.getTime() - 86400000).toISOString().slice(0, 10);
  const { data: subs } = await admin.from("push_subs").select("id,user_id,endpoint,p256dh,auth").limit(10000);
  const users = [...new Set((subs || []).map((s: any) => s.user_id))];
  if (!users.length) return { ok: true, sent: 0 };
  const st: Record<string, any> = {};
  for (let i = 0; i < users.length; i += 500) {
    const { data } = await admin.from("ea_streak").select("user_id,n,last_day").in("user_id", users.slice(i, i + 500));
    for (const r of data || []) st[r.user_id] = r;
  }
  const due = users.filter((u) => !(st[u] && st[u].last_day === day));
  let sent = 0, people = 0;
  for (let i = 0; i < due.length; i += 500) {
    const rows = due.slice(i, i + 500).map((u) => ({ user_id: u, day, slot }));
    const { data: fresh } = await admin.from("ea_remind").upsert(rows, { onConflict: "user_id,day,slot", ignoreDuplicates: true }).select("user_id");
    for (const f of fresh || []) {
      const r = st[f.user_id], n = r && r.last_day === yd ? r.n : 0;
      const title = slot === 1 ? "Serini unutma" : "G\u00fcn bitmeden serine bas";
      const body = n > 0 ? n + " g\u00fcnl\u00fck serin seni bekliyor. Bug\u00fcn de bas, +20 puan kazan." : "Bug\u00fcn seriye bas, +20 puan kazan.";
      const payload = JSON.stringify({ title, body, tag: "streak-" + day, url: "./#dashboard" });
      people++;
      for (const s of (subs || []).filter((x: any) => x.user_id === f.user_id)) {
        try {
          await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, payload, { TTL: 6 * 3600, urgency: "normal" });
          sent++;
        } catch (e: any) {
          const c = e?.statusCode;
          if (c === 400 || c === 403 || c === 404 || c === 410) await admin.from("push_subs").delete().eq("id", s.id);
        }
      }
    }
  }
  return { ok: true, slot, people, sent };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const clean = (v?: string) => (v || "").replace(/[^A-Za-z0-9_-]/g, "");
    const pub = clean(Deno.env.get("VAPID_PUBLIC_KEY")), priv = clean(Deno.env.get("VAPID_PRIVATE_KEY"));
    if (!pub || !priv) return json({ error: "VAPID keys missing" }, 500);
    webpush.setVapidDetails("mailto:noreply@enesler-akademi.app", pub, priv);
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const body = await req.json().catch(() => ({}));
    if (body.action === "streak") return json(await streak(admin));
    const jwt = (req.headers.get("Authorization") || "").replace(/^Bearer\s+/i, "");
    const { data: ud, error: ue } = await admin.auth.getUser(jwt);
    if (ue || !ud?.user) return json({ error: "unauthorized" }, 401);
    const me = ud.user.id;

    let list: any[] = [];
    if (body.action === "test") {
      list = [{ id: null, to_id: me, kind: "test" }];
    } else {
      const since = new Date(Date.now() - 10 * 60 * 1000).toISOString();
      const { data } = await admin.from("notifs").select("*").eq("from_id", me).eq("pushed", false).gte("created_at", since).limit(200);
      list = data || [];
    }
    let sent = 0;
    const nosub: string[] = [];
    for (const n of list) {
      let ok = 0;
      const { data: subs } = await admin.from("push_subs").select("*").eq("user_id", n.to_id);
      const t = text(n);
      const payload = JSON.stringify({ ...t, tag: n.kind === "poke" ? "poke-" + n.from_username : n.kind + "-" + (n.id ?? Date.now()), url: "./#" + (n.kind === "homework" ? "sosyal" : n.kind === "poke" ? "dashboard" : n.kind === "mention" || n.kind === "class_add" ? "sohbet" : "sosyal") });
      for (const s of subs || []) {
        try {
          await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, payload, { TTL: 3600, urgency: "high" });
          sent++; ok++;
        } catch (e: any) {
          const c = e?.statusCode;
          if (c === 400 || c === 403 || c === 404 || c === 410) await admin.from("push_subs").delete().eq("id", s.id);
        }
      }
      if (!ok && n.kind !== "test" && n.to_id) {
        const { data: pr } = await admin.from("profiles").select("username").eq("id", n.to_id).maybeSingle();
        if (pr?.username && !nosub.includes(pr.username)) nosub.push(pr.username);
      }
      if (n.id) await admin.from("notifs").update({ pushed: true }).eq("id", n.id);
    }
    return json({ ok: true, sent, nosub });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
