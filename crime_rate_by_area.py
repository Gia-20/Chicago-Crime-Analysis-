import getpass
import mysql.connector
import pandas as pd
import matplotlib.pyplot as plt

connection = mysql.connector.connect(
    host='localhost',
    user='root',
    password=getpass.getpass('MySQL password: '),
    database='chicago_crime'
)

# Crimes per 1,000 residents per year for each of Chicago's 77 community areas.
# Uses 2024 and 2025 only (two full years), so the count is divided by 2.
query = """
SELECT
    ca.area_number,
    ca.area_name,
    p.population,
    COUNT(c.id) AS crimes_2024_2025,
    ROUND(COUNT(c.id) / 2 / p.population * 1000, 1) AS crimes_per_1000_per_year
FROM community_areas ca
JOIN area_population p
    ON p.area_name = ca.area_name
LEFT JOIN crimes c
    ON c.community_area = ca.area_number
    AND c.year IN (2024, 2025)
GROUP BY ca.area_number, ca.area_name, p.population
ORDER BY crimes_per_1000_per_year DESC;
"""

df = pd.read_sql(query, connection)
connection.close()

# Save the full table so the numbers can be checked without rerunning the query
df.to_csv('crime_rate_by_community_area.csv', index=False)

# Citywide rate, for a reference line on the chart
city_rate = df['crimes_2024_2025'].sum() / 2 / df['population'].sum() * 1000
print(f'Citywide rate: {city_rate:.1f} crimes per 1,000 residents per year')

# Nicer labels for the chart
df['label'] = df['area_name'].str.title().replace({
    'Ohare': "O'Hare",
    'Mckinley Park': 'McKinley Park',
})

top = df.head(15).iloc[::-1]
bottom = df.tail(15).iloc[::-1]

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 7), sharex=True)

top_colors = ['tab:orange' if name == 'LOOP' else 'tab:red' for name in top['area_name']]
ax1.barh(top['label'], top['crimes_per_1000_per_year'], color=top_colors)
ax1.set_title('15 highest crime rates')

ax2.barh(bottom['label'], bottom['crimes_per_1000_per_year'], color='tab:blue')
ax2.set_title('15 lowest crime rates')

for ax in (ax1, ax2):
    ax.axvline(city_rate, color='gray', linestyle='--', linewidth=1)
    ax.text(city_rate, 14.6, f' city average ({city_rate:.0f})', color='gray', fontsize=9, va='bottom')
    ax.set_xlabel('Reported crimes per 1,000 residents per year')

fig.suptitle('Chicago Crime Rates by Community Area (2024 to 2025 average)', fontsize=14)
fig.text(0.01, 0.01, "The Loop (orange) has few residents but many workers and visitors, "
         "so its per-resident rate overstates risk.", fontsize=9, color='gray')
plt.tight_layout(rect=(0, 0.03, 1, 0.97))
plt.savefig('crime_rate_by_area.png', dpi=150)
plt.show()
