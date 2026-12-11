# Live Learning Report

German live learning report, read straight from Supabase with the read-only role `reporting_ro`.

## Run
1. `npm install`
2. Copy `.env.example` to `.env.local` and add the password.
3. `npm start`
4. Report: http://localhost:3000/report  |  SQL scratchpad: http://localhost:3000

## Where the queries are
Every number comes from one file in `queries/report/`. The comment at the top says what it
returns, where it is shown, the business rule, its parameters and a suggested cache time.
The page only adds up and formats the rows.

## API
`GET /api/report?from=YYYY-MM-DD&to=YYYY-MM-DD` returns `{ "<query file name>": rows }`.

## Notes for hosting (DigitalOcean)
- Cache `/api/report` per (from, to); the shortest suggested time is 1 hour.
- The server only listens on this computer. Before hosting: add a login, remove the
  scratchpad (`/` and `/api/run`, which run any SELECT), change the host check, and
  verify the database certificate.
- Set `REPORTING_DB_URL` as a secret environment variable.

## Not included yet
English report, class rating (not in Supabase), external exam pass % (rule not agreed),
RM and category filters.

## Report tabs (http://localhost:3000/report)

- Overview tab: `queries/report/`
- Other tabs: one folder each in `queries/tabs/`. Files run in name order.
- Dropdown lists: `queries/filters/`
- Methodology tab: built from the comments at the top of each query file.

Header lines the code reads: `TITLE`, `VIEW` (cards or table), `CAUTION`,
`PARAMS` (which values become $1, $2, ...: from, to, rm, programme, batch).

To add a table to a tab, add a .sql file to its folder. To add a new tab, add a
folder and one line in the `TABS` list in `public/report.html`.
