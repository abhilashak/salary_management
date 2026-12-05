# AI Prompting Techniques Used

Documentation of effective prompting patterns used in this project's development.

## Core Prompting Strategy

### 1. Incremental Development Pattern
```
User: "Let's create one by one and I will review your changes 
       and ask for modifications if any, then we commit and move on"
```

**Why This Works:**
- Breaks large task into reviewable chunks
- Enables course correction before too much code written
- Builds trust through visible progress
- Creates meaningful commit history

### 2. Constraint-Driven Prompting
```
User: "Do not add more than 100 lines [to any doc]"
```

**Effect:**
- Forces AI to prioritize essential information
- Prevents over-engineering and documentation bloat
- Respects developer's time constraints
- Produces actionable, concise output

### 3. Approval Checkpoint Pattern
```
AI: [Proposes solution with explanation]
User: [Reviews and approves/modifies]
AI: [Implements approved approach]
User: "done" [Triggers commit and next step]
```

**Benefits:**
- User stays in control of architecture decisions
- AI doesn't make assumptions about preferences
- Each commit represents approved, reviewed code

## Effective Question Patterns

### Clarification Questions from User
```
"Does this aggregation logic belong to the controller itself? 
 Or may be we have any good place to add it? Let's discuss."
```
**AI Response Strategy:** Suggest refactoring with clear reasoning (service object pattern)

```
"Tell me the sample SQL query of this"
```
**AI Response Strategy:** Show actual SQL with inline comments explaining optimization

### Decision-Making Questions from User
```
"Keep API simpler and remove it [median calculation]"
"I think this is applicable everywhere. Move to ApplicationController [proper limit offset calculation]"
```
**Pattern:** User makes architectural decisions after seeing AI's implementation

## 🔧 Technical Prompting Patterns

### 1. Specific Technical Constraints
```
Initial Prompt Excerpt:
- Rails 8.1+ (API-only mode)
- PostgreSQL 18
- Blueprinter (not ActiveModel::Serializers)
- Fluent UI v9 (not Material-UI)
- 10,000 employee records
- Seed script performance matters
```

**Result:** AI selected exact stack without suggesting alternatives

### 2. Progressive Enhancement
```
User: "Add emp_id, email, department fields beyond requirements"
```
**Pattern:** Start with minimal requirements, enhance based on real needs

### 3. Error-Driven Development
```
User: "We have got a Brakeman security alert: Ruby 4.0.9 has critical RCE vulnerability. I have updated to 4.0.10 and updated CI. Let's document this in ADR."
```
**AI Response:** documentation

## 🚫 Anti-Patterns Avoided

### 1. Premature Optimization
```
AI initially suggested: Detailed seed performance analysis doc (171 lines)
User: "Why adding detailed doc? Don't complicate things"
Result: Document deleted, focus on working code
```

### 2. Over-Documentation
```
AI tendency: Create comprehensive ADRs for every decision
User constraint: "<100 lines per doc"
Result: Concise, valuable documentation only
```

### 3. Assumption Making
```
Wrong: AI assumes UUID is better for IDs
Right: AI presents options, user chooses Integer ID for simplicity and for the current app requirements.
```

## 📋 Prompting Template Examples

### Request Pattern: "Quick Fix"
```
User: "Do small modifications:
       1. Email overlaps with Job Title
       2. Delete button shows under edit and congested"

AI Response:
- Minimal changes only
```

### Request Pattern: "Explain Implementation"
```
User: "Tell me the sample SQL query of this"

AI Response:
SELECT country, 
       COUNT(*) as employee_count,
       MIN(salary) as min_salary
FROM employees
GROUP BY country  -- Composite index on (country, salary) used here
```

### Request Pattern: "Split and Organize"
```
User: "@frontend/src/services/api.ts think we can create 2 api files for separation"

AI Response:
- types.ts (interfaces)
- employees.ts (employee API)
- salary-insights.ts (insights API)
- index.ts (barrel export)
```

## Commit Message Generation Pattern

**AI Generated (following conventional commits):**
```
feat: add pagination to employee list

- Implement page state with 25 records per page
- Add Previous/Next navigation buttons
- Track hasMore state to disable Next when no more records
- Reload current page after delete operation
- Display current page number and record count
```

**Pattern:** Subject line (imperative) + bulleted implementation details

## ⚡ Fast Iteration Techniques

### 1. Parallel Tool Calls
AI reads multiple files simultaneously when user says "check this"

### 2. Anticipatory Implementation
```
User: "Add pagination"
AI: Implements frontend + ensures backend already supports it
```

### 3. Context Preservation
AI maintains awareness of:
- Current commit number
- Previous decisions made
- User's time constraints
- Documentation line limits

## Meta-Lessons

**What Worked:**
1. User driving architecture decisions
2. Tight feedback loops (implement → review → commit)
3. Hard constraints forcing simplicity
4. AI explaining trade-offs, not making choices

**What Didn't Work Initially:**
1. AI creating too much documentation
2. AI making assumptions about preferences
3. AI over-engineering solutions

**Key Insight:**  
The most effective AI collaboration treats the AI as an **informed implementer** who explains options clearly but lets the developer make final calls on architecture, scope and priorities.
