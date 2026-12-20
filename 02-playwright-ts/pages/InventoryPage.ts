import { type Locator, type Page } from '@playwright/test';

export class InventoryPage {
  readonly page: Page;
  readonly cartBadge: Locator;

  constructor(page: Page) {
    this.page = page;
    this.cartBadge = page.getByTestId('shopping-cart-badge');
  }

  async addItemToCart(itemSlug: string) {
    await this.page.getByTestId(`add-to-cart-${itemSlug}`).click();
  }
}