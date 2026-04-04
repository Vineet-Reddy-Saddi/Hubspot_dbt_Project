{{ config(materialized='table') }}

-- Grain: one row per listing_id, calendar_date
-- Purpose: Final business-ready mart combining daily listing performance,
-- listing attributes, derived metrics, and amenity flags

select
    m.listing_id,
    m.calendar_date,

    -- booking and pricing fields
    m.is_available,
    m.is_occupied,
    m.reservation_id,
    m.nightly_price,
    m.minimum_nights,
    m.maximum_nights,

    -- listing attributes
    m.listing_name,
    m.host_id,
    m.host_name,
    m.host_since_date,
    m.host_location,
    m.neighborhood,
    m.property_type,
    m.room_type,
    m.accommodates,
    m.bathrooms_count,
    m.bedrooms,
    m.beds,
    m.listing_price,
    m.number_of_reviews,
    m.first_review_date,
    m.last_review_date,
    m.review_scores_rating,

    -- business metrics
    m.available_nights,
    m.occupied_nights,
    m.realized_revenue,
    m.potential_revenue,

    -- amenity flags
    coalesce(a.has_wifi, false)             as has_wifi,
    coalesce(a.has_kitchen, false)          as has_kitchen,
    coalesce(a.has_heating, false)          as has_heating,
    coalesce(a.has_air_conditioning, false) as has_air_conditioning,
    coalesce(a.has_washer, false)           as has_washer,
    coalesce(a.has_dryer, false)            as has_dryer,
    coalesce(a.has_hot_water, false)        as has_hot_water,
    coalesce(a.has_lockbox, false)          as has_lockbox,
    coalesce(a.has_first_aid_kit, false)    as has_first_aid_kit

from {{ ref('int_daily_listing_metrics') }} m
left join {{ ref('int_listing_amenity_flags_daily') }} a
    on m.listing_id = a.listing_id
   and m.calendar_date = a.calendar_date