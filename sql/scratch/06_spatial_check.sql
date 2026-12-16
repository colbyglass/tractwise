-- === spatial query checks ===


-- home sales within a mile of a parcel
-- 2026-12-15: comps 136, median_price 290000
WITH subject AS (
    SELECT geom
    FROM core.parcels
    WHERE county = 'nash' AND tax_parid = '002956'
)
SELECT COUNT(*)                                                 AS comps,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY s.saleprice) AS median_price
FROM subject
JOIN core.parcels    p ON ST_DWithin(p.geom, subject.geom, 5280)
JOIN core.sales      s ON s.county = p.county AND s.tax_parid = p.tax_parid
JOIN core.sale_codes c ON c.county = s.county AND c.code = s.sale_code
WHERE c.use_for_comps = 'keep'
  AND s.saleprice > 0
  AND s.saledate >= DATE '2023-01-01'
  AND p.proptype = 'D-Dwelling';

-- check if parcels_geom_idx is used
-- 2026-12-15: run, results below
EXPLAIN ANALYZE
WITH subject AS (
    SELECT geom
    FROM core.parcels
    WHERE county = 'nash' AND tax_parid = '002956'
)
SELECT COUNT(*)                                                 AS comps,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY s.saleprice) AS median_price
FROM subject
JOIN core.parcels    p ON ST_DWithin(p.geom, subject.geom, 5280)
JOIN core.sales      s ON s.county = p.county AND s.tax_parid = p.tax_parid
JOIN core.sale_codes c ON c.county = s.county AND c.code = s.sale_code
WHERE c.use_for_comps = 'keep'
  AND s.saleprice > 0
  AND s.saledate >= DATE '2023-01-01'
  AND p.proptype = 'D-Dwelling';
-- ---------------------------------
--  Aggregate  (cost=1462.27..1462.28 rows=1 width=16) (actual time=5.137..5.138 rows=1.00 loops=1)
--    Buffers: shared hit=1190
--    ->  Nested Loop  (cost=112.52..1462.26 rows=1 width=5) (actual time=1.884..5.105 rows=136.00 loops=1)
--          Buffers: shared hit=1190
--          ->  Hash Join  (cost=112.37..1461.37 rows=5 width=19) (actual time=1.880..5.021 rows=146.00 loops=1)
--                Hash Cond: ((s.county = p.county) AND (s.tax_parid = p.tax_parid))
--                Buffers: shared hit=898
--                ->  Seq Scan on sales s  (cost=0.00..1288.82 rows=8016 width=21) (actual time=0.004..2.735 rows=8677.00 loops=1)
--                      Filter: ((saleprice > '0'::numeric) AND (saledate >= '2023-01-01'::date))
--                      Rows Removed by Filter: 46778
--                      Buffers: shared hit=457
--                ->  Hash  (cost=111.86..111.86 rows=34 width=12) (actual time=1.775..1.775 rows=813.00 loops=1)
--                      Buckets: 1024  Batches: 1  Memory Usage: 43kB
--                      Buffers: shared hit=441
--                      ->  Nested Loop  (cost=0.69..111.86 rows=34 width=12) (actual time=0.025..1.698 rows=813.00 loops=1)
--                            Buffers: shared hit=441
--                            ->  Index Scan using parcels_pkey on parcels  (cost=0.29..8.31 rows=1 width=334) (actual time=0.005..0.005 rows=1.00 loops=1)
--                                  Index Cond: ((county = 'nash'::text) AND (tax_parid = '002956'::text))
--                                  Index Searches: 1
--                                  Buffers: shared hit=3
--                            ->  Index Scan using parcels_geom_idx on parcels p  (cost=0.40..103.52 rows=3 width=346) (actual time=0.018..1.641 rows=813.00 loops=1)
--                                  Index Cond: (geom && st_expand(parcels.geom, '5280'::double precision))
--                                  Filter: ((proptype = 'D-Dwelling'::text) AND st_dwithin(geom, parcels.geom, '5280'::double precision))
--                                  Rows Removed by Filter: 536
--                                  Index Searches: 1
--                                  Buffers: shared hit=438
--          ->  Index Scan using sale_codes_pkey on sale_codes c  (cost=0.15..0.18 rows=1 width=36) (actual time=0.000..0.000 rows=0.93 loops=146)
--                Index Cond: ((county = s.county) AND (code = s.sale_code))
--                Filter: (use_for_comps = 'keep'::text)
--                Rows Removed by Filter: 0
--                Index Searches: 146
--                Buffers: shared hit=292
--  Planning Time: 1.136 ms
--  Execution Time: 5.157 ms