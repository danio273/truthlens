import logging

import barometer

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from errors import FactCheckError
from models import FactCheckRequest
from factchecker import fact_check

logger = logging.getLogger(__name__)

app = FastAPI(
    title="TruthLens API",
    description="API do automatycznej weryfikacji wiarygodności tekstów i wykrywania dezinformacji za pomocą modeli AI.",
    version="1.2.1",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["POST", "GET", "HEAD"],
    allow_headers=["Content-Type"],
)

@app.post(
    "/",
    summary="Analiza i weryfikacja tekstu",
    description="Przesyła tekst do analizy przez model AI w celu oceny wiarygodności, logiki oraz wykrycia ewentualnych manipulacji.",
    response_description="Szczegółowy raport w formacie JSON zawierający wyniki analizy czynnikowej.",
    responses={
        429: {"description": "Wyczerpany limit zapytań."},
        500: {"description": "Błąd wewnętrzny."},
        503: {"description": "Model AI lub wyszukiwarka są niedostępne."},
    },
    tags=["Analiza"]
)
def factcheck(req: FactCheckRequest):
    try:
        result = fact_check(req.query)
    except FactCheckError as e:
        logger.warning("Fact check failed: %s", e.code)
        raise HTTPException(status_code=e.status_code, detail=e.code)
    except Exception:
        logger.exception("Fact check failed")
        raise HTTPException(status_code=500, detail="internal_error")

    try:
        barometer.record(result)
    except Exception:
        logger.warning("Barometer update failed")
    return result


@app.get("/stats", summary="Zbiorcze wyniki pełnych analiz z ostatnich 7 dni")
def stats():
    try:
        return barometer.weekly()
    except Exception:
        raise HTTPException(status_code=503, detail="stats_unavailable") from None


@app.get(
    "/health",
    summary="Status API (GET)",
    description="Sprawdza, czy serwis działa poprawnie.",
    response_description="Informacja o statusie serwisu.",
    tags=["Status"]
)
@app.head(
    "/health",
    summary="Status API (HEAD)",
    description="Sprawdza nagłówki statusu serwisu.",
    response_description="Informacja o statusie serwisu.",
    tags=["Status"]
)
async def health():
    return {"status": "ok"}
