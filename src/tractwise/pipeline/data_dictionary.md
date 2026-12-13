# Nash County — Data Notes (draft for the data dictionary)

## Sources
- parcels: PARCELSPRODUCT.shp — see data/raw/nash/parcels/README.md
- tax: TaxDataFile.csv — see data/raw/nash/tax/README.md
- sales_countydesk: third-party copy, 2024–2026

## Loading notes
- PARCELSPRODUCT: EPSG:2264, but the .prj has no EPSG code; SRID set by hand (-s 2264). UTF-8.
- TaxDataFile: ASCII, CRLF line endings, tilde-delimited, no line break after the last row
  (wc -l = row count).
- Loaded with FORMAT csv: blanks load as NULL; all 82 quotes wrap whole fields (legal1).
- Staging tables are all text; types applied in the typed tables.

## Findings
- TaxDataFile has 56,335 rows; PARCELSPRODUCT has 56,392 features (gap not yet explained)
- Only the latest sale per parcel in both county files
- asmnt_yr = 2027; values appear to be revaluation values (source table PARCELS_REVAL)
- tax_parid: 6 digits with leading zeros, same format as County Desk; matched across both
  tables in the joins tried so far
- tax_pin: 12 characters, can include letters (e.g. 287500368170U)
- salecode is "code-label" (e.g. 2-3 + Parcels, 3-$6 > in Excise Stamps, 99-Deed Stamps):
  the county's own sale validity classification
- Prices tied to deed stamps (e.g. 99-Deed Stamps) are upper bounds (stamps × 500)
- Column_Definitions.txt numeric types show precision but not decimal places; checked against
  the data instead
- 57 tax records have no acreage; 53 have a polygon, so acreage comes from the geometry; 4 have no polygon, so acreage is unknown
- landtype: Acreage 29,680, Front Foot 21,254, Gross 5,174, Square Foot 162, ? 65
- Blank r_* fields on non-residential parcels mean "not applicable"
- legal1/legal2/legal3 split text mid-phrase
- Text values can have trailing spaces (legal1)
- Tax records without polygons: mostly building-only accounts on leased land
- Tax records without polygons: 60. Includes building-only accounts on leased land and solar farm lease accounts
- TaxDataFile exports float columns (landvalue, apr_val, etc.) in 6-significant-digit scientific notation at $1M+. Exact below $10M (values are rounded to $10, with 34 exceptions); loses up to a few hundred dollars at $10M+
- PARCELSPRODUCT stores these values exactly

## Decisions
- Join key for tax data: tax_parid (pending the ID investigation)
- Acreage calculated from geometry: ST_Area(geom) / 43560; deed acres kept for the report header
- IDs, codes and book/page numbers stay text
- Money columns: numeric(12,2), even where the source uses float
- Value fields come from parcelsproduct; the tax file covers only the 60 records without polygons
- parcels table built from PARCELSPRODUCT, attributes and geometry
- TaxDataFile kept as a cross-check; its 60 records without polygons (leased buildings, solar leases) are excluded from the parcels table for now

## Cleaning rules (proposed)
- Empty strings → NULL, all columns (already true after the CSV load; kept as a safeguard)
- Text columns: trim leading/trailing spaces
- Years: 0 → NULL
- saleprice: 0 with a saledate stays 0 (a $0 deed); 0 with no saledate → NULL
- Dates: MM/DD/YYYY text → to_date(col, 'MM/DD/YYYY')
- ml_c_st_z: drop the trailing "-" when there's no ZIP+4
- landtype: ? → NULL
- bldg_type: '0' → NULL

## Open questions
- What explains the 57-row gap between the parcels and the tax file? (anti-join)
- Is tax_parid unique in parcelsproduct? What do status / succeed_by mean?
- How do gis_parid and tax_parid relate?
- Do deedacres and gis_acres ever differ in the tax file?
- r_story_ht: are there quarter stories (numeric(3,1) or numeric(4,2))?
- Float value columns are exported in scientific notation at $1M+ and lose precision. Check against the shapefile values
