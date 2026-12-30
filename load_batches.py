import csv
import os
from itertools import islice
from pathlib import Path

import psycopg


def load_env(path):
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue

        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
            value = value[1:-1]
        os.environ.setdefault(key, value)


load_env(Path(__file__).resolve().parent / ".env")

SQL = """
INSERT INTO bronze.paysim_raw (
    step, type, amount, name_orig, oldbalance_org, newbalance_orig,
    name_dest, oldbalance_dest, newbalance_dest, is_fraud, is_flagged_fraud,
    source_file, source_row
) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
ON CONFLICT (source_file, source_row) DO NOTHING
"""

LIMIT = int(os.environ.get("LIMIT", "0")) or None
BATCH_SIZE = 1_000

def read_batches():
    with open("data/raw/paysim.csv", newline="", encoding="utf-8") as file:
        numbered = islice(enumerate(csv.DictReader(file), start=1), LIMIT)

        while batch := list(islice(numbered, BATCH_SIZE)):
            yield [list(row.values()) + ["paysim.csv", number]
                   for number, row in batch]

with psycopg.connect(
    host=os.environ["POSTGRES_HOST"],
    port=int(os.environ["POSTGRES_PORT"]),
    dbname=os.environ["POSTGRES_DB"],
    user=os.environ["POSTGRES_USER"],
    password=os.environ["POSTGRES_PASSWORD"],
) as conn:
        with conn.cursor() as cur:
            tried = 0
            new = 0

            for rows in read_batches():
                cur.executemany(SQL, rows)
                conn.commit()
                tried += len(rows)
                new += cur.rowcount

                if tried % 100_000 == 0:
                    print("Tried:", tried, "New:", new)

            print("Finished. Tried:", tried, "New:", new)