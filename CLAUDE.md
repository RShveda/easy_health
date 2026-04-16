# CLAUDE.md

## Project Overview

EasyHealth is a Rails 8 application for uploading and managing healthcare CSV data (Members, Conditions, Medications). See `docs/requirements.md` for full requirements and `docs/development_plan.md` for phased implementation plan.

## Development Commands

- `make setup` — build containers, create/migrate DB
- `make up` / `make down` — start/stop Docker stack
- `make spec` — run RSpec
- `make features` — run Cucumber
- `make test` — run both RSpec + Cucumber
- `make lint` — run RuboCop
- `make lint-fix` — run RuboCop with auto-correct
- `make logs` — follow Docker logs (last 1000 lines)
- `make sh` — shell into web container
- `bin/rails server` — run locally without Docker

## Testing Strategy

- **Write Cucumber BDD features at the start of each phase**, before any implementation. They serve as the acceptance criteria and definition of "done".
- As each step within the phase is implemented, more features turn green.
- RSpec unit/request specs are written alongside implementation (TDD at the unit level).
- Do not write features for future phases — designs may change.
- When implementation diverges from the original plan (new edge cases, changed behavior, dropped/added functionality), update the corresponding Cucumber scenarios, RSpec specs, and `docs/requirements.md` to reflect the actual design. Tests and docs must always match the current implementation.

### Test Assertion Conventions

- **Use exact values, not inequalities.** Write `eq(25)` not `be <= 25`. If the expected value is known, assert it exactly.
- **No conditional logic in tests.** Never use `if`/`unless`/ternary in test bodies. Each test must have a single deterministic path.
- **No `.or` matchers.** `expect(x).to eq('a').or eq('b')` is non-deterministic — pick the one correct answer.
- **Use exact counts in Capybara.** Write `have_css('.row', count: 3)` not `minimum: 1` when the count is known.
- **Freeze time for timestamp assertions.** Use `freeze_time` or `travel_to` instead of `be_within(5.seconds).of(Time.current)`.

## Tech Stack

- Ruby 4.0.2, Rails 8, PostgreSQL 17, Redis 7
- Hotwire (Turbo + Stimulus), Tailwind CSS
- Sidekiq (background jobs), Pagy (pagination)
- dry-validation + dry-types (CSV row validation)
- RSpec + FactoryBot, Cucumber + Capybara, RuboCop

## Database & Search Strategy

- **Member ID**: B-tree unique index — exact match lookups
- **Name fields** (first_name, last_name): GIN trigram indexes (`pg_trgm`) — supports `ILIKE '%term%'` partial matching efficiently at 1M+ rows
- Enable `pg_trgm` extension in the first migration
- Plain B-tree indexes for foreign keys (member_id on conditions/medications)
- No external search engines needed for current scale
- **Search logic must live in dedicated query objects** (e.g., `app/queries/member_search_query.rb`), not in controllers or models. This keeps a single swap point if we later move to Elasticsearch/Meilisearch for larger scale

## Workflow

- Commit after completing each plan sub-item (e.g., 1.2, 1.3, 1.4). Do not batch multiple sub-items into a single commit.
- After each commit, update `docs/development_plan.md` to mark completed items with `[x]`.

## Conventions

- Single quotes for Ruby strings
- Line length: 120 chars
- RuboCop config: `.rubocop.yml`
- Docker DB exposed on port 5423 (avoids conflict with local Postgres)
