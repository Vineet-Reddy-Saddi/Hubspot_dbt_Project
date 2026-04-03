{{ config(materialized='view') }}
-- grain: one row per listing_id per calendar_date

select
    -- daily grain: one row per listing per calendar date
    c.listing_id,
    c.calendar_date,
    c.is_available,
    c.is_occupied,
    c.reservation_id,
    c.nightly_price,
    c.minimum_nights,
    c.maximum_nights,

    -- enrich with static listing attributes for analysis
    l.listing_name,
    l.host_id,
    l.host_name,
    l.host_since_date,
    l.host_location,
    l.neighborhood,
    l.property_type,
    l.room_type,
    l.accommodates,
    l.bathrooms_count,
    l.bedrooms,
    l.beds,
    l.listing_price,
    l.number_of_reviews,
    l.first_review_date,
    l.last_review_date,
    l.review_scores_rating

from {{ ref('stg_calendar') }} as c

-- inner join ensures only listings with valid listing records are included
inner join {{ ref('stg_listings') }} as l
    on c.listing_id = l.listing_id