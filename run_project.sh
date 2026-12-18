#!/usr/bin/env bash
set -euo pipefail

MYSQL_BIN="${MYSQL_BIN:-mysql}"
MYSQL_USER="${MYSQL_USER:-root}"

echo "This will create/reset the food_delivery database."
read -r -p 'Continue? Type YES: ' answer
if [[ "$answer" != "YES" ]]; then
  echo "Cancelled."
  exit 0
fi

for script in \
  sql/01_create_tables.sql \
  sql/02_insert_data.sql \
  sql/03_queries.sql \
  sql/04_changes_and_tests.sql \
  sql/06_verification.sql
do
  echo "Running $script"
  "$MYSQL_BIN" -u "$MYSQL_USER" -p < "$script"
done

echo "Finished. Review the query output and run sql/05_index_evidence.sql separately if desired."
