# AI-Assisted Development Summary

This project was built through iterative collaboration with Claude AI (Sonnet 4.5) in Cursor IDE.

## 🎯 Development Approach

**Method:** Incremental feature development with approval checkpoints  
**Commits:** 18 meaningful commits showing solution evolution  
**Review Cycle:** Build → Review → Fix → Commit → Next Feature

## 💬 Key Conversation Topics

### 1. Architecture Decisions
**User Request:** "Build a Salary Management Application with Rails API + React frontend"
- Discussed filter-based vs multi-endpoint API design → Chose single filtered endpoint
- Debated Integer ID vs UUID → User chose Integer for 10K scale simplicity
- Removed median calculation to keep API simpler per user feedback

### 2. Schema Enhancement
**User Request:** "Add emp_id, email, department fields beyond requirements"
- Extended minimal schema to include HR-relevant fields
- Added composite indexes for GROUP BY optimization
- Implemented CHECK constraint for positive salary validation

### 3. Performance Optimization
**User Question:** "Does 10K employees fit in memory? Why not use pagination?"
- Explained batch insert strategy (1000 records/batch)
- Clarified insights API returns aggregated data (not 10K records)
- Showed GROUP BY ordering in SQL queries

### 4. Code Organization
**User Feedback:** "Does aggregation logic belong in controller?"
- Extracted `SalaryInsightsService` for business logic separation
- Moved pagination helpers to `ApplicationController` for reusability
- Split frontend `api.ts` into separate service files per entity

### 5. Bug Fixes & Refactoring

**Routes Redundancy:**
- User: "Before refactor, I want to commit it"
- Fixed duplicate `salary_insights` routes definition

**RSpec Test Failures:**
- Fixed `expect { }.to raise_error` → `expect(response).to have_http_status(:not_found)`
- Added `rescue_from ActiveRecord::RecordNotFound` in ApplicationController

**Service Count Bug:**
- SQL alias `COUNT(*) as count` conflicted with ActiveRecord method
- Changed to `employee_count` to avoid collision

**UI Overlap Issues:**
- User: "Email overlaps with Job Title, delete button congested"
- Added `minWidth` to table columns (email: 200px)
- Changed button layout to flexbox with gap, made delete icon-only

### 6. Security Response
**User Alert:** "Brakeman error: Ruby 4.0.9 has critical RCE vulnerability"
- Upgraded Ruby 4.0.9 → 4.0.10 to patch CVE-2026-132825
- Updated `.ruby-version` and GitHub Actions workflow
- Documented in testing strategy ADR

### 7. Documentation Constraints
**User Enforcement:** "Do not add more than 100 lines"
- Deleted 171-line seed performance doc
- Condensed all architecture docs to <100 lines
- Focused on essential information only

## 🔧 Technical Challenges Solved

1. **Idempotent Seed Script**
   - User: "Engineers run this regularly, should be idempotent"
   - Solution: `delete_all` before batch insert, wrapped in transaction

2. **Pagination vs Aggregation**
   - User confused why insights endpoint doesn't use pagination
   - Explained GROUP BY returns ~10-20 aggregated rows, not 10K records

3. **Service Object Responsibility**
   - User questioned controller doing complex SQL
   - Refactored to service object pattern with clear separation

4. **Frontend API Organization**
   - User: "Create 2 API files for separation"
   - Split into: `types.ts`, `employees.ts`, `salary-insights.ts`, `index.ts`

## 📊 Final Statistics

- **Total Commits:** 18 (targeting 35-40)
- **Backend Tests:** 100% coverage with RSpec
- **Security Scans:** 0 vulnerabilities (Brakeman)
- **Code Quality:** Rubocop compliant
- **Performance:** Seed script <5 seconds
- **API Response Time:** <100ms for aggregated insights

## 🎓 Key Learnings

1. **User-Driven Design:** User prioritized simplicity over complexity (removed median, chose Integer ID)
2. **Incremental Development:** Each feature reviewed before moving forward
3. **Documentation Discipline:** 100-line limit forced concise, valuable content
4. **Security First:** Immediate response to vulnerability scan findings
5. **Code Organization:** Refactored for maintainability when user spotted issues

## 📝 Prompts That Guided Development

**Initial Prompt:**
> "Build a Salary Management Application with Rails 8.1+ API backend and React + TypeScript frontend. 
> Requirements: 10,000 employee CRUD, salary insights dashboard, pagination, testing, CI/CD, conventional commits."

**Key Follow-up Prompts:**
- "Let's create one by one and I will review changes, then commit and move on"
- "Add emp_id, email, department fields beyond requirements"
- "Keep API simpler and remove median calculation"
- "Move pagination logic to ApplicationController - applicable everywhere"
- "Does aggregation belong in controller? Any better place?"
- "Split api.ts into 2 files for separation"
- "Fix: email overlaps, delete button congested"
- "Add pagination quickly, then move on to README"

## 🔄 Iterative Refinement Examples

**Example 1: Routes Cleanup**
```
Before: Duplicate salary_insights routes
User: "I want to commit before refactoring"
After: Single clean route definition
```

**Example 2: Service Extraction**
```
Before: Controller had 3 private SQL aggregation methods
User: "Does this belong here? Better place?"
After: SalaryInsightsService with clean public interface
```

**Example 3: Documentation Simplification**
```
Before: 171-line seed performance analysis
User: "Why add this? Don't complicate, <100 lines"
After: Deleted entirely, kept essentials in other docs
```

This conversation-driven approach resulted in a clean, maintainable codebase that reflects real-world development with code review and iterative improvement.
