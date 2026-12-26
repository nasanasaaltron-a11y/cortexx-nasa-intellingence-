"""Anonymous discovery of the official read-only Hugging Face preset.

Client only: no server, tokens, jobs, model inference or account changes.
"""
import asyncio
import json
from datetime import datetime, timezone
from pathlib import Path

from mcp import Client

ENDPOINT = "https://huggingface.co/mcp?bouquet=files&gradio=none"


async def check() -> None:
    async with Client(ENDPOINT, read_timeout_seconds=20) as client:
        catalog = await client.list_tools()
        if catalog.next_cursor:
            raise RuntimeError("Tool list is paginated; review required")
        result = {
            "checked_at": datetime.now(timezone.utc).isoformat(),
            "endpoint": ENDPOINT,
            "handshake": "passed",
            "credentials_supplied": False,
            "server_info": client.server_info.model_dump(mode="json") if client.server_info else None,
            "tools": [tool.model_dump(mode="json") for tool in catalog.tools],
        }
        output = Path(__file__).resolve().parents[1] / "validation-output"
        output.mkdir(exist_ok=True)
        (output / "huggingface-mcp-tools.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
        metadata = await client.call_tool("hf_fs", {"operations": [{"cmd": "stat", "args": ["hf://models/Qwen/Qwen3-8B"]}]})
        payload = metadata.structured_content
        if metadata.is_error or not payload or any(r["status"] != "success" for r in payload["results"]):
            raise RuntimeError("Read-only public model metadata check failed")
        (output / "huggingface-mcp-metadata.json").write_text(metadata.model_dump_json(indent=2), encoding="utf-8")
        print(json.dumps({"handshake": "passed", "server_info": result["server_info"],
                          "tools": [t.name for t in catalog.tools], "credentials_supplied": False,
                          "metadata_call": "hf_fs stat public model: passed"}))


if __name__ == "__main__":
    try:
        asyncio.run(asyncio.wait_for(check(), timeout=35))
    except Exception as exc:
        raise SystemExit(f"NOT CONNECTED: {type(exc).__name__}; no credentials supplied") from None
