# Renewal reminder Azure Function

Set `POLICY_API_URL` to the deployed API base URL. Deploy with Azure Functions Core Tools; the timer runs daily at 09:00 UTC and logs each policy returned by `/api/v1/policies/expiring-soon?withinDays=30`. Logging is intentionally the demo notification channel; SendGrid can be added without changing the API.
