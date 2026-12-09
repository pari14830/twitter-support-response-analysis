-- =====================================================================
-- 03_brand_analysis.sql
-- Purpose : Compare brands: volume, median/P90 response time, share answered within 60 min,
--           and how often a brand moves the customer to DM.
-- Input   : twitter_support.first_replies, twitter_support.conversations
-- Output  : twitter_support.brand_kpis  (FINAL table, loaded into Power BI)
-- Run order: 3 of 6
--
-- Business questions:
--   Which brands are slowest, and by how much?
--   Do some brands move customers to DM more often than others?
--
-- Method notes:
--   * Median and P90 instead of the average: the average is pulled up by a few extreme waits
--     (mean was about 14x the median in the audit).
--   * APPROX_QUANTILES(x, 100)[OFFSET(50)] = median, [OFFSET(90)] = P90.
--     It is APPROXIMATE (BigQuery trade-off for speed). Power BI uses the exact values,
--     so tiny differences between the two are expected.
--   * Minimum threshold: a brand needs MORE THAN 1,000 answered customer tweets to be ranked.
--     With few answered tweets a P90 is unstable (one bad day moves it).
--   * 60 minutes is the analyst-defined service level, not a brand's official promise.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: How big is each brand? (share of all answered customer tweets)
-- sum(count(*)) over() = total of all brands, so count(*) / total = the brand's share.
-- ---------------------------------------------------------------------
select brand, count(*) as n_conversations,
       round(count(*)/sum(count(*))over()*100,1) as share_pct
FROM twitter_support.first_replies
GROUP BY brand
ORDER BY n_conversations DESC
LIMIT 10;

-- [Exploration] Same as above, with a rank column (rank() numbers the brands by size).
select brand, count(*) as n_conversations,
       round(count(*)/sum(count(*))over()*100,1) as share_pct,
       rank()over(order by count(*) desc) as column_rank
FROM twitter_support.first_replies
GROUP BY brand
ORDER BY n_conversations DESC
LIMIT 10;

-- [Exploration] Brands with more than 100 replies (first look at the threshold idea).
-- HAVING (not WHERE) because the condition is on count(*), which only exists AFTER grouping.
select brand, count(reply_tweet_id) as num_of_replies
from twitter_support.first_replies
group by brand
having num_of_replies > 100
order by num_of_replies desc
limit 10;


-- ---------------------------------------------------------------------
-- STEP 2: Why the threshold matters
-- How many brands pass a low threshold? Result: all 108 brands have more than 100 answered customer tweets,
-- so 100 would not filter anything. That is why the project uses 1,000.
-- ---------------------------------------------------------------------
with ranked_brand as (
select brand, count(*) as num_of_conversations,
       round(count(*)/sum(count(*))over()*100,1) as share_pct,
       rank()over(order by count(*) desc) as column_rank
from twitter_support.first_replies
group by brand
having num_of_conversations > 100
order by num_of_conversations desc)
select count(*) from ranked_brand;
-- 108 brands have more than 100 answered customer tweets

-- Number of answered customer tweets per brand, smallest first (to see the small brands).
select brand, count(*) as num_of_conversations,
       round(count(*)/sum(count(*))over()*100,1) as share_pct,
       rank()over(order by count(*) desc) as column_rank
from twitter_support.first_replies
group by brand
order by num_of_conversations asc;

select count(distinct brand) from twitter_support.first_replies;


-- ---------------------------------------------------------------------
-- STEP 3: Median and P90 per brand (slowest first)
-- ---------------------------------------------------------------------
-- All brands, no threshold (exploration only, small brands are unreliable).
select brand, count(*) as n_conversations,
       approx_quantiles(response_time,100)[offset(50)] as median_minutes,
       APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_minutes
FROM twitter_support.first_replies
GROUP BY brand
ORDER BY n_conversations DESC;

-- With the threshold (the version used for the analysis).
SELECT
  brand,
  COUNT(*) AS n_conversations,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_minutes,
  APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_minutes
FROM twitter_support.first_replies
GROUP BY brand
HAVING COUNT(*) > 1000
ORDER BY median_minutes desc, n_conversations DESC;


-- ---------------------------------------------------------------------
-- STEP 4: Which brands have the MOST answered tweets waiting over 60 minutes?
-- Why count AND percentage: a big brand with a decent percentage can still hurt more customers
-- than a small brand with a bad percentage. The count shows where the most customers are affected.
-- COUNTIF(condition) counts only the rows where the condition is true.
-- ---------------------------------------------------------------------
SELECT
  brand,
  COUNT(*) AS n_conversations,
  COUNTIF(response_time > 60) AS n_over_60min,
  ROUND(COUNTIF(response_time > 60) / COUNT(*) * 100, 1) AS pct_over_60min,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_minutes
FROM twitter_support.first_replies
GROUP BY brand
ORDER BY n_over_60min DESC
LIMIT 15;

-- ---------------------------------------------------------------------
-- STEP 5: Sanity check on ONE brand
-- Why: before trusting the brand table, check one brand by hand (min, median, max look realistic?).
-- ---------------------------------------------------------------------
SELECT
  MIN(response_time) AS min_minutes,
  APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_minutes,
  MAX(response_time) AS max_minutes
FROM twitter_support.first_replies
WHERE brand = 'askvisa';


-- ---------------------------------------------------------------------
-- STEP 6: FINAL brand table   [FINAL: brand_kpis -> Power BI, the "one" side of the model]
-- One row per brand with all KPIs. No threshold here on purpose:
-- the threshold (> 1,000) is applied in the dashboard and in the priority list (file 05),
-- so small brands stay available for drill-down.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE twitter_support.brand_kpis AS (
  SELECT
    brand,
    COUNT(*) AS n_conversations,
    APPROX_QUANTILES(response_time, 100)[OFFSET(50)] AS median_minutes,
    APPROX_QUANTILES(response_time, 100)[OFFSET(90)] AS p90_response_minutes,
    COUNTIF(response_time <= 30) AS n_within_30min,
    COUNTIF(response_time <= 60) AS n_within_60min,
    COUNTIF(response_time > 60)  AS n_over_60min,
    ROUND(COUNTIF(response_time <= 30) / COUNT(*) * 100, 1) AS pct_within_30min,
    ROUND(COUNTIF(response_time <= 60) / COUNT(*) * 100, 1) AS pct_within_60min
  FROM twitter_support.first_replies
  GROUP BY brand
);

select * from twitter_support.brand_kpis;


-- ---------------------------------------------------------------------
-- STEP 7: DM hand-off share per brand
-- Question: do some brands move customers to private messages more often?
-- is_dm_handoff = the FIRST brand reply contains "dm"/"dms" as a whole word, "direct message" or "private message".
-- COUNTIF(is_dm_handoff) works because the column is TRUE/FALSE.
-- Important limits:
--   * It looks only at the first reply, so later DM requests are missed.
--   * Other wording (for example "message us") is not counted.
--   * So the share is a LOWER BOUND (a minimum), not the exact number.
-- Result: overall 27.6%; DoorDash_Help 94.0%, TMobileHelp 83.3%, AppleSupport 52.6%, lowest TwitterSupport 0.0%.
-- ---------------------------------------------------------------------
SELECT
  brand,
  COUNT(*) AS n_conversations,
  COUNTIF(is_dm_handoff) AS n_dm_handoff,
  ROUND(COUNTIF(is_dm_handoff) / COUNT(*) * 100, 1) AS pct_dm_handoff,
  APPROX_QUANTILES(response_minutes, 100)[OFFSET(50)] AS median_response_minutes
FROM twitter_support.conversations
GROUP BY brand
HAVING COUNT(*) > 1000
ORDER BY pct_dm_handoff DESC;

-- ---------------------------------------------------------------------
-- QUALITY CHECK of the DM rule
-- (a) 50 random replies with the whole word "dm" were read by hand:
--     all 50 were real requests to move to DM.
-- (b) 20 random HPSupport replies matched ONLY by the phrases "private message" / "direct message"
--     were read by hand: all 20 were DM hand-offs (17 ask the customer to send a private message,
--     3 say the brand already replied privately).
-- (c) The wording matters. Counting each wording separately (query below):
--     only the whole word "dm"  = 303,570 of 1,164,365 first replies (26.1%)
--     the rule used here        = 321,580 (27.6%)
--     Some brands change a lot, for example HPSupport 5.2% -> 31.8% and sprintcare 30.9% -> 49.7%.
--     Email appears in 68,149 replies (5.9%). Email is a move to another channel, not a DM,
--     so it is not counted.
-- ORDER BY RAND() gives a different sample each run.
-- ---------------------------------------------------------------------

-- (a) 50 random replies with the whole word "dm"
SELECT brand, reply_text
FROM twitter_support.first_replies
WHERE REGEXP_CONTAINS(LOWER(reply_text), r'\bdm\b')
ORDER BY RAND()
LIMIT 50;

-- (b) 20 random HPSupport replies matched only by the phrases
SELECT brand, reply_text
FROM twitter_support.first_replies
WHERE brand = 'HPSupport'
  AND NOT REGEXP_CONTAINS(LOWER(reply_text), r'\bdm\b')
  AND REGEXP_CONTAINS(LOWER(reply_text), r'\bdms?\b|direct message|private message')
ORDER BY RAND()
LIMIT 20;

-- (c) Count each wording separately
SELECT
  COUNT(*) AS n_first_replies,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'\bdm\b'))          AS dm_word,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'\bdms\b'))         AS dms_word,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'direct message'))  AS direct_message,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'private message')) AS private_message,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'\bdms?\b|direct message|private message')) AS wider_rule,
  COUNTIF(REGEXP_CONTAINS(LOWER(reply_text), r'\bemail\b|\be-mail\b')) AS email_word
FROM twitter_support.first_replies;
