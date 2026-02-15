-- models/staging/int_trips_unioned.sql
with green_data as (
    
    select 
    'green' as taxi_type,
    * from {{ ref('stg_green_tripdata') }}), 

yellow_data as (
   
    select 
     'yellow' as taxi_type,
    * from {{ ref('stg_yellow_tripdata') }}), 

trips_unioned as (
    select * from green_data
    union all
    select * from yellow_data
)

select * from trips_unioned