-- WHAT: list of Relationship Managers for the RM dropdown.
-- CACHE: 6 hours
select distinct p.id::text as id, p.full_name as name
from student_details sd
join profiles p on p.id = sd.rm_profile_id
order by 2
