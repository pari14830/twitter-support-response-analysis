# Business Recommendations

**Audience:** a support operations manager who must decide where to investigate first and where to reallocate staff.

These recommendations come from patterns in 2017 public Twitter data. They tell management **where to look**. They do not prove why response times are slow, so every recommendation ends with something to verify.

## Summary

| Priority | Recommendation | Evidence |
|---|---|---|
| 1 | Investigate AppleSupport first | 57,447 answered customer tweets waited over 60 min; 46.1% answered within 60 min |
| 2 | Then British_Airways, Tesco and hulu_support | 19,998, 15,848 and 14,768 answered customer tweets waited over 60 min |
| 3 | Check coverage at night, in the evening and at weekends | P90 of 613 to 664 min on Saturday and Sunday and roughly 500 to 670 min at night, against about 270 to 280 min in the afternoon |
| 4 | Look at two small but very slow brands | SCsupport (median 3,825 min) and DropboxSupport (median 1,404 min) |
| 5 | Treat the DM share as context | 27.6% overall, from 0.0% to 94.0% by brand |

## 1. Investigate AppleSupport first

- **Evidence:** AppleSupport has 106,567 answered customer tweets, a median of 70 minutes, a P90 of 446 minutes and only 46.1% answered within 60 minutes. That is 57,447 answered customer tweets waiting over an hour, almost three times as many as the next brand.
- **Why it comes first:** It combines high volume with a share below 50%, so a small improvement affects the most customers.
- **What to check:** Whether the delays come from certain hours or request types, and how much of the conversation continues in DM (52.6% of first replies move the customer to DM).
- **Uncertainty:** The 60-minute line is an assumption. If the target is stricter or looser, the numbers change, but AppleSupport stays high because of its volume.

## 2. Then British_Airways, Tesco and hulu_support

- **British_Airways:** only 16.7% answered within 60 minutes (24,002 answered customer tweets, median 170 min). The lowest share among the top 5 brands by answered tweets waiting over 60 minutes.
- **Tesco:** 25,226 answered customer tweets, 37.2% within 60 minutes, 15,848 waiting.
- **hulu_support:** median of 450 minutes (7.5 hours) and a P90 of 3,018 minutes. The longest typical wait among the top 5.
- **What to check:** Whether the delays are concentrated in specific hours or on specific days. The dashboard's brand filter on the Time Patterns page shows this for each brand.

## 3. Check coverage at night, in the evening and at weekends

- **Evidence:** The median stays near 20 minutes in every hour and on every weekday, so most customers are served quickly. The slowest 10% wait much longer at night and in the evening (UTC) and at weekends: P90 of 613 minutes on Saturday and 664 on Sunday, against 362 to 487 minutes on weekdays.
- **Possible reading:** Fewer people may be answering at those times. This is a hypothesis, because the data contains no staffing or shift information.
- **What to check:** The brands' own rosters and queue data for those hours, in local time, before moving any staff. Hours in this analysis are UTC, and brands operate in different time zones.

## 4. Look at two small but very slow brands

- **Evidence:** SCsupport has 1,025 answered customer tweets, a median of 3,825 minutes (about 2.7 days) and 2.4% answered within 60 minutes. DropboxSupport has 4,499 answered customer tweets, a median of 1,404 minutes and 8.0% within 60 minutes.
- **Why they are separate from the priority order:** They affect fewer customers than the large brands, so they rank lower by count, but their waits are the longest in the list.
- **What to check:** Whether Twitter is a minor channel for them and receives little attention, or whether something else explains the delay.

## 5. Treat the DM share as context

- **Evidence:** 27.6% of first replies move the customer to DM. DoorDash_Help (94.0%), TMobileHelp (83.3%), CenturyLinkHelp (81.3%), Postmates_Help (77.5%), comcastcares (75.1%) and AskPayPal (73.9%) are highest. The lowest are TwitterSupport (0.0%), Walmart (0.2%) and hulu_support (0.5%).
- **Why not a target:** A high DM share is not bad in itself. TMobileHelp has a DM share of 83.3% and a median first response of 2 minutes. It can mean the brand quickly takes the conversation to a private channel.
- **What to check:** If management wants to judge these brands fairly, it needs DM data, which this dataset does not contain.

## Options if DM hand-offs matter to management

The public data shows that many brands ask customers to continue in a private message, but not what happens afterwards. The DM share in this project is based on a keyword rule on the first brand reply. These are options for learning more. They were not tested in this project.

| Option | What it would answer | Effort | Limit |
|---|---|---|---|
| 1. Keyword rule (used here) | How often the first reply moves the customer to DM | Low | Misses other wording and later replies |
| 2. Semantic search (for example a vector database such as Chroma) on a sample of replies | Which other wordings brands use for moving customers to DM, so the keyword list can be extended | Medium | Returns examples, not exact counts |
| 3. A text classifier trained on hand-labelled replies | A DM flag with a measured error rate | Medium to high | Needs a labelled sample and regular checks |
| 4. The brand's own DM data | What happens after the hand-off: response time, resolution, satisfaction | Depends on access | Not in this dataset |

Only option 4 can show whether customers were helped. Options 1 to 3 improve how well the hand-off is detected, but they cannot show what happens inside the private conversation.

## What data would be needed to confirm the causes

The public data cannot answer why delays happen. To move from "where" to "why", management would need:

- staffing or shift data by hour, in local time;
- resolution outcomes and customer satisfaction scores;
- DM response times;
- the number of customers who were not answered at all (in this data, 6.8% of first customer tweets have no direct brand reply, but they cannot be assigned to a brand).

## Limits

See `limitations.md`.
