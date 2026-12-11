-- TITLE: New enrolments by month (last 12 months)
-- VIEW: table
-- WHAT: learners enrolled each month, by programme.
-- PARAMS: rm, programme
-- CACHE: 6 hours
select to_char(sd.enrollment_date, 'YYYY-MM') as "Month",
       count(*) filter (where c.name = 'GHC')::int as "Healthcare",
       count(*) filter (where c.name in ('AUS', 'AUSL'))::int as "Ausbildung",
       count(*)::int as "Total"
from student_details sd
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where sd.enrollment_date >= date_trunc('month', current_date) - interval '11 months'
  and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 1
