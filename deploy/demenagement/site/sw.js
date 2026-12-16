// Remplace le service worker de l'ancienne adresse de Campus+ : vide ses caches, se désinstalle,
// puis recharge les pages ouvertes, qui affichent alors l'avis de déménagement.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    for (const cle of await caches.keys()) await caches.delete(cle);
    await self.registration.unregister();
    for (const client of await self.clients.matchAll({ type: 'window' })) client.navigate(client.url);
  })());
});
