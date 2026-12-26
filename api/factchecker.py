import json
import logging
from datetime import datetime
from typing import Dict, Any

import httpx
from google.genai.errors import APIError

from config import MODELS, client, generation_config
from errors import LimitExceededError, ModelUnavailableError
from search import build_context, search, to_source

logger = logging.getLogger(__name__)


def _generate(content: str) -> str:
    last_error: Exception | None = None

    for model in MODELS:
        try:
            response = client.models.generate_content(
                model=model,
                contents=[content],
                config=generation_config
            )
        except (APIError, httpx.TimeoutException) as e:
            if isinstance(e, APIError) and e.code != 429 and e.code < 500:
                raise
            logger.warning("%s failed: %s", model, e)
            last_error = e
            continue

        if response.text is None:
            raise ValueError("Empty response from model")
        return response.text

    if isinstance(last_error, APIError) and last_error.code == 429:
        raise LimitExceededError() from last_error
    raise ModelUnavailableError() from last_error


def fact_check(text: str) -> Dict[str, Any]:
    today = datetime.now().strftime("%B %d, %Y")

    search_results = search(text)

    content = (
        f"CURRENT DATE FOR ANALYSIS: {today}\n\n"
        f"CONTEXT FOR VERIFICATION:\n{build_context(search_results)}\n"
        f"--- END OF CONTEXT ---\n\n"
        f"TEXT TO ANALYZE:\n"
        f"{text}"
    )

    result = json.loads(_generate(content))

    if not result["processable"]:
        result.pop("summary", None)
        return result

    result.pop("reason", None)

    source_reliability = result["factors"]["source_reliability"]
    sources = [
        to_source(search_results[i])
        for i in dict.fromkeys(source_reliability.pop("source_links"))
        if 0 <= i < len(search_results)
    ]
    if sources:
        source_reliability["sources"] = sources[:3]

    return result
