{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.SENTIMENT()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Analyzes text and returns a sentiment score indicating how positive or
   negative the content is. No model selection or configuration needed.

   SYNTAX:
   SNOWFLAKE.CORTEX.SENTIMENT( <text_column> )

   INPUT:  Any text string (VARCHAR)
   OUTPUT: FLOAT between -1.0 and +1.0
           -1.0 = extremely negative
            0.0 = neutral
           +1.0 = extremely positive

   COST: Very low — one of the cheapest Cortex functions (~0.001 credits/call)

   TIPS FOR BEGINNERS:
   - Works best on English text (other languages may give less accurate results)
   - Returns NULL if input is NULL or empty
   - Great for batch-scoring customer feedback, reviews, and support tickets
   - Combine with CASE statements to bucket scores into categories
   - No need to specify a model — it uses a built-in sentiment model

   EXAMPLE OUTPUT:
   ┌────────────┬─────────────────┬──────────────────┐
   │ ticket_id  │ sentiment_score │ sentiment_bucket │
   ├────────────┼─────────────────┼──────────────────┤
   │ T001       │ -0.85           │ negative         │
   │ T003       │  0.92           │ positive         │
   │ T007       │  0.05           │ neutral          │
   └────────────┴─────────────────┴──────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'sentiment']) }}

select
    ticket_id,
    customer_id,
    created_at,
    subject,
    body,

    -- Core function call: score the ticket body for sentiment
    snowflake.cortex.sentiment(body) as sentiment_score,

    -- Bucket the numeric score into human-readable categories
    case
        when snowflake.cortex.sentiment(body) >= 0.3 then 'positive'
        when snowflake.cortex.sentiment(body) <= -0.3 then 'negative'
        else 'neutral'
    end as sentiment_bucket

from {{ ref('stg_tickets') }}
