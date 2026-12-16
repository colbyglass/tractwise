-- Run after sql/load/02_load_sale_codes.sql
-- Expected: exclude 21, keep 2 (23 codes total)
SELECT use_for_comps, COUNT(*)
FROM core.sale_codes
GROUP BY use_for_comps
ORDER BY use_for_comps;