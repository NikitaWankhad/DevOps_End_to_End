$RB_CONFIG_ADDRESS = "https://config-restaurantbridge-perf01-el.naperf01.us-east-1.stage.digitalecp.mcd.com"
$throttle_ms = 0

$restaurantIDs = $(wget https://$RB_CONFIG_ADDRESS/api/v1/restaurants | convertfrom-json);
$total = $restaurantIDs.Length
$totalNumberLength = $total.ToString().Length

Write-Host "$total restaurants found .."

$processing = 0
$start = 0
foreach($restaurantID in $restaurantIDs)
{
    $processing++
    if ($processing -lt $start) { continue; }
    $percentDone = [string]::Format("{0,6:###.00}",[math]::Round((100 * $processing)/$total,2))
    $processingDone = $processing.ToString().PadLeft($totalNumberLength)
    Write-Host "[ $percentDone % ] : [$processingDone/$total] : Reload/Warm up $restaurantID .. $(If ((wget -Method Put https://$RB_CONFIG_ADDRESS/diagnostic/caches/reload/$restaurantID | Select-Object -ExpandProperty 'StatusCode') -eq '200') {"OK"} Else {"ERROR !!"})"
    Start-Sleep -Milliseconds $throttle_ms
}