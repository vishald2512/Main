# Rollback & Contingency Plan

## Overview
This document outlines the rollback procedures, contingency plans, and risk mitigation strategies for the D365 data migration project. It provides step-by-step procedures for handling various failure scenarios and ensures business continuity.

## Rollback Strategy

### Rollback Decision Criteria

A rollback will be initiated if ANY of the following conditions occur:

#### Critical Criteria (Immediate Rollback)
- Data loss > 1% of any critical entity
- Data corruption detected in financial records
- System security breach or vulnerability
- Complete system unavailability > 4 hours
- Unable to execute core business processes
- Critical data accuracy < 95%
- Project sponsor decision

#### Major Criteria (Rollback Consideration)
- Data accuracy < 99% across multiple entities
- Performance degradation > 50% vs. baseline
- > 10 critical defects identified
- Key integration failures
- Inability to process orders/invoices
- User acceptance failure

### Rollback Authorization

**Authority Levels:**

| Trigger | Decision Maker | Consultation Required | Timeline |
|---------|----------------|----------------------|----------|
| Critical criteria | Project Sponsor | CTO, Business Leads | Immediate |
| Major criteria | Steering Committee | Project Team | 2-hour window |
| Minor issues | Migration Lead | Technical Team | Continue with fixes |

---

## Pre-Migration Safeguards

### 1. Backup Strategy

#### Source System Backup

**Timing**: Friday evening before cutover
**Frequency**: Full backup
**Retention**: 90 days
**Storage**: On-premise + Azure backup

```bash
# Source database full backup
BACKUP DATABASE [LegacyCRM]
TO DISK = 'E:\Backups\LegacyCRM_PreMigration_20260131.bak'
WITH COMPRESSION, CHECKSUM, STATS = 10

# Verify backup
RESTORE VERIFYONLY 
FROM DISK = 'E:\Backups\LegacyCRM_PreMigration_20260131.bak'
```

**Validation Checklist:**
- [ ] Backup completed successfully
- [ ] Backup verified and tested
- [ ] Backup size validated
- [ ] Backup copied to Azure storage
- [ ] Recovery test executed
- [ ] Restore time documented (< 2 hours)

#### D365 Environment Backup

**Timing**: Immediately before production migration
**Method**: D365 backup service + manual export

```powershell
# Export D365 instance
Export-CrmInstance `
  -InstanceName "prod-d365" `
  -BackupLabel "PreMigration_20260131" `
  -Notes "Pre-migration baseline backup"

# Verify backup
Get-CrmInstanceBackups -InstanceName "prod-d365"
```

**Validation Checklist:**
- [ ] D365 backup created
- [ ] Backup includes all customizations
- [ ] Solutions exported
- [ ] Security roles exported
- [ ] Configuration data exported
- [ ] Restore tested in DEV

#### File Storage Backup

**Scope**: Attachments, documents, images
**Method**: Azure Blob Storage snapshot
**Retention**: 90 days

```bash
# Create blob snapshot
az storage blob snapshot \
  --account-name d365storage \
  --container-name attachments \
  --name "*" \
  --snapshot-label "pre-migration-20260131"
```

### 2. System Freeze

#### Source System Freeze Procedure

**Timing**: Friday 6:00 PM before cutover

**Steps:**
1. Communicate freeze to all users (email/notification)
2. Disable user logins except admin accounts
3. Stop all scheduled jobs and interfaces
4. Set application to read-only mode
5. Display maintenance message
6. Verify no active user sessions

**Freeze Validation:**
```sql
-- Check for active connections
SELECT 
    session_id,
    login_name,
    host_name,
    program_name,
    login_time,
    last_request_start_time
FROM sys.dm_exec_sessions
WHERE is_user_process = 1
  AND login_name != 'sa'
```

**Communication Template:**
```
Subject: URGENT - System Freeze for D365 Migration

The legacy CRM system is now frozen for the D365 migration.

EFFECTIVE: Friday, January 31, 2025 at 6:00 PM
DURATION: Until Monday, February 3, 2025 at 8:00 AM

Actions:
- No data entry allowed
- Read-only access for emergencies only
- Contact [Migration Team] for urgent needs

Thank you for your cooperation.
```

---

## Rollback Procedures

### Rollback Scenario 1: Pre-Migration Failure (Before Data Load)

**Trigger**: Issues discovered before actual data load begins
**Impact**: Low (no production data affected)
**Recovery Time**: 1-2 hours

#### Procedure

1. **Immediate Actions** (0-15 min)
   - Stop all migration processes
   - Preserve logs and error messages
   - Notify project sponsor and steering committee
   - Convene emergency meeting

2. **Assessment** (15-45 min)
   - Review error logs
   - Identify root cause
   - Assess impact to timeline
   - Determine fix complexity
   - Make go/no-go decision

3. **Options**
   
   **Option A: Fix and Continue** (if fix < 4 hours)
   - Implement fix in migration scripts
   - Re-test in UAT
   - Re-execute migration
   - Continue with cutover
   
   **Option B: Abort and Reschedule**
   - Document issues
   - Unfreeze source system
   - Notify users
   - Schedule new cutover date

4. **Communication** (immediate)
   - Update project team (all)
   - Update business stakeholders
   - Update end users
   - Document lessons learned

---

### Rollback Scenario 2: Mid-Migration Failure (During Data Load)

**Trigger**: Critical failure during data migration
**Impact**: Medium (partial data loaded)
**Recovery Time**: 2-4 hours

#### Procedure

1. **Immediate Actions** (0-15 min)
   - **STOP** all running migration jobs immediately
   - Take snapshot of current state
   - Preserve all logs and error files
   - Lock D365 environment (no user access)
   - Convene war room

2. **Damage Assessment** (15-60 min)
   ```sql
   -- Assess what was migrated
   SELECT 
       'Account' AS Entity,
       COUNT(*) AS MigratedCount,
       MAX(createdon) AS LastMigration
   FROM account
   WHERE createdon >= '2026-01-31'
   
   UNION ALL
   
   SELECT 
       'Contact' AS Entity,
       COUNT(*) AS MigratedCount,
       MAX(createdon) AS LastMigration
   FROM contact
   WHERE createdon >= '2026-01-31'
   
   -- Continue for all entities
   ```
   
   - Document what was successfully migrated
   - Identify incomplete entities
   - Check for data corruption
   - Assess referential integrity

3. **Decision Point** (60-90 min)
   
   **Option A: Fix and Resume** (if fix < 2 hours)
   - Keep already-migrated data
   - Fix the issue
   - Resume from point of failure
   - Complete remaining entities
   - Validation testing
   
   **Option B: Partial Rollback**
   - Keep successfully migrated entities
   - Rollback failed entity only
   - Fix and re-migrate failed entity
   - Complete migration
   
   **Option C: Full Rollback**
   - Delete ALL migrated data
   - Restore D365 to baseline
   - Unfreeze source system
   - Reschedule migration

4. **Rollback Execution** (if Option C chosen)
   ```sql
   -- Delete migrated records (in order)
   DELETE FROM activitypointer WHERE createdon >= '2026-01-31'
   DELETE FROM opportunityproduct WHERE createdon >= '2026-01-31'
   DELETE FROM opportunity WHERE createdon >= '2026-01-31'
   DELETE FROM incident WHERE createdon >= '2026-01-31'
   DELETE FROM contact WHERE createdon >= '2026-01-31'
   DELETE FROM account WHERE createdon >= '2026-01-31'
   -- Continue for all entities in reverse dependency order
   ```
   
   - Verify deletion
   - Restore from backup if needed
   - Validate system integrity
   - Test core functionality

---

### Rollback Scenario 3: Post-Migration Failure (After Go-Live)

**Trigger**: Critical issues discovered after go-live decision
**Impact**: High (users may have entered new data)
**Recovery Time**: 4-8 hours

#### Procedure

1. **Immediate Actions** (0-15 min)
   - **FREEZE** D365 immediately (read-only)
   - Prevent new data entry
   - Notify all users
   - Activate war room
   - Notify executives

2. **New Data Assessment** (15-45 min)
   ```sql
   -- Identify post-go-live data
   SELECT 
       'Account' AS Entity,
       COUNT(*) AS NewRecords
   FROM account
   WHERE createdon > '2026-02-03 08:00:00' -- Go-live time
   
   UNION ALL
   
   SELECT 
       'Opportunity' AS Entity,
       COUNT(*) AS NewRecords
   FROM opportunity
   WHERE createdon > '2026-02-03 08:00:00'
   
   -- Continue for all entities
   ```
   
   - **CRITICAL**: Capture all new/modified data
   - Export new records to CSV
   - Document user-entered data
   - Identify affected users

3. **Rollback Decision** (45-120 min)
   
   **Factors to Consider:**
   - Severity of issues
   - Amount of new data entered
   - Business impact of rollback
   - Time to fix issues
   - User impact
   
   **Decision Matrix:**
   | New Data Volume | Issue Severity | Recommendation |
   |----------------|----------------|----------------|
   | < 100 records | Critical | Rollback + manual re-entry |
   | < 100 records | High | Fix forward |
   | > 100 records | Critical | Fix forward (no rollback) |
   | > 100 records | High | Fix forward |

4. **Rollback Execution** (if approved)
   
   **Step 1: Preserve New Data** (30-60 min)
   ```sql
   -- Export all post-go-live data
   SELECT * INTO PostGoLive_Account_Backup
   FROM account
   WHERE createdon > '2026-02-03 08:00:00'
   
   -- Repeat for all entities
   -- Export to CSV for manual re-entry
   ```
   
   **Step 2: Restore Source System** (1-2 hours)
   ```bash
   # Restore source database
   RESTORE DATABASE [LegacyCRM]
   FROM DISK = 'E:\Backups\LegacyCRM_PreMigration_20260131.bak'
   WITH REPLACE, RECOVERY
   ```
   
   **Step 3: Clear D365** (1-2 hours)
   - Delete all migrated records
   - OR restore D365 from pre-migration backup
   - Validate empty state
   
   **Step 4: Restore Source Access** (30 min)
   - Enable user logins
   - Start scheduled jobs
   - Test core functionality
   - Notify users system is available
   
   **Step 5: Data Re-entry** (varies)
   - Distribute exported data to users
   - Users manually re-enter post-go-live data
   - Validate re-entered data
   - Provide support

5. **Post-Rollback Activities**
   - Root cause analysis
   - Fix identified issues
   - Re-test in UAT
   - Schedule new migration
   - Update procedures
   - Lessons learned session

---

## Contingency Plans

### Contingency 1: Extended Downtime

**Scenario**: Migration takes longer than planned (> 24 hours)

#### Response Plan

**Communication Strategy:**
- Hourly updates to stakeholders
- User notification every 2 hours
- Executive briefing every 4 hours

**Business Continuity:**
- Activate manual processes
  - Paper-based order taking
  - Email-based case logging
  - Spreadsheet tracking
- Identify critical vs. deferrable work
- Assign manual process coordinators

**Technical Actions:**
- Parallel processing where possible
- Add migration resources
- Optimize slow queries
- Skip non-critical entities
- Defer historical data

**Decision Points:**
| Elapsed Time | Action |
|--------------|--------|
| 24 hours | Assessment meeting |
| 30 hours | Consider partial rollback |
| 36 hours | Executive decision required |
| 48 hours | Mandatory rollback consideration |

---

### Contingency 2: Data Quality Issues

**Scenario**: Significant data quality issues discovered during/after migration

#### Response Plan

**Severity Assessment:**

**Critical (> 5% of records affected)**
- Immediate freeze
- Rollback consideration
- Root cause analysis
- Fix and re-migrate

**High (1-5% of records affected)**
- Continue with migration
- Tag affected records
- Post-migration data cleansing
- User communication

**Medium (< 1% of records affected)**
- Continue with migration
- Create cleanup tasks
- Post-migration correction
- User training

**Data Cleansing Approach:**
```sql
-- Identify quality issues
SELECT 
    accountid,
    name,
    'Missing Email' AS Issue
FROM account
WHERE emailaddress1 IS NULL
  AND telephone1 IS NULL

-- Tag for cleanup
UPDATE account
SET description = 'DATA QUALITY: Missing contact info'
WHERE emailaddress1 IS NULL
  AND telephone1 IS NULL

-- Create task list for manual cleanup
```

---

### Contingency 3: Integration Failures

**Scenario**: Third-party integrations fail to connect to D365

#### Response Plan

**Immediate Actions:**
- Isolate integration issue
- Test integration connectivity
- Review authentication
- Check firewall rules
- Validate API endpoints

**Workarounds:**
| Integration | Manual Workaround | Duration |
|-------------|-------------------|----------|
| Email integration | Forward emails manually | 1-2 days |
| ERP integration | Manual data entry | 3-5 days |
| Payment gateway | Phone/email processing | 1-2 days |
| Marketing automation | Export/import CSV | Ongoing |

**Technical Resolution:**
- Engage integration vendor
- Review connection strings
- Update certificates if needed
- Reconfigure plugins
- Test in isolation

---

### Contingency 4: Performance Issues

**Scenario**: D365 system performance significantly degraded

#### Response Plan

**Performance Triage:**

**Step 1: Identify Bottleneck**
- Database queries
- Custom plugins
- Workflows
- JavaScript
- Network latency

**Step 2: Quick Fixes**
```sql
-- Rebuild indexes
ALTER INDEX ALL ON account REBUILD

-- Update statistics
UPDATE STATISTICS account WITH FULLSCAN

-- Identify slow queries
SELECT TOP 10
    total_worker_time/execution_count AS AvgCPU,
    total_elapsed_time/execution_count AS AvgDuration,
    execution_count,
    SUBSTRING(text, 1, 200) AS QueryText
FROM sys.dm_exec_query_stats
CROSS APPLY sys.dm_exec_sql_text(sql_handle)
ORDER BY AvgDuration DESC
```

**Step 3: Temporary Mitigations**
- Disable non-critical workflows
- Disable non-critical plugins
- Reduce audit logging
- Increase Azure resources
- Add read replicas

**Step 4: Long-term Solutions**
- Query optimization
- Plugin optimization
- Implement caching
- Archive old data
- Optimize indexes

---

### Contingency 5: Key Personnel Unavailable

**Scenario**: Critical team members unavailable during migration

#### Backup Resources

| Primary Role | Primary Resource | Backup #1 | Backup #2 | External Vendor |
|--------------|------------------|-----------|-----------|-----------------|
| Migration Lead | [Name] | [Name] | [Name] | [Vendor contact] |
| Data Engineer | [Name] | [Name] | [Name] | [Vendor contact] |
| D365 Admin | [Name] | [Name] | [Name] | Microsoft Support |
| QA Lead | [Name] | [Name] | [Name] | - |
| DBA | [Name] | [Name] | [Name] | [Vendor contact] |

#### Knowledge Transfer Requirements
- All procedures documented
- All scripts in version control
- All credentials in password vault
- Emergency contacts list
- Vendor support contracts active

---

## Emergency Contact List

### Internal Contacts

| Role | Name | Phone | Email | Escalation |
|------|------|-------|-------|------------|
| Project Sponsor | [TBD] | +1-XXX-XXX-XXXX | [email] | Executive Team |
| Migration Lead | [TBD] | +1-XXX-XXX-XXXX | [email] | Project Sponsor |
| Technical Lead | [TBD] | +1-XXX-XXX-XXXX | [email] | CTO |
| Data Architect | [TBD] | +1-XXX-XXX-XXXX | [email] | Technical Lead |
| QA Lead | [TBD] | +1-XXX-XXX-XXXX | [email] | Migration Lead |
| IT Operations | [TBD] | +1-XXX-XXX-XXXX | [email] | CIO |
| DBA | [TBD] | +1-XXX-XXX-XXXX | [email] | IT Operations |

### External Contacts

| Vendor | Service | Contact | Phone | SLA |
|--------|---------|---------|-------|-----|
| Microsoft | D365 Support | [Portal] | +1-800-XXX-XXXX | 24/7, 1-hour response |
| [SI Partner] | Implementation | [Name] | +1-XXX-XXX-XXXX | 24/7 during cutover |
| Azure Support | Infrastructure | [Portal] | +1-800-XXX-XXXX | 24/7, 1-hour response |
| [Data Vendor] | Migration tools | [Name] | +1-XXX-XXX-XXXX | Business hours |

---

## Post-Rollback Procedures

### Immediate Post-Rollback (0-4 hours)

1. **System Validation**
   - [ ] Source system operational
   - [ ] All users can log in
   - [ ] Core business processes work
   - [ ] Data integrity verified
   - [ ] Scheduled jobs running

2. **Communication**
   - [ ] All-hands notification sent
   - [ ] User training scheduled (if needed)
   - [ ] Executive update provided
   - [ ] Customer communication (if needed)

3. **Data Reconciliation**
   - [ ] Identify lost post-go-live data
   - [ ] Plan for data re-entry
   - [ ] Assign re-entry resources
   - [ ] Track re-entry progress

### Short-term Post-Rollback (1-5 days)

1. **Root Cause Analysis**
   - Assemble RCA team
   - Review all logs and evidence
   - Identify primary cause
   - Identify contributing factors
   - Document findings

2. **Corrective Actions**
   - Develop fix plan
   - Assign ownership
   - Set target dates
   - Test fixes thoroughly
   - Update procedures

3. **Re-planning**
   - Assess timeline impact
   - Identify new migration date
   - Update project plan
   - Re-schedule resources
   - Communicate new timeline

### Long-term Post-Rollback (1-4 weeks)

1. **Lessons Learned**
   - Conduct lessons learned session
   - Document what went wrong
   - Document what went right
   - Identify improvements
   - Update runbooks

2. **Re-test and Prepare**
   - Execute additional mock migrations
   - Validate all fixes
   - Re-train team if needed
   - Update documentation
   - Conduct readiness review

3. **Next Attempt**
   - Confirm new cutover date
   - Re-engage stakeholders
   - Execute pre-migration checklist
   - Apply lessons learned
   - Execute migration

---

## Risk Register

### Critical Risks

| Risk ID | Risk Description | Likelihood | Impact | Mitigation | Contingency |
|---------|-----------------|------------|--------|------------|-------------|
| R-001 | Data loss during migration | Low | Critical | Multiple backups, validation | Rollback from backup |
| R-002 | Extended downtime | Medium | High | Mock migrations, optimization | Manual processes |
| R-003 | Integration failures | Medium | High | Pre-testing, vendor engagement | Manual workarounds |
| R-004 | Performance degradation | Medium | High | Load testing, optimization | Resource scaling |
| R-005 | Key personnel unavailable | Low | High | Backup resources, documentation | Vendor support |
| R-006 | Data quality issues | High | Medium | Pre-cleansing, validation | Post-migration cleanup |
| R-007 | User resistance | Medium | Medium | Training, change management | Extended support |
| R-008 | Scope creep | High | Medium | Change control, governance | Defer non-critical items |

---

## Success Metrics for Rollback

Even in rollback scenarios, we measure success:

### Rollback Effectiveness
- Rollback execution time < 4 hours
- Zero data loss from rollback
- Source system fully operational post-rollback
- All users able to resume work
- Post-go-live data preserved and recovered

### Communication Effectiveness
- All stakeholders notified within 15 minutes
- User communication within 30 minutes
- Executive briefing within 1 hour
- Post-mortem within 48 hours

### Learning Effectiveness
- Root cause identified
- Corrective actions implemented
- Successful re-migration
- Zero repeat issues

---

## Appendices

### Appendix A: Rollback Scripts

Located in: `/workspace/scripts/rollback/`

- `rollback_step1_freeze_system.sql`
- `rollback_step2_preserve_data.ps1`
- `rollback_step3_delete_migrated_data.sql`
- `rollback_step4_restore_backup.sql`
- `rollback_step5_validate_system.sql`

### Appendix B: Emergency Runbooks

Located in: `/workspace/docs/runbooks/`

- Emergency Rollback Runbook
- Data Recovery Procedures
- System Restore Procedures
- Communication Templates

### Appendix C: Validation Checklists

Located in: `/workspace/templates/`

- Pre-migration validation checklist
- Post-migration validation checklist
- Rollback validation checklist
- System health checklist

---

## Approval

This Rollback & Contingency Plan must be approved before proceeding with production migration.

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Project Sponsor | | | |
| Migration Lead | | | |
| IT Director | | | |
| Business Lead | | | |

**Approved**: _______________  
**Date**: _______________
