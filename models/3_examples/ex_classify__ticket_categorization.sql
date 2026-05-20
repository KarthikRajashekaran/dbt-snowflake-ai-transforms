{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.CLASSIFY_TEXT()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Classifies text into one of the categories you provide. The function uses
   AI to understand the text meaning and pick the best-matching category.
   You define the categories — no training data or model fine-tuning needed.

   SYNTAX:
   SNOWFLAKE.CORTEX.CLASSIFY_TEXT(
       <text_column>,
       <array_of_categories>
   )

   INPUT:
   - text_column: The text to classify (VARCHAR)
   - array_of_categories: An ARRAY of strings representing your categories

   OUTPUT: An OBJECT with two fields:
   - 'label': The best-matching category (string)
   - 'score': Confidence score (float, 0 to 1)

   COST: Low-to-moderate (~0.01 credits/call)

   TIPS FOR BEGINNERS:
   - Keep category names clear and descriptive
   - Use 3-7 categories for best results (too many = lower accuracy)
   - Categories should be mutually exclusive when possible
   - Access the label with: result['label']::string
   - Access confidence with: result['score']::float
   - Works well for routing tickets, tagging content, categorizing feedback

   EXAMPLE OUTPUT:
   ┌────────────┬────────────────────┬────────────┐
   │ ticket_id  │ ticket_category    │ confidence │
   ├────────────┼────────────────────┼────────────┤
   │ T001       │ Account Access     │ 0.91       │
   │ T002       │ Billing Issue      │ 0.87       │
   │ T005       │ Feature Request    │ 0.94       │
   └────────────┴────────────────────┴────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'classify']) }}

select
    ticket_id,
    customer_id,
    created_at,
    subject,
    body,

    -- Core function call: classify ticket into predefined categories
    snowflake.cortex.classify_text(
        body,
        ['Billing Issue', 'Technical Support', 'Feature Request', 'Account Access', 'General Inquiry']
    ) as classification_result,

    -- Extract the predicted category label
    classification_result['label']::string as ticket_category,

    -- Extract the confidence score (0 to 1, higher = more confident)
    classification_result['score']::float as confidence

from {{ ref('stg_tickets') }}
