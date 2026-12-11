-- TITLE: Session by session
-- VIEW: table
-- WHAT: each class day in the period: learners marked and attended. Pick a batch above.
-- RULE: same attendance rule as the Trainer tab.
-- PARAMS: from, to, rm, programme, batch
-- CACHE: 15 minutes
select to_char(a.session_date, 'YYYY-MM-DD') as "Date", b.name as "Batch",
       count(*)::int as "Marked",
       count(*) filter (where a.attended)::int as "Attended",
       round(100.0 * count(*) filter (where a.attended) / count(*), 1)::float as "Attendance %"
from attendance a
join batches b on b.id = a.batch_id and b.name like 'GHC<>%'
join enrollments e on e.batch_id = a.batch_id and e.profile_id = a.profile_id
  and e.removed_date is null and not coalesce(e.recording_only, false) and e.status <> 'on_hold'
join student_details sd on sd.profile_id = a.profile_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where a.session_date between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
  and (nullif($5, '') is null or b.id::text = $5)
group by 1, 2
order by 1 desc, 2
