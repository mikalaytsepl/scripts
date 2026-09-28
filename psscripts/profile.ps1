# Check admin privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please, run the script as Administrator."
    Exit
}

# Registry path were profiles are stored
$ProfileListPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
$OrphanedProfiles = @()

Write-Host "Checking user profiles..." -ForegroundColor Cyan

# Get the SIDs for specific user profiles based on SIDs
# Because we can have orphaned profiles for custom system stuff (like splunk forwarders), the safest option is to leave 
# only accounts with SID S-1-5-21, which is for kerberos auth and generally AD: https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-dtyp/81d92bba-d22b-4a8c-908a-554ab29148ab
Get-ChildItem -Path $ProfileListPath | Where-Object { $_.PSChildName -like "*S-1-5-21*" } | ForEach-Object {
    $SidString = $_.PSChildName
    $ProfilePath = Get-ItemProperty -Path $_.PSPath | Select-Object -ExpandProperty ProfileImagePath
    
    try {
        # Try to map SID with domain account 
        $SecurityIdentifier = New-Object System.Security.Principal.SecurityIdentifier($SidString)
        $Account = $SecurityIdentifier.Translate([System.Security.Principal.NTAccount])
        $AccountName = $Account.Value
        $IsOrphan = $false
    }
    catch {
        # If map fails -> Account unknown
        $AccountName = "Account Unknown"
        $IsOrphan = $true

        # Calculate the size of the orphaned profile folder (checked, works accurately to the gui console)
        $sizeBytes = (Get-ChildItem -LiteralPath $ProfilePath -Recurse -File -Force -ErrorAction SilentlyContinue |
                Measure-Object -Property Length -Sum).Sum
    }

    # Save data in an object
    $PerfilObj = [PSCustomObject]@{
        SID          = $SidString
        ProfilePath   = $ProfilePath
        Account       = $AccountName
        IsOrphan   = $IsOrphan
        SizeBytes     = $sizeBytes
        SizeMB        = "{0:N2}" -f ($sizeBytes / 1MB)
    }

    if ($IsOrphan) {
        $OrphanedProfiles += $PerfilObj
    }
}

# --- Show Results ---
if ($OrphanedProfiles.Count -gt 0) {
    Write-Host "`n[ALERT] ($($OrphanedProfiles.Count)) orphaned profiles found (Account Unknown):" -ForegroundColor Yellow
    $OrphanedProfiles | Format-Table -AutoSize

    # in that case we don't have to do any y/n logic while still being somewhat safe
    Read-Host -Prompt "`nPlease review and select whether to delete orphaned profiles. Press Enter to continue or Ctrl+C to cancel." 

    # Iterating over orphaned profiles and deleting each CIM instance (WMI object) to ensure proper cleanup
    foreach ( $orphan in $OrphanedProfiles.SID) {
        # Write-Host "`nDeleting orphaned profile with SID: $orphan" -ForegroundColor Red


        # That's for CIM instance preview: 
        Get-CimInstance Win32_UserProfile |  
            Where-Object {  
            $_.SID -eq $orphan -and
            -not $_.Special -and   # this one is checking whether that's some kind of special account, in case something other then user is going to be logging in with kerberos auth, we don't want to delete that profile
            -not $_.Loaded  # basically triple checking that the user is not loaded at this point
            } |  
            Remove-CimInstance # -WhatIf

        # and we can use Remove-CimInstance to delete the profile
    }

    $totalSizeBytes = ($OrphanedProfiles | Measure-Object -Property SizeBytes -Sum).Sum
    Write-Host "Cleanup completed, orphaned profiles deleted, total size: $("{0:N2}" -f ($totalSizeBytes / 1MB)) MB." -ForegroundColor Green
} else {
    Write-Host "`n[OK] No orphaned profiles found." -ForegroundColor Green
}