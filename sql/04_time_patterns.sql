-- =====================================================================
-- 04_time_patterns.sql
-- Purpose : Find WHEN response times get worse (hour of day and weekday, all in UTC).
-- Input   : twitter_support.first_replies, twitter_support.conversations
-- Output  : query results, plus the table brand_hour_kpis (STEP 4, used by the brand drill-down
--           on dashboard page 2). Power BI recalculates the overall patterns from conversations,
--           so the queries in STEPS 1 to 3 are the cross-check.
-- Run order: 4 of 6
--
-- Business question:
--   "At which hours and on which weekdays does the first response time get worse,
--    and does that happen when more customer tweets arrive?"
--
-- Method notes:
--   * Hour and weekday are taken from the CUSTOMER tweet time (when the customer started waiting).
--   * UTC, not local time: brands sit mostly in the UK and US, so the same UTC hour is a
--     different local hour for different brands. Read patterns as "UTC patterns".
--   * A pattern here is an association, not a proven cause.
--   * Finding from the dashboard: the slow hours follow the time of day (roughly 20:00 to 06:00 UTC),
--     they are NOT simply the hours with the most volume.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: Volume and response time per hour of the day
-- EXTRACT(HOUR FROM ...) returns 0-23. GROUP BY the hour, then volume and
-- median/P90 per hour can be compared side by side (this is the scatter chart in Power BI).
-- ---------------------------------------------------------------------
SELECT
  EXTRACT(HOUR FROM customer_tweet_time) AS hour_utc,
  COUNT(*) AS n_conversations,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_response_minutes,
  APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_response_minutes
FROM twitter_support.first_replies
GROUP BY hour_utc
ORDER BY hour_utc;


-- ---------------------------------------------------------------------
-- STEP 2: When does ONE big brand (Apple) actually reply?
-- Here the hour is the REPLY hour, not the customer hour. It shows the working hours of the
-- support team: hours with few replies suggest the team is not working then.
-- (a) on first_replies, (b) on the final conversations table (same idea, (b) adds the median).
-- ---------------------------------------------------------------------
SELECT
  EXTRACT(HOUR FROM reply_time) AS reply_hour_utc,
  COUNT(*) AS n_first_replies
FROM twitter_support.first_replies
WHERE brand = 'AppleSupport'
GROUP BY reply_hour_utc
ORDER BY reply_hour_utc;

SELECT
  reply_hour_utc,
  COUNT(*) AS n_first_replies,
  APPROX_QUANTILES(response_minutes, 100)[OFFSET(50)] AS median_response_minutes
FROM twitter_support.conversations
WHERE brand = 'AppleSupport'
GROUP BY reply_hour_utc
ORDER BY reply_hour_utc;


-- ---------------------------------------------------------------------
-- STEP 3: Median response time per weekday
-- Sorted by the median here for a quick ranking. In Power BI the weekday chart is sorted in
-- calendar order using customer_weekday_num (BigQuery numbers Sunday = 1 ... Saturday = 7).
-- ---------------------------------------------------------------------
SELECT
  customer_weekday,
  COUNT(*) AS n_first_replies,
  APPROX_QUANTILES(response_minutes, 100)[OFFSET(50)] AS median_response_minutes
FROM twitter_support.conversations
GROUP BY customer_weekday
ORDER BY median_response_minutes desc;


-- ---------------------------------------------------------------------
-- STEP 4: One row per brand and customer-tweet hour   [FINAL: brand_hour_kpis -> Power BI]
-- Why: the dashboard drill-down on page 2 shows the hour pattern for ONE brand. The overall
--      pattern hides brands whose slow hours differ from the average.
-- Columns: n_conversations = answered customer tweets in that brand and hour,
--          median / P90 first response time (approximate, APPROX_QUANTILES),
--          n_over_60min = answered tweets that waited more than 60 minutes.
-- Hours are the hour of the CUSTOMER tweet, in UTC.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE twitter_support.brand_hour_kpis AS (
  SELECT
    brand,
    EXTRACT(HOUR FROM customer_tweet_time) AS hour_utc,
    COUNT(*) AS n_conversations,
    APPROX_QUANTILES(response_minutes, 100)[OFFSET(50)] AS median_response_minutes,
    APPROX_QUANTILES(response_minutes, 100)[OFFSET(90)] AS p90_response_minutes,
    COUNTIF(response_minutes > 60) AS n_over_60min
  FROM twitter_support.conversations
  GROUP BY brand, hour_utc
);

-- Check: AppleSupport at hour 4 has 3,580 rows and a median of 533 minutes.
SELECT * FROM twitter_support.brand_hour_kpis
WHERE brand = 'AppleSupport' AND hour_utc = 4;
