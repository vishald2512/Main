# Data Migration Validation Checklist

## Pre-Migration Validation

### Environment Readiness
- [ ] DEV environment provisioned and accessible
- [ ] UAT environment provisioned and accessible
- [ ] PROD environment provisioned and accessible
- [ ] All environments have required security roles configured
- [ ] Network connectivity tested (source to target)
- [ ] VPN access configured for remote team members
- [ ] Migration tools installed and tested
- [ ] Azure Data Factory / SSIS configured
- [ ] Staging database created and accessible

### Source System Validation
- [ ] Source system backup completed
- [ ] Source system backup verified and tested
- [ ] Source database read access confirmed
- [ ] Data extraction queries tested
- [ ] Source system data profiling completed
- [ ] Record counts documented by entity
- [ ] Data quality assessment completed
- [ ] Source system freeze procedure tested

### D365 Configuration
- [ ] Business units created
- [ ] Users migrated/created
- [ ] Security roles assigned
- [ ] Teams created
- [ ] Currencies configured
- [ ] Exchange rates loaded
- [ ] Price lists created
- [ ] Units of measure configured
- [ ] Territories defined
- [ ] Custom picklist values configured

### Data Mapping Validation
- [ ] All entity mappings documented and approved
- [ ] All field mappings documented and approved
- [ ] Transformation rules documented and approved
- [ ] Lookup mappings defined
- [ ] Default values defined
- [ ] Required field mappings complete
- [ ] Data type compatibility verified
- [ ] String length limits verified

### Migration Scripts/Packages
- [ ] ETL packages developed
- [ ] Transformation logic implemented
- [ ] Error handling implemented
- [ ] Logging configured
- [ ] Batch processing configured
- [ ] Scripts tested in DEV
- [ ] Performance tested with production volumes
- [ ] Rollback scripts prepared and tested

---

## Entity-Specific Validation

### Account Migration Validation

#### Pre-Load Validation
- [ ] Source account count: __________
- [ ] Expected target count: __________
- [ ] Duplicate accounts identified and merged: __________
- [ ] Invalid email addresses cleaned: __________
- [ ] Phone numbers standardized
- [ ] Address data validated
- [ ] Owner mappings verified

#### Post-Load Validation
- [ ] Target account count: __________
- [ ] Count variance acceptable: Yes / No
- [ ] Sample record comparison (50 records): __________% match
- [ ] All required fields populated: Yes / No
- [ ] Owner references valid: Yes / No
- [ ] No duplicate accounts created: Yes / No
- [ ] Address data integrity verified: Yes / No
- [ ] Revenue totals reconciled: Source $__________ | Target $__________

**Validation Query Results:**
```sql
-- Record count
SELECT COUNT(*) FROM account: __________

-- Missing required fields
SELECT COUNT(*) FROM account WHERE name IS NULL: __________

-- Invalid owner references
SELECT COUNT(*) FROM account WHERE ownerid IS NULL: __________

-- Duplicates
SELECT COUNT(*) FROM (duplicate query): __________
```

**Issues Identified:**
1. 
2. 
3. 

**Sign-off**: _____________ Date: _______

---

### Contact Migration Validation

#### Pre-Load Validation
- [ ] Source contact count: __________
- [ ] Expected target count: __________
- [ ] Duplicate contacts identified: __________
- [ ] Parent account references validated
- [ ] Email addresses validated
- [ ] Phone numbers standardized

#### Post-Load Validation
- [ ] Target contact count: __________
- [ ] Count variance acceptable: Yes / No
- [ ] All contacts linked to accounts: Yes / No
- [ ] Sample record comparison (50 records): __________% match
- [ ] Email uniqueness verified: Yes / No
- [ ] Contact methods present (email or phone): Yes / No

**Validation Query Results:**
```sql
-- Record count
SELECT COUNT(*) FROM contact: __________

-- Missing last name
SELECT COUNT(*) FROM contact WHERE lastname IS NULL: __________

-- Orphaned contacts (no parent account)
SELECT COUNT(*) FROM contact WHERE parentcustomerid IS NULL: __________

-- No contact method
SELECT COUNT(*) FROM contact 
WHERE emailaddress1 IS NULL AND telephone1 IS NULL: __________
```

**Issues Identified:**
1. 
2. 
3. 

**Sign-off**: _____________ Date: _______

---

### Product Migration Validation

#### Pre-Load Validation
- [ ] Source product count: __________
- [ ] Expected target count: __________
- [ ] Price list assigned: Yes / No
- [ ] Units of measure configured: Yes / No
- [ ] Product categories defined: Yes / No

#### Post-Load Validation
- [ ] Target product count: __________
- [ ] Count variance acceptable: Yes / No
- [ ] All products have price list: Yes / No
- [ ] All products have UOM: Yes / No
- [ ] Product numbers unique: Yes / No
- [ ] Prices > 0: Yes / No
- [ ] Sample pricing verification (20 products): __________% match

**Validation Query Results:**
```sql
-- Record count
SELECT COUNT(*) FROM product: __________

-- Missing price list
SELECT COUNT(*) FROM product WHERE pricelevelid IS NULL: __________

-- Missing UOM
SELECT COUNT(*) FROM product WHERE defaultuomid IS NULL: __________

-- Invalid prices
SELECT COUNT(*) FROM product WHERE price <= 0: __________
```

**Issues Identified:**
1. 
2. 
3. 

**Sign-off**: _____________ Date: _______

---

### Opportunity Migration Validation

#### Pre-Load Validation
- [ ] Source opportunity count: __________
- [ ] Expected target count: __________
- [ ] Customer references validated
- [ ] Product references validated
- [ ] Sales stages mapped
- [ ] Status values mapped

#### Post-Load Validation
- [ ] Target opportunity count: __________
- [ ] Count variance acceptable: Yes / No
- [ ] All opportunities linked to customers: Yes / No
- [ ] Opportunity products migrated: Yes / No
- [ ] Revenue totals reconciled: Source $__________ | Target $__________
- [ ] Sales stages correct: Yes / No
- [ ] Owner assignments valid: Yes / No

**Validation Query Results:**
```sql
-- Record count
SELECT COUNT(*) FROM opportunity: __________

-- Missing customer
SELECT COUNT(*) FROM opportunity WHERE customerid IS NULL: __________

-- Missing owner
SELECT COUNT(*) FROM opportunity WHERE ownerid IS NULL: __________

-- Revenue reconciliation
SELECT SUM(estimatedvalue) FROM opportunity: $__________
```

**Issues Identified:**
1. 
2. 
3. 

**Sign-off**: _____________ Date: _______

---

### Case Migration Validation

#### Pre-Load Validation
- [ ] Source case count (filtered): __________
- [ ] Expected target count: __________
- [ ] Customer references validated
- [ ] Priority/severity mapped
- [ ] Case types mapped
- [ ] Status values mapped

#### Post-Load Validation
- [ ] Target case count: __________
- [ ] Count variance acceptable: Yes / No
- [ ] All cases linked to customers: Yes / No
- [ ] Case numbers preserved: Yes / No
- [ ] Priority/severity correct: Yes / No
- [ ] Status values correct: Yes / No
- [ ] Case history preserved: Yes / No

**Validation Query Results:**
```sql
-- Record count
SELECT COUNT(*) FROM incident: __________

-- Missing customer
SELECT COUNT(*) FROM incident WHERE customerid IS NULL: __________

-- Missing title
SELECT COUNT(*) FROM incident WHERE title IS NULL: __________

-- Invalid priority
SELECT COUNT(*) FROM incident WHERE prioritycode IS NULL: __________
```

**Issues Identified:**
1. 
2. 
3. 

**Sign-off**: _____________ Date: _______

---

## Integration Testing Validation

### Account-Contact Relationships
- [ ] All contacts linked to valid accounts
- [ ] Contact counts per account match source
- [ ] Primary contacts designated correctly
- [ ] Contact roles migrated

**Validation Results:**
```sql
-- Orphaned contacts
SELECT COUNT(*) FROM contact c
LEFT JOIN account a ON c.parentcustomerid = a.accountid
WHERE c.parentcustomerid IS NOT NULL AND a.accountid IS NULL: __________
```

**Sign-off**: _____________ Date: _______

---

### Opportunity-Product Relationships
- [ ] Opportunity products linked to opportunities
- [ ] Product references valid
- [ ] Quantities correct
- [ ] Prices correct
- [ ] Totals match estimated values

**Validation Results:**
```sql
-- Orphaned opportunity products
SELECT COUNT(*) FROM opportunityproduct
WHERE opportunityid NOT IN (SELECT opportunityid FROM opportunity): __________

-- Product reference validation
SELECT COUNT(*) FROM opportunityproduct op
LEFT JOIN product p ON op.productid = p.productid
WHERE op.productid IS NOT NULL AND p.productid IS NULL: __________
```

**Sign-off**: _____________ Date: _______

---

### Parent-Child Hierarchies
- [ ] Account hierarchies preserved
- [ ] No circular references
- [ ] Hierarchy depth within limits
- [ ] Child account counts match

**Validation Results:**
```sql
-- Circular reference check
-- (should return 0)
WITH AccountHierarchy AS (...)
SELECT COUNT(*) FROM AccountHierarchy WHERE CircularRef = 1: __________

-- Max hierarchy depth
SELECT MAX(HierarchyLevel) FROM AccountHierarchy: __________
```

**Sign-off**: _____________ Date: _______

---

## Data Quality Validation

### Completeness Check
- [ ] All required fields populated across all entities
- [ ] Critical fields (email, phone) have acceptable population rate
- [ ] Address data completeness acceptable
- [ ] Financial data complete

**Results:**
| Entity | Total Records | Missing Critical Data | Percentage Complete |
|--------|---------------|----------------------|---------------------|
| Account | | | % |
| Contact | | | % |
| Product | | | % |
| Opportunity | | | % |
| Case | | | % |

**Sign-off**: _____________ Date: _______

---

### Accuracy Check
- [ ] Sample records match source (99%+ accuracy)
- [ ] Financial totals reconciled (within threshold)
- [ ] Date fields correct
- [ ] Lookup relationships correct
- [ ] Option set values correct

**Sample Validation (50 random records per entity):**
| Entity | Records Checked | Matches | Accuracy % |
|--------|----------------|---------|------------|
| Account | 50 | | % |
| Contact | 50 | | % |
| Product | 50 | | % |
| Opportunity | 50 | | % |

**Sign-off**: _____________ Date: _______

---

### Duplicate Check
- [ ] No duplicate accounts (by name + city)
- [ ] No duplicate contacts (by email)
- [ ] No duplicate products (by product number)
- [ ] No duplicate opportunities (by source ID)

**Results:**
```sql
-- Duplicate accounts
SELECT COUNT(*) FROM (duplicate account query): __________

-- Duplicate contacts
SELECT COUNT(*) FROM (duplicate contact query): __________

-- Duplicate products
SELECT COUNT(*) FROM (duplicate product query): __________
```

**Sign-off**: _____________ Date: _______

---

### Data Format Validation
- [ ] Email addresses in valid format
- [ ] Phone numbers in standard format
- [ ] Dates in correct format/timezone
- [ ] Monetary values in correct currency
- [ ] URLs in valid format

**Results:**
```sql
-- Invalid emails
SELECT COUNT(*) FROM account 
WHERE emailaddress1 NOT LIKE '%@%.%': __________

-- Invalid phone formats
SELECT COUNT(*) FROM account 
WHERE telephone1 IS NOT NULL 
  AND LEN(REPLACE(telephone1, '-', '')) < 10: __________
```

**Sign-off**: _____________ Date: _______

---

## Performance Validation

### System Performance
- [ ] Form load time < 2 seconds (tested with 10 forms)
- [ ] Search response time < 2 seconds (tested with 10 searches)
- [ ] Report generation < 10 seconds (tested with 5 reports)
- [ ] Dashboard load time < 3 seconds (tested with 5 dashboards)
- [ ] API response time < 500ms (tested with 20 calls)

**Test Results:**
| Test | Attempts | Avg Time | Max Time | Pass/Fail |
|------|----------|----------|----------|-----------|
| Account form load | 10 | s | s | |
| Search accounts | 10 | s | s | |
| Opportunity pipeline report | 5 | s | s | |
| Sales dashboard | 5 | s | s | |

**Sign-off**: _____________ Date: _______

---

### Concurrent User Testing
- [ ] 50 concurrent users - no degradation
- [ ] 100 concurrent users - acceptable performance
- [ ] Peak load tested (expected max users)

**Test Results:**
| Concurrent Users | Response Time | Errors | Pass/Fail |
|------------------|---------------|--------|-----------|
| 10 | s | | |
| 50 | s | | |
| 100 | s | | |

**Sign-off**: _____________ Date: _______

---

## User Acceptance Testing

### Sales Process Testing
- [ ] Create opportunity from account - Pass/Fail
- [ ] Add products to opportunity - Pass/Fail
- [ ] Convert opportunity to quote - Pass/Fail
- [ ] Create order from quote - Pass/Fail
- [ ] Generate invoice - Pass/Fail
- [ ] Sales dashboard accurate - Pass/Fail
- [ ] Sales reports accurate - Pass/Fail

**Tester**: _____________ **Date**: _______

---

### Service Process Testing
- [ ] Create case from contact - Pass/Fail
- [ ] Assign case to queue - Pass/Fail
- [ ] Update case status - Pass/Fail
- [ ] Resolve case - Pass/Fail
- [ ] Case history accessible - Pass/Fail
- [ ] Service dashboard accurate - Pass/Fail
- [ ] Service reports accurate - Pass/Fail

**Tester**: _____________ **Date**: _______

---

### Marketing Process Testing
- [ ] Create marketing list - Pass/Fail
- [ ] Add members to list - Pass/Fail
- [ ] Create campaign - Pass/Fail
- [ ] Track campaign responses - Pass/Fail
- [ ] Convert lead to opportunity - Pass/Fail
- [ ] Marketing reports accurate - Pass/Fail

**Tester**: _____________ **Date**: _______

---

## Final Go-Live Checklist

### Critical Criteria (ALL must be YES)
- [ ] Data accuracy ≥ 99.9%
- [ ] Zero critical defects
- [ ] All UAT test scenarios passed
- [ ] Count reconciliation within 0.1%
- [ ] Revenue reconciliation within threshold
- [ ] Performance metrics met
- [ ] Security testing passed
- [ ] Backup and rollback plan tested
- [ ] Support team ready
- [ ] User communication sent
- [ ] Training materials available

### Final Approvals
- [ ] Data Migration Lead: _____________ Date: _______
- [ ] QA Lead: _____________ Date: _______
- [ ] Business Sponsor: _____________ Date: _______
- [ ] IT Director: _____________ Date: _______
- [ ] Project Sponsor: _____________ Date: _______

### Go/No-Go Decision
**Decision**: GO / NO-GO  
**Date/Time**: _______________________  
**Signed**: _______________________

---

## Post-Migration Validation (within 24 hours of go-live)

### Immediate Validation
- [ ] All users can log in
- [ ] Core business processes functional
- [ ] No critical errors in logs
- [ ] Integrations working
- [ ] Email sync working
- [ ] Reports accessible
- [ ] Dashboards loading

### Day 1 Validation
- [ ] Re-run all validation queries
- [ ] Verify new records being created
- [ ] Check system performance
- [ ] Monitor error logs
- [ ] Review support tickets
- [ ] User feedback collection

**Validated by**: _____________ **Date**: _______

---

## Notes and Issues

**Issue Log:**

| Issue # | Description | Severity | Status | Resolution |
|---------|-------------|----------|--------|------------|
| | | | | |
| | | | | |
| | | | | |

**Additional Notes:**
________________________________________________________________________________________________
________________________________________________________________________________________________
________________________________________________________________________________________________
________________________________________________________________________________________________
