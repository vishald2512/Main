# Azure DevOps Implementation Guide - Data Migration PBI Structure

## Overview

This guide provides instructions for implementing the Data Migration PBI structure in Azure DevOps. The structure is based on the 6-phase data migration plan:

1. Data Migration Scope
2. Data Profiling
3. Data Cleansing
4. Data Conversion
5. Validate
6. Sign Off

## Work Item Hierarchy

```
Epic: Data Migration Program
├── Feature: Data Migration Scope
│   ├── PBI 1.1: Identify Data Objects and Assess Solution Design Impact
│   ├── PBI 1.2: Identification of Source Datasets
│   ├── PBI 1.3: Identify Data Volume and Cutover Constraints
│   ├── PBI 1.4: Identify Technology Capability and Constraints
│   ├── PBI 1.5: Define Data Security Requirements - PII Data
│   └── PBI 1.6: Define Responsibilities
├── Feature: Data Profiling
│   ├── PBI 2.1: Assess Data Quality, Characteristics, and Structure
│   ├── PBI 2.2: Understand Data Structure and Cleanliness
│   ├── PBI 2.3: Basic Statistical Analysis and Data Type Identification
│   └── PBI 2.4: Assessment of Data Volumes
├── Feature: Data Cleansing
│   ├── PBI 3.1: Guidance on Data Cleansing - Within Legacy System
│   └── PBI 3.2: Guidance on Data Cleansing - As Part of Extraction
├── Feature: Data Conversion
│   ├── PBI 4.1: Provide Data Templates/Staging Tables Creation
│   ├── PBI 4.2: Jointly Prepare Field Mapping for Legacy System and QXBFO
│   ├── PBI 4.3: Review Extracting Capability from Legacy Data
│   └── PBI 4.4: Assessment of Data Volumes
├── Feature: Validate
│   ├── PBI 5.1: Define and Guidance on Data Validation Process
│   └── PBI 5.2: Define Reconciliation Strategy
├── Feature: Sign Off
│   ├── PBI 6.1: Save Data Template Files to Sharepoint/Staging DB
│   └── PBI 6.2: Data Extraction Queries/Approach
├── Feature: Technical Infrastructure (Cross-Cutting)
├── Feature: Documentation and Knowledge Transfer (Cross-Cutting)
└── Feature: Testing Strategy (Cross-Cutting)
```

## Implementation Methods

### Method 1: CSV Import (Recommended for Quick Setup)

**Step 1:** Open your Azure DevOps project

**Step 2:** Navigate to Boards → Work Items

**Step 3:** Click on the "Import" button in the toolbar

**Step 4:** Select the `ADO_Import_Template.csv` file

**Step 5:** Map the columns if needed (should auto-map)

**Step 6:** Click "Import" to create all work items

**Note:** You may need to import in stages (Epic first, then Features, then PBIs) depending on your ADO configuration.

### Method 2: Manual Creation Using Detailed Specification

Use the `Data_Migration_PBI_Structure.md` file as your reference to manually create work items in Azure DevOps.

**Step 1:** Create the Epic
- Title: Data Migration Program
- Copy description and acceptance criteria from the document

**Step 2:** Create each Feature
- Link each Feature to the Epic as a child
- Copy descriptions and acceptance criteria

**Step 3:** Create each PBI
- Link each PBI to its parent Feature
- Copy the user story format description
- Copy acceptance criteria
- Set story points
- Add tasks from the document

### Method 3: PowerShell Script Using Azure DevOps REST API

```powershell
# Set your variables
$organization = "your-organization"
$project = "your-project"
$pat = "your-personal-access-token"

# Base64 encode the PAT
$base64AuthInfo = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($pat)"))

# API endpoint
$baseUrl = "https://dev.azure.com/$organization/$project/_apis/wit/workitems"

# Function to create work item
function Create-WorkItem {
    param(
        [string]$WorkItemType,
        [string]$Title,
        [string]$Description,
        [string]$AcceptanceCriteria,
        [int]$Priority,
        [string]$Tags,
        [int]$ParentId = 0,
        [int]$StoryPoints = 0
    )
    
    $body = @(
        @{
            op = "add"
            path = "/fields/System.Title"
            value = $Title
        },
        @{
            op = "add"
            path = "/fields/System.Description"
            value = $Description
        },
        @{
            op = "add"
            path = "/fields/Microsoft.VSTS.Common.AcceptanceCriteria"
            value = $AcceptanceCriteria
        },
        @{
            op = "add"
            path = "/fields/Microsoft.VSTS.Common.Priority"
            value = $Priority
        },
        @{
            op = "add"
            path = "/fields/System.Tags"
            value = $Tags
        }
    )
    
    if ($StoryPoints -gt 0) {
        $body += @{
            op = "add"
            path = "/fields/Microsoft.VSTS.Scheduling.StoryPoints"
            value = $StoryPoints
        }
    }
    
    if ($ParentId -gt 0) {
        $body += @{
            op = "add"
            path = "/relations/-"
            value = @{
                rel = "System.LinkTypes.Hierarchy-Reverse"
                url = "https://dev.azure.com/$organization/$project/_apis/wit/workitems/$ParentId"
            }
        }
    }
    
    $uri = "$baseUrl/`$$WorkItemType?api-version=7.0"
    
    $response = Invoke-RestMethod -Uri $uri -Method POST -Headers @{
        Authorization = "Basic $base64AuthInfo"
        "Content-Type" = "application/json-patch+json"
    } -Body ($body | ConvertTo-Json -Depth 10)
    
    return $response.id
}

# Example: Create Epic
$epicId = Create-WorkItem -WorkItemType "Epic" `
    -Title "Data Migration Program" `
    -Description "Complete end-to-end data migration from legacy system to new solution" `
    -AcceptanceCriteria "Business operations enabled on new platform with clean validated data" `
    -Priority 1 `
    -Tags "DataMigration"

Write-Host "Created Epic with ID: $epicId"

# Continue creating Features and PBIs...
```

### Method 4: Azure CLI

```bash
# Install Azure DevOps CLI extension
az extension add --name azure-devops

# Login
az login

# Set default organization and project
az devops configure --defaults organization=https://dev.azure.com/your-organization project=your-project

# Create Epic
az boards work-item create \
  --title "Data Migration Program" \
  --type Epic \
  --description "Complete end-to-end data migration from legacy system to new solution" \
  --assigned-to "user@example.com"

# Create Feature (replace EPIC_ID with actual ID)
az boards work-item create \
  --title "Data Migration Scope" \
  --type Feature \
  --description "Define the scope of data migration" \
  --parent EPIC_ID

# Continue creating work items...
```

## Field Mapping Reference

| Document Field | ADO Field | Notes |
|----------------|-----------|-------|
| Title | System.Title | Work item title |
| Description | System.Description | HTML formatted description |
| Acceptance Criteria | Microsoft.VSTS.Common.AcceptanceCriteria | HTML formatted |
| Priority | Microsoft.VSTS.Common.Priority | 0=Critical, 1=High, 2=Medium, 3=Low |
| Story Points | Microsoft.VSTS.Scheduling.StoryPoints | Fibonacci scale |
| Tags | System.Tags | Semicolon separated |
| Parent | System.Parent | Link to parent work item |

## Priority Mapping

| Priority Value | Description | Usage in Structure |
|---------------|-------------|-------------------|
| 0 | Critical | Items on critical path, regulatory requirements |
| 1 | High | Core migration activities, foundational work |
| 2 | Medium | Supporting activities, nice-to-have |
| 3 | Low | Optional enhancements |

## Story Point Estimation

| Story Points | Complexity | Example Work Items |
|--------------|-----------|-------------------|
| 1-2 | Trivial | Simple documentation tasks |
| 3 | Simple | Straightforward tasks with clear requirements |
| 5 | Medium | Standard tasks requiring some analysis |
| 8 | Complex | Tasks requiring significant effort or coordination |
| 13 | Very Complex | Large tasks, multiple dependencies, high uncertainty |
| 21+ | Epic-sized | Should be broken down into smaller PBIs |

## Tags Taxonomy

| Tag | Purpose |
|-----|---------|
| Scope | Planning and scoping activities |
| Profiling | Data analysis and profiling |
| Cleansing | Data quality and cleansing |
| Conversion | Data transformation and conversion |
| Validation | Testing and validation |
| Cutover | Go-live and cutover activities |
| Architecture | Design and architecture decisions |
| ETL | Extract, Transform, Load activities |
| Security | Security and compliance |
| Compliance | Regulatory compliance |
| Quality | Data quality activities |
| Testing | Testing activities |
| Documentation | Documentation work |
| CrossCutting | Cross-cutting concerns |

## Sprint Planning Guidance

### Sprint 0: Foundation (2 weeks)
- Set up technical infrastructure
- Define responsibilities
- Create RACI matrix
- Initial documentation

### Sprints 1-2: Scope and Discovery (4 weeks)
- Complete all Feature 1 PBIs (Data Migration Scope)
- Identify data objects and sources
- Define security requirements
- Assess technology capabilities

### Sprints 3-4: Data Analysis (4 weeks)
- Complete all Feature 2 PBIs (Data Profiling)
- Assess data quality
- Perform statistical analysis
- Document findings

### Sprints 5-6: Data Preparation (4 weeks)
- Complete all Feature 3 PBIs (Data Cleansing)
- Define cleansing rules
- Execute cleansing activities
- Validate cleansing results

### Sprints 7-9: Conversion Development (6 weeks)
- Complete all Feature 4 PBIs (Data Conversion)
- Create staging tables and templates
- Develop field mappings
- Build extraction and transformation logic

### Sprints 10-11: Validation Framework (4 weeks)
- Complete all Feature 5 PBIs (Validate)
- Define validation processes
- Create reconciliation strategy
- Develop validation scripts

### Sprints 12-13: Testing and Dry Runs (4 weeks)
- Execute mock migrations
- Perform end-to-end testing
- Conduct UAT
- Refine processes

### Sprint 14: Cutover Preparation (2 weeks)
- Complete Feature 6 PBIs (Sign Off)
- Finalize runbooks
- Prepare cutover environment
- Final stakeholder reviews

### Sprint 15: Go-Live and Stabilization (2 weeks)
- Execute production migration
- Perform validation and reconciliation
- Issue resolution
- Obtain sign-off

**Total Estimated Duration:** 30 weeks (~7.5 months)

## Queries to Create in Azure DevOps

### Query 1: Migration Roadmap
```
SELECT [System.Id], [System.WorkItemType], [System.Title], [System.State], [System.Tags]
FROM WorkItems
WHERE [System.TeamProject] = @project
  AND [System.WorkItemType] IN ('Epic', 'Feature')
  AND [System.Tags] CONTAINS 'DataMigration'
ORDER BY [System.WorkItemType], [Microsoft.VSTS.Common.Priority]
```

### Query 2: Current Sprint Items
```
SELECT [System.Id], [System.WorkItemType], [System.Title], [System.State], [Microsoft.VSTS.Scheduling.StoryPoints]
FROM WorkItems
WHERE [System.TeamProject] = @project
  AND [System.WorkItemType] = 'Product Backlog Item'
  AND [System.IterationPath] = @currentIteration
  AND [System.Tags] CONTAINS 'DataMigration'
ORDER BY [Microsoft.VSTS.Common.Priority]
```

### Query 3: Blocked Items
```
SELECT [System.Id], [System.WorkItemType], [System.Title], [System.State], [System.Reason]
FROM WorkItems
WHERE [System.TeamProject] = @project
  AND [System.Tags] CONTAINS 'DataMigration'
  AND [System.State] = 'Blocked'
ORDER BY [Microsoft.VSTS.Common.Priority]
```

### Query 4: Items by Priority
```
SELECT [System.Id], [System.WorkItemType], [System.Title], [System.State], [Microsoft.VSTS.Common.Priority]
FROM WorkItems
WHERE [System.TeamProject] = @project
  AND [System.WorkItemType] = 'Product Backlog Item'
  AND [System.Tags] CONTAINS 'DataMigration'
ORDER BY [Microsoft.VSTS.Common.Priority], [System.CreatedDate]
```

## Dashboard Widgets to Create

1. **Burndown Chart** - Track sprint progress
2. **Velocity Chart** - Track team velocity across sprints
3. **Cumulative Flow Diagram** - Visualize work in progress
4. **Sprint Capacity** - Monitor team capacity utilization
5. **Work Item Chart** - By state, by priority, by feature
6. **Test Results Trend** - Track validation test results

## Best Practices

### 1. Backlog Refinement
- Conduct weekly backlog refinement sessions
- Ensure PBIs are ready for upcoming sprints (INVEST criteria)
- Break down large PBIs (>13 story points)

### 2. Daily Standups
- Focus on progress toward sprint goal
- Identify blockers early
- Update work item states daily

### 3. Sprint Reviews
- Demo completed work to stakeholders
- Gather feedback on data quality reports
- Adjust priorities based on findings

### 4. Sprint Retrospectives
- Discuss what went well and what can improve
- Action items tracked as work items
- Continuous process improvement

### 5. Work Item Management
- Update work items daily
- Add comments for important decisions
- Attach relevant documents and evidence
- Link related work items

### 6. Definition of Done
For each PBI, ensure:
- [ ] All acceptance criteria met
- [ ] Code/scripts reviewed
- [ ] Documentation updated
- [ ] Tests passed (where applicable)
- [ ] Stakeholder approval obtained
- [ ] Knowledge transfer completed

## Customizations

### Custom Fields to Consider

1. **Data Object** - Which data object this work item relates to
2. **Source System** - Source system involved
3. **Target System** - Target system involved
4. **Data Volume** - Estimated number of records
5. **Risk Level** - High/Medium/Low risk assessment
6. **Validation Status** - Validation test results
7. **Reconciliation Status** - Reconciliation results

### Custom Work Item Type: Data Migration Task

Consider creating a custom work item type specifically for data migration with fields like:
- Source Table/Object
- Target Table/Object
- Record Count
- Mapping Document Link
- Validation Query
- Reconciliation Query

## Reporting

### Key Metrics to Track

1. **Story Points Completed per Sprint** - Team velocity
2. **Defect Rate** - Data quality issues found
3. **Validation Pass Rate** - % of validation tests passing
4. **Reconciliation Accuracy** - % of records reconciled
5. **Sprint Burndown** - Progress within sprint
6. **Release Burndown** - Progress toward go-live
7. **Blocked Work Items** - Items blocked and duration
8. **Cycle Time** - Time from started to completed

### Executive Dashboard

Create a Power BI dashboard showing:
- Overall program health (Red/Amber/Green)
- Features completed vs. planned
- Key risks and issues
- Upcoming milestones
- Validation and reconciliation results
- Cutover readiness score

## Risk Management

Track risks as work items with type "Risk" or "Impediment":

| Risk Category | Example Work Item |
|--------------|-------------------|
| Data Quality | "High percentage of null values in critical field X" |
| Technical | "Legacy system performance degradation during extraction" |
| Resource | "SME availability limited during peak period" |
| Schedule | "Dependent system delivery delayed" |
| Compliance | "Additional security review required for PII data" |

## Support and Maintenance

### Post-Migration Support Tasks

Create a separate Epic: "Post-Migration Support" with:
- Hypercare period monitoring
- Issue resolution
- Performance tuning
- User support
- Documentation updates
- Lessons learned

## Appendix: Work Item Templates

### Epic Template
```
Title: [Epic Name]
Description: [Business objective and scope]
Acceptance Criteria:
- [ ] [Key outcome 1]
- [ ] [Key outcome 2]
- [ ] [Key outcome 3]
Tags: DataMigration
```

### Feature Template
```
Title: [Feature Name]
Description: [What needs to be accomplished]
Acceptance Criteria:
- [ ] [Criterion 1]
- [ ] [Criterion 2]
Tags: [Relevant tags]
Parent: [Epic link]
```

### PBI Template
```
Title: [Clear, concise title]
Description: As a [role], I need to [action], so that [benefit]
Acceptance Criteria:
- [ ] [Testable criterion 1]
- [ ] [Testable criterion 2]
- [ ] [Testable criterion 3]
Story Points: [1, 2, 3, 5, 8, 13]
Priority: [0-3]
Tags: [Relevant tags]
Parent: [Feature link]
```

### Task Template
```
Title: [Specific task]
Description: [Details of what needs to be done]
Original Estimate: [Hours]
Parent: [PBI link]
```

---

## Getting Help

For questions or issues with this implementation:
1. Refer to [Azure DevOps documentation](https://docs.microsoft.com/en-us/azure/devops/)
2. Contact your Scrum Master or Project Manager
3. Reach out to the Data Migration team lead

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-02-02 | Initial structure created |
