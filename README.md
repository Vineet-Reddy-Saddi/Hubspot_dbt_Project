# rental_db

`rental_db` transforms raw rental listing data into a business-ready daily mart for occupancy, pricing, and amenity analysis. The final output is `mart_listing_daily` — one row per listing per calendar date — combining listing attributes, daily availability and pricing, revenue metrics, and time-aware amenity flags.

---

## Project structure

```
rental_db/
├── models/
│   ├── staging/                        # Cleans and standardizes raw source tables
│   │   ├── src_rental.yml              # Source definitions (RENTAL_DB.RAW)
│   │   ├── stg_listings.sql
│   │   ├── stg_calendar.sql
│   │   ├── stg_amenities_snapshots.sql
│   │   └── stg_amenities_flat.sql
│   │
│   ├── intermediate/                   # Joins, enriches, and pivots staging models
│   │   ├── int_listing_calendar_enriched.sql
│   │   ├── int_daily_listing_metrics.sql
│   │   ├── int_amenities_asof_daily.sql
│   │   └── int_listing_amenity_flags_daily.sql
│   │
│   └── marts/                          # Final business-ready output
│       └── mart_listing_daily.sql
│
└── macros/
    └── pivot_amenities.sql             # Macro for pivoting amenity flags
```

**Staging** models are all materialized as views and are the only layer that reads directly from raw sources via `{{ source() }}`.

**Intermediate** models are materialized as views, except `int_amenities_asof_daily` which is a table due to the cost of its as-of join.

**`mart_listing_daily`** is materialized as a table and is the only model intended for direct use by analysts and BI tools.

---

## Getting started

1. Install dbt using [these instructions](https://docs.getdbt.com/docs/installation).

2. Clone this repository and change into the project directory:

```bash
cd rental_db
```

3. Set up a profile called `rental_db` to connect to Snowflake by following [these instructions](https://docs.getdbt.com/docs/configure-your-profile).

4. Confirm your profile is configured correctly:

```bash
dbt debug
```

5. Run all models:

```bash
dbt run
```

6. Test the output:

```bash
dbt test
```

7. Generate and view documentation:

```bash
dbt docs generate
dbt docs serve
```

---

## Resources

- [dbt documentation](https://docs.getdbt.com/)
- [dbt discourse](https://discourse.getdbt.com/)
- [dbt slack community](https://community.getdbt.com/)
