# ADR 002: Testing Strategy

## Status
Accepted

## Context
Comprehensive test coverage for backend API and business logic. Frontend testing deferred due to time constraints.

## Decision

### Backend Testing: RSpec (Primary)
**Test Types**: Model specs, request specs, service specs
**Why**: Readable BDD syntax, rich matchers, Rails integration, industry standard

### Backend Testing: Minitest (Secondary)
**Use Cases**: Utility classes in `lib/`, pure Ruby helpers
**Why**: Rails default, lightweight, shows testing versatility

### Frontend Testing: Future Implementation
**Decision**: Skip initially, manual testing during development
**Future**: React Testing Library, Vitest, Playwright/Cypress

## Test Coverage Goals

### Must Test (Priority 1)
- Employee model validations (presence, uniqueness, format)
- Salary insights calculations (min, max, avg, median)
- API endpoints (CRUD + insights filters)
- Edge cases (empty datasets, invalid filters, boundary values)

### Should Test (Priority 2)
- Serializers (Blueprinter JSON output)
- Error handling (404, 422, 500)
- Pagination logic

## Testing Principles

1. **Fast**: Use DB transactions, avoid unnecessary hits, run in seconds
2. **Isolated**: No shared state, factories for test data
3. **Readable**: Descriptive names, clear arrange-act-assert
4. **Maintainable**: DRY with shared examples, minimal test logic

## Example Structure

```ruby
# Model spec
RSpec.describe Employee, type: :model do
  it { should validate_presence_of(:email) }
  it { should validate_uniqueness_of(:email) }
end

# Request spec
RSpec.describe 'Employees API', type: :request do
  describe 'GET /api/v1/employees' do
    it 'returns employees list' do
      create_list(:employee, 3)
      get '/api/v1/employees'
      expect(response).to have_http_status(:ok)
    end
  end
end
```

## CI Integration
GitHub Actions runs on every push:
- RSpec suite
- Rubocop (style)
- Brakeman (security)

### Security Scanning with Brakeman
Brakeman caught a critical vulnerability during development: **Ruby 4.0.9 CVE-2026-132825** (remote code execution). Upgraded to Ruby 4.0.10 to address the security issue. This demonstrates the value of automated security scanning in the CI pipeline catching vulnerabilities before production deployment.

## Consequences

### Positive
- Confidence in correctness, catches regressions, documents behavior

### Trade-offs
- ⚠️ Setup time (accepted for quality)
- ⏭️ Frontend tests deferred (manual testing for now)

## Success Metrics
- **Coverage**: 80%+ on critical paths
- **Speed**: Full suite < 30 seconds
- **CI**: Green build every commit
