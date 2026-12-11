-- TITLE: Stage wise by programme (today)
-- VIEW: table
-- WHAT: learners in each stage, split by programme.
-- RULE: stage = student_statuses.bucket; "Waiting for Exam" and "Outside Candidate"
--       count as Ongoing (the internal portal counts them as Completed).
-- PARAMS: rm, programme
-- CACHE: 1 hour
select case when ss.name in ('Waiting for Exam', 'Outside Candidate') then 'Ongoing' else ss.bucket end as "Stage",
       count(*) filter (where c.name = 'GHC')::int as "Healthcare",
       count(*) filter (where c.name in ('AUS', 'AUSL'))::int as "Ausbildung",
       count(*)::int as "Total"
from student_details sd
join student_statuses ss on ss.id = sd.status_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 4 desc
