{{ config(materialized='view') }}
-- Grain: one row per listing_id per changed_date per amenity

select distinct
    -- preserve the historical keys from the snapshot model
    s.listing_id,
    s.changed_date,

    -- flatten each amenity into its own row and standardize text
    lower(trim(f.value::string)) as amenity

from {{ ref('stg_amenities_snapshots') }} as s,
lateral flatten(input => s.amenities_snapshot_json) as f

-- keep only usable amenity values
where f.value is not null
  and trim(f.value::string) <> ''