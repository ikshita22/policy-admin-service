Quick Start (no Docker, no Postgres)

Requirements
- A network connection (the helper will download a portable JDK 17 and Maven if you don't have them installed).
- PowerShell on Windows or a POSIX shell on macOS/Linux.

Run (Windows)
1. Open PowerShell in the project root.
2. Run: .\run-local.ps1

Run (macOS / Linux)
1. Open a terminal in the project root.
2. Make the script executable: chmod +x run-local.sh
3. Run: ./run-local.sh

What this does
- If java and mvn are installed on your machine, it uses them. If not, it downloads a portable Temurin JDK 17 and Apache Maven to .localjdk and .localmaven, updates PATH and runs the Spring Boot app.
- The app will start on port 8080 and the H2 console is available at http://localhost:8080/h2-console.

Demo curl examples
# 1) Create a customer
curl -s -X POST http://localhost:8080/api/v1/customers -H 'Content-Type: application/json' -d '{"firstName":"Asha","lastName":"Shah","email":"asha@example.com","phoneNumber":"9999999999","dateOfBirth":"1990-01-01","address":{"street":"1 Main St","city":"Pune","state":"MH","zipCode":"411001","country":"India"}}'

# 2) Create a quote (use customerId from response above or inline customer)
curl -s -X POST http://localhost:8080/api/v1/quotes -H 'Content-Type: application/json' -d '{"customer":{"firstName":"Asha","lastName":"Shah","email":"asha@example.com","phoneNumber":"9999999999","dateOfBirth":"1990-01-01","address":{"street":"1 Main St","city":"Pune","state":"MH","zipCode":"411001","country":"India"}},"riskProfile":{"propertyValue":5000000,"yearBuilt":2015,"constructionType":"CONCRETE","address":{"street":"1 Main St","city":"Pune","state":"MH","zipCode":"411001","country":"India"},"priorClaimsCount":0,"hasSecuritySystem":true,"floodZone":false},"coverageType":"STANDARD","coverageAmount":3000000}'

# 3) Bind a quote
curl -s -X POST http://localhost:8080/api/v1/policies/bind -H 'Content-Type: application/json' -d '{"quoteId":"<quote-id>"}'

# 4) List rating rules
curl -s http://localhost:8080/api/v1/rating-rules
