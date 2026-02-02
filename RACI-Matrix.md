# RACI Matrix - Data Migration Project

## Legend
- **R** = Responsible (Does the work)
- **A** = Accountable (Final authority/approval)
- **C** = Consulted (Provides input)
- **I** = Informed (Kept up-to-date)

---

## Roles

### Leadership & Management
- **Project Manager (PM)**: Overall project coordination
- **Executive Sponsor (ES)**: Business owner, funding authority
- **Technical Lead (TL)**: Technical direction and decisions
- **Business Owner (BO)**: Business requirements and priorities

### Technical Team
- **Data Architect (DA)**: Data model and architecture design
- **Data Engineer (DE)**: ETL development and data processing
- **Database Administrator (DBA)**: Database configuration and optimization
- **DevOps Engineer (DO)**: Infrastructure and deployment
- **QA Engineer (QA)**: Testing and quality assurance
- **Performance Engineer (PE)**: Performance testing and optimization

### Business & Support
- **Business Analyst (BA)**: Requirements gathering and documentation
- **Subject Matter Expert (SME)**: Business process and data knowledge
- **Support Team (ST)**: Post-migration support
- **Change Manager (CM)**: Change management and communication

---

## RACI Assignments by Activity

### Phase 1: Discovery & Assessment

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Source System Analysis | A | I | R | C | R | C | C | I | I | I | C | C | I | I |
| Target Architecture Design | A | C | R | C | R | C | C | C | I | C | I | C | I | I |
| Gap Analysis | R/A | C | C | C | C | C | I | I | C | I | C | C | I | C |
| Risk Assessment | R/A | I | C | C | C | C | I | I | C | I | C | C | I | C |
| Data Mapping Specification | A | I | C | C | R | R | I | I | C | I | R | C | I | I |
| Migration Strategy | A | C | R | C | C | C | I | C | I | I | C | C | I | R |
| Environment Provisioning | A | I | C | I | I | C | C | R | I | I | I | I | I | I |

---

### Phase 2: Development & Build

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| ETL Pipeline Development | A | I | R | I | C | R | C | C | C | I | I | C | I | I |
| Data Validation Framework | A | I | C | I | C | R | I | C | R | I | I | C | I | I |
| Monitoring Dashboard | A | I | C | I | I | R | I | R | I | I | I | I | I | I |
| Code Review | I | I | A | I | C | R | C | C | C | I | I | I | I | I |
| Documentation | C | I | C | I | C | R | C | C | C | I | C | I | C | I |

---

### Phase 3: Testing & Validation

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Unit Testing | A | I | C | I | I | R | I | I | R | I | I | I | I | I |
| Integration Testing | A | I | C | I | C | C | C | C | R | I | I | C | I | I |
| Performance Testing | A | I | C | I | C | C | C | C | C | R | I | I | I | I |
| UAT Planning | A | C | C | R | I | I | I | I | C | I | R | C | I | C |
| UAT Execution | A | C | C | R | I | C | I | I | R | I | C | R | I | I |
| UAT Sign-off | I | I | I | A | I | I | I | I | C | I | C | C | I | I |
| Defect Resolution | A | I | R | I | C | R | C | C | C | C | I | C | I | I |

---

### Phase 4: Pilot & Dress Rehearsal

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Pilot Migration Planning | R/A | C | R | C | C | C | C | C | C | I | C | C | I | C |
| Pilot Migration Execution | A | I | R | I | C | R | R | R | C | C | I | I | I | I |
| Pilot Results Analysis | A | I | R | C | C | R | C | C | R | C | I | C | I | I |
| Issue Remediation | A | I | R | I | C | R | C | C | R | C | I | C | I | I |
| Dress Rehearsal | A | C | R | C | C | R | R | R | C | C | I | C | C | C |
| Go/No-Go Decision | C | A | C | A | C | I | I | I | C | I | C | C | I | C |

---

### Phase 5: Production Migration

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Migration Preparation | R/A | C | R | C | C | C | R | R | C | I | I | C | C | R |
| Change Management Approval | C | A | C | A | I | I | I | I | I | I | I | C | I | C |
| Pre-Migration Backup | A | I | C | I | I | C | R | R | I | I | I | I | I | I |
| Production Migration | A | I | R | I | C | R | R | R | C | C | I | I | C | I |
| Migration Monitoring | R | I | R | I | C | R | R | R | C | C | I | I | C | I |
| Initial Validation | A | I | C | I | C | R | C | C | R | I | I | C | I | I |
| Business Validation | A | I | C | R | I | C | C | I | C | I | C | R | I | I |
| Production Sign-off | I | A | I | A | I | I | I | I | C | I | I | C | I | C |

---

### Phase 6: Post-Migration Activities

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Hypercare Support | A | I | R | C | C | R | R | R | C | I | I | C | R | C |
| Issue Resolution | A | I | R | I | C | R | R | C | C | I | I | C | R | I |
| Performance Monitoring | A | I | C | I | C | C | R | R | I | R | I | I | C | I |
| Status Reporting | R | I | C | I | I | I | I | I | I | I | I | I | C | I |
| Decommissioning Planning | A | C | C | C | C | C | R | R | I | I | I | C | I | C |
| Documentation | A | I | C | I | C | R | C | C | I | I | C | C | R | I |
| Knowledge Transfer | A | I | C | I | C | R | C | C | C | I | C | C | R | I |
| Post-Implementation Review | R/A | C | C | C | C | C | C | C | C | C | C | C | C | C |

---

### Phase 7: Continuous Improvement

| Activity | PM | ES | TL | BO | DA | DE | DBA | DO | QA | PE | BA | SME | ST | CM |
|----------|----|----|----|----|----|----|-----|----|----|----|----|-----|----|----|
| Performance Optimization | A | I | C | I | C | C | R | R | I | R | I | I | I | I |
| Automation Enhancement | A | I | C | I | I | C | I | R | I | I | I | I | I | I |
| Lessons Learned | R | C | C | C | C | C | C | C | C | C | C | C | C | C |
| Project Closure | R/A | A | C | C | I | I | I | I | I | I | I | I | I | C |

---

## Decision Authority Matrix

| Decision Type | Authority | Consulted | Informed |
|---------------|-----------|-----------|----------|
| Project Scope Changes | ES, BO | PM, TL, DA | All Team |
| Technical Architecture | TL, DA | DE, DBA, DO | PM, ES |
| Go/No-Go Decisions | ES, BO | PM, TL, QA | All Team |
| Resource Allocation | PM, ES | TL | Team Leads |
| Priority Changes | PM, BO | TL, BA | Team |
| Risk Mitigation Actions | PM | TL, Risk Owner | ES, BO |
| Production Deployment | ES, BO, TL | PM, DO, DBA | All Team |
| Issue Escalation (Critical) | PM, TL | ES, BO | Team |
| Budget Approvals | ES | PM | BO |
| Timeline Extensions | ES, BO | PM, TL | Team |

---

## Escalation Path

### Level 1: Team Level
- **Time Frame**: 0-4 hours
- **Authority**: TL, DE, QA (technical) or BA, SME (business)
- **Scope**: Technical issues, minor defects, clarifications

### Level 2: Project Management
- **Time Frame**: 4-24 hours
- **Authority**: PM, TL
- **Scope**: Resource conflicts, schedule impacts, moderate risks

### Level 3: Leadership
- **Time Frame**: 24-48 hours
- **Authority**: ES, BO
- **Scope**: Major risks, budget impacts, scope changes, go/no-go decisions

### Level 4: Executive
- **Time Frame**: 48+ hours or immediate for critical
- **Authority**: Executive Steering Committee
- **Scope**: Project cancellation, major scope changes, significant budget overruns

---

## Communication Matrix

| Stakeholder Group | Frequency | Method | Content | Owner |
|-------------------|-----------|--------|---------|-------|
| Executive Sponsor | Monthly | Meeting | Status, risks, budget | PM |
| Business Owner | Weekly | Email/Meeting | Progress, issues, decisions needed | PM |
| Steering Committee | Monthly | Meeting | Overall health, major decisions | PM |
| Project Team | Daily | Stand-up | Progress, blockers | TL/PM |
| Business Users | Weekly | Email | Progress, upcoming activities | BA/CM |
| Support Team | Bi-weekly | Meeting | Readiness, training | TL/PM |
| All Stakeholders | Milestone | Email/Presentation | Major achievements | PM/CM |

---

## Notes
1. Multiple people can have the same RACI assignment for an activity
2. Each activity should have exactly one "A" (Accountable) person
3. "R" (Responsible) can be multiple people working together
4. This matrix should be reviewed and updated at the start of each project phase
5. For smaller teams, roles may be combined - update RACI accordingly
6. Clear escalation paths should be communicated to all team members
