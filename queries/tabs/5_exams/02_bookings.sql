-- TITLE: Bookings
-- VIEW: table
-- WHAT: one row per booking with each module's date and score (P = pass, F = fail).
-- PARAMS: rm, programme
-- CACHE: 1 hour
select pr.full_name as "Learner", eb.exam_type as "Exam", eb.level as "Level",
       concat_ws(' ', eb.listening_json->>'date', eb.listening_json->>'score',
         case when (eb.listening_json->>'resultReceived')::boolean then case when (eb.listening_json->>'pass')::boolean then 'P' else 'F' end end) as "Listening",
       concat_ws(' ', eb.reading_json->>'date', eb.reading_json->>'score',
         case when (eb.reading_json->>'resultReceived')::boolean then case when (eb.reading_json->>'pass')::boolean then 'P' else 'F' end end) as "Reading",
       concat_ws(' ', eb.writing_json->>'date', eb.writing_json->>'score',
         case when (eb.writing_json->>'resultReceived')::boolean then case when (eb.writing_json->>'pass')::boolean then 'P' else 'F' end end) as "Writing",
       concat_ws(' ', eb.speaking_json->>'date', eb.speaking_json->>'score',
         case when (eb.speaking_json->>'resultReceived')::boolean then case when (eb.speaking_json->>'pass')::boolean then 'P' else 'F' end end) as "Speaking",
       to_char(eb.booked_at, 'YYYY-MM-DD') as "Booked on"
from exam_bookings eb
join profiles pr on pr.id = eb.profile_id
left join student_details sd on sd.profile_id = eb.profile_id
left join categories c on c.id = sd.category_id
where (nullif($1, '') is null or sd.rm_profile_id::text = $1)
  and (nullif($2, '') is null or c.name = any(case $2 when 'Healthcare' then '{GHC}'::text[] else '{AUS,AUSL}'::text[] end))
order by eb.booked_at desc
