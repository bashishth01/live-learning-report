-- TITLE: Contracts today
-- VIEW: cards
-- WHAT: contracts active, expiring and expired, counted from contract_end_date.
-- RULE: leaves out the statuses listed in app_settings
--       'contract_tracker_excluded_statuses' (same list as the internal portal).
-- PARAMS: rm, programme
-- CACHE: 6 hours
with x as (
  select sd.contract_end_date - current_date as days_left
  from student_details sd
  join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
  join student_statuses ss on ss.id = sd.status_id
  where ss.name not in (select jsonb_array_elements_text(value::jsonb) from app_settings
                        where key = 'contract_tracker_excluded_statuses')
    and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
    and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
)
select count(*) filter (where days_left >= 0)::int as "Active",
       count(*) filter (where days_left between 0 and 30)::int as "Expiring in 30 days",
       count(*) filter (where days_left between 0 and 60)::int as "Expiring in 60 days",
       count(*) filter (where days_left between 0 and 90)::int as "Expiring in 90 days",
       count(*) filter (where days_left < 0)::int as "Expired",
       count(*) filter (where days_left is null)::int as "No end date"
from x
