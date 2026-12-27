importScripts('js/bildirim.js');
// Hizli acilis: ana sayfa ve surumlu dosyalar cihazda saklanir, internet beklenmeden acilir.
var DEPO = 'ea-1', KOK = self.registration.scope, GUN = 864e5;
var no = function (t) { var m = /EA_BUILD='(\d{14})'/.exec(t); return m ? m[1] : ''; };
function kopya(t) { return new Response(t, { headers: { 'Content-Type': 'text/html; charset=utf-8' } }); }
function sayfaAl(enAz) {
  return fetch(KOK, { cache: 'no-cache' }).then(function (r) {
    if (!r.ok) return r;
    return r.text().then(function (t) {
      var v = no(t);
      if (!v || (enAz && v < enAz) || t.indexOf('</html>') < 0) return kopya(t);
      return caches.open(DEPO).then(function (c) { return Promise.all([c.put(KOK, kopya(t)), c.put(KOK + '__surum', new Response(v))]); }).then(function () { return kopya(t); }, function () { return kopya(t); });
    });
  });
}
// Acildiktan sonra arka planda yeni surum var mi bakilir; varsa bir sonraki acilisa hazirlanir
function tazele(c) {
  // acilisla ve ilk acilan sayfayla yarismasin diye beklenir
  return new Promise(function (r) { setTimeout(r, 12000); }).then(function () { return Promise.all([fetch(KOK + 'surum.txt?t=' + Date.now(), { cache: 'no-store' }).then(function (r) { return r.ok ? r.text() : ''; }), c.match(KOK + '__surum').then(function (r) { return r ? r.text() : ''; })]).then(function (x) {
    var y = x[0].trim(); if (/^\d{14}$/.test(y) && y > x[1]) return sayfaAl(y);
  }); }).catch(function () {});
}
function sakla(c, q, r, yol) {
  if (!r.ok || r.status !== 200 || r.type !== 'basic') return;
  var k = r.clone();
  return c.put(q, k).then(function () { return c.keys(); }).then(function (l) {
    return Promise.all(l.map(function (x) { var u = new URL(x.url); if (u.pathname === yol && x.url !== q.url) return c.delete(x); }));
  }).catch(function () {});
}
self.addEventListener('install', function (e) {
  self.skipWaiting();
  e.waitUntil(sayfaAl().then(function (r) { return r.text(); }).then(function (t) {
    var l = []; t.replace(/<link rel="preload"[^>]*href="([^"]+)"/g, function (_, u) { l.push(u); }); l.push('fonts/naskh-ar.woff2?v=1860cb62');
    var m = /fetch\('(ak\.html\?v=\w+)'\)/.exec(t); if (m) l.push(m[1]);
    return caches.open(DEPO).then(function (c) { return Promise.all(l.map(function (u) { return c.add(u).catch(function () {}); })); });
  }).catch(function () {}));
});
self.addEventListener('activate', function (e) {
  e.waitUntil(caches.keys().then(function (l) { return Promise.all(l.map(function (k) { if (/^ea-\d+$/.test(k) && k !== DEPO) return caches.delete(k); })); }).catch(function () {}).then(function () { return self.clients.claim(); }));
});
// Acik uygulama yeni surum gordugunde haber verir; indirme arkada yapilir
var inen = '';
self.addEventListener('message', function (e) {
  var v = e.data && e.data.eaYeni; if (!/^\d{14}$/.test(v || '') || inen === v) return;
  inen = v; e.waitUntil(sayfaAl(v).catch(function () { inen = ''; }));
});
self.addEventListener('fetch', function (e) {
  var q = e.request; if (q.method !== 'GET' || q.headers.has('range')) return;
  var u = new URL(q.url); if (u.origin !== self.location.origin || q.url.indexOf(KOK) !== 0) return;
  var yol = u.pathname, ad = q.url.slice(KOK.length).split(/[?#]/)[0];
  if (q.mode === 'navigate') {
    if (ad !== '' && ad !== 'index.html') return;
    if (u.searchParams.has('eav')) return e.respondWith(caches.open(DEPO).then(function (c) {
      // eski surumlerin guncelleme adresi: saklanan sayfa hemen acilir, yenisi arkadan iner
      return Promise.all([c.match(KOK), c.match(KOK + '__surum').then(function (r) { return r ? r.text() : ''; })]).then(function (x) {
        if (!x[0]) return sayfaAl();
        if (x[1] < u.searchParams.get('eav')) e.waitUntil(tazele(c));
        return x[0];
      });
    }).catch(function () { return fetch(q); }));
    return e.respondWith(caches.open(DEPO).then(function (c) {
      return c.match(KOK).then(function (r) { if (!r) return sayfaAl(); e.waitUntil(tazele(c)); return r; });
    }).catch(function () { return fetch(q); }));
  }
  var surumlu = /[?&]v=\w{6,}/.test(u.search);
  if (!surumlu && !(/^(kapak|fonts|cerceve|kuran|verse)\//.test(ad) || (ad.indexOf('/') < 0 && /\.(webp|jpg|png|svg)$/.test(ad)))) return;
  if (/^kilavuz\//.test(ad) || /\.(m4a|mp3|apk|pdf)$/.test(ad)) return;
  e.respondWith(caches.open(DEPO).then(function (c) {
    return c.match(q).then(function (r) {
      if (r) {
        if (!surumlu && Date.now() - Date.parse(r.headers.get('date') || 0) > GUN) e.waitUntil(fetch(q.url, { cache: 'no-cache' }).then(function (y) { return sakla(c, q, y, yol); }).catch(function () {}));
        return r;
      }
      return fetch(q).then(function (y) { e.waitUntil(Promise.resolve(sakla(c, q, y, yol))); return y; });
    });
  }).catch(function () { return fetch(q); }));
});
// Bildirim cihaza ulaştıysa mesaj "iletildi" sayılır; uygulamanın açık olması gerekmez (v45.sql: chat_got_push)
function iletildi() {
  return self.registration.pushManager.getSubscription().then(function (s) {
    if (s) return fetch('https://obmaexhbhkcvcndxbmzt.supabase.co/rest/v1/rpc/chat_got_push', { method: 'POST', headers: { apikey: 'sb_publishable_hJRczPfIonEXKeQbwNHj2w_4VdJmE4N', 'Content-Type': 'application/json' }, body: JSON.stringify({ ep: s.endpoint }) });
  }).catch(function () {});
}
self.addEventListener('push', function (e) {
  e.waitUntil(iletildi());
  var d = {};
  try { d = e.data ? e.data.json() : {}; } catch (x) { d = { body: e.data ? e.data.text() : '' }; }
  var seri = /^streak-/.test(d.tag || ''), c = eaCanli(d.title, d.body, d.tag);
  var show = function () { return self.registration.showNotification(c.t || 'Enesler Dil Akademisi', {
    body: c.b, tag: d.tag || undefined, renotify: true,
    icon: 'icon-192.png', badge: 'icon-192.png', vibrate: seri ? [90, 50, 90, 50, 220] : [140, 70, 140],
    actions: seri ? [{ action: 'seri', title: '\ud83d\udd25 Seriye bas' }] : [],
    data: { url: d.url || './' }
  }); };
  // Uygulama açık ve ekrandaysa sohbet mesajı içeride gösterilir (iPhone sessiz bildirime izin vermez)
  if (!/^chat-/.test(d.tag || '') || /iPhone|iPad|Macintosh/.test(self.navigator.userAgent)) return e.waitUntil(show());
  e.waitUntil(self.clients.matchAll({ type: 'window' }).then(function (w) { if (!w.some(function (x) { return x.visibilityState === 'visible'; })) return show(); }));
});
self.addEventListener('notificationclick', function (e) {
  e.notification.close();
  var url = new URL((e.notification.data && e.notification.data.url) || './', self.registration.scope).href;
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (cs) {
    for (var i = 0; i < cs.length; i++) { if (cs[i].url.indexOf(self.registration.scope) === 0 && 'focus' in cs[i]) { cs[i].navigate && cs[i].navigate(url).catch(function(){}); return cs[i].focus(); } }
    return self.clients.openWindow(url);
  }));
});
