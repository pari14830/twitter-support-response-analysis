# Limitations

This analysis shows **where** first-response time is slow. It cannot show **why**. The limits below affect how the results should be read.

## Data limits

| Limitation | Why it matters | How it is handled |
|---|---|---|
| **Public tweets only.** Private messages (DMs) are not in the data. | Part of a conversation may continue privately, so a slow public reply is not always a slow resolution. | The DM share is reported as context only, and no conclusion is drawn about what happens in DMs. |
| **Only conversations where a brand replied are included.** | Customers who were ignored cannot be measured, so the results describe how fast brands answer when they answer, not how many customers go unanswered. | Stated in the methodology and the README. No claim is made about unanswered tweets. |
| **No resolution outcome, satisfaction score or agent information.** | A fast first reply does not mean the problem was solved, and a slow one does not mean it was not. | The project measures first response time only. |
| **The data is from 2017.** | Results describe past performance and say nothing about how the brands perform today. | The project is presented as a historical analysis and a demonstration of method. |
| **Timestamps are in UTC.** | Brands work in different time zones (mostly UK and US), so one UTC hour is a different local hour for different brands. | Hour and weekday charts are labelled "UTC". Results are read as UTC patterns, not as local working hours. |

## Coverage of the data

- **Period.** 99.3% of conversations (1,156,398 of 1,164,365) start between 1 October and 3 December 2017. The remaining 7,967 carry earlier dates and stay in the data because they are needed to link replies.
- **December is incomplete.** The data ends on 3 December 2017.
- **Early October.** Daily volume in the first days of October is low and rises quickly. This may reflect how the data was collected, but the data cannot confirm it.
- **Late November.** One day shows a sharp drop in volume (to roughly 6,000 conversations). The cause is not known and was not investigated.
- **Thread tweets.** Some customer tweets are themselves replies within a thread (`is_conversation_start = FALSE`). They are kept and counted as conversations. Their share was not quantified.

## Method limits

- **First reply only.** Each conversation is measured by the brand's first reply. Later replies are not analysed, and conversation length (number of messages per conversation) is not part of the project.
- **DM flag is a lower bound.** A conversation counts as a DM hand-off when the first brand reply contains the whole word "dm". Other wording ("direct message", "private message") and later replies are missed. The rule was checked manually on 10 flagged replies only, so the DM shares compare brands roughly and are not exact.
- **The 60-minute line is an assumption.** It is an analyst-defined service level, not a standard from any brand. A different threshold would change the priority list.
- **Minimum of 1,000 conversations.** Brand rankings include only brands above this size, so smaller brands are not ranked, even if they are slow. Two such brands are mentioned in the recommendations.
- **Approximate percentiles in SQL.** BigQuery's `APPROX_QUANTILES` is approximate. Power BI uses exact values, so the two can differ slightly. The headline KPIs were checked and match.
- **Outliers are kept.** Conversations slower than 7 days (1,715) are flagged, not removed. They have little effect on the median and P90 but are visible in the last histogram bucket.

## Interpretation limits

- Patterns are **associations, not causes**. The data has no staffing, shift or queue information.
- Because hours are in UTC, a slow UTC hour may match different local hours for different brands.
- Brand totals mix different kinds of requests, so a brand's average hides differences inside it.
