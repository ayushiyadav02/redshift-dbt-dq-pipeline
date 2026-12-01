with source as (
    select * from {{ ref('raw_network_events') }}
),

deduplicated as (
    select
        cast(event_id as varchar) as event_id,
        cast(node_id as varchar) as node_id,
        cast(region as varchar) as region,
        cast(latency_ms as double) as latency_ms,
        cast(event_ts as timestamp) as event_ts,
        row_number() over (
            partition by event_id
            order by event_ts desc
        ) as row_num
    from source
    where node_id is not null
)

select
    event_id,
    node_id,
    region,
    latency_ms,
    event_ts
from deduplicated
where row_num = 1
