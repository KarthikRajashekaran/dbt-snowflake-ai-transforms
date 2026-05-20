{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.EXTRACT_ANSWER()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Extracts specific answers from unstructured text by asking natural-language
   questions. Think of it as a "question answering" system — you provide the
   text and a question, and it finds the answer within that text.

   SYNTAX:
   SNOWFLAKE.CORTEX.EXTRACT_ANSWER(
       <source_text>,
       <question>
   )

   INPUT:
   - source_text: The document/text to search within (VARCHAR)
   - question: A natural-language question (VARCHAR)

   OUTPUT: An ARRAY of objects, each with:
   - 'answer': The extracted text (string)
   - 'score': Confidence score (float, 0 to 1)
   Results are ordered by confidence (highest first).

   COST: Low (~0.005 credits/call)

   TIPS FOR BEGINNERS:
   - Access the top answer with: result[0]['answer']::string
   - Ask specific questions for better results
   - The function EXTRACTS from text — it won't generate new information
   - If no answer is found, the array may be empty
   - Great for parsing call notes, emails, meeting minutes
   - Ask one question per call for clearest results

   EXAMPLE OUTPUT:
   ┌─────────┬─────────────────────┬──────────────────────────────────────┐
   │ note_id │ customer_name       │ resolution                           │
   ├─────────┼─────────────────────┼──────────────────────────────────────┤
   │ N001    │ Jennifer Martinez   │ Updated the registration             │
   │ N002    │ Robert Chen         │ Initiated refund for $60             │
   │ N004    │ Maria Gonzalez      │ Escalated to accommodations team     │
   └─────────┴─────────────────────┴──────────────────────────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'extract']) }}

select
    note_id,
    agent_id,
    call_date,
    note_text,

    -- Extract customer name from unstructured call notes
    snowflake.cortex.extract_answer(
        note_text,
        'What is the customer name?'
    )[0]['answer']::string as customer_name,

    -- Extract the reason for the call
    snowflake.cortex.extract_answer(
        note_text,
        'What is the issue or reason for the call?'
    )[0]['answer']::string as issue_reason,

    -- Extract what action was taken
    snowflake.cortex.extract_answer(
        note_text,
        'What was the resolution or action taken?'
    )[0]['answer']::string as resolution,

    -- Extract follow-up requirements
    snowflake.cortex.extract_answer(
        note_text,
        'Is follow up needed? If so, what?'
    )[0]['answer']::string as follow_up_needed

from {{ ref('stg_calls') }}
