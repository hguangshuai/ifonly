from datetime import date
from enum import Enum

from pydantic import BaseModel, Field


class Adjustment(str, Enum):
    none = "none"
    qfq = "qfq"
    hfq = "hfq"


class PricePoint(BaseModel):
    date: date
    open: float
    high: float
    low: float
    close: float
    volume: float = Field(ge=0)


class StockHistory(BaseModel):
    symbol: str
    name: str
    currency: str = "CNY"
    adjustment: Adjustment
    source: str
    as_of: date
    prices: list[PricePoint]


class HealthResponse(BaseModel):
    status: str
    provider: str
