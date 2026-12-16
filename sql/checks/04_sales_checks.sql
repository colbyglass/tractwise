-- Run after sql/load/04_load_sales.sql
-- Expected: 55,455 sales | 1,124 unknown codes | 1900-10-01 | 2026-12-10
SELECT COUNT(*)                                    AS sales,
       COUNT(*) FILTER (WHERE sale_code IS NULL)   AS unknown_code,
       MIN(saledate)                               AS earliest,
       MAX(saledate)                               AS latest
FROM core.sales;