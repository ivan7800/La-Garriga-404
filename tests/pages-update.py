"""Local Chromium fixture. Simulates two deployments without a Godot download."""
import json, shutil, subprocess, sys, tempfile, threading
from functools import partial
from pathlib import Path
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
    path = Path(tmp) / 'La-Garriga-404'
    game = path / 'premium'
    game.mkdir(parents=True)
    shutil.copytree(root/'pwa', path/'pwa')
    shutil.copy(root/'manifest.webmanifest', path)
    def stage(tag):
        shutil.copy(root/'sw.js', path)
        shutil.copy(root/'premium-godot/portal.html', path/'index.html')
        (game/'index.html').write_text('<html><head></head><body>'+tag+'</body></html>')
        for ext in ['js','pck','wasm']:
            (game/('index.'+ext)).write_text(tag)
        subprocess.run([sys.executable, root/'packaging/stamp_pages.py', path], check=True)
        return json.loads((path/'version.json').read_text())['build']
    stage('legacy')
    (path/'sw.js').write_text("""
    self.oninstall=e=>e.waitUntil(caches.open('la-garriga-404-pwa-v1').then(c=>c.addAll(['./','./premium/'])));
    self.onactivate=e=>e.waitUntil(self.clients.claim());
    self.onfetch=e=>e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request)));
    """)
    server = ThreadingHTTPServer(('127.0.0.1',0),partial(Quiet,directory=tmp))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    url = f'http://127.0.0.1:{server.server_port}/La-Garriga-404/'
    browser = pw.chromium.launch(executable_path=shutil.which('google-chrome') or shutil.which('chromium'))
    page = browser.new_page()
    page.goto(url)
    page.wait_for_function('!!navigator.serviceWorker.controller',timeout=8000)
    page.evaluate("""async()=>{await caches.open('another-app'); localStorage.setItem('save','chapter 12');
      await new Promise((ok,fail)=>{const r=indexedDB.open('save-test');r.onupgradeneeded=()=>r.result.createObjectStore('profiles').put(12,'slot');r.onsuccess=()=>{r.result.close();ok()};r.onerror=fail})}""")
    def update():
        return page.evaluate("""async()=>{const r=await navigator.serviceWorker.ready;await r.update();
         const w=r.installing || r.waiting;if(!w)return 'same';
         return await new Promise(ok=>{w.onstatechange=()=>{if(['activated','redundant'].includes(w.state))ok(w.state)}})}""")
    build = stage('fresh')
    page.goto(url+'premium/')
    assert update()=='activated'
    assert page.inner_text('body')=='legacy'
    page.reload()
    assert page.inner_text('body')=='fresh'
    names=page.evaluate('caches.keys()')
    assert 'another-app' in names and 'la-garriga-404-pwa-v1' not in names and 'la-garriga-404-pwa-'+build in names
    stage('broken')
    (game/'index.pck').write_text('stale')
    assert update()=='redundant'
    page.context.set_offline(True)
    page.reload()
    assert page.inner_text('body')=='fresh'
    assert page.evaluate("fetch('index.pck').then(r=>r.text())")=='fresh'
    assert page.evaluate("localStorage.getItem('save')")=='chapter 12'
    assert page.evaluate("""new Promise(ok=>{const r=indexedDB.open('save-test');r.onsuccess=()=>{const q=r.result.transaction('profiles').objectStore('profiles').get('slot');q.onsuccess=()=>ok(q.result)}})""")==12
    print('PASS migration, uninterrupted session, rollback, offline, storage isolation')
    browser.close()
    server.shutdown()
