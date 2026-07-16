import pytest

from app.symbols import normalize_a_share_symbol


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        ("600519", ("600519.SH", "600519")),
        ("000001.sz", ("000001.SZ", "000001")),
        ("830799", ("830799.BJ", "830799")),
    ],
)
def test_normalize_a_share_symbol(raw, expected):
    assert normalize_a_share_symbol(raw) == expected


@pytest.mark.parametrize("raw", ["", "123", "ABCDEF", "600519.SZ"])
def test_reject_invalid_symbol(raw):
    with pytest.raises(ValueError):
        normalize_a_share_symbol(raw)
