# Methodology

## 1. Business question

A support operations manager wants to know where first-response performance breaks down on Twitter, so they can decide where to investigate first. The questions and objectives are in `documentation/project_scope.md`. This is an analysis of historical data (2017): it shows where to look, not what the cause is.

## 2. Data

- Source: *Customer Support on Twitter* (Kaggle, published by "thoughtvector").
- Size: 2,811,774 tweets from 108 brand support accounts and their customers.
- Period: 99.3% of conversations (1,156,398 of 1,164,365) start between 1 October and 3 December 2017. A small tail of 7,967 conversations starts earlier, including a few tweets from 2008 to 2016, which are mostly parent tweets of 2017 conversations. December is incomplete: the data ends on 3 December 2017.
- Public tweets only. Private DM conversations are not included.

## 3. Pipeline

| Step | Tool | What happens |
|---|---|---|
| 1. Audit and cleaning | Python (Pandas, Jupyter) | Inspect the file, parse timestamps, check data quality, export a cleaned file for BigQuery |
| 2. Analysis tables | SQL on Google BigQuery | Build the conversation table, brand KPIs, hour and weekday patterns, DM flag |
| 3. Dashboard | Power BI (Import mode) | Star-style model, DAX measures, three-page dashboard |

The headline KPIs on the dashboard were checked against SQL results (see section 7).

## 4. Building the conversation table

1. **Reply pairs.** A self-join of the tweets table: a customer tweet (`inbound = TRUE`) is paired with each brand reply (`inbound = FALSE`) whose `in_response_to_tweet_id` equals the customer tweet's ID. Result: 1,261,888 pairs, which matches the Python audit. The multi-value `response_tweet_id` column (comma-separated reply IDs) is not needed, because every brand reply stores its parent in `in_response_to_tweet_id`.
2. **First reply only.** `ROW_NUMBER() OVER (PARTITION BY customer_tweet_id ORDER BY response_time, reply_time)` keeps one row per customer tweet. 97,523 pairs are later replies to tweets that were already answered and are excluded. Result: **1,164,365 conversations**, one row each.
3. **Flags and time parts.** Each conversation gets the customer-tweet hour and weekday (UTC), an outlier flag, and a DM flag.

## 5. KPI definitions

| KPI | Definition |
|---|---|
| First response time | Timestamp of the brand's first reply minus timestamp of the customer tweet, in whole minutes |
| Median | 50th percentile of first response time |
| P90 | 90th percentile: 90% of conversations were answered within this time |
| % answered within 60 min | Conversations with first response time of 60 minutes or less, divided by all conversations |
| Customers waiting over 60 min | Count of conversations with first response time above 60 minutes |
| DM handoff share | Share of conversations where the first brand reply contains the whole word "dm" (case-insensitive) |

**Why median and P90, not the average.** The distribution is strongly right-skewed: most replies come within minutes, a few take days. An average would be pulled up by the tail and describe nobody's real experience. The median shows the typical customer, and the P90 shows how bad it gets for the slowest 10%.

## 6. Analytical decisions and their reasons

- **Minimum sample.** Brand rankings use only brands with **more than 1,000 conversations**. Below that, a few conversations can move the median, P90 and shares too much. (All 108 brands have at least 100 conversations.)
- **SLA thresholds.** The 60-minute target is an assumption made by the analyst, not a company standard.
- **Outliers.** 1,715 conversations took more than 7 days (10,080 minutes). They are flagged (`is_outlier`) and kept, not deleted, and the dashboard shows them as the last histogram bucket. In the audit, the longest reply pair was about 5 years apart, most likely an old customer tweet that a brand answered in 2017.
- **Time zones.** Hours and weekdays are in **UTC**. Brands operate in different time zones, so a UTC hour is a different local hour for different brands.
- **Priority list.** A brand is on the priority list when it has more than 1,000 conversations **and** fewer than 50% answered within 60 minutes. The list is ranked by the **number of customers who waited over 60 minutes**. This combines volume and slowness in one understandable number, and replaces a weighted score whose weights would be arbitrary.
- **DM flag.** A keyword rule ("dm" as a whole word in the first brand reply). A manual check of 10 flagged replies supported the rule. The rule misses wording such as "direct message" or "private message", so the share is a lower bound.
- **Percentiles.** SQL uses `APPROX_QUANTILES`; Power BI uses the exact `MEDIAN` and `PERCENTILE.INC`. The dashboard values matched the SQL values.
- **Causality.** Patterns are reported as associations. The data has no staffing, shift or queue information, so explanations are hypotheses.

## 7. Validation

| Check | BigQuery | Power BI | Result |
|---|---|---|---|
| Total conversations | 1,164,365 | 1,164,365 | match |
| Median first response | 19 min | 19 min | match |
| P90 first response | 472 min | 472 min | match |
| Answered within 60 min | 69% | 69% | match |
| Customers waiting over 60 min | 362,348 | 362,348 | match |
| DM share | 26% | 26% | match |
| Histogram buckets | sum of 7 buckets | 1,164,365 | match |
| Outlier bucket | 1,715 | 1,715 | match after aligning the bucket boundary |

Note on the histogram: the bucket "30-60 min" covers 30 to under 60 minutes, while the KPI "answered within 60 min" also includes replies of exactly 60 minutes. The first three buckets add up to 799,427, while the KPI counts 802,017 (69%). The difference of 2,590 conversations is those answered in exactly 60 minutes, which sit in the next bucket.

One small difference was found and fixed: the outlier flag used "more than 7 days" while the histogram bucket used "7 days or more", which put one conversation of exactly 10,080 minutes in a different group. The bucket rule was aligned with the flag.
