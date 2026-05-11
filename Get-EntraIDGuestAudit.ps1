<#
.SYNOPSIS
    Comprehensive Guest User Identity Governance Audit for Entra ID.
.DESCRIPTION
    This script connects to Microsoft Graph to identify all guest accounts.
    It captures critical metadata including Display Name, Mail, Account Status, 
    and the "External User State" to identify unredeemed invitations.
.PARAMETER ExportPath
    The local directory path where the CSV report will be saved.
.EXAMPLE
    .\Get-EntraIDGuestAudit.ps1 -ExportPath "C:\Reports"
#>

param (
    [Parameter(Mandatory=$false)]
    [string]$ExportPath = "$HOME\Desktop\GuestAudit.csv"
)

# 1. Module Pre-requisite Check
if (-not (Get-Module -ListAvailable Microsoft.Graph.Users)) {
    Write-Error "The Microsoft.Graph.Users module is required. Please run: Install-Module Microsoft.Graph"
    return
}

# 2. Secure Connection Logic
Write-Host "Checking Microsoft Graph Connection..." -ForegroundColor Cyan
try {
    # Requesting specific Scopes required for the audit (Least Privilege Principle)
    Connect-MgGraph -Scopes "User.Read.All" -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph. Check permissions."
    return
}

# 3. Data Extraction and Object Construction
Write-Host "Gathering Guest User data from Tenant..." -ForegroundColor Yellow
$GuestUsers = Get-MgUser -Filter "UserType eq 'Guest'" -Property DisplayName, Mail, UserPrincipalName, AccountEnabled, ExternalUserState -All

# 4. Processing Results
$Report = $GuestUsers | Select-Object DisplayName, Mail, UserPrincipalName, `
    @{Name="AccountActive"; Expression={$_.AccountEnabled}}, `
    @{Name="InvitationStatus"; Expression={$_.ExternalUserState}}

# 5. Output and Export
if ($Report) {
    $Report | Export-Csv -Path $ExportPath -NoTypeInformation
    Write-Host "SUCCESS: $($Report.Count) Guest accounts found." -ForegroundColor Green
    Write-Host "Audit report exported to: $ExportPath" -ForegroundColor White
}
else {
    Write-Host "COMPLETED: No Guest accounts found in this tenant." -ForegroundColor Gray
}

# 6. Housekeeping
# Disconnect-MgGraph
