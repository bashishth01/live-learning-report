-- TITLE: CVs (today)
-- VIEW: cards
-- WHAT: how many German-programme learners have a CV saved in student_resumes.
-- RULE: "B1/B2 without CV" = level B1 or B2, not Dropped or Refunded, no CV row.
-- CAUTION: not yet matched to the internal portal's CV Report.
-- PARAMS: rm, programme
-- CACHE: 1 hour
with x as (
  select sd.language_progress as level, ss.bucket,
         exists (select 1 from student_resumes r where r.profile_id = sd.profile_id and r.resume_data is not null) as has_cv
  from student_details sd
  join student_statuses ss on ss.id = sd.status_id
  join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
  where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
    and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
)
select count(*) filter (where has_cv)::int as "Learners with CV",
       count(*) filter (where level in ('B1', 'B2') and bucket not in ('Dropped', 'Refunded') and has_cv)::int as "B1/B2 with CV",
       count(*) filter (where level in ('B1', 'B2') and bucket not in ('Dropped', 'Refunded') and not has_cv)::int as "B1/B2 without CV"
from x
