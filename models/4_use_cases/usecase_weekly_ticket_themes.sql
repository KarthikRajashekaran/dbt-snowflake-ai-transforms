{# ═══════════════════════════════════════════════════════════════════════════════
   USE CASE: Weekly Ticket Theme Analysis
   ═══════════════════════════════════════════════════════════════════════════════

   FUNCTIONS COMBINED: CLASSIFY_TEXT() + SUMMARIZE()

   SCENARIO:
   A support team manager wants a weekly digest of ticket themes by category.
   This model first classifies tickets, then summarizes all tickets within
   each category-week group to surface recurring themes.

   PATTERN DEMONSTRATED:
   - Using CLASSIFY_TEXT() to group tickets by category
   - Using LISTAGG() to combine multiple ticket texts
   - Using SUMMARIZE() on aggregated text to find themes
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['use_case']) }}

with classified_tickets as (
    -- Step 1: Classify each ticket into a category
    select
        ticket_id,
        created_at,
        body,
        snowflake.cortex.classify_text(
            body,
            ['Billing Issue', 'Technical Support', 'Feature Request', 'Account Access', 'General Inquiry']
        )['label']::string as ticket_category
    from {{ ref('stg_tickets') }}
)

-- Step 2: Group by week + category, then summarize the batch
select
    date_trunc('week', created_at) as week_start,
    ticket_category,
    count(*) as ticket_count,

    -- Summarize all tickets in this group to find common themes
    snowflake.cortex.summarize(
        listagg(body, '\n---\n')
    ) as weekly_themes

from classified_tickets
group by 1, 2
