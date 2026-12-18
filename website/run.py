from application import init_db, application
from wsgiref.simple_server import make_server
import os

if __name__ == "__main__":
    init_db()
    host = os.environ.get("HOST", "127.0.0.1")
    port = int(os.environ.get("PORT", "5000"))
    print(f"AHAM running at http://{host}:{port}")
    print("Demo admin: admin@sportsstore.local / Admin@123")
    print("Demo customer: customer@sportsstore.local / Customer@123")
    with make_server(host, port, application) as server:
        server.serve_forever()
