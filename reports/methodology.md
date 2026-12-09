# Methodology

## 1. Business question

A support operations manager wants to know where first-response performance breaks down on Twitter, so they can decide where to investigate first. The questions and objectives are in `documentation/project_scope.md`. This is an analysis of historical data (2017): it shows where to look, not what the cause is.

## 2. Data

- Source: *Customer Support on Twitter* (Kaggle, published by "thoughtvector").
- Size: 2,811,774 tweets from 108 brand support accounts and their customers.
- Period: 99.3% of answered customer tweets (1,156,398 of 1,164,365) were written between 1 October and 3 December 2017. A small tail of 7,967 is dated earlier, including a few tweets from 2008 to 2016. December is incomplete: the data ends on 3 December 2017.
- Public tweets only. Private DM conversations are not included.

## 3. Pipeline

| Step | Tool | What happens |
|---|---|---|
| 1. Audit and cleaning | Python (Pandas, Jupyter) | Inspect the file, parse timestamps, check data quality, export a cleaned file for BigQuery |
| 2. Analysis tables | SQL on Google BigQuery | Build the `conversations` table, brand KPIs, hour and weekday patterns, DM flag |
| 3. Dashboard | Power BI (Import mode) | Star-style model, DAX measures, three-page dashboard |

The headline KPIs on the dashboard were checked against SQL results (see section 7).

## 4. Building the `conversations` table (one row per answered customer tweet)

1. **Reply pairs.** A self-join of the tweets table: a customer tweet (`inbound = TRUE`) is paired with each brand reply (`inbound = FALSE`) whose `in_response_to_tweet_id` equals the customer tweet's ID. Result: 1,261,888 pairs, which matches the Python audit. The multi-value `response_tweet_id` column (comma-separated reply IDs) is not needed, because every brand reply stores its parent in `in_response_to_tweet_id`.
2. **First reply only.** `ROW_NUMBER() OVER (PARTITION BY customer_tweet_id ORDER BY response_time, reply_time)` keeps one row per customer tweet. 97,523 pairs are later replies to tweets that were already answered and are excluded. Result: **1,164,365 answered customer tweets**, one row each.
3. **Flags and time parts.** Each answered customer tweet gets its hour and weekday (UTC), a flag for whether it opens a thread (`is_conversation_start`), an outlier flag, and a DM flag.

### Unit of analysis and robustness check

An *answered customer tweet* is a customer tweet that received at least one brand reply. This includes follow-up tweets written inside a thread, because each of them is a customer message that gets its own brand reply. The column `is_conversation_start` marks the tweets that open a thread (no parent tweet). 37.0% of the answered customer tweets are follow-ups.

To check that the results do not depend on counting follow-ups, the main KPIs were also calculated for thread openers only (`sql/06_conversation_definition_check.sql`):

| | All answered customer tweets | Thread openers only |
|---|---|---|
| Rows | 1,164,365 | 733,498 |
| Median first response | 19 min | 24 min |
| P90 first response | 472 min | 550 min |
| Answered within 60 min | 68.9% | 64.7% |
| Waiting over 60 min | 362,348 | 258,801 |

The speed figures are somewhat worse for thread openers, but the top two brands on the priority list (AppleSupport and British_Airways) are the same under both definitions. Positions 3 to 5 differ.

### Customer tweets without a brand reply

Of the 2,811,774 tweets, 1,537,843 are customer tweets and 787,346 of those open a thread. 733,498 of these thread openers (93.2%) have a direct brand reply in the data, and 53,848 (6.8%) do not. Some of the 53,848 were answered further down the thread, so 6.8% is an upper bound for ignored first tweets. Because the dataset appears to be built around brand replies, a reliable reply rate per brand cannot be measured.

## 5. KPI definitions

| KPI | Definition |
|---|---|
| First response time | Timestamp of the brand's first reply minus timestamp of the customer tweet, in whole minutes |
| Median | 50th percentile of first response time |
| P90 | 90th percentile: 90% of answered customer tweets were answered within this time |
| % answered within 60 min | Answered customer tweets with first response time of 60 minutes or less, divided by all answered customer tweets |
| Answered tweets waiting over 60 min | Count of answered customer tweets with first response time above 60 minutes |
| DM handoff share | Share of answered customer tweets where the first brand reply contains "dm" or "dms" as a whole word, or "direct message" or "private message" (case-insensitive) |

**Why median and P90, not the average.** The distribution is strongly right-skewed: most replies come within minutes, a few take days. An average would be pulled up by the tail and describe nobody's real experience. The median shows the typical customer, and the P90 shows how bad it gets for the slowest 10%.

## 6. Analytical decisions and their reasons

- **Minimum sample.** Brand rankings use only brands with **more than 1,000 answered customer tweets**. Below that, a few answered customer tweets can move the median, P90 and shares too much. (All 108 brands have at least 100 answered customer tweets.)
- **SLA thresholds.** The 60-minute target is an assumption made by the analyst, not a company standard.
- **Outliers.** 1,715 answered customer tweets took more than 7 days (10,080 minutes). They are flagged (`is_outlier`) and kept, not deleted, and the dashboard shows them as the last histogram bucket. In the audit, the longest reply pair was about 5 years apart, most likely an old customer tweet that a brand answered in 2017.
- **Time zones.** Hours and weekdays are in **UTC**. Brands operate in different time zones, so a UTC hour is a different local hour for different brands.
- **Priority list.** A brand is on the priority list when it has more than 1,000 answered customer tweets **and** fewer than 50% answered within 60 minutes. The list is ranked by the **number of answered tweets that waited over 60 minutes**. This combines volume and slowness in one understandable number, and avoids a weighted score, whose weights would be arbitrary.
- **DM flag.** A keyword rule on the first brand reply: "dm" or "dms" as a whole word, "direct message" or "private message". Checks by hand: 50 random replies with the word "dm" were all real DM requests, and 20 random HPSupport replies that matched only the phrases were all DM hand-offs (17 ask the customer to send a private message, 3 say the brand already replied privately). The wording matters: using only the whole word "dm" gives 26.1% instead of 27.6% overall, and changes some brands a lot (HPSupport 5.2% against 31.8%). Other wording and later replies are missed, so the share is a lower bound. Replies that mention email (5.9%) are not counted as DM.
- **Percentiles.** SQL uses `APPROX_QUANTILES`; Power BI uses the exact `MEDIAN` and `PERCENTILE.INC`. The dashboard values matched the SQL values.
- **Causality.** Patterns are reported as associations. The data has no staffing, shift or queue information, so explanations are hypotheses.

## 7. Validation

| Check | BigQuery | Power BI | Result |
|---|---|---|---|
| Total answered customer tweets | 1,164,365 | 1,164,365 | match |
| Median first response | 19 min | 19 min | match |
| P90 first response | 472 min | 472 min | match |
| Answered within 60 min | 69% | 69% | match |
| Answered tweets waiting over 60 min | 362,348 | 362,348 | match |
| DM share | 27.6% | 27.6% | match |
| Histogram buckets | sum of 7 buckets | 1,164,365 | match |
| Outlier bucket | 1,715 | 1,715 | match |

Note on the histogram: the bucket "30-60 min" covers 30 to under 60 minutes, while the KPI "answered within 60 min" also includes replies of exactly 60 minutes. The first three buckets add up to 799,427, while the KPI counts 802,017 (69%). The difference of 2,590 answered customer tweets is those answered in exactly 60 minutes, which sit in the next bucket.

**Outlier boundary.** The outlier flag and the last histogram bucket use the same rule (more than 7 days, i.e. above 10,080 minutes), so both show 1,715 answered customer tweets.
