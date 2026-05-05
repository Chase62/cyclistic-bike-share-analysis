-- combining the data tables into one table
CREATE OR REPLACE TABLE `test-project-1-492916.cyclistic.cleaned_trips` AS
SELECT 
    ride_id,
    rideable_type,
    started_at,
    ended_at,
    start_station_name,
    start_station_id,
    end_station_name,
    end_station_id,
    start_lat,
    start_lng,
    end_lat,
    end_lng,
    member_casual,

FROM (
    SELECT * FROM `test-project-1-492916.cyclistic.202411`
    UNION ALL
    SELECT * FROM `test-project-1-492916.cyclistic.202412`
    UNION ALL
    SELECT * FROM `test-project-1-492916.cyclistic.202501`
    UNION ALL
    SELECT * FROM `test-project-1-492916.cyclistic.202502`
    UNION ALL
    SELECT * FROM `test-project-1-492916.cyclistic.202503`
    UNION ALL
    SELECT * FROM `test-project-1-492916.cyclistic.202504`
);

-- convert numbered DOWs into text
CREATE OR REPLACE TABLE `test-project-1-492916.cyclistic.cleaned_trips` AS
SELECT 
    * EXCEPT(day_of_week),
    day_of_week,
    CASE 
        WHEN day_of_week = 1 THEN 'Sunday'
        WHEN day_of_week = 2 THEN 'Monday'
        WHEN day_of_week = 3 THEN 'Tuesday'
        WHEN day_of_week = 4 THEN 'Wednesday'
        WHEN day_of_week = 5 THEN 'Thursday'
        WHEN day_of_week = 6 THEN 'Friday'
        WHEN day_of_week = 7 THEN 'Saturday'
    END AS day_of_week_name
FROM `test-project-1-492916.cyclistic.cleaned_trips`;
