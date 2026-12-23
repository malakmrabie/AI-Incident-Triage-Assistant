# AI Incident Triage Assistant (n8n)

A single n8n workflow that receives IT incident reports, triages them with Google Gemini, logs them to Google Sheets, sends a Gmail notification and returns the analysis to the caller.

## Architecture

```mermaid
flowchart LR
  A[Webhook] --> B[Edit Fields] --> C{If: fields present?}
  C -- false --> R1[Respond 400]
  C -- true --> D[AI Agent + Gemini + Output Parser]
  D -- error --> R2[Respond 502]
  D -- success --> E[Google Sheets] --> F{Switch: severity}
  F -- Critical/High --> G[Gmail: urgent]
  F -- Medium/Low --> H[Gmail: normal]
  G --> R3[Respond 200]
  H --> R3
```

## Input

`POST /webhook/incident-triage`

```json
{
  "title": "Payment is down",
  "description": "Customers cannot pay",
  "service": "payment-api",
  "affected_users": 1200,
  "reported_by": "ops@example.com"
}
```

## AI output

`category`, `severity` (Critical/High/Medium/Low), `priority` (P1-P4), `impact`, `possible_cause` (hypotheses, not confirmed facts), `recommended_actions`. The assistant only advises and has no tools to make technical changes.

## Setup

1. Import the workflow JSON into n8n.
2. Connect credentials for Gemini (n8n Gateway credits or your own API key), Google Sheets and Gmail.
3. Create a sheet named `Incident Tracker` with these headers: `timestamp, title, description, service, affected_users, reported_by, category, severity, priority, impact, possible_cause, recommended_actions`.
4. Select that sheet in the Google Sheets node and set your address in both Gmail nodes.
5. Publish the workflow.

## Testing

Set your webhook URL in `test_cases.ps1`, then run it in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\test_cases.ps1
```

Severity is decided by the model, so the levels in the script are expectations and may differ slightly between runs.

## Error handling

| Failure | Behaviour |
|---|---|
| Missing required field | `400`, nothing is logged or emailed |
| AI call or invalid AI output | Retried, then `502` |
| Google Sheets failure | Workflow continues, response has `recorded: false` |
| Gmail failure | Response has `notified: false` |

## Limitations

The webhook has no authentication. Add it before any real use.
