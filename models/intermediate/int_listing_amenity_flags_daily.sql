{{ config(materialized='view') }}

-- Grain: one row per listing_id, calendar_date
-- Purpose: Pivot amenities into daily boolean flags for each listing

select
    listing_id,
    calendar_date,

    {{ pivot_amenities([
        'wifi',
        'kitchen',
        'heating',
        'air conditioning',
        'washer',
        'dryer',
        'hot water',
        'lockbox',
        'first aid kit'
    ]) }}

from {{ ref('int_amenities_asof_daily') }}

group by
    listing_id,
    calendar_date