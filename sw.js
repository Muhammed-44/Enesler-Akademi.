self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (e) { e.waitUntil(self.clients.claim()); });
self.addEventListener('push', function (e) {
  var d = {};
  try { d = e.data ? e.data.json() : {}; } catch (x) { d = { body: e.data ? e.data.text() : '' }; }
  var show = function () { return self.registration.showNotification(d.title || 'Enesler Dil Akademisi', {
    body: d.body || '', tag: d.tag || undefined, renotify: true,
    icon: 'icon-192.png', badge: 'icon-192.png', vibrate: [140, 70, 140],
    data: { url: d.url || './' }
  }); };
  // Uygulama açık ve ekrandaysa sohbet mesajı içeride gösterilir (iPhone sessiz bildirime izin vermez)
  if (!/^chat-/.test(d.tag || '') || /iPhone|iPad|Macintosh/.test(self.navigator.userAgent)) return e.waitUntil(show());
  e.waitUntil(self.clients.matchAll({ type: 'window' }).then(function (c) { if (!c.some(function (x) { return x.visibilityState === 'visible'; })) return show(); }));
});
self.addEventListener('notificationclick', function (e) {
  e.notification.close();
  var url = new URL((e.notification.data && e.notification.data.url) || './', self.registration.scope).href;
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (cs) {
    for (var i = 0; i < cs.length; i++) { if (cs[i].url.indexOf(self.registration.scope) === 0 && 'focus' in cs[i]) { cs[i].navigate && cs[i].navigate(url).catch(function(){}); return cs[i].focus(); } }
    return self.clients.openWindow(url);
  }));
});
