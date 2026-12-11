-- WHAT: attendance for every German batch with classes in the period.
-- SHOWN IN: batch table, trainer table, attendance cards (added up in the page).
-- RULE (matches internal portal): German batches are named "GHC<>...".
--       Count only GHC, AUS and AUSL learners. Leave out removed, recording-only
--       and on-hold enrolments. Attendance % = attended / marked.
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select b.name as batch,
       b.level,
       coalesce(m.name, '(No trainer)') as trainer,
       count(distinct a.profile_id)::int as learners,
       count(*)::int as marked,
       count(*) filter (where a.attended)::int as attended
from attendance a
join batches b on b.id = a.batch_id and b.name like 'GHC<>%'
join enrollments e on e.batch_id = a.batch_id and e.profile_id = a.profile_id
  and e.removed_date is null
  and not coalesce(e.recording_only, false)
  and e.status <> 'on_hold'
join student_details sd on sd.profile_id = a.profile_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
left join mentors m on m.id = b.mentor_id
where a.session_date between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by b.name, b.level, m.name
order by (count(*) filter (where a.attended))::numeric / count(*), b.name
