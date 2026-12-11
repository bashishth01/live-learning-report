select table_name, table_type
from information_schema.tables
where table_schema = 'public'
order by table_type, table_name
