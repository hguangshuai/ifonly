from datetime import date, datetime
from functools import lru_cache
from typing import Optional

from fastapi import Depends, FastAPI, HTTPException, Query, Response
from starlette.middleware.gzip import GZipMiddleware

from .models import Adjustment, HealthResponse, StockHistory
from .provider import AkShareProvider, MarketDataProvider, ProviderUnavailableError
from .symbols import normalize_a_share_symbol


@lru_cache(maxsize=1)
def default_provider() -> MarketDataProvider:
    return AkShareProvider()


def _parse_date(value: str, field_name: str) -> date:
    try:
        return datetime.strptime(value, "%Y%m%d").date()
    except ValueError as error:
        raise HTTPException(status_code=422, detail=f"{field_name} 必须使用 YYYYMMDD 格式") from error


def create_app(provider: Optional[MarketDataProvider] = None) -> FastAPI:
    app = FastAPI(
        title="IfOnly Market API",
        version="0.1.0",
        description="后悔药 App 的可替换 A 股历史行情代理。",
    )
    app.add_middleware(GZipMiddleware, minimum_size=1000)

    def get_provider() -> MarketDataProvider:
        return provider or default_provider()

    @app.get("/health", response_model=HealthResponse)
    def health(data_provider: MarketDataProvider = Depends(get_provider)) -> HealthResponse:
        return HealthResponse(status="ok", provider=data_provider.name)

    @app.get("/v1/stocks/{raw_symbol}/history", response_model=StockHistory)
    def stock_history(
        raw_symbol: str,
        response: Response,
        start: str = Query(default="19900101"),
        end: str = Query(default_factory=lambda: date.today().strftime("%Y%m%d")),
        adjustment: Adjustment = Query(default=Adjustment.qfq, alias="adjust"),
        data_provider: MarketDataProvider = Depends(get_provider),
    ) -> StockHistory:
        try:
            symbol, code = normalize_a_share_symbol(raw_symbol)
        except ValueError as error:
            raise HTTPException(status_code=422, detail=str(error)) from error

        start_date = _parse_date(start, "start")
        end_date = _parse_date(end, "end")
        if start_date > end_date:
            raise HTTPException(status_code=422, detail="start 不能晚于 end")

        try:
            history = data_provider.history(symbol, code, start_date, end_date, adjustment)
            response.headers["Cache-Control"] = "public, max-age=3600"
            return history
        except LookupError as error:
            raise HTTPException(status_code=404, detail=str(error)) from error
        except ProviderUnavailableError as error:
            raise HTTPException(status_code=502, detail=str(error)) from error

    return app


app = create_app()
