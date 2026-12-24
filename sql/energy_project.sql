-- =====================================================================
-- PROJECT: Global Energy Transition - Pakistan vs. the World
-- DATA:    Kaggle "Global Data on Sustainable Energy (2000-2020)"
-- TOOL:    MySQL Workbench 8.0 (server must be MySQL 8.0 for window functions)
-- Run each numbered block on its own: select it, then press Ctrl+Shift+Enter
-- (runs only the selection). Or run the whole file with Ctrl+Shift+Enter.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. CHECK YOUR SERVER VERSION (should start with 8)
-- ---------------------------------------------------------------------
SELECT VERSION();


-- ---------------------------------------------------------------------
-- 1. CREATE THE DATABASE
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS energy_project CHARACTER SET utf8mb4;
USE energy_project;


-- ---------------------------------------------------------------------
-- 2. STAGING TABLE (everything is text, so the import never fails)
-- The column names match the new header line you paste into the CSV.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS energy_staging;
CREATE TABLE energy_staging (
    country                        VARCHAR(60),
    year                           VARCHAR(10),
    access_electricity_pct         VARCHAR(30),
    access_clean_cooking_pct       VARCHAR(30),
    renew_capacity_per_capita      VARCHAR(30),
    financial_flows_usd            VARCHAR(30),
    renewable_share_pct            VARCHAR(30),
    elec_fossil_twh                VARCHAR(30),
    elec_nuclear_twh               VARCHAR(30),
    elec_renewables_twh            VARCHAR(30),
    low_carbon_elec_pct            VARCHAR(30),
    primary_energy_kwh_per_person  VARCHAR(30),
    energy_intensity_mj_per_usd    VARCHAR(30),
    co2_emissions_kt               VARCHAR(30),
    renewables_pct_primary_energy  VARCHAR(30),
    gdp_growth_pct                 VARCHAR(30),
    gdp_per_capita                 VARCHAR(30),
    density_per_km2                VARCHAR(30),
    land_area_km2                  VARCHAR(30),
    latitude                       VARCHAR(30),
    longitude                      VARCHAR(30)
);

-- >>> NOW DO THE IMPORT WITH THE WIZARD, THEN RUN 3. <<<
-- Before importing, replace the first line of the downloaded CSV with this header
-- (open the file in a text editor, save as UTF-8, e.g. energy_raw.csv):
-- country,year,access_electricity_pct,access_clean_cooking_pct,renew_capacity_per_capita,financial_flows_usd,renewable_share_pct,elec_fossil_twh,elec_nuclear_twh,elec_renewables_twh,low_carbon_elec_pct,primary_energy_kwh_per_person,energy_intensity_mj_per_usd,co2_emissions_kt,renewables_pct_primary_energy,gdp_growth_pct,gdp_per_capita,density_per_km2,land_area_km2,latitude,longitude
-- Then: right-click Tables > Table Data Import Wizard > use existing table
-- energy_project.energy_staging > tick "Truncate table before import".


-- ---------------------------------------------------------------------
-- 3. CHECK THE IMPORT
-- Expected: 3649 rows, 176 countries, years 2000 to 2020
-- ---------------------------------------------------------------------
SELECT COUNT(*)                AS total_rows,
       COUNT(DISTINCT country) AS countries,
       MIN(year)               AS first_year,
       MAX(year)               AS last_year
FROM energy_staging;

SELECT * FROM energy_staging LIMIT 5;


-- ---------------------------------------------------------------------
-- 4. CLEAN TABLE WITH PROPER DATA TYPES
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS energy_clean;
CREATE TABLE energy_clean (
    country                        VARCHAR(60) NOT NULL,
    year                           SMALLINT    NOT NULL,
    access_electricity_pct         DOUBLE NULL,
    access_clean_cooking_pct       DOUBLE NULL,
    renew_capacity_per_capita      DOUBLE NULL,
    financial_flows_usd            BIGINT NULL,
    renewable_share_pct            DOUBLE NULL,
    elec_fossil_twh                DOUBLE NULL,
    elec_nuclear_twh               DOUBLE NULL,
    elec_renewables_twh            DOUBLE NULL,
    low_carbon_elec_pct            DOUBLE NULL,
    primary_energy_kwh_per_person  DOUBLE NULL,
    energy_intensity_mj_per_usd    DOUBLE NULL,
    co2_emissions_kt               DOUBLE NULL,
    renewables_pct_primary_energy  DOUBLE NULL,
    gdp_growth_pct                 DOUBLE NULL,
    gdp_per_capita                 DOUBLE NULL,
    density_per_km2                DOUBLE NULL,
    land_area_km2                  DOUBLE NULL,
    latitude                       DOUBLE NULL,
    longitude                      DOUBLE NULL,
    PRIMARY KEY (country, year)
);

-- Cleaning rules used here:
--   * TRIM removes stray spaces
--   * NULLIF(..., '') turns empty text into a real NULL (missing value)
--   * REPLACE(..., ',', '') fixes numbers like "2,239" in the density column
--   * REPLACE(..., '\r', '') removes a hidden line-break character on the last column
INSERT INTO energy_clean
SELECT
    TRIM(country),
    CAST(TRIM(year) AS UNSIGNED),
    NULLIF(TRIM(access_electricity_pct), ''),
    NULLIF(TRIM(access_clean_cooking_pct), ''),
    NULLIF(TRIM(renew_capacity_per_capita), ''),
    NULLIF(TRIM(financial_flows_usd), ''),
    NULLIF(TRIM(renewable_share_pct), ''),
    NULLIF(TRIM(elec_fossil_twh), ''),
    NULLIF(TRIM(elec_nuclear_twh), ''),
    NULLIF(TRIM(elec_renewables_twh), ''),
    NULLIF(TRIM(low_carbon_elec_pct), ''),
    NULLIF(TRIM(primary_energy_kwh_per_person), ''),
    NULLIF(TRIM(energy_intensity_mj_per_usd), ''),
    NULLIF(TRIM(co2_emissions_kt), ''),
    NULLIF(TRIM(renewables_pct_primary_energy), ''),
    NULLIF(TRIM(gdp_growth_pct), ''),
    NULLIF(TRIM(gdp_per_capita), ''),
    NULLIF(REPLACE(TRIM(density_per_km2), ',', ''), ''),
    NULLIF(TRIM(land_area_km2), ''),
    NULLIF(TRIM(latitude), ''),
    NULLIF(TRIM(REPLACE(longitude, '\r', '')), '')
FROM energy_staging;

-- Must match step 3: 3649 rows
SELECT COUNT(*) AS rows_in_clean_table FROM energy_clean;


-- ---------------------------------------------------------------------
-- 5. DATA QUALITY CHECK: % MISSING PER COLUMN
-- Use this for the "data cleaning notes" in your README.
-- Expected: renewables_pct_primary_energy ~58.6, financial_flows_usd ~57.2,
-- renew_capacity_per_capita ~25.5. Those three are NOT used in the report.
-- ---------------------------------------------------------------------
SELECT
    ROUND(100 * SUM(access_electricity_pct        IS NULL) / COUNT(*), 1) AS access_electricity_pct,
    ROUND(100 * SUM(access_clean_cooking_pct      IS NULL) / COUNT(*), 1) AS access_clean_cooking_pct,
    ROUND(100 * SUM(renew_capacity_per_capita     IS NULL) / COUNT(*), 1) AS renew_capacity_per_capita,
    ROUND(100 * SUM(financial_flows_usd           IS NULL) / COUNT(*), 1) AS financial_flows_usd,
    ROUND(100 * SUM(renewable_share_pct           IS NULL) / COUNT(*), 1) AS renewable_share_pct,
    ROUND(100 * SUM(elec_fossil_twh               IS NULL) / COUNT(*), 1) AS elec_fossil_twh,
    ROUND(100 * SUM(elec_nuclear_twh              IS NULL) / COUNT(*), 1) AS elec_nuclear_twh,
    ROUND(100 * SUM(elec_renewables_twh           IS NULL) / COUNT(*), 1) AS elec_renewables_twh,
    ROUND(100 * SUM(co2_emissions_kt              IS NULL) / COUNT(*), 1) AS co2_emissions_kt,
    ROUND(100 * SUM(renewables_pct_primary_energy IS NULL) / COUNT(*), 1) AS renewables_pct_primary_energy,
    ROUND(100 * SUM(gdp_per_capita                IS NULL) / COUNT(*), 1) AS gdp_per_capita
FROM energy_clean;

-- Which years are empty for Pakistan, India and Bangladesh?
SELECT country, year,
       access_electricity_pct IS NULL AS no_access_data,
       renewable_share_pct    IS NULL AS no_renewable_share,
       co2_emissions_kt       IS NULL AS no_co2,
       gdp_per_capita         IS NULL AS no_gdp
FROM energy_clean
WHERE country IN ('Pakistan', 'India', 'Bangladesh')
  AND (renewable_share_pct IS NULL OR co2_emissions_kt IS NULL
       OR access_electricity_pct IS NULL OR gdp_per_capita IS NULL)
ORDER BY country, year;


-- ---------------------------------------------------------------------
-- 6. THE VIEW YOU WILL CONNECT POWER BI TO
-- Decisions made here (mention them in your README):
--   * Missing nuclear output is treated as 0 when adding up total electricity
--     (a blank means the country has no nuclear plants).
--   * Columns that are mostly empty are left out of the view.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_energy AS
SELECT
    country,
    year,
    CASE WHEN country IN ('Pakistan', 'India', 'Bangladesh')
         THEN country ELSE 'Other countries' END                AS focus_group,
    access_electricity_pct,
    access_clean_cooking_pct,
    renewable_share_pct                                         AS renewable_share_final_energy_pct,
    elec_fossil_twh,
    COALESCE(elec_nuclear_twh, 0)                               AS elec_nuclear_twh,
    elec_renewables_twh,
    elec_fossil_twh + COALESCE(elec_nuclear_twh, 0) + elec_renewables_twh
                                                                AS total_electricity_twh,
    ROUND(100 * elec_renewables_twh /
          NULLIF(elec_fossil_twh + COALESCE(elec_nuclear_twh, 0) + elec_renewables_twh, 0), 2)
                                                                AS renewables_share_of_electricity_pct,
    ROUND(100 * elec_fossil_twh /
          NULLIF(elec_fossil_twh + COALESCE(elec_nuclear_twh, 0) + elec_renewables_twh, 0), 2)
                                                                AS fossil_share_of_electricity_pct,
    low_carbon_elec_pct,
    primary_energy_kwh_per_person,
    energy_intensity_mj_per_usd,
    co2_emissions_kt,
    gdp_growth_pct,
    gdp_per_capita,
    density_per_km2,
    land_area_km2,
    latitude,
    longitude
FROM energy_clean;

SELECT * FROM vw_energy WHERE country = 'Pakistan' ORDER BY year;
-- Check: Pakistan 2000 -> renewables 17.79 TWh, fossil 45.23 TWh,
--        renewables share of electricity about 28.1
--        Pakistan 2020 -> renewables 42.69 TWh, fossil 84.55 TWh,
--        renewables share of electricity about 31.2


-- =====================================================================
-- ANALYSIS QUERIES (these produce the insights for your dashboard)
-- =====================================================================

-- A. World electricity mix by year (sum of all countries in the data)
SELECT year,
       ROUND(SUM(elec_renewables_twh), 0) AS renewables_twh,
       ROUND(SUM(elec_fossil_twh), 0)     AS fossil_twh,
       ROUND(SUM(elec_nuclear_twh), 0)    AS nuclear_twh,
       ROUND(100 * SUM(elec_renewables_twh) /
             SUM(total_electricity_twh), 1) AS renewables_share_pct
FROM vw_energy
WHERE total_electricity_twh IS NOT NULL
GROUP BY year
ORDER BY year;

-- B. Top 10 countries by renewable electricity in 2020
SELECT country, elec_renewables_twh, renewables_share_of_electricity_pct
FROM vw_energy
WHERE year = 2020 AND elec_renewables_twh IS NOT NULL
ORDER BY elec_renewables_twh DESC
LIMIT 10;

-- C. Pakistan vs India vs Bangladesh, year by year
SELECT country, year,
       access_electricity_pct,
       elec_renewables_twh,
       elec_fossil_twh,
       renewables_share_of_electricity_pct,
       fossil_share_of_electricity_pct,
       co2_emissions_kt,
       gdp_per_capita
FROM vw_energy
WHERE country IN ('Pakistan', 'India', 'Bangladesh')
ORDER BY country, year;

-- D. Pakistan's world rank for renewable electricity (2000, 2010, 2020)
SELECT country, year, elec_renewables_twh, rnk
FROM (
    SELECT country, year, elec_renewables_twh,
           RANK() OVER (PARTITION BY year ORDER BY elec_renewables_twh DESC) AS rnk
    FROM energy_clean
    WHERE elec_renewables_twh IS NOT NULL
) ranked
WHERE country = 'Pakistan' AND year IN (2000, 2010, 2020);

-- E. Biggest gains in access to electricity, 2000 to 2020
SELECT a.country,
       ROUND(a.access_electricity_pct, 1) AS access_2000,
       ROUND(b.access_electricity_pct, 1) AS access_2020,
       ROUND(b.access_electricity_pct - a.access_electricity_pct, 1) AS gain_points
FROM energy_clean a
JOIN energy_clean b
  ON a.country = b.country AND a.year = 2000 AND b.year = 2020
WHERE a.access_electricity_pct IS NOT NULL
  AND b.access_electricity_pct IS NOT NULL
ORDER BY gain_points DESC
LIMIT 10;

-- F. Fastest growth in renewables' share of electricity, 2000 to 2020
-- (only countries that generate at least 10 TWh, to avoid tiny systems)
SELECT a.country,
       a.renewables_share_of_electricity_pct AS share_2000,
       b.renewables_share_of_electricity_pct AS share_2020,
       ROUND(b.renewables_share_of_electricity_pct -
             a.renewables_share_of_electricity_pct, 1) AS change_points
FROM vw_energy a
JOIN vw_energy b
  ON a.country = b.country AND a.year = 2000 AND b.year = 2020
WHERE a.renewables_share_of_electricity_pct IS NOT NULL
  AND b.renewables_share_of_electricity_pct IS NOT NULL
  AND b.total_electricity_twh >= 10
ORDER BY change_points DESC
LIMIT 10;

-- G. Pakistan year-on-year change in renewable and fossil electricity
SELECT year,
       elec_renewables_twh,
       ROUND(elec_renewables_twh - LAG(elec_renewables_twh) OVER (ORDER BY year), 2) AS renewables_change_twh,
       elec_fossil_twh,
       ROUND(elec_fossil_twh - LAG(elec_fossil_twh) OVER (ORDER BY year), 2)         AS fossil_change_twh
FROM energy_clean
WHERE country = 'Pakistan'
ORDER BY year;

-- H. Countries that still lack access to electricity in 2020 (below 90%)
SELECT country, ROUND(access_electricity_pct, 1) AS access_pct
FROM energy_clean
WHERE year = 2020 AND access_electricity_pct < 90
ORDER BY access_pct;
