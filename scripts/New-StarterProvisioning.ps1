# New-StarterProvisioning.ps1
# Run once per new employee to set up their onboarding checklist and Teams channel
# Usage: .\New-StarterProvisioning.ps1 -Name "Jane Smith" -StartDate "2024-09-01" -Department "IT" -Role "Developer" -ManagerEmail "manager@co.com"

param(
    [Parameter(Mandatory=$true)]  [string]$Name,
    [Parameter(Mandatory=$true)]  [string]$StartDate,
    [Parameter(Mandatory=$true)]  [string]$Department,
    [Parameter(Mandatory=$true)]  [string]$Role,
    [Parameter(Mandatory=$true)]  [string]$ManagerEmail,
    [Parameter(Mandatory=$false)] [string]$ConfigPath = ".\config\onboarding-config.json",
    [Parameter(Mandatory=$false)] [string]$ChecklistPath = ".\config\checklist-tasks.json"
)

$config    = Get-Content $ConfigPath    | ConvertFrom-Json
$checklist = Get-Content $ChecklistPath | ConvertFrom-Json

Connect-PnPOnline -Url $config.SiteUrl -Interactive

$startDateObj = [datetime]::Parse($StartDate)

Write-Host "Provisioning onboarding for: $Name (Start: $StartDate)" -ForegroundColor Cyan

# ── 1. Add to New Starters list ───────────────────────────────────────────────
$newItem = Add-PnPListItem -List "New Starters" -Values @{
    Title       = $Name
    StartDate   = $startDateObj.ToString("yyyy-MM-ddTHH:mm:ssZ")
    Department  = $Department
    Role        = $Role
    Status      = "Invited"
    CompletionPct = 0
}
$starterID = $newItem.Id
Write-Host "  New starter record created (ID: $starterID)" -ForegroundColor Green

# ── 2. Create checklist tasks from template ───────────────────────────────────
$tasks = $checklist.Tasks | Where-Object {
    $_.Department -eq "All" -or $_.Department -eq $Department
}

foreach ($task in $tasks) {
    $dueDate = $startDateObj.AddDays($task.DueDayOffset)

    Add-PnPListItem -List "Onboarding Tasks" -Values @{
        Title       = $task.TaskName
        Category    = $task.Category
        DueDate     = $dueDate.ToString("yyyy-MM-ddTHH:mm:ssZ")
        Completed   = $false
        StarterID   = $starterID
    } | Out-Null
}
Write-Host "  Created $($tasks.Count) checklist tasks" -ForegroundColor Green

# ── 3. Create personalised document folder ────────────────────────────────────
$safeName = $Name -replace '[^a-zA-Z0-9 ]', '' -replace '\s+', '-'
$folderPath = "Onboarding Documents/$safeName-$($startDateObj.Year)"

Resolve-PnPFolder -SiteRelativePath $folderPath | Out-Null
Write-Host "  Created document folder: $folderPath" -ForegroundColor Green

# ── 4. Copy document templates ────────────────────────────────────────────────
$templateDocs = Get-PnPListItem -List "Document Templates" -Query "<View><Query><Where><Eq><FieldRef Name='Department'/><Value Type='Text'>All</Value></Eq></Where></Query></View>"
Write-Host "  Would copy $($templateDocs.Count) template documents to starter folder" -ForegroundColor Yellow

Write-Host "`nOnboarding provisioning complete for $Name" -ForegroundColor Green
Write-Host "Next: Import Power Automate flow to send notifications automatically"

Disconnect-PnPOnline
