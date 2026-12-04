# Migration Execution Plan

## Overview
This document outlines the detailed execution plan for the D365 data migration, including timeline, activities, responsibilities, and success criteria for each phase.

## Project Timeline

### Phase 0: Preparation & Setup (Weeks 1-2)

#### Week 1: Environment Setup
**Duration**: 5 business days
**Status**: Not Started

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Provision D365 environments (DEV, UAT, PROD) | IT Infrastructure | 2 days | - | Environments ready |
| Configure Azure Data Factory / SSIS | Technical Lead | 3 days | Environments | ADF/SSIS setup |
| Set up source system access | Data Admin | 1 day | - | Read-only credentials |
| Install migration tools | Technical Team | 2 days | Environments | Tools configured |
| Create migration databases | DBA | 1 day | Environments | Staging DB ready |

#### Week 2: Data Discovery & Analysis
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract data profiling reports | Data Analyst | 2 days | Source access | Data profile report |
| Identify data quality issues | Data Quality Mgr | 3 days | Profiling | DQ issue log |
| Finalize entity priorities | Business SMEs | 2 days | - | Priority matrix |
| Complete data mapping specs | Data Architect | 3 days | Data profiling | Mapping document |
| Develop transformation rules | Technical Lead | 3 days | Mapping specs | Transformation logic |

---

### Phase 1: Foundation Data Migration (Weeks 3-4)

#### Week 3: Configuration & Master Data
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Create business units | System Admin | 1 day | D365 setup | BUs created |
| Configure security roles | Security Admin | 2 days | BUs | Roles configured |
| Migrate users | System Admin | 1 day | AD sync | Users migrated |
| Create teams | System Admin | 1 day | Users | Teams created |
| Set up currencies & exchange rates | Finance Admin | 1 day | - | Currencies active |
| Configure price lists | Sales Admin | 1 day | Currencies | Price lists ready |

**Migration Method**: Manual + PowerShell scripts
**Expected Volume**: ~500 records
**Success Criteria**: 
- All users can log in
- Security roles applied correctly
- No errors in audit logs

#### Week 4: Reference Data
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Migrate territories | Sales Admin | 1 day | BUs | Territories created |
| Migrate product categories | Product Owner | 1 day | - | Categories ready |
| Migrate units of measure | Product Owner | 1 day | - | UOMs configured |
| Migrate custom picklist values | System Admin | 2 days | - | Picklists updated |
| Create lookup data | Data Team | 2 days | - | Reference tables ready |

---

### Phase 2: Master Data Migration (Weeks 5-7)

#### Week 5: Account Migration
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract account data | Data Engineer | 1 day | Source access | Account extract |
| Cleanse & deduplicate accounts | Data Quality Team | 2 days | Extract | Clean data file |
| Transform account data | Data Engineer | 1 day | Mapping specs | Transformed file |
| Load accounts to DEV | Migration Lead | 1 day | Transformed data | Accounts in DEV |
| Validate account migration | QA Team | 2 days | DEV load | Validation report |
| Fix issues & reload | Data Team | 2 days | Validation | Issues resolved |
| Load accounts to UAT | Migration Lead | 1 day | DEV success | Accounts in UAT |

**Migration Method**: Azure Data Factory + Data Flows
**Expected Volume**: ~42,000 accounts
**Batch Size**: 5,000 records per batch
**Success Criteria**: 
- >99% data accuracy
- All lookups resolved
- No duplicate accounts
- Validation queries pass

#### Week 6: Contact & Product Migration
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract contact data | Data Engineer | 1 day | Accounts loaded | Contact extract |
| Cleanse contact data | Data Quality Team | 2 days | Extract | Clean contacts |
| Load contacts to UAT | Migration Lead | 1 day | Clean data | Contacts loaded |
| Validate contacts | QA Team | 1 day | Load complete | Validation report |
| Extract product data | Data Engineer | 1 day | Price lists | Product extract |
| Transform & load products | Data Engineer | 2 days | Extract | Products loaded |
| Validate products | QA Team | 1 day | Load complete | Validation report |

**Migration Method**: 
- Contacts: SSIS package
- Products: Data Import Wizard

**Expected Volume**: 
- Contacts: ~115,000
- Products: ~8,500

#### Week 7: Integration & Validation
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Test account-contact relationships | QA Team | 2 days | Both loaded | Test report |
| Test product pricing | QA Team | 1 day | Products loaded | Pricing validation |
| Run data validation scripts | Data Team | 2 days | All loaded | Validation results |
| User acceptance testing | Business SMEs | 3 days | Validation pass | UAT sign-off |
| Fix critical issues | Development Team | 2 days | UAT feedback | Issues resolved |

---

### Phase 3: Transactional Data Migration (Weeks 8-10)

#### Week 8: Opportunity Migration
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract opportunities | Data Engineer | 1 day | Accounts loaded | Opp extract |
| Extract opportunity products | Data Engineer | 1 day | Products loaded | Opp products |
| Transform opportunities | Data Engineer | 2 days | Mapping specs | Transformed data |
| Load opportunities to UAT | Migration Lead | 2 days | Transform complete | Opps loaded |
| Validate opportunities | QA Team | 2 days | Load complete | Validation report |
| Test sales processes | Business Users | 2 days | Validation | Process testing |

**Expected Volume**: ~35,000 opportunities
**Special Considerations**: 
- Preserve opportunity stages
- Maintain opportunity-product relationships
- Retain close dates

#### Week 9: Order & Invoice Migration
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract orders | Data Engineer | 1 day | Opportunities | Order extract |
| Extract invoices | Data Engineer | 1 day | Orders | Invoice extract |
| Transform order data | Data Engineer | 2 days | Mapping specs | Transformed orders |
| Load orders & invoices | Migration Lead | 2 days | Transform complete | Orders/invoices loaded |
| Validate financial data | Finance Team | 2 days | Load complete | Financial validation |
| Reconcile totals | Finance Team | 1 day | Validation | Reconciliation report |

**Expected Volume**: 
- Orders: ~25,000
- Invoices: ~30,000

#### Week 10: Case Migration
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract case data | Data Engineer | 1 day | Accounts/contacts | Case extract |
| Transform cases | Data Engineer | 2 days | Mapping specs | Transformed cases |
| Load cases to UAT | Migration Lead | 2 days | Transform complete | Cases loaded |
| Validate cases | QA Team | 2 days | Load complete | Validation report |
| Test case workflows | Support Team | 2 days | Validation | Workflow testing |

**Expected Volume**: ~75,000 cases (last 2 years)

---

### Phase 4: Historical & Activity Data (Weeks 11-12)

#### Week 11: Activity History
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract emails | Data Engineer | 1 day | Contacts loaded | Email extract |
| Extract phone calls | Data Engineer | 1 day | Contacts loaded | Phone call extract |
| Extract tasks/appointments | Data Engineer | 1 day | Users loaded | Activity extract |
| Load activities (batched) | Migration Lead | 3 days | Extracts ready | Activities loaded |
| Validate activities | QA Team | 2 days | Load complete | Validation report |

**Expected Volume**: ~250,000 activities (last 1 year)
**Batch Processing**: 10,000 records per batch

#### Week 12: Notes & Attachments
**Duration**: 5 business days

| Activity | Owner | Duration | Dependencies | Deliverables |
|----------|-------|----------|--------------|--------------|
| Extract notes | Data Engineer | 1 day | Parent entities | Notes extract |
| Extract attachments | Data Engineer | 2 days | Azure storage | Attachments extract |
| Load notes | Migration Lead | 2 days | Extract ready | Notes loaded |
| Load attachments | Migration Lead | 2 days | Extract ready | Attachments loaded |
| Validate completeness | QA Team | 2 days | Load complete | Validation report |

**Expected Volume**: 
- Notes: ~100,000
- Attachments: ~50,000 files (~500 GB)

---

### Phase 5: Production Migration (Week 13)

#### Pre-Cutover (Monday-Friday)
**Duration**: 5 business days

| Day | Activity | Owner | Duration | Deliverables |
|-----|----------|-------|----------|--------------|
| Mon | Final UAT sign-off | Project Sponsor | 1 day | Sign-off document |
| Tue | Production environment prep | IT Team | 1 day | PROD ready |
| Wed | Final source data extraction | Data Team | 1 day | Complete extract |
| Thu | Mock production migration | Migration Team | 1 day | Mock results |
| Fri AM | Go/No-Go meeting | Steering Committee | 2 hours | Go-live decision |
| Fri PM | Source system freeze | IT Operations | - | System locked |

#### Cutover Weekend (Saturday-Sunday)

##### Saturday Schedule
| Time | Activity | Owner | Duration | Notes |
|------|----------|-------|----------|-------|
| 06:00 | Kickoff call | Migration Team | 30 min | Status check |
| 06:30 | Foundation data migration | System Admin | 2 hours | Users, BUs, etc. |
| 08:30 | Master data migration start | Data Team | - | Accounts, contacts |
| 09:00 | Account migration | Data Engineer 1 | 3 hours | Batch processing |
| 12:00 | Lunch break (rotation) | All | 1 hour | Team rotation |
| 12:00 | Contact migration | Data Engineer 2 | 4 hours | Parallel process |
| 13:00 | Account validation | QA Team | 2 hours | Quality checks |
| 15:00 | Product migration | Data Engineer 3 | 2 hours | Products & prices |
| 16:00 | Opportunity migration | Data Engineer 1 | 3 hours | After accounts |
| 17:00 | Status checkpoint | Migration Lead | 30 min | Review progress |
| 19:00 | Order/Invoice migration | Data Engineer 2 | 3 hours | Financial data |
| 22:00 | Day 1 validation | QA Team | 2 hours | Critical checks |
| 24:00 | End of day status | Migration Lead | 30 min | Status report |

##### Sunday Schedule
| Time | Activity | Owner | Duration | Notes |
|------|----------|-------|----------|-------|
| 08:00 | Day 2 kickoff | Migration Team | 30 min | Status review |
| 08:30 | Case migration | Data Engineer 1 | 4 hours | Support cases |
| 08:30 | Activity migration | Data Engineer 2 | 6 hours | Parallel process |
| 12:30 | Validation testing start | QA Team | - | Comprehensive testing |
| 13:00 | Business process testing | SME Team | 4 hours | End-to-end scenarios |
| 14:00 | Notes & attachments | Data Engineer 3 | 4 hours | Final data |
| 17:00 | Final validation | Full Team | 3 hours | All tests |
| 20:00 | Go/No-Go decision | Project Sponsor | 1 hour | Launch decision |
| 21:00 | User communication | Comms Team | - | Go-live notification |
| 22:00 | System unfroze (if approved) | IT Operations | - | Production live |

---

#### Post-Cutover (Week 14+)

##### Monday (Go-Live Day)
| Time | Activity | Owner | Notes |
|------|----------|-------|-------|
| 06:00 | War room opens | Full Team | 24/7 support starts |
| 08:00 | User login support | Helpdesk | Peak hours |
| 09:00 | Business operations begin | All Users | Monitor closely |
| 10:00 | First status update | Migration Lead | Hourly updates |
| 17:00 | End of day review | Project Team | Issue log review |

##### Week 14: Hypercare
**Duration**: 5 business days (24/7 support)

| Activity | Owner | Frequency | Notes |
|----------|-------|-----------|-------|
| War room support | Full Team | 24/7 | Dedicated room |
| Issue triage | Support Lead | Continuous | Priority ranking |
| Data validation queries | QA Team | Daily | Automated scripts |
| User feedback collection | Change Mgmt | Daily | Survey & interviews |
| Status reports | Project Manager | 3x daily | 9am, 2pm, 5pm |
| Executive updates | Project Sponsor | Daily | End of day |

##### Weeks 15-16: Stabilization
**Duration**: 10 business days (business hours support)

| Activity | Owner | Frequency | Notes |
|----------|-------|-----------|-------|
| Support (business hours) | Support Team | 8am-6pm | Reduced hours |
| Issue resolution | Development Team | As needed | Bug fixes |
| Data reconciliation | Data Team | Weekly | Accuracy checks |
| Performance monitoring | IT Operations | Continuous | System health |
| User training (refresher) | Training Team | As needed | On-demand |

---

## Resource Plan

### Core Team Roles & Responsibilities

| Role | Name | Responsibility | Time Commitment |
|------|------|----------------|-----------------|
| Project Sponsor | [TBD] | Decision-making, escalations | 10% |
| Project Manager | [TBD] | Overall coordination, status reporting | 100% |
| Migration Lead | [TBD] | Technical oversight, migration execution | 100% |
| Data Architect | [TBD] | Data mapping, transformation design | 80% |
| Data Engineers (3) | [TBD] | ETL development, data loading | 100% |
| QA Lead | [TBD] | Test planning, validation | 100% |
| QA Testers (2) | [TBD] | Testing execution | 100% |
| Data Quality Manager | [TBD] | Data cleansing, quality assurance | 80% |
| Business SMEs (5) | [TBD] | Requirements, UAT, validation | 50% |
| System Administrator | [TBD] | D365 configuration, security | 80% |
| Change Manager | [TBD] | Training, communications | 60% |
| Support Team (3) | [TBD] | Hypercare support | 100% (Week 14) |

---

## Communication Plan

### Status Reporting

| Report | Audience | Frequency | Owner |
|--------|----------|-----------|-------|
| Executive Dashboard | Executives | Weekly | Project Manager |
| Detailed Status Report | Project Team | Daily | Migration Lead |
| Issue Log | All Stakeholders | Daily | QA Lead |
| Risk Register | Steering Committee | Weekly | Project Manager |
| Go-Live Countdown | All Stakeholders | Daily (Week 13) | Comms Team |

### Meetings Schedule

| Meeting | Participants | Frequency | Duration |
|---------|-------------|-----------|----------|
| Daily Standup | Core Team | Daily | 15 min |
| Weekly Status | Extended Team | Weekly | 1 hour |
| Steering Committee | Executives | Bi-weekly | 1 hour |
| Technical Review | Technical Team | Twice weekly | 1 hour |
| UAT Review | Business SMEs | Weekly | 1 hour |
| Go/No-Go | Steering Committee | As scheduled | 2 hours |

---

## Success Metrics

### Data Quality Metrics
- Data accuracy: >99.9%
- Data completeness: >98%
- Duplicate records: <0.1%
- Validation query pass rate: 100%
- Data transformation errors: <1%

### Performance Metrics
- Migration speed: >5,000 records/hour (accounts)
- System response time: <2 seconds (post-migration)
- Downtime: <24 hours
- Go-live on schedule: Yes/No

### Business Metrics
- User adoption rate: >90% (Week 1)
- User satisfaction: >80%
- Critical issues: <5
- Support tickets: <100 (Week 1)
- Business process continuity: 100%

---

## Issue Management

### Issue Severity Levels

**Critical (P1)**
- System down or unavailable
- Data loss or corruption
- Security breach
- **Response Time**: Immediate
- **Resolution Time**: 4 hours

**High (P2)**
- Major functionality broken
- Large data inaccuracy
- Performance severely degraded
- **Response Time**: 2 hours
- **Resolution Time**: 24 hours

**Medium (P3)**
- Minor functionality issues
- Small data discrepancies
- Workaround available
- **Response Time**: 8 hours
- **Resolution Time**: 5 days

**Low (P4)**
- Cosmetic issues
- Enhancement requests
- Documentation updates
- **Response Time**: 24 hours
- **Resolution Time**: As scheduled

### Escalation Path
1. **Level 1**: Support Team (0-2 hours)
2. **Level 2**: Technical Lead (2-4 hours)
3. **Level 3**: Migration Lead (4-8 hours)
4. **Level 4**: Project Sponsor (8+ hours)

---

## Rollback Plan

### Rollback Triggers
- >5% data accuracy issues
- Critical system failures
- Security vulnerabilities discovered
- Business stakeholder decision

### Rollback Procedure
1. **Immediate**: Stop all migration activities
2. **0-1 hour**: Assess impact and damage
3. **1-2 hours**: Executive decision on rollback
4. **2-4 hours**: Execute rollback scripts
5. **4-6 hours**: Restore source system access
6. **6-8 hours**: Validate source system integrity
7. **Post-event**: Root cause analysis and remediation plan

---

## Dependencies & Assumptions

### Dependencies
- Azure/D365 environments available
- Source system access maintained
- Network bandwidth sufficient (100+ Mbps)
- All stakeholders available during cutover
- No major organizational changes during migration

### Assumptions
- Source system data quality acceptable
- All mapping specifications approved
- Resources committed as planned
- No major scope changes
- Business accepts <24 hour downtime

---

## Next Steps
1. Obtain approval for execution plan
2. Confirm resource assignments
3. Schedule kickoff meeting
4. Begin Phase 0 activities
5. Set up project tracking tools (Azure DevOps)
