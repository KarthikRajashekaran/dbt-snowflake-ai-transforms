{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.SUMMARIZE()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Generates a concise summary of the input text. Useful for condensing long
   documents, emails, call transcripts, or any verbose text into key points.

   SYNTAX:
   SNOWFLAKE.CORTEX.SUMMARIZE( <text_column> )

   INPUT:  Any text string, typically longer text that benefits from condensation
   OUTPUT: VARCHAR — a concise summary paragraph

   COST: Moderate (~0.01-0.03 credits/call depending on input length)

   TIPS FOR BEGINNERS:
   - Best for text that is at least a few sentences long
   - No model selection needed — uses a built-in summarization model
   - The summary length is automatically proportional to input length
   - Works great with LISTAGG() to summarize groups of related text
   - For very short text, the "summary" may be similar to the original
   - Returns NULL for NULL input
   - Great use cases: meeting notes, ticket batches, long email threads

   EXAMPLE OUTPUT:
   ┌────────────┬────────────────────────────────────────────────────────────────┐
   │ ticket_id  │ summary                                                        │
   ├────────────┼────────────────────────────────────────────────────────────────┤
   │ T001       │ Customer unable to log in despite multiple password resets,    │
   │            │ needs access before a deadline.                                 │
   │ T006       │ Customer had poor test center experience with cold room, rude  │
   │            │ proctor, and computer issues. Requests free retake.             │
   └────────────┴────────────────────────────────────────────────────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'summarize']) }}

select
    ticket_id,
    customer_id,
    created_at,
    subject,
    body,

    -- Core function call: summarize the ticket body
    snowflake.cortex.summarize(body) as summary

from {{ ref('stg_tickets') }}
-- Only summarize tickets with substantial text (short ones don't need it)
where length(body) > 100
