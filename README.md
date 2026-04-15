# EasyHealth

A Rails 8 application for uploading and managing healthcare CSV data (Members, Conditions, Medications).

## Prerequisites

- Docker and Docker Compose

No other dependencies needed — Ruby, PostgreSQL, Redis all run inside containers.

## Quick Start

```bash
git clone <repo-url> && cd easy_health
make setup    # Build containers, create + migrate dev and test DBs
make up       # Start Docker stack
```

App will be available at **http://localhost:3000**

## Commands

| Command | Description |
|---------|-------------|
| `make setup` | Build containers, create/migrate dev + test DBs |
| `make up` | Start Docker stack |
| `make down` | Stop Docker stack |
| `make test` | Run RSpec + Cucumber |
| `make spec` | Run RSpec only |
| `make features` | Run Cucumber only |
| `make lint` | Run RuboCop |
| `make lint-fix` | RuboCop with auto-correct |
| `make console` | Rails console inside container |
| `make sh` | Shell into web container |
| `make logs` | Follow Docker logs |
| `make db-reset` | Drop, create, migrate DB |
| `make db-clean` | Delete all records (keep schema) |
| `make generate_data` | Generate sample CSV files |

## Generate Sample Data

Generate CSV files with realistic healthcare data for development/testing:

```bash
make generate_data
```

This creates three files in `tmp/sample_data/`:

- `members.csv` — 100 members with varied names, addresses across 10 US states, DOBs, genders, phones, emails
- `conditions.csv` — ~200 conditions with real ICD-10 codes and diagnoses
- `medications.csv` — ~300 medications with real NDC codes, dosages, routes, frequencies

Customize record counts via environment variables:

```bash
MEMBER_COUNT=500 CONDITIONS_PER_MEMBER=3 MEDICATIONS_PER_MEMBER=4 make generate_data
```

## Architecture

- **Ruby 4.0.2, Rails 8** with PostgreSQL 17 and Redis 7
- **Hotwire** (Turbo Frames + Stimulus) for SPA-like navigation
- **Tailwind CSS** for styling
- **Pagy** for pagination
- **dry-validation** for CSV row validation
- **Sidekiq** for background jobs (Phase 2)
- **RSpec + Cucumber** for testing

## Extensibility

The architecture is designed so that common changes require touching only a few isolated files:

- **New file types** (e.g., Providers, Claims) — add an entry to the `HEADING_MAP`/`CONTRACT_MAP` registries in `CsvImportService`, create a validation contract, and add a `persist_*` method in `RowPersister`. The controller, UI, and error handling work generically against the file type string.
- **Column changes for existing types** — update three places: the heading map (CSV column → attribute), the dry-validation contract (field rules), and the model/migration. CSV validation rules live in standalone contract objects, separate from ActiveRecord, so either can evolve independently.
- **New file formats** (Excel, JSON, etc.) — the parsing layer can be extracted into format-specific readers that produce a common row iterator. Everything downstream — contract validation, persistence, error collection, and `ImportError` storage — operates on attribute hashes, not CSV objects, and would work unchanged.
- **Search/filter changes** — query objects (`MemberSearchQuery`, `UploadedFileQuery`) encapsulate all filtering logic in a single class, making it straightforward to swap implementations (e.g., PostgreSQL to Elasticsearch) without touching controllers or views.
