-- Row count check
-- 2026-12-13: count = 56335
SELECT COUNT(*) FROM scratch.taxdata;

-- Header check
-- 2026-12-13: count = 0
SELECT COUNT(*)
FROM scratch.taxdata
WHERE tax_parid = 'TAX_PARID';

-- Check for stray \r for the column at the end of the header
-- 2026-12-13: count = 0
SELECT COUNT(*)                                                           
FROM scratch.taxdata AS t
WHERE t.datadate LIKE E'%\r';

-- Check for date format inconsistencies (no zero padding, value after the year) 
-- 2026-12-13: count = 0
SELECT COUNT(*)
FROM scratch.taxdata
WHERE datadate <> ''
AND datadate !~ '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$';

-- NULL vs empty-string counts
-- 2026-12-13: gis_acres 57 / 0, owner2 51,141 / 0
SELECT
    COUNT(*) FILTER (WHERE gis_acres IS NULL) AS null_count,
    COUNT(*) FILTER (WHERE gis_acres = '')    AS empty_count,
    COUNT(*) FILTER (WHERE owner2 IS NULL)    AS owner2_null,
    COUNT(*) FILTER (WHERE owner2 = '')       AS owner2_empty
FROM scratch.taxdata;

-- legal1: CSV quotes stripped, trailing spaces remain
-- 2026-12-13: value has no quote characters; ends in trailing spaces → trim() needed
SELECT '[' || legal1 || ']'
FROM scratch.taxdata
WHERE tax_parid = '001146';