# Data Migration PBI - Quick Reference Guide

## At a Glance

**Total Work Items:** 23 PBIs + 9 Features + 1 Epic  
**Total Story Points:** 191  
**Estimated Duration:** 30 weeks (15 sprints)  
**Team Size Recommendation:** 5-8 people

## Visual Hierarchy

```
📦 EPIC: Data Migration Program (191 SP)
│
├─ 🎯 FEATURE 1: Data Migration Scope (34 SP)
│  ├─ PBI 1.1: Identify Data Objects [8 SP]
│  ├─ PBI 1.2: Identification of Source Datasets [5 SP]
│  ├─ PBI 1.3: Data Volume & Cutover Constraints [5 SP]
│  ├─ PBI 1.4: Technology Capability Assessment [8 SP]
│  ├─ PBI 1.5: Data Security Requirements - PII [5 SP]
│  └─ PBI 1.6: Define Responsibilities [3 SP]
│
├─ 🎯 FEATURE 2: Data Profiling (21 SP)
│  ├─ PBI 2.1: Assess Data Quality & Characteristics [8 SP]
│  ├─ PBI 2.2: Understand Data Structure [5 SP]
│  ├─ PBI 2.3: Statistical Analysis [5 SP]
│  └─ PBI 2.4: Assessment of Data Volumes [3 SP]
│
├─ 🎯 FEATURE 3: Data Cleansing (21 SP)
│  ├─ PBI 3.1: Cleansing in Legacy System [13 SP]
│  └─ PBI 3.2: Cleansing During Extraction [8 SP]
│
├─ 🎯 FEATURE 4: Data Conversion (37 SP)
│  ├─ PBI 4.1: Create Data Templates & Staging Tables [13 SP]
│  ├─ PBI 4.2: Field Mapping - Legacy to QXBFO [13 SP]
│  ├─ PBI 4.3: Review Extraction Capability [8 SP]
│  └─ PBI 4.4: Assessment of Data Volumes [3 SP]
│
├─ 🎯 FEATURE 5: Validate (26 SP)
│  ├─ PBI 5.1: Define Data Validation Process [13 SP]
│  └─ PBI 5.2: Define Reconciliation Strategy [13 SP]
│
├─ 🎯 FEATURE 6: Sign Off (18 SP)
│  ├─ PBI 6.1: Save Templates to Sharepoint/Staging [5 SP]
│  └─ PBI 6.2: Data Extraction Queries & Cutover [13 SP]
│
├─ 🎯 FEATURE 7: Technical Infrastructure (13 SP) [Cross-Cutting]
├─ 🎯 FEATURE 8: Documentation & Knowledge Transfer (8 SP) [Cross-Cutting]
└─ 🎯 FEATURE 9: Testing Strategy (13 SP) [Cross-Cutting]
```

## Critical Path Items (Priority 0 - Critical)

🔴 **Must Complete First - Blocking Dependencies**

1. **PBI 1.5:** Define Data Security Requirements - PII Data [5 SP]
2. **PBI 4.2:** Field Mapping - Legacy to QXBFO [13 SP]
3. **PBI 5.1:** Define Data Validation Process [13 SP]
4. **PBI 5.2:** Define Reconciliation Strategy [13 SP]
5. **PBI 6.2:** Data Extraction & Cutover Execution [13 SP]

**Total Critical Path:** 57 SP

## Sprint-by-Sprint Plan

### Phase 1: Foundation & Discovery (Sprints 1-4)

| Sprint | Focus | PBIs | Story Points |
|--------|-------|------|--------------|
| Sprint 1 | Setup & Scope | 1.1, 1.2, 1.6 | 16 |
| Sprint 2 | Scope & Security | 1.3, 1.4, 1.5 | 18 |
| Sprint 3 | Data Profiling | 2.1, 2.4 | 11 |
| Sprint 4 | Data Analysis | 2.2, 2.3 | 10 |

**Phase Total:** 55 SP

### Phase 2: Preparation (Sprints 5-6)

| Sprint | Focus | PBIs | Story Points |
|--------|-------|------|--------------|
| Sprint 5 | Legacy Cleansing | 3.1 | 13 |
| Sprint 6 | Extraction Cleansing | 3.2, Infrastructure | 21 |

**Phase Total:** 34 SP

### Phase 3: Conversion Development (Sprints 7-9)

| Sprint | Focus | PBIs | Story Points |
|--------|-------|------|--------------|
| Sprint 7 | Templates & Staging | 4.1 | 13 |
| Sprint 8 | Field Mapping | 4.2 | 13 |
| Sprint 9 | Extraction Build | 4.3, 4.4 | 11 |

**Phase Total:** 37 SP

### Phase 4: Validation & Testing (Sprints 10-13)

| Sprint | Focus | PBIs | Story Points |
|--------|-------|------|--------------|
| Sprint 10 | Validation Framework | 5.1 | 13 |
| Sprint 11 | Reconciliation | 5.2 | 13 |
| Sprint 12 | Testing Strategy | Testing Strategy | 13 |
| Sprint 13 | Mock Migration | Dry Run Activities | 13 |

**Phase Total:** 52 SP

### Phase 5: Go-Live (Sprints 14-15)

| Sprint | Focus | PBIs | Story Points |
|--------|-------|------|--------------|
| Sprint 14 | Cutover Prep | 6.1, Documentation | 13 |
| Sprint 15 | Production Migration | 6.2, Sign-off | 13 |

**Phase Total:** 26 SP

## Roles & Responsibilities

| Role | Primary Focus | Key PBIs |
|------|--------------|----------|
| **Data Architect** | Design, Templates, Mapping | 1.1, 4.1, 4.2 |
| **Data Engineer** | Extraction, ETL, Staging | 1.2, 1.4, 3.2, 4.3, 6.1, 6.2 |
| **Data Analyst** | Profiling, Analysis, Quality | 2.1, 2.3 |
| **Data Steward** | Cleansing, Validation, Reconciliation | 3.1, 5.2 |
| **Migration Manager** | Planning, Volumes, Constraints | 1.3, 2.4, 4.4 |
| **QA Lead** | Validation, Testing | 5.1, Testing Strategy |
| **DPO/Security** | PII, Compliance, Security | 1.5 |
| **Program Manager** | Governance, Responsibilities | 1.6, Documentation |

## Key Deliverables by Phase

### 📋 Phase 1: Foundation & Discovery
- [ ] Data object inventory
- [ ] Source system catalogue
- [ ] Technology assessment report
- [ ] Data security requirements
- [ ] RACI matrix
- [ ] Data quality baseline
- [ ] Statistical analysis report

### 📋 Phase 2: Preparation
- [ ] Data cleansing rules
- [ ] Cleansing scripts
- [ ] Data quality improvements
- [ ] Extraction cleansing logic

### 📋 Phase 3: Conversion Development
- [ ] Target data model
- [ ] Staging tables (DDL)
- [ ] Data templates
- [ ] Complete field mapping document
- [ ] Extraction scripts
- [ ] ETL pipelines

### 📋 Phase 4: Validation & Testing
- [ ] Validation test cases
- [ ] Validation scripts
- [ ] Reconciliation rules
- [ ] Reconciliation reports
- [ ] Test strategy document
- [ ] Mock migration results

### 📋 Phase 5: Go-Live
- [ ] Cutover runbook
- [ ] Production data templates
- [ ] Production extraction
- [ ] Validation results
- [ ] Reconciliation results
- [ ] Stakeholder sign-off
- [ ] Post-migration support plan

## Risk Heat Map

| Risk | Impact | Likelihood | Mitigation PBIs |
|------|--------|-----------|----------------|
| Poor data quality | 🔴 High | 🔴 High | 2.1, 2.2, 3.1, 3.2 |
| Incomplete mapping | 🔴 High | 🟡 Medium | 4.2 |
| Extraction performance | 🟡 Medium | 🟡 Medium | 1.4, 4.3 |
| Reconciliation failures | 🔴 High | 🟡 Medium | 5.2 |
| Extended cutover window | 🟡 Medium | 🟡 Medium | 1.3, 6.2 |
| PII compliance issues | 🔴 High | 🟢 Low | 1.5 |

**Legend:** 🔴 High | 🟡 Medium | 🟢 Low

## Success Metrics

### Data Quality Metrics
- **Completeness:** >95% of required fields populated
- **Accuracy:** >99% data validation pass rate
- **Consistency:** >98% referential integrity maintained
- **Timeliness:** Migration completed within cutover window

### Process Metrics
- **Velocity:** Stable velocity ±10% between sprints
- **Sprint Completion:** >85% of committed story points delivered
- **Defect Rate:** <5% of migrated records requiring correction
- **Reconciliation:** 100% of control totals matched

### Business Metrics
- **System Availability:** <4 hours downtime during cutover
- **User Readiness:** 100% of users trained before go-live
- **Business Acceptance:** Sign-off obtained from all stakeholders
- **Post-Go-Live Issues:** <10 critical issues in first week

## Decision Points

### Sprint 2 Decision
**Decision:** Continue with cleansing in legacy system vs. cleansing during extraction only  
**Criteria:** Data quality assessment results, legacy system access, timeline

### Sprint 4 Decision
**Decision:** Technology stack selection for ETL  
**Criteria:** Technology assessment, data volumes, skillset

### Sprint 9 Decision
**Decision:** Go/No-Go for validation phase  
**Criteria:** Field mapping completion, extraction performance, test environment ready

### Sprint 13 Decision
**Decision:** Go/No-Go for production migration  
**Criteria:** Mock migration success rate, reconciliation accuracy, stakeholder approval

## Quick Start Checklist

### Week 1: Setup
- [ ] Create Azure DevOps project
- [ ] Import work items from CSV
- [ ] Set up team and sprints
- [ ] Configure dashboards
- [ ] Assign team members

### Week 2: Kickoff
- [ ] Project kickoff meeting
- [ ] Review PBI structure with team
- [ ] Sprint 1 planning
- [ ] Define working agreements
- [ ] Establish communication channels

### Ongoing
- [ ] Daily standups (15 min)
- [ ] Weekly backlog refinement
- [ ] Sprint planning (start of sprint)
- [ ] Sprint review (end of sprint)
- [ ] Sprint retrospective (end of sprint)

## Stakeholder Communication Plan

### Weekly
- Sprint status update email
- Updated burndown charts
- Blocking issues and risks

### Bi-Weekly
- Sprint review demo
- Data quality metrics
- Upcoming decisions needed

### Monthly
- Executive steering committee
- Overall program health
- Budget and timeline status
- Major risks and mitigations

### Milestones
- Phase completion reports
- Go/No-Go decision briefings
- Cutover readiness assessment

## Escalation Path

**Level 1:** Scrum Master (Daily blockers)  
**Level 2:** Migration Manager (Technical/resource issues)  
**Level 3:** Program Manager (Cross-team dependencies)  
**Level 4:** Steering Committee (Strategic decisions)

**Response Times:**
- Level 1: Same day
- Level 2: Within 2 days
- Level 3: Within 1 week
- Level 4: Next scheduled meeting

## Contact Quick Reference

| Role | Responsibility | Contact For |
|------|---------------|-------------|
| Scrum Master | Sprint execution | Daily blockers, team issues |
| Migration Manager | Technical delivery | Technical decisions, resource needs |
| Program Manager | Overall program | Strategic decisions, stakeholder mgmt |
| Data Architect | Data design | Data model, mapping questions |
| QA Lead | Quality assurance | Validation, testing questions |
| DPO | Data protection | Security, compliance questions |

## Useful Links

- **Azure DevOps Board:** [Link to your board]
- **SharePoint Site:** [Link to project site]
- **Confluence/Wiki:** [Link to documentation]
- **Slack/Teams Channel:** [Link to chat]
- **Meeting Calendar:** [Link to calendar]

## Appendix: Story Point Reference

**1-2 Points:** Simple task, 1-2 days, one person  
**3 Points:** Standard task, 2-3 days, one person  
**5 Points:** Medium task, 1 week, one person or 2-3 days for pair  
**8 Points:** Complex task, 1-2 weeks, multiple people  
**13 Points:** Very complex, 2-3 weeks, team effort  
**21+ Points:** Epic-sized, needs decomposition

## Version Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-02-02 | Data Migration Team | Initial structure |

---

## Need Help?

📖 **Detailed Information:** See `Data_Migration_PBI_Structure.md`  
🚀 **Implementation:** See `ADO_Implementation_Guide.md`  
📊 **Import to ADO:** Use `ADO_Import_Template.csv`  
📧 **Questions:** Contact your Scrum Master or Migration Manager

**Remember:** This is a living document. Update as the project evolves!