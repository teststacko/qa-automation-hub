## 1. Project Objectives

This module demonstrates how to build an end-to-end automation framework using Playwright without introducing unnecessary testing dependencies.

Key objectives:

- Automate real browser interactions using Playwright.
- Use TypeScript for structured and type-safe test development.
- Implement Page Object Model for reusable page interactions.
- Use Playwright Test for test execution and assertions.
- Understand browser fixtures and test isolation.
- Leverage auto-waiting and web-first assertions.
- Generate HTML reports for execution analysis.
- Integrate automated test execution with GitHub Actions.

---

## 2. Tech Stack

| Technology | Purpose |
|---|---|
| Playwright | Browser automation |
| `@playwright/test` | Test runner, assertions, fixtures, hooks, and reporting |
| TypeScript | Type-safe test development |
| Node.js | JavaScript/TypeScript runtime |
| npm | Dependency and package management |
| Chromium | Browser used for test execution |
| GitHub Actions | Continuous Integration |

### Why Playwright?

Playwright provides browser automation along with its own test runner through `@playwright/test`.

Unlike a traditional Selenium Java setup, where Selenium, TestNG, and Cucumber may be integrated separately, Playwright provides many of these capabilities out of the box.

For this module:

- TestNG is not required because Playwright Test handles test execution, assertions, hooks, and parallel execution.
- Cucumber is not required because test scenarios can be written directly in TypeScript.
- POM is used to keep page interactions separate from test scenarios.

Additional tools can be integrated later if project requirements justify them.

---

## 3. Application Under Test

**Application:** SauceDemo  
**URL:** https://www.saucedemo.com/

SauceDemo is a sample e-commerce application used to demonstrate login and shopping-cart functionality.

### Automated scenarios

| Scenario | Test type | Expected result |
|---|---|---|
| Valid user login and add product to cart | Smoke / E2E | User logs in, adds Sauce Labs Backpack, and sees cart badge `1` |
| Locked-out user login | Negative | Login is rejected and the appropriate error message appears |

These scenarios match Module 01 to make the two automation frameworks directly comparable.

---

## 4. Project Structure

```text
qa-automation-hub/
│
├── .github/
│   └── workflows/
│       ├── selenium-smoke.yml
│       └── playwright-tests.yml
│
├── 01-selenium-java-bdd/
│
├── 02-playwright-ts/
│   │
│   ├── pages/
│   │   ├── InventoryPage.ts
│   │   └── LoginPage.ts
│   │
│   ├── tests/
│   │   └── saucedemo.spec.ts
│   │
│   ├── playwright-report/     # Generated HTML report
│   ├── test-results/          # Generated test results
│   │
│   ├── .gitignore
│   ├── package.json
│   ├── package-lock.json
│   ├── playwright.config.ts
│   └── README.md
│
├── .gitignore
└── README.md
```

### Folder responsibilities

**pages/**

Contains Page Object Model classes.

- `LoginPage.ts`: Handles login-page locators and login-related actions.
- `InventoryPage.ts`: Handles inventory-page interactions, such as adding products to the shopping cart.

**tests/**

Contains test specifications.

- `saucedemo.spec.ts`: Contains both the valid-login shopping flow and locked-out-user negative scenario.

Both scenarios are currently maintained in one test file because the suite is intentionally small.

**playwright-report/**

Contains the generated HTML execution report.

**test-results/**

Contains test execution outputs and configured debugging artifacts.

**playwright.config.ts**

Central configuration for test discovery, browser selection, base URL, retries, parallel execution, timeouts, and reporting.

**package.json**

Defines project metadata, dependencies, and npm scripts.

**package-lock.json**

Locks dependency versions to support consistent installation using `npm ci`.

**.github/workflows/**

Located at the repository root, this directory contains shared CI workflows for the monorepo.

The Playwright workflow is maintained separately from the Selenium workflow.

---

## 5. Framework Architecture

The framework follows a simple separation of responsibilities.

```text
Playwright Test Runner
         |
         v
saucedemo.spec.ts
         |
         v
Page Object Classes
   |             |
   v             v
LoginPage    InventoryPage
   |             |
   +------|------+
          v
    Playwright Page
          |
          v
        Browser
          |
          v
    SauceDemo Application
```

### Execution flow

1. Playwright Test discovers the test specifications.
2. The test runner provides the required browser fixtures.
3. The test creates the relevant page objects.
4. Page objects perform browser interactions.
5. Playwright assertions validate expected application behaviour.
6. The test runner records execution results and generates reports.

---

## 6. Page Object Model (POM)

The project uses the Page Object Model design pattern.

POM separates page-specific locators and interactions from test scenarios.

For example, instead of writing login interactions directly in every test:

```typescript
await page.getByTestId('username').fill('standard_user');
await page.getByTestId('password').fill('secret_sauce');
await page.getByTestId('login-button').click();
```

These interactions are encapsulated inside `LoginPage.ts`.

The test can then call:

```typescript
await loginPage.login('standard_user', 'secret_sauce');
```

### Benefits of POM

- Avoids repeated locator definitions.
- Encourages reusable page actions.
- Keeps test scenarios readable.
- Makes locator maintenance easier.
- Separates test intent from implementation details.

**Important:** POM is a design pattern, not a separate testing framework. It can be implemented with Selenium, Playwright, and other automation tools.

---

## 7. Playwright Test Runner

The framework uses `@playwright/test`.

It provides the capabilities required to execute and manage tests without needing a separate test runner such as TestNG.

| Capability | Playwright implementation |
|---|---|
| Test definition | `test()` |
| Test grouping | `test.describe()` |
| Before each test | `test.beforeEach()` |
| After each test | `test.afterEach()` |
| Assertions | `expect()` |
| Browser/page setup | Fixtures |
| Parallel execution | Workers |
| Retry configuration | `retries` |
| HTML reporting | HTML reporter |

### Why no TestNG?

Playwright Test already provides test execution, assertions, lifecycle hooks, fixtures, parallel execution, and reporting.

### Why no Cucumber?

The scenarios are written directly as TypeScript test specifications.

Cucumber can be integrated if a project requires Gherkin-based BDD or business-readable feature files. It is not necessary for this module.

---

## 8. Browser Fixtures and Test Isolation

Playwright provides built-in fixtures such as:

- `browser`
- `context`
- `page`

The `page` fixture represents a browser tab.

Example:

```typescript
test('valid user login', async ({ page }) => {
    await page.goto('/');
});
```

Playwright Test manages browser setup and provides isolated browser contexts for tests by default.

This helps prevent cookies, local storage, and session state from leaking between independent tests.

### Selenium vs Playwright

| Selenium Java | Playwright |
|---|---|
| `WebDriver` | `Page` and `Browser` |
| DriverFactory | Built-in browser fixtures |
| ThreadLocal for parallel driver isolation | Isolated browser contexts |
| Manual driver lifecycle management | Playwright-managed fixtures |

---

## 9. Auto-Waiting and Assertions

Playwright automatically waits for elements to satisfy the required actionability conditions before performing actions.

Example:

```typescript
await page.getByTestId('login-button').click();
```

There is no need to manually add an explicit wait for the button to become visible and enabled in this typical case.

Playwright also provides web-first assertions.

Example:

```typescript
await expect(
    page.getByTestId('shopping-cart-badge')
).toHaveText('1');
```

The assertion automatically retries until the expected text appears or the configured timeout is reached.

This reduces the need for manually written waits in many scenarios.

It does not eliminate every synchronization requirement. API responses, navigation, and other application events may still require deliberate waiting strategies.

---

## 10. Test Organisation and Tags

Both scenarios are currently grouped inside:

`tests/saucedemo.spec.ts`

Tests are grouped using `test.describe()`.

Example:

```typescript
test.describe('SauceDemo E2E Shopping Flow', () => {
    // Test scenarios
});
```

Test titles can contain tags:

```typescript
test('@smoke @e2e valid user can add an item to cart', async ({ page }) => {
    // Test implementation
});
```

These are Playwright test-title strings, not Cucumber tags.

They can be used to filter execution:

```bash
npx playwright test --grep "@smoke"
```

To execute negative tests:

```bash
npx playwright test --grep "@negative"
```

---

## 11. Local Setup and Execution

### Prerequisites

- Node.js installed.
- npm available.
- Git installed.
- Access to SauceDemo.

Check installed versions:

```bash
node --version
npm --version
```

### Clone the repository

```bash
git clone https://github.com/teststacko/qa-automation-hub.git
```

Navigate to the Playwright module:

```bash
cd qa-automation-hub/02-playwright-ts
```

### Install dependencies

```bash
npm ci
```

`npm ci` installs the dependency versions recorded in `package-lock.json`.

It is particularly useful in CI environments because it supports reproducible dependency installation.

### Install Chromium

```bash
npx playwright install chromium
```

### Run all tests

```bash
npx playwright test
```

### Run a specific test file

```bash
npx playwright test tests/saucedemo.spec.ts
```

### Run tests using a tag

```bash
npx playwright test --grep "@smoke"
```

### Run in headed mode

```bash
npx playwright test --headed
```

### Run in debug mode

```bash
npx playwright test --debug
```

### Open the HTML report

```bash
npx playwright show-report
```















