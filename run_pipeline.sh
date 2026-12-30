set -e

run_sql() {
  docker exec -i -e DB_NAME="$POSTGRES_DB" nairaflow-postgres sh -c \
    'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "${DB_NAME:-$POSTGRES_DB}"' \
    < "$1"
}

run_sql sql/setup.sql
python load_batches.py
run_sql sql/build_silver.sql

echo "Pipeline finished"