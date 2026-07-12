from fastapi import FastAPI

app = FastAPI(title="Template API", version="1.0.0")

ITEMS = [
    {"id": 1, "name": "Widget"},
    {"id": 2, "name": "Gadget"},
]


@app.get("/health")
def health():
    return {"status": "ok", "service": "template-api"}


@app.get("/api/items")
def list_items():
    return {"items": ITEMS}
