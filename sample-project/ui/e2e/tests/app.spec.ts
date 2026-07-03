import { test, expect } from '@playwright/test';

test.describe('Hello World Sample App', () => {
  test('displays page title', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByTestId('page-title')).toContainText('Hello World');
  });

  test('shows users from API', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByTestId('users-status')).toContainText('Connected', { timeout: 15000 });
    await expect(page.getByTestId('users-list')).toContainText('Alice');
  });

  test('shows products from API', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByTestId('products-status')).toContainText('Connected', { timeout: 15000 });
    await expect(page.getByTestId('products-list')).toContainText('Widget');
  });
});
