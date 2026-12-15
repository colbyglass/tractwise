-- Run from the repo root, after 01_create_tables.sql
\copy core.sale_codes (county, code, label, use_for_comps, note) FROM 'data/reference/sale_codes_nash.csv' WITH (FORMAT csv, HEADER true)