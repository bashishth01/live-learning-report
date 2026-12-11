-- TITLE: B1/B2 learners without a CV
-- VIEW: table
-- WHAT: follow-up list. Same rule as 01_summary.
-- PARAMS: rm, programme
-- CACHE: 1 hour
select pr.full_name as "Learner", c.name as "Programme", sd.language_progress as "Level",
       ss.name as "Status", coalesce(rm.full_name, '(Not Set)') as "RM"
from student_details sd
join student_statuses ss on ss.id = sd.status_id
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
join profiles pr on pr.id = sd.profile_id
left join profiles rm on rm.id = sd.rm_profile_id
where sd.language_progress in ('B1', 'B2') and ss.bucket not in ('Dropped', 'Refunded')
  and not exists (select 1 from student_resumes r where r.profile_id = sd.profile_id and r.resume_data is not null)
  and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
order by 3 desc, 1
