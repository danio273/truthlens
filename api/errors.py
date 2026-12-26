class FactCheckError(Exception):
    def __init__(self, status_code: int, code: str):
        super().__init__(code)
        self.status_code = status_code
        self.code = code


class LimitExceededError(FactCheckError):
    def __init__(self):
        super().__init__(429, "limit_exceeded")


class ModelUnavailableError(FactCheckError):
    def __init__(self):
        super().__init__(503, "model_unavailable")


class SearchUnavailableError(FactCheckError):
    def __init__(self):
        super().__init__(503, "search_unavailable")
