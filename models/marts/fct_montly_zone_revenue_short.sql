{{ 
    config(
        materialized='table'
    )
}}


select
    coalesce(pickup_zone, 'Unknown Zone') as pickup_zone,
    date_trunc(date(pickup_datetime), month) as revenue_month,
    taxi_type,
    sum(total_amount) as revenue_monthly_total_amount,
    count(trip_id) as total_monthly_trips
from {{ ref('fct_trips') }}
group by
    pickup_locationid,
    pickup_zone,
    revenue_month,
    taxi_type
