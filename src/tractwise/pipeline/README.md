Project 0 — loads Nash County parcels and tax data into PostGIS. In progress

Load order: sale_codes seed → parcels → sales. Handle unknown sale codes before inserting sales

How to build:
- **psql -v ON_ERROR_STOP=1 -d tractwise -f sql/schema/01_create_tables.sql**
- The file runs as one transaction; it must end with COMMIT
- Every table name is schema-qualified (core.); an unqualified name is created in public instead
- **psql -v ON_ERROR_STOP=1 -d tractwise -f sql/load/02_load_sale_codes.sql**
- Run from the repo root
- Checks: sql/checks/02_sale_codes_checks.sql
- **psql -v ON_ERROR_STOP=1 -d tractwise -f sql/load/03_load_parcels.sql**
- Checks: sql/checks/03_parcels_checks.sql
- **psql -v ON_ERROR_STOP=1 -d tractwise -f sql/load/04_load_sales.sql**
- Always rebuild in order 01 → 04 to avoid data duplication (no primary key set yet)
- Checks: sql/checks/04_sales_checks.sql