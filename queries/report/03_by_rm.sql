-- WHAT: learner stages split by Relationship Manager (all time; "new" uses the period).
-- SHOWN IN: "Candidates by RM" table.
-- RULE: same stage rule as 01. Learners with no RM show as "(Not Set)".
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
with s as (
  select coalesce(p.full_name, '(Not Set)') as rm,
         sd.enrollment_date,
         case when ss.name in ('Waiting for Exam', 'Outside Candidate') then 'Ongoing'
              else ss.bucket end as stage
  from student_details sd
  join student_statuses ss on ss.id = sd.status_id
  left join profiles p on p.id = sd.rm_profile_id
  left join categories c on c.id = sd.category_id
  where (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
)
select rm,
       count(*)::int as total,
       count(*) filter (where enrollment_date between $1::date and $2::date)::int as new,
       count(*) filter (where stage = 'Ongoing')::int as ongoing,
       count(*) filter (where stage = 'On Hold')::int as on_hold,
       count(*) filter (where stage = 'Completed')::int as completed,
       count(*) filter (where stage = 'Dropped')::int as dropped,
       count(*) filter (where stage = 'Refunded')::int as refunded
from s
group by rm
order by total desc
