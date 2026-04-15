# EasyHealth

A Rails 8 application for uploading and managing healthcare CSV data (Members, Conditions, Medications).

## Setup

```bash
make setup    # Build containers, create/migrate DB
make up       # Start Docker stack
make down     # Stop Docker stack
```

## Development Commands

```bash
make console  # Rails console inside container
make sh       # Shell into web container
make logs     # Follow Docker logs
make db-reset # Drop, create, migrate, seed
```

## Testing

```bash
make test     # Run RSpec + Cucumber
make spec     # Run RSpec only
make features # Run Cucumber only
make lint     # Run RuboCop
make lint-fix # Run RuboCop with auto-correct
```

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
