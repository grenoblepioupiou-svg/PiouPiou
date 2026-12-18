const CACHE='pioupiou-v125';
const FILES=['./','index.html','logo.png','logo-w.png','neon-love.png','love-card.png','heart.png','heart-off.png','skin0.png','skin1.png','skin0b.png','skin1b.png','skin0c.png','skin1c.png','skin2.png','skin2b.png','skin3.png','skin3b.png','ange.png','tender-bite.png','music.mp3','yum.mp3','bonk.mp3','oups.mp3','youpi.mp3','tricky.mp3','ic-de.png','ic-cadeau.png','ic-cadeau-w.png','star-on.png','star-off.png','ic-piou.png','ic-stars.png','ic-cube2.png','ic-cube.png','ic-cube-w.png','ic-cartes-k.png','ic-cartes-w.png','cheesy-bun.png','ic-surf.png','ic-cartes.png','ic-cartes-r.png','ic-burger.png','wings.png','bun-up.png','bun-open.png','plat-n.png','plat-m.png','plat-b.png','sauce-rouge.png','sauce-verte.png','manifest.webmanifest','icon-192.png','icon-512.png','apple-touch-icon.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==CACHE).map(k=>caches.delete(k)))));self.clients.claim()});
const save=(req,res)=>{if(res.ok&&(res.type==='basic'||res.type==='cors')){const cp=res.clone();caches.open(CACHE).then(c=>c.put(req,cp))}return res};
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET'||r.headers.has('range')||new URL(r.url).origin!==self.location.origin)return;
  // page: network first (always the latest version), cache when offline
  if(r.mode==='navigate'||r.url.endsWith('.html')){
    e.respondWith(fetch(r,{cache:'no-store'}).then(res=>save(r,res)).catch(()=>caches.match(r).then(c=>c||caches.match('index.html'))));return}
  e.respondWith(caches.match(r).then(c=>c||fetch(r).then(res=>save(r,res))));
});
