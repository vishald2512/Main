-- =============================================
-- D365 Data Cleansing Script - EXAMPLE
-- Purpose: Pre-migration data quality improvements
-- WARNING: Review and test thoroughly before execution
-- =============================================

-- =============================================
-- SECTION 1: BACKUP ORIGINAL DATA
-- =============================================

PRINT '=========================================='
PRINT 'Creating backup tables...'
PRINT '=========================================='

-- Backup customers table
IF OBJECT_ID('CUSTOMERS_BACKUP', 'U') IS NOT NULL DROP TABLE CUSTOMERS_BACKUP
SELECT * INTO CUSTOMERS_BACKUP FROM CUSTOMERS
PRINT 'Customers backup complete: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Backup contacts table  
IF OBJECT_ID('CONTACTS_BACKUP', 'U') IS NOT NULL DROP TABLE CONTACTS_BACKUP
SELECT * INTO CONTACTS_BACKUP FROM CONTACTS
PRINT 'Contacts backup complete: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Backup products table
IF OBJECT_ID('PRODUCTS_BACKUP', 'U') IS NOT NULL DROP TABLE PRODUCTS_BACKUP
SELECT * INTO PRODUCTS_BACKUP FROM PRODUCTS
PRINT 'Products backup complete: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

PRINT ''

-- =============================================
-- SECTION 2: EMAIL ADDRESS CLEANSING
-- =============================================

PRINT '=========================================='
PRINT 'Cleansing email addresses...'
PRINT '=========================================='

-- Remove leading/trailing spaces
UPDATE CUSTOMERS
SET EMAIL = LTRIM(RTRIM(EMAIL))
WHERE EMAIL IS NOT NULL
PRINT 'Trimmed email spaces: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Convert emails to lowercase
UPDATE CUSTOMERS
SET EMAIL = LOWER(EMAIL)
WHERE EMAIL IS NOT NULL
PRINT 'Lowercased emails: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Remove obviously invalid emails
UPDATE CUSTOMERS
SET EMAIL = NULL
WHERE EMAIL IS NOT NULL
  AND (
    EMAIL NOT LIKE '%@%.%'
    OR EMAIL LIKE '%..%'
    OR EMAIL LIKE '@%'
    OR EMAIL LIKE '%@'
    OR EMAIL LIKE '% %'
    OR EMAIL = 'N/A'
    OR EMAIL = 'TBD'
    OR EMAIL = 'UNKNOWN'
    OR EMAIL = 'NONE'
  )
PRINT 'Cleared invalid emails: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Same for contacts
UPDATE CONTACTS
SET EMAIL = LTRIM(RTRIM(LOWER(EMAIL)))
WHERE EMAIL IS NOT NULL
PRINT 'Cleansed contact emails: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

UPDATE CONTACTS
SET EMAIL = NULL
WHERE EMAIL IS NOT NULL
  AND (
    EMAIL NOT LIKE '%@%.%'
    OR EMAIL LIKE '%..%'
    OR EMAIL = 'N/A'
  )
PRINT 'Cleared invalid contact emails: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

PRINT ''

-- =============================================
-- SECTION 3: PHONE NUMBER STANDARDIZATION
-- =============================================

PRINT '=========================================='
PRINT 'Standardizing phone numbers...'
PRINT '=========================================='

-- Remove common text values
UPDATE CUSTOMERS
SET PHONE = NULL
WHERE PHONE IN ('N/A', 'TBD', 'UNKNOWN', 'NONE', '0', '000-000-0000', '999-999-9999')
PRINT 'Cleared invalid phone entries: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Remove non-numeric characters (keep only digits)
-- Note: This is a simplified example - actual implementation may vary
UPDATE CUSTOMERS
SET PHONE = 
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
    PHONE, 
    '(', ''), ')', ''), '-', ''), '.', ''), ' ', ''),
    'x', ''), 'X', ''), 'ext', ''), 'Ext', ''), 'EXT', '')
WHERE PHONE IS NOT NULL
PRINT 'Removed phone formatting: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Clear phone numbers that are too short (< 10 digits for US)
UPDATE CUSTOMERS
SET PHONE = NULL
WHERE PHONE IS NOT NULL
  AND LEN(PHONE) < 10
PRINT 'Cleared short phone numbers: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Format US phone numbers to standard format (XXX-XXX-XXXX)
UPDATE CUSTOMERS
SET PHONE = 
    CASE 
        WHEN LEN(PHONE) = 10 
        THEN SUBSTRING(PHONE, 1, 3) + '-' + SUBSTRING(PHONE, 4, 3) + '-' + SUBSTRING(PHONE, 7, 4)
        WHEN LEN(PHONE) = 11 AND LEFT(PHONE, 1) = '1'
        THEN SUBSTRING(PHONE, 2, 3) + '-' + SUBSTRING(PHONE, 5, 3) + '-' + SUBSTRING(PHONE, 8, 4)
        ELSE PHONE
    END
WHERE PHONE IS NOT NULL
  AND LEN(PHONE) BETWEEN 10 AND 11
PRINT 'Formatted phone numbers: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

PRINT ''

-- =============================================
-- SECTION 4: NAME STANDARDIZATION
-- =============================================

PRINT '=========================================='
PRINT 'Standardizing names...'
PRINT '=========================================='

-- Trim names
UPDATE CUSTOMERS
SET CUST_NAME = LTRIM(RTRIM(CUST_NAME))
WHERE CUST_NAME IS NOT NULL
PRINT 'Trimmed customer names: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Remove multiple spaces
UPDATE CUSTOMERS
SET CUST_NAME = REPLACE(REPLACE(REPLACE(CUST_NAME, '  ', ' '), '  ', ' '), '  ', ' ')
WHERE CUST_NAME LIKE '%  %'
PRINT 'Removed extra spaces from names: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Trim contact names
UPDATE CONTACTS
SET FIRST_NAME = LTRIM(RTRIM(FIRST_NAME)),
    LAST_NAME = LTRIM(RTRIM(LAST_NAME)),
    MIDDLE_NAME = LTRIM(RTRIM(MIDDLE_NAME))
WHERE FIRST_NAME IS NOT NULL OR LAST_NAME IS NOT NULL OR MIDDLE_NAME IS NOT NULL
PRINT 'Trimmed contact names: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Clear "N/A" and similar entries
UPDATE CONTACTS
SET FIRST_NAME = CASE WHEN FIRST_NAME IN ('N/A', 'TBD', 'UNKNOWN', 'NONE') THEN NULL ELSE FIRST_NAME END,
    MIDDLE_NAME = CASE WHEN MIDDLE_NAME IN ('N/A', 'TBD', 'UNKNOWN', 'NONE') THEN NULL ELSE MIDDLE_NAME END
WHERE FIRST_NAME IN ('N/A', 'TBD', 'UNKNOWN', 'NONE')
   OR MIDDLE_NAME IN ('N/A', 'TBD', 'UNKNOWN', 'NONE')
PRINT 'Cleared invalid name entries: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

PRINT ''

-- =============================================
-- SECTION 5: ADDRESS STANDARDIZATION
-- =============================================

PRINT '=========================================='
PRINT 'Standardizing addresses...'
PRINT '=========================================='

-- Trim address fields
UPDATE CUSTOMERS
SET ADDR1 = LTRIM(RTRIM(ADDR1)),
    ADDR2 = LTRIM(RTRIM(ADDR2)),
    CITY = LTRIM(RTRIM(CITY)),
    STATE = LTRIM(RTRIM(STATE)),
    ZIP = LTRIM(RTRIM(ZIP))
WHERE ADDR1 IS NOT NULL OR ADDR2 IS NOT NULL OR CITY IS NOT NULL OR STATE IS NOT NULL OR ZIP IS NOT NULL
PRINT 'Trimmed address fields: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Standardize state codes to uppercase
UPDATE CUSTOMERS
SET STATE = UPPER(STATE)
WHERE STATE IS NOT NULL
PRINT 'Uppercased state codes: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Clear invalid state codes (assuming US 2-letter codes)
UPDATE CUSTOMERS
SET STATE = NULL
WHERE STATE IS NOT NULL
  AND (LEN(STATE) != 2 OR STATE NOT LIKE '[A-Z][A-Z]')
PRINT 'Cleared invalid state codes: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Format ZIP codes (remove spaces, dashes)
UPDATE CUSTOMERS
SET ZIP = REPLACE(REPLACE(ZIP, ' ', ''), '-', '')
WHERE ZIP IS NOT NULL
PRINT 'Cleaned ZIP codes: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Clear invalid ZIP codes (should be 5 or 9 digits)
UPDATE CUSTOMERS
SET ZIP = NULL
WHERE ZIP IS NOT NULL
  AND LEN(ZIP) NOT IN (5, 9)
PRINT 'Cleared invalid ZIP codes: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Reformat ZIP codes (XXXXX or XXXXX-XXXX)
UPDATE CUSTOMERS
SET ZIP = 
    CASE 
        WHEN LEN(ZIP) = 5 THEN ZIP
        WHEN LEN(ZIP) = 9 THEN SUBSTRING(ZIP, 1, 5) + '-' + SUBSTRING(ZIP, 6, 4)
        ELSE ZIP
    END
WHERE ZIP IS NOT NULL
  AND LEN(ZIP) IN (5, 9)
PRINT 'Formatted ZIP codes: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Clear "N/A" and similar entries in addresses
UPDATE CUSTOMERS
SET ADDR1 = CASE WHEN ADDR1 IN ('N/A', 'TBD', 'UNKNOWN', 'NONE') THEN NULL ELSE ADDR1 END,
    ADDR2 = CASE WHEN ADDR2 IN ('N/A', 'TBD', 'UNKNOWN', 'NONE') THEN NULL ELSE ADDR2 END,
    CITY = CASE WHEN CITY IN ('N/A', 'TBD', 'UNKNOWN', 'NONE') THEN NULL ELSE CITY END
WHERE ADDR1 IN ('N/A', 'TBD', 'UNKNOWN', 'NONE')
   OR ADDR2 IN ('N/A', 'TBD', 'UNKNOWN', 'NONE')
   OR CITY IN ('N/A', 'TBD', 'UNKNOWN', 'NONE')
PRINT 'Cleared N/A address entries: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

PRINT ''

-- =============================================
-- SECTION 6: DUPLICATE DETECTION & MARKING
-- =============================================

PRINT '=========================================='
PRINT 'Identifying duplicates...'
PRINT '=========================================='

-- Create duplicate flag column if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('CUSTOMERS') AND name = 'IS_DUPLICATE')
BEGIN
    ALTER TABLE CUSTOMERS ADD IS_DUPLICATE BIT DEFAULT 0
    PRINT 'Added IS_DUPLICATE column'
END

-- Mark duplicate accounts (by name and city)
UPDATE c
SET IS_DUPLICATE = 1
FROM CUSTOMERS c
WHERE EXISTS (
    SELECT 1
    FROM CUSTOMERS c2
    WHERE c.CUST_NAME = c2.CUST_NAME
      AND c.CITY = c2.CITY
      AND c.CUST_ID > c2.CUST_ID
      AND c.STATUS = 'A'
      AND c2.STATUS = 'A'
)
PRINT 'Marked duplicate accounts: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records'

-- Create duplicate report
IF OBJECT_ID('DUPLICATE_ACCOUNTS_REPORT', 'U') IS NOT NULL DROP TABLE DUPLICATE_ACCOUNTS_REPORT

SELECT 
    c1.CUST_ID AS DuplicateID,
    c1.CUST_NAME AS Name,
    c1.CITY AS City,
    c1.PHONE AS Phone1,
    c1.EMAIL AS Email1,
    c2.CUST_ID AS OriginalID,
    c2.PHONE AS Phone2,
    c2.EMAIL AS Email2,
    'REVIEW' AS Action
INTO DUPLICATE_ACCOUNTS_REPORT
FROM CUSTOMERS c1
INNER JOIN CUSTOMERS c2 
    ON c1.CUST_NAME = c2.CUST_NAME 
    AND c1.CITY = c2.CITY
    AND c1.CUST_ID > c2.CUST_ID
WHERE c1.STATUS = 'A'
  AND c2.STATUS = 'A'
ORDER BY c1.CUST_NAME, c1.CITY

PRINT 'Created duplicate report: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' duplicate pairs'

PRINT ''

-- =============================================
-- SECTION 7: CONTACT EMAIL DUPLICATES
-- =============================================

PRINT '=========================================='
PRINT 'Identifying duplicate contact emails...'
PRINT '=========================================='

-- Create duplicate contact report
IF OBJECT_ID('DUPLICATE_CONTACT_EMAILS', 'U') IS NOT NULL DROP TABLE DUPLICATE_CONTACT_EMAILS

SELECT 
    EMAIL,
    COUNT(*) AS DuplicateCount,
    STRING_AGG(CAST(CONTACT_ID AS VARCHAR), ', ') AS ContactIDs
INTO DUPLICATE_CONTACT_EMAILS
FROM CONTACTS
WHERE EMAIL IS NOT NULL
  AND STATUS = 'A'
GROUP BY EMAIL
HAVING COUNT(*) > 1

PRINT 'Identified duplicate contact emails: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' emails'

PRINT ''

-- =============================================
-- SECTION 8: DATA QUALITY REPORT
-- =============================================

PRINT '=========================================='
PRINT 'Generating data quality report...'
PRINT '=========================================='

-- Create comprehensive data quality report
IF OBJECT_ID('DATA_QUALITY_REPORT', 'U') IS NOT NULL DROP TABLE DATA_QUALITY_REPORT

CREATE TABLE DATA_QUALITY_REPORT (
    Entity VARCHAR(50),
    Metric VARCHAR(100),
    IssueCount INT,
    TotalRecords INT,
    PercentageImpacted DECIMAL(5,2)
)

-- Accounts without email or phone
INSERT INTO DATA_QUALITY_REPORT
SELECT 
    'Account' AS Entity,
    'Missing Contact Info (Email and Phone)' AS Metric,
    COUNT(*) AS IssueCount,
    (SELECT COUNT(*) FROM CUSTOMERS WHERE STATUS = 'A') AS TotalRecords,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CUSTOMERS WHERE STATUS = 'A') AS DECIMAL(5,2)) AS PercentageImpacted
FROM CUSTOMERS
WHERE STATUS = 'A'
  AND (EMAIL IS NULL OR EMAIL = '')
  AND (PHONE IS NULL OR PHONE = '')

-- Accounts without address
INSERT INTO DATA_QUALITY_REPORT
SELECT 
    'Account' AS Entity,
    'Missing Address' AS Metric,
    COUNT(*) AS IssueCount,
    (SELECT COUNT(*) FROM CUSTOMERS WHERE STATUS = 'A') AS TotalRecords,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CUSTOMERS WHERE STATUS = 'A') AS DECIMAL(5,2)) AS PercentageImpacted
FROM CUSTOMERS
WHERE STATUS = 'A'
  AND (ADDR1 IS NULL OR ADDR1 = '')

-- Contacts without parent account
INSERT INTO DATA_QUALITY_REPORT
SELECT 
    'Contact' AS Entity,
    'Missing Parent Account' AS Metric,
    COUNT(*) AS IssueCount,
    (SELECT COUNT(*) FROM CONTACTS WHERE STATUS = 'A') AS TotalRecords,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CONTACTS WHERE STATUS = 'A') AS DECIMAL(5,2)) AS PercentageImpacted
FROM CONTACTS
WHERE STATUS = 'A'
  AND (CUST_ID IS NULL OR CUST_ID = '')

-- Contacts without any contact method
INSERT INTO DATA_QUALITY_REPORT
SELECT 
    'Contact' AS Entity,
    'Missing Contact Method' AS Metric,
    COUNT(*) AS IssueCount,
    (SELECT COUNT(*) FROM CONTACTS WHERE STATUS = 'A') AS TotalRecords,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CONTACTS WHERE STATUS = 'A') AS DECIMAL(5,2)) AS PercentageImpacted
FROM CONTACTS
WHERE STATUS = 'A'
  AND (EMAIL IS NULL OR EMAIL = '')
  AND (PHONE_WORK IS NULL OR PHONE_WORK = '')
  AND (PHONE_MOBILE IS NULL OR PHONE_MOBILE = '')

-- Products without price
INSERT INTO DATA_QUALITY_REPORT
SELECT 
    'Product' AS Entity,
    'Missing or Zero Price' AS Metric,
    COUNT(*) AS IssueCount,
    (SELECT COUNT(*) FROM PRODUCTS WHERE IS_ACTIVE = 'Y') AS TotalRecords,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM PRODUCTS WHERE IS_ACTIVE = 'Y') AS DECIMAL(5,2)) AS PercentageImpacted
FROM PRODUCTS
WHERE IS_ACTIVE = 'Y'
  AND (PRICE IS NULL OR PRICE = 0)

-- Display report
SELECT * FROM DATA_QUALITY_REPORT
ORDER BY Entity, Metric

PRINT ''
PRINT 'Data quality report generated'

-- =============================================
-- SECTION 9: SUMMARY
-- =============================================

PRINT ''
PRINT '=========================================='
PRINT 'DATA CLEANSING COMPLETE'
PRINT '=========================================='
PRINT ''
PRINT 'NEXT STEPS:'
PRINT '1. Review DATA_QUALITY_REPORT table'
PRINT '2. Review DUPLICATE_ACCOUNTS_REPORT table'
PRINT '3. Review DUPLICATE_CONTACT_EMAILS table'
PRINT '4. Manually merge/resolve duplicates'
PRINT '5. Address remaining data quality issues'
PRINT '6. Re-run validation queries'
PRINT '7. Proceed with migration when quality is acceptable'
PRINT ''
PRINT 'BACKUP TABLES (for rollback):'
PRINT '- CUSTOMERS_BACKUP'
PRINT '- CONTACTS_BACKUP'
PRINT '- PRODUCTS_BACKUP'
PRINT ''
PRINT '=========================================='
