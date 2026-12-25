"""Writes an amount of money in Thai words."""

import re
from decimal import Decimal

_DIGITS = ["", "หนึ่ง", "สอง", "สาม", "สี่", "ห้า", "หก", "เจ็ด", "แปด", "เก้า"]
_PLACES = ["", "สิบ", "ร้อย", "พัน", "หมื่น", "แสน"]
_AMOUNT = re.compile(r"([+-]?)([0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)(?:\.([0-9]+))?")


def bahttext(amount: "int | str | Decimal | float") -> str:
    """bahttext("121.50") is หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์. Rounds half up to the satang."""
    if isinstance(amount, bool) or not isinstance(amount, (int, str, Decimal, float)):
        raise TypeError(f"not an amount: {amount!r}")
    if isinstance(amount, float):
        # Above this a float has lost its satang, and the words would be wrong without anyone noticing.
        if abs(amount) > 2**53 / 100:
            raise ValueError("too large for a float, pass a Decimal or str")
        amount = Decimal(repr(amount))
    if isinstance(amount, Decimal) and amount.is_finite():
        # Decimal("1E+999999999") is short to write and gigabytes to print.
        if amount.adjusted() >= 60:
            raise ValueError("amount is too long")
        if amount.adjusted() < -3:
            amount = Decimal(0)
    text = format(amount, "f") if isinstance(amount, Decimal) else str(amount).strip()
    match = _AMOUNT.fullmatch(text)
    if not match:
        raise ValueError(f"not an amount: {amount!r}")
    sign, whole, fraction = match.groups()
    if len(whole) > 80:
        raise ValueError("amount is too long")
    fraction = (fraction or "").ljust(3, "0")
    satang = int(whole.replace(",", "") + fraction[:2]) + (fraction[2] >= "5")
    if satang == 0:
        return "ศูนย์บาทถ้วน"
    baht, rest = divmod(satang, 100)
    return (
        ("ลบ" if sign == "-" else "")
        + (_read(baht) + "บาท" if baht else "")
        + (_read(rest) + "สตางค์" if rest else "ถ้วน")
    )


def _read(n: int) -> str:
    """Zero reads as nothing."""
    text = ""
    if n >= 1_000_000:
        text = _read(n // 1_000_000) + "ล้าน"
        n %= 1_000_000
    for place in range(5, -1, -1):
        digit = n // 10**place % 10
        if digit == 0:
            continue
        if place == 0 and digit == 1 and text:
            text += "เอ็ด"
        elif place == 1 and digit == 1:
            text += "สิบ"
        elif place == 1 and digit == 2:
            text += "ยี่สิบ"
        else:
            text += _DIGITS[digit] + _PLACES[place]
    return text
