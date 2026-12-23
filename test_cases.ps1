# Publish the workflow first: this script uses the Production URL.
$url = "https://YOUR-INSTANCE.app.n8n.cloud/webhook/incident-triage"

function Send-Incident($name, $data) {
    Write-Host "`n=== $name ===" -ForegroundColor Cyan
    try {
        Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json" `
            -Body ($data | ConvertTo-Json) | ConvertTo-Json -Depth 5
    } catch {
        Write-Host $_.ErrorDetails.Message -ForegroundColor Yellow
    }
}

function New-Incident($title, $description, $service, $users) {
    @{ title = $title; description = $description; service = $service
       affected_users = $users; reported_by = "ops@example.com" }
}

Send-Incident "1. Expected Critical" (New-Incident "Payment is down" "All customers cannot pay" "payment-api" 1200)
Send-Incident "2. Expected High" (New-Incident "Login failures" "About 30% of logins fail, retrying sometimes works" "auth-service" 300)
Send-Incident "3. Expected Medium" (New-Incident "Slow reports" "Monthly reports take 5 minutes instead of 30 seconds" "reporting" 25)
Send-Incident "4. Expected Low" (New-Incident "Typo on help page" "A small spelling mistake in the FAQ" "website" 1)
Send-Incident "5. Missing fields (expect rejected)" @{ title = "Payment is down" }
