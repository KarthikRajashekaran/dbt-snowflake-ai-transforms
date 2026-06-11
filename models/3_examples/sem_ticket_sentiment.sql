{# ═══════════════════════════════════════════════════════════════════════════════
   SEMANTIC VIEW: sem_ticket_sentiment
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Aggregates Cortex sentiment scores from ex_sentiment__ticket_scoring into a
   semantic-layer-style view. Exposes pre-computed metrics sliced by sentiment
   bucket, customer, and day so BI tools can query it directly without further
   aggregation logic.

   GRAIN: one row per (sentiment_bucket, customer_id, created_date)

   METRICS EXPOSED:
   - total_tickets        COUNT of tickets in each slice
   - avg_sentiment_score  Average Cortex SENTIMENT() score (-1.0 to +1.0)
   - pct_positive_tickets Fraction of tickets that scored as 'positive'

   DIMENSIONS:
   - created_date         Truncated to day for time-series analysis
   - sentiment_bucket     positive / neutral / negative
   - customer_id          Foreign key to the customer

   EXAMPLE OUTPUT:
   ┌─────────────┬─────────────────┬──────────────────┬───────────────────┬──────────────────────┬──────────────────────┐
   │ created_date│ sentiment_bucket│ customer_id      │ total_tickets     │ avg_sentiment_score  │ pct_positive_tickets │
   ├─────────────┼─────────────────┼──────────────────┼───────────────────┼──────────────────────┼──────────────────────┤
   │ 2024-01-15  │ positive        │ C001             │ 3                 │  0.78                │ 1.00                 │
   │ 2024-01-15  │ negative        │ C002             │ 1                 │ -0.62                │ 0.00                 │
   │ 2024-01-16  │ neutral         │ C001             │ 2                 │  0.12                │ 0.00                 │
   └─────────────┴─────────────────┴──────────────────┴───────────────────┴──────────────────────┴──────────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='view', tags=['cortex_example', 'semantic']) }}

select
    date_trunc('day', created_at)                           as created_date,
    sentiment_bucket,
    customer_id,

    -- Metric: volume
    count(ticket_id)                                        as total_tickets,

    -- Metric: average Cortex sentiment score (-1.0 to +1.0)
    avg(sentiment_score)                                    as avg_sentiment_score,

    -- Metric: share of tickets that are positive
    avg(case when sentiment_bucket = 'positive' then 1.0 else 0.0 end)
                                                            as pct_positive_tickets

from {{ ref('ex_sentiment__ticket_scoring') }}

group by 1, 2, 3
