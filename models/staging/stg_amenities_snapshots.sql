{{ config(materialized='view') }}
-- Grain: one row per listing_id per changed_date

select distinct
    -- listing identifier from the source system
    listing_id,

    -- date when the amenity snapshot changed
    cast(change_at as date) as changed_date,

    -- preserve raw source payload for lineage and debugging
    amenities as amenities_snapshot_raw,

    -- parse amenities into json for downstream flattening
    try_parse_json(amenities) as amenities_snapshot_json

from {{ source('raw', 'AMENITIES_CHANGELOG') }}

-- keep only usable snapshot records
where listing_id is not null
  and change_at is not null
  and amenities is not null