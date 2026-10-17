import { stat } from 'node:fs/promises'
import { expect, test } from '@playwright/test'

test('页脚展示本次构建时间，切换页面保持一致', async ({ page }) => {
  const artifact = await stat('docs/.vitepress/dist/index.html')
  await page.route('**/downloads/cc-switch/latest.json*', (route) => route.fulfill({ status: 404, body: '' }))

  await page.goto('/')
  const footer = page.locator('.VPLastUpdated')
  await expect(footer).toContainText('最后更新于')
  const timestamp = await footer.locator('time').getAttribute('datetime')
  const buildTime = Date.parse(timestamp!)
  expect(buildTime).toBeGreaterThanOrEqual(artifact.mtimeMs - 120_000)
  expect(buildTime).toBeLessThanOrEqual(artifact.mtimeMs)

  await page.locator('.VPNavBar').getByRole('link', { name: '接口文档', exact: true }).click()
  await expect(page).toHaveURL('/reference/')
  await expect(footer).toContainText('最后更新于')
  await expect(footer.locator('time')).toHaveAttribute('datetime', timestamp!)
})
