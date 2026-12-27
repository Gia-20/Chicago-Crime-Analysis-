# Chicago Crime Analysis

An end-to-end analysis of **646,771 reported crimes in Chicago (2024 to 2026)**. The data is stored and queried in **MySQL**, then pulled into **Python (pandas + matplotlib)** to build the visualizations below.

**Interactive dashboard:** [Chicago Crime Rates by Community Area on Tableau Public](https://public.tableau.com/app/profile/geetanjali.angati/viz/ChicagoCrimeRatesbyCommunityArea/ChicagoCrimeRates). It has a map of all 77 community areas colored by crime rate and a ranked bar chart, and you can hover over any area to see its numbers.

The analysis answers six questions:

1. Which types of crime are most common?
2. How is crime volume changing year over year?
3. Which crimes actually lead to arrests?
4. What time of day do crimes happen?
5. Which police districts see the most crime?
6. Which neighborhoods have the highest crime **rates** once population is taken into account?

---

## Key Findings

### 1. Theft and battery make up about 41% of all reported crime

Theft (148,236 incidents) and battery (116,602) together account for roughly 41% of the 646,771 records. Adding criminal damage, assault, and motor vehicle theft brings the top five to about 69% of all incidents. Crime types beyond the top dozen are a very small share of the total.

![Crime counts by type](crime_by_type.png)

### 2. Reported crime fell about 8% from 2024 to 2025

There were 257,392 incidents in 2024 and 235,958 in 2025, a decrease of 8.3%. The 2026 figure (153,421) covers only part of the year, because the data was exported in early September 2026, so it is **not** directly comparable to the full years.

![Crime trend by year](crime_by_year.png)

### 3. Arrest rates vary enormously by crime type

Arrest rates range from about 2% to about 96% depending on the crime.

- **Highest:** concealed carry license violations, narcotics, gambling, liquor law violations, prostitution, public indecency, and interference with a public officer are all above 90%. Weapons violations are around 70%.
- **Lowest among high-volume crimes:** theft (8.1%), motor vehicle theft (3.3%), deceptive practice (3.1%), criminal damage (4.2%), and burglary (4.5%).
- Battery, the second most common crime, has an arrest rate of 18.4%.

One possible explanation is that offenses usually detected through police action (drugs, weapons, licensing) lead to an arrest on the spot, while offenses usually reported after the offender has left (theft, burglary, fraud) rarely do. This is a hypothesis suggested by the pattern, not something this analysis tests.

![Arrest rate by crime type](arrest_rate_by_type.png)

### 4. Crime is lowest around 5 AM and highest at midnight

Reported incidents bottom out at 5 AM (12,016), climb through the morning, and stay high through the afternoon, at roughly 34,000 to 35,000 per hour between 3 PM and 6 PM. The single highest hour is midnight (43,934), followed by noon (36,879) and 3 PM (35,067). The midnight and noon spikes may be partly recording artifacts (see Limitations).

![Crimes by hour of day](crime_by_hour.png)

### 5. Districts 8 and 12 have the most reported incidents

District 8 (41,771) and District 12 (41,265) lead, followed by District 6 (36,914), District 1 (36,895), and District 4 (35,049). These are raw counts and are not adjusted for district population or size.

![Top 10 districts by crime count](crime_by_district.png)

### 6. Per resident, crime rates differ about 13 times between neighborhoods

Raw counts favor big neighborhoods, so I joined the crime data with population estimates for Chicago's 77 community areas and calculated reported crimes per 1,000 residents per year (2024 to 2025 average).

- **Citywide rate:** about 93 reported crimes per 1,000 residents per year. 36 of the 77 areas are above it.
- **Highest:** Fuller Park (316), Englewood (238), the Loop (233), West Garfield Park (216), and Greater Grand Crossing (216).
- **Lowest:** Forest Glen (24), Edison Park (24), Mount Greenwood (28), Norwood Park (30), and Jefferson Park (36).
- **Rates change the ranking.** Austin has the most reported crimes of any area (24,602 over two years), but it is also the most populous, so it ranks 25th by rate. Fuller Park ranks 72nd by raw count but 1st by rate.
- **The Loop is a special case.** It has about 38,000 residents but far more daily workers and visitors, so a per-resident rate overstates the risk to any one person there.

![Crime rate by community area](crime_rate_by_area.png)

The full table for all 77 areas is in `crime_rate_by_community_area.csv`. You can also explore it as a map in the [Tableau dashboard](https://public.tableau.com/app/profile/geetanjali.angati/viz/ChicagoCrimeRatesbyCommunityArea/ChicagoCrimeRates).

---

## Limitations

- **2026 is a partial year.** The 2024 to 2025 comparison is the only like-for-like yearly comparison here, and two full years is a short window for calling anything a trend.
- **These are reported crimes.** Counts reflect what was reported and recorded, not necessarily everything that happened.
- **Raw counts, not rates (Findings 1 to 5).** District comparisons do not account for population, area, or foot traffic, so a higher count does not mean a higher per-person risk. Finding 6 adjusts for population at the community area level.
- **Population is an estimate and counts residents only.** Population comes from the city's ACS 5-year estimates (released 2023), which the city calculates by apportioning census tracts to community areas. Residents are not the only people present, so areas with many commuters or visitors (the Loop, Near North Side) look worse per resident than they would per person present.
- **Small populations make rates jumpy.** Fuller Park has about 2,200 residents, so a small change in incidents moves its rate a lot.
- **The midnight and noon spikes may be artifacts.** When the exact time of an incident is unknown, records are often logged with a default time such as midnight or noon, which can inflate those hours. Midnight (43,934) is far above the neighboring hours (25,459 at 11 PM), which fits that pattern. This should be verified before drawing conclusions about late-night or midday crime.
- **Arrest rate is an association.** The explanation offered in Finding 3 is a hypothesis. The `Arrest` field also records whether an arrest was made, not whether it led to a conviction.

---

## Data

- **Source:** [City of Chicago Data Portal, "Crimes - 2001 to Present"](https://data.cityofchicago.org)
- **Extracted:** September 8, 2026, filtered to 2024 onward
- **Community area boundaries:** [City of Chicago Data Portal, "Boundaries - Community Areas"](https://data.cityofchicago.org/d/igwz-8jzy), used for the Tableau map. The crime rate results were joined onto the boundaries by community area name.
- **Population:** [City of Chicago Data Portal, "ACS 5 Year Data by Community Area"](https://data.cityofchicago.org/d/t68z-cikk), total population for each of the 77 community areas (ACS released 2023)
- **Size:** 646,771 rows, 22 columns (case number, date, block, IUCR code, primary type, description, location description, arrest flag, domestic flag, beat, district, ward, community area, FBI code, coordinates, and more)

The raw CSV (about 183 MB) is not included in this repository because it exceeds GitHub's 100 MB file limit. It is listed in `.gitignore`. See "How to Reproduce" below to download it yourself.

---

## Methods

1. **Database setup.** Created a MySQL database (`chicago_crime`) and a `crimes` table matching the dataset's columns, then loaded the CSV with MySQL Workbench's Table Data Import Wizard.
2. **Exploration in SQL.** Wrote queries using `GROUP BY`, aggregate functions (`COUNT`, `SUM`), conditional aggregation with `CASE WHEN`, date parsing with `STR_TO_DATE` and `HOUR`, `NULL` filtering, and `ORDER BY ... LIMIT`.
3. **Analysis and visualization in Python.** `analysis.py` connects to MySQL with `mysql-connector-python`, loads each query result into a pandas DataFrame, plots it with matplotlib, and saves the chart as a PNG.
4. **Crime rates by neighborhood.** Built a `community_areas` lookup table (area number to name) and an `area_population` table, then used `JOIN` and `LEFT JOIN` to calculate crimes per 1,000 residents for each community area. `crime_rate_by_area.py` runs this query, saves the results as a CSV, and draws the chart. The SQL is in `community_area_rates.sql`.

### Data handling notes

- Dates are stored as text in the table and converted inside the query with `STR_TO_DATE`.
- The `Arrest` field is stored as the text values `'true'` / `'false'`, so arrest counts use `CASE WHEN`.
- The district query excludes rows with no district recorded.

### Example query: arrest rate by crime type

```sql
SELECT Primary_Type,
       COUNT(*) AS total_crimes,
       SUM(CASE WHEN Arrest = 'true' THEN 1 ELSE 0 END) AS arrests,
       ROUND(SUM(CASE WHEN Arrest = 'true' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS arrest_rate_pct
FROM crimes
GROUP BY Primary_Type
ORDER BY arrest_rate_pct DESC;
```

---

## Tools

- MySQL 9.7 and MySQL Workbench
- Python 3.13 with pandas, matplotlib, and mysql-connector-python
- Tableau Public (dashboard)
- Git and GitHub

---

## Repository Contents

| File | Description |
|---|---|
| `analysis.py` | Connects to MySQL, runs the five analysis queries, and saves the charts |
| `Chicago-Crime-Analysis-.sql` | SQL written while building the database and exploring the data |
| `crime_by_type.png` | Crime counts by type |
| `crime_by_year.png` | Yearly crime trend |
| `arrest_rate_by_type.png` | Arrest rate by crime type |
| `crime_by_hour.png` | Crimes by hour of day |
| `crime_by_district.png` | Top 10 districts by crime count |
| `community_area_rates.sql` | Lookup and population tables, plus the crime rate query |
| `crime_rate_by_area.py` | Runs the crime rate query, saves the CSV, and draws the chart |
| `crime_rate_by_community_area.csv` | Crime rate results for all 77 community areas |
| `crime_rate_by_area.png` | Highest and lowest crime rates by community area |
| `ACS_5_Year_Data_by_Community_Area_20261219.csv` | Population source data from the City of Chicago |
| `chicago_crime_rates_map.geojson` | Community area boundaries with the crime rate results added, used for the Tableau map |

---

## How to Reproduce

1. **Get the data.** On the City of Chicago Data Portal, open "Crimes - 2001 to Present," filter the Date column to 2024 onward, and export as CSV.
2. **Set up MySQL.** Install MySQL, then run the `CREATE DATABASE` and `CREATE TABLE` statements at the top of `Chicago-Crime-Analysis-.sql`. The table uses lowercase column names with underscores (for example `primary_type` and `date_occurred`).
3. **Import the CSV** into the `crimes` table with MySQL Workbench's Table Data Import Wizard. The CSV columns are in the same order as the table, so each one lines up with its matching column (for example, `Date` goes into `date_occurred`).
4. **Install the Python libraries:**
   ```bash
   pip install pandas matplotlib mysql-connector-python
   ```
5. **Check the connection settings** (`host`, `user`, `database`) at the top of `analysis.py` to match your MySQL setup. The script prompts for your MySQL password when it runs, so no password is stored in the file.
6. **Run the script.** Each chart window pauses the script until you close it.
   ```bash
   python3 analysis.py
   ```
7. **For the crime rate analysis,** run `community_area_rates.sql` in MySQL Workbench, then run `python3 crime_rate_by_area.py`.

---

## Possible Next Steps

- Compare the same months across 2024, 2025, and 2026 to get a fair view of the 2026 trend.
- Break crime rates down by type (for example, violent crime vs. theft) for each community area.
- Map incidents using the latitude and longitude columns.

---

## Author

Geetanjali Angati
