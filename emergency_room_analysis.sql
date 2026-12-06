-- =====================================================
-- PROJECT: EMERGENCY ROOM ANALYSIS
-- AUTHOR: Arabhi Kothamangalath Mana
-- TOOLS: MySQL, SQL, Tableau
-- =====================================================


-- =====================================================
-- 1. DATABASE SETUP AND DATA EXPLORATION
-- =====================================================

CREATE DATABASE IF NOT EXISTS emergency_room;

USE emergency_room;

-- Preview the dataset

SELECT *
FROM emergency_room_data
LIMIT 10;


-- Check column names and data types

DESCRIBE emergency_room_data;


-- Count total records

SELECT COUNT(*) AS total_records
FROM emergency_room_data;


-- Count total columns

SELECT COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'emergency_room'
AND table_name = 'emergency_room_data';


-- =====================================================
-- 2. DATA QUALITY CHECKS
-- =====================================================

-- Check duplicate patient IDs
-- Repeated IDs might represent separate visits

SELECT
    `Patient Id`,
    COUNT(*) AS record_count
FROM emergency_room_data
GROUP BY `Patient Id`
HAVING COUNT(*) > 1;


-- Check missing values

SELECT
    SUM(CASE WHEN `Patient Id` IS NULL
        THEN 1 ELSE 0 END) AS missing_patient_id,

    SUM(CASE WHEN `Patient Age` IS NULL
        THEN 1 ELSE 0 END) AS missing_age,

    SUM(CASE WHEN `Patient Gender` IS NULL
        THEN 1 ELSE 0 END) AS missing_gender,

    SUM(CASE WHEN `Patient Waittime` IS NULL
        THEN 1 ELSE 0 END) AS missing_wait_time,

    SUM(CASE WHEN `Patient Satisfaction Score` IS NULL
        THEN 1 ELSE 0 END) AS missing_satisfaction_score,

    SUM(CASE WHEN `Department Referral` IS NULL
        THEN 1 ELSE 0 END) AS missing_department

FROM emergency_room_data;


-- Check invalid patient ages

SELECT *
FROM emergency_room_data
WHERE `Patient Age` < 0
OR `Patient Age` > 120;


-- Check invalid waiting times

SELECT *
FROM emergency_room_data
WHERE `Patient Waittime` < 0;


-- Check satisfaction score distribution

SELECT
    `Patient Satisfaction Score`,
    COUNT(*) AS record_count
FROM emergency_room_data
GROUP BY `Patient Satisfaction Score`
ORDER BY `Patient Satisfaction Score`;


-- Check gender categories

SELECT DISTINCT `Patient Gender`
FROM emergency_room_data;


-- Check department categories

SELECT DISTINCT `Department Referral`
FROM emergency_room_data;


-- Check date format

SELECT DISTINCT `Date`
FROM emergency_room_data
LIMIT 20;


-- Check administrative flag values

SELECT DISTINCT `Patient Admin Flag`
FROM emergency_room_data;


-- =====================================================
-- 3. DATA CLEANING AND TRANSFORMATION
-- =====================================================

-- Create a reusable analytical view
-- Exclude patient names and direct identifiers

CREATE OR REPLACE VIEW emergency_room_clean AS

SELECT

    CASE
        WHEN CAST(`Date` AS CHAR) LIKE '%/%'
        THEN STR_TO_DATE(
            SUBSTRING_INDEX(`Date`, ' ', 1),
            '%m/%d/%Y'
        )
        ELSE STR_TO_DATE(
            LEFT(`Date`, 10),
            '%Y-%m-%d'
        )
    END AS visit_date,

    TRIM(`Patient Gender`) AS gender,

    `Patient Age` AS age,

    TRIM(`Patient Race`) AS race,

    `Patient Waittime` AS wait_time,

    `Patient Satisfaction Score` AS satisfaction_score,

    TRIM(`Department Referral`) AS department,

    `Patient Admin Flag` AS admin_flag,

    CASE
        WHEN `Patient Age` BETWEEN 0 AND 17
            THEN '0-17'
        WHEN `Patient Age` BETWEEN 18 AND 29
            THEN '18-29'
        WHEN `Patient Age` BETWEEN 30 AND 44
            THEN '30-44'
        WHEN `Patient Age` BETWEEN 45 AND 59
            THEN '45-59'
        WHEN `Patient Age` >= 60
            THEN '60+'
        ELSE 'Unknown'
    END AS age_group

FROM emergency_room_data

WHERE `Patient Id` IS NOT NULL
AND TRIM(`Patient Id`) <> ''
AND `Patient Age` BETWEEN 0 AND 120
AND `Patient Waittime` >= 0;


-- Validate cleaned records

SELECT
    (SELECT COUNT(*)
     FROM emergency_room_data) AS original_records,

    (SELECT COUNT(*)
     FROM emergency_room_clean) AS cleaned_records;


-- Check unsuccessful date conversions

SELECT COUNT(*) AS invalid_dates
FROM emergency_room_clean
WHERE visit_date IS NULL;


-- Check dataset date range

SELECT
    MIN(visit_date) AS earliest_visit,
    MAX(visit_date) AS latest_visit
FROM emergency_room_clean;


-- =====================================================
-- 4. KEY PERFORMANCE INDICATORS
-- =====================================================

-- Q1. What are the overall emergency room metrics?

SELECT
    COUNT(*) AS total_patient_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time,
    ROUND(AVG(satisfaction_score), 2)
        AS average_satisfaction_score,
    MIN(wait_time) AS minimum_wait_time,
    MAX(wait_time) AS maximum_wait_time,
    COUNT(satisfaction_score) AS satisfaction_responses
FROM emergency_room_clean;


-- Q2. What percentage of visits have satisfaction scores?

SELECT
    COUNT(*) AS total_visits,
    COUNT(satisfaction_score) AS total_responses,

    ROUND(
        COUNT(satisfaction_score)
        / NULLIF(COUNT(*), 0) * 100, 2
    ) AS response_rate_pct

FROM emergency_room_clean;


-- Q3. What percentage of visits have an administrative flag?

-- Interpret the flag using the dataset documentation.
-- Do not assume this represents hospital admission.

SELECT
    admin_flag,
    COUNT(*) AS total_visits,

    ROUND(
        COUNT(*) / SUM(COUNT(*)) OVER () * 100, 2
    ) AS visit_percentage

FROM emergency_room_clean
GROUP BY admin_flag;


-- =====================================================
-- 5. PATIENT VISIT TREND ANALYSIS
-- =====================================================

-- Q4. What are the annual patient visit trends?

SELECT
    YEAR(visit_date) AS visit_year,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time,
    ROUND(AVG(satisfaction_score), 2)
        AS average_satisfaction_score

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY YEAR(visit_date)
ORDER BY visit_year;


-- Q5. What are the monthly patient visit trends?

SELECT
    DATE_FORMAT(visit_date, '%Y-%m') AS visit_month,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time,
    ROUND(AVG(satisfaction_score), 2)
        AS average_satisfaction_score

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY DATE_FORMAT(visit_date, '%Y-%m')
ORDER BY visit_month;


-- Q6. What are the daily patient visit trends?

SELECT
    visit_date,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY visit_date
ORDER BY visit_date;


-- Q7. Which days of the week are busiest?

SELECT
    DAYNAME(visit_date) AS day_of_week,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY DAYNAME(visit_date)
ORDER BY total_visits DESC;


-- Q8. How do weekday and weekend visits compare?

SELECT
    CASE
        WHEN DAYOFWEEK(visit_date) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,

    COUNT(*) AS total_visits,

    ROUND(
        COUNT(*) / NULLIF(COUNT(DISTINCT visit_date), 0),
        2
    ) AS average_daily_visits,

    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY day_type;


-- Q9. Which dates had the highest patient volume?

SELECT
    visit_date,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY visit_date
ORDER BY total_visits DESC
LIMIT 10;


-- =====================================================
-- 6. PATIENT DEMOGRAPHICS
-- =====================================================

-- Q10. What is the gender distribution?

SELECT
    gender,
    COUNT(*) AS total_visits,

    ROUND(
        COUNT(*) / SUM(COUNT(*)) OVER () * 100, 2
    ) AS visit_percentage

FROM emergency_room_clean
GROUP BY gender
ORDER BY total_visits DESC;


-- Q11. Which age groups visit the emergency room most?

SELECT
    age_group,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
GROUP BY age_group
ORDER BY total_visits DESC;


-- Q12. What is the racial demographic distribution?

SELECT
    race,
    COUNT(*) AS total_visits,

    ROUND(
        COUNT(*) / SUM(COUNT(*)) OVER () * 100, 2
    ) AS visit_percentage

FROM emergency_room_clean
GROUP BY race
ORDER BY total_visits DESC;


-- Q13. How do waiting times vary by gender?

SELECT
    gender,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
GROUP BY gender
ORDER BY average_wait_time DESC;


-- Q14. How do waiting times vary by age group?

SELECT
    age_group,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
GROUP BY age_group
ORDER BY average_wait_time DESC;


-- =====================================================
-- 7. DEPARTMENT REFERRAL ANALYSIS
-- =====================================================

-- Q15. Which departments receive the most referrals?

SELECT
    department,
    COUNT(*) AS total_visits

FROM emergency_room_clean
WHERE department IS NOT NULL
AND department NOT IN ('', 'None')
GROUP BY department
ORDER BY total_visits DESC;


-- Q16. Which departments have the longest average ER wait?

SELECT
    department,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE department IS NOT NULL
AND department NOT IN ('', 'None')
GROUP BY department
ORDER BY average_wait_time DESC;


-- Q17. How do satisfaction scores vary by department?

SELECT
    department,
    COUNT(*) AS total_visits,
    COUNT(satisfaction_score) AS satisfaction_responses,
    ROUND(AVG(satisfaction_score), 2)
        AS average_satisfaction_score

FROM emergency_room_clean
GROUP BY department
ORDER BY average_satisfaction_score DESC;


-- Q18. What is the referral rate?

SELECT
    COUNT(*) AS total_visits,

    SUM(
        CASE
            WHEN department IS NOT NULL
            AND department NOT IN ('', 'None')
            THEN 1 ELSE 0
        END
    ) AS recorded_referrals,

    ROUND(
        SUM(
            CASE
                WHEN department IS NOT NULL
                AND department NOT IN ('', 'None')
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(*), 0) * 100, 2
    ) AS recorded_referral_rate_pct

FROM emergency_room_clean;


-- =====================================================
-- 8. WAITING TIME AND SATISFACTION ANALYSIS
-- =====================================================

-- Q19. What is the waiting time distribution?

SELECT
    CASE
        WHEN wait_time < 15 THEN 'Under 15 Minutes'
        WHEN wait_time < 30 THEN '15-29 Minutes'
        WHEN wait_time < 45 THEN '30-44 Minutes'
        WHEN wait_time < 60 THEN '45-59 Minutes'
        ELSE '60+ Minutes'
    END AS wait_time_category,

    COUNT(*) AS total_visits

FROM emergency_room_clean
GROUP BY wait_time_category
ORDER BY MIN(wait_time);


-- Q20. What percentage of visits have waits of 30 minutes or less?
-- 30 minutes is an illustrative analytical threshold.

SELECT
    COUNT(*) AS total_visits,

    SUM(
        CASE WHEN wait_time <= 30
        THEN 1 ELSE 0 END
    ) AS visits_within_target,

    ROUND(
        SUM(
            CASE WHEN wait_time <= 30
            THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0) * 100, 2
    ) AS within_target_pct

FROM emergency_room_clean;


-- Q21. How do waiting times relate to satisfaction?

SELECT
    CASE
        WHEN wait_time < 15 THEN 'Under 15 Minutes'
        WHEN wait_time < 30 THEN '15-29 Minutes'
        WHEN wait_time < 45 THEN '30-44 Minutes'
        WHEN wait_time < 60 THEN '45-59 Minutes'
        ELSE '60+ Minutes'
    END AS wait_time_category,

    COUNT(*) AS total_visits,
    COUNT(satisfaction_score) AS satisfaction_responses,

    ROUND(AVG(satisfaction_score), 2)
        AS average_satisfaction_score

FROM emergency_room_clean
GROUP BY wait_time_category
ORDER BY MIN(wait_time);


-- Q22. What is the satisfaction score distribution?

SELECT
    satisfaction_score,
    COUNT(*) AS total_responses

FROM emergency_room_clean
WHERE satisfaction_score IS NOT NULL
GROUP BY satisfaction_score
ORDER BY satisfaction_score;


-- Q23. Which months have the longest average wait?

SELECT
    DATE_FORMAT(visit_date, '%Y-%m') AS visit_month,
    COUNT(*) AS total_visits,
    ROUND(AVG(wait_time), 2) AS average_wait_time

FROM emergency_room_clean
WHERE visit_date IS NOT NULL
GROUP BY DATE_FORMAT(visit_date, '%Y-%m')
ORDER BY average_wait_time DESC;


-- =====================================================
-- 9. ADVANCED SQL ANALYSIS
-- =====================================================

-- Q24. What is the month-over-month patient visit growth?

WITH monthly_visits AS
(
    SELECT
        CAST(
            DATE_FORMAT(visit_date, '%Y-%m-01')
            AS DATE
        ) AS visit_month,

        COUNT(*) AS total_visits

    FROM emergency_room_clean
    WHERE visit_date IS NOT NULL
    GROUP BY DATE_FORMAT(visit_date, '%Y-%m-01')
),

previous_month AS
(
    SELECT
        visit_month,
        total_visits,

        LAG(visit_month) OVER (
            ORDER BY visit_month
        ) AS previous_visit_month,

        LAG(total_visits) OVER (
            ORDER BY visit_month
        ) AS previous_month_visits

    FROM monthly_visits
)

SELECT
    visit_month,
    total_visits,
    previous_month_visits,

    CASE
        WHEN TIMESTAMPDIFF(
            MONTH, previous_visit_month, visit_month
        ) = 1

        THEN ROUND(
            (total_visits - previous_month_visits)
            / NULLIF(previous_month_visits, 0)
            * 100, 2
        )
    END AS mom_growth_pct

FROM previous_month
ORDER BY visit_month;


-- Q25. What is the cumulative monthly patient volume?

WITH monthly_visits AS
(
    SELECT
        DATE_FORMAT(visit_date, '%Y-%m') AS visit_month,
        COUNT(*) AS total_visits

    FROM emergency_room_clean
    WHERE visit_date IS NOT NULL
    GROUP BY DATE_FORMAT(visit_date, '%Y-%m')
)

SELECT
    visit_month,
    total_visits,

    SUM(total_visits) OVER (
        ORDER BY visit_month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_visits

FROM monthly_visits
ORDER BY visit_month;


-- Q26. Rank departments by patient referral volume

WITH department_visits AS
(
    SELECT
        department,
        COUNT(*) AS total_visits

    FROM emergency_room_clean
    WHERE department IS NOT NULL
    AND department NOT IN ('', 'None')
    GROUP BY department
)

SELECT
    department,
    total_visits,

    DENSE_RANK() OVER (
        ORDER BY total_visits DESC
    ) AS department_rank

FROM department_visits
ORDER BY department_rank;


-- Q27. What is the three-period moving average wait time?

WITH monthly_wait AS
(
    SELECT
        DATE_FORMAT(visit_date, '%Y-%m') AS visit_month,
        AVG(wait_time) AS average_wait_time

    FROM emergency_room_clean
    WHERE visit_date IS NOT NULL
    GROUP BY DATE_FORMAT(visit_date, '%Y-%m')
)

SELECT
    visit_month,
    ROUND(average_wait_time, 2) AS average_wait_time,

    ROUND(
        AVG(average_wait_time) OVER (
            ORDER BY visit_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_average_3_periods

FROM monthly_wait
ORDER BY visit_month;


-- Q28. Compare departmental ER waiting times
-- with the overall ER average

WITH department_wait AS
(
    SELECT
        department,
        COUNT(*) AS total_visits,
        AVG(wait_time) AS department_avg_wait

    FROM emergency_room_clean
    GROUP BY department
),

overall_wait AS
(
    SELECT AVG(wait_time) AS overall_avg_wait
    FROM emergency_room_clean
)

SELECT
    department,
    total_visits,

    ROUND(department_avg_wait, 2)
        AS department_avg_wait,

    ROUND(overall_avg_wait, 2)
        AS overall_avg_wait,

    ROUND(
        department_avg_wait - overall_avg_wait, 2
    ) AS wait_time_difference,

    CASE
        WHEN department_avg_wait > overall_avg_wait
            THEN 'Above Average'
        WHEN department_avg_wait < overall_avg_wait
            THEN 'Below Average'
        ELSE 'Average'
    END AS wait_time_status

FROM department_wait
CROSS JOIN overall_wait
ORDER BY wait_time_difference DESC;


-- Q29. What is the median patient waiting time?

WITH ranked_wait_times AS
(
    SELECT
        wait_time,

        ROW_NUMBER() OVER (
            ORDER BY wait_time
        ) AS row_num,

        COUNT(*) OVER () AS total_rows

    FROM emergency_room_clean
    WHERE wait_time IS NOT NULL
)

SELECT
    ROUND(AVG(wait_time), 2) AS median_wait_time

FROM ranked_wait_times
WHERE row_num IN (
    FLOOR((total_rows + 1) / 2),
    FLOOR((total_rows + 2) / 2)
);


-- Q30. What is the 90th percentile waiting time?
-- Uses the nearest-rank method.

WITH ranked_wait_times AS
(
    SELECT
        wait_time,

        ROW_NUMBER() OVER (
            ORDER BY wait_time
        ) AS row_num,

        COUNT(*) OVER () AS total_rows

    FROM emergency_room_clean
    WHERE wait_time IS NOT NULL
)

SELECT
    wait_time AS percentile_90_wait_time

FROM ranked_wait_times
WHERE row_num = CEIL(total_rows * 0.90);


-- =====================================================
-- END OF PROJECT
-- =====================================================
