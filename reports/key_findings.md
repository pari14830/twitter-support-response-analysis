# Key Findings

All figures come from the dashboard (`powerbi/dashboard.pbix`) and were checked against the BigQuery tables. Hours and weekdays are in UTC. Patterns are associations, not proven causes.

## 1. Most first replies are fast, but a long tail waits hours

**Business question:** How quickly do customers get a first reply?

**Method:** First response time = first brand reply minus customer tweet, in whole minutes, for 1,164,365 conversations. Median and P90 are used instead of the average because a few very slow replies pull the average up.

**Result**

| KPI | Value |
|---|---|
| Conversations | 1,164,365 |
| Median first response | 19 min |
| P90 first response | 472 min (about 8 hours) |
| Answered within 60 min | 69% |
| Waited longer than 60 min | 362,348 conversations |

| Response time bucket | Conversations |
|---|---|
| Under 5 min | 255,164 |
| 5 to 30 min | 421,922 |
| 30 to under 60 min | 122,341 |
| 1 to 6 hours | 226,940 |
| 6 to 24 hours | 98,818 |
| 1 to 7 days | 37,465 |
| Over 7 days | 1,715 |

The first three buckets add up to 799,427. The KPI "answered within 60 min" counts 802,017 (69%) because it also includes replies of exactly 60 minutes, which sit in the next bucket.

**Why it matters:** The typical customer is served quickly, so the problem sits in a minority of conversations. A single average would hide this.

**Limitation:** The 60-minute line is an analyst-defined service level, not a brand's promise.

**Recommendation:** Manage the slow tail (P90, share waiting over 60 min), not only the average.

## 2. Some large brands account for most of the waiting

**Business question:** Which brands are slowest, and where do the most customers wait?

**Method:** Brands with more than 1,000 conversations and fewer than 50% answered within 60 minutes form the priority list, ranked by the number of conversations that waited over 60 minutes. This combines volume and slowness in one transparent number.

**Result (top of the priority list)**

| Brand | Conversations | Median (min) | P90 (min) | Answered within 60 min | Waited over 60 min |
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

Among the 5 brands with the most conversations waiting, British_Airways has the lowest share answered within an hour and hulu_support has the longest typical wait. Further down the list, AskPayPal has an even longer median and a lower share.

Two smaller brands are very slow but affect fewer customers: SCsupport (1,025 conversations, median 3,825 min, 2.4% within 60 min) and DropboxSupport (4,499 conversations, median 1,404 min, 8.0% within 60 min).

For contrast, several large brands answer very fast: TMobileHelp (median 2 min, 98.2% within 60 min), VirginTrains (median 3 min, 99.7%) and AmazonHelp (median 10 min, 96.4%), the largest brand by volume.

**Why it matters:** AppleSupport is the largest brand after AmazonHelp. Its share within an hour is below 50%, so it has by far the most waiting conversations, and a small improvement there affects the most customers.

**Limitation:** Ranking by count favours large brands. A small brand with a very bad share can be missed, which is why the two smaller brands are named above.

**Recommendation:** Investigate AppleSupport first, then British_Airways, Tesco and hulu_support.

## 3. The slowest 10% wait longest at night, in the evening and at weekends

**Business question:** Which hours and weekdays perform worst?

**Method:** Median and P90 by the hour and weekday of the customer tweet (UTC), plus a comparison of conversation volume with P90 for each hour.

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

**Method:** A conversation counts as a DM hand-off when the first brand reply contains the whole word "dm". The share is reported for brands with more than 1,000 conversations.

**Result:** Overall, 26% of first replies mention DM. By brand:

| Brand | DM share |
|---|---|
| DoorDash_Help | 90% |
| TMobileHelp | 82% |
| CenturyLinkHelp | 79% |
| Postmates_Help | 77% |
| AskPayPal | 72% |
| comcastcares | 72% |
| AppleSupport | 52% |
| AmazonHelp | 1% |

**Why it matters:** For brands with a high DM share, part of the conversation continues out of sight, so their public response times describe only the first step.

**Limitation:** The rule is a lower bound (it checks only the first reply and one keyword) and was checked manually on 10 replies. A high DM share is not a problem in itself: TMobileHelp has the second-highest DM share and a median of 2 minutes.

**Recommendation:** Treat the DM share as context when comparing brands. Do not read it as good or bad.
