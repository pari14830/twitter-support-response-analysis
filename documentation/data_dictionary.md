# Data Dictionary

## 1. Raw data (`twcs.csv`)

Source: *Customer Support on Twitter*, Kaggle (published by "thoughtvector"). 2,811,774 rows.

| Column | Type | Meaning |
|---|---|---|
| `tweet_id` | integer | Unique tweet ID |
| `author_id` | text | Customer number or brand support account |
| `inbound` | boolean | `True` if written by a customer, `False` if written by a brand |
| `created_at` | text | Timestamp, UTC (for example `Tue Oct 31 22:10:47 +0000 2017`) |
| `text` | text | Tweet text |
| `response_tweet_id` | text | ID(s) of replies to this tweet, comma-separated if several |
| `in_response_to_tweet_id` | decimal | ID of the tweet this one replies to (empty for the first tweet of a thread) |

## 2. BigQuery table `tweets`

Created from the parquet files exported by `notebooks/02_data_cleaning.ipynb`.

| Column | Meaning |
|---|---|
| `tweet_id` | Unique tweet ID |
| `author_id` | Customer number or brand account |
| `inbound` | `TRUE` for customer, `FALSE` for brand |
| `created_at_utc` | Timestamp as a number (nanoseconds); converted to a timestamp in `tweets_clean` |
| `text` | Tweet text (removed for customer tweets to reduce file size) |
| `parent_tweet_id` | ID of the tweet this one replies to (renamed from `in_response_to_tweet_id`) |

## 3. BigQuery table `conversations` (one row per answered customer tweet)

An answered customer tweet is a customer tweet that received at least one brand reply; only the first brand reply is used. The table keeps the name `conversations`. 1,164,365 rows. Built in `sql/02_response_time_kpis.sql`.

| Column | Type | Meaning |
|---|---|---|
| `customer_tweet_id` | integer | ID of the customer tweet (unique key) |
| `brand` | text | Brand account that wrote the first reply |
| `customer_tweet_time` | timestamp | When the customer tweeted (UTC) |
| `reply_time` | timestamp | When the brand's first reply was posted (UTC) |
| `response_minutes` | integer | First response time: `reply_time` minus `customer_tweet_time`, in whole minutes (seconds are cut off) |
| `customer_hour_utc` | integer | Hour of the customer tweet, 0 to 23 (UTC) |
| `reply_hour_utc` | integer | Hour of the brand reply, 0 to 23 (UTC) |
| `customer_weekday_num` | integer | Weekday of the customer tweet: 1 = Sunday … 7 = Saturday (BigQuery numbering) |
| `customer_weekday` | text | Weekday name of the customer tweet |
| `is_conversation_start` | boolean | `TRUE` if the customer tweet opens a thread (it has no parent tweet), `FALSE` if it is a follow-up inside a thread. 37.0% of the rows are `FALSE` |
| `is_outlier` | boolean | `TRUE` if `response_minutes` is greater than 10,080 (7 days) |
| `is_dm_handoff` | boolean | `TRUE` if the first brand reply contains "dm" or "dms" as a whole word, or "direct message" or "private message" (case-insensitive); a lower bound |

## 4. BigQuery table `brand_kpis` (one row per brand)

Built in `sql/03_brand_analysis.sql`. No minimum size is applied in the table; the threshold of more than 1,000 answered customer tweets is applied in the dashboard.

| Column | Meaning |
|---|---|
| `brand` | Brand account |
| `n_conversations` | Number of answered customer tweets |
| `median_minutes` | Median first response time (approximate, `APPROX_QUANTILES`) |
| `p90_response_minutes` | 90th percentile first response time (approximate) |
| `n_within_30min` | Answered customer tweets answered in 30 minutes or less |
| `n_within_60min` | Answered customer tweets answered in 60 minutes or less |
| `n_over_60min` | Answered customer tweets answered in more than 60 minutes |
| `pct_within_30min` | Share answered within 30 minutes (%) |
| `pct_within_60min` | Share answered within 60 minutes (%) |

## 4b. BigQuery table `brand_hour_kpis` (one row per brand and hour)

Built in `sql/04_time_patterns.sql`. Used by the brand drill-down on dashboard page 2.

| Column | Meaning |
|---|---|
| `brand` | Brand account |
| `hour_utc` | Hour of the customer tweet, 0 to 23 (UTC) |
| `n_conversations` | Number of answered customer tweets in that brand and hour |
| `median_response_minutes` | Median first response time (approximate, `APPROX_QUANTILES`) |
| `p90_response_minutes` | 90th percentile first response time (approximate) |
| `n_over_60min` | Answered customer tweets that waited more than 60 minutes |

## 5. Power BI

**Model:** `brand_kpis` (one side) is related one-to-many to `conversations` by `brand`, with a single filter direction.

**Calculated columns in `conversations`**

| Column | Meaning |
|---|---|
| `Response Bucket` | Groups `response_minutes` into 7 buckets: under 5 min, 5 to 30 min, 30 to under 60 min, 1 to 6 hours, 6 to 24 hours, 1 to 7 days, over 7 days |
| `Tweet Date` | Date of the customer tweet (without time), used for the daily volume chart |
| `Weekday Order` | `WEEKDAY(customer_tweet_time, 2)`: Monday = 1 … Sunday = 7, used to sort weekday names |

**Measures (DAX)**

| Measure | Definition |
|---|---|
| Answered Customer Tweets | `COUNTROWS(conversations)` |
| Median first response (min) | `MEDIAN(conversations[response_minutes])` |
| P90 first response (min) | `PERCENTILE.INC(conversations[response_minutes], 0.9)` |
| Answered within 60 min | Answered customer tweets with `response_minutes <= 60` divided by all answered customer tweets |
| Waiting over 60 min | Count of answered customer tweets with `response_minutes > 60` |
| DM Share | Answered customer tweets with `is_dm_handoff = TRUE` divided by all answered customer tweets |

The table `brand_hour_kpis` is also loaded into the model. The column "Waiting over 60 min" in the two tables on page 3 is the sum of `brand_hour_kpis[n_over_60min]`, which gives the same totals as the measure above.

Power BI percentiles are exact. The BigQuery percentiles in `brand_kpis` are approximate, so small differences are possible.
