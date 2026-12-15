#!/usr/bin/env python3
# Mock minimal d'API OpenAI-compatible pour tester vibe-config avec le VRAI Vibe CLI
# en CI, sans cle API. Chaque requete POST est logguee (JSON) dans MOCK_LOG.
# Reponse fixe : content="ok", usage minimal.
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("MOCK_PORT", "8791"))
LOG = os.environ.get("MOCK_LOG", "/tmp/mock-llm.log")


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(n) or b"{}")
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(json.dumps(body, ensure_ascii=False) + "\n")
        model = body.get("model", "mock")
        if body.get("stream"):
            # Vibe CLI stream par defaut : repondre en SSE (chat.completion.chunk)
            chunk = {
                "id": "chatcmpl-mock",
                "object": "chat.completion.chunk",
                "created": 0,
                "model": model,
                "choices": [{"index": 0, "delta": {"role": "assistant", "content": "ok"}, "finish_reason": None}],
            }
            last = {
                "id": "chatcmpl-mock",
                "object": "chat.completion.chunk",
                "created": 0,
                "model": model,
                "choices": [{"index": 0, "delta": {}, "finish_reason": "stop"}],
                "usage": {"prompt_tokens": 1, "completion_tokens": 1, "total_tokens": 2},
            }
            data = ("data: " + json.dumps(chunk) + "\n\n"
                    + "data: " + json.dumps(last) + "\n\n"
                    + "data: [DONE]\n\n").encode("utf-8")
            ctype = "text/event-stream"
        else:
            resp = {
                "id": "chatcmpl-mock",
                "object": "chat.completion",
                "created": 0,
                "model": model,
                "choices": [{
                    "index": 0,
                    "message": {"role": "assistant", "content": "ok"},
                    "finish_reason": "stop",
                }],
                "usage": {"prompt_tokens": 1, "completion_tokens": 1, "total_tokens": 2},
            }
            data = json.dumps(resp).encode("utf-8")
            ctype = "application/json"
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
