import { defineConfig } from 'astro/config';

// Set SITE_URL and BASE_PATH when deploying (see .github/workflows/pages.yml).
// Local builds need neither.
export default defineConfig({
  site: process.env.SITE_URL,
  base: process.env.BASE_PATH ?? '/',
  output: 'static',
});
