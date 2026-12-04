# Data Migration Test Cases Template

## Document Control

| Item | Details |
|------|---------|
| **Document Title** | Data Migration Test Cases |
| **Project** | [Project Name] |
| **Version** | 1.0 |
| **Last Updated** | [Date] |
| **Owner** | [QA Lead Name] |
| **Status** | Draft / In Review / Approved |

---

## Test Strategy Overview

### Testing Levels
1. **Unit Testing**: Individual component testing
2. **Integration Testing**: End-to-end process testing
3. **Performance Testing**: Volume and timing validation
4. **User Acceptance Testing**: Business validation

### Test Environment
- **Environment Name**: [Test/UAT/Pre-Prod]
- **Source System**: [Details]
- **Target System**: [Details]
- **Test Data Volume**: [Percentage of production]

### Success Criteria
- All critical test cases pass (100%)
- High priority test cases pass (>99%)
- Medium priority test cases pass (>95%)
- All blocking defects resolved
- Performance benchmarks met

---

## Unit Test Cases

### UT-001: Extract Component - Customer Data
**Priority**: Critical  
**Component**: Extract Module  
**Objective**: Verify customer data extraction is complete and accurate

**Pre-conditions**:
- Source database accessible
- Extract script deployed
- Output directory exists with write permissions

**Test Steps**:
1. Execute customer extract script
2. Verify extract completion status
3. Check extract log for errors
4. Count records in output file
5. Verify file format (CSV/JSON/etc.)
6. Validate sample records

**Test Data**:
- Source: legacy.customer table
- Expected row count: 1,000,000
- Sample customer IDs: C12345, C67890, C11111

**Expected Results**:
- Extract completes successfully (exit code 0)
- Output file created: customer_extract_YYYYMMDD.csv
- Record count matches source: 1,000,000 rows
- No ERROR entries in log file
- File format valid (headers match specification)
- Sample records present in output

**Validation Queries**:
```sql
-- Source count
SELECT COUNT(*) FROM legacy.customer;

-- Check for nulls in key fields
SELECT COUNT(*) FROM legacy.customer 
WHERE cust_id IS NULL OR first_name IS NULL;
```

**Pass/Fail Criteria**:
- [ ] Pass: All expected results met
- [ ] Fail: Any expected result not met

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### UT-002: Transform Component - Email Normalization
**Priority**: High  
**Component**: Transform Module  
**Objective**: Verify email addresses are correctly normalized to lowercase

**Pre-conditions**:
- Extract file available
- Transform script deployed
- Test data includes mixed case emails

**Test Steps**:
1. Create test extract file with mixed case emails
2. Execute transform script
3. Review transformed output
4. Verify all emails are lowercase
5. Verify valid email format maintained

**Test Data**:
```
Input emails:
- John@EXAMPLE.COM
- JANE.DOE@test.com
- Bob.Smith@COMPANY.org

Expected output:
- john@example.com
- jane.doe@test.com
- bob.smith@company.org
```

**Expected Results**:
- All emails converted to lowercase
- Email format remains valid
- No data loss in conversion
- Special characters preserved

**Validation Logic**:
```python
# Pseudocode
for email in transformed_emails:
    assert email == email.lower()
    assert email matches email_regex
```

**Pass/Fail Criteria**:
- [ ] Pass: All emails lowercase and valid
- [ ] Fail: Any email not lowercase or invalid format

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### UT-003: Load Component - Customer Data
**Priority**: Critical  
**Component**: Load Module  
**Objective**: Verify customer data loads successfully into target database

**Pre-conditions**:
- Transform complete
- Target database accessible
- Target table exists and empty
- Load script deployed

**Test Steps**:
1. Clear target customers table
2. Execute load script
3. Verify load completion
4. Check load log for errors
5. Count records in target table
6. Verify sample records

**Test Data**:
- Input: transformed_customer_YYYYMMDD.csv
- Expected load count: 1,000,000 rows

**Expected Results**:
- Load completes successfully
- Record count matches input: 1,000,000
- No ERROR entries in log
- Primary key constraints enforced
- Foreign key relationships valid
- All required fields populated

**Validation Queries**:
```sql
-- Target count
SELECT COUNT(*) FROM new.customers;

-- Check for constraint violations
SELECT COUNT(*) FROM new.customers WHERE customer_id IS NULL;

-- Verify unique constraints
SELECT customer_id, COUNT(*) 
FROM new.customers 
GROUP BY customer_id 
HAVING COUNT(*) > 1;
```

**Pass/Fail Criteria**:
- [ ] Pass: All records loaded, no violations
- [ ] Fail: Missing records or constraint violations

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

## Integration Test Cases

### IT-001: End-to-End Customer Migration
**Priority**: Critical  
**Test Type**: Integration  
**Objective**: Verify complete customer migration process from source to target

**Pre-conditions**:
- All components deployed
- Source and target systems accessible
- Test environment reset

**Test Steps**:
1. Execute complete migration pipeline
2. Monitor progress through dashboard
3. Wait for completion
4. Review logs for all phases
5. Execute validation suite
6. Compare source and target data

**Test Data**:
- Full customer dataset: 1,000,000 records
- Test environment data

**Expected Results**:
- Pipeline completes without errors
- All phases (Extract, Transform, Load) succeed
- Record counts match source
- Data quality validations pass
- Referential integrity maintained
- Completion time within SLA

**Validation Queries**:
```sql
-- Record count comparison
SELECT 
  (SELECT COUNT(*) FROM legacy.customer) as source_count,
  (SELECT COUNT(*) FROM new.customers) as target_count,
  (SELECT COUNT(*) FROM legacy.customer) - 
  (SELECT COUNT(*) FROM new.customers) as difference;

-- Sample data comparison
SELECT 
  s.cust_id as source_id,
  t.customer_id as target_id,
  s.first_name as source_fname,
  t.first_name as target_fname,
  s.email as source_email,
  t.email_address as target_email
FROM legacy.customer s
JOIN new.customers t ON MD5(s.cust_id) = t.customer_id::text
LIMIT 100;
```

**Pass/Fail Criteria**:
- [ ] Pass: All validations pass, counts match
- [ ] Fail: Any validation fails or counts don't match

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### IT-002: Order Migration with Customer Lookup
**Priority**: Critical  
**Test Type**: Integration  
**Objective**: Verify order migration correctly looks up migrated customer IDs

**Pre-conditions**:
- Customer migration completed
- Orders extract ready
- Customer lookup table available

**Test Steps**:
1. Verify customer data loaded
2. Execute order migration
3. Verify customer ID lookups succeed
4. Check for orphaned orders
5. Validate foreign key relationships
6. Verify order totals calculated correctly

**Test Data**:
- Orders: 5,000,000 records
- Known customer IDs with orders
- Sample orphaned order (should fail gracefully)

**Expected Results**:
- All valid orders migrated
- Customer IDs correctly mapped
- No orphaned orders (or logged appropriately)
- Foreign key constraints satisfied
- Order calculations correct

**Validation Queries**:
```sql
-- Check for orphaned orders
SELECT COUNT(*) FROM new.orders o
LEFT JOIN new.customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Verify order totals
SELECT order_id, 
       total_amount,
       subtotal_amount + tax_amount + shipping_amount as calculated_total,
       ABS(total_amount - (subtotal_amount + tax_amount + shipping_amount)) as difference
FROM new.orders
WHERE ABS(total_amount - (subtotal_amount + tax_amount + shipping_amount)) > 0.01;
```

**Pass/Fail Criteria**:
- [ ] Pass: Zero orphaned orders, calculations correct
- [ ] Fail: Orphaned orders exist or calculations wrong

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### IT-003: Referential Integrity Validation
**Priority**: Critical  
**Test Type**: Integration  
**Objective**: Verify all foreign key relationships are valid post-migration

**Pre-conditions**:
- All tables migrated
- Foreign key constraints defined

**Test Steps**:
1. Execute referential integrity validation script
2. Check each foreign key relationship
3. Identify any orphaned records
4. Verify cascade relationships
5. Test constraint enforcement

**Test Data**:
- Complete migrated dataset
- All tables with foreign keys

**Expected Results**:
- Zero orphaned records
- All foreign key constraints valid
- Cascade relationships work correctly
- Insert/update/delete operations respect constraints

**Validation Queries**:
```sql
-- Check all foreign key relationships
-- Orders -> Customers
SELECT COUNT(*) as orphaned_orders
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order Items -> Orders
SELECT COUNT(*) as orphaned_items
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order Items -> Products
SELECT COUNT(*) as orphaned_product_refs
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;
```

**Pass/Fail Criteria**:
- [ ] Pass: All counts are zero
- [ ] Fail: Any count > 0

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

## Performance Test Cases

### PT-001: Full Volume Migration Timing
**Priority**: Critical  
**Test Type**: Performance  
**Objective**: Verify full production volume can be migrated within maintenance window

**Pre-conditions**:
- Production volume data loaded in test
- All systems at production capacity
- Monitoring tools active

**Test Steps**:
1. Record start time
2. Execute full migration
3. Monitor resource utilization
4. Record completion time
5. Analyze performance metrics
6. Identify bottlenecks

**Test Data**:
- Customers: 1,000,000 records
- Orders: 5,000,000 records
- Order Items: 20,000,000 records
- Products: 50,000 records

**Expected Results**:
- Total migration time < 8 hours
- Extract phase < 2 hours
- Transform phase < 3 hours
- Load phase < 3 hours
- CPU utilization < 80%
- Memory utilization < 85%
- Disk I/O not saturated

**Performance Metrics**:
```
Phase          | Target Time | Target Rate
Extract        | 2 hours     | 100K rec/min
Transform      | 3 hours     | 50K rec/min
Load           | 3 hours     | 75K rec/min
Total          | 8 hours     | N/A
```

**Pass/Fail Criteria**:
- [ ] Pass: Migration completes in < 8 hours
- [ ] Fail: Migration exceeds 8 hours

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### PT-002: Concurrent Load Performance
**Priority**: High  
**Test Type**: Performance  
**Objective**: Verify multiple tables can be loaded in parallel without degradation

**Pre-conditions**:
- Transform complete for all tables
- Target database tuned
- Multiple load threads available

**Test Steps**:
1. Configure parallel load (4 threads)
2. Start load for 4 different tables
3. Monitor resource utilization
4. Monitor load rates
5. Verify no deadlocks or contention
6. Compare to sequential load timing

**Test Data**:
- 4 large tables loaded simultaneously
- Each table > 1M records

**Expected Results**:
- Parallel load completes faster than sequential
- No deadlocks occur
- Each thread maintains target load rate
- Resource utilization acceptable
- No data corruption

**Performance Metrics**:
```
Parallel load time: < 3 hours
Sequential load time: ~5 hours
Expected speedup: 40-50%
```

**Pass/Fail Criteria**:
- [ ] Pass: Parallel load faster, no issues
- [ ] Fail: Parallel load slower or issues occur

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

## User Acceptance Test Cases

### UAT-001: Customer Data Accuracy
**Priority**: Critical  
**Test Type**: UAT  
**Objective**: Business users verify customer data is accurate and complete

**Pre-conditions**:
- Migration completed in UAT environment
- Business users have access
- Sample data list provided

**Test Steps**:
1. Business users log into target system
2. Search for known customers by various criteria
3. Verify customer details (name, email, phone, address)
4. Check customer history is intact
5. Verify customer classifications correct
6. Test customer search functionality

**Test Data**:
- 50 known customer records
- Mix of customer types
- Various status codes

**Expected Results**:
- All test customers found in system
- Customer details match source
- Customer history complete
- Classifications correct
- Search functionality works

**Business Validation Checklist**:
- [ ] Customer names correct
- [ ] Email addresses valid
- [ ] Phone numbers formatted correctly
- [ ] Addresses complete
- [ ] Customer types accurate
- [ ] Account status correct
- [ ] Historical data present

**Pass/Fail Criteria**:
- [ ] Pass: All business validations pass
- [ ] Fail: Any business validation fails

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Business User Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### UAT-002: Order History Validation
**Priority**: Critical  
**Test Type**: UAT  
**Objective**: Verify order history is complete and accurate for business processes

**Pre-conditions**:
- Migration completed in UAT
- Known orders identified
- Business users trained

**Test Steps**:
1. Look up customer order history
2. Verify order dates and details
3. Check order line items
4. Verify order totals
5. Check order status progression
6. Test order reporting

**Test Data**:
- 100 orders across various date ranges
- Mix of order statuses
- Various order sizes

**Expected Results**:
- All test orders found
- Order details accurate
- Line items complete
- Order totals correct
- Status history preserved
- Reports accurate

**Business Validation Checklist**:
- [ ] Order dates correct
- [ ] Product details accurate
- [ ] Quantities correct
- [ ] Pricing accurate
- [ ] Totals calculate correctly
- [ ] Tax calculations correct
- [ ] Shipping info complete
- [ ] Status appropriate

**Pass/Fail Criteria**:
- [ ] Pass: All business validations pass
- [ ] Fail: Any critical validation fails

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Business User Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

### UAT-003: Business Reports Validation
**Priority**: High  
**Test Type**: UAT  
**Objective**: Verify business reports produce expected results with migrated data

**Pre-conditions**:
- Migration completed
- Reports deployed in target system
- Baseline reports from source system

**Test Steps**:
1. Run standard business reports
2. Compare to baseline reports from source
3. Verify report calculations
4. Check report performance
5. Validate report formatting

**Test Data**:
- Standard report suite (10-15 reports)
- Baseline reports from source system
- Date range: Last 12 months

**Expected Results**:
- Report results match baseline (within tolerance)
- Calculations accurate
- Performance acceptable
- Formatting correct
- All data fields populated

**Business Reports to Validate**:
1. Customer Summary Report
2. Sales by Region Report
3. Top Products Report
4. Revenue by Month Report
5. Customer Lifetime Value Report
6. Order Status Dashboard
7. Inventory Report
8. [Add more as needed]

**Pass/Fail Criteria**:
- [ ] Pass: All reports match baseline within 0.1%
- [ ] Fail: Any report differs by > 0.1%

**Actual Results**: [To be filled during execution]  
**Status**: Not Started / Pass / Fail  
**Executed By**: [Business User Name]  
**Execution Date**: [Date]  
**Defects**: [Defect IDs if any]

---

## Regression Test Cases

### RT-001: Re-run After Bug Fix
**Priority**: Variable  
**Test Type**: Regression  
**Objective**: Verify bug fixes don't introduce new issues

**Pre-conditions**:
- Defect fixed in code
- Test environment updated
- Original test case available

**Test Steps**:
1. Re-run original failing test case
2. Execute related test cases
3. Run smoke test suite
4. Verify fix doesn't break other functionality

**Expected Results**:
- Original issue resolved
- No new issues introduced
- All related tests pass

**Pass/Fail Criteria**:
- [ ] Pass: Fix verified, no new issues
- [ ] Fail: Issue persists or new issues found

---

## Test Execution Summary

### Test Status Dashboard

| Test Category | Total | Not Started | In Progress | Pass | Fail | Blocked |
|---------------|-------|-------------|-------------|------|------|---------|
| Unit Tests | 20 | | | | | |
| Integration Tests | 15 | | | | | |
| Performance Tests | 5 | | | | | |
| UAT Tests | 10 | | | | | |
| **Total** | **50** | **0** | **0** | **0** | **0** | **0** |

### Defect Summary

| Severity | Open | In Progress | Resolved | Closed | Total |
|----------|------|-------------|----------|--------|-------|
| Critical | 0 | 0 | 0 | 0 | 0 |
| High | 0 | 0 | 0 | 0 | 0 |
| Medium | 0 | 0 | 0 | 0 | 0 |
| Low | 0 | 0 | 0 | 0 | 0 |
| **Total** | **0** | **0** | **0** | **0** | **0** |

---

## Sign-off

| Role | Name | Signature | Date | Comments |
|------|------|-----------|------|----------|
| QA Lead | | | | |
| Test Manager | | | | |
| Technical Lead | | | | |
| Business Owner | | | | |

---

**Document End**
