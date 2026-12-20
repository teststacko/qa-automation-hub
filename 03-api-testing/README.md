# Module 03: API Testing (Rest Assured + Postman)

End-to-end API testing suite targeting [Restful-Booker](https://restful-booker.herokuapp.com/apidoc/index.html)—covering both **manual exploration (Postman)** and **automated testing (Rest Assured + Java 21 + TestNG)**.

## Tech Stack & Design Pattern
- **Automation:** Rest Assured `5.5.5`, Jackson Databind, JSON Schema Validator, TestNG, Maven, Java 21
- **Design Pattern:** Service Object Model (SOM) — `AuthClient` & `BookingClient` encapsulate HTTP logic; `Booking` & `BookingDates` POJOs handle serialization/deserialization
- **Manual Testing:** Exported Postman collection & environment with variable chaining (`token`, `bookingId`) and `pm.test()` assertions
- **CI/CD:** Path-filtered GitHub Actions workflow (`api-rest-assured.yml`) uploading Surefire/TestNG reports

## Test Coverage (8 Automated Tests)
- **Chained E2E CRUD (`BookingCrudTest`):**
  1. `POST /auth` — Generate and store auth token
  2. `POST /booking` — Create booking and capture `bookingid`
  3. `GET /booking/{id}` — Validate response against `schemas/booking-schema.json` and POJO fields
  4. `PUT /booking/{id}` — Update booking using `Cookie: token=...`
  5. `DELETE /booking/{id}` — Expect `201 Created` (Restful-Booker behavior), then confirm follow-up `GET` returns `404`
- **Negative Tests (`NegativeApiTest`):**
  6. `GET /booking/99999999` → `404 Not Found`
  7. `PUT /booking/1` with invalid token → `403 Forbidden`
  8. `DELETE /booking/1` with invalid token → `403 Forbidden`

## Run Locally
```bash
# Run Rest Assured suite
mvn -f 03-api-testing/pom.xml test

# Open HTML report
start 03-api-testing/target/surefire-reports/emailable-report.html