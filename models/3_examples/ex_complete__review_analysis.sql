{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.COMPLETE()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Sends a prompt to a large language model (LLM) and returns the generated
   text response. This is the most flexible Cortex function — you can use it
   for classification, extraction, generation, transformation, or any task
   that can be expressed as a text prompt.

   SYNTAX:
   SNOWFLAKE.CORTEX.COMPLETE(
       <model_name>,
       <prompt_text>
   )

   INPUT:
   - model_name: Which LLM to use (VARCHAR). Options include:
     • 'llama3.1-70b'   — Good balance of speed and quality
     • 'llama3.1-405b'  — Highest quality, slower, more expensive
     • 'mistral-large2' — Strong multilingual capabilities
     • 'llama3.1-8b'    — Fastest, cheapest, good for simple tasks
   - prompt_text: Your instructions + data (VARCHAR)

   OUTPUT: VARCHAR — the model's text response

   COST: Varies by model (0.01 - 0.10+ credits/call depending on model & tokens)

   TIPS FOR BEGINNERS:
   - Always ask for structured output (JSON) when you need to parse results
   - Use TRY_PARSE_JSON() to safely parse JSON responses
   - Concatenate column values into the prompt with || operator
   - Be explicit in your prompt — tell the model EXACTLY what format you want
   - Start with smaller models (llama3.1-8b) for simple tasks
   - Use larger models (llama3.1-70b+) for complex reasoning
   - Add "Return ONLY valid JSON, no markdown" to prevent code blocks in output

   EXAMPLE OUTPUT:
   ┌───────────┬──────────────┬────────────────────────────┬─────────┐
   │ review_id │ wants_refund │ key_complaint              │ urgency │
   ├───────────┼──────────────┼────────────────────────────┼─────────┤
   │ R002      │ true         │ Practice questions unlike  │ high    │
   │           │              │ actual exam                │         │
   │ R004      │ false        │ Needs more reading content │ low     │
   │ R007      │ false        │ Filter accuracy is poor    │ medium  │
   └───────────┴──────────────┴────────────────────────────┴─────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'complete']) }}

select
    review_id,
    product_name,
    review_date,
    review_text,

    -- Core function call: use an LLM to analyze the review and return structured JSON
    try_parse_json(
        snowflake.cortex.complete(
            'llama3.1-70b',
            'Return ONLY valid JSON, no markdown, no code blocks. Analyze this product review and return these fields: '
            || '{"wants_refund": boolean, "key_complaint": string or null, "suggested_improvement": string or null, "urgency": "high" or "medium" or "low", "overall_sentiment": "positive" or "negative" or "mixed"}. '
            || 'Review: ' || review_text
        )
    ) as analysis,

    -- Extract individual fields from the JSON response for easy querying
    analysis:"wants_refund"::boolean as wants_refund,
    analysis:"key_complaint"::string as key_complaint,
    analysis:"suggested_improvement"::string as suggested_improvement,
    analysis:"urgency"::string as urgency,
    analysis:"overall_sentiment"::string as overall_sentiment

from {{ ref('stg_reviews') }}
