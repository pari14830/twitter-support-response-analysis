-- =====================================================================
-- 06_conversation_definition_check.sql
-- Purpose : Robustness check. Show how the KPIs change if only thread openers are counted:
--           (A) ALL answered customer tweets = the unit used in the dashboard
--               (includes follow-up tweets inside a thread)
--           (B) THREAD OPENERS only           = customer tweets with no parent
--               (parent_tweet_id IS NULL)
-- Input   : twitter_support.tweets_clean, twitter_support.first_replies
-- Output  : result tables only (nothing is created or changed)
-- Run order: 6 of 6 (optional, read-only)
--
-- Why: a customer tweet inside a thread (a follow-up) also gets a first brand reply.
--      This check shows whether the results depend on counting those follow-ups.
-- Rules : within 60 min = response_time <= 60 ; over 60 min = response_time > 60
--         (same as 03_brand_analysis.sql). APPROX_QUANTILES is approximate.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: Funnel - how many tweets are there at each level?
-- ---------------------------------------------------------------------
SELECT
  COUNT(*) AS total_tweets,
  COUNTIF(inbound = TRUE) AS customer_tweets,
  COUNTIF(inbound = TRUE AND parent_tweet_id IS NULL) AS customer_tweets_no_parent
FROM twitter_support.tweets_clean;

-- How many of the answered customer tweets are follow-ups inside a thread?
SELECT
  COUNT(*) AS answered_customer_tweets,
  COUNTIF(customer_tweet_parent_id IS NULL) AS answered_conversation_starts,
  ROUND(COUNTIF(customer_tweet_parent_id IS NOT NULL) / COUNT(*) * 100, 1) AS pct_thread_tweets
FROM twitter_support.first_replies;


-- ---------------------------------------------------------------------
-- STEP 2: Headline KPIs, definition A (all answered customer tweets) - the dashboard unit
-- ---------------------------------------------------------------------
SELECT
  COUNT(*) AS n,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_min,
  APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_min,
  ROUND(COUNTIF(response_time <= 60) / COUNT(*) * 100, 1) AS pct_within_60min,
  COUNTIF(response_time > 60) AS n_over_60min
FROM twitter_support.first_replies;


-- ---------------------------------------------------------------------
-- STEP 3: Headline KPIs, definition B (thread openers only)
-- The only difference to STEP 2 is the WHERE line.
-- ---------------------------------------------------------------------
SELECT
  COUNT(*) AS n,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_min,
  APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_min,
  ROUND(COUNTIF(response_time <= 60) / COUNT(*) * 100, 1) AS pct_within_60min,
  COUNTIF(response_time > 60) AS n_over_60min
FROM twitter_support.first_replies
WHERE customer_tweet_parent_id IS NULL;


-- ---------------------------------------------------------------------
-- STEP 4: Does the priority list change under definition B?
-- Same rule as 05: more than 1,000 answered tweets AND under 50% within 60 min,
-- ranked by answered tweets waiting over 60 min.
-- ---------------------------------------------------------------------
SELECT
  brand,
  COUNT(*) AS n,
  ROUND(COUNTIF(response_time <= 60) / COUNT(*) * 100, 1) AS pct_within_60min,
  COUNTIF(response_time > 60) AS n_over_60min
FROM twitter_support.first_replies
WHERE customer_tweet_parent_id IS NULL
GROUP BY brand
HAVING COUNT(*) > 1000 AND COUNTIF(response_time <= 60) / COUNT(*) * 100 < 50
ORDER BY n_over_60min DESC;
