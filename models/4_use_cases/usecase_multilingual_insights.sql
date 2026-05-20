{# ═══════════════════════════════════════════════════════════════════════════════
   USE CASE: Multilingual Feedback Insights
   ═══════════════════════════════════════════════════════════════════════════════

   FUNCTIONS COMBINED: TRANSLATE() + SENTIMENT() + COMPLETE()

   SCENARIO:
   A product team receives feedback in multiple languages. They need to:
   1. Translate everything to English for unified analysis
   2. Score sentiment on the translated text
   3. Generate a short action item from each piece of feedback

   PATTERN DEMONSTRATED:
   - Chaining multiple Cortex functions in sequence
   - Using TRANSLATE() output as input to SENTIMENT()
   - Using COMPLETE() for generating actionable insights
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['use_case']) }}

with translated as (
    -- Step 1: Translate all feedback to English
    select
        feedback_id,
        customer_id,
        submitted_at,
        language,
        feedback_text as original_text,
        snowflake.cortex.translate(feedback_text, language, 'en') as english_text
    from {{ ref('stg_feedback_multilingual') }}
),

scored as (
    -- Step 2: Score sentiment on the English translation
    select
        *,
        snowflake.cortex.sentiment(english_text) as sentiment_score,
        case
            when snowflake.cortex.sentiment(english_text) >= 0.3 then 'positive'
            when snowflake.cortex.sentiment(english_text) <= -0.3 then 'negative'
            else 'neutral'
        end as sentiment_bucket
    from translated
)

-- Step 3: Generate an action item for negative/neutral feedback
select
    feedback_id,
    customer_id,
    submitted_at,
    language,
    original_text,
    english_text,
    sentiment_score,
    sentiment_bucket,

    -- Only generate action items for non-positive feedback
    case
        when sentiment_bucket != 'positive' then
            snowflake.cortex.complete(
                'llama3.1-8b',
                'Based on this customer feedback, suggest ONE brief action item (max 20 words) for the product team: ' || english_text
            )
        else null
    end as suggested_action

from scored
