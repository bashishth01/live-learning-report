-- WHAT: internal Final Exam results in the period.
-- SHOWN IN: "Internal pass %" card.
-- RULE: pass % = passed / learners with a score (absent not counted).
--       A1, A2: total score 68 or more.
--       B1, B2: each of the four modules 17.5 or more (out of 25).
--       The internal portal uses a different rule (70% of whole batch).
-- PARAMS: from, to, rm, programme
-- CACHE: 1 hour
select count(*)::int as attempted,
       count(*) filter (where
            (b.level in ('A1', 'A2') and t.total_score >= 68)
         or (b.level in ('B1', 'B2') and t.hoeren >= 17.5 and t.lesen >= 17.5
             and t.schreiben >= 17.5 and t.sprechen >= 17.5))::int as passed
from test_results t
join batches b on b.id = t.batch_id and b.name like 'GHC<>%'
left join student_details sd on sd.profile_id = t.profile_id
left join categories c on c.id = sd.category_id
where t.test_type ilike 'final%'
  and not coalesce(t.absent, false)
  and t.total_score is not null
  and coalesce(t.date_of_test, t.created_at::date) between $1::date and $2::date
  and (nullif($3, '') is null or sd.rm_profile_id::text = $3)
  and (nullif($4, '') is null or c.name = any(case $4 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
