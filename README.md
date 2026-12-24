# Global Energy Transition: Pakistan vs India vs Bangladesh

A MySQL and Power BI analysis of 20 years of global energy data (2000–2020), focused on how renewable and fossil electricity, access to electricity and CO₂ emissions changed in Pakistan, India and Bangladesh compared with the rest of the world.

## Business questions

1. How has the world's electricity mix (renewables, fossil fuels, nuclear) changed between 2000 and 2020?
2. Which countries generate the most renewable electricity?
3. How do Pakistan, India and Bangladesh compare on renewable share, fossil dependence, access to electricity and CO₂ emissions?

## Dataset

**Global Data on Sustainable Energy (2000–2020)**, Kaggle: [kaggle.com/datasets/anshtanwar/global-data-on-sustainable-energy](https://www.kaggle.com/datasets/anshtanwar/global-data-on-sustainable-energy)

- 3,649 rows, 21 columns, 176 countries, one row per country per year
- Source indicators: electricity generation by source (TWh), renewable share of energy, access to electricity and clean cooking, CO₂ emissions, GDP per capita and others

The raw CSV is not included in this repository. Download it from Kaggle to reproduce the analysis.

**Attribution:** dataset by [anshtanwar on Kaggle](https://www.kaggle.com/datasets/anshtanwar/global-data-on-sustainable-energy), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes made: cleaned in MySQL (data types, missing values, formatted numbers) and extended with calculated fields (total electricity, renewables and fossil share of electricity) for analysis and visualisation.

## Tools

MySQL 8.0 (MySQL Workbench), Power BI Desktop, DAX

## Process

1. **Staging:** loaded the CSV into a text-only staging table so the import could not fail on blank cells.
2. **Cleaning:** converted columns to proper data types, turned empty cells into real `NULL` values and fixed formatted numbers such as `2,239` in the density column.
3. **Quality checks:** measured the percentage of missing values per column and checked which years were missing for the three focus countries.
4. **Reporting view:** created the view `vw_energy` with calculated fields: total electricity, renewables share of electricity, fossil share of electricity and a focus-group flag.
5. **Analysis:** wrote 8 queries (A–H) covering the world electricity mix, top renewable producers, the three-country comparison, Pakistan's world rank (window function `RANK`), year-on-year change (window function `LAG`) and gains in access to electricity.
6. **Dashboard:** built a 2-page Power BI report on the view, with DAX measures and written insights.

## Dashboard

### Page 1: Global overview
![Global overview](images/dashboard-page1-global-overview.png)

### Page 2: Pakistan vs India vs Bangladesh
![Pakistan vs India vs Bangladesh](images/dashboard-page2-pakistan-india-bangladesh.png)

### DAX measures used

```
Renewables Share of Elec % = AVERAGE(vw_energy[renewables_share_of_electricity_pct]) / 100
Fossil Share of Elec % = AVERAGE(vw_energy[fossil_share_of_electricity_pct]) / 100
Avg Access % = AVERAGE(vw_energy[access_electricity_pct]) / 100
CO2 Index =
VAR BaseValue =
    CALCULATE(
        SUM(vw_energy[co2_emissions_kt]),
        vw_energy[year] = 2000,
        ALLEXCEPT(vw_energy, vw_energy[country])
    )
RETURN
    DIVIDE(SUM(vw_energy[co2_emissions_kt]), BaseValue) * 100
```

## Key findings

**Global**
- World renewable electricity grew from about 2,560 TWh in 2000 to about 6,970 TWh in 2020, lifting its share of electricity from about 19% to about 30%. Fossil generation still rose, from about 8,500 to about 14,400 TWh.
- China generated about 2,185 TWh of renewable electricity in 2020, about 31% of the total. China, the US and Brazil together produced about 51%.
- 53 countries still had under 90% access to electricity in 2020.

**Pakistan vs India vs Bangladesh**
- Pakistan has the highest renewables share of electricity: 28.1% in 2000 and 31.2% in 2020, versus India (14.0% to 20.2%) and Bangladesh (6.3% to 1.7%).
- Pakistan's fossil share fell from 71.3% to 61.8%, while Bangladesh's rose from 93.7% to 98.3%.
- Access to electricity in this dataset: Pakistan 70.3% to 75.4%, India 58.7% to 99.0%, Bangladesh 32.0% to 96.2%.
- CO₂ emissions between 2000 and 2019 rose about 94% in Pakistan, 162% in India and 319% in Bangladesh.

## Data decisions and limitations

- Three columns are mostly empty (about 59%, 57% and 25% missing) and are left out of the report.
- Missing nuclear output is treated as 0 when totalling electricity, because a blank means the country has no nuclear plants.
- CO₂ emissions are missing for 2020 in the source, so the CO₂ chart ends in 2019. One country has no 2020 row, so 2020 views cover 175 countries.
- Average access to electricity is a simple average across countries, not weighted by population.
- All figures reflect this dataset and may differ from other published sources. Pakistan's access-to-electricity values in particular should be cross-checked before being relied on.

## Repository structure

```
├── README.md
├── sql/
│   └── energy_project.sql
├── powerbi/
│   └── Global_Energy_Transition.pbix
└── images/
    ├── dashboard-page1-global-overview.png
    └── dashboard-page2-pakistan-india-bangladesh.png
```

## How to reproduce

1. Download the dataset from Kaggle and replace the first line of the CSV with the header line given in step 2 of `sql/energy_project.sql`.
2. Run the script in `sql/energy_project.sql` in MySQL Workbench, importing the CSV into `energy_staging` with the Table Data Import Wizard at the marked step.
3. Open `powerbi/Global_Energy_Transition.pbix`, or export `vw_energy` to CSV and rebuild the report from it.

## Author

**Pirthvi Raj**, BBA graduate (Enterprise Management), Karachi, Pakistan
[LinkedIn](https://www.linkedin.com/in/raj-pirthvi) | [GitHub](https://github.com/pirthviraj782-max)
