#!/usr/bin/env python3
"""Run as root INSIDE the test VM: an HTTPS server that answers every GET with the login the request arrived with.

toll puts a box's key into the box's HTTPS requests for a site, in the place of any login the container sends. This
stands in for such a site (internal.test): what it answers is the key that the toll of the asking box put in, so the
test tells one box's key from the other's.

Usage: key-server.py CERTIFICATE KEY
"""
import http.server
import ssl
import sys


class Login(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = self.headers.get("Authorization", "").encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format, *args):
        pass


server = http.server.HTTPServer(("", 443), Login)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(sys.argv[1], sys.argv[2])
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()
