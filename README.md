# Twitter Customer Support: Where Does Response Time Break Down?

An end-to-end data analytics project on 2017 Twitter customer support conversations, built with **Python, SQL (BigQuery) and Power BI**.

> **Business question:** A support operations manager wants to know where first-response time breaks down on Twitter, so they can decide where to investigate first and where to reallocate staff.

I work in Quality Assurance and Trust & Safety, where I investigate operational performance and root causes. This project applies that thinking to a large public dataset (2.8 million tweets), using SQL, Python and Power BI to find where customer support response time breaks down and where a manager should look first.

## Dashboard

![Executive overview](powerbi/screenshots/page1_overview.png)
![Time patterns](powerbi/screenshots/page2_time_patterns.png)
![Brand performance](powerbi/screenshots/page3_brand_performance.png)

The Power BI file is in [`powerbi/dashboard.pbix`](powerbi/dashboard.pbix).

## Key findings

| Finding | Result |
|---|---|
| Conversations analysed | 1,164,365 (108 brands) |
| Typical first response | Median **19 min** |
| Slowest 10% | P90 **472 min** (about 8 hours) |
| Answered within 60 minutes | **69%**; 362,348 conversations waited longer |
| Largest impact | **AppleSupport**: 57,447 conversations waited over 60 min (46.1% answered within 60 min) |
| Lowest share answered within an hour (among the 5 brands with the most conversations waiting over 60 min) | **British_Airways**: 16.7% within 60 min |
| Longest typical wait (same group) | **hulu_support**: median 450 min |
| Time pattern | The median stays near 20 min all day, but the P90 rises to roughly 500-670 min at night and in the evening (UTC) and is lower in the afternoon (about 270-280 min) |
| Weekday pattern | P90 is highest on Saturday (613 min) and Sunday (664 min) vs. 362-487 min on weekdays |
| Volume vs. speed | The slowest hours are not simply the busiest hours; the pattern follows time of day |
| DM hand-off | At least 26% of first replies mention "DM"; from 1% (AmazonHelp) to 90% (DoorDash_Help) |

These are patterns to investigate, not proven causes.

Details, tables and caveats are in [`reports/key_findings.md`](reports/key_findings.md).

## Recommendations

1. **Investigate AppleSupport first.** It has the most conversations waiting over 60 minutes, so a small improvement affects the most customers.
2. **Then British_Airways, Tesco and hulu_support.** Each combines high volume with a low share answered within an hour or a long typical wait.
3. **Check coverage at night and in the evening (UTC) and on weekends.** The slowest 10% wait the longest there while the typical reply stays fast. The data cannot show whether staffing is the cause, so verify this with the brands' own rosters before reallocating anyone.
4. **Treat DM hand-off as context, not a problem.** Brands with a high DM share (for example DoorDash_Help, TMobileHelp) may continue conversations privately, which this data cannot show.

Evidence and next steps for each are in [`reports/business_recommendations.md`](reports/business_recommendations.md).

## Skills demonstrated

- **Python (pandas):** data audit, timestamp parsing, data validation, parquet export
- **SQL (BigQuery):** self-joins, CTEs, window functions (`ROW_NUMBER`, `RANK`), `APPROX_QUANTILES`, conditional aggregation, analytical tables
- **Power BI:** data modelling (one-to-many relationships), DAX measures, three-page dashboard design
- **Analytical judgement:** median and P90 instead of averages, minimum thresholds, outlier handling, stating limitations

## Data

**Source:** [Customer Support on Twitter](https://www.kaggle.com/datasets/thoughtvector/customer-support-on-twitter) (Kaggle, published by "thoughtvector"): 2.8 million public tweets between customers and 108 brand support accounts, mostly from 1 October to 3 December 2017.

The raw data is not included in this repository because of its size. See [`data/README.md`](data/README.md) for how to download it and what each column means.

## Method in short

| Step | Tool | Output |
|---|---|---|
| 1. Audit the raw data | Python (pandas) | `notebooks/01_data_audit.ipynb` |
| 2. Clean and export | Python | `notebooks/02_data_cleaning.ipynb` |
| 3. Build the conversation table and KPIs | SQL (BigQuery) | `sql/01` to `sql/05` |
| 4. Visualise and prioritise | Power BI | `powerbi/dashboard.pbix` |

**Main definitions:** first response time = first brand reply minus customer tweet, in whole minutes. Median and P90 are used instead of the average, because a few extreme waits pull the average up. Brands are ranked only with more than 1,000 conversations. All hours and weekdays are UTC.

See [`reports/methodology.md`](reports/methodology.md) for the full method and validation.

## Limitations

- Only public tweets, and only conversations where a brand replied; the data has no resolution or satisfaction information.
- The data is from 2017 and the hours are in UTC, so this is a historical analysis and a demonstration of method.
- The DM share is a lower bound (one keyword, first reply only), and the 60-minute service level is an analyst-defined assumption.
- Patterns are associations, not proven causes.

The full list, including data coverage, is in [`reports/limitations.md`](reports/limitations.md).

## Repository structure

```
├── README.md
├── data/               (see data/README.md; raw data not included)
├── notebooks/          01_data_audit, 02_data_cleaning
├── sql/                01 to 05 BigQuery scripts
├── powerbi/            dashboard.pbix and screenshots
├── reports/            methodology, findings, limitations, recommendations
└── documentation/      project scope and data dictionary
```

## How to reproduce

Requirements: Python with Jupyter, a Google BigQuery project and Power BI Desktop.

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/thoughtvector/customer-support-on-twitter) and place `twcs.csv` in `data/` (see `data/README.md`).
2. Run the notebooks in `notebooks/` in order.
3. Upload the parquet files from `data/processed/` to BigQuery and run `sql/01` to `sql/05` in order.
4. Open `powerbi/dashboard.pbix`. It contains the imported data. To refresh it from your own BigQuery project, point the data source to your `conversations` and `brand_kpis` tables.

## Author

**Pariya Lakani** · Data Analyst (career transition from Quality Assurance and Trust & Safety)
[LinkedIn](https://www.linkedin.com/in/lakani-dataanalyst) · [Portfolio](https://pari14830.github.io/)
