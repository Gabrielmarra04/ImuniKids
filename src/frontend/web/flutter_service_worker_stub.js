// Service worker desativado neste build.
//
// O Flutter registra este arquivo, mas ele NÃO intercepta requisições (sem
// cache) e se desregistra assim que ativa. Isso evita que uma versão antiga do
// app continue sendo servida após um novo build.
self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil(self.registration.unregister());
});
