from datetime import date

from fastapi.testclient import TestClient

from app.main import create_app
from app.models import Adjustment, PricePoint, StockHistory
from app.provider import ProviderUnavailableError


class StubProvider:
    name = "stub"

    def history(self, symbol, code, start, end, adjustment):
        return StockHistory(
            symbol=symbol,
            name="贵州茅台",
            adjustment=adjustment,
            source=self.name,
            as_of=date(2025, 1, 2),
            prices=[
                PricePoint(
                    date=date(2025, 1, 2),
                    open=1500,
                    high=1520,
                    low=1490,
                    close=1510,
                    volume=12345,
                )
            ],
        )


def test_health_reports_provider():
    client = TestClient(create_app(StubProvider()))
    assert client.get("/health").json() == {"status": "ok", "provider": "stub"}


def test_history_normalizes_symbol_and_returns_prices():
    client = TestClient(create_app(StubProvider()))
    response = client.get("/v1/stocks/600519/history?start=20250101&end=20250103&adjust=qfq")

    assert response.status_code == 200
    payload = response.json()
    assert payload["symbol"] == "600519.SH"
    assert payload["name"] == "贵州茅台"
    assert payload["adjustment"] == "qfq"
    assert payload["prices"][0]["date"] == "2025-01-02"


def test_history_rejects_invalid_symbol_and_dates():
    client = TestClient(create_app(StubProvider()))
    assert client.get("/v1/stocks/abc/history").status_code == 422
    assert client.get("/v1/stocks/600519.SZ/history").status_code == 422
    assert client.get("/v1/stocks/600519/history?start=20250103&end=20250101").status_code == 422


def test_history_maps_provider_failure_to_bad_gateway():
    class FailedProvider(StubProvider):
        def history(self, symbol, code, start, end, adjustment):
            raise ProviderUnavailableError("temporary failure")

    response = TestClient(create_app(FailedProvider())).get("/v1/stocks/600519/history")
    assert response.status_code == 502
    assert response.json()["detail"] == "temporary failure"


def test_history_maps_empty_result_to_not_found():
    class EmptyProvider(StubProvider):
        def history(self, symbol, code, start, end, adjustment):
            raise LookupError("not found")

    response = TestClient(create_app(EmptyProvider())).get("/v1/stocks/000001/history")
    assert response.status_code == 404
