-- =====================================================================
-- 05_operational_prioritisation.sql
-- Purpose : Priority list = where should an operations manager investigate first?
-- Input   : twitter_support.brand_kpis
-- Output  : query result (the "priority list" table on dashboard page 3)
-- Run order: 5 of 6
--
-- Rule (simple and transparent):
--   1. Size filter : more than 1,000 answered customer tweets (small brands have unstable percentiles).
--   2. Speed filter: fewer than 50% of first replies within 60 minutes.
--   3. Ranking     : by the NUMBER of answered tweets that waited over 60 minutes,
--                    because that is where the most customers are affected.
-- Expected top of the list (from the dashboard):
--   AppleSupport 57,447 | British_Airways 19,998 | Tesco 15,848 | hulu_support 14,768 | XboxSupport 11,699
-- Limits: the 60-minute line is analyst-defined, and this shows WHERE to look, not WHY.
-- =====================================================================

SELECT
  brand,
  n_conversations,
  n_over_60min,
  pct_within_60min,
  median_minutes,
  p90_response_minutes
FROM twitter_support.brand_kpis
WHERE n_conversations > 1000
  AND pct_within_60min < 50
ORDER BY n_over_60min DESC;

-- This result matches the priority table on dashboard page 3.
