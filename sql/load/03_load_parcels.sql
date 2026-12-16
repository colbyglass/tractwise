-- Loads cleaned Nash parcels into core.parcels
-- Run from the repo root, after 01_create_tables.sql and 02_load_sale_codes.sql
-- The load prints 8 NOTICE lines (the known invalid geometries) before repairing them
-- Cleaning rules: src/tractwise/pipeline/data_dictionary.md

INSERT INTO core.parcels (
    -- Keys
    county,
    tax_parid,
    -- ID(s)
    tax_pin,
    -- Owner
    ownercode,
    owner1,
    owner2,
    careof,
    mail_addr1,
    mail_addr2,
    ml_c_st_z,
    -- Location
    phys_addr,
    descriploc,
    township,
    tax_city,
    tax_fire,
    taxdist,
    nbhd,
    -- Legal and plat
    legal1,
    legal2,
    legal3,
    platbook,
    platpage,
    subdivname,
    subsection,
    sublot,
    mapnotes,
    gis_notes,
    -- Land
    proptype,
    landtype,
    deedacres,
    gis_acres,
    landwidth,
    landdepth,
    landwidth2,
    landdepth2,
    -- Values
    landvalue,
    res_b_val,
    com_b_val,
    oby_val,
    tot_b_val,
    apr_val,
    deferd_val,
    asm_val,
    exempt_val,
    taxableval,
    asmnt_yr,
    exemptstat,
    -- Residential building
    bldg_type,
    r_attic,
    r_basement,
    r_heating,
    r_heatfuel,
    r_system,
    r_s_style,
    r_s_type,
    r_yr_built,
    r_eff_yr,
    r_remod_yr,
    r_rooms,
    r_bedrooms,
    r_fullbath,
    r_halfbath,
    r_sqft,
    r_story_ht,
    -- Commercial and other buildings
    c_struct,
    c_yr_built,
    c_sqft,
    totalcards,
    -- Dates
    datadate,
    edit_date,
    -- Geometry
    geom
)
SELECT
    -- Keys
    'nash',
    NULLIF(btrim(tax_parid), ''),
    -- ID(s)
    NULLIF(btrim(tax_pin), ''),
    -- Owner
    NULLIF(btrim(ownercode), ''),
    NULLIF(btrim(owner1), ''),
    NULLIF(btrim(owner2), ''),
    NULLIF(btrim(careof), ''),
    NULLIF(btrim(mail_addr1), ''),
    NULLIF(btrim(mail_addr2), ''),
    NULLIF(rtrim(btrim(ml_c_st_z), '-'), ''),
    -- Location
    NULLIF(btrim(phys_addr), ''),
    NULLIF(btrim(descriploc), ''),
    NULLIF(btrim(township), ''),
    NULLIF(btrim(tax_city), ''),
    NULLIF(btrim(tax_fire), ''),
    NULLIF(btrim(taxdist), ''),
    NULLIF(btrim(nbhd), ''),
    -- Legal and plat
    NULLIF(btrim(legal1), ''),
    NULLIF(btrim(legal2), ''),
    NULLIF(btrim(legal3), ''),
    NULLIF(btrim(platbook), ''),
    NULLIF(btrim(platpage), ''),
    NULLIF(btrim(subdivname), ''),
    NULLIF(btrim(subsection), ''),
    NULLIF(btrim(sublot), ''),
    NULLIF(btrim(mapnotes), ''),
    NULLIF(btrim(gis_notes), ''),
    -- Land
    NULLIF(btrim(proptype), ''),
    NULLIF(NULLIF(btrim(landtype), ''), '?'),
    deedacres,
    gis_acres,
    landwidth,
    landdepth,
    landwidth2::INTEGER,
    landdepth2,
    -- Values
    landvalue::NUMERIC(12,2),
    res_b_val::NUMERIC(12,2),
    com_b_val::NUMERIC(12,2),
    oby_val::NUMERIC(12,2),
    tot_b_val::NUMERIC(12,2),
    apr_val::NUMERIC(12,2),
    deferd_val::NUMERIC(12,2),
    asm_val::NUMERIC(12,2),
    exempt_val::NUMERIC(12,2),
    taxableval::NUMERIC(12,2),
    NULLIF(asmnt_yr, 0),
    NULLIF(btrim(exemptstat), ''),
    -- Residential building
    NULLIF(NULLIF(btrim(bldg_type), ''), '0'),
    NULLIF(btrim(r_attic), ''),
    NULLIF(btrim(r_basement), ''),
    NULLIF(btrim(r_heating), ''),
    NULLIF(btrim(r_heatfuel), ''),
    NULLIF(btrim(r_system), ''),
    NULLIF(btrim(r_s_style), ''),
    NULLIF(btrim(r_s_type), ''),
    NULLIF(r_yr_built, 0),
    NULLIF(r_eff_yr, 0),
    NULLIF(r_remod_yr, 0),
    r_rooms,
    r_bedrooms,
    r_fullbath,
    r_halfbath,
    r_sqft::INTEGER,
    r_story_ht::NUMERIC(3,1),
    -- Commercial and other buildings
    NULLIF(btrim(c_struct), ''),
    NULLIF(c_yr_built, 0),
    c_sqft::INTEGER,
    totalcards,
    -- Dates
    datadate,
    edit_date,
    -- Geometry
    CASE WHEN ST_IsValid(geom) THEN geom
     ELSE ST_Multi(ST_CollectionExtract(ST_MakeValid(geom), 3))
    END
FROM scratch.parcelsproduct
WHERE NULLIF(btrim(tax_parid), '') IS NOT NULL;