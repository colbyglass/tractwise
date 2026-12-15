-- Drops and rebuilds core; everything in core can be rebuilt from raw files
-- Creates three tables: sale_codes, parcels, and sales
-- Creates spatial index with GiST for more efficient spatial queries
-- BEGIN/COMMIT to ensure data integrity so a partial database doesn't get created
BEGIN;

DROP SCHEMA IF EXISTS core CASCADE;
CREATE SCHEMA core;

CREATE TABLE core.sale_codes (
    county         TEXT        NOT NULL,
    code           INTEGER     NOT NULL,
    label          TEXT        NOT NULL,
    use_for_comps  TEXT        NOT NULL
                   CHECK (use_for_comps IN ('keep', 'exclude', 'review')),
    note           TEXT,
    PRIMARY KEY (county, code)
);

CREATE TABLE core.parcels (
    -- Keys
    county     TEXT NOT NULL
               CHECK (county = lower(county)),
    tax_parid  TEXT NOT NULL,
    -- ID(s)
    tax_pin    TEXT,
    -- Owner
    ownercode  TEXT,
    owner1     TEXT,
    owner2     TEXT,
    careof     TEXT,
    mail_addr1 TEXT,
    mail_addr2 TEXT,
    ml_c_st_z  TEXT,
    -- Location
    phys_addr  TEXT,
    descriploc TEXT,
    township   TEXT,
    tax_city   TEXT,
    tax_fire   TEXT,
    taxdist    TEXT,
    nbhd       TEXT,
    -- Legal and plat
    legal1     TEXT,
    legal2     TEXT,
    legal3     TEXT,
    platbook   TEXT,
    platpage   TEXT,
    subdivname TEXT,
    subsection TEXT,
    sublot     TEXT,
    mapnotes   TEXT,
    gis_notes  TEXT,
    -- Land
    proptype   TEXT,
    landtype   TEXT,
    deedacres  NUMERIC,
    gis_acres  NUMERIC,
    landwidth  NUMERIC,
    landdepth  INTEGER,
    landwidth2 INTEGER,
    landdepth2 INTEGER,
    -- Values
    landvalue  NUMERIC(12,2),
    res_b_val  NUMERIC(12,2),
    com_b_val  NUMERIC(12,2),
    oby_val    NUMERIC(12,2),
    tot_b_val  NUMERIC(12,2),
    apr_val    NUMERIC(12,2),
    deferd_val NUMERIC(12,2),
    asm_val    NUMERIC(12,2),
    exempt_val NUMERIC(12,2),
    taxableval NUMERIC(12,2),
    asmnt_yr   INTEGER,
    exemptstat TEXT,
    -- Residential building
    bldg_type  TEXT,
    r_attic    TEXT,
    r_basement TEXT,
    r_heating  TEXT,
    r_heatfuel TEXT,
    r_system   TEXT,
    r_s_style  TEXT,
    r_s_type   TEXT,
    r_yr_built INTEGER,
    r_eff_yr   INTEGER,
    r_remod_yr INTEGER,
    r_rooms    INTEGER,
    r_bedrooms INTEGER,
    r_fullbath INTEGER,
    r_halfbath INTEGER,
    r_sqft     INTEGER,
    r_story_ht NUMERIC(3,1),
    -- Commercial and other buildings
    c_struct   TEXT,
    c_yr_built INTEGER,
    c_sqft     INTEGER,
    totalcards INTEGER,
    -- Dates
    datadate   DATE,
    edit_date  DATE,
    -- Geometry
    geom       geometry(MultiPolygon, 2264) NOT NULL,
    PRIMARY KEY (county, tax_parid)
);

CREATE INDEX parcels_geom_idx ON core.parcels USING gist (geom);

CREATE TABLE core.sales (
    county     TEXT           NOT NULL,
    tax_parid  TEXT           NOT NULL,
    saledate   DATE,
    saleprice  NUMERIC(12,2),
    sale_code  INTEGER,
    deedbook   TEXT,
    deedpage   TEXT,
    FOREIGN KEY (county, sale_code) REFERENCES core.sale_codes (county, code),
    FOREIGN KEY (county, tax_parid) REFERENCES core.parcels (county, tax_parid)
);

COMMIT;