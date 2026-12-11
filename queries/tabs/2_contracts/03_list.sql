-- TITLE: Expired or expiring within 90 days
-- VIEW: table
-- WHAT: learner-wise list, most overdue first. Same exclusions as 01_summary.
-- PARAMS: rm, programme
-- CACHE: 6 hours
select pr.full_name as "Learner",
       c.name as "Programme",
       ss.name as "Status",
       coalesce(rm.full_name, '(Not Set)') as "RM",
       to_char(sd.contract_end_date, 'YYYY-MM-DD') as "Contract end",
       (sd.contract_end_date - current_date) as "Days left"
from student_details sd
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
join student_statuses ss on ss.id = sd.status_id
join profiles pr on pr.id = sd.profile_id
left join profiles rm on rm.id = sd.rm_profile_id
where ss.name not in (select jsonb_array_elements_text(value::jsonb) from app_settings
                      where key = 'contract_tracker_excluded_statuses')
  and sd.contract_end_date <= current_date + 90
  and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
order by sd.contract_end_date
