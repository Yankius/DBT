select * from {{ source('nytaxi', 'yellow_tripdata') }} limit 5
