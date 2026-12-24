"""GraphQL-over-HTTP draft c64a8063c9e33219c94b99893d98270e677d63b3."""
import http.client
import json
import socket
import subprocess
import sys
import time
from urllib.parse import urlencode

with socket.socket() as sock:
    sock.bind(("127.0.0.1", 0))
    port = sock.getsockname()[1]
proc = subprocess.Popen([sys.argv[1], str(port)])
try:
    for _ in range(100):
        if proc.poll() is not None:
            raise RuntimeError(f"server exited {proc.returncode}")
        try:
            socket.create_connection(("127.0.0.1", port), timeout=1).close()
            break
        except ConnectionRefusedError:
            time.sleep(.02)

    def send(status, body='{"query":"{ hello }"}', headers=None, get=None, path="/api/graphql"):
        conn = http.client.HTTPConnection("127.0.0.1", port, timeout=3)
        h = {"Content-Type": "application/json"} if get is None else {}
        h.update(headers or {})
        if get is not None:
            path += "?" + urlencode(get)
            body = None
        conn.request("GET" if get is not None else "POST", path, body, h,
                     encode_chunked=isinstance(body, list))
        response = conn.getresponse()
        data = response.read()
        conn.close()
        assert response.status == status, (status, response.status, data[:200])
        return response, data

    reply, data = send(200, headers={"Authorization":"Bearer demo"})
    assert json.loads(data) == {"data":{"hello":"Ada"}} and reply.getheader("X-Request-Id") == "example"
    send(401, headers={"Authorization":"denied"})
    send(400, "{")
    send(400, "[]")
    send(413, "a"*1025)
    send(413, [b"a"*1025])
    send(415, headers={"Content-Type":"text/plain"})
    send(406, headers={"Accept":"text/html"})
    send(404, path="/health")
    send(400, get={"query":"{ hello }"})
    preflight = {"Apollo-Require-Preflight":"1"}
    doc = "query A($x:ID){hello(id:$x)} mutation B { write }"
    reply, data = send(200, get={"query":doc,"operationName":"A","variables":'{"x":42}',"extensions":"{}"},headers=preflight)
    assert json.loads(data)["data"]["hello"] == "42"
    reply, _ = send(405,get={"query":doc,"operationName":"B"},headers=preflight)
    assert "POST" in reply.getheader("Allow")
    _, rejected = send(400, '{"query":"mutation { a: write b: write }"}')
    assert b"OPERATION_LIMIT_EXCEEDED" in rejected
    assert json.loads(send(200,'{"query":"{ count }"}')[1])["data"]["count"] == "0"
    for mime, invalid in [("application/json",200),("application/graphql-response+json",400)]:
        h = {"Accept":mime}
        send(invalid,'{"query":"{ missing }"}',h)
        reply, data = send(200,'{"query":"{ hello bad }"}',h)
        assert reply.getheader("Content-Type") == mime
        assert json.loads(data)["data"] == {"hello":"guest","bad":None} and b"private" not in data
    print("loopback matrix passed")
finally:
    proc.terminate()
    proc.wait(timeout=5)
