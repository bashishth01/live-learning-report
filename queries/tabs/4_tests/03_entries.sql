-- TITLE: Learner results
-- VIEW: table
-- WHAT: one row per test entry, newest first.
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select to_char(coalesce(t.date_of_test, t.created_at::date), 'YYYY-MM-DD') as "Date",
       pr.full_name as "Learner", b.name as "Batch", t.test_type as "Test", t.level as "Level",
       t.hoeren::float as "Hoeren", t.lesen::float as "Lesen", t.schreiben::float as "Schreiben",
       t.sprechen::float as "Sprechen", t.total_score::float as "Total",
       case when t.absent then 'Absent' when t.total_score is null then 'Pending'
            when t.total_score >= 70 then 'Pass' else 'Fail' end as "Result"
from test_results t
join batches b on b.id = t.batch_id and b.name like 'GHC<>%'
join profiles pr on pr.id = t.profile_id
left join student_details sd on sd.profile_id = t.profile_id
left join categories c on c.id = sd.category_id
where coalesce(t.date_of_test, t.created_at::date) between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
order by 1 desc, 2
