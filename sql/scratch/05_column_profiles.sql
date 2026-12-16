-- =========================================================================
-- Column profiles: what values each column holds, on scratch.parcelsproduct
-- =========================================================================


-- === salecode ===

-- salecode: codes, counts, $0 sales, date range per code
-- 2026-12-13: run, results below
SELECT salecode,
       COUNT(*)                                 AS sales,
       COUNT(*) FILTER (WHERE saleprice = 0)    AS zero_price,
       MIN(saledate)                            AS earliest,
       MAX(saledate)                            AS latest
FROM scratch.parcelsproduct
WHERE saledate IS NOT NULL
GROUP BY salecode
ORDER BY COUNT(*) DESC;
--                   salecode                   | sales | zero_price |  earliest  |   latest   
-- ---------------------------------------------+-------+------------+------------+------------
--  99-Deed Stamps                              | 17797 |        782 | 1900-01-01 | 2028-09-08
--  2-3 + Parcels                               |  9566 |       4590 | 1902-05-10 | 2026-12-10
--  0-Valid                                     |  8407 |       3899 | 1900-01-01 | 2025-07-21
--  3-$6 > in Excise Stamps                     |  8123 |       7892 | 1900-01-01 | 2026-12-10
--  5-Family Relation Sale                      |  3688 |       3144 | 1900-10-01 | 2028-07-14
--  22-Other                                    |  3048 |          8 | 1900-01-01 | 2023-12-22
--  9-Government, PU, Lending Inst or Relo      |  1469 |        264 | 1940-05-10 | 2026-12-09
--  ?                                           |  1124 |       1097 | 1925-10-19 | 2026-10-21
--  19-Change After Sale                        |   944 |          0 | 1996-03-11 | 2021-12-08
--  1-Old Code                                  |   616 |          9 | 1970-07-01 | 2013-05-02
--  6-Conveying Fractional Interest             |   388 |        197 | 1995-02-10 | 2026-12-01
--  16-Forced Sale or Auction                   |   327 |         15 | 1996-01-09 | 2026-12-03
--  7-Life Estate                               |   278 |        267 | 2001-11-13 | 2026-12-09
--  11-Church, Lodge, Educational or Fraternal  |   175 |         45 | 1995-12-28 | 2026-11-06
--  15-Includes Personal Property               |    73 |          1 | 1994-12-02 | 2018-07-20
--  4-Date Outside Study Period                 |    29 |          9 | 1995-06-02 | 2021-06-09
--  18-Includes Real Property or a Loan Assumpt |    19 |          0 | 1999-08-06 | 2013-12-04
--  17-Date Outside of Study Period             |    16 |          0 | 1996-03-26 | 2017-08-28
--  12-?                                        |    12 |          5 | 1996-01-01 | 1999-03-26
--  10-Cemetery Lot or Exempt Property          |     9 |          6 | 1997-06-30 | 2026-04-24
--  14-Minerals, Timber or Mine                 |     4 |          0 | 2001-12-31 | 2012-11-20
--  21-Deed Amount > Sale Amount                |     3 |          2 | 1984-03-09 | 2025-10-06
--  8-Grantor is Deed Holder                    |     2 |          0 | 2022-06-24 | 2024-02-26
--  20-RP Not Identified on Tax Records         |     2 |          1 | 2003-12-10 | 2011-06-28

-- count for NULL and '?' (unknown) salecode
-- 2026-12-13: salecode → ?, count → 156;
--             salecode → NULL, count → 117
SELECT salecode, COUNT(*)
FROM scratch.parcelsproduct
WHERE saledate IS NULL
GROUP BY salecode
ORDER BY COUNT(*) DESC;

-- count of suspicious dates
-- 2026-12-13: placeholder_1900 → 662, before_1950 → 702, future → 2
SELECT COUNT(*) FILTER (WHERE saledate = DATE '1900-01-01')  AS placeholder_1900,
       COUNT(*) FILTER (WHERE saledate < DATE '1950-01-01')  AS before_1950,
       COUNT(*) FILTER (WHERE saledate > CURRENT_DATE)       AS future
FROM scratch.parcelsproduct;

-- details of parcels with saledate in the future
-- 2026-12-13: code → 99-Deed Stamps, date → 2028-09-08, price → 323000;
--             code → 5-Family Relation Sale, date → 2028-07-14, price → 0
SELECT tax_parid, salecode, saledate, saleprice
FROM scratch.parcelsproduct
WHERE saledate > CURRENT_DATE;

-- groups by decades, counts number of sales and number of $0 sales
-- 2026-12-13: run, results below
SELECT (EXTRACT(YEAR FROM saledate)::int / 10) * 10   AS decade,
       COUNT(*)                                       AS sales,
       COUNT(*) FILTER (WHERE saleprice = 0)          AS zero_price
FROM scratch.parcelsproduct
WHERE salecode = '0-Valid'
GROUP BY decade
ORDER BY decade;
--  decade | sales | zero_price 
-- --------+-------+------------
--    1900 |   655 |        655
--    1910 |     4 |          4
--    1920 |     5 |          5
--    1930 |     4 |          4
--    1940 |    14 |         14
--    1950 |    33 |         33
--    1960 |   110 |        110
--    1970 |   334 |        334
--    1980 |   981 |        938
--    1990 |  2110 |       1590
--    2000 |  1101 |        203
--    2010 |  1953 |          8
--    2020 |  1103 |          1

-- groups by salecode, counts number of sales and number of priced sales
-- 2026-12-13: run, results below
SELECT salecode,
       COUNT(*)                                  AS sales,
       COUNT(*) FILTER (WHERE saleprice > 0)     AS priced
FROM scratch.parcelsproduct
WHERE saledate >= DATE '2023-01-01'
  AND saledate <= CURRENT_DATE
GROUP BY salecode
ORDER BY sales DESC;
--                   salecode                  | sales | priced 
-- --------------------------------------------+-------+--------
--  99-Deed Stamps                             |  6300 |   6257
--  2-3 + Parcels                              |  2909 |   1835
--  5-Family Relation Sale                     |  1795 |    104
--  3-$6 > in Excise Stamps                    |  1422 |     43
--  0-Valid                                    |   221 |    220
--  7-Life Estate                              |   183 |      7
--  6-Conveying Fractional Interest            |   120 |     51
--  9-Government, PU, Lending Inst or Relo     |   118 |     64
--  16-Forced Sale or Auction                  |    72 |     65
--  11-Church, Lodge, Educational or Fraternal |    41 |     19
--  22-Other                                   |     8 |      8
--  10-Cemetery Lot or Exempt Property         |     5 |      0
--  ?                                          |     4 |      2
--  21-Deed Amount > Sale Amount               |     1 |      1
--  8-Grantor is Deed Holder                   |     1 |      1


-- === proptype / lndusecode ===

-- property-type profile for telling properties apart
-- 2026-12-14: run, results below
SELECT proptype,
       COUNT(*)                                                       AS parcels,
       COUNT(*) FILTER (WHERE NULLIF(btrim(lndusecode), '') IS NULL)  AS no_landuse
FROM scratch.parcelsproduct
GROUP BY proptype
ORDER BY parcels DESC;
--     proptype    | parcels | no_landuse 
-- ----------------+---------+------------
--  D-Dwelling     |   35011 |      34926
--  V-Vacant       |    9793 |       9615
--  A-Agricultural |    4090 |         45
--  O-Other        |    2805 |       2747
--  C-Commercial   |    2475 |       2475
--  E-Exempt       |    2100 |       2100
--                 |     117 |        117
--  I-Industrial   |       1 |          1

-- checks how many comps does each type actually have
-- 2026-12-14: run, results below
SELECT proptype,
       COUNT(*) AS kept_sales
FROM scratch.parcelsproduct
WHERE salecode IN ('0-Valid', '99-Deed Stamps')
  AND saleprice > 0
  AND saledate >= DATE '2023-01-01'
  AND saledate <= CURRENT_DATE
GROUP BY proptype
ORDER BY kept_sales DESC;
--     proptype    | kept_sales 
-- ----------------+------------
--  D-Dwelling     |       5025
--  V-Vacant       |       1014
--  C-Commercial   |        217
--  O-Other        |        108
--  A-Agricultural |        101
--  E-Exempt       |         12

-- check for if you can tell lots from land in vacant parcels
-- 2026-12-14: run, results below
SELECT landtype,
       NULLIF(btrim(subdivname), '') IS NOT NULL                  AS in_subdivision,
       COUNT(*)                                                   AS parcels,
       percentile_cont(0.5) WITHIN GROUP
           (ORDER BY ST_Area(geom) / 43560)                       AS median_acres
FROM scratch.parcelsproduct
WHERE proptype = 'V-Vacant'
GROUP BY landtype, in_subdivision
ORDER BY parcels DESC;
--    landtype    | in_subdivision | parcels |    median_acres     
-- ---------------+----------------+---------+---------------------
--  A-Acreage     | f              |    4883 |  2.5059334465649536
--  F-Front Foot  | f              |    2177 |   0.240440086406378
--  G-Gross       | t              |    1325 |  0.4957947900182135
--  A-Acreage     | t              |     683 |   1.200831444760326
--  G-Gross       | f              |     611 | 0.24793661554514024
--  F-Front Foot  | t              |      84 | 0.21696817750942546
--  S-Square Foot | f              |      24 |  0.8505326594210842
--  S-Square Foot | t              |       6 |     2.0068976657033

-- checks what lndusecode holds on agricultural parcels
-- 2026-12-14: run, results below
SELECT lndusecode, COUNT(*)
FROM scratch.parcelsproduct
WHERE proptype = 'A-Agricultural'
GROUP BY lndusecode
ORDER BY COUNT(*) DESC;
--  lndusecode | count 
-- ------------+-------
--  U          |  4045
--             |    45

-- checks land and lot sales by group, with prices
-- 2026-12-14: run, results below
SELECT proptype,
       landtype,
       NULLIF(btrim(subdivname), '') IS NOT NULL                    AS in_subdivision,
       COUNT(*)                                                     AS kept_sales,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY saleprice)       AS median_price,
       percentile_cont(0.5) WITHIN GROUP
           (ORDER BY saleprice / NULLIF(ST_Area(geom) / 43560, 0))  AS median_per_acre
FROM scratch.parcelsproduct
WHERE proptype IN ('V-Vacant', 'A-Agricultural')
  AND salecode IN ('0-Valid', '99-Deed Stamps')
  AND saleprice > 0
  AND saledate >= DATE '2023-01-01'
  AND saledate <= CURRENT_DATE
GROUP BY 1, 2, 3
ORDER BY kept_sales DESC;
--     proptype    |   landtype    | in_subdivision | kept_sales | median_price |  median_per_acre   
-- ----------------+---------------+----------------+------------+--------------+--------------------
--  V-Vacant       | A-Acreage     | f              |        380 |        80000 | 15901.952349175313
--  V-Vacant       | G-Gross       | t              |        343 |       900000 | 1298271.2434611653
--  V-Vacant       | A-Acreage     | t              |        163 |       387500 |  243394.0490667397
--  A-Agricultural | A-Acreage     | f              |         99 |       325000 |  8222.536450615891
--  V-Vacant       | F-Front Foot  | f              |         78 |        22250 |  64888.62315483696
--  V-Vacant       | G-Gross       | f              |         43 |        26500 |  69264.84203498391
--  V-Vacant       | F-Front Foot  | t              |          4 |       153500 |  763299.8104243189
--  V-Vacant       | S-Square Foot | f              |          3 |       214000 | 244441.93073315697
--  A-Agricultural | A-Acreage     | t              |          2 |       203000 | 18086.605484995118

-- checks home sales that were really lot sales
-- 2026-12-14: run, results below
SELECT COUNT(*)                                                          AS kept_home_sales,
       COUNT(*) FILTER (WHERE r_yr_built >= EXTRACT(YEAR FROM saledate)) AS built_in_or_after_sale_year
FROM scratch.parcelsproduct
WHERE proptype = 'D-Dwelling'
  AND salecode IN ('0-Valid', '99-Deed Stamps')
  AND saleprice > 0
  AND saledate >= DATE '2023-01-01'
  AND saledate <= CURRENT_DATE;
--  kept_home_sales | built_in_or_after_sale_year 
-- -----------------+-----------------------------
--             5025 |                        1016

-- splits previous query by timing
-- 2026-12-14: run, results below
SELECT CASE
           WHEN r_yr_built >  EXTRACT(YEAR FROM saledate) THEN 'built after sale year'
           WHEN r_yr_built =  EXTRACT(YEAR FROM saledate) THEN 'built in sale year'
           ELSE 'built before sale year'
       END                                                     AS timing,
       COUNT(*)                                                AS sales,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY saleprice)  AS median_price
FROM scratch.parcelsproduct
WHERE proptype = 'D-Dwelling'
  AND salecode IN ('0-Valid', '99-Deed Stamps')
  AND saleprice > 0
  AND saledate >= DATE '2023-01-01'
  AND saledate <= CURRENT_DATE
GROUP BY timing
ORDER BY sales DESC;
--          timing         | sales | median_price 
-- ------------------------+-------+--------------
--  built before sale year |  4009 |       250000
--  built in sale year     |   904 |       300000
--  built after sale year  |   112 |        80000

-- checks if multi-lot deals share a deed
-- 2026-12-14: run, results below
SELECT deedbook,
       deedpage,
       COUNT(*)            AS parcels,
       MIN(saleprice)      AS min_price,
       MAX(saleprice)      AS max_price,
       MIN(subdivname)     AS subdivision
FROM scratch.parcelsproduct
WHERE proptype = 'V-Vacant'
  AND NULLIF(btrim(subdivname), '') IS NOT NULL
  AND salecode IN ('0-Valid', '99-Deed Stamps')
  AND saleprice > 0
  AND saledate >= DATE '2023-01-01'
  AND NULLIF(btrim(deedbook), '') IS NOT NULL
GROUP BY deedbook, deedpage
HAVING COUNT(*) > 1
ORDER BY parcels DESC
LIMIT 20;
--  deedbook | deedpage | parcels |   min_price   |   max_price   |   subdivision    
-- ----------+----------+---------+---------------+---------------+------------------
--  3331     | 78       |     127 | 3027500.00000 | 3027500.00000 | HUNTER HILL
--  3399     | 825      |      48 | 900000.000000 | 900000.000000 | JUNIPER RIDGE
--  3447     | 930      |      30 | 1693500.00000 | 1693500.00000 | AUSTIN RESERVE
--  3442     | 927      |      28 | 387500.000000 | 387500.000000 | FOXWOOD VILLAGE
--  3463     | 627      |      27 | 650000.000000 | 650000.000000 | FRIDAY COVE
--  3323     | 862      |      25 | 980000.000000 | 980000.000000 | CREEKSIDE MANOR
--  3454     | 221      |      21 | 826500.000000 | 826500.000000 | SYCAMORE LANDING
--  3334     | 599      |      14 | 525000.000000 | 525000.000000 | SANDERS GROVE
--  3400     | 453      |       8 | 385000.000000 | 385000.000000 | PINEVIEW MEADOWS
--  3475     | 181      |       7 | 450000.000000 | 450000.000000 | GRIFFINS LANDING
--  3356     | 557      |       6 | 360000.000000 | 360000.000000 | HARRISON & MAIN
--  3310     | 928      |       5 | 749000.000000 | 749000.000000 | PEACHTREE PLACE
--  3338     | 396      |       3 | 350000.000000 | 350000.000000 | PEACHTREE CREEK
--  3410     | 852      |       3 | 387500.000000 | 387500.000000 | PROVIDENCE PLACE
--  3421     | 528      |       2 | 88000.0000000 | 88000.0000000 | BYNUM POND
--  3310     | 421      |       2 | 300000.000000 | 300000.000000 | CAITLIN FARMS
--  3295     | 232      |       2 | 84000.0000000 | 84000.0000000 | POPLAR RUN

-- checks real parcel count per deed regardless of type or code
-- 2026-12-14: run, results below
SELECT p.deedbook,
       p.deedpage,
       COUNT(*)                                          AS all_parcels,
       COUNT(*) FILTER (WHERE p.proptype = 'V-Vacant')   AS still_vacant,
       COUNT(DISTINCT p.saleprice)                       AS distinct_prices,
       COUNT(DISTINCT p.salecode)                        AS distinct_codes
FROM scratch.parcelsproduct AS p
WHERE (p.deedbook, p.deedpage) IN (
        SELECT deedbook, deedpage
        FROM scratch.parcelsproduct
        WHERE proptype = 'V-Vacant'
          AND NULLIF(btrim(subdivname), '') IS NOT NULL
          AND salecode IN ('0-Valid', '99-Deed Stamps')
          AND saleprice > 0
          AND saledate >= DATE '2023-01-01'
          AND NULLIF(btrim(deedbook), '') IS NOT NULL
        GROUP BY deedbook, deedpage
        HAVING COUNT(*) > 1
      )
GROUP BY p.deedbook, p.deedpage
ORDER BY all_parcels DESC;
--  deedbook | deedpage | all_parcels | still_vacant | distinct_prices | distinct_codes 
-- ----------+----------+-------------+--------------+-----------------+----------------
--  3331     | 78       |         154 |          127 |               1 |              1
--  3399     | 825      |          48 |           48 |               1 |              1
--  3447     | 930      |          31 |           31 |               1 |              1
--  3442     | 927      |          28 |           28 |               1 |              1
--  3463     | 627      |          27 |           27 |               1 |              1
--  3323     | 862      |          25 |           25 |               1 |              1
--  3454     | 221      |          21 |           21 |               1 |              1
--  3334     | 599      |          15 |           14 |               1 |              1
--  3400     | 453      |          11 |            8 |               1 |              1
--  3475     | 181      |           8 |            7 |               1 |              1
--  3356     | 557      |           6 |            6 |               1 |              1
--  3310     | 928      |           5 |            5 |               1 |              1
--  3410     | 852      |           4 |            4 |               1 |              1
--  3338     | 396      |           3 |            3 |               1 |              1
--  3310     | 421      |           3 |            2 |               1 |              1
--  3295     | 232      |           2 |            2 |               1 |              1
--  3421     | 528      |           2 |            2 |               1 |              1


-- === type recheck (parcelsproduct) ===

-- whole number and story heights
-- 2026-12-14: all return 0
SELECT COUNT(*) FILTER (WHERE r_sqft     <> trunc(r_sqft))      AS r_sqft_frac,
       COUNT(*) FILTER (WHERE c_sqft     <> trunc(c_sqft))      AS c_sqft_frac,
       COUNT(*) FILTER (WHERE landwidth2 <> trunc(landwidth2))  AS landwidth2_frac,
       COUNT(*) FILTER (WHERE feat_key   <> trunc(feat_key))    AS feat_key_frac,
       COUNT(*) FILTER (WHERE succeed_by <> trunc(succeed_by))  AS succeed_by_frac,
       COUNT(*) FILTER (WHERE r_story_ht::numeric
                           <> round(r_story_ht::numeric, 1))    AS story_finer_than_tenth
FROM scratch.parcelsproduct;

-- lifecycle fields
-- 2026-12-14: run, results below
SELECT status,
       COUNT(*)                                           AS parcels,
       COUNT(*) FILTER (WHERE succeed_by IS NOT NULL
                          AND succeed_by <> 0)            AS has_successor,
       COUNT(*) FILTER (WHERE is_contain <> 0)            AS is_contain_nonzero,
       COUNT(*) FILTER (WHERE tax_parid IS NULL)          AS no_tax_parid
FROM scratch.parcelsproduct
GROUP BY status
ORDER BY parcels DESC;
--  status | parcels | has_successor | is_contain_nonzero | no_tax_parid 
-- --------+---------+---------------+--------------------+--------------
--         |   56392 |             0 |                  0 |          117


-- === geometry validity ===

-- invalid geometries
-- 2026-12-15: parcels 56275, invalid 8, all Ring Self-intersection
SELECT COUNT(*)                                      AS parcels,
       COUNT(*) FILTER (WHERE NOT ST_IsValid(geom))  AS invalid
FROM scratch.parcelsproduct
WHERE NULLIF(btrim(tax_parid), '') IS NOT NULL;

-- fix invalid geometries
-- 2026-12-15: run, results below
SELECT tax_parid,
       ST_IsValidReason(geom)                                     AS reason,
       GeometryType(ST_MakeValid(geom))                           AS made_valid_type,
       round((ST_Area(geom) / 43560)::numeric, 3)                 AS acres_before,
       round((ST_Area(ST_CollectionExtract(ST_MakeValid(geom), 3))
              / 43560)::numeric, 3)                               AS acres_after,
       gis_acres
FROM scratch.parcelsproduct
WHERE NULLIF(btrim(tax_parid), '') IS NOT NULL
  AND ST_IsValidReason(geom) <> 'Valid Geometry';
--  tax_parid |                          reason                           | made_valid_type | acres_before | acres_after |   gis_acres   
-- -----------+-----------------------------------------------------------+-----------------+--------------+-------------+---------------
--  022498    | Ring Self-intersection[2303073.69380797 866630.995932057] | MULTIPOLYGON    |       22.005 |      22.005 | 22.0100000000
--  012494    | Ring Self-intersection[2337398.34333439 769953.294602811] | MULTIPOLYGON    |      146.361 |     146.361 | 146.360000000
--  008835    | Ring Self-intersection[2283068.78303047 749762.572845221] | MULTIPOLYGON    |        1.255 |       1.255 | 1.25000000000
--  355486    | Ring Self-intersection[2311354.49975289 831279.136517808] | MULTIPOLYGON    |       43.435 |      43.435 | 43.4300000000
--  028376    | Ring Self-intersection[2355770.44766621 801326.211843729] | MULTIPOLYGON    |        1.520 |       1.520 | 1.52000000000
--  002313    | Ring Self-intersection[2290029.74942347 810450.1292914]   | MULTIPOLYGON    |       26.476 |      26.476 | 26.4800000000
--  356829    | Ring Self-intersection[2257571.77267289 778545.708848387] | MULTIPOLYGON    |        1.008 |       1.008 | 1.01000000000
--  356876    | Ring Self-intersection[2339432.27725863 822178.22230497]  | MULTIPOLYGON    |      135.818 |     135.818 | 135.820000000