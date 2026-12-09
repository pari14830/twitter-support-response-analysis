# Data

The raw data is **not included** in this repository because of its size.

## Source

**Customer Support on Twitter**, published on Kaggle by "thoughtvector":
https://www.kaggle.com/datasets/thoughtvector/customer-support-on-twitter

About 2.8 million public tweets between customers and 108 brand support accounts. Most tweets fall between 1 October and 3 December 2017.

## How to reproduce

1. Download the dataset from Kaggle and place `twcs.csv` in this folder (`data/twcs.csv`).
2. Run `notebooks/01_data_audit.ipynb`, then `notebooks/02_data_cleaning.ipynb`. The second notebook writes the parquet files to `data/processed/`.
3. Upload the parquet files to BigQuery and run the scripts in `sql/` in order (01 to 06; 06 is an optional robustness check).

## Folder content

| Path | Content | In GitHub |
|---|---|---|
| `twcs.csv` | Original Kaggle file | No (too large) |
| `processed/tweets.parquet` | Cleaned tweets with parsed UTC timestamps | No (too large) |
| `processed/tweets_slim.parquet` | Cleaned tweets without customer text (full file, before the split) | No (too large) |
| `processed/tweets_part1.parquet`, `tweets_part2.parquet` | Same data without customer text, split into two files for upload | No (too large) |

## Columns of the original file

| Column | Meaning |
|---|---|
| `tweet_id` | Unique tweet ID |
| `author_id` | Customer number or brand support account |
| `inbound` | `True` if written by a customer, `False` if written by a brand |
| `created_at` | Timestamp (UTC) |
| `text` | Tweet text |
| `response_tweet_id` | ID(s) of replies to this tweet (can be several, comma-separated) |
| `in_response_to_tweet_id` | ID of the tweet this one replies to |

## Known limitations

- Public tweets only; private messages (DMs) are not in the data.
- Customer tweets without a brand reply are mostly absent (6.8% of first customer tweets have no direct brand reply in the data), and they cannot be assigned to a brand, so a reply rate per brand cannot be measured.
- The data has no resolution outcome, satisfaction score or agent information.
- All timestamps are UTC; brands operate in different time zones.
- The data is from 2017, so results describe past performance, not current performance.
