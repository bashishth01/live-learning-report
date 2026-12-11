-- TITLE: External exam bookings (all time)
-- VIEW: cards
-- WHAT: Goethe/other external exam bookings by outcome. One booking has four modules,
--       each stored as JSON {date, pass, booked, resultReceived, score}.
-- RULE: Passed = all four modules passed. Partial = some passed. Failed = a result is in
--       and none passed. Upcoming = no result yet and a module date today or later.
--       Awaiting = everything else.
-- CAUTION: our own definition; not yet matched to the internal portal's Exam Report.
-- PARAMS: rm, programme
-- CACHE: 1 hour
with m as (
  select eb.id,
         count(*) filter (where (j->>'pass')::boolean) as passed,
         count(*) filter (where (j->>'resultReceived')::boolean) as results,
         max(nullif(j->>'date', '')) as last_date
  from exam_bookings eb
  cross join lateral (values (eb.listening_json), (eb.reading_json), (eb.writing_json), (eb.speaking_json)) v(j)
  left join student_details sd on sd.profile_id = eb.profile_id
  left join categories c on c.id = sd.category_id
  where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
    and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
  group by eb.id
)
select count(*)::int as "Bookings",
       count(*) filter (where passed = 4)::int as "Passed",
       count(*) filter (where passed between 1 and 3)::int as "Partial",
       count(*) filter (where passed = 0 and results > 0)::int as "Failed",
       count(*) filter (where results = 0 and last_date >= current_date::text)::int as "Upcoming",
       count(*) filter (where results = 0 and coalesce(last_date < current_date::text, true))::int as "Awaiting"
from m
