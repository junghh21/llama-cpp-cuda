import os
from fastapi import FastAPI
from pydantic import BaseModel
from llama_cpp import Llama

MODEL_PATH = os.getenv("MODEL_PATH", "/app/models/active.gguf")
N_GPU_LAYERS = int(os.getenv("N_GPU_LAYERS", "-1"))
N_CTX = int(os.getenv("N_CTX", "4096"))

app = FastAPI(title="Llama CPP CUDA Server")
llm = Llama(model_path=MODEL_PATH, n_gpu_layers=N_GPU_LAYERS, n_ctx=N_CTX)

class GenRequest(BaseModel):
    prompt: str
    max_tokens: int = 256
    temperature: float = 0.7

@app.get("/health")
def health():
    return {"status": "ok", "model_path": MODEL_PATH, "n_gpu_layers": N_GPU_LAYERS}

@app.post("/generate")
def generate(req: GenRequest):
    out = llm(req.prompt, max_tokens=req.max_tokens, temperature=req.temperature)
    return {"model_path": MODEL_PATH, "text": out["choices"][0]["text"]}
