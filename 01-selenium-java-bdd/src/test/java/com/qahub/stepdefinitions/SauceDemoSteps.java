package com.qahub.stepdefinitions;

import com.qahub.pages.InventoryPage;
import com.qahub.pages.LoginPage;
import com.qahub.utils.DriverFactory;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.testng.Assert;

public class SauceDemoSteps {

    private LoginPage loginPage;
    private InventoryPage inventoryPage;

    @Given("the user is on the SauceDemo login page")
    public void userIsOnLoginPage() {
        loginPage = new LoginPage(DriverFactory.getDriver());
        loginPage.open();
    }

    @When("the user logs in with username {string} and password {string}")
    public void userLogsIn(String username, String password) {
        loginPage.login(username, password);
        inventoryPage = new InventoryPage(DriverFactory.getDriver());
    }

    @And("the user adds {string} to the cart")
    public void userAddsItemToCart(String productName) {
        inventoryPage.addItemToCart(productName);
    }

    @Then("the cart badge should display {string}")
    public void cartBadgeShouldDisplay(String expectedCount) {
        Assert.assertEquals(
                inventoryPage.getCartBadgeCount(),
                expectedCount,
                "Cart badge count mismatch!"
        );
    }

    @Then("an error message containing {string} should be displayed")
    public void errorMessageShouldBeDisplayed(String expectedText) {
        String actualError = loginPage.getErrorMessage();
        Assert.assertTrue(
                actualError.contains(expectedText),
                "Expected error containing [" + expectedText + "] but got [" + actualError + "]"
        );
    }
}
