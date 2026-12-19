Feature: SauceDemo E2E Shopping Flow

  @smoke @e2e
  Scenario: Valid user logs in, adds an item to cart, and verifies cart badge
    Given the user is on the SauceDemo login page
    When the user logs in with username "standard_user" and password "secret_sauce"
    And the user adds "Sauce Labs Backpack" to the cart
    Then the cart badge should display "1"

  @negative
  Scenario: Locked out user cannot log in
    Given the user is on the SauceDemo login page
    When the user logs in with username "locked_out_user" and password "secret_sauce"
    Then an error message containing "Sorry, this user has been locked out" should be displayed