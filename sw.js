importScripts('js/bildirim.js');
self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (e) { e.waitUntil(self.clients.claim()); });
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
