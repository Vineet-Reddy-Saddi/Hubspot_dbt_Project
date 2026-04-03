-- Generates a boolean flag column for each amenity in the list.
-- Uses max() to collapse the long-form amenity rows into a single listing-date row.
{% macro pivot_amenities(amenity_list) %}
    {%- for amenity in amenity_list %}
    -- true if the listing had '{{ amenity }}' on that date, else false
    max(
        case
            when amenity = '{{ amenity }}' then true
            else false
        end
    ) as has_{{ amenity | replace(' ', '_') | replace('-', '_') | lower }}
    {%- if not loop.last %},{% endif %}
    {%- endfor %}
{% endmacro %}