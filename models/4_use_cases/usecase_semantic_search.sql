{# ═══════════════════════════════════════════════════════════════════════════════
   USE CASE: Semantic Search with Vector Embeddings
   ═══════════════════════════════════════════════════════════════════════════════

   FUNCTIONS COMBINED: EMBED_TEXT_768() + VECTOR_COSINE_SIMILARITY()

   SCENARIO:
   A customer asks "how do I get a refund?" — we want to find the most
   relevant knowledge-base article using meaning (not just keyword matching).
   This model pre-computes embeddings for all articles, then shows how to
   find the closest matches to a sample query.

   PATTERN DEMONSTRATED:
   - Embedding documents for a searchable knowledge base
   - Using VECTOR_COSINE_SIMILARITY to rank by relevance
   - Cross-joining a query embedding against all document embeddings

   NOTE: In production, you would embed the user's query at query-time.
   Here we demonstrate the pattern with a hardcoded sample query.
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['use_case']) }}

with article_embeddings as (
    -- Step 1: Embed all knowledge articles
    select
        article_id,
        title,
        category,
        content,
        snowflake.cortex.embed_text_768(
            'snowflake-arctic-embed-m-v1.5',
            title || ': ' || content
        ) as article_vector
    from {{ ref('stg_articles') }}
),

sample_queries as (
    -- Step 2: Define sample search queries and embed them
    -- In production, these would come from user input at query-time
    select
        column1 as query_id,
        column2 as query_text,
        snowflake.cortex.embed_text_768(
            'snowflake-arctic-embed-m-v1.5',
            column2
        ) as query_vector
    from values
        (1, 'How do I get my money back for a cancelled test?'),
        (2, 'What do I need to bring on test day?'),
        (3, 'Can my child get extra time due to a disability?')
)

-- Step 3: Find the most relevant article for each query
select
    q.query_id,
    q.query_text,
    a.article_id,
    a.title as matched_article_title,
    a.category as matched_category,

    -- Cosine similarity: 1.0 = identical meaning, 0.0 = unrelated
    vector_cosine_similarity(q.query_vector, a.article_vector) as relevance_score

from sample_queries q
cross join article_embeddings a
-- Only return top-3 results per query
qualify row_number() over (
    partition by q.query_id
    order by vector_cosine_similarity(q.query_vector, a.article_vector) desc
) <= 3
order by q.query_id, relevance_score desc
