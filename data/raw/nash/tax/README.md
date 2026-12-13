# Nash County Parcels

- Source page: https://nashcountync.gov/193/GIS → "Downloads" link through SharePoint
- Download link: https://nashcounty.sharepoint.com/:f:/s/NashGIS/EunloJZgL7JOjqslY41AYCkBYW0TqEgslmYndyvrouHVCw
- File: taxdatafile.zip → Column_Definitions.txt (columns for db), README.txt (provided information on how to handle provided data), TaxDataFile.csv (contains all the tax data, along with headers, used to populate the Nash County Parcel data)
- Downloaded: 2026-12-12
- County data date: 2026-12-11 (DBF_DATE_LAST_UPDATE)
- Updates: appears to be regenerated nightly (observed, not documented by the county)
- Rows: 56335
- Dates in TaxDataFile are MM/DD/YYYY text; converted with to_date
- Some LEGAL1 values are wrapped in double quotes with trailing spaces; stripped with btrim