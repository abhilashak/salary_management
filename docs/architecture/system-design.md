# System Design & Architecture

## High-Level Architecture

```mermaid
graph TB
    User[HR Manager]
    Browser[Web Browser]
    Frontend[React Frontend<br/>TypeScript + Fluent UI]
    Backend[Rails API<br/>REST Endpoints]
    Database[(PostgreSQL<br/>10K Employees)]
    
    User -->|Interacts| Browser
    Browser -->|Renders| Frontend
    Frontend -->|HTTP/JSON| Backend
    Backend -->|SQL Queries| Database
```

## Component Architecture

### Frontend Components

```mermaid
graph TB
    App[App.tsx<br/>Main Application]
    
    EmployeeList[EmployeeList Component<br/>Display all employees]
    EmployeeForm[EmployeeForm Component<br/>Create/Edit employee]
    SalaryInsights[SalaryInsights Component<br/>Analytics dashboard]
    
    API[API Service<br/>api.ts]
    
    App --> EmployeeList
    App --> EmployeeForm
    App --> SalaryInsights
    
    EmployeeList --> API
    EmployeeForm --> API
    SalaryInsights --> API
    
    API -->|Fetch| Backend[Rails API Endpoints]
```

### Backend API Structure

```mermaid
graph TB
    Routes[config/routes.rb<br/>API Routing]
    
    EmployeesController[EmployeesController<br/>CRUD Operations]
    SalaryInsightsController[SalaryInsightsController<br/>Analytics Queries]
    
    EmployeeModel[Employee Model<br/>Validations & Logic]
    EmployeeBlueprint[EmployeeBlueprint<br/>JSON Serialization]
    
    DB[(PostgreSQL)]
    
    Routes --> EmployeesController
    Routes --> SalaryInsightsController
    
    EmployeesController --> EmployeeModel
    EmployeesController --> EmployeeBlueprint
    
    SalaryInsightsController --> EmployeeModel
    
    EmployeeModel --> DB
```

## Data Flow

### Employee CRUD Operations

```mermaid
sequenceDiagram
    participant User
    participant React
    participant API
    participant Rails
    participant DB
    
    User->>React: Click "Add Employee"
    React->>React: Show EmployeeForm
    User->>React: Fill form & submit
    React->>API: POST /api/v1/employees
    API->>Rails: Create employee
    Rails->>Rails: Validate data
    Rails->>DB: INSERT INTO employees
    DB-->>Rails: Record created
    Rails->>Rails: Serialize with Blueprinter
    Rails-->>API: JSON response (201)
    API-->>React: Employee data
    React->>React: Update UI, show success
    React-->>User: "Employee added successfully"
```

### Salary Insights Query

```mermaid
sequenceDiagram
    participant User
    participant React
    participant API
    participant Rails
    participant DB
    
    User->>React: View "Salary Insights"<br/>Select filters (Country, Job Title, Salary Range)
    React->>API: GET /api/v1/salary_insights<br/>?country=USA&min_salary=70000
    API->>Rails: Fetch insights with filters
    Rails->>DB: SELECT MIN, MAX, AVG, COUNT<br/>FROM employees<br/>WHERE country = 'USA'<br/>AND salary >= 70000
    DB-->>Rails: Aggregated results
    Rails-->>API: JSON response with stats
    API-->>React: Insights data
    React->>React: Render cards with stats<br/>(min, max, avg, median, count)
    React-->>User: Display filtered salary insights
```

## API Endpoints

### Design Philosophy
- **RESTful**: Standard HTTP methods and resource-oriented URLs
- **Filter-Based**: Flexible query parameters instead of multiple endpoints
- **HR-Focused**: Metrics and filters aligned with HR Manager needs

### Employee Management

| Method | Endpoint | Purpose | Request Body | Response |
|--------|----------|---------|--------------|----------|
| GET | `/api/v1/employees` | List all employees | - | Array of employees (paginated) |
| GET | `/api/v1/employees/:id` | Get single employee | - | Employee object |
| POST | `/api/v1/employees` | Create employee | Employee data | Created employee (201) |
| PATCH | `/api/v1/employees/:id` | Update employee | Updated fields | Updated employee (200) |
| DELETE | `/api/v1/employees/:id` | Delete employee | - | No content (204) |

### Salary Insights

| Method | Endpoint | Purpose | Query Params | Response |
|--------|----------|---------|--------------|----------|
| GET | `/api/v1/salary_insights` | Flexible salary analytics with filters | `country`, `job_title`, `department`, `min_salary`, `max_salary` (all optional) | Salary statistics with filtering |

**Filter Combinations**:
- `?country=USA` - Insights for all employees in USA
- `?job_title=Engineer` - Insights for all Engineers globally
- `?department=Engineering` - Insights for Engineering department
- `?country=USA&job_title=Engineer` - Insights for Engineers in USA
- `?country=USA&department=Engineering` - Insights for Engineering in USA
- `?department=Sales&min_salary=70000&max_salary=90000` - Insights for Sales dept in $70K-$90K band
- Mix any filters as needed for flexible analysis

**Response includes**:
- **Minimum salary** - Lowest compensation in filtered set
- **Maximum salary** - Highest compensation in filtered set
- **Average salary** - Mean compensation (useful for budgeting)
- **Median salary** - Middle value (not skewed by outliers like CEO salary)
- **Employee count** - Number of employees matching filters
- **Grouped breakdown** - By country, by job title, or both depending on filters

**HR Value**:
- **Compensation Planning**: Identify salary ranges for budgeting and offers
- **Equity Analysis**: Compare salaries across countries, roles, and departments
- **Promotion Planning**: Find employees in specific salary bands ($70K-$90K) ready for raises
- **Market Benchmarking**: Compare internal salaries by role and location
- **Budget Forecasting**: Calculate average costs by department/country
- **Department Analysis**: Compare compensation across Engineering, Sales, Marketing, etc.
- **Cross-Department Equity**: Ensure fair pay for similar roles across departments

## Database Schema

```mermaid
erDiagram
    EMPLOYEES {
        integer id PK "Primary key"
        string emp_id UK "Employee ID, UNIQUE"
        string email UK "Email, UNIQUE"
        string first_name "NOT NULL"
        string last_name "NOT NULL"
        string job_title "NOT NULL"
        string department "NOT NULL"
        string country "NOT NULL"
        decimal salary "NOT NULL, > 0"
        timestamp created_at
        timestamp updated_at
    }
```

**Rationale for Additional Fields**:
- **emp_id**: Company employee number (e.g., "EMP001234") - realistic identifier beyond database ID
- **email**: Unique email address - essential contact info, enables future upsert operations
- **department**: Organizational unit (Engineering, Sales, HR, etc.) - enables salary insights by department

### Indexes

```mermaid
graph LR
    Table[employees table]
    
    PK[PRIMARY KEY: id]
    UK1[UNIQUE INDEX: emp_id]
    UK2[UNIQUE INDEX: email]
    Idx1[INDEX: country]
    Idx2[INDEX: job_title]
    Idx3[INDEX: department]
    Idx4[COMPOSITE INDEX:<br/>country, job_title]
    Idx5[COMPOSITE INDEX:<br/>country, department]
    
    Table --> PK
    Table --> UK1
    Table --> UK2
    Table --> Idx1
    Table --> Idx2
    Table --> Idx3
    Table --> Idx4
    Table --> Idx5
    
    UK1 -.->|Fast lookup| Q1["WHERE emp_id = ?"]
    UK2 -.->|Fast lookup| Q2["WHERE email = ?"]
    Idx1 -.->|Speeds up| Q3["WHERE country = ?"]
    Idx2 -.->|Speeds up| Q4["WHERE job_title = ?"]
    Idx3 -.->|Speeds up| Q5["WHERE department = ?"]
    Idx4 -.->|Speeds up| Q6["GROUP BY country, job_title"]
    Idx5 -.->|Speeds up| Q7["GROUP BY country, department"]
```

**Index Strategy**:
- **Unique Indexes**: emp_id, email (enforce uniqueness, enable fast lookups)
- **Filter Indexes**: country, job_title, department (optimize WHERE clauses)
- **Composite Indexes**: (country, job_title), (country, department) (optimize GROUP BY queries for insights)

## Performance Considerations

### Query Optimization Strategy

```mermaid
flowchart TD
    Query[Salary Insights Query]
    
    Check1{Large Dataset?<br/>10K+ records}
    Check2{Needs Aggregation?}
    Check3{Has WHERE clause?}
    
    Strategy1[Use Database<br/>Aggregation<br/>SELECT MIN, MAX, AVG]
    Strategy2[Add Index on<br/>Filter Column]
    Strategy3[Composite Index for<br/>GROUP BY queries]
    
    Result[Fast Query<br/>< 100ms]
    
    Query --> Check1
    Check1 -->|Yes| Check2
    Check2 -->|Yes| Strategy1
    Check1 -->|Yes| Check3
    Check3 -->|Yes| Strategy2
    Strategy1 --> Strategy3
    Strategy2 --> Strategy3
    Strategy3 --> Result
```

### Seed Script Performance & Idempotency

**Requirement**: Engineers run seed script regularly, so it must be:
- **Fast**: Performance matters (target <5s for 10K records)
- **Idempotent**: Same result regardless of how many times run
- **Reliable**: Atomic transaction (no partial state)

```mermaid
flowchart LR
    Approach1[Naive Loop<br/>Employee.create<br/>~30s for 10K<br/>Not idempotent]
    Approach2[Bulk Insert<br/>Employee.insert_all<br/>~5s for 10K<br/>Not idempotent]
    Approach3[Delete All + Bulk Insert<br/>with Transaction<br/>~2-5s for 10K<br/>✅ Idempotent]
    
    Approach1 -->|Optimize| Approach2
    Approach2 -->|Make Idempotent| Approach3
    
    style Approach1 fill:#ffcccc
    style Approach2 fill:#ffffcc
    style Approach3 fill:#ccffcc
```

**Idempotency Strategy**:
```ruby
# db/seeds.rb - Idempotent approach
ActiveRecord::Base.transaction do
  Employee.delete_all    # Clear existing
  Employee.insert_all(employee_data)  # Bulk insert new
end
# Running multiple times produces same result
```

**Why Delete All + Insert All?**
- Simple and clear
- Fast (atomic transaction)
- Idempotent (same state every run)
- Appropriate for dev/test environments
- No duplicate data

**Production Alternative**: Use `upsert_all` with unique key (email) to preserve IDs

## Security Considerations

1. **API Authentication**: Currently open (acceptable for this app)
   - Production: Add JWT or session-based auth

2. **SQL Injection**: Protected by ActiveRecord parameterization

3. **Mass Assignment**: Protected by strong parameters in controllers

4. **CORS**: Configured to allow frontend origin

5. **Input Validation**: 
   - Backend: ActiveRecord validations
   - Frontend: TypeScript types + form validation

## Scalability Considerations

### Current Scale: 10,000 Employees

**Appropriate Solutions**:
- Single PostgreSQL instance
- Database indexes for query performance
- Pagination for API responses
- Efficient serialization with Blueprinter

### Future Scale: 100,000+ Employees

**Would Consider**:
- Database read replicas for analytics queries
- Caching layer (Redis) for frequently accessed insights
- Background jobs for heavy computations
- API rate limiting
- Database partitioning by country or year

### Future Scale: Millions of Employees

**Would Require**:
- Microservices architecture
- Event-driven updates
- CQRS (separate read/write databases)
- CDN for frontend assets

**Current Decision**: Build for 10K scale, document future scalability path

## Deployment Architecture (Future)

```mermaid
graph TB
    CDN[CDN<br/>Static Assets]
    LB[Load Balancer]
    
    App1[Rails API<br/>Instance 1]
    App2[Rails API<br/>Instance 2]
    
    DB[(PostgreSQL<br/>Primary)]
    DBRead[(PostgreSQL<br/>Read Replica)]
    
    User[Users] -->|HTTPS| CDN
    CDN -->|React App| User
    
    User -->|API Calls| LB
    LB --> App1
    LB --> App2
    
    App1 -->|Writes| DB
    App2 -->|Writes| DB
    
    App1 -->|Reads| DBRead
    App2 -->|Reads| DBRead
    
    DB -.->|Replication| DBRead
```

**Note**: For this application, local development setup is sufficient. Deployment can be:
- Video demo of local setup
- Cloud deployment if time permits

## Testing Strategy

```mermaid
graph TB
    Backend[Backend Testing<br/>Core Focus]
    Frontend[Frontend Testing<br/>Future Implementation]
    
    ModelSpec[Model Specs<br/>RSpec]
    RequestSpec[Request Specs<br/>API Integration]
    UnitTest[Unit Tests<br/>Minitest for utils]
    
    ComponentTest[Component Tests<br/>Testing Library<br/>Future]
    Integration[Integration Tests<br/>Future]
    
    Backend --> ModelSpec
    Backend --> RequestSpec
    Backend --> UnitTest
    
    Frontend -.->|Future| ComponentTest
    Frontend -.->|Future| Integration
    
    ModelSpec -.->|Tests| Validations[Validations<br/>Business Logic]
    RequestSpec -.->|Tests| API[API Endpoints<br/>Responses]
    ComponentTest -.->|Future Tests| UI[UI Components<br/>User Interactions]
    
    style Frontend fill:#f0f0f0,stroke:#999,stroke-dasharray: 5 5
    style ComponentTest fill:#f0f0f0,stroke:#999,stroke-dasharray: 5 5
    style Integration fill:#f0f0f0,stroke:#999,stroke-dasharray: 5 5
```

**Current Implementation Focus**:
- **Backend Tests**: RSpec (models, requests) + Minitest (utilities)
- **API Contract Tests**: Ensure frontend integration works
- **Business Logic Tests**: Validations, calculations, edge cases

**Future Implementation**:
- **Component Tests**: React Testing Library for UI components
- **Integration Tests**: E2E testing with Playwright/Cypress

**Rationale**: Focus on backend quality first (core business logic), add frontend tests when time permits

## Development Workflow

```mermaid
flowchart LR
    Dev[Developer]
    
    Code[Write Code]
    Test[Run Tests]
    Lint[Run Linters]
    Commit[Git Commit]
    Push[Git Push]
    CI[GitHub Actions<br/>CI Pipeline]
    
    Dev --> Code
    Code --> Test
    Test --> Lint
    Lint --> Commit
    Commit --> Push
    Push --> CI
    
    CI -->|Backend| RSpec[Run RSpec]
    CI -->|Backend| Rubocop[Run Rubocop]
    CI -->|Frontend| TSCheck[TypeScript Check]
    CI -->|Frontend| OxLint[Run Oxlint]
    CI -->|Frontend| Build[Test Build]
    
    RSpec -->|Pass| Success[✅ All Checks Passed]
    Rubocop -->|Pass| Success
    TSCheck -->|Pass| Success
    OxLint -->|Pass| Success
    Build -->|Pass| Success
```

## Key Design Principles

1. **Separation of Concerns**: 
   - Frontend handles presentation
   - Backend handles business logic
   - Database handles data persistence

2. **RESTful Design**: 
   - Standard HTTP methods and status codes
   - Resource-oriented endpoints
   - Predictable API structure

3. **Performance First**: 
   - Database indexes for common queries
   - Bulk operations for seed script
   - Efficient serialization

4. **Type Safety**: 
   - TypeScript on frontend
   - Strong parameters on backend
   - Database constraints

5. **Testability**: 
   - Unit tests for models
   - Integration tests for APIs
   - Component tests for UI (Future enhancement)

6. **Maintainability**: 
   - Clear file structure
   - Documented decisions
   - Conventional naming
