{{
    config(
        materialized='table'
    )
}}

with raw as (
    select *,
           safe_cast(congestion_surcharge as float64) as congestion_surcharge_numeric
    from {{ source('nytaxi', 'green_tripdata') }}
    
       WHERE lpep_pickup_datetime BETWEEN '2019-01-01' AND '2021-12-31'
       AND lpep_dropoff_datetime BETWEEN '2019-01-01' AND '2021-12-31'

),

renamed as (
    select
        -- identifiers
        safe_cast(vendorid as integer) as vendor_id,
        safe_cast(ratecodeid as integer) as ratecodeid,
        safe_cast(pulocationid as integer) as pickup_locationid,
        safe_cast(dolocationid as integer) as dropoff_locationid,
        
        -- timestamps
        cast(lpep_pickup_datetime as timestamp) as pickup_datetime,
        cast(lpep_dropoff_datetime as timestamp) as dropoff_datetime,
        
        -- trip info
        store_and_fwd_flag,
        safe_cast(passenger_count as integer) as passenger_count,
        safe_cast(trip_distance as numeric) as trip_distance,
        safe_cast(trip_type as integer) as trip_type,
        
        -- payment info
        safe_cast(fare_amount as numeric) as fare_amount,
        safe_cast(extra as numeric) as extra,
        safe_cast(mta_tax as numeric) as mta_tax,
        safe_cast(tip_amount as numeric) as tip_amount,
        safe_cast(tolls_amount as numeric) as tolls_amount,
        safe_cast(ehail_fee as numeric) as ehail_fee,
        safe_cast(improvement_surcharge as numeric) as improvement_surcharge,
        safe_cast(total_amount as numeric) as total_amount,
        safe_cast(payment_type as integer) as payment_type,
        safe_cast(congestion_surcharge_numeric as numeric) as congestion_surcharge
    from raw
)

select *
from renamed
