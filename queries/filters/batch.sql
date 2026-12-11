-- WHAT: list of German batches for the Batch dropdown (Session roster tab).
-- CACHE: 1 hour
select id::text as id, name
from batches
where name like 'GHC<>%'
order by (status = 'Active') desc, name
