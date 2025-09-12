#!/usr/bin/env python3
"""
Simple HTTP proxy server to make DfinyFelps accessible from mobile devices
Run this script to access your local dfx development server from your phone
"""

import http.server
import socketserver
import urllib.request
import urllib.parse
from urllib.error import URLError
import json

PORT = 8080
DFX_URL = "http://127.0.0.1:4943"

class ProxyHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path.startswith('/candid') or '?canisterId=' in self.path:
            # Proxy Candid interface requests
            try:
                proxy_url = DFX_URL + self.path
                with urllib.request.urlopen(proxy_url) as response:
                    content = response.read()
                    self.send_response(200)
                    self.send_header('Content-type', response.headers.get('content-type', 'text/html'))
                    self.send_header('Access-Control-Allow-Origin', '*')
                    self.end_headers()
                    self.wfile.write(content)
            except URLError as e:
                self.send_error(500, f"Proxy error: {str(e)}")
        else:
            # Serve mobile-friendly interface
            self.serve_mobile_interface()
    
    def do_POST(self):
        # Proxy POST requests to dfx
        try:
            content_length = int(self.headers.get('Content-Length', 0))
            post_data = self.rfile.read(content_length)
            
            proxy_url = DFX_URL + self.path
            req = urllib.request.Request(proxy_url, data=post_data, method='POST')
            
            # Copy headers
            for header, value in self.headers.items():
                if header.lower() not in ['host', 'connection']:
                    req.add_header(header, value)
            
            with urllib.request.urlopen(req) as response:
                content = response.read()
                self.send_response(200)
                self.send_header('Content-type', response.headers.get('content-type', 'application/json'))
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                self.wfile.write(content)
        except URLError as e:
            self.send_error(500, f"Proxy error: {str(e)}")
    
    def serve_mobile_interface(self):
        # Simple mobile interface for DfinyFelps
        html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>DfinyFelps Mobile - Gang System Demo</title>
            <style>
                body { font-family: Arial; padding: 20px; background: #1a1a2e; color: white; }
                .container { max-width: 400px; margin: 0 auto; }
                button { 
                    width: 100%; padding: 15px; margin: 10px 0; 
                    font-size: 16px; border: none; border-radius: 8px;
                    background: #16213e; color: white; cursor: pointer;
                }
                button:hover { background: #0f4c75; }
                .result { 
                    background: #0f3460; padding: 15px; margin: 10px 0; 
                    border-radius: 8px; font-family: monospace; font-size: 14px;
                    max-height: 300px; overflow-y: auto;
                }
                .gang-card {
                    background: #16213e; padding: 15px; margin: 10px 0;
                    border-radius: 8px; border-left: 4px solid #e94560;
                }
                h1 { text-align: center; color: #e94560; }
                h2 { color: #0f4c75; margin-bottom: 15px; }
                .status { text-align: center; color: #00ff88; font-weight: bold; }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>🎮 DfinyFelps Mobile</h1>
                <div class="status">Gang System Active! 🏆</div>
                
                <h2>🎯 Quick Actions</h2>
                <button onclick="greetUser()">👋 Greet Player</button>
                <button onclick="joinGame()">🎮 Join Game</button>
                <button onclick="createPet()">🐾 Create Pet</button>
                
                <h2>👥 Gang System</h2>
                <button onclick="createGang()">⚔️ Create Gang</button>
                <button onclick="getAllGangs()">📋 View All Gangs</button>
                <button onclick="challengeGang()">⚔️ Gang Battle</button>
                <button onclick="getGameStats()">📊 Game Stats</button>
                
                <h2>🔗 Developer Links</h2>
                <button onclick="openCandid()">🛠️ Candid Interface</button>
                
                <div id="result" class="result" style="display: none;"></div>
            </div>
            
            <script>
                const CANISTER_ID = 'uxrrr-q7777-77774-qaaaq-cai';
                
                function showResult(data) {
                    const result = document.getElementById('result');
                    result.style.display = 'block';
                    result.innerHTML = '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
                }
                
                async function callCanister(method, args = []) {
                    try {
                        const response = await fetch('/call', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ method, args, canister: CANISTER_ID })
                        });
                        const data = await response.json();
                        showResult(data);
                    } catch (error) {
                        showResult({ error: error.message });
                    }
                }
                
                function greetUser() {
                    callCanister('greet', ['Mobile Player']);
                }
                
                function joinGame() {
                    callCanister('joinGame');
                }
                
                function createPet() {
                    const names = ['Blaze', 'Aqua', 'Rocky', 'Zephyr'];
                    const types = ['Fire', 'Water', 'Earth', 'Air'];
                    const randomName = names[Math.floor(Math.random() * names.length)];
                    const randomType = types[Math.floor(Math.random() * types.length)];
                    callCanister('createPet', [randomName, { [randomType]: null }]);
                }
                
                function createGang() {
                    const gangNames = ['Fire Dragons', 'Water Guardians', 'Earth Titans', 'Air Dancers'];
                    const formations = ['Offensive', 'Defensive', 'Balanced', 'Swift'];
                    const randomName = gangNames[Math.floor(Math.random() * gangNames.length)];
                    const randomFormation = formations[Math.floor(Math.random() * formations.length)];
                    const petIds = [1, 2, 3]; // Mock pet IDs
                    
                    callCanister('createGang', [
                        randomName,
                        'A powerful gang of pets',
                        petIds,
                        { [randomFormation]: null }
                    ]);
                }
                
                function getAllGangs() {
                    callCanister('getAllGangs');
                }
                
                function challengeGang() {
                    callCanister('challengeGang', [1, 2]);
                }
                
                function getGameStats() {
                    callCanister('getGameStatsWithGangs');
                }
                
                function openCandid() {
                    const candidUrl = `http://192.168.1.75:4943/?canisterId=u6s2n-gx777-77774-qaaba-cai&id=${CANISTER_ID}`;
                    window.open(candidUrl, '_blank');
                }
            </script>
        </body>
        </html>
        """
        
        self.send_response(200)
        self.send_header('Content-type', 'text/html')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(html.encode('utf-8'))

if __name__ == "__main__":
    with socketserver.TCPServer(("0.0.0.0", PORT), ProxyHTTPRequestHandler) as httpd:
        print(f"🚀 DfinyFelps Mobile Proxy Server running at:")
        print(f"📱 Mobile URL: http://192.168.1.75:{PORT}")
        print(f"💻 Local URL: http://127.0.0.1:{PORT}")
        print(f"🔗 Candid Interface: http://192.168.1.75:4943/?canisterId=u6s2n-gx777-77774-qaaba-cai&id=uxrrr-q7777-77774-qaaaq-cai")
        print("Press Ctrl+C to stop")
        httpd.serve_forever()