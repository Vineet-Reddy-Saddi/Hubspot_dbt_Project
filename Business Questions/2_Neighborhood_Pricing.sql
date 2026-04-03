-- Average nightly price change per neighborhood between Jul 12 2021 and Jul 11 2022
with listing_price_change as (
    select
        neighborhood,
        listing_id,

        -- capture the nightly price on each boundary date
        avg(case when calendar_date = date '2021-07-12' then nightly_price end) as price_start,
        avg(case when calendar_date = date '2022-07-11' then nightly_price end) as price_end

    from rental_db.dev.mart_listing_daily
    where calendar_date in (date '2021-07-12', date '2022-07-11')
    group by
        neighborhood,
        listing_id
)
select
    neighborhood,

    -- average the per-listing price difference across all listings in the neighborhood
    round(avg(price_end - price_start), 2) as avg_price_increase

from listing_price_change

-- exclude listings that don't have a price on both dates
where price_start is not null
  and price_end   is not null

group by
    neighborhood
order by
    avg_price_increase desc,
    neighborhood