# Hospital Management Database System

This repository contains the hosted version of the COE 418 Hospital Management Database project.

The website is hosted using GitHub Pages. Supabase provides PostgreSQL, authentication, the Data API, row-level security, views, and database triggers.

## Main Features

- Staff email and password login
- Approved-staff authorization
- Dashboard with live database totals
- Add, search, update, and delete operations
- Column filters and sortable table headings
- Pagination and selectable page sizes
- Live record and report result counts
- Status badges and direct row editing
- Human-readable patient, doctor, department, medication and billing labels instead of foreign-key numbers
- One-click data refresh and CSV export
- Light and dark interface themes
- Dashboard quick actions for common records
- Departments, doctors, patients, rooms, appointments, admissions, medical records, prescriptions, medications, bills, and payments
- Prepared joined reports
- CSV export
- Capacity-aware room and bed availability updates
- Automatic medication stock updates
- Automatic bill payment-status updates
- Responsive desktop and mobile layout

## Data Rules Checked by the Database

Every rule below is enforced inside PostgreSQL, so it holds for the website, the Data API and the SQL Editor alike:

- A room cannot take more patients than its beds, and a room under maintenance takes none; room status is always calculated.
- A patient can have only one open admission, and only one appointment at a given time; a doctor cannot be booked twice at the same time.
- A prescription item takes its quantity from stock and is refused when there is not enough; deleting it puts the stock back.
- A bill comes from exactly one appointment, admission or prescription, belongs to that source's patient, and each source is billed once.
- A payment cannot exceed what is still owed or be dated before its bill; the bill status (Unpaid, Partially Paid, Paid) is always calculated.
- Medical records and payments are kept: a patient with records, or a bill with payments, cannot be deleted.
- Only `admin` accounts can delete records; `staff` accounts can view, add and edit.

## Required Setup

Follow [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) from beginning to end.

The short version is:

1. Create a Supabase project.
2. Run `supabase/01_schema.sql`, `02_functions_triggers.sql`, `03_views.sql` and `04_seed_data.sql` in the SQL Editor, in that order.
3. Create a Supabase Auth user, put its e-mail in `supabase/07_security.sql`, and run that file (it also approves the user as `admin`).
4. Copy the project URL and publishable key into `js/config.js`.
5. Upload the repository contents to GitHub.
6. Enable GitHub Pages from the `main` branch and repository root.

`05_queries.sql` and `06_transactions.sql` hold the expert queries and the COMMIT/ROLLBACK demonstrations for the course.

## Project Structure

| Path | Purpose |
| --- | --- |
| `index.html` | Staff login page |
| `app.html` | Main management application |
| `css/styles.css` | Responsive interface styling |
| `js/config.js` | Supabase URL and publishable key |
| `js/supabase-client.js` | Supabase browser client initialization |
| `js/login.js` | Login and session handling |
| `js/app.js` | Dashboard, CRUD, reports, and CSV export |
| `supabase/01_schema.sql` | Tables, keys, constraints, referential actions and indexes |
| `supabase/02_functions_triggers.sql` | Functions, triggers and the `record_payment` procedure |
| `supabase/03_views.sql` | Eight report views |
| `supabase/04_seed_data.sql` | 275 fictional sample rows and verification queries |
| `supabase/05_queries.sql` | Expert queries: joins, aggregation, subqueries, division |
| `supabase/06_transactions.sql` | COMMIT, ROLLBACK and SAVEPOINT demonstrations |
| `supabase/07_security.sql` | RLS, GRANT/REVOKE, staff approval, read-only role, SQL-injection demo |
| `supabase/local_testing/` | Local test scripts and results (never run on Supabase) |
| `DEPLOYMENT_GUIDE.md` | Complete setup instructions |
| `SECURITY.md` | Required security rules |

## Local Preview

Open a terminal in the repository folder and run:

```bash
python -m http.server 8000
```

Then visit:

```text
http://localhost:8000
```

The Supabase project must already be configured for login and database access to work.

## Important

The publishable key or legacy anonymous key may be used in `js/config.js` because database access is protected by Supabase Auth and RLS.

Never place the service-role key, secret key, database password, or personal access token in this repository.

## Team

| Member | Role |
| --- | --- |
| Hussein Ayash | _to be filled in by the team_ |
| Jad Hankir | _to be filled in by the team_ |
