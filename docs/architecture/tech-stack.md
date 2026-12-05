# Technology Stack Rationale

## Backend

### Ruby on Rails 8.1+ (API Mode)
- **Why**: Assessment requirement, mature ecosystem, powerful ActiveRecord ORM for complex queries
- **Trade-off**: Heavier than micro-frameworks, but convention-over-configuration speeds development

### PostgreSQL
- **Why**: Advanced aggregation functions (MIN/MAX/AVG), superior indexing for 10K+ records, production-ready
- **vs SQLite**: PostgreSQL better demonstrates production skills and handles complex analytics queries
- **Trade-off**: Requires separate DB server (acceptable for realistic deployment)

### Blueprinter (JSON Serialization)
- **Why**: Fast, declarative syntax, lightweight, easy to create different views (list vs detail)
- **vs JBuilder**: Faster, more declarative
- **vs ActiveModel::Serializers**: Lighter weight, simpler setup

### Puma (Web Server)
- **Why**: Rails default, multi-threaded, zero config, production-ready

## Frontend

### React 19+
- **Why**: Assessment requirement, component-based architecture, industry standard
- **Value**: Demonstrates modern frontend skills with hooks and fast rendering

### TypeScript
- **Why**: Compile-time type safety, catches API contract mismatches, better IDE support
- **Value**: Professional standard, self-documenting code, reduces runtime errors

### Vite (Build Tool)
- **Why**: Fast HMR (milliseconds), optimized builds, modern tooling, no Webpack complexity
- **vs Create React App**: CRA deprecated, Vite 10x faster, smaller bundles

### Fluent UI React v9
- **Why**: Enterprise-ready components, WCAG accessibility built-in, TypeScript-first, comprehensive (DataGrid, Forms, Cards)
- **vs Material-UI**: Lighter bundle, more modern
- **vs Tailwind**: Less custom work, professional look out-of-box

### Fetch API (HTTP)
- **Why**: Built-in, zero dependencies, sufficient for simple CRUD
- **Future**: Can add Axios/React Query if need advanced features

## Development Tools

### Oxlint (Frontend Linting)
- **Why**: Rust-based, 50-100x faster than ESLint, zero config

### RSpec (Backend Testing)
- **Why**: Behavior-driven, readable specs, Rails integration (request/model specs)

## Architecture Flow

```
User (Browser)
    ↓
React + TypeScript + Fluent UI (Type-safe UI)
    ↓ Fetch API (JSON)
Rails 8 API + Blueprinter (Fast serialization)
    ↓ ActiveRecord
PostgreSQL (Indexed, optimized for 10K records)
```

## Key Design Principles

1. **Production-Ready**: Real-world technologies
2. **Performance**: Optimized for 10K records (indexes, bulk operations, fast serialization)
3. **Type Safety**: TypeScript + validations catch errors early
4. **Developer Experience**: Fast tooling (Vite, Oxlint), good documentation
5. **Professional Standards**: Industry best practices, enterprise-grade libraries

## What This Stack Demonstrates

- **Modern Rails**: API-only mode, Rails 8 features, RESTful design
- **Full-Stack Skills**: Backend, frontend, database design
- **Performance Awareness**: Database optimization, efficient queries, fast builds
- **Thoughtful Decisions**: Each technology chosen with clear rationale and trade-offs considered
