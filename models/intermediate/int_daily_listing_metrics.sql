{{ config(materialized='view') }}

-- Grain: one row per listing_id per calendar_date

select
    listing_id,
    calendar_date,

    -- availability and booking status
    is_available,
    is_occupied,
    reservation_id,

    -- pricing and booking constraints
    nightly_price,
    minimum_nights,
    maximum_nights,

    -- listing attributes for segmentation and analysis
    listing_name,
    host_id,
    host_name,
    host_since_date,
    host_location,
    neighborhood,
    property_type,
    room_type,
    accommodates,
    bathrooms_count,
    bedrooms,
    beds,
    listing_price,
    number_of_reviews,
    first_review_date,
    last_review_date,
    review_scores_rating,

    -- metric: count of available nights (used for occupancy rate calculations)
    case
        when is_available then 1
        else 0
    end as available_nights,

    -- metric: count of occupied nights
    case
        when is_occupied then 1
        else 0
    end as occupied_nights,

    -- metric: actual revenue earned (only when occupied)
    case
        when is_occupied then nightly_price
        else 0
    end as realized_revenue,

    -- metric: maximum possible revenue if the listing was booked
    nightly_price as potential_revenue

from {{ ref('int_listing_calendar_enriched') }}