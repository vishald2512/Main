# Data Migration Runbook Template

## Document Control

| Item | Details |
|------|---------|
| **Document Title** | Data Migration Runbook - [System Name] |
| **Version** | 1.0 |
| **Last Updated** | [Date] |
| **Owner** | [Name, Role] |
| **Approved By** | [Name, Role, Date] |
| **Migration Date** | [Scheduled Date] |
| **Maintenance Window** | [Start Time] - [End Time] |

---

## Executive Summary

### Purpose
Brief description of the migration purpose and objectives.

### Scope
- **Systems In Scope**: [List]
- **Data In Scope**: [List]
- **Systems Out of Scope**: [List]

### Success Criteria
1. All data migrated successfully
2. Validation checks pass with >99.9% accuracy
3. Migration completed within maintenance window
4. No critical errors encountered
5. Business sign-off obtained

---

## Pre-Migration Checklist

### T-7 Days (One Week Before)

- [ ] **Communications**
  - [ ] Final communication sent to all stakeholders
  - [ ] Downtime notice posted
  - [ ] User community notified
  
- [ ] **Technical Preparation**
  - [ ] All code deployed to production
  - [ ] ETL scripts reviewed and tested
  - [ ] Validation scripts ready
  - [ ] Monitoring dashboard operational
  
- [ ] **Approvals**
  - [ ] Change management approval obtained
  - [ ] Business sign-off on migration plan
  - [ ] IT operations approval received
  
- [ ] **Team Readiness**
  - [ ] All team members confirmed available
  - [ ] Roles and responsibilities reviewed
  - [ ] War room location/bridge confirmed
  - [ ] Contact list distributed

### T-3 Days (Three Days Before)

- [ ] **Environment Validation**
  - [ ] Production environment validated
  - [ ] Network connectivity verified
  - [ ] Disk space checked (source and target)
  - [ ] Database connections tested
  
- [ ] **Backup Preparation**
  - [ ] Backup scripts tested
  - [ ] Backup storage validated
  - [ ] Restore procedures verified
  
- [ ] **Documentation**
  - [ ] Runbook reviewed by all team members
  - [ ] Rollback procedures validated
  - [ ] Contact escalation list confirmed
  - [ ] Known issues documented

### T-1 Day (Day Before)

- [ ] **Final Preparation**
  - [ ] Go/No-Go meeting conducted
  - [ ] Team readiness confirmed
  - [ ] War room setup completed
  - [ ] Monitoring tools configured
  
- [ ] **Final Validations**
  - [ ] Source systems healthy
  - [ ] Target systems ready
  - [ ] All scripts in place
  - [ ] Credentials verified
  
- [ ] **Communication**
  - [ ] Final reminder sent to users
  - [ ] Support team briefed
  - [ ] On-call schedule confirmed

### T-0 (Migration Day)

- [ ] **Pre-Migration Activities** (4 hours before)
  - [ ] Team assembled in war room
  - [ ] Systems health check completed
  - [ ] Communication channels active
  - [ ] Initial status update sent
  
- [ ] **Immediate Pre-Migration** (1 hour before)
  - [ ] Final backup initiated
  - [ ] User access disabled (if required)
  - [ ] Source systems frozen (if applicable)
  - [ ] Kickoff meeting conducted

---

## Migration Team

### Core Team

| Role | Name | Contact | Responsibilities |
|------|------|---------|------------------|
| Migration Lead | [Name] | [Phone/Email] | Overall coordination |
| Technical Lead | [Name] | [Phone/Email] | Technical decisions |
| Data Engineer 1 | [Name] | [Phone/Email] | ETL execution |
| Data Engineer 2 | [Name] | [Phone/Email] | ETL execution |
| QA Lead | [Name] | [Phone/Email] | Validation |
| DBA | [Name] | [Phone/Email] | Database operations |
| DevOps Engineer | [Name] | [Phone/Email] | Infrastructure support |
| Business Analyst | [Name] | [Phone/Email] | Business validation |

### Support Team

| Role | Name | Contact | Responsibilities |
|------|------|---------|------------------|
| Project Manager | [Name] | [Phone/Email] | Stakeholder communication |
| Network Engineer | [Name] | [Phone/Email] | Network issues |
| Security Engineer | [Name] | [Phone/Email] | Security/access issues |
| Application Support | [Name] | [Phone/Email] | Application issues |

### Escalation Contacts

| Level | Name | Role | Contact | Availability |
|-------|------|------|---------|--------------|
| Level 1 | [Name] | Technical Lead | [Phone] | On-site |
| Level 2 | [Name] | IT Manager | [Phone] | On-call |
| Level 3 | [Name] | Director | [Phone] | On-call |
| Level 4 | [Name] | VP/CIO | [Phone] | Emergency only |

---

## Detailed Migration Steps

### Phase 1: Pre-Migration Activities
**Duration**: 2 hours  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 1.1: Environment Validation
**Owner**: DevOps Engineer  
**Duration**: 30 minutes

**Actions**:
```bash
# Check disk space on source
ssh user@source-server "df -h"

# Check disk space on target
ssh user@target-server "df -h"

# Verify database connectivity
psql -h source-db -U user -c "SELECT 1"
psql -h target-db -U user -c "SELECT 1"

# Check ETL service status
systemctl status etl-service
```

**Success Criteria**:
- [ ] Disk space >30% free on all systems
- [ ] Database connections successful
- [ ] All services running

**Rollback**: N/A

---

#### Step 1.2: Create Pre-Migration Backups
**Owner**: DBA  
**Duration**: 60 minutes

**Actions**:
```bash
# Backup source database
pg_dump -h source-db -U user -Fc database > /backup/source_pre_migration_YYYYMMDD.dump

# Backup target database (if applicable)
pg_dump -h target-db -U user -Fc database > /backup/target_pre_migration_YYYYMMDD.dump

# Verify backup integrity
pg_restore -l /backup/source_pre_migration_YYYYMMDD.dump
```

**Success Criteria**:
- [ ] Backup files created successfully
- [ ] Backup integrity verified
- [ ] Backup size matches expectations

**Rollback**: N/A

---

#### Step 1.3: Freeze Source Systems (if applicable)
**Owner**: Migration Lead  
**Duration**: 15 minutes

**Actions**:
```bash
# Set source database to read-only
psql -h source-db -U user -c "ALTER DATABASE database SET default_transaction_read_only = on;"

# Verify read-only status
psql -h source-db -U user -c "SHOW default_transaction_read_only;"
```

**Success Criteria**:
- [ ] Source system in read-only mode
- [ ] Verification successful
- [ ] Stakeholders notified

**Rollback**:
```bash
# Remove read-only mode
psql -h source-db -U user -c "ALTER DATABASE database SET default_transaction_read_only = off;"
```

---

#### Step 1.4: Record Baseline Metrics
**Owner**: QA Lead  
**Duration**: 15 minutes

**Actions**:
```sql
-- Count records in source tables
SELECT 'table1' as table_name, COUNT(*) FROM source.table1
UNION ALL
SELECT 'table2', COUNT(*) FROM source.table2
UNION ALL
SELECT 'table3', COUNT(*) FROM source.table3;

-- Record checksums
SELECT MD5(string_agg(column_name::text, '')) FROM source.critical_table ORDER BY id;
```

**Success Criteria**:
- [ ] Record counts captured
- [ ] Checksums calculated
- [ ] Metrics logged to tracking spreadsheet

**Rollback**: N/A

---

### Phase 2: Data Extraction
**Duration**: 4 hours  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 2.1: Execute Extract Process
**Owner**: Data Engineer 1  
**Duration**: 4 hours

**Actions**:
```bash
# Start extraction process
cd /opt/migration/
./extract_all_data.sh --source-db source-db --output /data/extract/

# Monitor extraction progress
tail -f /var/log/migration/extract.log

# Check for errors
grep ERROR /var/log/migration/extract.log
```

**Success Criteria**:
- [ ] All extract jobs completed successfully
- [ ] No critical errors in logs
- [ ] Extract files created in expected location
- [ ] File sizes match expectations

**Rollback**: Stop extract process if critical errors occur
```bash
./stop_extract.sh
```

---

#### Step 2.2: Validate Extracted Data
**Owner**: QA Lead  
**Duration**: Parallel with 2.1

**Actions**:
```bash
# Validate row counts in extracted files
./validate_extract_counts.sh /data/extract/

# Check data quality
./validate_extract_quality.sh /data/extract/
```

**Success Criteria**:
- [ ] Row counts match source
- [ ] Data quality checks pass
- [ ] No corrupted files

**Rollback**: Re-run extraction if validation fails

---

### Phase 3: Data Transformation
**Duration**: 6 hours  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 3.1: Execute Transform Process
**Owner**: Data Engineer 2  
**Duration**: 6 hours

**Actions**:
```bash
# Start transformation process
./transform_all_data.sh --input /data/extract/ --output /data/transform/

# Monitor transformation progress
tail -f /var/log/migration/transform.log

# Check for errors
grep ERROR /var/log/migration/transform.log
```

**Success Criteria**:
- [ ] All transform jobs completed
- [ ] No critical errors
- [ ] Transformed data passes validation
- [ ] Business rules applied correctly

**Rollback**: Stop transformation and investigate errors
```bash
./stop_transform.sh
```

---

#### Step 3.2: Validate Transformed Data
**Owner**: QA Lead  
**Duration**: Parallel with 3.1

**Actions**:
```bash
# Validate transformations
./validate_transform.sh /data/transform/

# Check business rules
./validate_business_rules.sh /data/transform/
```

**Success Criteria**:
- [ ] Data quality checks pass
- [ ] Business rules validated
- [ ] Data types correct

**Rollback**: Fix transformation logic and re-run

---

### Phase 4: Data Load
**Duration**: 8 hours  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 4.1: Prepare Target Database
**Owner**: DBA  
**Duration**: 1 hour

**Actions**:
```bash
# Disable indexes and constraints (for performance)
./disable_indexes.sh target-db

# Disable triggers
./disable_triggers.sh target-db

# Set database for bulk loading
psql -h target-db -c "ALTER TABLE target.table1 SET (autovacuum_enabled = false);"
```

**Success Criteria**:
- [ ] Indexes disabled
- [ ] Constraints disabled
- [ ] Database optimized for bulk load

**Rollback**: Re-enable indexes and constraints

---

#### Step 4.2: Execute Load Process
**Owner**: Data Engineer 1 & 2  
**Duration**: 6 hours

**Actions**:
```bash
# Start load process
./load_all_data.sh --input /data/transform/ --target-db target-db

# Monitor load progress
tail -f /var/log/migration/load.log

# Monitor database performance
./monitor_db_performance.sh target-db
```

**Success Criteria**:
- [ ] All data loaded successfully
- [ ] No critical errors
- [ ] Load completed within timeframe
- [ ] Database performance acceptable

**Rollback**: Stop load and restore from backup
```bash
./stop_load.sh
./rollback_load.sh
```

---

#### Step 4.3: Re-enable Database Features
**Owner**: DBA  
**Duration**: 1 hour

**Actions**:
```bash
# Re-enable indexes
./enable_indexes.sh target-db

# Re-enable constraints
./enable_constraints.sh target-db

# Re-enable triggers
./enable_triggers.sh target-db

# Update statistics
psql -h target-db -c "ANALYZE;"
```

**Success Criteria**:
- [ ] All indexes rebuilt successfully
- [ ] All constraints enabled
- [ ] All triggers enabled
- [ ] Statistics updated

**Rollback**: Restore from backup if constraint violations

---

### Phase 5: Validation
**Duration**: 4 hours  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 5.1: Execute Automated Validation
**Owner**: QA Lead  
**Duration**: 2 hours

**Actions**:
```bash
# Run validation suite
./run_validation_suite.sh --source source-db --target target-db

# Generate reconciliation report
./generate_recon_report.sh > /reports/reconciliation_YYYYMMDD.html
```

**Success Criteria**:
- [ ] Row counts match (>99.99%)
- [ ] Data integrity checks pass
- [ ] Business rule validations pass
- [ ] Reconciliation report clean

**Rollback Trigger**: If validation fails >0.1% threshold

---

#### Step 5.2: Business Validation
**Owner**: Business Analyst  
**Duration**: 2 hours

**Actions**:
1. Execute business validation test cases
2. Verify critical business scenarios
3. Check data relationships
4. Validate calculated fields
5. Review sample records

**Success Criteria**:
- [ ] All business test cases pass
- [ ] Critical scenarios validated
- [ ] Business users approve data

**Rollback Trigger**: Critical business validation failures

---

#### Step 5.3: Performance Validation
**Owner**: Technical Lead  
**Duration**: Parallel with 5.1 & 5.2

**Actions**:
```bash
# Run performance test queries
./run_performance_tests.sh target-db

# Check query response times
./check_query_performance.sh target-db
```

**Success Criteria**:
- [ ] Query performance meets SLAs
- [ ] System response times acceptable
- [ ] No performance degradation

**Rollback Trigger**: Severe performance issues

---

### Phase 6: Cutover
**Duration**: 1 hour  
**Start Time**: [Time]  
**End Time**: [Time]

#### Step 6.1: Switch Applications to New Database
**Owner**: Application Support  
**Duration**: 30 minutes

**Actions**:
```bash
# Update application configuration
./update_app_config.sh --new-db target-db

# Restart applications
./restart_applications.sh

# Verify application connectivity
./test_app_connectivity.sh
```

**Success Criteria**:
- [ ] Application configuration updated
- [ ] Applications connected to new database
- [ ] Basic application functions working

**Rollback**:
```bash
./update_app_config.sh --new-db source-db
./restart_applications.sh
```

---

#### Step 6.2: Enable User Access
**Owner**: Migration Lead  
**Duration**: 15 minutes

**Actions**:
```bash
# Enable user access
./enable_user_access.sh

# Send communication to users
./send_notification.sh --template migration_complete
```

**Success Criteria**:
- [ ] User access enabled
- [ ] Users can log in
- [ ] Communication sent

**Rollback**: Disable access and revert

---

#### Step 6.3: Initial Production Monitoring
**Owner**: All Team  
**Duration**: 4 hours minimum

**Actions**:
1. Monitor application logs
2. Watch database performance
3. Track user activity
4. Respond to issues
5. Provide status updates

**Success Criteria**:
- [ ] No critical errors
- [ ] System stable
- [ ] Users working normally

---

## Post-Migration Activities

### Immediate (Same Day)

- [ ] **Status Update**
  - [ ] Send migration complete notification
  - [ ] Update stakeholders
  - [ ] Post status on communication channels
  
- [ ] **Monitoring**
  - [ ] Continue war room for 4-8 hours
  - [ ] Monitor for any issues
  - [ ] Log all observations
  
- [ ] **Documentation**
  - [ ] Complete migration log
  - [ ] Document any issues encountered
  - [ ] Record actual vs. planned timings

### Day 1-3 (Hypercare)

- [ ] **24/7 Support**
  - [ ] Dedicated support coverage
  - [ ] Quick response to issues
  - [ ] Daily status reports
  
- [ ] **Monitoring**
  - [ ] Enhanced monitoring active
  - [ ] Performance tracking
  - [ ] User feedback collection
  
- [ ] **Validation**
  - [ ] Additional business validation
  - [ ] Review reconciliation reports
  - [ ] Address any discrepancies

### Week 1

- [ ] **Review & Optimization**
  - [ ] Performance tuning as needed
  - [ ] Address any reported issues
  - [ ] Update documentation
  
- [ ] **Sign-off**
  - [ ] Obtain formal business sign-off
  - [ ] Complete post-migration checklist
  - [ ] Plan legacy system decommissioning

---

## Rollback Procedures

### Rollback Decision Criteria
Rollback should be initiated if:
1. Data validation failures exceed 0.1% threshold
2. Critical business process cannot be completed
3. System performance degrades beyond acceptable levels
4. Critical errors that cannot be resolved quickly
5. Business stakeholder determines data unacceptable

### Rollback Authority
- **Decision Maker**: Migration Lead + Executive Sponsor
- **Consultation Required**: Technical Lead, Business Owner
- **Communication**: Immediate notification to all stakeholders

### Rollback Steps

#### Rollback Step 1: Stop All Migration Activities
**Duration**: 15 minutes

```bash
# Stop all migration processes
./stop_all_migration_processes.sh

# Prevent any additional writes to target
./disable_target_db_writes.sh
```

---

#### Rollback Step 2: Restore Source System
**Duration**: 2 hours

```bash
# Re-enable source database (if it was disabled)
psql -h source-db -c "ALTER DATABASE database SET default_transaction_read_only = off;"

# Verify source database health
./verify_source_health.sh

# Enable applications to connect to source
./point_apps_to_source.sh
```

---

#### Rollback Step 3: Restore Target Database (if needed)
**Duration**: 4 hours

```bash
# Restore target database from backup
pg_restore -h target-db -U user -d database /backup/target_pre_migration_YYYYMMDD.dump

# Verify restore
./verify_restore.sh target-db
```

---

#### Rollback Step 4: Validate Source System
**Duration**: 1 hour

```bash
# Run health checks
./run_health_checks.sh source-db

# Verify application connectivity
./test_applications.sh

# Business validation
# [Manual business user testing]
```

---

#### Rollback Step 5: Communication & Documentation
**Duration**: 30 minutes

- [ ] Notify all stakeholders of rollback
- [ ] Communicate new migration timeline
- [ ] Document rollback reasons
- [ ] Schedule post-mortem meeting

---

## Communication Templates

### Migration Start Notification
```
Subject: [IMPORTANT] Data Migration In Progress - [System Name]

Dear Team,

The data migration for [System Name] has begun as scheduled.

Start Time: [Time]
Expected Duration: [Hours]
Expected Completion: [Time]

System Status: [System Name] is currently unavailable

We will provide updates every [X] hours.

Thank you for your patience.

[Migration Lead Name]
```

### Migration Complete Notification
```
Subject: [COMPLETED] Data Migration Successful - [System Name]

Dear Team,

The data migration for [System Name] has been completed successfully.

Completion Time: [Time]
System Status: [System Name] is now available

Please report any issues immediately to [contact email/phone].

Thank you for your patience during this migration.

[Migration Lead Name]
```

### Migration Issue Notification
```
Subject: [ALERT] Migration Issue - [System Name]

Dear Team,

We have encountered [brief description of issue] during the migration.

Current Status: [Status]
Impact: [Impact description]
Resolution: [Action being taken]
Updated Timeline: [If applicable]

We will provide another update in [X] hours.

[Migration Lead Name]
```

### Rollback Notification
```
Subject: [CRITICAL] Migration Rollback - [System Name]

Dear Team,

The migration for [System Name] is being rolled back.

Reason: [Brief explanation]
Current Status: [Status]
System Availability: [Availability status]
Next Steps: [Next steps]

We will provide updates every [X] hours.

[Migration Lead Name]
```

---

## Issue Log Template

| # | Time | Issue | Severity | Owner | Status | Resolution |
|---|------|-------|----------|-------|--------|------------|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |

**Severity Levels**:
- **Critical**: Migration failure, data loss, rollback required
- **High**: Significant delay, workaround required
- **Medium**: Minor delay, manageable issue
- **Low**: Informational, no impact

---

## Lessons Learned Template

### What Went Well
1.
2.
3.

### What Could Be Improved
1.
2.
3.

### Action Items for Future Migrations
1.
2.
3.

---

## Appendices

### Appendix A: Connection Details
```
Source Database:
- Host: [hostname]
- Port: [port]
- Database: [database]
- User: [username]
- Password: [stored in secret manager]

Target Database:
- Host: [hostname]
- Port: [port]
- Database: [database]
- User: [username]
- Password: [stored in secret manager]
```

### Appendix B: File Locations
```
Scripts: /opt/migration/scripts/
Logs: /var/log/migration/
Data: /data/migration/
Backups: /backup/migration/
Reports: /reports/migration/
```

### Appendix C: Key Metrics
```
Total Tables: [number]
Total Records: [number]
Total Data Size: [size]
Expected Duration: [hours]
Required Disk Space: [size]
```

### Appendix D: Dependencies
```
External Systems:
1. [System Name] - [Dependency description]
2. [System Name] - [Dependency description]

Upstream Systems:
1. [System Name] - [Impact description]

Downstream Systems:
1. [System Name] - [Impact description]
```

---

## Sign-off

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Migration Lead | | | |
| Technical Lead | | | |
| Business Owner | | | |
| IT Manager | | | |
| Executive Sponsor | | | |

---

**Document End**
