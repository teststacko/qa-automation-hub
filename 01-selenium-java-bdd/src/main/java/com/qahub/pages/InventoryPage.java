package com.qahub.pages;

import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class InventoryPage {
    private final WebDriver driver;
    private final WebDriverWait wait;

    private final By cartBadge = By.cssSelector("[data-test='shopping-cart-badge']");

    public InventoryPage(WebDriver driver) {
        this.driver = driver;
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(10));
    }

    public void addItemToCart(String productName) {
        // Converts "Sauce Labs Backpack" -> "add-to-cart-sauce-labs-backpack"
        String dataTestId = "add-to-cart-" + productName.toLowerCase().replace(" ", "-");
        By addButton = By.cssSelector("[data-test='" + dataTestId + "']");
        wait.until(ExpectedConditions.elementToBeClickable(addButton)).click();
    }

    public String getCartBadgeCount() {
        return wait.until(ExpectedConditions.visibilityOfElementLocated(cartBadge)).getText();
    }
}
