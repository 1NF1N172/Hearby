import http.server, os, signal, threading

APP = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        with open(os.path.join(APP, "index.html"), "rb") as f:
            page = f.read()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(page)

    def do_POST(self):
        # The custom header stops other websites from turning the app off.
        if self.path != "/stop" or self.headers.get("X-Listener") != "1":
            self.send_error(403)
            return
        self.send_response(200)
        self.end_headers()
        try:
            with open(os.path.join(APP, "keep.pid")) as f:
                os.kill(int(f.read()), signal.SIGTERM)
        except (OSError, ValueError):
            pass
        threading.Thread(target=self.server.shutdown).start()

    def log_message(self, *args):
        pass

http.server.ThreadingHTTPServer(("127.0.0.1", 8080), Handler).serve_forever()
