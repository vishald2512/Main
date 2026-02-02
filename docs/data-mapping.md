# Data Mapping Specifications

## Overview
This document provides detailed mapping specifications for migrating data from legacy systems to Dynamics 365. Each entity mapping includes source-to-target field mappings, transformation rules, and data validation requirements.

## Entity Migration Priority

### Priority 1: Critical (Must Complete Before Go-Live)
- Business Units
- Users
- Teams
- Security Roles
- Accounts
- Contacts
- Products

### Priority 2: High (Required for Operations)
- Opportunities
- Quotes
- Orders
- Invoices
- Cases
- Leads

### Priority 3: Medium (Important but Can Be Delayed)
- Activities (Emails, Phone Calls, Tasks)
- Notes and Attachments
- Marketing Lists
- Campaigns

### Priority 4: Low (Historical/Archive Data)
- Closed Opportunities (>2 years old)
- Archived Cases
- Old Activities

## Entity Mapping Details

### 1. Account (Customer)

#### Source System: Legacy CRM Database
**Source Table**: `CUSTOMERS`
**Target Entity**: `account`

#### Field Mappings

| Source Field | Target Field | Data Type | Transformation | Required | Notes |
|--------------|--------------|-----------|----------------|----------|-------|
| CUST_ID | accountnumber | String(100) | Direct | Yes | Primary identifier |
| CUST_NAME | name | String(160) | Trim, Title Case | Yes | Account name |
| ADDR1 | address1_line1 | String(250) | Trim | No | Street address |
| ADDR2 | address1_line2 | String(250) | Trim | No | Apt/Suite |
| CITY | address1_city | String(80) | Trim | No | City |
| STATE | address1_stateorprovince | String(50) | Lookup to state codes | No | State/Province |
| ZIP | address1_postalcode | String(20) | Format: XXXXX-XXXX | No | Postal code |
| COUNTRY | address1_country | String(80) | Lookup to country codes | No | Country |
| PHONE | telephone1 | String(50) | Format: +1-XXX-XXX-XXXX | No | Main phone |
| FAX | fax | String(50) | Format: +1-XXX-XXX-XXXX | No | Fax number |
| EMAIL | emailaddress1 | String(100) | Validate email format | No | Primary email |
| WEBSITE | websiteurl | String(200) | Add http:// if missing | No | Website |
| TYPE | customertypecode | OptionSet | Map: C→Competitor, P→Partner | No | Customer type |
| INDUSTRY | industrycode | OptionSet | Lookup mapping | No | Industry |
| REVENUE | revenue | Money | Convert to base currency | No | Annual revenue |
| EMPLOYEES | numberofemployees | Integer | Direct | No | Employee count |
| OWNER | ownerid | Lookup | Map to user GUID | Yes | Record owner |
| STATUS | statecode | OptionSet | A→0 (Active), I→1 (Inactive) | Yes | Record status |
| CREATED_DT | createdon | DateTime | Convert to UTC | No | Creation date |
| MODIFIED_DT | modifiedon | DateTime | Convert to UTC | No | Last modified |

#### Transformation Rules

```sql
-- Name Standardization
name = TRIM(UPPER(SUBSTRING(CUST_NAME, 1, 1)) + LOWER(SUBSTRING(CUST_NAME, 2, LEN(CUST_NAME))))

-- Phone Formatting
telephone1 = CASE 
    WHEN LEN(PHONE) = 10 THEN '+1-' + SUBSTRING(PHONE, 1, 3) + '-' + SUBSTRING(PHONE, 4, 3) + '-' + SUBSTRING(PHONE, 7, 4)
    ELSE PHONE
END

-- State Lookup
address1_stateorprovince = 
    CASE STATE
        WHEN 'CA' THEN 'California'
        WHEN 'NY' THEN 'New York'
        -- ... additional mappings
    END

-- Industry Code Mapping
industrycode = 
    CASE INDUSTRY
        WHEN 'TECH' THEN 1 -- Technology
        WHEN 'FIN' THEN 2 -- Financial Services
        WHEN 'MFG' THEN 3 -- Manufacturing
        -- ... additional mappings
    END
```

#### Validation Rules
- `name` must not be null or empty
- `accountnumber` must be unique
- `emailaddress1` must be valid email format
- `telephone1` must contain only digits and formatting characters
- `ownerid` must reference an active user
- Duplicate check on `name` + `address1_city`

---

### 2. Contact

#### Source System: Legacy CRM Database
**Source Table**: `CONTACTS`
**Target Entity**: `contact`

#### Field Mappings

| Source Field | Target Field | Data Type | Transformation | Required | Notes |
|--------------|--------------|-----------|----------------|----------|-------|
| CONTACT_ID | contactid | GUID | Generate new GUID | Yes | System field |
| FIRST_NAME | firstname | String(50) | Trim, Title Case | No | First name |
| LAST_NAME | lastname | String(50) | Trim, Title Case | Yes | Last name |
| MIDDLE_NAME | middlename | String(50) | Trim | No | Middle name |
| JOB_TITLE | jobtitle | String(100) | Trim | No | Job title |
| EMAIL | emailaddress1 | String(100) | Validate email | No | Primary email |
| PHONE_WORK | telephone1 | String(50) | Format phone | No | Work phone |
| PHONE_MOBILE | mobilephone | String(50) | Format phone | No | Mobile phone |
| CUST_ID | parentcustomerid | Lookup | Lookup account GUID | Yes | Parent account |
| OWNER | ownerid | Lookup | Map to user GUID | Yes | Record owner |
| STATUS | statecode | OptionSet | A→0, I→1 | Yes | Record status |
| BIRTHDATE | birthdate | Date | Convert to UTC | No | Date of birth |
| GENDER | gendercode | OptionSet | M→1, F→2 | No | Gender |
| PREFERRED_CONTACT | preferredcontactmethodcode | OptionSet | Map method | No | Contact preference |

#### Transformation Rules
```sql
-- Full Name Construction
fullname = TRIM(firstname + ' ' + middlename + ' ' + lastname)

-- Email Validation
IF emailaddress1 NOT LIKE '%@%.%' THEN emailaddress1 = NULL

-- Phone Standardization (same as Account)
```

#### Validation Rules
- `lastname` must not be null
- `parentcustomerid` must reference a valid account
- `emailaddress1` must be unique if not null
- At least one contact method (email or phone) should be provided

---

### 3. Product

#### Source System: ERP System
**Source Table**: `PRODUCTS`
**Target Entity**: `product`

#### Field Mappings

| Source Field | Target Field | Data Type | Transformation | Required | Notes |
|--------------|--------------|-----------|----------------|----------|-------|
| PROD_ID | productnumber | String(100) | Direct | Yes | Product SKU |
| PROD_NAME | name | String(100) | Trim | Yes | Product name |
| DESCRIPTION | description | Memo | Trim | No | Full description |
| CATEGORY | productstructure | OptionSet | Map category | Yes | Product/Family/Kit |
| UNIT | defaultuomid | Lookup | Lookup UOM GUID | Yes | Unit of measure |
| PRICE | price | Money | Convert currency | Yes | List price |
| COST | currentcost | Money | Convert currency | No | Cost |
| QTY_AVAIL | quantityonhand | Decimal | Direct | No | Available quantity |
| VENDOR_ID | vendorid | Lookup | Lookup supplier | No | Primary vendor |
| IS_ACTIVE | statecode | OptionSet | Y→0, N→1 | Yes | Active/Inactive |

#### Transformation Rules
```sql
-- Price Level Assignment
pricelevelid = [Default Price List GUID]

-- Product Structure
productstructure = 
    CASE CATEGORY
        WHEN 'PRODUCT' THEN 1
        WHEN 'BUNDLE' THEN 2
        WHEN 'KIT' THEN 3
        ELSE 1
    END
```

---

### 4. Opportunity

#### Source System: Legacy CRM
**Source Table**: `OPPORTUNITIES`
**Target Entity**: `opportunity`

#### Field Mappings

| Source Field | Target Field | Data Type | Transformation | Required | Notes |
|--------------|--------------|-----------|----------------|----------|-------|
| OPP_ID | msdyn_opportunityid | String(100) | Direct | No | Legacy ID |
| OPP_NAME | name | String(300) | Trim | Yes | Opportunity name |
| CUST_ID | customerid | Lookup | Lookup account GUID | Yes | Customer |
| AMOUNT | estimatedvalue | Money | Convert currency | No | Estimated value |
| CLOSE_DATE | estimatedclosedate | Date | Convert to UTC | Yes | Expected close |
| PROBABILITY | closeprobability | Integer | Direct (0-100) | No | Win probability |
| STAGE | salesstagecode | OptionSet | Map stage | Yes | Sales stage |
| STATUS | statecode | OptionSet | Map status | Yes | Open/Won/Lost |
| OWNER | ownerid | Lookup | Map user GUID | Yes | Owner |
| SOURCE | msdyn_ordertype | OptionSet | Map source | No | Lead source |

#### Transformation Rules
```sql
-- Sales Stage Mapping
salesstagecode = 
    CASE STAGE
        WHEN 'QUALIFY' THEN 1
        WHEN 'DEVELOP' THEN 2
        WHEN 'PROPOSE' THEN 3
        WHEN 'CLOSE' THEN 4
        ELSE 1
    END

-- Status Mapping
statecode = 
    CASE STATUS
        WHEN 'OPEN' THEN 0
        WHEN 'WON' THEN 1
        WHEN 'LOST' THEN 2
        ELSE 0
    END
```

---

### 5. Case (Incident)

#### Source System: Support System
**Source Table**: `TICKETS`
**Target Entity**: `incident`

#### Field Mappings

| Source Field | Target Field | Data Type | Transformation | Required | Notes |
|--------------|--------------|-----------|----------------|----------|-------|
| TICKET_ID | ticketnumber | String(100) | Direct | Yes | Case number |
| SUBJECT | title | String(200) | Trim | Yes | Case title |
| DESCRIPTION | description | Memo | Trim | No | Case description |
| CUST_ID | customerid | Lookup | Lookup account/contact | Yes | Customer |
| PRIORITY | prioritycode | OptionSet | Map priority | No | Priority level |
| SEVERITY | severitycode | OptionSet | Map severity | No | Severity level |
| STATUS | statecode | OptionSet | Map status | Yes | Case status |
| CATEGORY | casetypecode | OptionSet | Map type | No | Case type |
| OWNER | ownerid | Lookup | Map user GUID | Yes | Case owner |
| CREATED_DT | createdon | DateTime | Convert UTC | No | Created date |
| RESOLVED_DT | msdyn_resolveby | DateTime | Convert UTC | No | Resolved date |

---

## Lookup Reference Data

### Users
- Source: Active Directory / Legacy System Users
- Matching: Email address or Employee ID
- Default Owner: System Administrator (if not found)

### Business Units
- Source: Organizational structure
- Create before user migration
- Parent-child hierarchy must be preserved

### Currencies
- Source: Finance system
- Must include exchange rates
- Base currency: USD (configure as needed)

### Price Lists
- Source: ERP system
- Create default price list first
- Associate products after migration

---

## Special Considerations

### Many-to-Many Relationships
- Marketing List Members
- Team Membership
- Connection Roles
- Migrate after both parent entities are migrated

### Parent-Child Hierarchies
- Accounts (parent accounts)
- Cases (parent cases)
- Requires multiple passes to establish hierarchy

### Custom Entities
- Document custom entity mappings separately
- Include plugin and workflow dependencies
- Test thoroughly in UAT environment

---

## Data Volume Estimates

| Entity | Source Count | Expected Target Count | Notes |
|--------|-------------|----------------------|-------|
| Accounts | 45,000 | 42,000 | ~3,000 duplicates to merge |
| Contacts | 120,000 | 115,000 | ~5,000 duplicates |
| Products | 8,500 | 8,500 | All active products |
| Opportunities | 35,000 | 35,000 | Last 3 years |
| Cases | 150,000 | 75,000 | Last 2 years only |
| Activities | 500,000 | 250,000 | Last 1 year only |

---

## Next Steps
1. Validate mapping specifications with business SMEs
2. Develop transformation scripts/packages
3. Create validation queries for each entity
4. Set up test data in UAT environment
5. Execute initial migration test
