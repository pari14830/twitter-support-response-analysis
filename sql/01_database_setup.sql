-- =====================================================================
-- 01_database_setup.sql
-- Project : Twitter Customer Support Response Analysis
-- Engine  : Google BigQuery (project: twitter-support-analysis, dataset: twitter_support, EU)
-- Purpose : Check the uploaded raw table and convert the timestamp so BigQuery can use it.
-- Input   : twitter_support.tweets        (uploaded from tweets_part1/2.parquet, 2,811,774 rows)
-- Output  : twitter_support.tweets_clean  (same rows, with a real TIMESTAMP column "created_at")
-- Run order: 1 of 5
--
-- Business question this step answers:
--   "Is the data loaded completely, and can I trust the time column?"
--   Everything later (response time = reply time - customer time) depends on this.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: Load check
-- Why: after any upload, first count the rows and check that tweet_id is unique.
-- Expected (from the Python audit): 2,811,774 rows, all ids unique, 794,335 tweets without a parent.
-- ---------------------------------------------------------------------
select count(*) as n_rows,
       count(DISTINCT tweet_id) as n_unique_ids,
       countif(parent_tweet_id is null) as n_no_parent
from `twitter-support-analysis.twitter_support.tweets`;

-- Look at a few rows to see the column names and types.
select * from twitter_support.tweets limit 3;


-- ---------------------------------------------------------------------
-- STEP 2: Understand the timestamp format
-- Why: the time column arrived as a very large integer, not as a readable date.
-- A 19-digit number usually means nanoseconds (this is how pandas writes timestamps to parquet).
-- BigQuery's TIMESTAMP_MICROS needs microseconds, so we divide by 1000.
-- The check below with a known tweet (2987801) confirms the conversion.
-- ---------------------------------------------------------------------
select created_at_utc, length(cast(created_at_utc AS string)) as n_digits
from twitter_support.tweets
LImit 3;

-- Test the conversion on ONE known tweet before converting the whole table.
-- Tweet 2987801 is a tweet whose date we know from the CSV, so we can compare.
SELECT
  tweet_id,
  TIMESTAMP_MICROS(DIV(created_at_utc, 1000)) AS created_at
FROM twitter_support.tweets
WHERE tweet_id = 2987801;


-- ---------------------------------------------------------------------
-- STEP 3: Create the clean table with a real TIMESTAMP   [creates tweets_clean]
-- "* except (created_at_utc)" keeps all other columns and replaces the old integer column.
-- NOTE: no date filter here. The table keeps ALL dates (2008-2017).
--       The Oct 1 - Dec 3, 2017 window (99.3% of conversations) is described in the
--       methodology and checked in Power BI; older rows are parent tweets of 2017 conversations.
-- ---------------------------------------------------------------------
create or replace table  twitter_support.tweets_clean as (
  select * except (created_at_utc),
         TIMESTAMP_MICROS(DIV(created_at_utc, 1000)) AS created_at
  from twitter_support.tweets
);


-- ---------------------------------------------------------------------
-- STEP 4: Date range and tweets per month
-- Why: confirm the real period of the data. Result used in the methodology:
--   the data runs to 3 Dec 2017, so December is INCOMPLETE (only 3 days).
-- (The two month queries are the same, only the sort order differs.)
-- ---------------------------------------------------------------------
select min(created_at) as first_tweet_at , max(created_at) as last_tweet_at
from twitter_support.tweets_clean;

select timestamp_trunc(created_at, month) as tweet_month , count(*) as n_tweets
from twitter_support.tweets_clean
group by tweet_month
order by n_tweets desc;

select timestamp_trunc(created_at, month) as tweet_month , count(*) as n_tweets
from twitter_support.tweets_clean
group by tweet_month
order by n_tweets asc;


-- ---------------------------------------------------------------------
-- STEP 5: Sanity check of the parent/child link (self-join)
-- Why: a reply points to its parent with parent_tweet_id. A table joined to ITSELF
-- (f = parent, s = child) shows whether this link works. Only 10 rows are needed to see it.
-- ---------------------------------------------------------------------
select f.* , s.*
from twitter_support.tweets_clean as f
join twitter_support.tweets_clean as s
  on f.tweet_id = s.parent_tweet_id
limit 10;
