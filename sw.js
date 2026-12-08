self.window = self;
try { importScripts('firebase-config.js'); } catch (e) {}
try {
  importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js', 'https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');
  if (self.FIREBASE_CONFIG && !String(self.FIREBASE_CONFIG.apiKey).startsWith('ISI')) {
    firebase.initializeApp(self.FIREBASE_CONFIG);
    firebase.messaging().onBackgroundMessage(p => {
      const d = p.data || {};
      return self.registration.showNotification(d.title || 'SISKOM', {
        body: d.body || '', tag: d.tag || 'siskom', renotify: true,
        icon: 'icon-192.png', badge: 'icon-192.png', vibrate: [200, 100, 200],
        requireInteraction: d.kind === 'call', data: { chatId: d.chatId || '' }
      });
    });
  }
} catch (e) {}
const C = 'siskom-v2';
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(clients.claim()));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  e.respondWith(fetch(e.request).then(r => { const c = r.clone(); caches.open(C).then(x => x.put(e.request, c)); return r; }).catch(() => caches.match(e.request)));
});
self.addEventListener('notificationclick', e => {
  e.notification.close();
  const chatId = (e.notification.data || {}).chatId || '';
  e.waitUntil(clients.matchAll({ type: 'window', includeUncontrolled: true }).then(list => {
    for (const c of list) { if ('focus' in c) { c.postMessage({ type: 'open-chat', chatId }); return c.focus(); } }
    return clients.openWindow('./index.html');
  }));
});
