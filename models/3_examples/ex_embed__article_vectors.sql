{# ═══════════════════════════════════════════════════════════════════════════════
   CORTEX AI FUNCTION: SNOWFLAKE.CORTEX.EMBED_TEXT_768()
   ═══════════════════════════════════════════════════════════════════════════════

   WHAT IT DOES:
   Converts text into a 768-dimensional vector (embedding) that captures the
   semantic meaning of the text. Texts with similar meaning will have vectors
   that are close together in vector space. This enables semantic search,
   similarity matching, and clustering.

   SYNTAX:
   SNOWFLAKE.CORTEX.EMBED_TEXT_768(
       <model_name>,
       <text_column>
   )

   ALSO AVAILABLE:
   SNOWFLAKE.CORTEX.EMBED_TEXT_1024() — same but returns 1024-dim vectors

   INPUT:
   - model_name: The embedding model to use (VARCHAR):
     • 'snowflake-arctic-embed-m-v1.5' — best general-purpose choice
     • 'e5-base-v2'                    — alternative option
   - text_column: The text to embed (VARCHAR)

   OUTPUT: VECTOR(FLOAT, 768) — a 768-dimensional vector

   COST: Very low (~0.001 credits/call)

   TIPS FOR BEGINNERS:
   - Embeddings enable SEMANTIC search (meaning-based, not keyword-based)
   - Use VECTOR_COSINE_SIMILARITY() to compare two embeddings (returns 0-1)
   - Store embeddings in a column with type VECTOR(FLOAT, 768)
   - Always use the SAME model for queries and documents
   - Shorter text (1-2 sentences) often embeds better than very long text
   - Common use cases: search, deduplication, recommendations, clustering
   - Use with Snowflake's VECTOR_COSINE_SIMILARITY or VECTOR_L2_DISTANCE

   EXAMPLE OUTPUT:
   ┌────────────┬────────────────────────────┬───────────────────────────────────┐
   │ article_id │ title                      │ content_embedding (first 5 dims)  │
   ├────────────┼────────────────────────────┼───────────────────────────────────┤
   │ A001       │ How to Register for SAT    │ [0.023, -0.041, 0.089, ...]       │
   │ A002       │ Understanding Score Report │ [-0.015, 0.067, -0.032, ...]      │
   └────────────┴────────────────────────────┴───────────────────────────────────┘
   ═══════════════════════════════════════════════════════════════════════════════ #}

{{ config(materialized='table', tags=['cortex_example', 'embed']) }}

select
    article_id,
    title,
    category,
    content,

    -- Core function call: generate a vector embedding of the article content
    -- We embed title + content together for richer semantic representation
    snowflake.cortex.embed_text_768(
        'snowflake-arctic-embed-m-v1.5',
        title || ': ' || content
    ) as content_embedding

from {{ ref('stg_articles') }}
