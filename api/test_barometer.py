import os
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from pathlib import Path
from unittest.mock import patch

import barometer


def report():
    return {
        "processable": True,
        "factors": {
            "source_reliability": {"status": "verified"},
            "logic_quality": {"status": "questionable"},
            "emotional_pressure": {"status": "false_info"},
            "manipulative_structure": {"status": "verified"},
        },
    }


class BarometerTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        settings = {
            "NEON_DATABASE_URL": "",
            "RENDER": "",
            "BAROMETER_DB": str(Path(folder.name) / "db"),
        }
        self.enterContext(patch.dict(os.environ, settings))

    def test_incomplete(self):
        barometer.record({"processable": False})
        barometer.record({"processable": True, "factors": {}})
        self.assertEqual(barometer.weekly()["total"], 0)

    def test_window(self):
        with patch.object(barometer, "today", return_value=date(2026, 12, 31)):
            barometer.record(report())
        with patch.object(barometer, "today", return_value=date(2027, 1, 6)):
            self.assertEqual(barometer.weekly()["total"], 1)
        with patch.object(barometer, "today", return_value=date(2027, 1, 7)):
            self.assertEqual(barometer.weekly()["total"], 0)

    def test_parallel(self):
        with ThreadPoolExecutor(4) as pool:
            list(pool.map(barometer.record, [report()] * 12))
        row = barometer.weekly()
        self.assertEqual(row["total"], 12)
        self.assertEqual(row["source_reliability"], 0)
        self.assertEqual(row["logic_quality"], 12)
        self.assertEqual(row["emotional_pressure"], 12)
        self.assertEqual(row["manipulative_structure"], 0)
