-- =========================================================================
-- Column profiles: what values each column holds, on scratch.parcelsproduct
-- =========================================================================


-- === Step 1: salecode ===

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

-- count of suspisious dates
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

