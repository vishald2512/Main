-- =============================================
-- D365 Data Migration Validation Queries
-- Purpose: Validate data integrity and accuracy after migration
-- =============================================

-- =============================================
-- SECTION 1: RECORD COUNT RECONCILIATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 1: RECORD COUNT RECONCILIATION'
PRINT '=========================================='
PRINT ''

-- Account count comparison
SELECT 
    'Account' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A') AS SourceCount,
    (SELECT COUNT(*) FROM account WHERE statecode = 0) AS TargetCount,
    (SELECT COUNT(*) FROM account WHERE statecode = 0) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A') AS Variance,
    CASE 
        WHEN ABS((SELECT COUNT(*) FROM account WHERE statecode = 0) - 
                 (SELECT COUNT(*) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A')) <= 10 
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

UNION ALL

-- Contact count comparison
SELECT 
    'Contact' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS WHERE STATUS = 'A') AS SourceCount,
    (SELECT COUNT(*) FROM contact WHERE statecode = 0) AS TargetCount,
    (SELECT COUNT(*) FROM contact WHERE statecode = 0) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS WHERE STATUS = 'A') AS Variance,
    CASE 
        WHEN ABS((SELECT COUNT(*) FROM contact WHERE statecode = 0) - 
                 (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS WHERE STATUS = 'A')) <= 10 
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

UNION ALL

-- Product count comparison
SELECT 
    'Product' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.PRODUCTS WHERE IS_ACTIVE = 'Y') AS SourceCount,
    (SELECT COUNT(*) FROM product WHERE statecode = 0) AS TargetCount,
    (SELECT COUNT(*) FROM product WHERE statecode = 0) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.PRODUCTS WHERE IS_ACTIVE = 'Y') AS Variance,
    CASE 
        WHEN (SELECT COUNT(*) FROM product WHERE statecode = 0) = 
             (SELECT COUNT(*) FROM SourceDB.dbo.PRODUCTS WHERE IS_ACTIVE = 'Y')
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

UNION ALL

-- Opportunity count comparison
SELECT 
    'Opportunity' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST')) AS SourceCount,
    (SELECT COUNT(*) FROM opportunity) AS TargetCount,
    (SELECT COUNT(*) FROM opportunity) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST')) AS Variance,
    CASE 
        WHEN ABS((SELECT COUNT(*) FROM opportunity) - 
                 (SELECT COUNT(*) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST'))) <= 5
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

UNION ALL

-- Case count comparison
SELECT 
    'Case' AS Entity,
    (SELECT COUNT(*) FROM SourceDB.dbo.TICKETS WHERE CREATED_DT >= '2024-01-01') AS SourceCount,
    (SELECT COUNT(*) FROM incident) AS TargetCount,
    (SELECT COUNT(*) FROM incident) - 
    (SELECT COUNT(*) FROM SourceDB.dbo.TICKETS WHERE CREATED_DT >= '2024-01-01') AS Variance,
    CASE 
        WHEN ABS((SELECT COUNT(*) FROM incident) - 
                 (SELECT COUNT(*) FROM SourceDB.dbo.TICKETS WHERE CREATED_DT >= '2024-01-01')) <= 10
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

PRINT ''

-- =============================================
-- SECTION 2: DATA COMPLETENESS VALIDATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 2: DATA COMPLETENESS VALIDATION'
PRINT '=========================================='
PRINT ''

-- Account completeness
SELECT 
    'Account' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) AS MissingName,
    SUM(CASE WHEN telephone1 IS NULL THEN 1 ELSE 0 END) AS MissingPhone,
    SUM(CASE WHEN emailaddress1 IS NULL THEN 1 ELSE 0 END) AS MissingEmail,
    SUM(CASE WHEN address1_city IS NULL THEN 1 ELSE 0 END) AS MissingCity,
    SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) AS MissingOwner,
    CAST(SUM(CASE WHEN name IS NOT NULL AND name != '' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS NameCompletePct,
    CASE 
        WHEN SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) = 0 
         AND SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) = 0
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM account
WHERE statecode = 0

-- Contact completeness
SELECT 
    'Contact' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN lastname IS NULL OR lastname = '' THEN 1 ELSE 0 END) AS MissingLastName,
    SUM(CASE WHEN parentcustomerid IS NULL THEN 1 ELSE 0 END) AS MissingAccount,
    SUM(CASE WHEN emailaddress1 IS NULL AND telephone1 IS NULL THEN 1 ELSE 0 END) AS NoContactMethod,
    SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) AS MissingOwner,
    CAST(SUM(CASE WHEN lastname IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS LastNameCompletePct,
    CASE 
        WHEN SUM(CASE WHEN lastname IS NULL OR lastname = '' THEN 1 ELSE 0 END) = 0 
         AND SUM(CASE WHEN parentcustomerid IS NULL THEN 1 ELSE 0 END) = 0
         AND SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) = 0
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM contact
WHERE statecode = 0

-- Product completeness
SELECT 
    'Product' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) AS MissingName,
    SUM(CASE WHEN productnumber IS NULL THEN 1 ELSE 0 END) AS MissingProductNumber,
    SUM(CASE WHEN defaultuomid IS NULL THEN 1 ELSE 0 END) AS MissingUOM,
    SUM(CASE WHEN price IS NULL OR price <= 0 THEN 1 ELSE 0 END) AS InvalidPrice,
    CASE 
        WHEN SUM(CASE WHEN name IS NULL OR productnumber IS NULL OR defaultuomid IS NULL THEN 1 ELSE 0 END) = 0
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM product
WHERE statecode = 0

-- Opportunity completeness
SELECT 
    'Opportunity' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) AS MissingName,
    SUM(CASE WHEN customerid IS NULL THEN 1 ELSE 0 END) AS MissingCustomer,
    SUM(CASE WHEN estimatedclosedate IS NULL THEN 1 ELSE 0 END) AS MissingCloseDate,
    SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) AS MissingOwner,
    CASE 
        WHEN SUM(CASE WHEN name IS NULL OR customerid IS NULL OR ownerid IS NULL THEN 1 ELSE 0 END) = 0
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM opportunity
WHERE statecode = 0

-- Case completeness
SELECT 
    'Case' AS Entity,
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN title IS NULL OR title = '' THEN 1 ELSE 0 END) AS MissingTitle,
    SUM(CASE WHEN customerid IS NULL THEN 1 ELSE 0 END) AS MissingCustomer,
    SUM(CASE WHEN ownerid IS NULL THEN 1 ELSE 0 END) AS MissingOwner,
    CASE 
        WHEN SUM(CASE WHEN title IS NULL OR customerid IS NULL OR ownerid IS NULL THEN 1 ELSE 0 END) = 0
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM incident

PRINT ''

-- =============================================
-- SECTION 3: DATA QUALITY VALIDATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 3: DATA QUALITY VALIDATION'
PRINT '=========================================='
PRINT ''

-- Invalid email addresses
SELECT 
    'Invalid Email Addresses' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM account
WHERE emailaddress1 IS NOT NULL
  AND emailaddress1 NOT LIKE '%@%.%'

-- Invalid phone numbers (too short)
SELECT 
    'Invalid Phone Numbers' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) <= 5 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM account
WHERE telephone1 IS NOT NULL
  AND LEN(REPLACE(REPLACE(telephone1, '-', ''), ' ', '')) < 10

-- Duplicate accounts (by name and city)
SELECT 
    'Duplicate Accounts' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'WARNING' END AS Status
FROM (
    SELECT name, address1_city, COUNT(*) AS DuplicateCount
    FROM account
    WHERE statecode = 0
    GROUP BY name, address1_city
    HAVING COUNT(*) > 1
) AS Duplicates

-- Duplicate contacts (by email)
SELECT 
    'Duplicate Contact Emails' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'WARNING' END AS Status
FROM (
    SELECT emailaddress1, COUNT(*) AS DuplicateCount
    FROM contact
    WHERE emailaddress1 IS NOT NULL
      AND statecode = 0
    GROUP BY emailaddress1
    HAVING COUNT(*) > 1
) AS Duplicates

-- Duplicate products (by product number)
SELECT 
    'Duplicate Product Numbers' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM (
    SELECT productnumber, COUNT(*) AS DuplicateCount
    FROM product
    WHERE statecode = 0
    GROUP BY productnumber
    HAVING COUNT(*) > 1
) AS Duplicates

PRINT ''

-- =============================================
-- SECTION 4: REFERENTIAL INTEGRITY VALIDATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 4: REFERENTIAL INTEGRITY'
PRINT '=========================================='
PRINT ''

-- Orphaned contacts (no parent account)
SELECT 
    'Orphaned Contacts' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM contact c
LEFT JOIN account a ON c.parentcustomerid = a.accountid
WHERE c.parentcustomerid IS NOT NULL
  AND a.accountid IS NULL
  AND c.statecode = 0

-- Invalid account owners (non-existent users)
SELECT 
    'Invalid Account Owners' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM account a
LEFT JOIN systemuser u ON a.ownerid = u.systemuserid
WHERE a.ownerid IS NOT NULL
  AND u.systemuserid IS NULL
  AND a.statecode = 0

-- Opportunities without valid customer
SELECT 
    'Orphaned Opportunities' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM opportunity o
LEFT JOIN account a ON o.customerid = a.accountid
WHERE o.customerid IS NOT NULL
  AND a.accountid IS NULL
  AND o.statecode = 0

-- Opportunity products without valid opportunity
SELECT 
    'Orphaned Opportunity Products' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM opportunityproduct op
LEFT JOIN opportunity o ON op.opportunityid = o.opportunityid
WHERE op.opportunityid IS NOT NULL
  AND o.opportunityid IS NULL

-- Opportunity products without valid product
SELECT 
    'Invalid Product References in Opportunities' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM opportunityproduct op
LEFT JOIN product p ON op.productid = p.productid
WHERE op.productid IS NOT NULL
  AND p.productid IS NULL

-- Cases without valid customer
SELECT 
    'Orphaned Cases' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM incident i
LEFT JOIN account a ON i.customerid = a.accountid
LEFT JOIN contact c ON i.customerid = c.contactid
WHERE i.customerid IS NOT NULL
  AND a.accountid IS NULL
  AND c.contactid IS NULL

PRINT ''

-- =============================================
-- SECTION 5: FINANCIAL RECONCILIATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 5: FINANCIAL RECONCILIATION'
PRINT '=========================================='
PRINT ''

-- Account revenue reconciliation
SELECT 
    'Account Revenue' AS Metric,
    (SELECT SUM(REVENUE) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A') AS SourceTotal,
    (SELECT SUM(revenue) FROM account WHERE statecode = 0) AS TargetTotal,
    ABS((SELECT SUM(revenue) FROM account WHERE statecode = 0) - 
        (SELECT SUM(REVENUE) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A')) AS Variance,
    CASE 
        WHEN ABS((SELECT SUM(revenue) FROM account WHERE statecode = 0) - 
                 (SELECT SUM(REVENUE) FROM SourceDB.dbo.CUSTOMERS WHERE STATUS = 'A')) < 10000
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

-- Opportunity value reconciliation
SELECT 
    'Opportunity Value' AS Metric,
    (SELECT SUM(AMOUNT) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST')) AS SourceTotal,
    (SELECT SUM(estimatedvalue) FROM opportunity) AS TargetTotal,
    ABS((SELECT SUM(estimatedvalue) FROM opportunity) - 
        (SELECT SUM(AMOUNT) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST'))) AS Variance,
    CASE 
        WHEN ABS((SELECT SUM(estimatedvalue) FROM opportunity) - 
                 (SELECT SUM(AMOUNT) FROM SourceDB.dbo.OPPORTUNITIES WHERE STATUS IN ('OPEN', 'WON', 'LOST'))) < 50000
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status

-- Product price reconciliation (sample)
SELECT 
    'Product Prices (Top 10)' AS Metric,
    SUM(CASE WHEN s.PRICE = t.price THEN 1 ELSE 0 END) AS MatchCount,
    COUNT(*) AS TotalCompared,
    CAST(SUM(CASE WHEN s.PRICE = t.price THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS AccuracyPct,
    CASE 
        WHEN CAST(SUM(CASE WHEN s.PRICE = t.price THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) >= 95
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM (SELECT TOP 10 PROD_ID, PRICE FROM SourceDB.dbo.PRODUCTS ORDER BY PRICE DESC) s
INNER JOIN (SELECT TOP 10 productnumber, price FROM product ORDER BY price DESC) t 
    ON s.PROD_ID = t.productnumber

PRINT ''

-- =============================================
-- SECTION 6: RELATIONSHIP VALIDATION
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 6: RELATIONSHIP VALIDATION'
PRINT '=========================================='
PRINT ''

-- Account-Contact relationship counts
SELECT 
    'Account-Contact Counts' AS ValidationCheck,
    COUNT(*) AS AccountsWithMismatch,
    CASE WHEN COUNT(*) <= 10 THEN 'PASS' ELSE 'WARNING' END AS Status
FROM (
    SELECT 
        a.accountid,
        (SELECT COUNT(*) FROM SourceDB.dbo.CONTACTS sc WHERE sc.CUST_ID = sa.CUST_ID) AS SourceContactCount,
        (SELECT COUNT(*) FROM contact c WHERE c.parentcustomerid = a.accountid) AS TargetContactCount
    FROM account a
    INNER JOIN SourceDB.dbo.CUSTOMERS sa ON a.accountnumber = sa.CUST_ID
    WHERE a.statecode = 0
) AS Comparison
WHERE SourceContactCount != TargetContactCount

-- Opportunity-Product relationship counts
SELECT 
    'Opportunity-Product Counts' AS ValidationCheck,
    COUNT(*) AS OpportunitiesWithMismatch,
    CASE WHEN COUNT(*) <= 5 THEN 'PASS' ELSE 'WARNING' END AS Status
FROM (
    SELECT 
        o.opportunityid,
        (SELECT COUNT(*) FROM SourceDB.dbo.OPP_PRODUCTS sop WHERE sop.OPP_ID = so.OPP_ID) AS SourceProductCount,
        (SELECT COUNT(*) FROM opportunityproduct op WHERE op.opportunityid = o.opportunityid) AS TargetProductCount
    FROM opportunity o
    INNER JOIN SourceDB.dbo.OPPORTUNITIES so ON o.msdyn_opportunityid = so.OPP_ID
) AS Comparison
WHERE SourceProductCount != TargetProductCount

-- Account hierarchy validation (parent accounts exist)
SELECT 
    'Invalid Parent Account References' AS ValidationCheck,
    COUNT(*) AS IssueCount,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM account child
LEFT JOIN account parent ON child.parentaccountid = parent.accountid
WHERE child.parentaccountid IS NOT NULL
  AND parent.accountid IS NULL

PRINT ''

-- =============================================
-- SECTION 7: SAMPLE DATA ACCURACY
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 7: SAMPLE DATA ACCURACY (Top 50 Accounts)'
PRINT '=========================================='
PRINT ''

-- Sample account data comparison
SELECT 
    'Account Sample Validation' AS ValidationCheck,
    COUNT(*) AS SampleSize,
    SUM(CASE 
        WHEN a.name = sa.CUST_NAME 
         AND ISNULL(a.telephone1, '') = ISNULL(sa.PHONE, '')
         AND ISNULL(a.emailaddress1, '') = ISNULL(sa.EMAIL, '')
        THEN 1 ELSE 0 
    END) AS MatchCount,
    CAST(SUM(CASE 
        WHEN a.name = sa.CUST_NAME 
         AND ISNULL(a.telephone1, '') = ISNULL(sa.PHONE, '')
         AND ISNULL(a.emailaddress1, '') = ISNULL(sa.EMAIL, '')
        THEN 1 ELSE 0 
    END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS AccuracyPct,
    CASE 
        WHEN CAST(SUM(CASE 
            WHEN a.name = sa.CUST_NAME 
             AND ISNULL(a.telephone1, '') = ISNULL(sa.PHONE, '')
             AND ISNULL(a.emailaddress1, '') = ISNULL(sa.EMAIL, '')
            THEN 1 ELSE 0 
        END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) >= 99
        THEN 'PASS' 
        ELSE 'FAIL' 
    END AS Status
FROM (SELECT TOP 50 * FROM account WHERE statecode = 0 ORDER BY createdon DESC) a
INNER JOIN SourceDB.dbo.CUSTOMERS sa ON a.accountnumber = sa.CUST_ID

PRINT ''

-- =============================================
-- SECTION 8: SUMMARY REPORT
-- =============================================

PRINT '=========================================='
PRINT 'SECTION 8: VALIDATION SUMMARY'
PRINT '=========================================='
PRINT ''

-- Create summary of all validations
-- This would aggregate results from all previous queries
-- For production use, store results in temp table and summarize

SELECT 
    'VALIDATION COMPLETE' AS Status,
    GETDATE() AS CompletionTime,
    'Review all FAIL and WARNING statuses above' AS NextSteps

PRINT ''
PRINT '=========================================='
PRINT 'END OF VALIDATION REPORT'
PRINT '=========================================='
