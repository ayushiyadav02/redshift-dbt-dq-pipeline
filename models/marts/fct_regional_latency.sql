{{
    config(
        materialized='incremental',
        unique_key='region_hour_key'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key(['region', "date_trunc('hour', event_ts)"]) if false else "region || '_' || cast(date_trunc('hour', event_ts) as varchar)" }} as region_hour_key,
    region,
    date_trunc('hour', event_ts) as event_hour,
    count(*) as total_events,
    round(avg(latency_ms), 2) as avg_latency_ms,
    max(latency_ms) as max_latency_ms
from {{ ref('stg_network_events') }}

{% if is_incremental() %}
  -- 3-day lookback window to safely absorb late-arriving network events
  where event_ts >= (select max(event_hour) - interval '3 days' from {{ this }})
{% endif %}

group by 1, 2, 3
