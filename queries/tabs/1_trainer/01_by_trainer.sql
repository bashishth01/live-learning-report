-- TITLE: Trainers, lowest attendance first
-- VIEW: table
-- WHAT: batches, learners and attendance for each trainer in the period.
-- RULE: German batches "GHC<>..."; only GHC/AUS/AUSL learners; removed, recording-only
--       and on-hold enrolments left out. Attendance % = attended / marked.
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select coalesce(m.name, '(No trainer)') as "Trainer",
       count(distinct b.id)::int as "Batches",
       count(distinct a.profile_id)::int as "Learners",
       count(distinct (b.id, a.session_date))::int as "Sessions",
       round(100.0 * count(*) filter (where a.attended) / count(*), 1)::float as "Attendance %"
from attendance a
join batches b on b.id = a.batch_id and b.name like 'GHC<>%'
join enrollments e on e.batch_id = a.batch_id and e.profile_id = a.profile_id
  and e.removed_date is null and not coalesce(e.recording_only, false) and e.status <> 'on_hold'
join student_details sd on sd.profile_id = a.profile_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
left join mentors m on m.id = b.mentor_id
where a.session_date between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 5
