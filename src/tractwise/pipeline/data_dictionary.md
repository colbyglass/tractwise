# Nash County — Data Notes (draft for the data dictionary)

## Sources
- parcels: PARCELSPRODUCT.shp (Parcels.zip) — see data/raw/nash/parcels/README.md
  - NONPARCELSPRODUCT.shp in the same zip: non-parcel areas, not yet examined
- tax: TaxDataFile.csv + Column_Definitions.txt (taxdatafile.zip) — see data/raw/nash/tax/README.md
- sales_countydesk: third-party copy of Nash sales, 2024–2026 — see data/raw/nash/sales_countydesk/README.md

## Loading notes
- PARCELSPRODUCT: EPSG:2264, but the .prj has no EPSG code; SRID set by hand (-s 2264). UTF-8.
  Loaded with shp2pgsql into scratch.parcelsproduct.
- TaxDataFile: ASCII, CRLF line endings, tilde-delimited, no line break after the last row
  (wc -l = row count). Loaded with \copy into scratch.taxdata.
- Loaded with FORMAT csv: blanks load as NULL; all 82 quotes wrap whole fields (legal1).
- Staging tables are all text (taxdata); types applied in the typed tables.

## Findings

### How the two county files line up
- 56,275 parcels with a tax_parid, each matching exactly one tax record
  + 117 polygons with no tax_parid = 56,392 PARCELSPRODUCT features
- 56,275 tax records matching a polygon
  + 60 tax records with no polygon = 56,335 TaxDataFile rows
- The 117 polygons with no tax_parid: 105 with gis_parid = '000000' (a placeholder),
  8 with no gis_parid, 4 with a real gis_parid. No attributes. Mostly the Nash portions of
  cross-county parcels taxed by neighboring counties, plus slivers, deed gaps, unknown-owner
  pieces and recent plats awaiting tax accounts (checked in QGIS, 2026-12-13)
- The 60 tax records with no polygon: mostly building-only accounts on leased land and
solar farm lease accounts (O-Other 46, D-Dwelling 6, V-Vacant 4, C-Commercial 3, E-Exempt 1)

### IDs
- tax_parid: 6 digits with leading zeros, unique, same format as County Desk
- gis_parid = tax_parid wherever both are present
- TaxDataFile has only TAX_PARID and TAX_PIN (no GIS IDs)
- tax_pin: unique; usually 12 characters, 11–15 overall; can end in letters
  - 'U' suffix (4,355 parcels) marks present-use value parcels: 98% agree with deferd_val > 0
  - 15 other suffix letters on ~118 parcels, likely sequence suffixes for multiple accounts
    at one location (meaning unconfirmed); a few two-letter suffixes ('UI', 'SF')
- GIS and tax PINs both present but different on 3,567 parcels: 3,338 are a missing 'U' in
  GIS; 229 are typos, remapping, stray leading characters, other suffixes
- With all trailing letters stripped, 97 base PINs are shared by 218 parcels (~0.4%)

### Sales
- Only the latest sale per parcel in both county files; County Desk is the only source of
  sales history found so far (2024–2026)
- salecode is "code-label" (e.g. 2-3 + Parcels, 3-$6 > in Excise Stamps, 99-Deed Stamps):
  the county's own sale validity classification
- Prices tied to deed stamps (e.g. 99-Deed Stamps) are upper bounds (stamps × 500)
- $0 sales with a sale date exist (e.g. multi-parcel and low-stamp codes)
- salecode uses ? to mean "unknown," the same as landtype
- salecode: 24 code-label values. Dated rows plus undated rows = 56,392, which matches the parcel count
- Blank and ? salecodes appear only on rows with no saledate
- 0-Valid (the assessor's qualified-sale flag) is last used 2025-07-21, probably the end of the 2027 revaluation's study period. 46% of its sales are $0.
- Codes 4 (Date Outside Study Period) and 17 (Date Outside of Study Period) are separate codes with nearly identical labels
- 662 saledates are the 1900-01-01 placeholder; 2 future dates (359831, 028760)
- Sale prices are mostly $0 before 2000 (prices weren't recorded); reliable from about 2010
- Since 2023: 6,257 priced 99-Deed Stamps and 220 0-Valid sales
- Recent kept sales (2023+, codes 0 and 99, priced) by proptype: D 5,025 · V 1,014 · C 217 · O 108 · A 101 · E 12
- Recent kept D-Dwelling sales by build timing: built before the sale year 4,009 ($250k median); built in the sale year 904 ($300k, new construction); built after the sale year 112 ($80k, lot sales)
- Multi-lot deals: the county records the full deal price on every parcel of the deed (min = max on all 17 deeds checked). 358 of 510 recent kept vacant subdivision sales are in multi-lot deeds
- Bulk deals about $20k–$56k per lot; small deals $35k–$150k per lot
- Every multi-lot deed shows one price and one code on all its parcels
- Bulk deeds include parcels that are no longer vacant (Hunter Hill: 154 parcels, 27 now with houses still showing the bulk price), and sometimes a vacant parcel without a subdivision name (probably a common area)
- Recent kept land prices: vacant acreage outside subdivisions $80,000 median ($15.9k/ac); agricultural $325,000 ($8.2k/ac); infill lots about $22–27k

### Values
- asmnt_yr = 2027; values appear to be revaluation values (source table PARCELS_REVAL)
- TaxDataFile exports float columns (landvalue, apr_val, etc.) in 6-significant-digit
  scientific notation at $1M+. Exact below $10M (values are rounded to $10, with 34
  exceptions); loses up to a few hundred dollars at $10M+
- PARCELSPRODUCT stores these values exactly

### Land use
- proptype: populated on all 56,275 tax-linked parcels; blank only on the 117 polygons
  with no tax_parid. D 35,011 · V 9,793 · A 4,090 · O 2,805 · C 2,475 · E 2,100 · I 1
- lndusecode holds only U: the present-use value flag, matching the U PIN suffix and deferd_val > 0. Not a land-use code
- landtype in PARCELSPRODUCT is code-label (A-Acreage, F-Front Foot, G-Gross, S-Square Foot); TaxDataFile has labels only
- Vacant parcels by landtype and subdivision: Gross in subdivision 1,325 (median 0.50 ac); Acreage in subdivision 683 (1.20 ac); Acreage not in subdivision 4,883 (2.51 ac); Front Foot/Gross not in subdivision 2,788 (~0.25 ac)

### Other columns
- Column_Definitions.txt numeric types show precision but not decimal places; checked
  against the data instead (decimal checks, 2026-12-13):
  - whole numbers only: c_sqft, r_sqft, landdepth, landdepth2, landwidth2
  - real fractions: deedacres, gis_acres (31,091 rows), r_story_ht (6,037), landwidth (11)
- 57 tax records have no acreage; 53 have a polygon, so acreage comes from the geometry;
  4 have no polygon, so acreage is unknown
- landtype: Acreage 29,680, Front Foot 21,254, Gross 5,174, Square Foot 162, ? 65
- Blank r_* fields on non-residential parcels mean "not applicable"
- legal1/legal2/legal3 split text mid-phrase
- Text values can have trailing spaces (legal1)
- Dates in TaxDataFile are MM/DD/YYYY text
- GIS_NOTES is cut to 254 characters in the shapefile (2,500 in the county database)
- PARCELSPRODUCT has every TaxDataFile column plus 16 GIS columns (gid, gis_parid, gis_pin, gis_notes, is_contain, feat_key, status, succeed_by, c_user, c_date, edit_user, edit_date, created_by, shape_leng, shape_area, geom)
- PARCELSPRODUCT dates (saledate, datadate) load as real dates; text widths are DBF field widths
- PARCELSPRODUCT: r_sqft, c_sqft and landwidth2 are whole numbers; r_story_ht has no values finer than tenths
- status is blank, succeed_by has no successors and is_contain is 0 on all parcels: the county doesn't use them in the published file
- 8 of 56,275 tax-linked polygons are invalid (ring self-intersection: 022498, 028376, 002313, 008835, 012494, 355486, 356829, 356876). ST_MakeValid repairs all 8 with no change in area; all match gis_acres

## Known limitations
- A parcel straddling the county line appears in Nash data only as an unidentified piece.
  The report can't cover it without the neighboring county's data.
- Tax records for leased buildings and solar leases have no polygon of their own.
- Per-lot prices from bulk deals can be overstated: lots resold since the deal no longer show that deed, so the parcel count is too low
- Bulk deeds can include common-area parcels, which slightly lowers the per-lot price
- sales has no primary key yet; rerunning 04 without rebuilding duplicates every sale

## Decisions
- parcels primary key: (county, tax_parid). sales references parcels and sale_codes
- parcels table built from PARCELSPRODUCT (attributes and geometry); 56,275 rows
- Excluded from parcels: all 117 polygons with no tax_parid
- TaxDataFile kept as a cross-check; its 60 records without polygons are excluded for now
- Value fields come from PARCELSPRODUCT (exact), not TaxDataFile
- Acreage calculated from geometry: ST_Area(geom) / 43560; deed acres kept for the report header
- IDs, codes, PINs and book/page numbers stay text
- Money columns: numeric(12,2), even where the source uses float
- Integer columns: c_sqft, r_sqft, landdepth, landdepth2, landwidth2 (confirmed on both files)
- Numeric columns: deedacres, gis_acres, landwidth; r_story_ht: numeric(3,1)
- tax_pin kept as a lookup field only; no joins on PINs; gis_pin dropped
- PIN lookup strips all trailing letters before matching; can return a short "pick one" list
- Deferral flag = deferd_val > 0
- Project 1 arm's-length filter: sale_code IN (0, 99) AND saleprice > 0 AND saledate IS NOT NULL. All other codes excluded; 19, 22, 4 and 17 have no meaningful recent sales
- Sale codes are per county: sale_codes is keyed on (county, code)
- Unknown codes found during a load are inserted as review with a warning
- sale_codes.label is the county's text, copied exactly (including truncation); note holds our reasoning
- County identifiers are lowercase (nash)
- proptype is the land-use field for Project 1 comp groups: D → homes; V and A → land; C, E, I → not used
- Comp groups (proposed): lot = vacant in a subdivision; land = vacant or agricultural, Acreage, not in a subdivision; infill = vacant Front Foot or Gross not in a subdivision, kept separate
- lndusecode is not used for land use; deferd_val > 0 stays the present-use flag
- Home comps: D-Dwelling with r_yr_built ≤ the sale year. Sales with the house built after the sale year go to the lot pool
- Lot comps are priced per deed: group by deedbook/deedpage, total price ÷ parcel count. Bulk deals (more than 1 parcel) and single-lot sales are reported separately
- Deed grouping comes first for all kept sales: deeds with more than one parcel become one deal row (total price, parcel count, price per parcel) and are excluded from per-parcel comps. The parcel count includes all parcel types still showing the deed
- All text columns are text, not varchar(n); source field widths aren't carried over
- Dropped from parcels: gid, gis_parid, gis_pin (already), shape_leng, shape_area, c_user, edit_user, created_by, status, succeed_by, is_contain, feat_key, c_date
- Kept: every other PARCELSPRODUCT column (70) plus county; the full list with types is the parcels table in sql/schema/draft_typed_tables.sql. Sale columns (deedbook, deedpage, saledate, saleprice, salecode) move to sales
- nbhd is a candidate comps similarity filter; tax_city a hint for zoning jurisdiction; datadate is the parcel layer date for the report
- Spatial index on parcels.geom (GiST)
- Final tables live in the core schema; 01_create_tables.sql drops and rebuilds it
- sales holds only rows with a usable sale date (not NULL, not 1900-01-01, not in the future); undated parcels have no sales row

## Cleaning rules (proposed)
- Empty strings → NULL, all columns (already true after the CSV load; kept as a safeguard)
- Text columns: trim leading/trailing spaces
- Years: 0 → NULL
- saleprice: 0 with a saledate stays 0 (a $0 deed); 0 with no saledate → NULL
- Dates (TaxDataFile only): MM/DD/YYYY text → to_date. PARCELSPRODUCT dates are already typed
- ml_c_st_z: drop the trailing "-" when there's no ZIP+4
- landtype: ? → NULL
- bldg_type: '0' → NULL
- gis_parid = '000000' → NULL
- salecode → sale_code (int, split_part(salecode, '-', 1)::int) in sales; labels live in sale_codes. ? → NULL
- saledate 1900-01-01 → NULL; saledate > load date → NULL
- Invalid geometries: ST_Multi(ST_CollectionExtract(ST_MakeValid(geom), 3)); valid shapes are left unchanged
- saleprice: 0 with no saledate → NULL

## Open questions
- Stretch: include code 2 sales through deed grouping?
- Optional: confirm 359831's real sale date from its deed
- Sales history: is County Desk usable in a public repo (terms of use)? Does the county's
  Historic folder hold older sales snapshots?
- Rerun on PARCELSPRODUCT: zeros as placeholders, landtype '?', bldg_type '0'
- Do deedacres and gis_acres ever differ?
- landwidth: what are the 11 values with real fractions?
- What's in NONPARCELSPRODUCT?
- What do the non-'U' PIN suffix letters mean? (low priority)
- Primary key for sales once multiple sales per parcel are possible (also needed for safe reruns)
- Confirm Nash County's official sale code definitions (especially code 8)
- What's in O-Other?
- Present-use rollback rule: confirm with the Nash tax office for the report flag
- How many parcels was each bulk deed really for? (Full parcel count query; County Desk history; Register of Deeds for a few large deeds.)
- Identify common-area parcels in bulk deeds (no subdivname? owner name like an HOA? small or odd shapes?)