-- TITLE: Mentor hours and payout in the period
-- VIEW: table
-- WHAT: sessions and hours from recording_invoice_entries.
-- CAUTION: the hourly rate is NOT in the database. 500 rupees is an assumption
--          copied from the old report. Confirm before paying from this.
-- NOTE: RM and programme filters do not apply here.
-- PARAMS: from, to
-- CACHE: 1 hour
select coalesce(m.name, '(No mentor)') as "Mentor",
       count(distinct r.batch_id)::int as "Batches",
       count(*)::int as "Sessions",
       round(sum(r.duration_minutes) / 60.0, 1)::float as "Hours",
       round(sum(r.duration_minutes) / 60.0 * 500)::int as "Payout at Rs 500/hr (assumed)"
from recording_invoice_entries r
left join mentors m on m.id = r.mentor_id
where r.session_date between $1::date and $2::date
group by 1
order by 4 desc
