# Salary Management Application

Full-stack employee salary management system with CRUD operations and HR insights dashboard.

## 🎯 Features

- **Employee Management**: Create, Read, Update, Delete 10,000 employee records
- **Salary Insights**: Real-time analytics by country, department, and job title
- **Pagination**: Browse employees 25 records per page
- **Filtering**: Filter insights by salary range, country, department, job title
- **Responsive UI**: Built with Fluent UI v9 components

## 🛠 Tech Stack

**Backend:** Rails 8.1+ (API-only), PostgreSQL 18, Blueprinter, RSpec  
**Frontend:** React 19+, TypeScript, Vite, Fluent UI v9  
**CI/CD:** GitHub Actions (RSpec, Rubocop, Brakeman, Oxlint)

## 📦 Setup

### Prerequisites
- Ruby 4.0.10+
- Node.js 24+
- PostgreSQL 18+

### Backend Setup

```bash
cd backend

# Install dependencies
bundle install

# Setup database
rails db:create db:migrate

# Seed 10,000 employees (~5 seconds)
rails db:seed

# Run tests (100% coverage)
bundle exec rspec

# Start server (port 3000)
rails server
```

### Frontend Setup

```bash
cd frontend

# Install dependencies
npm install

# Start dev server (port 5173)
npm run dev

# Type check
npm run type-check

# Lint
npm run lint

# Build for production
npm run build
```

## 🚀 Usage

1. Start backend: `cd backend && rails server`
2. Start frontend: `cd frontend && npm run dev`
3. Visit: `http://localhost:5173`

**Employee List** tab: Browse, add, edit, delete employees  
**Salary Insights** tab: View salary analytics by country/department/job title

## 🔌 API Endpoints

### Employees
- `GET /api/v1/employees?limit=25&offset=0` - List employees (paginated)
- `GET /api/v1/employees/:id` - Get single employee
- `POST /api/v1/employees` - Create employee
- `PUT /api/v1/employees/:id` - Update employee
- `DELETE /api/v1/employees/:id` - Delete employee

### Salary Insights
- `GET /api/v1/salary_insights?country=&department=&job_title=&min_salary=&max_salary=`

Returns: `{ statistics: {...}, by_country: [...], by_department: [...], by_job_title: [...] }`

## 📊 Database Schema

**employees** table:
- `emp_id` (string, unique, indexed)
- `email` (string, unique, indexed, format validated)
- `first_name`, `last_name` (string, required)
- `job_title` (string, indexed)
- `department` (string, indexed)
- `country` (string, indexed)
- `salary` (decimal 10,2, positive, CHECK constraint)

**Composite indexes** for GROUP BY queries: `[country, salary]`, `[job_title, salary]`

## 🧪 Testing

**Backend:** RSpec request specs + model specs (100% coverage)  
**Security:** Brakeman static analysis (0 vulnerabilities)  
**Code Quality:** Rubocop (Rails style guide)  
**Frontend:** TypeScript strict mode + Oxlint

Run all checks: `cd backend && bundle exec rspec && bundle exec rubocop && bundle exec brakeman`

## 📁 Project Structure

```
├── backend/          # Rails 8.1 API
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   ├── models/
│   │   ├── services/  # SalaryInsightsService
│   │   └── blueprints/  # JSON serialization
│   └── spec/         # RSpec tests
├── frontend/         # React + TypeScript
│   └── src/
│       ├── components/  # EmployeeList, EmployeeForm, SalaryInsights
│       └── services/    # API client
└── docs/
    ├── architecture/   # Tech stack, system design
    └── decisions/      # ADRs
```

## 📝 Development Notes

- **Seed Performance**: Uses batch inserts (1000 records/batch) for <5s runtime
- **Idempotency**: `rails db:seed` can be run multiple times safely
- **Pagination**: Backend default 25 records, max 100 per request
- **Insights Performance**: Composite indexes optimize GROUP BY aggregations
