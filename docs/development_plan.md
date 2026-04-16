# EasyHealth Development Plan

## Phase 0 — Project Setup & Configuration

**Goal:** Scaffold a Rails app in Docker with all tooling wired up. A "hello world" page loads, tests pass, linter runs, and common tasks are available via `make`.

### 0.1 Rails App Scaffold

- [x] `rails new easy_health --database=postgresql --css=tailwind --skip-jbuilder --skip-mailer --skip-mailbox --skip-action-text --skip-active-storage`
- [x] Confirm app boots with a root route rendering a simple "EasyHealth" page
- [x] Add `.ruby-version` file

### 0.2 Docker & docker-compose

- [x] `Dockerfile` — multi-stage (dev + prod targets)
- [x] `docker-compose.yml` with services:
  - `web` — Rails app
  - `db` — PostgreSQL
  - `redis` — Redis (for Sidekiq + ActionCable)
- [x] `.dockerignore`
- [x] Verify `docker-compose up` boots the app and connects to Postgres

### 0.3 Makefile

- [x] `make setup` — build containers, create/migrate DB, install deps
- [x] `make up` — `docker compose up -d`
- [x] `make down` — `docker compose down`
- [x] `make console` — `rails console` inside container
- [x] `make test` — run full test suite (RSpec + Cucumber)
- [x] `make spec` — run RSpec only
- [x] `make features` — run Cucumber only
- [x] `make lint` — run RuboCop
- [x] `make lint-fix` — run RuboCop with auto-correct
- [x] `make generate_data` — run dummy data generator script (stub for now)
- [x] `make db-reset` — drop, create, migrate, seed
- [x] `make sh` — shell into the web container

### 0.4 Git & GitHub

- [x] `git init`, initial commit
- [x] `.gitignore` (Rails defaults + Docker + IDE files)
- [ ] Create GitHub repo, push
- [ ] Branch strategy: `main` (stable) + feature branches

### 0.5 RuboCop

- [x] Add gems: `rubocop`, `rubocop-rails`, `rubocop-rspec`, `rubocop-performance`
- [x] `.rubocop.yml` with sensible defaults (line length 120, etc.)
- [x] Verify `make lint` passes on fresh scaffold

### 0.6 RSpec

- [x] Add gems: `rspec-rails`, `factory_bot_rails`
- [x] `rails generate rspec:install`
- [x] Add a trivial spec (e.g., root route returns 200)
- [x] Verify `make spec` passes

### 0.7 Cucumber + Capybara

- [x] Add gems: `cucumber-rails`, `capybara`, `selenium-webdriver`
- [x] `rails generate cucumber:install`
- [x] Add a trivial feature (e.g., visit homepage, see "EasyHealth")
- [x] Verify `make features` passes

### 0.8 Core Gems (installed but not yet configured)

- [x] `sidekiq` — added to Gemfile, mounted route, but no jobs yet
- [x] `pagy` — added to Gemfile, included in ApplicationController
- [x] `dry-validation`, `dry-types` — added to Gemfile only
- [x] `hotwire-rails` (turbo-rails + stimulus-rails) — ships with Rails 7.1+, verify present

### 0.9 Smoke Test

- [x] `make setup && make run` → app loads at localhost:3000
- [x] `make test` → all specs + features green
- [x] `make lint` → no offenses
- [x] Commit: "Phase 0: Project setup with Docker, RSpec, Cucumber, RuboCop"

---

## Phase 1 — Core Functionality (Minimum Working Solution)

**Goal:** A fully working application — user can upload CSV files, data is validated and persisted, and both tabs display data correctly. Synchronous processing (no background jobs). Architecture supports Phase 2 extensions.

### 1.1 Database Schema & Migrations

- [x] `Member` model — member_id, first_name, last_name, date_of_birth, gender, language, phone, address_1, address_2, city, state, zip, email, timestamps
- [x] `Condition` model — member_id (FK), diagnosis, code, active (default: false), timestamps
- [x] `Medication` model — member_id (FK), medication, code, dosage, route, frequency, timestamps
- [x] `UploadedFile` model — file_name, file_type (enum: members/conditions/medications), status (enum: pending/processing/complete/partial/failed), total_rows, last_processed_row, error_message, uploaded_at, timestamps
- [x] Enable `pg_trgm` PostgreSQL extension
- [x] Add database indexes: Member.member_id (unique B-tree), Member.first_name and Member.last_name (GIN trigram for ILIKE search), Member [first_name, last_name, date_of_birth, gender] (composite), Condition.member_id, Medication.member_id
- [x] RSpec model specs for all associations and validations
- [x] Factories for all models

### 1.2 Validation Contracts (dry-validation)

- [x] `MemberRowContract` — all field format rules (8-char alphanumeric ID, phone xxx-xxx-xxxx, gender M/F/U, language value set, state 2-letter, zip 5-digit, email format, DOB valid date)
- [x] `ConditionRowContract` — member_id, diagnosis, ICD-10 code format, active boolean
- [x] `MedicationRowContract` — member_id, medication, NDC code format, dosage/route/frequency optional
- [x] RSpec specs for each contract (valid input, each invalid field, optional fields blank)

### 1.3 CSV Import Service

- [x] `CsvImportService` — orchestrator that takes file + file_type, returns result
  - [x] Validates file is CSV
  - [x] Validates headings match expected columns for file type
  - [x] Iterates rows through the appropriate validation contract
  - [x] **Invalid rows are skipped, valid rows continue to be processed** — a single bad row does not stop the upload
  - [x] Collects per-row errors (row number + field name + message) in the result object
  - [x] Persists valid rows to DB
  - [x] Returns a result object with: success/failure, rows_imported, rows_rejected, row_errors
- [x] **Row error handling (Phase 1 vs Phase 2):**
  - [x] Phase 1: errors returned in result object, displayed in flash/summary on the UI ("Imported 95 of 100 rows. 5 rows rejected." + list of row numbers and reasons). Not persisted to DB.
  - [x] Phase 2: errors persisted to `ImportError` model for permanent storage and display on Files tab.
- [x] **Conditions/Medications referential integrity:**
  - [x] CSV `Member ID` is resolved to internal `members.id` via `Member.find_by(member_id: value)`
  - [x] If member not found → row rejected with error "Member ID XYZ99999 does not exist"
  - [x] Members must be uploaded before Conditions/Medications
- [x] **Design for Phase 2:** accepts optional `start_row` parameter (defaults to 1), processes rows via yielded block (easy to add progress callbacks later)
- [x] Duplicate handling within the service:
  - [x] Overwrite by Member ID (upsert)
  - [x] Overwrite by First Name + Last Name + DOB + Gender (find_or_initialize)
  - [x] Conditions/Medications: replace all for a given member_id on re-import
- [x] `UploadedFile` record created with status + row metadata
- [x] RSpec specs for: successful import, heading validation, required field errors, partial import (mix of valid/invalid rows), duplicate overwrite (both strategies), conditions/medications replacement, referential integrity rejection

### 1.4 UI Layout & Navigation

- [x] Application layout with two tabs: "Files" and "Data"
- [x] Tab switching via Turbo Frames (no full page reload)
- [x] Root route points to Files tab
- [x] Basic styling with Tailwind CSS
- [x] Cucumber feature: visit app, see two tabs, click between them

### 1.5 Files Tab

- [x] File type selector (dropdown: Members, Conditions, Medications)
- [x] File upload form (file input + submit)
- [x] Controller action: receives file, calls `CsvImportService`, renders result
- [x] Success flash with rows imported count ("Imported 100 of 100 rows")
- [x] Partial success flash with summary ("Imported 95 of 100 rows. 5 rows rejected.") + inline list of rejected rows (row number, field, reason)
- [x] Error display: distinct messages for file-level errors (improper format, incorrect headings) — these block the entire upload
- [x] Row-level errors (missing required fields, invalid format, member not found) — skip row, continue, show summary
- [ ] Re-upload detection: if file name + type matches a previous upload, prompt user ("This file was uploaded before. Continue?"). If previous upload was partial, ask "Resume from row X or start over?" *(deferred to Phase 2)*
- [x] Paginated table of uploaded files (Pagy) — columns: File Name, File Type, Date Loaded, Status
- [x] Sortable columns (File Name, File Type, Date Loaded, Status) via Turbo Frames
- [x] Searchable columns (File Name, File Type, Date Loaded, Status) via Turbo Frames
- [x] RSpec request specs for upload controller actions
- [x] Cucumber features: upload valid file, upload invalid file (format/headings/required), files table pagination/sort/search

### 1.6 Data Tab

- [x] Paginated members table (Pagy) — columns: Member ID, First Name, Last Name, Date of Birth, Gender, Phone, Address, Date Loaded
- [x] Address column formatted as: `Address 1 Address 2, City, ST xxxxx`
- [x] Search filters for: Member ID, First Name, Last Name (text inputs above table, filter via Turbo Frames)
- [x] Member Detail modal (Turbo Frame + Stimulus):
  - [x] Three tabs inside modal: **Member Info**, **Conditions**, **Medications**
  - [x] Member Info tab: all member fields displayed
  - [x] Conditions tab: read-only table (Diagnosis, Code, Active), or "No conditions found"
  - [x] Medications tab: read-only table (Medication, Code, Dosage, Route, Frequency), or "No medications found"
  - [x] Tab switching within modal (Stimulus modal-tabs controller)
  - [x] Close button
- [x] RSpec request specs for data controller actions
- [x] Cucumber features: members table display, address formatting, search by Member ID/name, member detail modal with conditions and medications

### 1.7 Dummy Data Generator

- [x] `lib/tasks/generate_data.rake` — generates CSV files with realistic varied data
  - [x] Members: varied names, addresses across multiple states, DOBs, genders, phone numbers
  - [x] Conditions: realistic ICD-10 codes and diagnoses mapped to members
  - [x] Medications: realistic NDC codes, medications, dosages, routes, frequencies
- [x] Outputs to `tmp/sample_data/` directory
- [x] `make generate_data` wired up
- [x] Configurable record count (default: 100 members, ~200 conditions, ~300 medications)

### 1.8 Integration & Smoke Test

- [x] Full workflow test: generate data → upload all 3 files → verify Files tab → verify Data tab → open member detail
- [x] `make test` — all specs + features green
- [x] `make lint` — no offenses
- [x] Commit: "Phase 1: Core functionality — CSV upload, validation, Files tab, Data tab"

---

## Phase 2 — Improvements & Extra Credit

**Goal:** Background processing with progress/cancel/resume, remaining search filters, UI polish, and extra credit features.

### 2.1 Background Processing (Sidekiq)

- [x] Migration: remove `last_processed_row` from `uploaded_files`
- [x] `UploadedFile` model: add `redis_remaining_key`, `progress_percentage`, `finalize_status!`
- [x] `CsvDispatchJob` — reads CSV from disk, validates headers, sets Redis counter, clears conditions/medications, enqueues `CsvRowJob` per row, deletes file
- [x] `CsvRowJob` — validates single row via contract, persists or records error, DECR Redis counter, finalizes when last
- [x] `CsvRowPersistenceService` — extracted from RowPersister, standalone single-row persistence
- [x] `FilesController` — save file to disk, enqueue dispatch job, add `progress` JSON endpoint
- [x] Routes: add `get :progress` member route
- [x] Stimulus `file_progress_controller.js` — polls progress endpoint, updates progress bar
- [x] View updates: progress bar for processing files, remove inline `@row_errors` section

### 2.2 Progress Tracking (Polling)

- [x] Redis per-file counter (`csv_import:{id}:remaining`) with 24h TTL
- [x] Stimulus controller polls `/files/:id/progress` every 2 seconds
- [x] Progress bar in files table for processing/pending files
- [x] Auto-stops polling on terminal status

### 2.3 Cancel & Resume (Deferred)

> Not compatible with per-row job architecture. May be revisited in a future phase.

### 2.3.1 Architecture Refactoring (SOLID)

- [x] `CsvFileTypeConfig` — extract HEADING_MAP, CONTRACT_MAP, type validation from CsvImportService
- [x] `CsvHeaderValidator` — single CSV parse + header validation service (was duplicated 3x)
- [x] Consolidate persistence: delete `RowPersister` module, use `CsvRowPersistenceService` everywhere
- [x] `CsvRowResult` — value object replacing raw hashes for persistence results
- [x] `CsvImportProgress` — extract Redis counter logic from UploadedFile model
- [x] Unify status determination in `UploadedFile#finalize_status!`
- [x] Remove backward-compat aliases, final cleanup

### 2.4 Row-Level Error Log (Extra Credit)

- [x] `ImportError` model — uploaded_file_id, row_number, field_name, error_message
- [x] `CsvImportService` persists row errors to DB (already collects them in Phase 1)
- [x] UI: expandable error log per file on Files tab — shows row number, field, message

### 2.5 Additional Search Filters (Data Tab)

- [x] Filter by Gender (dropdown: M/F/U/All)
- [x] Filter by Date of Birth (date range picker)
- [x] Filter by Phone
- [x] Filter by State
- [x] Filter by Date Loaded (date range)
- [x] Combine multiple filters

### 2.6 Inline Editing (Extra Credit)

- [x] Member Detail modal fields become editable
- [x] Save button persists changes via PATCH request
- [x] Turbo Frame updates modal content after save
- [x] Validation errors displayed inline in the modal

### 2.7 Overwrite vs Append (Extra Credit)

- [x] Duplicate handling mode selector on upload form: "Overwrite" (default) / "Append"
- [x] Append mode skips duplicate detection, always creates new records
- [x] `duplicate_mode` parameter flows through controller → jobs → persistence service

### 2.8 Polish

- [x] Loading states / spinners for Turbo Frame navigation
- [x] Empty states for tables ("No files uploaded yet", "No members found")
- [x] Responsive layout tweaks
- [x] Flash message auto-dismiss
- [ ] GitHub Actions CI: `make test` + `make lint` on push
- [ ] Brakeman security scan in CI
