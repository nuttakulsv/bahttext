import unittest
from decimal import Decimal
from pathlib import Path

from bahttext import bahttext

VECTORS = [line.split("\t") for line in (Path(__file__).parent.parent / "vectors.tsv").read_text("utf-8").splitlines()]


class Test(unittest.TestCase):
    def test_vectors(self):
        self.assertGreater(len(VECTORS), 1000)
        for given, want in VECTORS:
            self.assertEqual(bahttext(given), want, given)
            self.assertEqual(bahttext(Decimal(given.replace(",", ""))), want, given)

    def test_types(self):
        self.assertEqual(bahttext(1.005), bahttext("1.01"))
        self.assertEqual(bahttext(1e-7), "ศูนย์บาทถ้วน")
        self.assertEqual(bahttext(Decimal("1E-999999999")), "ศูนย์บาทถ้วน")
        self.assertEqual(bahttext(Decimal("1E+6")), "หนึ่งล้านบาทถ้วน")

    def test_rejects(self):
        for bad in ["", "abc", "1e3", "1,23", "1.", ".5", "๑๒", "1\n2", float("nan"), float("inf"), Decimal("NaN"), 1e17, Decimal("1E+999999999"), "9" * 81]:
            with self.assertRaises(ValueError, msg=repr(bad)):
                bahttext(bad)
        for bad in [None, True, []]:
            with self.assertRaises(TypeError):
                bahttext(bad)


unittest.main()
