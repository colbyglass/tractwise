-- =====================================================================
-- ID investigation: which column is the parcel key, and how do the
-- parcels shapefile (scratch.parcelsproduct) and the tax file
-- (scratch.taxdata) line up?
--
-- Summary (2026-12-13):
--   Key: tax_parid. Unique, 6 digits, equal to gis_parid wherever both exist,
--        matches TaxDataFile and County Desk.
--
--   Reconciliation:
--     56,275 parcels with a tax_parid, each matching one tax record
--   +    117 polygons with no tax_parid
--   = 56,392 PARCELSPRODUCT features
--
--     56,275 tax records matching a polygon
--   +     60 tax records with no polygon
--   = 56,335 TaxDataFile rows
--
--   Excluded from the parcels table:
--     117 polygons with no tax_parid: 105 with the '000000' placeholder,
--         8 with no gis_parid, 4 with a real gis_parid. Mostly the Nash
--         portions of cross-county parcels taxed by neighboring counties,
--         plus slivers, deed gaps, unknown-owner pieces and recent plats
--         (checked in QGIS).
--     60 tax records with no polygon: mostly building-on-leased-land and
--         solar farm lease accounts.
--
--   PINs: tax_pin kept for lookup only, never for joins. Both PINs present
--         but different on 3,567 parcels: 3,338 a missing 'U' in GIS,
--         229 other (typos, remapping, stray characters, other suffixes).
--   'U' suffix: marks present-use value parcels. Deferral flag comes from
--         deferd_val > 0, not the suffix.
--   PIN lookup: strip all trailing letters before matching; 97 base PINs
--         are shared by 218 parcels (~0.4%), so a search can return a
--         short "pick one" list.
-- =====================================================================


-- === Step 1: look at the four ID columns ===

-- Sample of the ID columns
-- 2026-12-13: in a 20-row sample, gis_parid = tax_parid and gis_pin = tax_pin
--             in every row; PARIDs 6 digits, PINs 12; status blank in all 20
SELECT gis_parid, tax_parid, gis_pin, tax_pin, status
FROM scratch.parcelsproduct
LIMIT 20;

-- Which column(s) hold the County Desk ID 031499?
-- 2026-12-13: found once, in gis_parid and tax_parid (matches County Desk)
SELECT gis_parid, tax_parid, gis_pin, tax_pin, status
FROM scratch.parcelsproduct
WHERE '031499' IN (gis_parid, tax_parid, gis_pin, tax_pin);


-- === Step 2: profile each ID column (missing, unique, format) ===

-- tax_parid profile
-- 2026-12-13: total 56,392, missing 117, distinct 56,275, not_all_digits 0
--             → every present tax_parid is unique
SELECT
    COUNT(*)                                                    AS total,
    COUNT(*) FILTER (WHERE tax_parid IS NULL OR tax_parid = '') AS missing,
    COUNT(DISTINCT tax_parid)                                   AS distinct_values,
    COUNT(*) FILTER (WHERE tax_parid !~ '^[0-9]+$')             AS not_all_digits
FROM scratch.parcelsproduct;

-- tax_parid lengths
-- 2026-12-13: 6 → 56,275; NULL → 117
SELECT LENGTH(tax_parid) AS len, COUNT(*)
FROM scratch.parcelsproduct
GROUP BY LENGTH(tax_parid)
ORDER BY len;

-- gis_parid profile
-- 2026-12-13: total 56,392, missing 8, distinct 56,280, not_all_digits 0
--             → 104 repeats among present values (all '000000', see Step 3)
SELECT
    COUNT(*)                                                    AS total,
    COUNT(*) FILTER (WHERE gis_parid IS NULL OR gis_parid = '') AS missing,
    COUNT(DISTINCT gis_parid)                                   AS distinct_values,
    COUNT(*) FILTER (WHERE gis_parid !~ '^[0-9]+$')             AS not_all_digits
FROM scratch.parcelsproduct;

-- gis_parid lengths
-- 2026-12-13: 6 → 56,384; NULL → 8
SELECT LENGTH(gis_parid) AS len, COUNT(*)
FROM scratch.parcelsproduct
GROUP BY LENGTH(gis_parid)
ORDER BY len;

-- gis_pin profile
-- 2026-12-13: total 56,392, missing 6, distinct 56,283, not_all_digits 1,513
SELECT
    COUNT(*)                                                AS total,
    COUNT(*) FILTER (WHERE gis_pin IS NULL OR gis_pin = '') AS missing,
    COUNT(DISTINCT gis_pin)                                 AS distinct_values,
    COUNT(*) FILTER (WHERE gis_pin !~ '^[0-9]+$')           AS not_all_digits
FROM scratch.parcelsproduct;

-- gis_pin lengths
-- 2026-12-13: 6 → 1; 10 → 38; 11 → 4; 12 → 54,898; 13 → 1,271; 14 → 174; NULL → 6
SELECT LENGTH(gis_pin) AS len, COUNT(*)
FROM scratch.parcelsproduct
GROUP BY LENGTH(gis_pin)
ORDER BY len;

-- tax_pin profile
-- 2026-12-13: total 56,392, missing 117, distinct 56,275, not_all_digits 4,580
--             → every present tax_pin is unique
SELECT
    COUNT(*)                                                AS total,
    COUNT(*) FILTER (WHERE tax_pin IS NULL OR tax_pin = '') AS missing,
    COUNT(DISTINCT tax_pin)                                 AS distinct_values,
    COUNT(*) FILTER (WHERE tax_pin !~ '^[0-9]+$')           AS not_all_digits
FROM scratch.parcelsproduct;

-- tax_pin lengths
-- 2026-12-13: 11 → 2; 12 → 51,668; 13 → 4,423; 14 → 180; 15 → 2; NULL → 117
SELECT LENGTH(tax_pin) AS len, COUNT(*)
FROM scratch.parcelsproduct
GROUP BY LENGTH(tax_pin)
ORDER BY len;


-- === Step 3: duplicates and the '000000' placeholder ===

-- Rows whose gis_parid repeats
-- 2026-12-13: every repeated gis_parid is '000000', with succeed_by = 0 and
--             different gis_acres → '000000' is a placeholder, not a parcel
SELECT gis_parid, tax_parid, status, succeed_by, gis_acres
FROM scratch.parcelsproduct
WHERE gis_parid IN (
    SELECT gis_parid FROM scratch.parcelsproduct
    GROUP BY gis_parid HAVING COUNT(*) > 1
)
ORDER BY gis_parid
LIMIT 40;

-- Do the repeated-gis_parid rows have a tax_parid?
-- 2026-12-13: no_tax_id = t → 105; none have a tax_parid
SELECT (tax_parid IS NULL) AS no_tax_id, COUNT(*)
FROM scratch.parcelsproduct
WHERE gis_parid IN (
    SELECT gis_parid FROM scratch.parcelsproduct
    GROUP BY gis_parid HAVING COUNT(*) > 1
)
GROUP BY (tax_parid IS NULL);

-- Hypothesis test: are untaxed polygons extra pieces of taxed parcels
-- (same gis_parid on another row that has a tax_parid)?
-- 2026-12-13: count = 0 → hypothesis rejected
SELECT COUNT(*)
FROM scratch.parcelsproduct a
WHERE a.tax_parid IS NULL
  AND a.gis_parid IS NOT NULL
  AND EXISTS (
      SELECT 1 FROM scratch.parcelsproduct b
      WHERE b.gis_parid = a.gis_parid
        AND b.tax_parid IS NOT NULL
  );

-- Attributes of the '000000' polygons, largest first
-- 2026-12-13: owner1, proptype, landtype, phys_addr and legal1 all empty;
--             only gis_notes (sometimes) and the geometry carry information
SELECT owner1, proptype, landtype, phys_addr, legal1, gis_notes, mapnotes, gis_acres
FROM scratch.parcelsproduct
WHERE gis_parid = '000000'
ORDER BY gis_acres DESC
LIMIT 20;

-- '000000' polygons grouped by gis_notes
-- 2026-12-13 (summarized by group; notes text not copied here):
--   blank notes .................................. 83 polygons, 785.8 ac
--   assessed in / released to Wilson County ......  5 polygons, 240.9 ac
--   plat book references (recent plats) ..........  7 polygons, 104.1 ac
--   unknown or possible owner .....................  7 polygons,   1.8 ac
--   gaps between deeds ............................  2 polygons,   1.1 ac
--   easement ......................................  1 polygon,    1.1 ac
-- QGIS check: the blank-note polygons sit along the county line (cross-county
-- parcels taxed by neighboring counties); interior ones are slivers and
-- untaxed pieces in developed areas
SELECT gis_notes, COUNT(*), ROUND(SUM(gis_acres), 1) AS total_acres
FROM scratch.parcelsproduct
WHERE gis_parid = '000000'
GROUP BY gis_notes
ORDER BY COUNT(*) DESC;

-- The other untaxed polygons
-- 2026-12-13 (QGIS): 4 with a real gis_parid and 8 with no gis_parid,
--             all along the county line, same explanation as above
-- Real gis_parid, no tax_parid:
--   WHERE tax_parid IS NULL AND gis_parid <> '000000'
-- No gis_parid:
--   WHERE gis_parid IS NULL


-- === Step 4: gis_* vs tax_* comparisons ===

-- How often do the GIS and tax IDs differ?
-- 2026-12-13: parid_differs = 109, pin_differs = 3,678
SELECT
    COUNT(*) FILTER (WHERE gis_parid IS DISTINCT FROM tax_parid) AS parid_differs,
    COUNT(*) FILTER (WHERE gis_pin   IS DISTINCT FROM tax_pin)   AS pin_differs
FROM scratch.parcelsproduct;

-- Examples where the PARIDs differ
-- 2026-12-13: all 109 are rows with no tax_parid ('000000' plus the 4 real
--             gis_parids) → gis_parid = tax_parid wherever both are present
SELECT gis_parid, tax_parid, status
FROM scratch.parcelsproduct
WHERE gis_parid IS DISTINCT FROM tax_parid
LIMIT 20;

-- Examples where both PINs exist but differ (~3,500 rows)
-- 2026-12-13: most are tax_pin = gis_pin + 'U'
SELECT gis_pin, tax_pin, tax_parid
FROM scratch.parcelsproduct
WHERE gis_pin IS DISTINCT FROM tax_pin
  AND gis_pin IS NOT NULL
  AND tax_pin IS NOT NULL
LIMIT 20;

-- How many mismatches are only the missing 'U'?
-- 2026-12-13: 3,338
SELECT COUNT(*)
FROM scratch.parcelsproduct
WHERE tax_pin = gis_pin || 'U';

-- Does the 'U' suffix mean present-use value (deferral)?
-- 2026-12-13: U + deferred 4,257; U only 98; deferred only 41; neither 51,879
--             → 98% of the 4,355 U-PINs are deferred; 'U' marks present-use
--               value parcels. Use deferd_val > 0 as the deferral flag.
SELECT
    (tax_pin LIKE '%U')  AS has_u,
    (deferd_val > 0)     AS deferred,
    COUNT(*)
FROM scratch.parcelsproduct
WHERE tax_pin IS NOT NULL
GROUP BY 1, 2
ORDER BY 1, 2;

-- Remaining PIN mismatches (not explained by the missing 'U')
-- 2026-12-13: count = 229
--             patterns: 'U' on the GIS side only (parcel left the program),
--             one digit off (remapping or typo), truncated or missing leading
--             digit, stray leading characters ('.', '1'), two-letter
--             suffixes ('UI', 'SF')
SELECT COUNT(*)
FROM scratch.parcelsproduct
WHERE gis_pin IS NOT NULL
  AND tax_pin IS NOT NULL
  AND gis_pin <> tax_pin
  AND tax_pin <> gis_pin || 'U';

-- Which suffix letters appear on tax_pin?
-- 2026-12-13: U 4,355; I 53; D 13; R 9; F 8; C 6; B 5; N 5; E 4; A 4;
--             L 3; H 2; G 2; M 1; K 1; J 1
--             → letters other than U (~118 parcels) are likely sequence
--               suffixes for multiple accounts at one location; unconfirmed
SELECT RIGHT(tax_pin, 1) AS suffix, COUNT(*)
FROM scratch.parcelsproduct
WHERE tax_pin ~ '[A-Z]$'
GROUP BY 1
ORDER BY 2 DESC;

-- Base PINs (all trailing letters stripped) shared by more than one parcel
-- 2026-12-13: 97 shared base PINs, 218 parcels (~0.4%); mostly pairs,
--             a few clusters up to 11 (likely condo/townhome units)
--             → a PIN lookup can return a short "pick one" list
SELECT COUNT(*) AS shared_bases, SUM(n) AS parcels_involved
FROM (
    SELECT regexp_replace(tax_pin, '[A-Z]+$', '') AS base_pin, COUNT(*) AS n
    FROM scratch.parcelsproduct
    WHERE tax_pin IS NOT NULL
    GROUP BY 1
    HAVING COUNT(*) > 1
) AS shared;


-- === Step 5: match the tax file to the parcels ===

-- Tax records with no polygon, by property type (anti-join tax → parcels)
-- 2026-12-13: 60 rows: O-Other 46, D-Dwelling 6, V-Vacant 4,
--             C-Commercial 3, E-Exempt 1
--             O-Other includes building-on-leased-land and solar farm lease accounts
SELECT t.proptype, COUNT(*)
FROM scratch.taxdata t
LEFT JOIN scratch.parcelsproduct p ON p.tax_parid = t.tax_parid
WHERE p.tax_parid IS NULL
GROUP BY t.proptype
ORDER BY COUNT(*) DESC;

-- Parcels with no tax record (anti-join parcels → tax)
-- 2026-12-13: 117 confirmed; exactly the rows with no tax_parid
SELECT COUNT(*)
FROM scratch.parcelsproduct p
LEFT JOIN scratch.taxdata t ON t.tax_parid = p.tax_parid
WHERE t.tax_parid IS NULL;