# EasyHealth Technology Stack

## V1 — Core Stack

### Framework & Infrastructure

| Tool | Purpose |
|---|---|
| Ruby on Rails 7.1+ | Core web framework |
| PostgreSQL | Primary database |
| Redis | Sidekiq backend + ActionCable adapter + upload progress state |
| Docker + docker-compose | Dev/deploy environment (Rails + Postgres + Redis) |
| Git / GitHub | Source control |
| Make | Task runner (`make run`, `make test`, `make lint`, `make generate_data`, `make setup`) |

### Frontend

| Tool | Purpose |
|---|---|
| Hotwire (Turbo + Stimulus) | Tab switching, real-time progress bar, modals, search without full page reloads |
| ActionCable | WebSocket broadcast of upload progress from Sidekiq to browser |

### Background Processing

| Tool | Purpose |
|---|---|
| Sidekiq | Background job processing for CSV file uploads with progress/cancel/resume |

### Pagination

| Tool | Purpose |
|---|---|
| Pagy | Lightweight pagination for Files tab and Data tab |

### Data Validation & Contracts

| Layer | Tool | Purpose |
|---|---|---|
| CSV row validation | dry-validation + dry-types | Typed contracts with per-field error messages for CSV import rows |
| Model layer | ActiveRecord validations | DB-level safety net, last line of defense |

### Linting

| Tool | Purpose |
|---|---|
| rubocop | Core Ruby style linting |
| rubocop-rails | Rails-specific cops |
| rubocop-rspec | RSpec style consistency |
| rubocop-performance | Performance anti-pattern detection |

### Testing

| Tool | Purpose |
|---|---|
| RSpec | Unit, model, request, and service specs |
| Cucumber + Capybara + Selenium | BDD integration tests driven by `.feature` files |
| FactoryBot | Test data factories |

## V1 — Explicitly Deferred

| Tool | Reason |
|---|---|
| Devise / OmniAuth | No auth requirement in the assignment |
| Pundit | No authorization roles; meaningless without auth |
| ActiveAdmin | No admin panel needed; Files/Data tabs are the UI |
| Sorbet / RBS | Overkill for this project size; dry-validation covers the input boundary where type safety matters most |

## Future — Add When Needed

| Tool | When |
|---|---|
| Devise + OmniAuth | When user accounts / login are required |
| Pundit | When role-based access control is needed |
| Ransack | If simple ActiveRecord scopes aren't enough for search/filter |
| GitHub Actions | CI pipeline — run `make test` + `make lint` on push |
| Brakeman | Security scanning in CI |
| Sorbet or RBS | If codebase grows beyond ~100 files or team beyond 2-3 people |

## Key Architectural Decisions

### Upload Progress / Cancel / Resume

Sidekiq + ActionCable is the natural fit:
- Sidekiq job processes rows in batches, updating Redis with progress
- ActionCable broadcasts progress to the browser in real time
- Cancel = set a Redis flag the job checks between batches
- Resume = new job reads stored row offset and continues from that point

### Type Safety Strategy

Runtime contracts at the system boundary (CSV input) via dry-validation, not static type annotations on internal code. RSpec coverage + clear naming + small methods provide sufficient confidence for the internal codebase. Reassess if the project grows significantly.
