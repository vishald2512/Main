# Data Mapping Specification Template

## Document Control

| Item | Details |
|------|---------|
| **Document Title** | Data Mapping Specification |
| **Source System** | [System Name] |
| **Target System** | [System Name] |
| **Version** | 1.0 |
| **Last Updated** | [Date] |
| **Owner** | [Name, Role] |
| **Reviewers** | [Names] |
| **Status** | Draft / In Review / Approved |

---

## Overview

### Purpose
This document provides detailed field-level mappings from source to target system, including transformation rules, business logic, and data quality requirements.

### Scope
- **Source Tables**: [Number]
- **Target Tables**: [Number]
- **Total Fields**: [Number]
- **Complex Transformations**: [Number]

### Mapping Categories
- **Direct Mapping**: [XX%] - Fields copied as-is
- **Simple Transformation**: [XX%] - Type conversion, formatting
- **Complex Transformation**: [XX%] - Business logic, calculations
- **Derived Fields**: [XX%] - New fields calculated from source
- **Lookup/Reference**: [XX%] - Join with reference data

---

## Table Mapping Summary

| Source Table | Target Table | Mapping Type | Record Count | Complexity | Status |
|--------------|--------------|--------------|--------------|------------|--------|
| customer | customers | Mixed | 1,000,000 | Medium | In Progress |
| order | orders | Mixed | 5,000,000 | High | Not Started |
| product | products | Direct | 50,000 | Low | Complete |
| order_line | order_items | Mixed | 20,000,000 | Medium | In Progress |
| address | addresses | Mixed | 1,500,000 | Medium | Not Started |

---

## Detailed Field Mappings

### Table 1: customer → customers

**Source System**: Legacy CRM  
**Target System**: New CRM Platform  
**Estimated Row Count**: 1,000,000  
**Migration Strategy**: Full extract and load  
**Dependencies**: None

#### Field Mapping

| # | Source Field | Source Type | Target Field | Target Type | Mapping Type | Transformation Rule | Example | Validation Rule | Notes |
|---|--------------|-------------|--------------|-------------|--------------|---------------------|---------|-----------------|-------|
| 1 | cust_id | VARCHAR(20) | customer_id | UUID | Transformation | Generate UUID from cust_id using MD5 hash | 'C12345' → '550e8400-e29b-41d4-a716-446655440000' | NOT NULL, UNIQUE | Primary key transformation |
| 2 | first_name | VARCHAR(50) | first_name | VARCHAR(100) | Direct | TRIM(first_name) | ' John ' → 'John' | NOT NULL, LENGTH > 0 | Remove leading/trailing spaces |
| 3 | last_name | VARCHAR(50) | last_name | VARCHAR(100) | Direct | TRIM(last_name) | ' Smith ' → 'Smith' | NOT NULL, LENGTH > 0 | Remove leading/trailing spaces |
| 4 | email | VARCHAR(100) | email_address | VARCHAR(255) | Transformation | LOWER(TRIM(email)) | 'John@EXAMPLE.COM' → 'john@example.com' | REGEX: '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$' | Normalize to lowercase |
| 5 | phone | VARCHAR(20) | phone_number | VARCHAR(20) | Transformation | Format as +1-XXX-XXX-XXXX | '5551234567' → '+1-555-123-4567' | REGEX: '^\+1-\d{3}-\d{3}-\d{4}$' | US phone numbers only |
| 6 | dob | DATE | date_of_birth | DATE | Direct | CAST(dob AS DATE) | '1980-01-15' → '1980-01-15' | BETWEEN '1900-01-01' AND CURRENT_DATE | Validate reasonable dates |
| 7 | status | CHAR(1) | account_status | VARCHAR(20) | Lookup | CASE WHEN status='A' THEN 'Active'<br>WHEN status='I' THEN 'Inactive'<br>WHEN status='S' THEN 'Suspended'<br>ELSE 'Unknown' END | 'A' → 'Active' | IN ('Active','Inactive','Suspended','Unknown') | Status code expansion |
| 8 | cust_type | VARCHAR(10) | customer_type | VARCHAR(50) | Lookup | Map to CustomerType reference table | 'RET' → 'Retail' | FOREIGN KEY to customer_types | Join with reference data |
| 9 | credit_limit | DECIMAL(10,2) | credit_limit | DECIMAL(12,2) | Direct | COALESCE(credit_limit, 0.00) | NULL → 0.00 | >= 0 | Default NULL to 0 |
| 10 | create_date | TIMESTAMP | created_at | TIMESTAMP WITH TIME ZONE | Transformation | CAST(create_date AT TIME ZONE 'EST' AS TIMESTAMPTZ) | '2020-01-15 10:30:00' → '2020-01-15 10:30:00-05' | NOT NULL | Convert to UTC |
| 11 | update_date | TIMESTAMP | updated_at | TIMESTAMP WITH TIME ZONE | Transformation | CAST(update_date AT TIME ZONE 'EST' AS TIMESTAMPTZ) | '2023-06-20 14:45:00' → '2023-06-20 14:45:00-05' | NOT NULL | Convert to UTC |
| 12 | addr_line1 | VARCHAR(100) | - | - | Excluded | N/A | N/A | N/A | Moved to addresses table |
| 13 | addr_line2 | VARCHAR(100) | - | - | Excluded | N/A | N/A | N/A | Moved to addresses table |
| 14 | city | VARCHAR(50) | - | - | Excluded | N/A | N/A | N/A | Moved to addresses table |
| 15 | state | VARCHAR(2) | - | - | Excluded | N/A | N/A | N/A | Moved to addresses table |
| 16 | - | - | loyalty_tier | VARCHAR(20) | Derived | CASE<br>WHEN total_purchases > 10000 THEN 'Platinum'<br>WHEN total_purchases > 5000 THEN 'Gold'<br>WHEN total_purchases > 1000 THEN 'Silver'<br>ELSE 'Bronze' END | Purchase amount $7500 → 'Gold' | IN ('Bronze','Silver','Gold','Platinum') | New business logic |
| 17 | - | - | full_name | VARCHAR(200) | Derived | CONCAT(first_name, ' ', last_name) | 'John', 'Smith' → 'John Smith' | NOT NULL | Computed field |
| 18 | - | - | is_active | BOOLEAN | Derived | CASE WHEN account_status='Active' THEN TRUE ELSE FALSE END | 'Active' → TRUE | NOT NULL | For query optimization |

#### Business Rules

1. **Email Uniqueness**: Each email address must be unique across all customers
2. **Data Quality**: 
   - First name and last name are required
   - Email must be valid format
   - Phone number required for Active customers
3. **Date Validation**: 
   - Date of birth must be at least 18 years ago for retail customers
   - Create date must be before or equal to update date
4. **Credit Limit**: 
   - Cannot be negative
   - Maximum $100,000 for retail customers
   - No limit for wholesale customers
5. **Status Transitions**:
   - Only Active customers can have orders
   - Suspended accounts must have a reason code (in separate table)

#### Data Quality Rules

| Rule # | Description | SQL Check | Action if Failed |
|--------|-------------|-----------|------------------|
| DQ-01 | No duplicate customer IDs | `SELECT cust_id, COUNT(*) FROM customer GROUP BY cust_id HAVING COUNT(*) > 1` | Flag for manual review |
| DQ-02 | Valid email format | `SELECT * FROM customer WHERE email NOT LIKE '%@%.%'` | Set to NULL, create task |
| DQ-03 | Phone number format | `SELECT * FROM customer WHERE phone NOT REGEXP '^\d{10}$'` | Attempt auto-format |
| DQ-04 | Future dates of birth | `SELECT * FROM customer WHERE dob > CURRENT_DATE` | Flag for correction |
| DQ-05 | Missing required fields | `SELECT * FROM customer WHERE first_name IS NULL OR last_name IS NULL` | Cannot migrate, fix source |
| DQ-06 | Invalid status codes | `SELECT * FROM customer WHERE status NOT IN ('A','I','S')` | Default to 'Unknown' |

#### Exception Handling

| Exception Type | Condition | Handling Strategy | Example |
|----------------|-----------|-------------------|---------|
| NULL Email | email IS NULL | Generate placeholder: firstname.lastname@migration.placeholder.com | NULL → 'john.smith@migration.placeholder.com' |
| Invalid Phone | Phone doesn't match pattern | Set to NULL, log for follow-up | '555-ABC-1234' → NULL |
| Duplicate Email | Email exists for multiple customers | Keep first, append number to others | 'john@example.com' → 'john+1@example.com' |
| Missing Status | status IS NULL | Default to 'Unknown' | NULL → 'Unknown' |
| Invalid Dates | Date out of range | Set to default date, log warning | '1800-01-01' → '1900-01-01' |

#### Dependencies

- **Reference Tables**: 
  - customer_types (must be loaded first)
  - country_codes (for phone formatting)
- **Related Tables**: 
  - addresses (should be loaded after customers)
  - orders (should be loaded after customers)

---

### Table 2: order → orders

**Source System**: Legacy Order Management  
**Target System**: New Order Management  
**Estimated Row Count**: 5,000,000  
**Migration Strategy**: Incremental load by date range  
**Dependencies**: customers table must be loaded first

#### Field Mapping

| # | Source Field | Source Type | Target Field | Target Type | Mapping Type | Transformation Rule | Example | Validation Rule | Notes |
|---|--------------|-------------|--------------|-------------|--------------|---------------------|---------|-----------------|-------|
| 1 | order_id | INTEGER | order_id | BIGINT | Direct | CAST(order_id AS BIGINT) | 123456 → 123456 | NOT NULL, UNIQUE | Direct copy |
| 2 | order_num | VARCHAR(20) | order_number | VARCHAR(50) | Transformation | CONCAT('ORD-', LPAD(order_num, 10, '0')) | '12345' → 'ORD-0000012345' | NOT NULL, UNIQUE, PATTERN | Add prefix and padding |
| 3 | cust_id | VARCHAR(20) | customer_id | UUID | Lookup | Lookup customer_id from customers table using source cust_id | 'C12345' → '550e8400-...' | FOREIGN KEY | Join with migrated customers |
| 4 | order_date | DATE | order_date | DATE | Direct | CAST(order_date AS DATE) | '2023-01-15' → '2023-01-15' | NOT NULL, <= CURRENT_DATE | Date validation |
| 5 | ship_date | DATE | shipped_date | DATE | Direct | CASE WHEN ship_date IS NULL THEN NULL ELSE CAST(ship_date AS DATE) END | '2023-01-18' → '2023-01-18' | >= order_date OR NULL | Can be NULL |
| 6 | order_total | DECIMAL(10,2) | total_amount | DECIMAL(12,2) | Transformation | ROUND(order_total, 2) | 123.456 → 123.46 | > 0 | Round to 2 decimals |
| 7 | tax_amt | DECIMAL(10,2) | tax_amount | DECIMAL(12,2) | Transformation | ROUND(COALESCE(tax_amt, 0), 2) | NULL → 0.00 | >= 0 | Default NULL to 0 |
| 8 | ship_amt | DECIMAL(10,2) | shipping_amount | DECIMAL(12,2) | Transformation | ROUND(COALESCE(ship_amt, 0), 2) | NULL → 0.00 | >= 0 | Default NULL to 0 |
| 9 | discount_pct | DECIMAL(5,2) | discount_percentage | DECIMAL(5,2) | Transformation | CASE WHEN discount_pct > 100 THEN 100 WHEN discount_pct < 0 THEN 0 ELSE discount_pct END | 105 → 100 | BETWEEN 0 AND 100 | Validate range |
| 10 | status | VARCHAR(20) | order_status | VARCHAR(50) | Lookup | Map using status_mapping reference | 'PEND' → 'Pending' | IN (valid status list) | Status code mapping |
| 11 | payment_method | VARCHAR(10) | payment_type | VARCHAR(50) | Lookup | Map payment codes to full names | 'CC' → 'Credit Card' | NOT NULL | Payment mapping |
| 12 | ship_method | VARCHAR(10) | shipping_method | VARCHAR(50) | Lookup | Map shipping codes | 'STD' → 'Standard' | NOT NULL | Shipping mapping |
| 13 | - | - | subtotal_amount | DECIMAL(12,2) | Derived | total_amount - tax_amount - shipping_amount | N/A | > 0 | Calculated field |
| 14 | - | - | item_count | INTEGER | Derived | COUNT from order_items | N/A | > 0 | Aggregate from child table |
| 15 | create_ts | TIMESTAMP | created_at | TIMESTAMPTZ | Transformation | Convert to UTC | '2023-01-15 10:30:00' → '2023-01-15 15:30:00+00' | NOT NULL | Timezone conversion |
| 16 | update_ts | TIMESTAMP | updated_at | TIMESTAMPTZ | Transformation | Convert to UTC | '2023-01-15 11:45:00' → '2023-01-15 16:45:00+00' | NOT NULL | Timezone conversion |

#### Complex Transformation Examples

##### Order Status Mapping
```sql
CASE 
  WHEN status = 'NEW' THEN 'Pending'
  WHEN status = 'PEND' THEN 'Pending'
  WHEN status = 'PROC' THEN 'Processing'
  WHEN status = 'SHIP' THEN 'Shipped'
  WHEN status = 'DLVR' THEN 'Delivered'
  WHEN status = 'CANC' THEN 'Cancelled'
  WHEN status = 'RTRN' THEN 'Returned'
  WHEN status = 'RFND' THEN 'Refunded'
  ELSE 'Unknown'
END
```

##### Order Total Validation
```sql
-- Verify order total matches sum of line items
SELECT o.order_id
FROM order o
LEFT JOIN (
  SELECT order_id, SUM(line_total) as calc_total
  FROM order_line
  GROUP BY order_id
) ol ON o.order_id = ol.order_id
WHERE ABS(o.order_total - COALESCE(ol.calc_total, 0)) > 0.01
```

---

## Reference Data Mappings

### Customer Type Codes

| Source Code | Target Value | Description |
|-------------|--------------|-------------|
| RET | Retail | Individual retail customer |
| WHO | Wholesale | Wholesale/bulk customer |
| GOV | Government | Government entity |
| EDU | Education | Educational institution |
| NPO | Non-Profit | Non-profit organization |

### Status Codes

| Source Code | Target Value | Description |
|-------------|--------------|-------------|
| A | Active | Active account |
| I | Inactive | Inactive account |
| S | Suspended | Temporarily suspended |
| C | Closed | Permanently closed |
| P | Pending | Pending approval |

### Payment Method Codes

| Source Code | Target Value | Description |
|-------------|--------------|-------------|
| CC | Credit Card | Credit card payment |
| DC | Debit Card | Debit card payment |
| PP | PayPal | PayPal payment |
| ACH | Bank Transfer | ACH/bank transfer |
| CHK | Check | Check payment |
| CSH | Cash | Cash payment |
| INV | Invoice | Invoice/terms |

---

## Data Quality Assessment

### Pre-Migration Data Quality Issues

| Issue | Severity | Count | % of Total | Resolution |
|-------|----------|-------|------------|------------|
| Missing email addresses | High | 15,000 | 1.5% | Generate placeholder emails |
| Invalid phone numbers | Medium | 8,500 | 0.85% | Set to NULL, flag for update |
| Duplicate emails | High | 2,300 | 0.23% | Append unique identifier |
| Future dates of birth | High | 150 | 0.015% | Flag for manual correction |
| Negative credit limits | Critical | 45 | 0.0045% | Set to 0, flag for review |
| NULL status codes | Medium | 1,200 | 0.12% | Default to 'Unknown' |
| Order total mismatches | Critical | 3,800 | 0.076% | Recalculate from line items |

### Data Cleansing Actions

1. **Email Standardization**
   - Convert all emails to lowercase
   - Remove leading/trailing whitespace
   - Validate format
   - Generate placeholders for missing

2. **Phone Number Formatting**
   - Strip non-numeric characters
   - Validate length
   - Add country code (+1 for US)
   - Format as +1-XXX-XXX-XXXX

3. **Name Standardization**
   - Remove leading/trailing whitespace
   - Capitalize first letter of each word
   - Remove special characters (except hyphen, apostrophe)

4. **Date Validation**
   - Ensure dates are within reasonable range
   - Set minimum date to 1900-01-01
   - Validate date logic (ship_date >= order_date)

---

## Validation Queries

### Record Count Validation
```sql
-- Source system
SELECT 'customer' as table_name, COUNT(*) as source_count 
FROM legacy.customer
UNION ALL
SELECT 'order', COUNT(*) FROM legacy.order
UNION ALL
SELECT 'order_line', COUNT(*) FROM legacy.order_line;

-- Target system
SELECT 'customers' as table_name, COUNT(*) as target_count 
FROM new.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM new.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM new.order_items;
```

### Data Integrity Validation
```sql
-- Check for orphaned orders (customer doesn't exist)
SELECT o.order_id, o.customer_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Check for orders with no line items
SELECT o.order_id
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- Verify order totals match line item sums
SELECT o.order_id, o.total_amount, SUM(oi.line_total) as calc_total,
       ABS(o.total_amount - SUM(oi.line_total)) as difference
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(o.total_amount - SUM(oi.line_total)) > 0.01;
```

### Field-Level Validation
```sql
-- Check for NULL values in required fields
SELECT 'customers.first_name' as field, COUNT(*) as null_count
FROM customers WHERE first_name IS NULL
UNION ALL
SELECT 'customers.last_name', COUNT(*) FROM customers WHERE last_name IS NULL
UNION ALL
SELECT 'customers.email_address', COUNT(*) FROM customers WHERE email_address IS NULL
UNION ALL
SELECT 'orders.customer_id', COUNT(*) FROM orders WHERE customer_id IS NULL;

-- Check for invalid email formats
SELECT customer_id, email_address
FROM customers
WHERE email_address NOT SIMILAR TO '%@%.%';

-- Check for invalid phone formats
SELECT customer_id, phone_number
FROM customers
WHERE phone_number NOT SIMILAR TO '+1-[0-9]{3}-[0-9]{3}-[0-9]{4}';
```

---

## Migration Performance Considerations

### Batch Processing
- **Batch Size**: 10,000 records per batch
- **Parallel Threads**: 4 threads
- **Commit Frequency**: Every batch

### Indexing Strategy
- Disable indexes during load
- Rebuild indexes after load completes
- Use bulk load utilities when possible

### Performance Targets
- **Extract**: 100,000 records/minute
- **Transform**: 50,000 records/minute
- **Load**: 75,000 records/minute
- **Total Time**: ~8 hours for 5M orders

---

## Change Log

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 0.1 | 2023-XX-XX | [Name] | Initial draft |
| 0.2 | 2023-XX-XX | [Name] | Added business rules |
| 0.3 | 2023-XX-XX | [Name] | Added validation queries |
| 1.0 | 2023-XX-XX | [Name] | Approved version |

---

## Approval

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Data Architect | | | |
| Business Analyst | | | |
| Business Owner | | | |
| Technical Lead | | | |

---

**Document End**
