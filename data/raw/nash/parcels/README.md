# Nash County Parcels

- Source page: https://nashcountync.gov/193/GIS  → "Downloads" link through SharePoint
- Download link: <the downloads folder URL>
- File: Parcels.zip → PARCELSPRODUCT (parcels), NONPARCELSPRODUCT (non-parcel areas, not yet examined)
- Downloaded: 2026-12-12
- County data date: 2026-12-11 (DBF_DATE_LAST_UPDATE)
- Updates: appears to be regenerated nightly (observed, not documented by the county)
- Features: 56,392 (PARCELSPRODUCT)
- CRS: EPSG:2264 (NAD83 NC State Plane, US survey feet). The .prj has no EPSG code; set -s 2264 when loading.
- Encoding: UTF-8 (from .cpg)