import os
from dotenv import load_dotenv
import google.genai as genai
from google.genai.types import GenerateContentConfig, HttpOptions

from prompts.system_prompt import SYSTEM_PROMPT
from prompts.response_schema import RESPONSE_SCHEMA

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
TAVILY_API_KEY = os.getenv("TAVILY_API_KEY")

if not (GEMINI_API_KEY and TAVILY_API_KEY):
    raise RuntimeError("Keys are missing")

MODELS = ["gemini-helium", "gemini-3.5-flash-lite", "gemini-3.1-flash-lite"]

client = genai.Client(
    api_key=GEMINI_API_KEY,
    http_options=HttpOptions(timeout=45_000),
)

generation_config = GenerateContentConfig(
    system_instruction=SYSTEM_PROMPT,
    response_mime_type="application/json",
    response_schema=RESPONSE_SCHEMA
)
