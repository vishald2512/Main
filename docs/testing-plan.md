# Testing & Validation Plan

## Overview
This document outlines the comprehensive testing strategy for the D365 data migration project, including test types, test cases, validation procedures, and acceptance criteria.

## Testing Strategy

### Testing Phases

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Unit Testing   │────>│ Integration     │────>│   UAT Testing   │────>│  Production     │
│  (Per Entity)   │     │    Testing      │     │ (Business Users)│     │  Validation     │
└─────────────────┘     └─────────────────┘     └─────────────────┘     └─────────────────┘
        │                       │                       │                       │
        v                       v                       v                       v
    Individual             Relationships           Business              Post Go-Live
    Entity Tests           & Workflows             Processes              Monitoring
```

### Test Environment Strategy

| Environment | Purpose | Data Volume | Duration |
|-------------|---------|-------------|----------|
| **DEV** | Initial development & unit testing | 10% of production | Weeks 3-7 |
| **UAT** | Integration & user acceptance testing | 100% of production | Weeks 8-12 |
| **PROD** | Final production migration | 100% actual data | Week 13 |

---

## Test Types

### 1. Unit Testing (Entity-Level)

#### Purpose
Validate individual entity migrations in isolation

#### Scope
- Each entity migrated separately
- Field-level data accuracy
- Data type validation
- Required field population

#### Test Cases per Entity

##### Account Entity Test Cases

| Test ID | Test Case | Expected Result | Priority |
|---------|-----------|-----------------|----------|
| ACC-001 | Verify all accounts migrated | Count matches source | Critical |
| ACC-002 | Validate account names | No null/empty names | Critical |
| ACC-003 | Check email format | Valid email syntax | High |
| ACC-004 | Verify phone formatting | Standard format applied | Medium |
| ACC-005 | Validate owner assignment | All have valid owners | Critical |
| ACC-006 | Check address completeness | Required fields populated | High |
| ACC-007 | Verify state/country codes | Valid lookup values | Medium |
| ACC-008 | Validate revenue amounts | Correct currency conversion | High |
| ACC-009 | Check duplicate accounts | No duplicates created | Critical |
| ACC-010 | Verify created/modified dates | Dates preserved | Low |

##### Contact Entity Test Cases

| Test ID | Test Case | Expected Result | Priority |
|---------|-----------|-----------------|----------|
| CON-001 | Verify all contacts migrated | Count matches source | Critical |
| CON-002 | Validate last name populated | No null last names | Critical |
| CON-003 | Check parent account link | Valid account reference | Critical |
| CON-004 | Verify email uniqueness | No duplicate emails | High |
| CON-005 | Validate phone formatting | Standard format applied | Medium |
| CON-006 | Check contact method | At least one method exists | Medium |
| CON-007 | Verify job title | Title populated if available | Low |
| CON-008 | Validate full name | Properly concatenated | Medium |
| CON-009 | Check preferred contact method | Valid option set value | Low |
| CON-010 | Verify birthdate format | Valid date or null | Low |

##### Product Entity Test Cases

| Test ID | Test Case | Expected Result | Priority |
|---------|-----------|-----------------|----------|
| PRD-001 | Verify all products migrated | Count matches source | Critical |
| PRD-002 | Validate product numbers | Unique, non-null | Critical |
| PRD-003 | Check price list assignment | Default price list assigned | Critical |
| PRD-004 | Verify unit of measure | Valid UOM reference | Critical |
| PRD-005 | Validate price > 0 | All prices positive | High |
| PRD-006 | Check product structure | Valid structure type | High |
| PRD-007 | Verify product status | Active/inactive correctly set | Medium |
| PRD-008 | Validate description | Description migrated | Low |
| PRD-009 | Check current cost | Cost value reasonable | Medium |
| PRD-010 | Verify quantity on hand | Quantity migrated | Low |

##### Opportunity Entity Test Cases

| Test ID | Test Case | Expected Result | Priority |
|---------|-----------|-----------------|----------|
| OPP-001 | Verify all opportunities migrated | Count matches source | Critical |
| OPP-002 | Validate opportunity names | Non-null names | Critical |
| OPP-003 | Check customer reference | Valid account link | Critical |
| OPP-004 | Verify estimated value | Amounts > 0 | High |
| OPP-005 | Validate close date | Future or past date | High |
| OPP-006 | Check sales stage | Valid stage code | Critical |
| OPP-007 | Verify opportunity status | Open/won/lost correct | Critical |
| OPP-008 | Validate probability | 0-100 range | Medium |
| OPP-009 | Check owner assignment | Valid user reference | Critical |
| OPP-010 | Verify opportunity products | Line items migrated | High |

##### Case Entity Test Cases

| Test ID | Test Case | Expected Result | Priority |
|---------|-----------|-----------------|----------|
| CSE-001 | Verify all cases migrated | Count matches filter | Critical |
| CSE-002 | Validate case titles | Non-null titles | Critical |
| CSE-003 | Check customer reference | Valid customer link | Critical |
| CSE-004 | Verify case number | Unique identifiers | High |
| CSE-005 | Validate priority | Valid priority code | Medium |
| CSE-006 | Check severity | Valid severity code | Medium |
| CSE-007 | Verify case status | Correct status | Critical |
| CSE-008 | Validate case type | Valid type code | Medium |
| CSE-009 | Check owner assignment | Valid user reference | Critical |
| CSE-010 | Verify resolution date | Resolved cases have date | Medium |

---

### 2. Integration Testing (Cross-Entity)

#### Purpose
Validate relationships between entities and data integrity across the system

#### Test Scenarios

##### Scenario 1: Account-Contact Relationship

| Test ID | Test Case | Validation Query | Expected Result |
|---------|-----------|------------------|-----------------|
| INT-001 | All contacts linked to accounts | SELECT COUNT(*) FROM contact WHERE parentcustomerid IS NULL | 0 records |
| INT-002 | Account contacts count | Compare contact count per account vs source | Counts match |
| INT-003 | Primary contact designation | Verify primary contacts preserved | Correct primary contact |
| INT-004 | Contact roles | Verify contact roles migrated | Roles assigned correctly |

##### Scenario 2: Opportunity-Product Relationship

| Test ID | Test Case | Validation Query | Expected Result |
|---------|-----------|------------------|-----------------|
| INT-005 | Opportunity products linked | SELECT COUNT(*) FROM opportunityproduct WHERE opportunityid IS NULL | 0 records |
| INT-006 | Product pricing | Verify product prices in opportunities | Correct prices |
| INT-007 | Opportunity totals | Calculate total vs estimated value | Totals match |
| INT-008 | Product quantities | Verify quantities migrated | Correct quantities |

##### Scenario 3: Case-Account-Contact Relationship

| Test ID | Test Case | Validation Query | Expected Result |
|---------|-----------|------------------|-----------------|
| INT-009 | Cases linked to customers | SELECT COUNT(*) FROM incident WHERE customerid IS NULL | 0 records |
| INT-010 | Contact cases | Verify cases for contacts | Correct customer type |
| INT-011 | Account cases | Verify account-level cases | Correct associations |
| INT-012 | Case activities | Verify activities linked to cases | Activities preserved |

##### Scenario 4: Parent-Child Hierarchies

| Test ID | Test Case | Validation Query | Expected Result |
|---------|-----------|------------------|-----------------|
| INT-013 | Account hierarchies | Verify parent account relationships | Hierarchy preserved |
| INT-014 | Circular references | Check for circular parent refs | No circular refs |
| INT-015 | Hierarchy depth | Verify max hierarchy levels | Within limits |
| INT-016 | Child account count | Compare child counts | Counts match |

##### Scenario 5: User Ownership

| Test ID | Test Case | Validation Query | Expected Result |
|---------|-----------|------------------|-----------------|
| INT-017 | All records have owners | SELECT COUNT(*) WHERE ownerid IS NULL | 0 records |
| INT-018 | Valid owner references | Verify all owners are active users | All valid |
| INT-019 | Owner distribution | Compare owner distribution vs source | Distribution similar |
| INT-020 | Team ownership | Verify team-owned records | Correct teams |

---

### 3. Data Validation Testing

#### Purpose
Ensure data accuracy, completeness, and consistency

#### Validation Queries

##### Data Completeness Validation

```sql
-- Account Completeness
SELECT 
    'Accounts' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS MissingName,
    SUM(CASE WHEN telephone1 IS NULL THEN 1 ELSE 0 END) AS MissingPhone,
    SUM(CASE WHEN emailaddress1 IS NULL THEN 1 ELSE 0 END) AS MissingEmail,
    SUM(CASE WHEN address1_city IS NULL THEN 1 ELSE 0 END) AS MissingCity
FROM account
WHERE statecode = 0

-- Contact Completeness
SELECT 
    'Contacts' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN lastname IS NULL THEN 1 ELSE 0 END) AS MissingLastName,
    SUM(CASE WHEN parentcustomerid IS NULL THEN 1 ELSE 0 END) AS MissingAccount,
    SUM(CASE WHEN emailaddress1 IS NULL AND telephone1 IS NULL THEN 1 ELSE 0 END) AS NoContactMethod
FROM contact
WHERE statecode = 0

-- Opportunity Completeness
SELECT 
    'Opportunities' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS MissingName,
    SUM(CASE WHEN customerid IS NULL THEN 1 ELSE 0 END) AS MissingCustomer,
    SUM(CASE WHEN estimatedclosedate IS NULL THEN 1 ELSE 0 END) AS MissingCloseDate,
    SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) AS MissingOwner
FROM opportunity
WHERE statecode = 0
```

##### Data Accuracy Validation

```sql
-- Count Reconciliation
SELECT 
    'Account' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A') AS SourceCount,
    (SELECT COUNT(*) FROM account WHERE statecode = 0) AS TargetCount,
    (SELECT COUNT(*) FROM account WHERE statecode = 0) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A') AS Variance

UNION ALL

SELECT 
    'Contact' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS WHERE STATUS = 'A') AS SourceCount,
    (SELECT COUNT(*) FROM contact WHERE statecode = 0) AS TargetCount,
    (SELECT COUNT(*) FROM contact WHERE statecode = 0) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS WHERE STATUS = 'A') AS Variance

-- Revenue Reconciliation
SELECT 
    'Revenue Total' AS Metric,
    (SELECT SUM(REVENUE) FROM SourceDB.dbo.CUSTOMERS) AS SourceTotal,
    (SELECT SUM(revenue) FROM account) AS TargetTotal,
    ABS((SELECT SUM(revenue) FROM account) - 
        (SELECT SUM(REVENUE) FROM SourceDB.dbo.CUSTOMERS)) AS Variance
```

##### Data Quality Validation

```sql
-- Email Validation
SELECT 
    accountid,
    name,
    emailaddress1
FROM account
WHERE emailaddress1 IS NOT NULL
  AND emailaddress1 NOT LIKE '%@%.%'

-- Phone Number Validation
SELECT 
    accountid,
    name,
    telephone1
FROM account
WHERE telephone1 IS NOT NULL
  AND LEN(telephone1) < 10

-- Duplicate Detection
SELECT 
    name,
    address1_city,
    COUNT(*) AS DuplicateCount
FROM account
GROUP BY name, address1_city
HAVING COUNT(*) > 1

-- Orphaned Records
SELECT 
    c.contactid,
    c.fullname,
    c.parentcustomerid
FROM contact c
LEFT JOIN account a ON c.parentcustomerid = a.accountid
WHERE c.parentcustomerid IS NOT NULL
  AND a.accountid IS NULL
```

---

### 4. User Acceptance Testing (UAT)

#### Purpose
Validate business processes and end-user scenarios

#### UAT Scenarios

##### Sales Process Testing

| Scenario ID | Scenario | Steps | Expected Outcome | Tester Role |
|-------------|----------|-------|------------------|-------------|
| UAT-S-001 | Create opportunity from account | 1. Open account<br>2. Create new opportunity<br>3. Add products<br>4. Save | Opportunity created successfully | Sales Rep |
| UAT-S-002 | Convert opportunity to quote | 1. Open opportunity<br>2. Create quote<br>3. Verify products copied<br>4. Activate quote | Quote created with all products | Sales Rep |
| UAT-S-003 | Create order from quote | 1. Open quote<br>2. Create order<br>3. Fulfill order<br>4. Create invoice | Order and invoice created | Sales Admin |
| UAT-S-004 | Sales dashboard validation | 1. Open sales dashboard<br>2. Verify metrics<br>3. Check drill-down | Dashboard shows correct data | Sales Manager |
| UAT-S-005 | Opportunity pipeline report | 1. Run pipeline report<br>2. Verify stages<br>3. Check totals | Report accurate | Sales Manager |

##### Customer Service Testing

| Scenario ID | Scenario | Steps | Expected Outcome | Tester Role |
|-------------|----------|-------|------------------|-------------|
| UAT-CS-001 | Create case from contact | 1. Open contact<br>2. Create case<br>3. Assign to queue<br>4. Save | Case created and queued | Service Rep |
| UAT-CS-002 | Resolve case | 1. Open case<br>2. Add resolution notes<br>3. Resolve case<br>4. Verify status | Case resolved correctly | Service Rep |
| UAT-CS-003 | Case escalation | 1. Open case<br>2. Escalate case<br>3. Verify routing | Case escalated to supervisor | Service Rep |
| UAT-CS-004 | Case history review | 1. Open account<br>2. View case history<br>3. Check details | All historical cases visible | Service Manager |
| UAT-CS-005 | Service metrics dashboard | 1. Open dashboard<br>2. Verify KPIs<br>3. Check trends | Dashboard accurate | Service Manager |

##### Marketing Testing

| Scenario ID | Scenario | Steps | Expected Outcome | Tester Role |
|-------------|----------|-------|------------------|-------------|
| UAT-M-001 | Create marketing list | 1. Create new list<br>2. Add members<br>3. Verify count | List created correctly | Marketing User |
| UAT-M-002 | Campaign execution | 1. Create campaign<br>2. Add activities<br>3. Track responses | Campaign tracking works | Marketing Manager |
| UAT-M-003 | Lead conversion | 1. Open lead<br>2. Qualify lead<br>3. Create opportunity<br>4. Verify data copy | Lead converted successfully | Sales Rep |

##### Financial Testing

| Scenario ID | Scenario | Steps | Expected Outcome | Tester Role |
|-------------|----------|-------|------------------|-------------|
| UAT-F-001 | Revenue report validation | 1. Run revenue report<br>2. Compare to GL<br>3. Verify totals | Revenue matches GL | Finance Analyst |
| UAT-F-002 | Invoice reconciliation | 1. Extract invoice data<br>2. Compare to source<br>3. Check totals | Invoices match source | Finance Manager |
| UAT-F-003 | Payment processing | 1. Record payment<br>2. Apply to invoice<br>3. Verify balance | Payment applied correctly | AR Specialist |

---

### 5. Performance Testing

#### Purpose
Validate system performance with production data volumes

#### Performance Test Cases

| Test ID | Test Case | Method | Success Criteria |
|---------|-----------|--------|------------------|
| PERF-001 | Account search response time | Search for account by name | <2 seconds |
| PERF-002 | Advanced find query | Complex query with multiple filters | <5 seconds |
| PERF-003 | Dashboard load time | Open sales dashboard | <3 seconds |
| PERF-004 | Report generation | Generate opportunity pipeline report | <10 seconds |
| PERF-005 | Form load time | Open account form with related data | <2 seconds |
| PERF-006 | Grid scrolling | Scroll through 10,000 records | Smooth, no lag |
| PERF-007 | Concurrent users | 100 concurrent users | No performance degradation |
| PERF-008 | Bulk operations | Update 1,000 records via workflow | <5 minutes |

#### Performance Monitoring Tools
- Application Insights
- D365 Health Check
- SQL Server Profiler
- Browser Developer Tools

---

## Validation Procedures

### Daily Validation (During Migration)

**Frequency**: Daily during Phases 2-4
**Owner**: QA Team
**Duration**: 2 hours

#### Checklist
- [ ] Run count reconciliation queries
- [ ] Check error logs for failures
- [ ] Validate new migrations from previous day
- [ ] Review data quality metrics
- [ ] Update validation dashboard
- [ ] Report issues to migration lead

### Weekly Validation (During UAT)

**Frequency**: Weekly during UAT
**Owner**: QA Lead + Business SMEs
**Duration**: 4 hours

#### Checklist
- [ ] Execute all UAT test scenarios
- [ ] Run comprehensive validation queries
- [ ] Performance testing
- [ ] Data quality assessment
- [ ] User feedback collection
- [ ] Issue prioritization
- [ ] Status report to steering committee

### Final Production Validation

**Timing**: Post-production migration (Sunday evening)
**Owner**: Full QA Team + SMEs
**Duration**: 4-6 hours

#### Critical Validation Steps

**Step 1: Count Reconciliation (30 min)**
```sql
-- Run all count reconciliation queries
-- Document any variances
-- Investigate discrepancies
```

**Step 2: Data Quality Checks (1 hour)**
```sql
-- Run all data quality validation queries
-- Check for orphaned records
-- Validate referential integrity
-- Verify required fields populated
```

**Step 3: Business Process Testing (2 hours)**
- Execute all critical UAT scenarios
- Test end-to-end business processes
- Verify reports and dashboards
- Check integrations

**Step 4: Performance Validation (1 hour)**
- Test system responsiveness
- Check dashboard load times
- Validate search performance
- Test concurrent user access

**Step 5: Go/No-Go Decision (1 hour)**
- Review all validation results
- Assess critical issues
- Determine go-live readiness
- Document decision

---

## Test Data Management

### Test Data Requirements

| Environment | Data Source | Volume | Refresh Frequency |
|-------------|-------------|--------|-------------------|
| DEV | Anonymized production sample | 10% | Weekly |
| UAT | Full production copy | 100% | Before each mock migration |
| PROD | Actual production data | 100% | One-time migration |

### Data Anonymization Rules

For non-production environments:
- Mask email addresses: `user.{id}@example.com`
- Mask phone numbers: `555-{random}-{random}`
- Mask SSN/sensitive data: `XXX-XX-####`
- Preserve data relationships
- Maintain data distributions

---

## Defect Management

### Defect Severity Definitions

**Critical (Sev 1)**
- Data loss or corruption
- System unavailable
- Security vulnerability
- **Resolution Target**: 4 hours

**High (Sev 2)**
- Major data inaccuracy
- Business process blocked
- Significant performance issue
- **Resolution Target**: 24 hours

**Medium (Sev 3)**
- Minor data discrepancy
- Workaround available
- Non-critical functionality issue
- **Resolution Target**: 1 week

**Low (Sev 4)**
- Cosmetic issue
- Enhancement request
- Documentation error
- **Resolution Target**: As scheduled

### Defect Workflow

```
┌───────────┐     ┌───────────┐     ┌───────────┐     ┌───────────┐     ┌───────────┐
│   New     │────>│  Assigned │────>│ In Progress│────>│  Resolved │────>│  Closed   │
└───────────┘     └───────────┘     └───────────┘     └───────────┘     └───────────┘
                                            │
                                            v
                                    ┌───────────┐
                                    │ Cannot    │
                                    │ Reproduce │
                                    └───────────┘
```

---

## Test Reporting

### Daily Test Report

**Distributed to**: Project team
**Frequency**: Daily during active testing

#### Contents
- Tests executed today
- Pass/fail summary
- New defects logged
- Critical issues
- Blockers
- Tomorrow's plan

### Weekly Test Summary

**Distributed to**: Steering committee
**Frequency**: Weekly

#### Contents
- Overall test progress
- Test coverage metrics
- Defect summary by severity
- Outstanding issues
- Risk assessment
- Schedule status

### UAT Sign-Off Report

**Distributed to**: Project sponsor, executives
**Timing**: End of UAT phase

#### Contents
- UAT completion status
- All test scenarios executed
- Pass rate metrics
- Outstanding defects
- Risk assessment
- Go-live recommendation

---

## Acceptance Criteria

### Data Migration Acceptance Criteria

**Must meet ALL criteria for go-live approval:**

- [ ] Data accuracy ≥ 99.9%
- [ ] All critical entities migrated (100%)
- [ ] Zero critical defects open
- [ ] High priority defects < 5
- [ ] All count reconciliations within 0.1%
- [ ] Revenue reconciliation within $10,000
- [ ] All UAT test scenarios passed
- [ ] Performance metrics met
- [ ] User acceptance sign-off received
- [ ] Rollback plan tested and ready
- [ ] Hypercare support team ready
- [ ] Communication plan executed

---

## Next Steps

1. Review and approve testing plan
2. Assign test resources
3. Set up test environments
4. Develop automated validation scripts
5. Create test data sets
6. Schedule UAT sessions with business users
7. Begin unit testing in DEV environment
