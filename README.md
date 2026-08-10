# Policy Administration & Rating Microservice

**Quick Start (no Docker, no Postgres needed)**

See [QUICK_START.md](./QUICK_START.md) for a single-command local run and ready-to-copy curl examples to demo the quote → bind → policy flow.



A Java 17 / Spring Boot API modelling a simplified P&C home-insurance policy workflow: quote, bind, endorse, renew, and cancel. It demonstrates a configuration-led rating engine: premium factors are Flyway-seeded PostgreSQL rows, so underwriters can update rules without redeploying the service.

## Architecture

`REST API → service layer → Spring Data repositories → PostgreSQL`. The independently deployable `renewal-reminder-function` Azure timer calls the expiring-policies endpoint daily. Actuator health endpoints support container and Kubernetes probes.

## Run

```bash
docker-compose up --build
# Swagger UI: http://localhost:8080/swagger-ui.html
mvn test
```

## API reference

| Method | Path | Purpose |
|---|---|---|
| POST/GET | `/api/v1/customers` | Create or search customers |
| POST/GET | `/api/v1/quotes` | Create/list quotes |
| POST | `/api/v1/quotes/{id}/recalculate` | Re-rate an existing quote |
| POST | `/api/v1/policies/bind` | Bind an unexpired quote |
| GET/PATCH | `/api/v1/policies/{id}`, `/cancel`, `/renew` | Policy lifecycle |
| POST/GET | `/api/v1/policies/{id}/endorsements` | Apply/list endorsements |
| GET | `/api/v1/policies/expiring-soon?withinDays=30` | Renewal batch source |
| GET/POST/PUT | `/api/v1/rating-rules` | Manage rating configuration |

## Lifecycle example

```bash
# Create a quote with either customerId or an inline customer object.
curl -X POST localhost:8080/api/v1/quotes -H 'Content-Type: application/json' -d '{"customer":{"firstName":"Asha","lastName":"Shah","email":"asha@example.com","phoneNumber":"9999999999","dateOfBirth":"1990-01-01","address":{"street":"1 Main St","city":"Pune","state":"MH","zipCode":"411001","country":"India"}},"riskProfile":{"propertyValue":5000000,"yearBuilt":2015,"constructionType":"CONCRETE","address":{"street":"1 Main St","city":"Pune","state":"MH","zipCode":"411001","country":"India"},"priorClaimsCount":0,"hasSecuritySystem":true,"floodZone":false},"coverageType":"STANDARD","coverageAmount":3000000}'
# Bind using the returned quote id.
curl -X POST localhost:8080/api/v1/policies/bind -H 'Content-Type: application/json' -d '{"quoteId":"<quote-id>"}'
curl -X PATCH localhost:8080/api/v1/policies/<policy-id>/renew
curl -X PATCH localhost:8080/api/v1/policies/<policy-id>/cancel -H 'Content-Type: application/json' -d '{"reason":"Customer request"}'
```

## Configurable rating

`BASE_RATE` starts at ₹1.50 per ₹1,000 of coverage. Multipliers, flood/claims surcharges and security discounts are all stored in `rating_rules`; the result includes an itemized JSON breakdown. For example, `PUT /api/v1/rating-rules/BASE_RATE` with `{"value":2.00}` changes the price of every subsequent quote immediately.

## Deployment and scope

Use the provided multi-stage Docker image, `k8s/` manifests (replace the example secret), and Azure Function folder. Authentication, payments, and a frontend are deliberate next steps rather than part of this API-only demo.

## Sprint breakdown

1. Domain model and Flyway schema.
2. Rating engine and quote flow.
3. Binding, renewals, cancellations, and endorsements.
4. Docker, Kubernetes, and renewal timer.
5. Automated testing and documentation.
