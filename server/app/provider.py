from datetime import date
from typing import Protocol

from .models import Adjustment, PricePoint, StockHistory


class MarketDataProvider(Protocol):
    name: str

    def history(
        self,
        symbol: str,
        code: str,
        start: date,
        end: date,
        adjustment: Adjustment,
    ) -> StockHistory:
        ...


class ProviderUnavailableError(RuntimeError):
    pass


class AkShareProvider:
    name = "akshare"

    def __init__(self) -> None:
        try:
            import akshare as ak
        except ImportError as error:
            raise ProviderUnavailableError(
                "AKShare 未安装，请执行 python -m pip install -r server/requirements.txt"
            ) from error
        self._ak = ak

    def history(
        self,
        symbol: str,
        code: str,
        start: date,
        end: date,
        adjustment: Adjustment,
    ) -> StockHistory:
        frame = None
        source = ""
        failures: list[str] = []

        exchange = symbol.rsplit(".", maxsplit=1)[-1].lower()
        try:
            frame = self._ak.stock_zh_a_daily(
                symbol=f"{exchange}{code}",
                start_date=start.strftime("%Y%m%d"),
                end_date=end.strftime("%Y%m%d"),
                adjust="" if adjustment is Adjustment.none else adjustment.value,
            )
            source = "akshare/sina"
        except Exception as error:
            failures.append(f"新浪：{error}")

        if frame is None or frame.empty:
            try:
                frame = self._ak.stock_zh_a_hist(
                    symbol=code,
                    period="daily",
                    start_date=start.strftime("%Y%m%d"),
                    end_date=end.strftime("%Y%m%d"),
                    adjust="" if adjustment is Adjustment.none else adjustment.value,
                )
                source = "akshare/eastmoney"
            except Exception as error:
                failures.append(f"东方财富：{error}")

        if frame is None or frame.empty:
            if failures:
                raise ProviderUnavailableError("上游行情请求失败；" + "；".join(failures))
            raise LookupError(f"没有找到 {symbol} 在指定日期内的行情")

        try:
            english_columns = "date" in frame.columns
            columns = {
                "date": "date" if english_columns else "日期",
                "open": "open" if english_columns else "开盘",
                "high": "high" if english_columns else "最高",
                "low": "low" if english_columns else "最低",
                "close": "close" if english_columns else "收盘",
                "volume": "volume" if english_columns else "成交量",
            }
            prices: list[PricePoint] = []
            for _, row in frame.iterrows():
                prices.append(
                    PricePoint(
                        date=row[columns["date"]],
                        open=float(row[columns["open"]]),
                        high=float(row[columns["high"]]),
                        low=float(row[columns["low"]]),
                        close=float(row[columns["close"]]),
                        volume=max(0, float(row[columns["volume"]])),
                    )
                )
        except (KeyError, TypeError, ValueError) as error:
            raise ProviderUnavailableError("上游行情字段发生变化，暂时无法解析") from error

        prices.sort(key=lambda point: point.date)
        return StockHistory(
            symbol=symbol,
            name=self._stock_name(code, fallback=symbol),
            adjustment=adjustment,
            source=source,
            as_of=prices[-1].date,
            prices=prices,
        )

    def _stock_name(self, code: str, fallback: str) -> str:
        try:
            frame = self._ak.stock_profile_cninfo(symbol=code)
            if not frame.empty and "A股简称" in frame.columns:
                return str(frame.iloc[0]["A股简称"] or fallback)
        except Exception:
            pass
        try:
            frame = self._ak.stock_individual_info_em(symbol=code)
            values = dict(zip(frame["item"], frame["value"]))
            return str(values.get("股票简称") or fallback)
        except Exception:
            return fallback
