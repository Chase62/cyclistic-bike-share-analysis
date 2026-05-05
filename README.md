## Cyclistic (Case Study Portfolio Example)

# Executive Summary

Cyclistic’s future growth depends on converting casual riders into profitable annual members, as financial analysis shows annual memberships generate significantly higher revenue. However, new membership growth has stagnated. This analysis examined six months of trip data (1.44 million rides) to identify behavioral differences between casual riders and annual members.  
Key findings reveal distinct usage patterns:

* Casual riders take longer rides (avg. 15.1 minutes vs. 10.2 minutes for members), primarily in the afternoons and on weekends, and most frequently start from tourist and recreational hotspots along Chicago’s lakefront (e.g., Streeter Dr & Grand Ave, Millennium Park, Shedd Aquarium).  
* Annual members predominantly use the service for commuting, with peaks during morning and evening rush hours and starting from downtown business areas.

These insights indicate that casual riders primarily use Cyclistic for leisure and exploration, while members rely on it for daily transportation. To convert more casual riders into annual members, the marketing team should implement targeted **location-based campaigns** at high-traffic casual stations, **partnerships with local businesses** near tourist areas, and **personalized digital nudges** through the app, email, and SMS.

# Problem Statement

The future of Cyclistic depends on maximizing the number of annual memberships, as the team’s financial analysts have concluded that annual memberships are far more profitable than casual riders, or those who use single-ride and full-day passes. However, due to stagnating growth in the number of new annual memberships, Cyclistic’s marketing analytics team is interested in learning what specific features appeal to casual riders. This will help create a key opportunity to convert casual riders, and are already familiar with the service, into loyal annual members.

# Objective

The primary objective of this analysis is to determine the key differences in how annual members and casual riders use Cyclistic bikes. The insights gained will help enable the marketing team to develop targeted strategies that convert more casual riders into annual members.

# Data Sources

Due to Cyclistic being a fictional company, the data used was gathered from Motivate International Inc and is available for public use under this [license](https://divvybikes.com/data-license-agreement). The data was gathered via 6 monthly CSV files downloaded from Motivate’s AmazonAWS server, and contains the previous 6 months of trip data. I originally intended to utilize the previous 12 months of data, but due to the file size limitations of BigQuery, I instead opted for the previous 6 months. Each of the files contains detailed ride information including:

* ride\_id \- A unique identifier for the ride  
* rideable\_type \- The type of bike used  
* started\_at \- The date and time the ride started  
* ended\_at \- The date and time the ride ended  
* start\_station\_name \- The station where the ride started  
* start\_station\_id \- The unique identifier of the starting station  
* end\_station\_name \- The station where the ride ended  
* end\_station\_id \- The unique identifier of the ending station  
* start\_lat \- The latitude coordinate of the starting station  
* start\_lng \- The longitude coordinate of the starting station  
* end\_lat \- The latitude coordinate of the ending station  
* end\_lng \- The longitude coordinate of the ending station  
* member\_casual \- Whether the rider is a casual rider or annual member

This dataset is considered reliable, original, and comprehensive because it is first-party operational data collected directly from Cyclistic’s system. Using the most recent 6 months provides a current view of rider behavior. As the data follows the ROCCC method, it can be ensured that the data is credible. Due to data privacy restrictions, personally identifiable information has been removed, meaning individual riders cannot be tracked across multiple passes or linked to payment information.

# Data Preparation & Cleaning

**Google Sheets**  
The raw data consisted of six monthly CSV files. Initial exploration and cleaning were performed in Google Sheets. Two calculated columns were added to each file:

* *ride\_length* (in minutes) using the formula *\=(D2 \- C2)\*24\*60*  
* *day\_of\_week* using *\=WEEKDAY(C2, 1\)*

Invalid rides with negative or zero ride\_length (caused primarily by daylight saving time changes) were identified and removed. Additionally, rides longer than 12 hours were removed as they were considered unrealistic for this analysis. The WEEKDAY function returned a numerical value corresponding to the day of the week (Sunday is 1, Monday is 2, ..., Saturday is 7).

Lastly I checked for duplicates and errors in the data. I utilized the sorting and filtering options, as well as the Remove Duplicates Tool to achieve this. I noticed there were several blank values for start station and/or end station but decided to leave these rows as it should not negatively affect the results. 

**BigQuery**  
Due to the large amount of data I decided to upload the cleaned data into BigQuery for further analysis. Once the cleaned CSV files were uploaded into BigQuery I used the following SQL query to combine the data into one table:

``CREATE OR REPLACE TABLE `test-project-1-492916.cyclistic.cleaned_trips` AS``

`SELECT`   
    `ride_id,`  
    `rideable_type,`  
    `started_at,`  
    `ended_at,`  
    `start_station_name,`  
    `start_station_id,`  
    `end_station_name,`  
    `end_station_id,`  
    `start_lat,`  
    `start_lng,`  
    `end_lat,`  
    `end_lng,`  
    `member_casual,`  
    

`FROM (`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202411` ``  
    `UNION ALL`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202412` ``  
    `UNION ALL`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202501` ``  
    `UNION ALL`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202502` ``  
    `UNION ALL`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202503` ``  
    `UNION ALL`  
    `` SELECT * FROM `test-project-1-492916.cyclistic.202504` ``  
`);`

To convert the numbered days of the week into text I used the following query:

``CREATE OR REPLACE TABLE `test-project-1-492916.cyclistic.cleaned_trips` AS``  
`SELECT`   
    `* EXCEPT(day_of_week),`  
    `day_of_week,`  
    `CASE`   
        `WHEN day_of_week = 1 THEN 'Sunday'`  
        `WHEN day_of_week = 2 THEN 'Monday'`  
        `WHEN day_of_week = 3 THEN 'Tuesday'`  
        `WHEN day_of_week = 4 THEN 'Wednesday'`  
        `WHEN day_of_week = 5 THEN 'Thursday'`  
        `WHEN day_of_week = 6 THEN 'Friday'`  
        `WHEN day_of_week = 7 THEN 'Saturday'`  
    `END AS day_of_week_name`  
``FROM `test-project-1-492916.cyclistic.cleaned_trips`;``

By the end of this phase, the *cleaned\_trips* dataset contained a total of 1,443,162 rows.

# Analysis 

Using BigQuery, I ran the following queries to further analyze the data: 

**Number of casual rides vs member rides:**  
`SELECT`  
    `member_casual,`  
    `COUNT(*) AS total_rides,`  
    `ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage`  
`` FROM `test-project-1-492916.cyclistic.cleaned_trips` ``  
`GROUP BY member_casual;`

**Average Ride Length:**  
`SELECT`   
    `member_casual,`  
    `COUNT(*) AS total_rides,`  
    `ROUND(AVG(ride_length_minutes), 2) AS avg_ride_length_minutes,`  
    `ROUND(MAX(ride_length_minutes), 2) AS max_ride_length_minutes,`  
    `ROUND(MIN(ride_length_minutes), 2) AS min_ride_length_minutes`  
`` FROM `test-project-1-492916.cyclistic.cleaned_trips` ``  
`GROUP BY member_casual;`

**Rides by Day of Week:**  
`SELECT`  
    `day_of_week_name,`  
    `member_casual,`  
    `COUNT(*) AS total_rides,`  
    `ROUND(AVG(ride_length_minutes), 2) AS avg_ride_length`  
`` FROM `test-project-1-492916.cyclistic.cleaned_trips` ``  
`GROUP BY day_of_week_name, member_casual`  
`ORDER BY`  
    `CASE day_of_week_name`  
        `WHEN 'Sunday' THEN 1 WHEN 'Monday' THEN 2 WHEN 'Tuesday' THEN 3`  
        `WHEN 'Wednesday' THEN 4 WHEN 'Thursday' THEN 5 WHEN 'Friday' THEN 6`  
        `WHEN 'Saturday' THEN 7`  
    `END, member_casual;`

**Rides by Hour of Day**  
`SELECT`   
    `hour_of_day,`  
    `member_casual,`  
    `COUNT(*) AS total_rides`  
`` FROM `test-project-1-492916.cyclistic.cleaned_trips` ``  
`GROUP BY hour_of_day, member_casual`  
`ORDER BY member_casual, total_rides DESC;`

**Bike Type Preference:**  
`SELECT`  
    `rideable_type,`  
    `member_casual,`  
    `COUNT(*) AS total_rides,`  
    `ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 2) AS percentage`  
`` FROM `test-project-1-492916.Cyclistic.cleaned_trips` ``  
`GROUP BY rideable_type, member_casual;`

**Popular Starting Locations:**  
Annual Members:  
`SELECT`  
    `start_station_name,`  
    `member_casual,`  
    `COUNT (ride_id) AS member_start_station,`  
`` FROM `test-project-1-492916.Cyclistic.cleaned_trips` ``  
`WHERE`  
  `member_casual = "member"`  
`GROUP BY`  
  `start_station_name,`  
  `member_casual`  
`ORDER BY`  
  `member_start_station DESC;`

Casual Riders:  
`SELECT`  
    `start_station_name,`  
    `member_casual,`  
    `COUNT (ride_id) AS member_start_station,`  
`` FROM `test-project-1-492916.Cyclistic.cleaned_trips` ``  
`WHERE`  
  `member_casual = "casual"`  
`GROUP BY`  
  `start_station_name,`  
  `member_casual`  
`ORDER BY`  
  `member_start_station DESC;`

# Key Findings

For the purpose of making it easier to visualize the data, I opted to utilize Tableau.

<img width="177" height="194" alt="graph_rider_type" src="https://github.com/user-attachments/assets/4d74a5cf-8dfa-4f4c-b13d-c091dd9b3779" />

We can see above that Annual Members account for roughly 3x the number of Casual Riders.

<img width="903" height="631" alt="graph_day_of_week" src="https://github.com/user-attachments/assets/7afbdb04-800c-4e18-948c-6e01a908d149" />

Here we can see that there is a slight increase in casual riders on Friday and Saturday, but there is also a decrease in Annual Members on Saturday and Sunday. 

<img width="899" height="629" alt="graph_hour_of_day" src="https://github.com/user-attachments/assets/23314b94-fcae-45e2-a614-afef18bc2c67" />

In this graph we can see that most members choose to ride in the morning and late afternoon, while most casual riders tend to ride in the late afternoon. 

<img width="902" height="630" alt="graph_avg_ride_length" src="https://github.com/user-attachments/assets/491d5bfb-4e46-4ce3-83c3-e0d61aca3650" />

Here we can see that casual riders spend 5 minutes more on their ride than members do on average.

<img width="569" height="291" alt="graph_start_location" src="https://github.com/user-attachments/assets/4070ccbe-4548-4747-a276-a9d06292af53" />

Here we can see the different starting locations between the rider types, with most casual riders starting in the east side of Chicago, while members typically start in downtown. This gives us a general idea that most casual riders use the service for exploring Chicago, while most members use the service for their commute to work.

After analyzing the data, the following inferences can be determined:

1. **Casual riders are leisure/exploration users**, while annual members are primarily commuters. Casuals start in tourist/recreational hotspots (lakefront, parks, aquarium), take longer rides, and ride more on weekends/evenings.  
2. **Casuals already love the service**, they just use it differently (25% of rides but longer duration). Converting even a modest % of them would have a big revenue impact.  
3. **Timing and location matter**, members peak in commute hours (morning & late afternoon); casuals peak in the afternoon and on weekends. Different messaging and channels are needed.

# Recommendations

In order to help enable the marketing team to develop targeted strategies that convert more casual riders into annual members, I propose the following strategies:

1. **Location Based Marketing Campaigns**  
   Target ads, signage, and pop-up stations/promotions at the top casual start locations (Streeter Dr & Grand Ave, DuSable Lake Shore Dr, Shedd Aquarium, Millennium Park, etc.).  
* Offer “Scan to Ride Free” QR codes that lead to a discounted annual membership (e.g., first month $5 or 30-day trial).  
* Run seasonal campaigns emphasizing weekend/leisure benefits (“Unlimited weekend adventures” or “Explore Chicago like a local”).  
  **Pros**: Directly reaches people already using the bikes in recreational mode; high relevance; leverages existing behavior.  
  **Cons**: Higher cost for geo-targeted ads/outdoor marketing; seasonal (weather-dependent in Chicago).  
2. **Partnership Program with Local Businesses**  
   Partner with local businesses near casual riders starting hotspots that offer member-only discounts or “show your membership for 10–20% off.” Create a “Casual-to-Member” referral or loyalty path: e.g., after 8–10 casual rides, prompt a membership offer with a $20–30 credit toward local partners.  
   **Pros**: Increases perceived value; creates network effects; low ongoing cost once partnerships are set.  
   **Cons**: Requires sales/partnerships effort; tracking redemption needs good analytics.  
3. **Segmented Pricing & Digital Nudges**  
* Introduce targeted offers via the app/website: casual riders get personalized “You rode 6 times this month save $X with annual” messages.  
* Weekend-focused membership tier or add-on (if flexible pricing is possible) or simple “Ride More, Save More” progress tracker.  
* Email/SMS campaigns highlighting time savings and cost-per-ride for frequent casual users.  
  **Pros**: Scalable, data-driven, low marginal cost; uses existing customer data.  
  **Cons**: Needs strong email/app engagement; risk of offer fatigue.

# Next Steps

* Cyclistic’s Marketing team can handle the campaign design and overall execution, deciding which hotspots & businesses to target.   
* In another 6 months the Analytics team can compare the updated data to determine if there is an overall increase in annual memberships and further determine if the marketing strategy was effective. 

# Tools Used

* Google Sheets  
* BigQuery  
* SQL  
* Tableau  
* Github  
