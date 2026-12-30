import os
import sqlite3
from contextlib import closing, contextmanager
from datetime import datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

FACTORS = ("source_reliability", "logic_quality", "emotional_pressure", "manipulative_structure")
STATUSES = ("verified", "questionable", "false_info")
CREATE_TABLE_LOCK = 27012027


def today():
    return datetime.now(ZoneInfo("Europe/Warsaw")).date()


TABLE = """
CREATE TABLE IF NOT EXISTS daily (
    day DATE PRIMARY KEY,
    total INTEGER NOT NULL,
    source_reliability INTEGER NOT NULL,
    logic_quality INTEGER NOT NULL,
    emotional_pressure INTEGER NOT NULL,
    manipulative_structure INTEGER NOT NULL
)
"""


@contextmanager
def database():
    url = os.getenv("NEON_DATABASE_URL")
    if url:
        import psycopg

        with psycopg.connect(url, connect_timeout=6, prepare_threshold=None) as db:
            table_name = db.execute("SELECT to_regclass('daily')").fetchone()[0]
            if table_name is None:
                db.execute("SELECT pg_advisory_xact_lock(%s)", (CREATE_TABLE_LOCK,))
                db.execute(TABLE)
            yield db, "%s"
        return

    if os.getenv("RENDER"):
        raise RuntimeError("Brakuje NEON_DATABASE_URL w ustawieniach Rendera")

    path = os.getenv("BAROMETER_DB") or Path(__file__).with_name("barometer.sqlite3")
    with closing(sqlite3.connect(path, timeout=2)) as db, db:
        db.execute(TABLE)
        yield db, "?"


def record(result):
    if result.get("processable") is not True:
        return

    factors = result.get("factors") or {}
    day = today()
    values = [day.isoformat()]

    for name in FACTORS:
        factor = factors.get(name) or {}
        status = factor.get("status")
        if status not in STATUSES:
            return

        if status == "verified":
            values.append(0)
        else:
            values.append(1)

    first_day = day - timedelta(days=6)
    with database() as (db, param):
        db.execute(f"""
            INSERT INTO daily (
                day, total, source_reliability, logic_quality,
                emotional_pressure, manipulative_structure
            )
            VALUES ({param}, 1, {param}, {param}, {param}, {param})
            ON CONFLICT(day) DO UPDATE SET
                total = daily.total + 1,
                source_reliability = daily.source_reliability + excluded.source_reliability,
                logic_quality = daily.logic_quality + excluded.logic_quality,
                emotional_pressure = daily.emotional_pressure + excluded.emotional_pressure,
                manipulative_structure = daily.manipulative_structure + excluded.manipulative_structure
        """, values)
        db.execute(f"DELETE FROM daily WHERE day < {param}", (first_day.isoformat(),))


def weekly():
    end = today()
    start = end - timedelta(days=6)
    dates = (start.isoformat(), end.isoformat())

    with database() as (db, param):
        rows = db.execute(f"""
            SELECT total, source_reliability, logic_quality,
                   emotional_pressure, manipulative_structure
            FROM daily
            WHERE day BETWEEN {param} AND {param}
        """, dates).fetchall()

    stats = {
        "start": start.isoformat(),
        "end": end.isoformat(),
        "total": 0,
        "source_reliability": 0,
        "logic_quality": 0,
        "emotional_pressure": 0,
        "manipulative_structure": 0,
    }

    for total, sources, logic, emotions, manipulation in rows:
        stats["total"] += total
        stats["source_reliability"] += sources
        stats["logic_quality"] += logic
        stats["emotional_pressure"] += emotions
        stats["manipulative_structure"] += manipulation

    return stats
