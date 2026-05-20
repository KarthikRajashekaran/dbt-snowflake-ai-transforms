# dbt-snowflake-ai-transforms

A beginner-friendly dbt project demonstrating **every Snowflake Cortex AI function** as SQL transformations. Each model is a self-contained lesson with extensive inline documentation.

---

## What You'll Learn

| # | Cortex AI Function | What It Does | Example Model |
|---|-------------------|--------------|---------------|
| 1 | `SENTIMENT()` | Scores text from -1 (negative) to +1 (positive) | `ex_sentiment__ticket_scoring` |
| 2 | `CLASSIFY_TEXT()` | Categorizes text into labels you define | `ex_classify__ticket_categorization` |
| 3 | `EXTRACT_ANSWER()` | Pulls answers from text using questions | `ex_extract__call_note_parsing` |
| 4 | `COMPLETE()` | Calls an LLM with any prompt | `ex_complete__review_analysis` |
| 5 | `SUMMARIZE()` | Generates concise summaries | `ex_summarize__ticket_digest` |
| 6 | `TRANSLATE()` | Translates between languages | `ex_translate__feedback_to_english` |
| 7 | `EMBED_TEXT_768()` | Creates vector embeddings for semantic search | `ex_embed__article_vectors` |

---

## Prerequisites

- A Snowflake account with **Cortex AI functions enabled**
- dbt Core installed (`pip install dbt-snowflake`)
- A dbt profile configured (this project uses profile `KMILLS_AWS3` — update `dbt_project.yml` to match yours)

---

## Quick Start

```bash
# 1. Clone the repo
git clone <repo-url>
cd dbt-snowflake-ai-transforms

# 2. Update the profile name in dbt_project.yml to match your profiles.yml

# 3. Load seed data (small CSV files — no external data needed)
dbt seed

# 4. Run all models
dbt run

# 5. Run tests to validate outputs
dbt test
```

---

## Project Architecture

```
seeds/                              ← Sample data (CSV files loaded into Snowflake)
├── support_tickets.csv                 20 customer support tickets
├── product_reviews.csv                 12 product reviews
├── call_notes.csv                      10 call center agent notes
├── multilingual_feedback.csv           10 feedback entries (es/fr/de/ja)
└── knowledge_articles.csv              8 knowledge-base articles

models/
├── 1_source/                       ← Source definitions (where data comes from)
│   └── schema.yml                      Declares raw seed tables as dbt sources
│
├── 2_staging/                      ← Clean & type-cast raw data (views)
│   ├── stg_tickets.sql
│   ├── stg_reviews.sql
│   ├── stg_calls.sql
│   ├── stg_feedback_multilingual.sql
│   └── stg_articles.sql
│
├── 3_examples/                     ← One model per Cortex function (tables)
│   ├── ex_sentiment__ticket_scoring.sql
│   ├── ex_classify__ticket_categorization.sql
│   ├── ex_extract__call_note_parsing.sql
│   ├── ex_complete__review_analysis.sql
│   ├── ex_summarize__ticket_digest.sql
│   ├── ex_translate__feedback_to_english.sql
│   └── ex_embed__article_vectors.sql
│
└── 4_use_cases/                    ← Real-world patterns combining functions
    ├── usecase_weekly_ticket_themes.sql       CLASSIFY + SUMMARIZE
    ├── usecase_semantic_search.sql            EMBED + VECTOR_COSINE_SIMILARITY
    └── usecase_multilingual_insights.sql      TRANSLATE + SENTIMENT + COMPLETE
```

---

## DAG (Data Flow)

```
 ┌─────────────────────────────────────────────────────────────────────────┐
 │                         DATA FLOW (Source → Mart)                        │
 └─────────────────────────────────────────────────────────────────────────┘

 1_SOURCE              2_STAGING             3_EXAMPLES              4_USE_CASES
 (raw seeds)           (clean views)         (one function each)     (combined patterns)
 ───────────           ─────────────         ───────────────────     ───────────────────

 support_tickets ───► stg_tickets ────┬───► ex_sentiment            usecase_weekly_
                                      ├───► ex_classify         ┌──► ticket_themes
                                      ├───► ex_summarize ───────┘
                                      └───► (sentiment+classify)────► (themes)

 product_reviews ───► stg_reviews ────────► ex_complete

 call_notes ────────► stg_calls ──────────► ex_extract

 multilingual_ ─────► stg_feedback_ ──┬──► ex_translate ───────────► usecase_multi
 feedback              multilingual    │                               lingual_insights

 knowledge_ ────────► stg_articles ───┴──► ex_embed ───────────────► usecase_semantic
 articles                                                             _search
```

---

## Function Quick Reference

### SENTIMENT()
```sql
-- Returns FLOAT: -1.0 to +1.0
SELECT SNOWFLAKE.CORTEX.SENTIMENT('I love this product!');
-- → 0.92
```

### CLASSIFY_TEXT()
```sql
-- Returns OBJECT: {'label': string, 'score': float}
SELECT SNOWFLAKE.CORTEX.CLASSIFY_TEXT(
    'I was charged twice',
    ['Billing', 'Technical', 'General']
);
-- → {'label': 'Billing', 'score': 0.94}
```

### EXTRACT_ANSWER()
```sql
-- Returns ARRAY of objects: [{'answer': string, 'score': float}]
SELECT SNOWFLAKE.CORTEX.EXTRACT_ANSWER(
    'John called about a refund for $50',
    'What is the customer name?'
)[0]['answer']::string;
-- → 'John'
```

### COMPLETE()
```sql
-- Returns VARCHAR: LLM-generated text
SELECT SNOWFLAKE.CORTEX.COMPLETE(
    'llama3.1-8b',
    'Classify this as positive or negative: I hate waiting'
);
-- → 'negative'
```

### SUMMARIZE()
```sql
-- Returns VARCHAR: condensed summary
SELECT SNOWFLAKE.CORTEX.SUMMARIZE(
    'Long text paragraph about multiple topics...'
);
-- → 'Brief summary of the key points.'
```

### TRANSLATE()
```sql
-- Returns VARCHAR: translated text
SELECT SNOWFLAKE.CORTEX.TRANSLATE(
    'Esto es genial',
    'es',
    'en'
);
-- → 'This is great'
```

### EMBED_TEXT_768()
```sql
-- Returns VECTOR(FLOAT, 768)
SELECT SNOWFLAKE.CORTEX.EMBED_TEXT_768(
    'snowflake-arctic-embed-m-v1.5',
    'How do I register for the SAT?'
);
-- → [0.023, -0.041, 0.089, ... 768 dimensions]
```

---

## Tips for Beginners

### Cost Awareness
| Function | Relative Cost | When to Use |
|----------|:---:|---|
| SENTIMENT | $ | Bulk scoring thousands of rows |
| CLASSIFY_TEXT | $ | Auto-tagging/routing |
| EXTRACT_ANSWER | $ | Parsing unstructured text |
| SUMMARIZE | $$ | Condensing long text |
| TRANSLATE | $$ | Multilingual workflows |
| EMBED_TEXT_768 | $ | Search/similarity/clustering |
| COMPLETE | $$-$$$ | Complex reasoning (cost depends on model) |

### Performance Tips
- Start with small datasets when testing prompts for `COMPLETE()`
- Use `LIMIT 5` while developing to avoid unexpected costs
- Batch operations are more efficient than single-row queries
- Use smaller LLMs (`llama3.1-8b`) for simple tasks, larger ones for complex reasoning

### Common Gotchas
- `COMPLETE()` returns raw text — wrap with `TRY_PARSE_JSON()` when expecting JSON
- `EXTRACT_ANSWER()` returns an ARRAY — always index `[0]` for the top result
- `CLASSIFY_TEXT()` returns an OBJECT — access label with `['label']::string`
- `EMBED_TEXT_768()` requires a model name as the first argument
- All functions return NULL for NULL input

---

## Running Specific Examples

```bash
# Run just the sentiment example
dbt run --select ex_sentiment__ticket_scoring

# Run all examples (skip use cases)
dbt run --select tag:cortex_example

# Run just the use cases
dbt run --select tag:use_case

# Run everything from seeds through use cases
dbt seed && dbt run
```

---

## License

MIT
