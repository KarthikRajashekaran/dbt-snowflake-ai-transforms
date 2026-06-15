{# INTENTIONALLY IMPERFECT DRAFT semantic view — a fixture for demoing svguard.
   This is the "before" version of sem_support_ticket_insights: it deliberately
   contains common mistakes so `svguard lint` surfaces real findings. Do NOT deploy.

   Expected svguard findings:
     SV001  tickets has no PRIMARY KEY
     SV006  both tables are in no relationship (Cortex cannot join them)
     SV005  metric raw_score has no aggregate function
     SV010  missing comments (articles table, sentiment_bucket dimension, metric)
     SV013  customer_id comment is too short
     SV014  view has no top-level COMMENT
     SV015  synonym 'sentiment_bucket' just echoes the column name
     SV016  synonym 'mood' is shared by two dimensions
     SV018  generic descriptions ('table', 'id') #}

{{ config(
    materialized = 'semantic_view',
    tags = ['use_case', 'semantic_view', 'svguard_demo']
) }}

TABLES (
    tickets AS {{ ref('ex_sentiment__ticket_scoring') }}
        COMMENT = 'table',

    articles AS {{ ref('stg_articles') }}
        PRIMARY KEY (article_id)
)

DIMENSIONS (
    tickets.sentiment_bucket AS tickets.sentiment_bucket
        WITH SYNONYMS = ('sentiment_bucket', 'mood'),

    tickets.customer_id AS tickets.customer_id
        WITH SYNONYMS = ('mood')
        COMMENT = 'id'
)

METRICS (
    tickets.raw_score AS tickets.sentiment_score
)
