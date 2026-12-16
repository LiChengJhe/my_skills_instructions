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

    $pairs = foreach ($key in $Query.Keys) {
        '{0}={1}' -f [Uri]::EscapeDataString([string]$key),
                      [Uri]::EscapeDataString([string]$Query[$key])
    }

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

        $total = [int]$response.total
        $paging = $response.paging
        if ($paging -and $paging.total) {
            $total = [int]$paging.total
        }

        if ($all.Count -ge $total) {
            break
        }

        if ($collection.Count -eq 0) {
            throw "Sonar API pagination stopped before total $total was reached for $Path."
        }

        $page++

        if ($page -gt 10000) {
            throw "Sonar API pagination exceeded 10000 pages for $Path."
        }
    }

    return [PSCustomObject]@{
        Total = $total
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
    metricKeys = 'bugs,vulnerabilities,code_smells,security_hotspots,duplicated_lines_density,coverage,ncloc,alert_status,quality_gate_details'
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
$analyses = Invoke-SonarGet -Path '/api/project_analyses/search' -Query $analysisQuery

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
