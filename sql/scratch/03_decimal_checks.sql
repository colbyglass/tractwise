-- =======================================================================
-- Decimal checks: checks for decimals and nonzero fractions in data that 
-- was provided in the Column_Definitions.txt labeled "numeric" or "float"
-- =======================================================================

-- c_sqft: decimal check
-- 2026-12-13: has_point = 0, nonzero_fraction = 0
SELECT
    COUNT(*) FILTER (WHERE c_sqft LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE c_sqft ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- deedacres: decimal check
-- 2026-12-13: has_point = 56278, nonzero_fraction = 31091
SELECT
    COUNT(*) FILTER (WHERE deedacres LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE deedacres ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- gis_acres: decimal check
-- 2026-12-13: has_point = 56278, nonzero_fraction = 31091
SELECT
    COUNT(*) FILTER (WHERE gis_acres LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE gis_acres ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- r_story_ht: decimal check
-- 2026-12-13: has_point = 36280, nonzero_fraction = 6037
SELECT
    COUNT(*) FILTER (WHERE r_story_ht LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE r_story_ht ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- r_sqft: decimal check
-- 2026-12-13: has_point = 0, nonzero_fraction = 0
SELECT
    COUNT(*) FILTER (WHERE r_sqft LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE r_sqft ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- landwidth: decimal check
-- 2026-12-13: has_point = 22099, nonzero_fraction = 11
SELECT
    COUNT(*) FILTER (WHERE landwidth LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE landwidth ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- landdepth: decimal check
-- 2026-12-13: has_point = 0, nonzero_fraction = 0
SELECT
    COUNT(*) FILTER (WHERE landdepth LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE landdepth ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- landwidth2: decimal check
-- 2026-12-13: has_point = 912, nonzero_fraction = 0
SELECT
    COUNT(*) FILTER (WHERE landwidth2 LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE landwidth2 ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;

-- landdepth2: decimal check
-- 2026-12-13: has_point = 0, nonzero_fraction = 0
SELECT
    COUNT(*) FILTER (WHERE landdepth2 LIKE '%.%')              AS has_point,
    COUNT(*) FILTER (WHERE landdepth2 ~ '\.[0-9]*[1-9]')      AS nonzero_fraction
FROM scratch.taxdata;