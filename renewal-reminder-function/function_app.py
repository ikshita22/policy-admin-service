"""Azure Functions timer trigger for policy renewal reminders."""
import logging, os, requests
import azure.functions as func
app = func.FunctionApp()
@app.timer_trigger(schedule="0 0 9 * * *", arg_name="timer", use_monitor=True)
def renewal_reminder(timer: func.TimerRequest) -> None:
    url = os.environ["POLICY_API_URL"].rstrip("/") + "/api/v1/policies/expiring-soon?withinDays=30"
    response = requests.get(url, timeout=15); response.raise_for_status()
    for policy in response.json(): logging.info("Renewal reminder: %s expires %s", policy["policyNumber"], policy["expirationDate"])
