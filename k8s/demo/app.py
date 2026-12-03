import os
import socket
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import psycopg
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

NODE = os.environ.get("NODE_NAME", "unknown")
DSN = (
    f"host={os.environ['DB_HOST']} dbname={os.environ['DB_NAME']} "
    f"user={os.environ['DB_USER']} password={os.environ['DB_PASSWORD']} connect_timeout=5"
)

REQUESTS = Counter("demo_http_requests_total", "HTTP requests", ["path", "status"])
DB_SECONDS = Histogram("demo_db_query_seconds", "Postgres connect + query time")


def db(sql, args=()):
    with DB_SECONDS.time(), psycopg.connect(DSN, autocommit=True) as conn:
        cur = conn.execute(sql, args)
        return cur.fetchone() if cur.description else None


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/metrics":
            return self.reply(200, generate_latest(), CONTENT_TYPE_LATEST)
        if self.path == "/healthz":
            return self.reply(200, b"ok\n")
        if self.path != "/":
            return self.reply(404, b"not found\n")
        try:
            (visit,) = db("INSERT INTO visits (node) VALUES (%s) RETURNING id", (NODE,))
            self.reply(200, f"visit #{visit} served by {socket.gethostname()} on {NODE}\n".encode())
        except psycopg.Error as e:
            self.reply(500, f"database error: {e}\n".encode())

    def reply(self, status, body, content_type="text/plain"):
        path = self.path if self.path in ("/", "/metrics", "/healthz") else "other"
        REQUESTS.labels(path, str(status)).inc()
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    while True:
        try:
            db("CREATE TABLE IF NOT EXISTS visits (id bigserial PRIMARY KEY, node text, at timestamptz DEFAULT now())")
            break
        except psycopg.Error as e:
            print(f"waiting for database: {e}", flush=True)
            time.sleep(3)
    print(f"listening on :8080 ({NODE})", flush=True)
    ThreadingHTTPServer(("", 8080), Handler).serve_forever()
