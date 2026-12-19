
# 01 — Selenium + Java 21 + Cucumber BDD

![Selenium Java BDD Smoke](https://github.com/teststacko/qa-automation-hub/actions/workflows/selenium-smoke.yml/badge.svg)

Core UI automation module targeting [SauceDemo](https://www.saucedemo.com/).

### Tech Stack
- Java 21
- Selenium 4
- Cucumber BDD
- TestNG
- Maven
- Page Object Model
- ThreadLocal WebDriver
- GitHub Actions
- Docker

## Run Locally

Headed execution (visible Chrome):

```bash
mvn test
```

Headless execution:

```bash
mvn test -Dheadless=true
```

If running from the repository root:

```bash
mvn -f 01-selenium-java-bdd/pom.xml test
```

## Test Scenarios

1. Negative Login: Verify error message for locked-out user.
2. Smoke Test: Login successfully and add a product to cart.

## Reports

Cucumber HTML report:

```text
target/cucumber-reports/cucumber.html
```

Failure screenshots are attached through the configured Cucumber hooks.

## Run Using Docker

Build:

```bash
docker build -t qa-selenium-bdd ./01-selenium-java-bdd
```

Execute:

```bash
docker run --rm qa-selenium-bdd
```

## CI/CD

GitHub Actions automatically executes the test suite when relevant module files change.

Features:
- Path-based workflow triggers.
- Java 21 setup.
- Maven dependency caching.
- Headless Selenium execution.
- Cucumber HTML report artifact upload.
- Manual workflow execution.

## Key Engineering Decisions

**1. Parallel Execution Safety**

ThreadLocal<WebDriver> maintains separate browser references for parallel TestNG threads. Driver references are cleaned up using remove() after execution.

**2. Page Object Model**

Separates page locators and page-level actions from test logic, improving maintainability.

**3. Locator Strategy**

Prefers stable data-test attributes and explicit WebDriverWait instead of brittle XPath and Thread.sleep().

**4. Browser Driver Management**

Uses Selenium Manager to manage browser drivers instead of manually maintaining driver binaries.

**5. CI Efficiency**

GitHub Actions path filters prevent unrelated repository changes from triggering Selenium tests.

**6. Failure Debugging**

Cucumber HTML reports and failure screenshots help investigate failed scenarios.

---

