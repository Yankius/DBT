{{
    config(
        materialized='table',
        unique_key='trip_id',
        on_schema_change='fail'
    )
}}

-- Step 1: start from unioned intermediate table
with trips_unioned as (
    select *
    from {{ ref('int_trips_unioned') }}
    where vendor_id is not null
      and pickup_datetime is not null
      and dropoff_datetime is not null
      and pickup_locationid is not null
      and dropoff_locationid is not null
),

-- Step 2: deduplicate by all key identifiers
trips_deduplicated as (
    select *
    from (
        select *,
            row_number() over (
                partition by vendor_id, taxi_type, pickup_datetime, dropoff_datetime,
                             pickup_locationid, dropoff_locationid
                order by pickup_datetime
            ) as rn
        from trips_unioned
    )
    where rn = 1
),

-- Step 3: lookup zones
dim_zones as (
    select
        location_id,
        borough,
        zone,
        service_zone
    from {{ ref('dim_zones') }}
),

-- Step 4: payment type enrichment
payment_type_values as (
    select *
    from {{ ref('payment_type') }}
)

-- Step 5: final fact table
select
    -- stable surrogate key
    {{ dbt_utils.generate_surrogate_key([
        'vendor_id',
        'taxi_type',
        'pickup_datetime',
        'dropoff_datetime',
        'pickup_locationid',
        'dropoff_locationid'
    ]) }} as trip_id,

    t.vendor_id,
    {{ taxi_rides_ny.get_vendor_data('t.vendor_id') }} as vendor_name,
    t.taxi_type,
    t.ratecodeid,

    -- pickup info
    t.pickup_locationid,
    p_zone.borough as pickup_borough,
    p_zone.zone as pickup_zone,
    p_zone.service_zone as pickup_service_zone,

    -- dropoff info
    t.dropoff_locationid,
    d_zone.borough as dropoff_borough,
    d_zone.zone as dropoff_zone,
    d_zone.service_zone as dropoff_service_zone,

    -- timestamps
    t.pickup_datetime,
    t.dropoff_datetime,
    t.store_and_fwd_flag,

    -- trip metrics
    t.passenger_count,
    t.trip_distance,
    t.trip_type,
    {{ get_trip_duration_minutes('t.pickup_datetime', 't.dropoff_datetime') }} as trip_duration_minutes,

    -- payment
    t.fare_amount,
    t.extra,
    t.mta_tax,
    t.tip_amount,
    t.tolls_amount,
    t.ehail_fee,
    t.improvement_surcharge,
    t.total_amount,
    t.payment_type,
    pv.description as payment_type_description

from trips_deduplicated t
left join dim_zones p_zone
    on t.pickup_locationid = p_zone.location_id
left join dim_zones d_zone
    on t.dropoff_locationid = d_zone.location_id
left join payment_type_values pv
    on cast(t.payment_type as integer) = cast(pv.payment_type as integer)
