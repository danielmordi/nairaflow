set -e

python load_batches.py

docker exec -i nairaflow-postgres sh -c \
  'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' \
  < sql/build_silver.sql

echo "Pipeline finished"