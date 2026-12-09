# Key Findings

All figures come from the dashboard (`powerbi/dashboard.pbix`) and were checked against the BigQuery tables. The robustness check in section 2 comes from BigQuery only. Hours and weekdays are in UTC. Patterns are associations, not proven causes.

## 1. Most first replies are fast, but a long tail waits hours

**Business question:** How quickly do customers get a first reply?

**Method:** First response time = first brand reply minus customer tweet, in whole minutes, for 1,164,365 answered customer tweets. Median and P90 are used instead of the average because a few very slow replies pull the average up.

**Result**

| KPI | Value |
|---|---|
| Answered customer tweets | 1,164,365 |
| Median first response | 19 min |
| P90 first response | 472 min (about 8 hours) |
| Answered within 60 min | 69% |
| Waited longer than 60 min | 362,348 answered customer tweets |

| Response time bucket | Answered tweets |
|---|---|
| Under 5 min | 255,164 |
| 5 to 30 min | 421,922 |
| 30 to under 60 min | 122,341 |
| 1 to 6 hours | 226,940 |
| 6 to 24 hours | 98,818 |
| 1 to 7 days | 37,465 |
| Over 7 days | 1,715 |

The first three buckets add up to 799,427. The KPI "answered within 60 min" counts 802,017 (69%) because it also includes replies of exactly 60 minutes, which sit in the next bucket.

**Why it matters:** The typical customer is served quickly, so the problem sits in a minority of answered customer tweets. A single average would hide this.

**Limitation:** The 60-minute line is an analyst-defined service level, not a brand's promise.

**Recommendation:** Manage the slow tail (P90, share waiting over 60 min), not only the average.

## 2. A few large brands account for a large share of the waiting

**Business question:** Which brands are slowest, and where do the most customers wait?

**Method:** Brands with more than 1,000 answered customer tweets and fewer than 50% answered within 60 minutes form the priority list, ranked by the number of answered customer tweets that waited over 60 minutes. This combines volume and slowness in one transparent number.

**Result (top of the priority list)**

| Brand | Answered tweets | Median (min) | P90 (min) | Answered within 60 min | Waited over 60 min |
|---|---|---|---|---|---|
| AppleSupport | 106,567 | 70 | 446 | 46.1% | 57,447 |
| British_Airways | 24,002 | 170 | 580 | 16.7% | 19,998 |
| Tesco | 25,226 | 91 | 512 | 37.2% | 15,848 |
| hulu_support | 21,413 | 450 | 3,018 | 31.0% | 14,768 |
| XboxSupport | 20,182 | 77 | 510 | 42.0% | 11,699 |
| ATVIAssist | 16,865 | 379 | 7,831 | 35.2% | 10,921 |
| AskTarget | 13,103 | 138 | 552 | 25.3% | 9,787 |
| AskPayPal | 11,092 | 1,037 | 1,975 | 13.5% | 9,595 |
| O2 | 15,933 | 78 | 810 | 42.7% | 9,123 |

Among the 5 brands with the most answered customer tweets waiting, British_Airways has the lowest share answered within an hour and hulu_support has the longest typical wait. Further down the list, AskPayPal has an even longer median and a lower share.

Two smaller brands are very slow but affect fewer customers: SCsupport (1,025 answered customer tweets, median 3,825 min, 2.4% within 60 min) and DropboxSupport (4,499 answered customer tweets, median 1,404 min, 8.0% within 60 min).

For contrast, several large brands answer very fast: TMobileHelp (median 2 min, 98.2% within 60 min), VirginTrains (median 3 min, 99.7%) and AmazonHelp (median 10 min, 96.4%), the largest brand by volume.

**Why it matters:** AppleSupport is the largest brand after AmazonHelp. Its share within an hour is below 50%, so it has by far the most waiting answered tweets, and a small improvement there helps the most customers.

**Limitation:** Ranking by count favours large brands. A small brand with a very bad share can be missed, which is why the two smaller brands are named above.

**Robustness check:** When only the first tweet of each thread is counted (733,498 rows), AppleSupport (43,503 waiting over 60 min) and British_Airways (13,535) are still the top two. Positions 3 to 5 change (SpotifyCares, hulu_support and Tesco in the visible top 5), and SpotifyCares enters because its share within an hour is 49.4%, just under the 50% cut-off. See `sql/06_conversation_definition_check.sql`.

**Recommendation:** Investigate AppleSupport first, then British_Airways, Tesco and hulu_support.

## 3. The slowest 10% wait longest at night, in the evening and at weekends

**Business question:** Which hours and weekdays perform worst?

**Method:** Median and P90 by the hour and weekday of the customer tweet (UTC), plus a comparison of answered-tweet volume with P90 for each hour.

**Result**

- The median stays close to 20 minutes in every hour and on every weekday (17 to 24 minutes by weekday).
- The P90 is highest roughly between 20:00 and 06:00 UTC (about 500 to 670 minutes) and lowest in the afternoon (about 270 to 280 minutes). These hourly values are read from the chart and are approximate.
- By weekday, the P90 is highest on Saturday (613 min) and Sunday (664 min), against 362 to 487 minutes from Monday to Friday.

| Weekday | Median (min) | P90 (min) |
|---|---|---|
| Monday | 20 | 487 |
| Tuesday | 18 | 411 |
| Wednesday | 17 | 409 |
| Thursday | 18 | 362 |
| Friday | 18 | 393 |
| Saturday | 24 | 613 |
| Sunday | 23 | 664 |

- The slowest hours are not simply the busiest hours. Some busy afternoon hours (about 14:00 to 17:00) have a low P90, while some quiet night hours have a high one. The busy evening hours around 20:00 and 21:00 are slow as well. The pattern follows the time of day.

**Why it matters:** The typical reply stays fast, but customers who tweet outside the main working hours or at weekends are the ones who wait the longest.

**Limitation:** Hours are in UTC, and brands work in different time zones. The data has no staffing information, so the cause is unknown.

**Recommendation:** Check coverage at night, in the evening and at weekends (see `business_recommendations.md`).

## 4. Brands differ widely in how often they move customers to DM

**Business question:** Do some brands move customers to DM more often than others?

**Method:** An answered tweet counts as a DM hand-off when the first brand reply contains "dm" or "dms" as a whole word, or the phrase "direct message" or "private message". The share is reported for brands with more than 1,000 answered customer tweets.

**Result:** Overall, 27.6% of first replies move the customer to DM. By brand:

| Brand | DM share |
|---|---|
| DoorDash_Help | 94.0% |
| TMobileHelp | 83.3% |
| CenturyLinkHelp | 81.3% |
| Postmates_Help | 77.5% |
| comcastcares | 75.1% |
| AskPayPal | 73.9% |
| AppleSupport | 52.6% |
| hulu_support | 0.5% |
| TwitterSupport | 0.0% |

**Why it matters:** For brands with a high DM share, part of the conversation continues out of sight, so their public response times describe only the first step.

**Limitation:** The rule is a lower bound (it checks only the first reply and a fixed list of wordings). The wording matters: using only the whole word "dm" gives 26.1% overall, and changes some brands a lot (HPSupport 5.2% against 31.8%). A high DM share is not a problem in itself: TMobileHelp has the second-highest DM share and a median of 2 minutes.

**Recommendation:** Treat the DM share as context when comparing brands. Do not read it as good or bad.
