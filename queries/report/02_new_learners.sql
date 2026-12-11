-- WHAT: learners whose enrolment date falls in the selected period.
-- SHOWN IN: "New" card.
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select count(*)::int as new_learners
from student_details sd
left join categories c on c.id = sd.category_id
where sd.enrollment_date between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
