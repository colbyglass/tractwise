-- Loads cleaned sale data into core.sales
-- Run from the repo root, after 01_create_tables.sql, 02_load_sale_codes.sql, 03_load_parcels.sql

INSERT INTO core.sales (
    county,
    tax_parid,
    saledate,
    saleprice,
    sale_code,
    deedbook,
    deedpage
)
SELECT
    'nash',
    NULLIF(btrim(tax_parid), ''),
    saledate,
    saleprice::NUMERIC(12,2),
    NULLIF(split_part(NULLIF(btrim(salecode), '?'), '-', 1), '')::integer,
    NULLIF(btrim(deedbook), ''),
    NULLIF(btrim(deedpage), '')
FROM scratch.parcelsproduct
WHERE NULLIF(btrim(tax_parid), '') IS NOT NULL
  AND saledate IS NOT NULL
  AND saledate <> DATE '1900-01-01'
  AND saledate <= CURRENT_DATE;