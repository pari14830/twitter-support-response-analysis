# Business Recommendations

**Audience:** a support operations manager who must decide where to investigate first and where to reallocate staff.

These recommendations come from patterns in 2017 public Twitter data. They tell management **where to look**. They do not prove why response times are slow, so every recommendation ends with something to verify.

## Summary

| Priority | Recommendation | Evidence |
|---|---|---|
| 1 | Investigate AppleSupport first | 57,447 conversations waited over 60 min; 46.1% answered within 60 min |
| 2 | Then British_Airways, Tesco and hulu_support | 19,998, 15,848 and 14,768 conversations waited over 60 min |
| 3 | Check coverage at night, in the evening and at weekends | P90 of 613 to 664 min on Saturday and Sunday and roughly 500 to 670 min at night, against about 270 to 280 min in the afternoon |
| 4 | Look at two small but very slow brands | SCsupport (median 3,825 min) and DropboxSupport (median 1,404 min) |
| 5 | Treat the DM share as context | 26% overall, from 1% to 90% by brand |

## 1. Investigate AppleSupport first

- **Evidence:** AppleSupport has 106,567 conversations, a median of 70 minutes, a P90 of 446 minutes and only 46.1% answered within 60 minutes. That is 57,447 conversations waiting over an hour, almost three times as many as the next brand.
- **Why it comes first:** It combines high volume with a share below 50%, so a small improvement affects the most customers.
- **What to check:** Whether the delays come from certain hours or request types, and how much of the conversation continues in DM (52% of first replies mention DM).
- **Uncertainty:** The 60-minute line is an assumption. If the target is stricter or looser, the numbers change, but AppleSupport stays high because of its volume.

## 2. Then British_Airways, Tesco and hulu_support

- **British_Airways:** only 16.7% answered within 60 minutes (24,002 conversations, median 170 min). The lowest share among the top 5 brands by customers waiting.
- **Tesco:** 25,226 conversations, 37.2% within 60 minutes, 15,848 waiting.
- **hulu_support:** median of 450 minutes (7.5 hours) and a P90 of 3,018 minutes. The longest typical wait among the top 5.
- **What to check:** Whether the delays are concentrated in specific hours or on specific days. The dashboard's brand filter on the Time Patterns page shows this for each brand.

## 3. Check coverage at night, in the evening and at weekends

- **Evidence:** The median stays near 20 minutes in every hour and on every weekday, so most customers are served quickly. The slowest 10% wait much longer at night and in the evening (UTC) and at weekends: P90 of 613 minutes on Saturday and 664 on Sunday, against 362 to 487 minutes on weekdays.
- **Possible reading:** Fewer people may be answering at those times. This is a hypothesis, because the data contains no staffing or shift information.
- **What to check:** The brands' own rosters and queue data for those hours, in local time, before moving any staff. Hours in this analysis are UTC, and brands operate in different time zones.

## 4. Look at two small but very slow brands

- **Evidence:** SCsupport has 1,025 conversations, a median of 3,825 minutes (about 2.7 days) and 2.4% answered within 60 minutes. DropboxSupport has 4,499 conversations, a median of 1,404 minutes and 8.0% within 60 minutes.
- **Why they are separate from the priority order:** They affect fewer customers than the large brands, so they rank lower by count, but their waits are the longest in the list.
- **What to check:** Whether Twitter is a minor channel for them and receives little attention, or whether something else explains the delay.

## 5. Treat the DM share as context

- **Evidence:** 26% of first replies mention DM. DoorDash_Help (90%), TMobileHelp (82%), CenturyLinkHelp (79%), Postmates_Help (77%), AskPayPal (72%) and comcastcares (72%) are highest. AmazonHelp is at 1%.
- **Why not a target:** A high DM share is not bad in itself. TMobileHelp has a DM share of 82% and a median first response of 2 minutes. It can mean the brand quickly takes the conversation to a private channel.
- **What to check:** If management wants to judge these brands fairly, it needs DM data, which this dataset does not contain.

## What data would be needed to confirm the causes

The public data cannot answer why delays happen. To move from "where" to "why", management would need:

- staffing or shift data by hour, in local time;
- resolution outcomes and customer satisfaction scores;
- DM response times;
- the number of customers who were not answered at all.

## Limits

See `limitations.md`.
