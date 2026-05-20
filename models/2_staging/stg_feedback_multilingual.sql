select
    feedback_id,
    customer_id,
    submitted_at::timestamp as submitted_at,
    language,
    feedback_text
from {{ ref('multilingual_feedback') }}
