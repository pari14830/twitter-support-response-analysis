-- =====================================================================
-- 02_response_time_kpis.sql
-- Purpose : Build the conversation table (ONE ROW PER CUSTOMER TWEET that got a brand reply)
--           with the first response time. This is the table Power BI uses.
-- Input   : twitter_support.tweets_clean
-- Output  : reply_pairs  (temporary)  -> response (temporary) -> first_replies (temporary)
--           conversations (FINAL table, loaded into Power BI)
-- Run order: 2 of 5
--
-- Business question:
--   "How long does a customer wait for the FIRST brand reply?"
--
-- KPI definition:
--   first response time = reply_time - customer_tweet_time, in whole minutes
--   (TIMESTAMP_DIFF with MINUTE cuts off the seconds, it does not round).
--   Results: 1,164,365 conversations, median 19 min, P90 472 min.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: Pair every customer tweet with every brand reply   [temporary: reply_pairs]
-- Why: the parent link (reply.parent_tweet_id = customer.tweet_id) connects the two tweets.
--      inbound = TRUE  -> written by a customer, inbound = FALSE -> written by a brand.
--      One customer tweet can have several brand replies, so this table has MORE rows
--      than conversations (1,261,888 pairs).
-- ---------------------------------------------------------------------

-- Note: reply_author_id and brand hold the same value (r.author_id); "brand" is the name used later.
CREATE OR REPLACE TABLE twitter_support.reply_pairs AS (
  SELECT
    c.author_id       as customer_author_id,
    c.tweet_id        AS customer_tweet_id,
    c.created_at      AS customer_tweet_time,
    c.parent_tweet_id AS customer_tweet_parent_id,
    r.author_id       as reply_author_id,
    r.tweet_id        AS reply_tweet_id,
    r.author_id       AS brand,
    r.created_at      AS reply_time,
    r.text            AS reply_text
  FROM twitter_support.tweets_clean AS c
  JOIN twitter_support.tweets_clean AS r
    ON c.tweet_id = r.parent_tweet_id
  WHERE c.inbound = TRUE
    AND r.inbound = FALSE
);

SELECT * FROM twitter_support.reply_pairs limit 5;

-- Check: more pairs than unique customer tweets means some tweets have several replies.
-- n_conversation_starts = customer tweets that do not answer another tweet themselves.
select count(*) as total_tweets,
       count(distinct customer_tweet_id) as unique_tweets,
       countif(customer_tweet_parent_id is null) as n_conversation_starts
from twitter_support.reply_pairs ;


-- ---------------------------------------------------------------------
-- STEP 2: Calculate the response time per pair   [temporary: response]
-- The first SELECT is only a preview (result not saved). The CREATE below saves it.
-- ---------------------------------------------------------------------
select
      customer_author_id,
    customer_tweet_id,
     customer_tweet_time,
     customer_tweet_parent_id,
     reply_author_id,
     reply_tweet_id,
     brand,
     reply_time,
 reply_text, TIMESTAMP_DIFF( reply_time,customer_tweet_time, MINUTE) as response_time from twitter_support.reply_pairs;

 CREATE OR REPLACE TABLE twitter_support.response as (select
      customer_author_id,
    customer_tweet_id,
     customer_tweet_time,
     customer_tweet_parent_id,
     reply_author_id,
     reply_tweet_id,
     brand,
     reply_time,
     reply_text, TIMESTAMP_DIFF( reply_time,customer_tweet_time, MINUTE) as response_time from twitter_support.reply_pairs);

-- The 50 slowest replies (to inspect outliers):
select * from twitter_support.response order by response_time desc limit 50;


-- ---------------------------------------------------------------------
-- STEP 3: Keep only the FIRST brand reply per customer tweet   [temporary: first_replies]
-- Why ROW_NUMBER and not MIN(response_time)?
--   MIN would give only the number. We also need the rest of that row (which brand, the
--   reply text for the DM check, the reply time). ROW_NUMBER numbers the replies of each
--   customer tweet 1,2,3... (fastest first) and we keep number 1 = the whole first-reply row.
--   The second sort key (reply_time) breaks ties when two replies have the same minute.
-- Result: 1 row per customer tweet = 1,164,365 conversations.
-- 97,523 later replies are not counted here (they do not affect the first response time).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE twitter_support.first_replies AS (
  WITH ranked AS (
    SELECT
      *,
      ROW_NUMBER() OVER (
        PARTITION BY customer_tweet_id
        ORDER BY response_time ASC, reply_time
      ) AS reply_rank
    FROM twitter_support.response
  )
  SELECT * EXCEPT (reply_rank)
  FROM ranked
  WHERE reply_rank = 1
);

select * from twitter_support.first_replies;

-- Check: total rows must equal unique customer tweets (= 1 row per conversation).
select count(*) as total_tweets , count(distinct customer_tweet_id) as unique_tweets,
min(response_time) as min_response,max(response_time)as max_response
from twitter_support.first_replies ;

-- Outliers: replies slower than 7 days (10,080 minutes = 7*24*60).
-- Decision in the project: they are FLAGGED (is_outlier below), NOT deleted.
-- Result: 1,715 conversations with MORE than 7 days (exactly 7 days = 1 more, so 1,716 with >=).
select countif(response_time > 10080) as more_than_7days from twitter_support.first_replies;


-- ---------------------------------------------------------------------
-- STEP 4: FINAL conversation table   [FINAL: conversations -> Power BI]
-- Adds the columns the dashboard needs:
--   response_minutes       first response time (minutes)
--   customer_hour_utc      hour the CUSTOMER tweeted (UTC), used for the hour pattern
--   reply_hour_utc         hour the BRAND replied (UTC)
--   customer_weekday_num   1 = Sunday ... 7 = Saturday (BigQuery DAYOFWEEK starts on Sunday)
--   customer_weekday       weekday name; in Power BI it must be sorted by customer_weekday_num
--   is_conversation_start  FALSE if the customer tweet is itself a reply inside a thread (these still get a first-response time)
--   is_outlier             TRUE if response_minutes > 10,080 (7 days)
--   is_dm_handoff          TRUE if the first brand reply contains the whole word "dm"
--                          (\b = word boundary, so "admin" or "dmitry" do NOT match;
--                           LOWER() makes it case-insensitive; it is a LOWER BOUND, see the DM check
--                           in 03_brand_analysis.sql)
-- Hours and weekdays are in UTC (brands sit in different time zones).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE twitter_support.conversations AS (
  SELECT
    customer_tweet_id,
    brand,
    customer_tweet_time,
    reply_time,
    response_time AS response_minutes,
    EXTRACT(HOUR FROM customer_tweet_time)      AS customer_hour_utc,
    EXTRACT(HOUR FROM reply_time)               AS reply_hour_utc,
    EXTRACT(DAYOFWEEK FROM customer_tweet_time) AS customer_weekday_num,
    FORMAT_TIMESTAMP('%A', customer_tweet_time) AS customer_weekday,
    customer_tweet_parent_id IS NULL            AS is_conversation_start,
    response_time > 10080                       AS is_outlier,
    REGEXP_CONTAINS(LOWER(reply_text), r'\bdm\b') AS is_dm_handoff
  FROM twitter_support.first_replies
);
