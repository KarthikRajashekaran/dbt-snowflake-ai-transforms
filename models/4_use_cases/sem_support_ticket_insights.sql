{# Snowflake SEMANTIC VIEW for Cortex Analyst.
   Joins per-ticket Cortex SENTIMENT() and CLASSIFY_TEXT() outputs so an agent can
   answer natural-language questions about support volume, sentiment, and category.
   Requires the 'semantic_view' materialization (same as a production semantic layer).
   Grain: one row per ticket. #}

{{ config(
    materialized = 'semantic_view',
    tags = ['use_case', 'semantic_view', 'cortex_analyst']
) }}

TABLES (
    tickets AS {{ ref('ex_sentiment__ticket_scoring') }}
        PRIMARY KEY (ticket_id)
        COMMENT = 'One row per support ticket scored by Snowflake Cortex SENTIMENT(). Carries the raw ticket attributes (customer, subject, body, created timestamp) plus the numeric sentiment score and its positive/neutral/negative bucket. Use this as the primary fact for support-volume and sentiment questions.',

    categories AS {{ ref('ex_classify__ticket_categorization') }}
        PRIMARY KEY (ticket_id)
        COMMENT = 'One row per support ticket categorized by Snowflake Cortex CLASSIFY_TEXT() into Billing Issue, Technical Support, Feature Request, Account Access, or General Inquiry, with the model confidence. Joins 1:1 to tickets on ticket_id.'
)

RELATIONSHIPS (
    tickets_to_categories AS
        tickets (ticket_id) REFERENCES categories (ticket_id)
)

FACTS (
    tickets.sentiment_score AS tickets.sentiment_score
        COMMENT = 'Cortex SENTIMENT() score for the ticket body, ranging from -1.0 (extremely negative) to +1.0 (extremely positive).',

    categories.confidence AS categories.confidence
        COMMENT = 'Confidence of the Cortex CLASSIFY_TEXT() category assignment, from 0.0 to 1.0; lower values may warrant human review.'
)

DIMENSIONS (
    tickets.ticket_id AS tickets.ticket_id
        COMMENT = 'Unique identifier of the support ticket; primary key and the join key between sentiment and category.',

    tickets.customer_id AS tickets.customer_id
        COMMENT = 'Identifier of the customer who opened the ticket; use to analyze sentiment or volume per customer.',

    tickets.created_at AS tickets.created_at
        COMMENT = 'Timestamp the ticket was created, used for time-series analysis (trends by day, week, or month).',

    tickets.subject AS tickets.subject
        COMMENT = 'Short, human-written subject line of the support ticket.',

    tickets.sentiment_bucket AS tickets.sentiment_bucket
        COMMENT = 'Human-readable sentiment band derived from the score: positive (>= 0.3), negative (<= -0.3), or neutral otherwise.',

    categories.ticket_category AS categories.ticket_category
        COMMENT = 'Predicted support category: Billing Issue, Technical Support, Feature Request, Account Access, or General Inquiry.'
)

METRICS (
    tickets.total_tickets AS COUNT(tickets.ticket_id)
        COMMENT = 'Total number of support tickets in the selected slice.',

    tickets.avg_sentiment_score AS AVG(tickets.sentiment_score)
        COMMENT = 'Average Cortex sentiment score (-1.0 to +1.0) across the selected tickets.',

    tickets.positive_tickets AS SUM(IFF(tickets.sentiment_bucket = 'positive', 1, 0))
        COMMENT = 'Count of tickets whose sentiment bucket is positive.',

    tickets.negative_tickets AS SUM(IFF(tickets.sentiment_bucket = 'negative', 1, 0))
        COMMENT = 'Count of tickets whose sentiment bucket is negative.',

    tickets.pct_positive_tickets AS AVG(IFF(tickets.sentiment_bucket = 'positive', 1.0, 0.0))
        COMMENT = 'Share (0.0 to 1.0) of tickets that scored as positive.',

    categories.avg_classification_confidence AS AVG(categories.confidence)
        COMMENT = 'Average Cortex CLASSIFY_TEXT() confidence across the selected tickets; a low value suggests noisy categorization.'
)

COMMENT = 'SUPPORT TICKET INSIGHTS semantic view: ask natural-language questions about support-ticket volume, customer sentiment, and AI-assigned categories. Combines Snowflake Cortex SENTIMENT() and CLASSIFY_TEXT() outputs at one row per ticket. Use it for trends over time, sentiment by customer or category, and category mix. Not for ticket-body full-text search.'

with extension (CA='{
  "verified_queries": [
    {
      "name": "Negative ticket volume by category last 7 days",
      "question": "How many negative tickets did we get by category in the last 7 days?",
      "use_as_onboarding_question": true,
      "sql": "SELECT ticket_category, negative_tickets FROM SEMANTIC_VIEW(sem_support_ticket_insights METRICS tickets.negative_tickets DIMENSIONS categories.ticket_category WHERE tickets.created_at >= DATEADD(''DAY'', -7, CURRENT_TIMESTAMP())) ORDER BY negative_tickets DESC NULLS LAST"
    },
    {
      "name": "Average sentiment trend by day",
      "question": "What is the average ticket sentiment per day?",
      "use_as_onboarding_question": false,
      "sql": "SELECT DATE_TRUNC(''DAY'', created_at) AS day, avg_sentiment_score FROM SEMANTIC_VIEW(sem_support_ticket_insights METRICS tickets.avg_sentiment_score DIMENSIONS tickets.created_at) ORDER BY day"
    }
  ],
  "module_custom_instructions": {
    "sql_generation": "When the user does not specify a time window, default to the last 30 days using tickets.created_at. Treat sentiment_bucket values as lowercase (positive/neutral/negative)."
  }
}')
