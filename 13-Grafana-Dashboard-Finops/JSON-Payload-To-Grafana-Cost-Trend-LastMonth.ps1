using namespace System.Net

param($Request)

# Cache file
$cacheFile = "D:\home\data\JSON-Payload-Cost-Trend.json" 

try {

    #--------------------------------------------------
    # Check Cache First
    #--------------------------------------------------

    if (Test-Path $cacheFile)
    {
        $cacheAge = (Get-Date) - (Get-Item $cacheFile).LastWriteTime

        if ($cacheAge.TotalMinutes -lt 60)
        {

            $cachedResult = Get-Content $cacheFile -Raw
            
            Push-OutputBinding -Name Response -Value (
                [HttpResponseContext]@{
                    StatusCode = 200
                    Headers = @{
                        "Content-Type" = "application/json"
                    }
                    Body = $cachedResult
                }

            )

            return
        }
    }

    Write-Host "FinOps API started"

    $tenantId = $env:TENANT_ID
    $clientId = $env:CLIENT_ID
    $clientSecret = $env:CLIENT_SECRET
    $subscriptionId = $env:SUBSCRIPTION_ID

    $tokenBody = @{
        client_id     = $clientId
        client_secret = $clientSecret
        scope         = "https://management.azure.com/.default"
        grant_type    = "client_credentials"
    }

    $tokenResponse = Invoke-RestMethod `
        -Method Post `
        -Uri "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/token" `
        -Body $tokenBody

    $token = $tokenResponse.access_token

    Write-Host "Access token acquired"

    $queryBody = @{
        type = "ActualCost"
        timeframe = "Custom"
        timePeriod = @{
            from = (Get-Date).AddDays(-30).ToString("yyyy-MM-ddT00:00:00Z")
            to   = (Get-Date).ToString("yyyy-MM-ddT23:59:59Z")
            }
        dataset = @{
            granularity = "Daily"
            aggregation = @{
                totalCost = @{
                    name = "Cost"
                    function = "Sum"
                }
            }
            grouping = @(
                @{
                    type = "Dimension"
                    name = "ServiceName"
                }
            )
        }
    } | ConvertTo-Json -Depth 20

    $result = Invoke-RestMethod `
        -Method Post `
        -Uri "https://management.azure.com/subscriptions/$subscriptionId/providers/Microsoft.CostManagement/query?api-version=2023-03-01" `
        -Headers @{
            Authorization = "Bearer $token"
        } `
        -ContentType "application/json" `
        -Body $queryBody

    Write-Host "Cost Management API successful"

    $result | ConvertTo-Json -Depth 100 | Set-Content $cacheFile

    Push-OutputBinding -Name Response -Value (
        [HttpResponseContext]@{
            StatusCode = 200
            Headers = @{
                "Content-Type" = "application/json"
            }
            Body = ($result | ConvertTo-Json -Depth 100)
        }
    )

}
catch {

    Write-Host $_.Exception.Message

    if ($_.Exception.Message -like "*429*")
    {
        if (Test-Path $cacheFile)
        {
            Write-Host "429 received. Returning cached data."

            $cachedResult = Get-Content $cacheFile -Raw

            Push-OutputBinding -Name Response -Value (
                [HttpResponseContext]@{
                    StatusCode = 200
                    Headers = @{
                        "Content-Type" = "application/json"
                    }
                    Body = $cachedResult
                }
            )

            return
        }
    }

    Push-OutputBinding -Name Response -Value (
        [HttpResponseContext]@{
            StatusCode = 500
            Body = @{
                error = $_.Exception.Message
            } | ConvertTo-Json
        }
    )
}