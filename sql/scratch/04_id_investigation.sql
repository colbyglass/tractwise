-- =====================================================================
-- ID investigation: which column is the parcel key, and how do the
-- parcels shapefile and the tax file line up?
-- =====================================================================

-- === Step 1: look at the four ID columns ===
-- (to do)

-- === Step 2: profile each ID column (missing, unique, format) ===
-- (to do)

-- === Step 3: duplicates and status / succeed_by ===
-- (to do)

-- === Step 4: gis_* vs tax_* comparisons ===
-- (to do)

-- === Step 5: match tax file and sales to parcels ===

-- Tax records with no polygon, by property type (anti-join tax → parcels)
-- 2026-12-13: 60 rows — O-Other 46, D-Dwelling 6, V-Vacant 4,
--             C-Commercial 3, E-Exempt 1
-- O-Other includes building-on-leased-land and solar farm lease accounts
SELECT t.proptype, COUNT(*)
FROM scratch.taxdata t
LEFT JOIN scratch.parcelsproduct p ON p.tax_parid = t.tax_parid
WHERE p.tax_parid IS NULL
GROUP BY t.proptype
ORDER BY COUNT(*) DESC;

-- Parcels with no tax record (anti-join parcels → tax)
-- (to do; expect about 117 if matches are one-to-one)