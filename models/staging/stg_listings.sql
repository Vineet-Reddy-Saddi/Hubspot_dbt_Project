{{ config(materialized='view') }}
-- Grain: one row per listing_id 

select distinct
    -- business key for the listing
    id as listing_id,

    -- light text cleanup for display fields
    trim(name) as listing_name,
    host_id,
    trim(host_name) as host_name,

    -- convert source text dates into proper date fields
    cast(host_since as date) as host_since_date,

    -- keep location text mostly as-is, just remove extra spaces
    trim(host_location) as host_location,

    -- preserve raw semi-structured field for lineage / future parsing
    host_verifications as host_verifications_raw,

    -- clean grouping fields used later in analysis
    trim(neighborhood) as neighborhood,
    trim(initcap(property_type)) as property_type,
    trim(initcap(room_type)) as room_type,

    accommodates,

    -- keep the raw bathroom description for context
    trim(bathrooms_text) as bathrooms_text,

    -- extract numeric bathroom count from text like '1 bath' or '1.5 baths'
    try_to_number(
        regexp_substr(bathrooms_text, '[0-9]+(\\.[0-9]+)?')
    ) as bathrooms_count,

    bedrooms,
    beds,

    -- keep the raw amenities snapshot from the listings table
    amenities as amenities_snapshot_raw,

    -- preserve original price text for traceability
    price as price_raw,

    -- strip currency symbols / commas and convert to numeric
    try_to_number(
        regexp_replace(price, '[^0-9.]', '')
    ) as listing_price,

    number_of_reviews,

    -- convert review dates into proper date types
    cast(first_review as date) as first_review_date,
    cast(last_review as date) as last_review_date,

    review_scores_rating

from {{ source('raw', 'LISTINGS') }}

-- rows without a listing id cannot be used reliably downstream
where id is not null