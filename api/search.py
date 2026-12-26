import logging
from typing import Any, Dict, List
from urllib.parse import urlparse

import httpx

from config import TAVILY_API_KEY
from errors import LimitExceededError, SearchUnavailableError

logger = logging.getLogger(__name__)

MAX_QUERY_LENGTH = 400
MAX_SNIPPET_LENGTH = 200


def search(text: str) -> List[Dict[str, Any]]:
    try:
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
    except httpx.HTTPStatusError as e:
        logger.warning("Search failed: %s", e)
        if e.response.status_code in (432, 433):
            raise LimitExceededError() from e
        raise SearchUnavailableError() from e
    except httpx.HTTPError as e:
        logger.warning("Search failed: %s", e)
        raise SearchUnavailableError() from e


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
