--Query 1 
-- Monthly revenue split by whether the listing has air conditioning
with monthly_revenue as (
    select
        date_trunc('month', calendar_date)::date as revenue_month,
        has_air_conditioning,
        sum(realized_revenue)                     as total_revenue
    from rental_db.dev.mart_listing_daily
    group by
        date_trunc('month', calendar_date)::date,
        has_air_conditioning
)
select
    revenue_month,
    has_air_conditioning,
    total_revenue,

    -- percentage of total revenue within each month
    round(
        100.0 * total_revenue
        / sum(total_revenue) over (partition by revenue_month),
        1
    ) as pct_of_month_revenue

from monthly_revenue
order by
    revenue_month,
    has_air_conditioning desc 