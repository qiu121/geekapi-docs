import { expect, test } from '@playwright/test'

test.beforeEach(async ({ page }) => {
  await page.route('**/downloads/cc-switch/latest.json', (route) => route.fulfill({ status: 404, body: '' }))
  await page.goto('/')
  await expect(page.locator('.vp-doc [data-image-preview]').first()).toBeVisible()
})

test('全部正文图片在小窗打开，关闭后保留 URL、历史和焦点', async ({ page }, testInfo) => {
  test.setTimeout(120_000)
  const errors: string[] = []
  page.on('pageerror', (error) => errors.push(error.message))
  const images = page.locator('.vp-doc img')
  const count = await images.count()
  expect(count).toBeGreaterThan(0)
  const originalUrl = page.url()
  const historyLength = await page.evaluate(() => history.length)

  for (let index = 0; index < count; index++) {
    const image = images.nth(index)
    const expectedSource = await image.evaluate((img: HTMLImageElement) =>
      img.closest('a')?.href || img.currentSrc || img.src,
    )
    await image.click()
    await expect(page.getByRole('dialog')).toBeVisible()
    await expect(page.getByRole('dialog')).toHaveAccessibleName(await image.getAttribute('alt') || '图片预览')
    await expect(page.getByRole('dialog')).toHaveAccessibleDescription('单击关闭 · 双击放大/还原 · Esc 关闭')
    expect(await page.getByRole('dialog').innerText()).toBe('')
    const preview = page.locator('.image-preview img')
    await expect(preview).toHaveAttribute('src', expectedSource)
    await expect(preview).toHaveJSProperty('complete', true)
    expect(await preview.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0)
    expect(page.url()).toBe(originalUrl)
    if (index === 0) await page.screenshot({ path: testInfo.outputPath('preview-light.png') })
    await page.keyboard.press('Escape')
    await expect(page.getByRole('dialog')).not.toBeVisible()
    expect(await image.evaluate((img) => document.activeElement === (img.closest('a') || img))).toBe(true)
  }

  expect(await page.evaluate(() => history.length)).toBe(historyLength)
  expect(errors).toEqual([])
})

test('单击图片、Esc 和遮罩都能关闭，无需关闭按钮', async ({ page }) => {
  const image = page.locator('.vp-doc img[data-image-preview]').first()
  await image.click()
  const scrollY = await page.evaluate(() => window.scrollY)
  const preview = page.locator('.image-preview img')
  await expect(page.getByRole('button', { name: '关闭图片预览' })).toHaveCount(0)
  await expect(preview).toBeFocused()
  await page.keyboard.press('Tab')
  await expect(page.locator('.vp-doc :focus')).toHaveCount(0)
  await page.keyboard.press('Shift+Tab')
  // 原生弹窗可将焦点返回弹窗本身或内部图片。
  await expect(page.locator('.image-preview:focus, .image-preview :focus')).toHaveCount(1)
  await expect(page.locator('html')).toHaveCSS('overflow', 'hidden')
  await preview.click()
  await expect(page.getByRole('dialog')).not.toBeVisible()
  await expect(image).toBeFocused()
  expect(await page.evaluate(() => window.scrollY)).toBe(scrollY)
  await expect(page.locator('html')).not.toHaveCSS('overflow', 'hidden')

  await image.click()
  await page.mouse.click(4, 4)
  await expect(page.getByRole('dialog')).not.toBeVisible()
  await expect(image).toBeFocused()
})

test('双击放大与还原，单击计时不会误关闭，键盘也可缩放', async ({ page }) => {
  await page.locator('.vp-doc img').first().click()
  const preview = page.locator('.image-preview img')
  await expect(preview).toHaveJSProperty('complete', true)
  const original = (await preview.boundingBox())!
  const dialog = page.getByRole('dialog')
  const dialogBounds = (await dialog.boundingBox())!

  await preview.dblclick({ delay: 100 })
  await expect(preview).toHaveAttribute('aria-pressed', 'true')
  await page.waitForTimeout(600)
  await expect(dialog).toBeVisible()
  expect((await preview.boundingBox())!.width).toBeCloseTo(original.width * 2, 0)
  expect((await dialog.boundingBox())!.height).toBeCloseTo(dialogBounds.height, 0)
  expect(await page.locator('.image-preview__viewport').evaluate((viewport) => viewport.scrollHeight > viewport.clientHeight)).toBe(true)
  await preview.dblclick({ delay: 100 })
  await expect(preview).toHaveAttribute('aria-pressed', 'false')
  await page.waitForTimeout(600)
  await expect(dialog).toBeVisible()
  expect((await preview.boundingBox())!.width).toBeCloseTo(original.width, 0)

  await preview.press('Enter')
  await expect(preview).toHaveAttribute('aria-pressed', 'true')
  await preview.press('Space')
  await expect(preview).toHaveAttribute('aria-pressed', 'false')
  await preview.click()
  await expect(dialog).not.toBeVisible()
})

test('关闭后重开不会继承待执行的单击或放大状态', async ({ page }) => {
  const image = page.locator('.vp-doc img').first()
  await image.click()
  await page.locator('.image-preview img').click()
  await page.keyboard.press('Escape')
  await image.click()
  await page.waitForTimeout(600)
  await expect(page.getByRole('dialog')).toBeVisible()
  await page.locator('.image-preview img').dblclick()
  await expect(page.locator('.image-preview img')).toHaveAttribute('aria-pressed', 'true')
  await page.keyboard.press('Escape')
  await image.click()
  await expect(page.locator('.image-preview img')).toHaveAttribute('aria-pressed', 'false')
})

test.describe('触屏', () => {
  test.use({ hasTouch: true, viewport: { width: 390, height: 844 } })

  test('连续轻点两次放大，单次轻点关闭', async ({ page }) => {
    await page.locator('.vp-doc img').first().tap()
    const preview = page.locator('.image-preview img')
    const bounds = (await preview.boundingBox())!
    const x = bounds.x + bounds.width / 2
    const y = bounds.y + bounds.height / 2
    await page.touchscreen.tap(x, y)
    await page.touchscreen.tap(x, y)
    await expect(preview).toHaveAttribute('aria-pressed', 'true')
    await page.waitForTimeout(600)
    await expect(page.getByRole('dialog')).toBeVisible()
    await page.touchscreen.tap(x, y)
    await expect(page.getByRole('dialog')).not.toBeVisible()
  })
})

test('普通图片和链接图片支持 Enter / Space，切换路由后仍可预览', async ({ page }) => {
  for (const selector of ['.vp-doc img[data-image-preview]', '.vp-doc a[data-image-preview]']) {
    const trigger = page.locator(selector).first()
    for (const key of ['Enter', 'Space']) {
      await trigger.focus()
      await trigger.press(key)
      await expect(page.getByRole('dialog')).toBeVisible()
      await page.keyboard.press('Escape')
      await expect(trigger).toBeFocused()
    }
  }

  await page.locator('.vp-doc img').first().click()
  await page.locator('.VPNavBar a[href="/reference/"]').evaluate((link: HTMLAnchorElement) => link.click())
  await expect(page).toHaveURL('/reference/')
  await expect(page.getByRole('dialog')).not.toBeVisible()
  await expect(page.locator('html')).not.toHaveCSS('overflow', 'hidden')
  await page.locator('.VPNavBar').getByRole('link', { name: '用户手册', exact: true }).click()
  await page.locator('.vp-doc img').first().click()
  await expect(page.getByRole('dialog')).toBeVisible()
})

test('动态图片和高清原图链接可预览，导航图片保持跳转', async ({ page }) => {
  const fullSource = await page.locator('.vp-doc a[data-image-preview]').first().getAttribute('href')
  await page.evaluate((fullSource) => {
    const source = document.querySelector<HTMLImageElement>('.vp-doc img')!.src
    const container = document.createElement('div')
    container.id = 'dynamic-images'
    for (const href of ['', fullSource!, '/reference/']) {
      const image = document.createElement('img')
      image.src = source
      image.alt = '动态图片'
      if (href) {
        const link = document.createElement('a')
        link.href = href
        link.append(image)
        container.append(link)
      } else {
        container.append(image)
      }
    }
    document.querySelector('.vp-doc')!.append(container)
  }, fullSource)
  await expect(page.locator('#dynamic-images [data-image-preview]')).toHaveCount(2)
  await page.locator('#dynamic-images > img').press('Enter')
  await expect(page.getByRole('dialog')).toBeVisible()
  await page.keyboard.press('Escape')
  await page.locator('#dynamic-images a').first().click()
  await expect(page.locator('.image-preview img')).toHaveAttribute('src', new URL(fullSource!, page.url()).href)
  await page.keyboard.press('Escape')
  await page.locator('#dynamic-images a').last().click()
  await expect(page).toHaveURL('/reference/')
})

test('修饰键点击保留浏览器行为，Logo 不接入正文预览', async ({ page }) => {
  const intercepted = await page.locator('.vp-doc a[data-image-preview]').first().evaluate((link) => {
    let intercepted = false
    document.getElementById('VPContent')!.addEventListener('click', (event) => {
      intercepted = event.defaultPrevented
      event.preventDefault()
    }, { once: true })
    link.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true, ctrlKey: true }))
    return intercepted
  })
  expect(intercepted).toBe(false)
  await expect(page.getByRole('dialog')).not.toBeVisible()
  await expect(page.locator('.VPNav [data-image-preview]')).toHaveCount(0)
})

test('图片加载失败时显示提示且可以关闭', async ({ page }) => {
  await page.route('**/missing-image.webp', (route) => route.abort())
  const trigger = page.locator('.vp-doc a[data-image-preview]').first()
  await trigger.evaluate((link: HTMLAnchorElement) => { link.href = '/missing-image.webp' })
  await trigger.click()
  await expect(page.getByRole('alert')).toHaveText('图片加载失败，请关闭后重试。')
  await page.mouse.click(4, 4)
  await expect(page.getByRole('dialog')).not.toBeVisible()
})

for (const viewport of [{ width: 1280, height: 900 }, { width: 390, height: 844 }, { width: 844, height: 390 }]) {
  test(`预览适应 ${viewport.width} × ${viewport.height} 窗口及深色主题`, async ({ page }, testInfo) => {
    await page.setViewportSize(viewport)
    await page.evaluate(() => document.documentElement.classList.add('dark'))
    await page.locator('.vp-doc a[data-image-preview]').first().click()
    const dialog = page.getByRole('dialog')
    await expect(dialog).toBeVisible()
    const image = page.locator('.image-preview img')
    await expect(image).toHaveJSProperty('complete', true)
    const bounds = (await dialog.boundingBox())!
    expect(bounds.width).toBeLessThanOrEqual(960)
    expect(bounds.height).toBeLessThanOrEqual(viewport.height * 0.8 + 1)
    expect(bounds.x).toBeGreaterThanOrEqual(15)
    expect(bounds.y).toBeGreaterThan(0)
    const imageBounds = (await image.boundingBox())!
    expect(imageBounds.x + imageBounds.width).toBeLessThanOrEqual(bounds.x + bounds.width)
    expect(imageBounds.y + imageBounds.height).toBeLessThanOrEqual(bounds.y + bounds.height)
    await page.screenshot({ path: testInfo.outputPath('preview.png') })
    await image.click()
    await expect(dialog).not.toBeVisible()
  })
}
