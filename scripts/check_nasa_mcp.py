"""Verify the official NASA POWER MCP endpoint; this is a client, not a server.

No credentials, model calls, custom tools, observation retrieval or remote mutations.
Writes the observed public tool catalog to ignored validation-output/.
"""
import asyncio
import json
from datetime import datetime, timezone
from pathlib import Path

from mcp import Client

ENDPOINT = "https://power.larc.nasa.gov/mcp/"


async def check() -> None:
    async with Client(ENDPOINT, read_timeout_seconds=20) as client:
        catalog = await client.list_tools()
        if catalog.next_cursor:
            raise RuntimeError("Tool list paginated; review before enabling any integration")
        result = {
            "checked_at": datetime.now(timezone.utc).isoformat(),
            "endpoint": ENDPOINT,
            "handshake": "passed",
            "server_info": client.server_info.model_dump(mode="json") if client.server_info else None,
            "tools": [tool.model_dump(mode="json") for tool in catalog.tools],
        }
        output = Path(__file__).resolve().parents[1] / "validation-output"
        output.mkdir(exist_ok=True)
        (output / "nasa-mcp-tools.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
        metadata = await client.call_tool("get_parameter", {"parameter": "T2M", "detail": "compact"})
        if metadata.is_error:
            raise RuntimeError("Official metadata tool returned an error")
        (output / "nasa-mcp-metadata.json").write_text(metadata.model_dump_json(indent=2), encoding="utf-8")
        print(json.dumps({"handshake": "passed", "server_info": result["server_info"],
                          "tools": [t.name for t in catalog.tools],
                          "metadata_call": "get_parameter(T2M): passed"}))


if __name__ == "__main__":
    try:
        asyncio.run(asyncio.wait_for(check(), timeout=35))
    except Exception as exc:
        raise SystemExit(f"NOT CONNECTED: {type(exc).__name__}; no credentials supplied") from None
