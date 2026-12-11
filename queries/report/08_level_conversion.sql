-- WHAT: how many learners have reached their programme's target level (today).
-- SHOWN IN: "Conversion to target level" cards.
-- RULE: Healthcare (GHC) target is B2. Ausbildung (AUS, AUSL) target is B1 or higher.
--       Base = learners with a level, including dropped ones.
-- PARAMS: rm, programme
-- CACHE: 6 hours
select case when c.name = 'GHC' then 'Healthcare' else 'Ausbildung' end as programme,
       count(*)::int as learners,
       count(*) filter (where case when c.name = 'GHC' then sd.language_progress = 'B2'
                                   else sd.language_progress in ('B1', 'B2') end)::int as reached
from student_details sd
join categories c on c.id = sd.category_id and c.name in ('GHC', 'AUS', 'AUSL')
where sd.language_progress in ('A1', 'A2', 'B1', 'B2')
  and (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1
order by 1 desc
