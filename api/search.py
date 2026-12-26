from typing import Any, Dict, List
from urllib.parse import urlparse

import httpx

from config import TAVILY_API_KEY

MAX_QUERY_LENGTH = 400
MAX_SNIPPET_LENGTH = 200


def search(text: str) -> List[Dict[str, Any]]:
    response = httpx.post(
        "https://api.tavily.com/search",
        headers={"Authorization": f"Bearer {TAVILY_API_KEY}"},
        json={
            "query": text[:MAX_QUERY_LENGTH],
            "search_depth": "basic",
            "max_results": 5,
        },
        timeout=10,
    )
    response.raise_for_status()
    return response.json()["results"]


def build_context(results: List[Dict[str, Any]]) -> str:
    if not results:
        return "No search results available."

    return "\n\n".join(
        f"[Source {i} | URL: {item['url']}]\n"
        f"Title: {item['title']}\n"
        f"Content: {item['content']}"
        for i, item in enumerate(results)
    )


def to_source(item: Dict[str, Any]) -> Dict[str, str]:
    snippet = " ".join(item["content"].split())
    if len(snippet) > MAX_SNIPPET_LENGTH:
        snippet = snippet[:MAX_SNIPPET_LENGTH].rstrip() + "…"

    return {
        "title": item["title"],
        "snippet": snippet,
        "displayLink": urlparse(item["url"]).netloc,
        "link": item["url"],
    }
