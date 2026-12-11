-- WHAT: German batches started, running and completed.
-- SHOWN IN: "Classes and batches" cards.
-- RULE: new = start date in period. ongoing = status Active today.
--       completed = status changed to Completed in period.
-- CAUTION: batch end dates are empty in the database, and some statuses were
--       changed in bulk, so "completed" is approximate.
-- NOTE: counts batches, so the RM and programme filters do not apply.
-- PARAMS: from, to
-- CACHE: 1 hour
select count(*) filter (where start_date between $1::date and $2::date)::int as new_batches,
       count(*) filter (where status = 'Active')::int as ongoing_batches,
       count(*) filter (where status = 'Completed'
         and (status_changed_at at time zone 'Asia/Kolkata')::date between $1::date and $2::date)::int as completed_batches
from batches
where name like 'GHC<>%'
