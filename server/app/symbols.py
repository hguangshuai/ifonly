import re


_SYMBOL_PATTERN = re.compile(r"^(?P<code>\d{6})(?:\.(?P<exchange>SH|SZ|BJ))?$", re.IGNORECASE)


def normalize_a_share_symbol(value: str) -> tuple[str, str]:
    """Return a normalized TS-style symbol and its six-digit code."""
    compact = value.strip().upper()
    match = _SYMBOL_PATTERN.fullmatch(compact)
    if not match:
        raise ValueError("股票代码必须是六位数字，例如 600519 或 000001.SZ")

    code = match.group("code")
    supplied_exchange = match.group("exchange")
    inferred_exchange = _infer_exchange(code)
    if supplied_exchange and supplied_exchange != inferred_exchange:
        raise ValueError(f"股票代码 {code} 应使用 .{inferred_exchange} 后缀")
    return f"{code}.{inferred_exchange}", code


def _infer_exchange(code: str) -> str:
    if code.startswith(("4", "8", "9")):
        return "BJ"
    if code.startswith(("5", "6", "7")):
        return "SH"
    return "SZ"
