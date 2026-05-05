-- number of casual riders vs members
SELECT
    member_casual,
    COUNT(*) AS total_rides,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM `test-project-1-492916.cyclistic.cleaned_trips`
GROUP BY member_casual;

-- average ride length by rider type
SELECT 
    member_casual,
    COUNT(*) AS total_rides,
    ROUND(AVG(ride_length_minutes), 2) AS avg_ride_length_minutes,
    ROUND(MAX(ride_length_minutes), 2) AS max_ride_length_minutes,
    ROUND(MIN(ride_length_minutes), 2) AS min_ride_length_minutes
FROM `test-project-1-492916.cyclistic.cleaned_trips`
GROUP BY member_casual;

-- rides by day of week (DOW)
SELECT
    day_of_week_name,
    member_casual,
    COUNT(*) AS total_rides,
    ROUND(AVG(ride_length_minutes), 2) AS avg_ride_length
FROM `test-project-1-492916.cyclistic.cleaned_trips`
GROUP BY day_of_week_name, member_casual
ORDER BY
    CASE day_of_week_name
        WHEN 'Sunday' THEN 1 WHEN 'Monday' THEN 2 WHEN 'Tuesday' THEN 3
        WHEN 'Wednesday' THEN 4 WHEN 'Thursday' THEN 5 WHEN 'Friday' THEN 6
        WHEN 'Saturday' THEN 7
    END, member_casual;

-- rides by hour of day by rider type
SELECT 
    hour_of_day,
    member_casual,
    COUNT(*) AS total_rides
FROM `test-project-1-492916.cyclistic.cleaned_trips`
GROUP BY hour_of_day, member_casual
ORDER BY member_casual, total_rides DESC;

-- bike type preference
SELECT
    rideable_type,
    member_casual,
    COUNT(*) AS total_rides,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 2) AS percentage
FROM `test-project-1-492916.Cyclistic.cleaned_trips`
GROUP BY rideable_type, member_casual;

-- determining popular start locations
-- annual members
SELECT
    start_station_name,
    member_casual,
    COUNT (ride_id) AS member_start_station,
FROM `test-project-1-492916.Cyclistic.cleaned_trips`
WHERE
  member_casual = "member"
GROUP BY
  start_station_name,
  member_casual
ORDER BY
  member_start_station DESC;
-- casual riders
SELECT
    start_station_name,
    member_casual,
    COUNT (ride_id) AS member_start_station,
FROM `test-project-1-492916.Cyclistic.cleaned_trips`
WHERE
  member_casual = "casual"
GROUP BY
  start_station_name,
  member_casual
ORDER BY
  member_start_station DESC;
