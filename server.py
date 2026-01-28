#!/usr/bin/env python3
# server.py - Serveur HTTP minimal pour image distroless Python
import http.server
import socketserver
import json
import os
import socket
from datetime import datetime

PORT = int(os.environ.get('PORT', 8080))

class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/health':
            self.send_response(200)
            self.send_header('Content-Type', 'text/plain')
            self.end_headers()
            self.wfile.write(b'OK\n')
            return

        if self.path == '/info':
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            import sys
            info = {
                'hostname': socket.gethostname(),
                'image': 'distroless',
                'language': 'python',
                'version': sys.version
            }
            self.wfile.write((json.dumps(info) + '\n').encode())
            return

        # Default handler
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.end_headers()
        hostname = socket.gethostname()
        response = f"Hello from {hostname} (Python distroless)!\nTime: {datetime.now().isoformat()}\n"
        self.wfile.write(response.encode())

    def log_message(self, format, *args):
        print(f"{self.address_string()} - {format % args}")

if __name__ == '__main__':
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        print(f"Server starting on :{PORT}...")
        httpd.serve_forever()
