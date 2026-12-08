# Project Scope

## Business scenario

A support operations manager wants to understand where first-response performance breaks down on Twitter support channels, so they can decide where to investigate first and where to reallocate staff.

The goal is not only to describe what happened, but to show where management should look further, and why.

## Questions

1. Which brands respond slowest, and by how much?
2. Which hours of the day and which weekdays perform worst?
3. Do some brands move customers to DM more often than others?
4. Where should an operations manager investigate first?

## Analytical objectives

**A. Response time**
- First response time per conversation (brand's first reply minus customer tweet, in minutes).
- Median and 90th percentile instead of averages.
- A minimum number of conversations (more than 1,000) before a brand is ranked.

**B. Time patterns**
- Response time by hour of day and weekday (UTC).
- Comparison of response time with incoming volume in the same hour.

**C. DM hand-off**
- A simple keyword rule flags first replies that mention "DM".
- DM share compared across brands.

**D. Operational prioritisation**
- A transparent priority list: brands with more than 1,000 conversations and fewer than 50% answered within 60 minutes, ranked by the number of conversations that waited over 60 minutes.
- Practical recommendations.

No causal claims are made unless the data supports them.

## Data and tools

See `data/README.md` for the data and the README for the tools used.

## Out of scope

- Sentiment analysis, NLP and topic modelling
- Unanswered customer tweets (not in the data)
- Resolution outcomes and customer satisfaction (not in the data)
- Comparison with current brand performance (the data is from 2017)
- Conversation length (number of messages per conversation): considered at the start and left out to keep the project focused, because a meaningful measure needs thread reconstruction
