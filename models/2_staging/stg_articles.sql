select
    article_id,
    title,
    category,
    content
from {{ ref('knowledge_articles') }}
