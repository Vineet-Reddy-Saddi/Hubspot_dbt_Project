-- Longest possible stay for listings that have both a lockbox and a first aid kit
with eligible_days as (
    select
        listing_id,
        calendar_date,
        maximum_nights
    from rental_db.dev.mart_listing_daily
    where is_available
      and has_lockbox
      and has_first_aid_kit
),

grouped_days as (
    select
        listing_id,
        calendar_date,
        maximum_nights,

        -- subtracting the row number from the date produces the same value
        -- for consecutive dates, creating a group key per contiguous window
        dateadd('day', -row_number() over (
            partition by listing_id
            order by calendar_date
        ), calendar_date) as grp

    from eligible_days
),

stays as (
    -- each group is one contiguous block of available days
    select
        listing_id,
        grp,
        min(calendar_date)  as start_date,
        max(calendar_date)  as end_date,
        count(*)            as available_days,
        min(maximum_nights) as max_allowed_stay
    from grouped_days
    group by
        listing_id,
        grp
)

select
    listing_id,

    -- the stay is capped by whatever the host allows, even if more days are available
    max(least(available_days, max_allowed_stay)) as longest_possible_stay

from stays
group by
    listing_id
order by
    longest_possible_stay desc,
    listing_id