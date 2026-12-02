#!/usr/bin/env python3
"""Local Classroom Vision JSON receiver.

Run on the Mac that is connected to the same Wi-Fi as the iPhone.
Only accepts the four expected JSON filenames and writes them to ./exports.
"""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote
import json
import os

HOST = "0.0.0.0"
PORT = 8765
EXPORT_DIR = Path(__file__).resolve().parent / "exports"
ALLOWED = {
    "frames_manifest.json",
    "qr_scan_report.json",
    "graded_results.json",
    "scan_diagnostics.json",
}
MAX_BYTES = 50 * 1024 * 1024


class Handler(BaseHTTPRequestHandler):
    def _reply(self, status, payload):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path.rstrip("/") == "/health":
            self._reply(200, {"status": "ok", "receiver": "Classroom Vision", "port": PORT})
        else:
            self._reply(404, {"error": "Not found"})

    def do_POST(self):
        prefix = "/upload/"
        if not self.path.startswith(prefix):
            return self._reply(404, {"error": "Use /upload/<filename>"})

        filename = unquote(self.path[len(prefix):]).split("?")[0]
        if filename not in ALLOWED or "/" in filename or "\\" in filename:
            return self._reply(400, {"error": "Filename is not allowed"})

        try:
            size = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self._reply(411, {"error": "Content-Length is required"})
        if size <= 0 or size > MAX_BYTES:
            return self._reply(413, {"error": "File must be between 1 byte and 50 MB"})

        raw = self.rfile.read(size)
        if len(raw) != size:
            return self._reply(400, {"error": "Incomplete upload"})
        try:
            parsed = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            return self._reply(400, {"error": "Invalid JSON"})

        EXPORT_DIR.mkdir(parents=True, exist_ok=True)
        destination = EXPORT_DIR / filename
        # Pretty-print valid JSON to make files easy to inspect in VS Code.
        destination.write_text(json.dumps(parsed, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Saved {filename} ({size:,} bytes) -> {destination}")
        self._reply(200, {"saved": True, "filename": filename, "path": str(destination)})

    def log_message(self, fmt, *args):
        print(f"[{self.log_date_time_string()}] {self.address_string()} {fmt % args}")


if __name__ == "__main__":
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    print("Classroom Vision JSON receiver")
    print(f"Saving files to: {EXPORT_DIR}")
    print(f"Listening on http://{HOST}:{PORT}")
    print("Keep this terminal open while exporting from the iPhone.")
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
