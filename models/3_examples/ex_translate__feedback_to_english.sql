{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.TRANSLATE()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Translates text from one language to another. Supports many language pairs.
   Useful for internationalizing support workflows or analyzing multilingual
   customer feedback in a single language.

   SYNTAX:
   SNOWFLAKE.CORTEX.TRANSLATE(
       <text_column>,
       <source_language>,
       <target_language>
   )

   INPUT:
   - text_column: The text to translate (VARCHAR)
   - source_language: ISO language code of the source, or '' for auto-detect
   - target_language: ISO language code for the target language

   COMMON LANGUAGE CODES:
   'en' = English    'es' = Spanish    'fr' = French
   'de' = German     'ja' = Japanese   'zh' = Chinese
   'pt' = Portuguese 'it' = Italian    'ko' = Korean

   OUTPUT: VARCHAR — the translated text

   COST: Moderate (~0.01-0.03 credits/call depending on text length)

   TIPS FOR BEGINNERS:
   - Use '' (empty string) as source_language for auto-detection
   - Auto-detect works well but specifying the source language is faster
   - The function preserves the general meaning but may not be word-for-word
   - Great for: multilingual support tickets, global feedback, content localization
   - Combine with SENTIMENT() to analyze translated text

   EXAMPLE OUTPUT:
   ┌─────────────┬──────────┬────────────────────────────────────────────────────┐
   │ feedback_id │ language │ translated_text                                     │
   ├─────────────┼──────────┼────────────────────────────────────────────────────┤
   │ F001        │ es       │ The registration process was very confusing and    │
   │             │          │ took me more than an hour to complete...            │
   │ F004        │ ja       │ The quality of the practice test was very high and │
   │             │          │ it was almost the same format as the real exam...   │
   └─────────────┴──────────┴────────────────────────────────────────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'translate']) }}

select
    feedback_id,
    customer_id,
    submitted_at,
    language,
    feedback_text as original_text,

    -- Core function call: translate to English
    -- Using the stored language code as the source language
    snowflake.cortex.translate(
        feedback_text,
        language,       -- source language (es, fr, de, ja)
        'en'            -- target language (English)
    ) as translated_to_english

from {{ ref('stg_feedback_multilingual') }}
