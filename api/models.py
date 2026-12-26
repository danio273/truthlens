from pydantic import BaseModel, Field

class FactCheckRequest(BaseModel):
    query: str = Field(
        ...,
        description="Tekst przeznaczony do weryfikacji i analizy wiarygodności.",
        examples=["Bitwa pod Grunwaldem odbyła się w 1410 roku."]
    )