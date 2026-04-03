{{ config(materialized='view') }}
-- Grain: one row per listing_id per calendar_date

select distinct
    -- business grain: one row per listing per calendar date
    listing_id,
    cast(date as date) as calendar_date,

    -- raw source stores availability as 't' / 'f', so convert it to boolean
    case
        when available = 't' then true
        when available = 'f' then false
        else null
    end as is_available,

    -- derive occupancy for downstream metrics
    -- this assumes unavailable dates are occupied/booked
    -- if the source later includes blocked dates, this logic may need to change
    case
        when available = 'f' then true
        when available = 't' then false
        else null
    end as is_occupied,

    -- keep reservation id from source for lineage and validation
    reservation_id,

    -- nightly price is already numeric in the raw calendar data
    price as nightly_price,

    -- booking rules from source
    minimum_nights,
    maximum_nights

from {{ source('raw', 'CALENDAR') }}

-- remove rows that cannot support the listing-day grain
where listing_id is not null
  and date is not null