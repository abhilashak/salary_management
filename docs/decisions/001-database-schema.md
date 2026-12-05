# ADR 001: Database Schema Design

## Status
Accepted

## Context
Design database schema for 10,000 employees supporting CRUD operations, salary insights (min/max/avg by country, job title, department) and efficient seeding.

## Decision

### Employee Table Schema

```sql
CREATE TABLE employees (
  id            SERIAL PRIMARY KEY,
  emp_id        VARCHAR(50) UNIQUE NOT NULL,
  email         VARCHAR(255) UNIQUE NOT NULL,
  first_name    VARCHAR(255) NOT NULL,
  last_name     VARCHAR(255) NOT NULL,
  job_title     VARCHAR(255) NOT NULL,
  department    VARCHAR(100) NOT NULL,
  country       VARCHAR(100) NOT NULL,
  salary        DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE UNIQUE INDEX idx_employees_emp_id ON employees(emp_id);
CREATE UNIQUE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_employees_country ON employees(country);
CREATE INDEX idx_employees_job_title ON employees(job_title);
CREATE INDEX idx_employees_department ON employees(department);
CREATE INDEX idx_employees_country_job_title ON employees(country, job_title);
CREATE INDEX idx_employees_country_department ON employees(country, department);
```

## Key Design Decisions

### 1. Primary Key: Integer vs UUID
**Decision**: Integer (Serial)
- **Why**: Faster queries/joins, 4 bytes vs 16 bytes, easier debugging, sufficient for 10K records
- **Trade-off**: Enumerable IDs (acceptable for internal HR system)
- **When UUID Better**: Distributed systems, microservices, offline-first apps

### 2. Additional Fields: emp_id, email, department
**Decision**: Add these beyond basic requirements
- **emp_id**: Company employee number (e.g., "EMP001234") - realistic identifier beyond DB ID
- **email**: Unique contact info, enables upsert operations, standard in HR systems
- **department**: Engineering, Sales, HR, etc. - enables powerful salary insights by department
- **Value**: Shows understanding of real-world employee data, enables additional analytics

### 3. Name Storage: Split vs Full Name
**Decision**: Separate `first_name` and `last_name` fields
- **Why**: Seed script uses separate files, enables independent querying/sorting

### 4. Salary: Decimal(10, 2)
**Decision**: DECIMAL for precision (avoids floating-point errors), supports up to $99,999,999.99
- **Not Integer (cents)**: Simpler API/display, no conversion overhead

### 5. Country & Job Title & Department: String with Validation
**Decision**: VARCHAR with app-level validation (not enum)
- **Why**: Flexibility, indexed for performance

### 6. Indexes Strategy
**Unique Indexes**: emp_id, email (enforce uniqueness)
**Filter Indexes**: country, job_title, department (optimize WHERE clauses)
**Composite Indexes**: (country, job_title), (country, department) (optimize GROUP BY)
- **Performance**: Enables <100ms queries on 10K records

### 7. Validations: Database + Application
**Decision**: Both levels
- **Database**: CHECK constraints, NOT NULL (last-resort integrity)
- **Application**: ActiveRecord validations (user-friendly errors, pre-database check)
- **Why Both**: Defense in depth, better UX, catches edge cases

## Consequences

### Positive
- ✅ Fast queries (<100ms) via strategic indexing
- ✅ Data integrity via constraints + validations
- ✅ Realistic schema (emp_id, email, department like real HR systems)
- ✅ Scalable to 10K+ records with proper indexes

### Trade-offs
- ⚠️ 7 indexes increase storage slightly (acceptable for query performance)
- ⚠️ Indexes slow writes marginally (negligible for CRUD workload)

## Performance Targets

| Operation | Target | Key Optimization |
|-----------|--------|------------------|
| Get employee by ID | <10ms | Primary key |
| List employees (paginated) | <50ms | Limit + offset |
| Salary insights (filtered) | <100ms | Composite indexes |
| Seed 10K records | <5s | Bulk insert + transaction |

## Future Scaling (If Needed)
- **10K → 100K**: Read replicas for analytics, caching for insights
- **100K+**: Partitioning by country/year, archive old data
