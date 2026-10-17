import { defineConfig, devices } from '@playwright/test'

export default defineConfig({
  testDir: './tests',
  use: { baseURL: 'http://127.0.0.1:4179' },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'webkit', use: { ...devices['Desktop Safari'] } },
  ],
  webServer: {
    command: 'pnpm docs:build && pnpm docs:preview --host 127.0.0.1 --port 4179',
    url: 'http://127.0.0.1:4179',
    timeout: 120_000,
  },
})
