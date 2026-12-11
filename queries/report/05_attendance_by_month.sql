-- WHAT: overall German attendance % for each month since July 2026.
-- SHOWN IN: "Attendance by month" cards.
-- RULE: same as 04.
-- PARAMS: rm, programme
-- CACHE: 6 hours
select to_char(a.session_date, 'YYYY-MM') as month,
       round(100.0 * count(*) filter (where a.attended) / count(*), 1)::float as attendance_pct
from attendance a
join batches b on b.id = a.batch_id and b.name like 'GHC<>%'
join enrollments e on e.batch_id = a.batch_id and e.profile_id = a.profile_id
  and e.removed_date is null
  and not coalesce(e.recording_only, false)
  and e.status <> 'on_hold'
join student_details sd on sd.profile_id = a.profile_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where a.session_date >= date '2026-07-01' and a.session_date <= current_date
  and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 1
