-- WHAT: how many learners are in each stage today (all time, not date filtered).
-- SHOWN IN: "Learners" cards.
-- RULE: stage = student_statuses.bucket, except "Waiting for Exam" and
--       "Outside Candidate", which count as Ongoing (business rule, 23 Oct 2026).
--       The internal portal counts those two as Completed.
-- PARAMS: rm, programme
-- CACHE: 1 hour
select case when ss.name in ('Waiting for Exam', 'Outside Candidate') then 'Ongoing'
            else ss.bucket end as stage,
       count(*)::int as learners
from student_details sd
join student_statuses ss on ss.id = sd.status_id
left join categories c on c.id = sd.category_id
where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 2 desc
