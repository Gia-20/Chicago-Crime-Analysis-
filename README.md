# Chicago Crime Analysis

An analysis of 646,771 crimes reported in Chicago from 2024 to 2026. I loaded the data into MySQL, wrote SQL queries to answer questions about it, and used Python (pandas and matplotlib) to make the charts.

I picked this dataset because I live in Chicago and wanted to work with something bigger and messier than the small datasets we use in class. It ended up being a good way to practice SQL from scratch.

**Interactive dashboard:** I also made a [Tableau dashboard](https://public.tableau.com/app/profile/geetanjali.angati/viz/ChicagoCrimeRatesbyCommunityArea/ChicagoCrimeRates) with a map of all 77 community areas colored by crime rate and a ranked bar chart. You can hover over any area to see its numbers.

These are the questions I wanted to answer:

1. Which types of crime are most common?
2. Is crime going up or down?
3. Which crimes actually lead to arrests?
4. What time of day do crimes happen?
5. Which police districts have the most crime?
6. Which neighborhoods have the highest crime rates once you account for how many people live there?

## Findings

### 1. Theft and battery make up about 41% of all reported crime

There were 148,236 thefts and 116,602 batteries, which together are about 41% of the 646,771 records. If you add criminal damage, assault and motor vehicle theft, the top five types make up about 69% of everything. After the top dozen or so types, the rest are a very small share.

![Crime counts by type](crime_by_type.png)

### 2. Reported crime went down about 8% from 2024 to 2025

There were 257,392 incidents in 2024 and 235,958 in 2025, which is an 8.3% drop. 2026 shows 153,421, but that's only part of the year because I downloaded the data in early September 2026, so it can't be compared to the full years.

![Crime trend by year](crime_by_year.png)

### 3. Arrest rates are very different depending on the crime

Arrest rates go from about 2% to about 96%.

- Concealed carry license violations, narcotics, gambling, liquor law violations, prostitution, public indecency and interfering with a police officer all have arrest rates above 90%. Weapons violations are around 70%.
- Some of the most common crimes have the lowest rates: theft (8.1%), motor vehicle theft (3.3%), deceptive practice (3.1%), criminal damage (4.2%) and burglary (4.5%).
- Battery, the second most common crime, has an arrest rate of 18.4%.

My guess is that crimes the police find themselves (like drugs or weapons) usually end in an arrest right away, while crimes that get reported after the person is already gone (like theft or burglary) usually don't. I didn't test this, it's just what the pattern suggests.

![Arrest rate by crime type](arrest_rate_by_type.png)

### 4. Crime is lowest around 5 AM and highest at midnight

The fewest incidents happen at 5 AM (12,016). It goes up through the morning and stays high in the afternoon, around 34,000 to 35,000 an hour between 3 and 6 PM. The highest hour is midnight (43,934), then noon (36,879) and 3 PM (35,067). I think the midnight and noon numbers might be partly a recording issue (see Limitations).

![Crimes by hour of day](crime_by_hour.png)

### 5. Districts 8 and 12 have the most reported crime

District 8 (41,771) and District 12 (41,265) have the most, followed by District 6 (36,914), District 1 (36,895) and District 4 (35,049). These are just counts, so bigger or more populated districts will naturally have more.

![Top 10 districts by crime count](crime_by_district.png)

### 6. Crime rates per resident are about 13 times higher in some neighborhoods than others

Counts make big neighborhoods look worse, so I added population data for Chicago's 77 community areas and calculated reported crimes per 1,000 residents per year (using the 2024 and 2025 average).

- The citywide rate is about 93 crimes per 1,000 residents per year, and 36 of the 77 areas are above that.
- The highest rates are in Fuller Park (316), Englewood (238), the Loop (233), West Garfield Park (216) and Greater Grand Crossing (216).
- The lowest are Forest Glen (24), Edison Park (24), Mount Greenwood (28), Norwood Park (30) and Jefferson Park (36).
- Using rates changes the ranking a lot. Austin has the most crimes of any area (24,602 over two years), but it also has the most people, so it's only 25th by rate. Fuller Park is the opposite: 72nd by count but 1st by rate.
- The Loop is kind of a special case. Only about 38,000 people live there, but way more people work there or visit every day, so a rate based on residents makes it look more dangerous than it really is for any one person.

![Crime rate by community area](crime_rate_by_area.png)

The numbers for all 77 areas are in `crime_rate_by_community_area.csv`, and you can explore them on the map in the [Tableau dashboard](https://public.tableau.com/app/profile/geetanjali.angati/viz/ChicagoCrimeRatesbyCommunityArea/ChicagoCrimeRates).

## Limitations

- **2026 is only a partial year.** So 2024 vs 2025 is the only fair year-to-year comparison, and two years isn't really enough to call it a trend.
- **These are only reported crimes.** Not every crime gets reported, so the real numbers are probably higher.
- **Findings 1 to 5 use counts, not rates.** The district numbers don't account for population, size or how many people pass through, so a higher count doesn't mean it's more dangerous per person. Finding 6 fixes this for community areas.
- **Population is an estimate and only counts residents.** It comes from the city's ACS 5-year estimates (released 2023), which the city calculates by splitting census tracts into community areas. Places with lots of commuters or visitors, like the Loop and Near North Side, will look worse per resident than they actually are.
- **Small neighborhoods can have jumpy rates.** Fuller Park only has about 2,200 residents, so a few more or fewer crimes changes its rate a lot.
- **The midnight and noon spikes might not be real.** When the exact time of a crime isn't known, it's often recorded as midnight or noon. Midnight (43,934) is way higher than 11 PM (25,459), which makes me think that's happening here. I'd want to check this before saying anything about late-night crime.
- **The arrest pattern is just a pattern.** My explanation in finding 3 is a guess. Also, the `Arrest` column only says whether someone was arrested, not whether they were convicted.

## Data

- **Crimes:** [City of Chicago Data Portal, "Crimes - 2001 to Present"](https://data.cityofchicago.org), downloaded on September 8, 2026 and filtered to 2024 onward. 646,771 rows and 22 columns (date, crime type, location, arrest, district, community area, coordinates and more).
- **Population:** [City of Chicago Data Portal, "ACS 5 Year Data by Community Area"](https://data.cityofchicago.org/d/t68z-cikk), total population for each community area.
- **Map boundaries:** [City of Chicago Data Portal, "Boundaries - Community Areas"](https://data.cityofchicago.org/d/igwz-8jzy), used for the Tableau map. I joined the crime rates to the boundaries by community area name.

The crime CSV is about 183 MB, which is over GitHub's 100 MB limit, so it isn't in this repo (it's in `.gitignore`). The steps below explain how to download it.

## How I did it

1. **Set up the database.** I created a MySQL database called `chicago_crime` with a `crimes` table and imported the CSV using MySQL Workbench's import wizard.
2. **Wrote SQL queries.** I used `group by`, `count` and `sum`, `case when` to count arrests, `str_to_date` and `hour` to pull out the time of day, filtering out nulls, and `order by` with `limit`.
3. **Made the charts in Python.** `analysis.py` connects to MySQL, runs each query, loads the results into pandas and saves a matplotlib chart for each one.
4. **Calculated crime rates.** I made a small lookup table that matches community area numbers to names, plus a population table, and used `join` and `left join` to get crimes per 1,000 residents. `crime_rate_by_area.py` runs that query, saves the results and makes the chart. The SQL is in `community_area_rates.sql`.

A few things I had to work around:

- Dates are stored as text, so I convert them with `str_to_date` inside the queries.
- The `arrest` column is stored as the text `'true'` or `'false'`, so I count arrests with `case when`.
- The district query leaves out rows with no district.

Here's the query for arrest rates by crime type:

```sql
select primary_type,
       count(*) as total_crimes,
       sum(case when arrest = 'true' then 1 else 0 end) as arrests,
       round(sum(case when arrest = 'true' then 1 else 0 end) / count(*) * 100, 1) as arrest_rate_pct
from crimes
group by primary_type
order by arrest_rate_pct desc;
```

## How to run it

1. **Get the data.** On the City of Chicago Data Portal, open "Crimes - 2001 to Present," filter the Date column to 2024 onward, and export it as a CSV.
2. **Set up MySQL.** Run the `create database` and `create table` statements at the top of `Chicago-Crime-Analysis-.sql`.
3. **Import the CSV** into the `crimes` table with MySQL Workbench's Table Data Import Wizard. The columns are in the same order as the table, so they line up automatically.
4. **Install the Python libraries:**
   ```bash
   pip install pandas matplotlib mysql-connector-python
   ```
5. **Run the script.** It will ask for your MySQL password, so nothing is saved in the file. Each chart opens in a window, and you have to close it for the script to keep going.
   ```bash
   python3 analysis.py
   ```
6. **For the crime rates,** run `community_area_rates.sql` in MySQL Workbench first, then:
   ```bash
   python3 crime_rate_by_area.py
   ```

## Files

| File | Description |
|---|---|
| `analysis.py` | Runs the first five queries and makes the charts |
| `Chicago-Crime-Analysis-.sql` | SQL for setting up the database and exploring the data |
| `community_area_rates.sql` | Lookup and population tables, plus the crime rate query |
| `crime_rate_by_area.py` | Runs the crime rate query, saves the CSV and makes the chart |
| `crime_rate_by_community_area.csv` | Crime rates for all 77 community areas |
| `ACS_5_Year_Data_by_Community_Area_20261219.csv` | Population data from the City of Chicago |
| `chicago_crime_rates_map.geojson` | Community area boundaries with the crime rates added, used for the Tableau map |
| `crime_by_type.png`, `crime_by_year.png`, `arrest_rate_by_type.png`, `crime_by_hour.png`, `crime_by_district.png`, `crime_rate_by_area.png` | Charts |

## What I'd like to try next

- Compare the same months across 2024, 2025 and 2026 to get a fair look at how 2026 is going.
- Break the crime rates down by type, like violent crime vs theft, for each community area.
- Map individual incidents using the latitude and longitude columns.

## Tools

MySQL 9.7 and MySQL Workbench, Python 3.13 (pandas, matplotlib, mysql-connector-python), Tableau Public, Git and GitHub

## Author

Geetanjali Angati
