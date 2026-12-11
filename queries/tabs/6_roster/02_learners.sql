-- TITLE: Learners, lowest attendance first
-- VIEW: table
-- WHAT: each learner's attendance in the period, with the dates missed.
-- RULE: same attendance rule as the Trainer tab.
-- PARAMS: from, to, rm, programme, batch
-- CACHE: 15 minutes
select pr.full_name as "Learner", b.name as "Batch",
       count(*)::int as "Classes",
       count(*) filter (where a.attended)::int as "Attended",
       round(100.0 * count(*) filter (where a.attended) / count(*), 1)::float as "Attendance %",
       coalesce(string_agg(to_char(a.session_date, 'DD Mon'), ', ' order by a.session_date) filter (where not a.attended), '') as "Missed on"
from attendance a
join batches b on b.id = a.batch_id and b.name like 'GHC<>%'
join enrollments e on e.batch_id = a.batch_id and e.profile_id = a.profile_id
  and e.removed_date is null and not coalesce(e.recording_only, false) and e.status <> 'on_hold'
join student_details sd on sd.profile_id = a.profile_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
join profiles pr on pr.id = a.profile_id
where a.session_date between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
  and (nullif($5, '') is null or b.id::text = $5)
group by a.profile_id, pr.full_name, b.name
order by 5, 1
