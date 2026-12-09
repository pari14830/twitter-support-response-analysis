# Limitations

This analysis shows **where** first-response time is slow. It cannot show **why**. The limits below affect how the results should be read.

## Data limits

| Limitation | Why it matters | How it is handled |
|---|---|---|
| **Public tweets only.** Private messages (DMs) are not in the data. | Part of a conversation may continue privately, so a slow public reply is not always a slow resolution. | The DM share is reported as context only, and no conclusion is drawn about what happens in DMs. |
| **Customer tweets without a brand reply are mostly absent.** Among the 787,346 first customer tweets, 733,498 (93.2%) have a direct brand reply and 53,848 (6.8%) do not. | Some of the 53,848 were answered further down the thread, so 6.8% is an upper bound for ignored first tweets. The tweets without a reply cannot be assigned to a brand, so a reply rate per brand cannot be measured, and brands that ignore many customers may look better than they are. | The results describe how fast brands answer when they answer. No ranking of unanswered tweets is made. |
| **No resolution outcome, satisfaction score or agent information.** | A fast first reply does not mean the problem was solved, and a slow one does not mean it was not. | The project measures first response time only. |
| **The data is from 2017.** | Results describe past performance and say nothing about how the brands perform today. | The project is presented as a historical analysis and a demonstration of method. |
| **Timestamps are in UTC.** | Brands work in different time zones (mostly UK and US), so one UTC hour is a different local hour for different brands. | Hour and weekday charts are labelled "UTC". Results are read as UTC patterns, not as local working hours. |

## Coverage of the data

- **Period.** 99.3% of answered customer tweets (1,156,398 of 1,164,365) were written between 1 October and 3 December 2017. The remaining 7,967 carry earlier dates and are kept.
- **December is incomplete.** The data ends on 3 December 2017.
- **Early October.** Daily volume in the first days of October is low and rises quickly. This may reflect how the data was collected, but the data cannot confirm it.
- **Late November.** One day shows a sharp drop in volume (to roughly 6,000 answered tweets). The cause is not known and was not investigated.
- **Follow-up tweets.** 37.0% of the answered customer tweets are follow-ups inside a thread (`is_conversation_start = FALSE`). They are kept, because each one is a customer message with its own brand reply. For a follow-up, the response time is measured from that follow-up, not from the start of the thread. A check with thread openers only (733,498 rows) is in the methodology and gives a median of 24 min, a P90 of 550 min and 64.7% within 60 min.

## Method limits

- **First reply only.** Each answered customer tweet is measured by the brand's first reply. Later replies are not analysed, and conversation length (number of messages per conversation) is not part of the project.
- **DM flag is a lower bound.** An answered tweet counts as a DM hand-off when the first brand reply contains "dm" or "dms" as a whole word, or the phrase "direct message" or "private message". Other wording (for example "message us") and later replies are missed, and a mention of email (5.9% of first replies) is not counted. The wording matters: using only the whole word "dm" gives 26.1% overall instead of 27.6%, and changes some brands a lot (HPSupport 5.2% against 31.8%). The DM shares compare brands, but they are not exact.
- **The 60-minute line is an assumption.** It is an analyst-defined service level, not a standard from any brand. A different threshold would change the priority list.
- **Minimum of 1,000 answered tweets.** Brand rankings include only brands above this size, so smaller brands are not ranked, even if they are slow. Two such brands are mentioned in the recommendations.
- **Approximate percentiles in SQL.** BigQuery's `APPROX_QUANTILES` is approximate. Power BI uses exact values, so the two can differ slightly. The headline KPIs were checked and match.
- **Outliers are kept.** Answered tweets slower than 7 days (1,715) are flagged, not removed. They have little effect on the median and P90 but are visible in the last histogram bucket.

## Interpretation limits

- Patterns are **associations, not causes**. The data has no staffing, shift or queue information.
- Because hours are in UTC, a slow UTC hour may match different local hours for different brands.
- Brand totals mix different kinds of requests, so a brand's average hides differences inside it.
