-- Fails the build if any region reports fewer than 1 event in a recorded hour
select
    region,
    event_hour,
    total_events
from {{ ref('fct_regional_latency') }}
where total_events < 1
