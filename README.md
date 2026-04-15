# Employee Onboarding Portal

## Overview
A SharePoint Online onboarding hub that guides new starters through their first weeks. Combines a checklist-driven task list, automated document provisioning, Teams channel setup, and manager notifications.

## Features
- Automated onboarding checklist per role/department
- New starter document pack (auto-populated from HR data)
- Power Automate flow triggers on new list item (new employee)
- Microsoft Teams channel created automatically
- Manager and buddy assignment workflows
- Progress tracking dashboard
- Welcome page with personalised content

## Project Structure
```
03-employee-onboarding-portal/
├── scripts/
│   ├── Provision-Onboarding.ps1       # Site + lists + columns
│   ├── Create-OnboardingChecklist.ps1 # Template tasks per role
│   └── New-StarterProvisioning.ps1    # Run per new starter
├── templates/
│   └── onboarding-template.xml        # PnP site template
├── config/
│   ├── onboarding-config.json         # Site settings
│   └── checklist-tasks.json           # Tasks by department/role
├── flows/
│   └── new-starter-flow-README.md     # Power Automate setup guide
└── docs/
    └── provisioning-guide.md
```

## Lists

### New Starters
| Column | Type | Description |
|--------|------|-------------|
| Title | Text | Full name |
| StartDate | Date | First day |
| Department | Choice | Department |
| Role | Text | Job title |
| Manager | Person | Line manager |
| Buddy | Person | Onboarding buddy |
| TeamsChannelUrl | Text | Auto-created Teams channel |
| Status | Choice | Invited / Active / Complete |
| CompletionPct | Number | % checklist complete |

### Onboarding Tasks (per starter)
| Column | Type | Description |
|--------|------|-------------|
| TaskName | Text | Task description |
| Category | Choice | IT Setup / HR Docs / Training / Access |
| AssignedTo | Person | Who completes it |
| DueDate | Date | Calculated from StartDate |
| Completed | Boolean | Done flag |
| StarterID | Lookup | Links to New Starters list |

## Automated Flow: New Starter Trigger
When a row is added to **New Starters**:
1. Create personalised checklist tasks from template (role-based)
2. Send welcome email to new starter
3. Notify manager with action list
4. Create a private Teams channel `Onboarding - [Name]`
5. Share onboarding documents folder with new starter
6. Schedule Day 1, Week 1, Month 1 check-in reminders

## Quick Start
```powershell
Connect-PnPOnline -Url "https://yourtenant.sharepoint.com/sites/onboarding" -Interactive
.\scripts\Provision-Onboarding.ps1
.\scripts\Create-OnboardingChecklist.ps1 -ConfigPath ".\config\checklist-tasks.json"
```

## License
MIT
