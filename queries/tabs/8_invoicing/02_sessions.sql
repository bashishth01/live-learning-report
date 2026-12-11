-- TITLE: Sessions
-- VIEW: table
-- WHAT: each recorded session counted in 01_by_mentor.
-- PARAMS: from, to
-- CACHE: 1 hour
select to_char(r.session_date, 'YYYY-MM-DD') as "Date", coalesce(m.name, '(No mentor)') as "Mentor",
       b.name as "Batch", r.duration_minutes::int as "Minutes"
from recording_invoice_entries r
left join mentors m on m.id = r.mentor_id
left join batches b on b.id = r.batch_id
where r.session_date between $1::date and $2::date
order by 1 desc, 2
