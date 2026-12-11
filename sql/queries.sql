-- Bank Marketing Campaign Analysis: who says yes to a term deposit?
-- Author: Imanathul Reyyan
-- Database: SQLite (DB Browser for SQLite)
-- Source table: bank_raw (bank-additional-full.csv, 41,188 rows, imported with ';' separator)
-- Run each statement on its own (select it, then Ctrl+Return). Write Changes after the setup.

---------------------------------------------------------------
-- DATA PREPARATION (run once)
---------------------------------------------------------------

-- Setup 1. Remove duplicates (clean table, 41,188 -> 41,176 rows)
CREATE TABLE bank AS SELECT DISTINCT * FROM bank_raw;

-- Setup 2. Add Subscribed flag (yes = 1, no = 0)
ALTER TABLE bank ADD COLUMN subscribed INTEGER;
UPDATE bank SET subscribed = CASE WHEN y = 'yes' THEN 1 ELSE 0 END;

-- Setup 3. Add Age Group bands
ALTER TABLE bank ADD COLUMN age_group TEXT;
UPDATE bank SET age_group = CASE
    WHEN age < 25 THEN 'Under 25'
    WHEN age < 35 THEN '25-34'
    WHEN age < 45 THEN '35-44'
    WHEN age < 55 THEN '45-54'
    WHEN age < 65 THEN '55-64'
    ELSE '65+' END;

---------------------------------------------------------------
-- Q1. Overall conversion
---------------------------------------------------------------
SELECT COUNT(*) AS total,
       SUM(subscribed) AS yes_count,
       ROUND(100.0 * AVG(subscribed), 2) AS rate
FROM bank;

---------------------------------------------------------------
-- Q2. Conversion by job
---------------------------------------------------------------
SELECT job, COUNT(*) AS contacts, SUM(subscribed) AS yes_count,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY job
ORDER BY rate DESC;

---------------------------------------------------------------
-- Q3. Conversion by age group
---------------------------------------------------------------
SELECT age_group, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY age_group
ORDER BY MIN(age);

---------------------------------------------------------------
-- Q4. Conversion by month (calendar order)
---------------------------------------------------------------
SELECT month, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY month
ORDER BY CASE month
    WHEN 'mar' THEN 3 WHEN 'apr' THEN 4 WHEN 'may' THEN 5 WHEN 'jun' THEN 6
    WHEN 'jul' THEN 7 WHEN 'aug' THEN 8 WHEN 'sep' THEN 9 WHEN 'oct' THEN 10
    WHEN 'nov' THEN 11 ELSE 12 END;

---------------------------------------------------------------
-- Q5. Outcome of the previous campaign
---------------------------------------------------------------
SELECT poutcome, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY poutcome
ORDER BY rate DESC;

---------------------------------------------------------------
-- Q6. Contact channel
---------------------------------------------------------------
SELECT contact, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY contact;

---------------------------------------------------------------
-- Q7. Number of calls to the same person in this campaign
---------------------------------------------------------------
SELECT CASE WHEN campaign = 1 THEN '1'
            WHEN campaign = 2 THEN '2'
            WHEN campaign = 3 THEN '3'
            WHEN campaign <= 5 THEN '4-5'
            ELSE '6+' END AS calls,
       COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY 1
ORDER BY MIN(campaign);

---------------------------------------------------------------
-- Q8. Housing loan x personal loan ("unknown" removed)
---------------------------------------------------------------
SELECT housing, loan, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
WHERE housing <> 'unknown' AND loan <> 'unknown'
GROUP BY housing, loan
ORDER BY rate DESC;

---------------------------------------------------------------
-- Q9. Best job x age segments (at least 200 contacts)
---------------------------------------------------------------
SELECT job, age_group, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY job, age_group
HAVING COUNT(*) >= 200
ORDER BY rate DESC
LIMIT 5;

---------------------------------------------------------------
-- Q10. Interest rate (Euribor 3-month, rounded)
---------------------------------------------------------------
SELECT ROUND(euribor3m) AS euribor, COUNT(*) AS contacts,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY 1
ORDER BY 1;

---------------------------------------------------------------
-- Q11. Month ranking (window function), months with 1,000+ contacts only
---------------------------------------------------------------
WITH m AS (
    SELECT month, COUNT(*) AS c, AVG(subscribed) AS r
    FROM bank
    GROUP BY month
)
SELECT month, c AS contacts, ROUND(100 * r, 1) AS rate,
       RANK() OVER (ORDER BY r DESC) AS rk
FROM m
WHERE c >= 1000
ORDER BY rk;

---------------------------------------------------------------
-- Q12. New customers vs customers contacted in an earlier campaign
--      (pdays = 999 means "not previously contacted")
---------------------------------------------------------------
SELECT ROUND(100.0 * SUM(CASE WHEN pdays <> 999 THEN 1 ELSE 0 END) / COUNT(*), 1) AS prev_contacted_pct,
       ROUND(100.0 * AVG(CASE WHEN pdays <> 999 THEN subscribed END), 1) AS prev_rate,
       ROUND(100.0 * AVG(CASE WHEN pdays = 999 THEN subscribed END), 1) AS new_rate
FROM bank;
