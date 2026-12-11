-- TITLE: Tests by batch
-- VIEW: table
-- WHAT: result counts for each batch and test.
-- RULE: as in 01_summary.
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select b.name as "Batch", t.test_type as "Test",
       count(*) filter (where not coalesce(t.absent, false) and t.total_score >= 70)::int as "Pass",
       count(*) filter (where not coalesce(t.absent, false) and t.total_score < 70)::int as "Fail",
       count(*) filter (where t.absent)::int as "Absent",
       count(*) filter (where not coalesce(t.absent, false) and t.total_score is null)::int as "Pending"
from test_results t
join batches b on b.id = t.batch_id and b.name like 'GHC<>%'
left join student_details sd on sd.profile_id = t.profile_id
left join categories c on c.id = sd.category_id
where coalesce(t.date_of_test, t.created_at::date) between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
group by 1, 2
order by 1, 2
