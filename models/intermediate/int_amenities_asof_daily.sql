{{ config(materialized='table') }}

-- Grain: one row per listing_id, calendar_date, amenity
-- Purpose: Assign the latest amenity snapshot to each listing-day using as-of logic

with eligible_snapshots as (

    -- For each listing-day, find all amenity snapshots that occurred
    -- on or before that date and rank them by recency
    select
        d.listing_id,
        d.calendar_date,
        s.changed_date,

        row_number() over (
            partition by d.listing_id, d.calendar_date
            order by s.changed_date desc
        ) as snapshot_rank

    from {{ ref('stg_calendar') }} d
    left join {{ ref('stg_amenities_snapshots') }} s
        on d.listing_id = s.listing_id
       and s.changed_date <= d.calendar_date

),

latest_snapshot_per_day as (

    -- Keep only the most recent valid snapshot for each listing-day
    select
        listing_id,
        calendar_date,
        changed_date
    from eligible_snapshots
    where snapshot_rank = 1

)

-- Expand the selected snapshot into individual amenities
select
    l.listing_id,
    l.calendar_date,
    l.changed_date as amenity_snapshot_date,
    f.amenity

from latest_snapshot_per_day l
left join {{ ref('stg_amenities_flat') }} f
    on l.listing_id = f.listing_id
   and l.changed_date = f.changed_date

-- Remove rows where no amenity exists for the selected snapshot
where f.amenity is not null