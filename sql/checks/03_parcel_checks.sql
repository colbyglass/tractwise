-- Run after sql/load/03_load_parcels.sql
-- Expected: parcels 56,275, zero_years 0, trailing_dash 0, untrimmed 0, invalid_geom 0
SELECT COUNT(*)                                          AS parcels,
       COUNT(*) FILTER (WHERE r_yr_built = 0)            AS zero_years,
       COUNT(*) FILTER (WHERE ml_c_st_z LIKE '%-')       AS trailing_dash,
       COUNT(*) FILTER (WHERE owner1 <> btrim(owner1))   AS untrimmed,
       COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))      AS invalid_geom
FROM core.parcels;