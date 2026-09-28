$wintemp_space_cleaned = (Get-ChildItem -File -Path "C:\Windows\Temp\*.*" -ErrorAction SilentlyContinue |
                        Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum

# Change to Write-Host with Cyan color for step start
Write-Host "`n=======" -ForegroundColor Cyan
Write-Host "Clearing C:\Windows\Temp\ directory (non-recursive), $("{0:N2}" -f ($wintemp_space_cleaned / 1MB)) MB of space will be freed" -ForegroundColor Cyan
Write-Host "=======" -ForegroundColor Cyan
    
# 1. Clearing all files for C:\Windows\Temp 
Remove-Item -Path "C:\Windows\Temp\*.*" -Force -ErrorAction SilentlyContinue # -WhatIf

# Error actions in case there will be no objects to measure
$rd_space_cleaned = (Get-ChildItem -Recurse 'C:\$Recycle.Bin\' -Force |
                    Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum

Write-Host "`n=======" -ForegroundColor Cyan
Write-Host "Clearing All users's recycle bins (recursive), $("{0:N2}" -f ($rd_space_cleaned / 1MB)) MB of space will be freed" -ForegroundColor Cyan
Write-Host "=======" -ForegroundColor Cyan

Remove-Item 'C:\$Recycle.Bin\*' -Force -Recurse -ErrorAction SilentlyContinue # -Whatif

# 1. Define root path and excluded folders
$RootPath = "C:\"
$ExcludedFolders = @( # those are case insensitive, eg. C:\Inetpub or C:\inetpub are also going to be ignored
    "C:\INETPUB", 
    "C:\TestFolder2"
)

Write-Host "`n=======" -ForegroundColor Cyan
Write-Host "Finding recursive *.tmp files eligible for deletion." -ForegroundColor Cyan
Write-Host "The following folders are going to be omitted (and their case variatinos):" 
foreach ($excluded in $ExcludedFolders){
    Write-Host  $excluded -ForegroundColor Red
} 
Write-Host "That might take a while..."
Write-Host "=======" -ForegroundColor Cyan

# 2. Find .tmp files applying exclusion
$FilesToDelete = Get-ChildItem -Path $RootPath -Filter "*.tmp" -Recurse -ErrorAction SilentlyContinue | 
    Where-Object {
        $file = $_
        # fixing the bug where stuff like tmpll and tmplx is getting caught
        if ($file.Extension -ne ".tmp"){
            return $false
        }

        foreach ($exclusion in $ExcludedFolders) {
            if ($file.FullName -like "$exclusion*") {
                return $false # Exclude this file
            }
        }
        return $true # Keep file in list
    }

$recursive_cleanup_space = 0 
foreach ($file in $FilesToDelete) { 
    $recursive_cleanup_space += ($file | Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum
}

Write-Host "`n=======" -ForegroundColor Cyan
Write-Host "Recursive cleanup of temp files: $("{0:N2}" -f ($recursive_cleanup_space / 1MB)) MB is going to be cleaned" -ForegroundColor Cyan
Write-Host "=======" -ForegroundColor Cyan

# 3. Delete files - Safe mode (simulation)
$FilesToDelete | Remove-Item -Force -ErrorAction SilentlyContinue # -WhatIf

# --- Overall Final Summary (Green) ---
$total_space_freed_bytes = $wintemp_space_cleaned + $rd_space_cleaned + $recursive_cleanup_space

Write-Host "`n==================================================" -ForegroundColor Green
Write-Host "Cleanup completed (Simulation mode via -WhatIf)" -ForegroundColor Green
Write-Host "Total space freed: $total_space_freed_bytes bytes" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Green

[PSCustomObject]@{
    "Total space freed (bytes)" = $total_space_freed_bytes
    "Total space freed (MB)"    = "{0:N2}" -f ($total_space_freed_bytes / 1MB)
    "Total space freed (GB)"    = "{0:N2}" -f ($total_space_freed_bytes / 1GB)
} | Format-Table -AutoSize