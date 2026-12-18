import { defineConfig } from "astro/config";

// Served on GitHub Pages at: https://drmagpie.github.io/nomad-packs/
export default defineConfig({
  site: "https://drmagpie.github.io",
  base: "/nomad-packs/",
  trailingSlash: "always",
});
