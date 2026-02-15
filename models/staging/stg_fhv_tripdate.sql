{{ config(materialized='table') }}

SELECT
    -- identifiers
    dispatching_base_num,

    -- timestamps
    CAST(pickup_datetime AS TIMESTAMP) AS pickup_datetime,
    CAST(dropOff_datetime AS TIMESTAMP) AS dropoff_datetime,

    -- locations
    PUlocationID AS pickup_location_id,
    DOlocationID AS dropoff_location_id

FROM {{ source('nytaxi', 'fhv_tripdata') }}
WHERE dispatching_base_num IS NOT NULL
  AND EXTRACT(YEAR FROM CAST(pickup_datetime AS TIMESTAMP)) = 2019
