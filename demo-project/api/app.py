from fastapi import FastAPI

app = FastAPI(title="Demo API", version="1.0.0")

ITEMS = [
    {"id": 1, "name": "Widget"},
    {"id": 2, "name": "Gadget"},
]


@app.get("/health")
def health():
    return {"status": "ok", "service": "demo-api"}


@app.get("/api/items")
def list_items():
    return {"items": ITEMS}
