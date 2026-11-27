#!/usr/bin/env python3
"""Tiny web viewer for the booted iOS Simulator (macOS only). Serves on 127.0.0.1:8765.
Shows the iPhone screen in a browser (refreshed ~3x/s) and can open URLs inside it."""
import subprocess, os, tempfile, urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PAGE = b"""<!doctype html><meta charset=utf-8><title>iPhone - Hackintosh Auto</title>
<style>body{margin:0;background:#111;color:#eee;font:15px system-ui;display:flex;flex-direction:column;align-items:center;gap:12px;padding:16px}
#f{border:10px solid #000;border-radius:44px;max-height:80vh;box-shadow:0 0 0 2px #444}
form{display:flex;gap:6px}input{width:260px;padding:8px;border-radius:8px;border:0}button{padding:8px 14px;border-radius:8px;border:0}</style>
<img id=f alt="iPhone"><form onsubmit="o();return false"><input id=u placeholder="https://..."><button>Open in iPhone</button></form>
<small>View-only screen. Interact in the Simulator window on the Mac.</small>
<script>const f=document.getElementById('f');let b=false;
function t(){if(b)return;b=true;const n=new Image();n.onload=()=>{f.src=n.src;b=false};n.onerror=()=>{b=false};n.src='/shot.jpg?'+Date.now()}
setInterval(t,350);
function o(){let u=document.getElementById('u').value;if(u&&!/^https?:/.test(u))u='https://'+u;fetch('/open?u='+encodeURIComponent(u))}</script>"""

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def send(self, code, ctype, body):
        self.send_response(code); self.send_header("Content-Type", ctype)
        self.send_header("Cache-Control", "no-store"); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        p = urllib.parse.urlparse(self.path)
        if p.path == "/":
            return self.send(200, "text/html", PAGE)
        if p.path == "/shot.jpg":
            f = os.path.join(tempfile.gettempdir(), "ah_shot.jpg")
            r = subprocess.run(["xcrun", "simctl", "io", "booted", "screenshot", "--type=jpeg", f], capture_output=True)
            if r.returncode == 0 and os.path.exists(f):
                return self.send(200, "image/jpeg", open(f, "rb").read())
            return self.send(503, "text/plain", b"no booted simulator")
        if p.path == "/open":
            u = urllib.parse.parse_qs(p.query).get("u", [""])[0]
            if u.startswith(("http://", "https://")):
                subprocess.run(["xcrun", "simctl", "openurl", "booted", u])
            return self.send(200, "text/plain", b"ok")
        self.send(404, "text/plain", b"")

if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 8765), H).serve_forever()
