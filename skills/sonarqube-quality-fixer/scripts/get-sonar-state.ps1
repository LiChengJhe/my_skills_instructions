param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9_.:-]+$')]
    [string]$ProjectKey,

    [string]$Branch,

    [string]$PullRequest,

    [string]$ServerUrl = $env:SONAR_HOST_URL,

    [ValidateRange(1, 500)]
    [int]$PageSize = 500,

    [switch]$IncludeResolved,

    [string]$OutputJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($ServerUrl)) {
    throw 'SONAR_HOST_URL or -ServerUrl is required.'
}

if ([string]::IsNullOrWhiteSpace($env:SONAR_TOKEN)) {
    throw 'SONAR_TOKEN is required.'
}

if (-not [string]::IsNullOrWhiteSpace($Branch) -and
    -not [string]::IsNullOrWhiteSpace($PullRequest)) {
    throw 'Specify either -Branch or -PullRequest, not both.'
}

$Token = $env:SONAR_TOKEN
$ServerUrl = $ServerUrl.TrimEnd('/')
$basicBytes = [System.Text.Encoding]::UTF8.GetBytes("${Token}:")
$headers = @{
    Authorization = 'Basic ' + [Convert]::ToBase64String($basicBytes)
    Accept = 'application/json'
}

function Invoke-SonarGet {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $false)]
        [hashtable]$Query = @{}
    )

    $pairs = @(
        foreach ($key in $Query.Keys) {
        '{0}={1}' -f [Uri]::EscapeDataString([string]$key),
                      [Uri]::EscapeDataString([string]$Query[$key])
        }
    )

    $uri = "$ServerUrl$Path"
    if ($pairs.Count -gt 0) {
        $uri += '?' + ($pairs -join '&')
    }

    return Invoke-RestMethod -Method Get -Uri $uri -Headers $headers
}

function Get-SonarPages {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$CollectionName,

        [Parameter(Mandatory = $true)]
        [hashtable]$BaseQuery
    )

    $all = @()
    $page = 1

    while ($true) {
        $query = @{}
        foreach ($key in $BaseQuery.Keys) {
            $query[$key] = $BaseQuery[$key]
        }
        $query['ps'] = $PageSize
        $query['p'] = $page

        $response = Invoke-SonarGet -Path $Path -Query $query
        $collection = @($response.$CollectionName)

        if ($collection.Count -gt 0) {
            $all += $collection
        }

        $total = $null
        if ($response.PSObject.Properties.Name -contains 'paging') {
            $paging = $response.paging
            if ($paging -and $paging.PSObject.Properties.Name -contains 'total') {
                $total = [int]$paging.total
            }
        }
        if ($null -eq $total -and
            $response.PSObject.Properties.Name -contains 'total') {
            $total = [int]$response.total
        }

        if ($null -ne $total) {
            if ($all.Count -ge $total) {
                break
            }
            if ($collection.Count -eq 0) {
                throw "Sonar API pagination stopped before total $total was reached for $Path."
            }
        } else {
            if ($collection.Count -eq 0) {
                break
            }
            if ($collection.Count -lt $PageSize) {
                break
            }
        }

        $page++

        if ($page -gt 10000) {
            throw "Sonar API pagination exceeded 10000 pages for $Path."
        }
    }

    if ($null -eq $total) {
        $total = $all.Count
    }

    return [PSCustomObject]@{
        Total = [int]$total
        Items = $all
    }
}

$scopeQuery = @{}
if (-not [string]::IsNullOrWhiteSpace($Branch)) {
    $scopeQuery['branch'] = $Branch
}
if (-not [string]::IsNullOrWhiteSpace($PullRequest)) {
    $scopeQuery['pullRequest'] = $PullRequest
}

$projectBranches = Invoke-SonarGet `
    -Path '/api/project_branches/list' `
    -Query @{ project = $ProjectKey }

if (-not [string]::IsNullOrWhiteSpace($Branch)) {
    $branchNames = @($projectBranches.branches | ForEach-Object { $_.name })
    if ($branchNames -notcontains $Branch) {
        throw "Branch '$Branch' was not found for project '$ProjectKey'."
    }
}

if ([string]::IsNullOrWhiteSpace($Branch) -and
    [string]::IsNullOrWhiteSpace($PullRequest)) {
    $mainBranch = @($projectBranches.branches | Where-Object { $_.isMain }) |
        Select-Object -First 1
    if ($mainBranch) {
        $Branch = [string]$mainBranch.name
        $scopeQuery['branch'] = $Branch
    }
}

$issueQuery = @{
    componentKeys = $ProjectKey
}
if (-not $IncludeResolved) {
    $issueQuery['resolved'] = 'false'
    $issueQuery['statuses'] = 'OPEN,CONFIRMED,REOPENED'
}
foreach ($key in $scopeQuery.Keys) {
    $issueQuery[$key] = $scopeQuery[$key]
}

$hotspotQuery = @{
    projectKey = $ProjectKey
}
foreach ($key in $scopeQuery.Keys) {
    $hotspotQuery[$key] = $scopeQuery[$key]
}

$issues = Get-SonarPages `
    -Path '/api/issues/search' `
    -CollectionName 'issues' `
    -BaseQuery $issueQuery

$hotspots = Get-SonarPages `
    -Path '/api/hotspots/search' `
    -CollectionName 'hotspots' `
    -BaseQuery $hotspotQuery

$measureQuery = @{
    component = $ProjectKey
    metricKeys = 'bugs,vulnerabilities,code_smells,security_hotspots,duplicated_lines,duplicated_blocks,duplicated_lines_density,coverage,ncloc,alert_status,quality_gate_details'
}
foreach ($key in $scopeQuery.Keys) {
    $measureQuery[$key] = $scopeQuery[$key]
}
$measures = Invoke-SonarGet -Path '/api/measures/component' -Query $measureQuery

$qualityGateQuery = @{
    projectKey = $ProjectKey
}
foreach ($key in $scopeQuery.Keys) {
    $qualityGateQuery[$key] = $scopeQuery[$key]
}
$qualityGate = Invoke-SonarGet -Path '/api/qualitygates/project_status' -Query $qualityGateQuery

$project = Invoke-SonarGet `
    -Path '/api/components/show' `
    -Query @{ component = $ProjectKey }

$analysisQuery = @{
    project = $ProjectKey
    ps = 1
}
foreach ($key in $scopeQuery.Keys) {
    $analysisQuery[$key] = $scopeQuery[$key]
}
$analyses = Invoke-SonarGet -Path '/api/project_analyses/search' -Query $analysisQuery

$qualityProfiles = $null
try {
    $qualityProfiles = Invoke-SonarGet `
        -Path '/api/qualityprofiles/search' `
        -Query @{ project = $ProjectKey }
} catch {
    $qualityProfiles = [PSCustomObject]@{
        Unsupported = $true
        Message = 'Quality profiles are not available from this Sonar server API.'
    }
}

$sourceSettings = $null
try {
    $sourceSettings = Invoke-SonarGet `
        -Path '/api/settings/values' `
        -Query @{
            component = $ProjectKey
            keys = 'sonar.sources,sonar.tests,sonar.exclusions,sonar.test.inclusions,sonar.coverage.jacoco.xmlReportPaths,sonar.cs.opencover.reportsPaths,sonar.cs.dotcover.reportsPaths,sonar.cs.vscoveragexml.reportsPaths'
        }
} catch {
    $sourceSettings = [PSCustomObject]@{
        Unsupported = $true
        Message = 'Source/test/coverage settings are not available from this Sonar server API.'
    }
}

$currentTasks = $null
try {
    $currentTasks = Invoke-SonarGet `
        -Path '/api/ce/activity' `
        -Query @{
            component = $ProjectKey
            ps = 5
        }
} catch {
    $currentTasks = [PSCustomObject]@{
        Unsupported = $true
        Message = 'Current computation tasks are not available from this Sonar server API.'
    }
}

$result = [PSCustomObject]@{
    ServerUrl = $ServerUrl
    ProjectKey = $ProjectKey
    Branch = $Branch
    PullRequest = $PullRequest
    IncludeResolved = [bool]$IncludeResolved
    Project = $project
    RetrievedAt = [DateTime]::UtcNow.ToString('o')
    Issues = [PSCustomObject]@{
        Total = $issues.Total
        Items = $issues.Items
    }
    Hotspots = [PSCustomObject]@{
        Total = $hotspots.Total
        Items = $hotspots.Items
    }
    Measures = $measures
    QualityGate = $qualityGate
    LatestAnalyses = $analyses
    QualityProfiles = $qualityProfiles
    SourceSettings = $sourceSettings
    CurrentTasks = $currentTasks
    ProjectBranches = $projectBranches
}

$json = $result | ConvertTo-Json -Depth 100

if (-not [string]::IsNullOrWhiteSpace($OutputJson)) {
    $directory = Split-Path -Parent $OutputJson
    if (-not [string]::IsNullOrWhiteSpace($directory)) {
        [void](New-Item -ItemType Directory -Force -Path $directory)
    }
    Set-Content -LiteralPath $OutputJson -Value $json -Encoding UTF8
}

$json
