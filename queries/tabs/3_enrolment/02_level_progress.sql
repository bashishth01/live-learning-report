-- TITLE: Level progress (today)
-- VIEW: table
-- WHAT: current German level of learners in each stage.
-- RULE: level = student_details.language_progress. Stage rule as in 01.
-- PARAMS: rm, programme
-- CACHE: 1 hour
select coalesce(nullif(sd.language_progress, ''), '(Not set)') as "Level",
       count(*) filter (where ss.bucket = 'Ongoing' or ss.name in ('Waiting for Exam', 'Outside Candidate'))::int as "Ongoing",
       count(*) filter (where ss.bucket = 'On Hold')::int as "On hold",
       count(*) filter (where ss.bucket = 'Dropped')::int as "Dropped",
       count(*)::int as "All"
from student_details sd
join student_statuses ss on ss.id = sd.status_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 1
