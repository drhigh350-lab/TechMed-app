import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
};

export default nextConfig;

// Lets `next dev` access Cloudflare bindings/context during local
// development. Only runs outside production — has no effect on
// `next build` or the deployed Worker, which get their Cloudflare context
// from the OpenNext adapter directly. Wrapped in an async IIFE rather than
// a bare top-level await: Next's config loader transpiles this file to
// CommonJS, and require() on a CommonJS module cannot resolve a graph that
// contains real top-level await.
if (process.env.NODE_ENV !== "production") {
  void (async () => {
    const { initOpenNextCloudflareForDev } = await import(
      "@opennextjs/cloudflare"
    );
    initOpenNextCloudflareForDev();
  })();
}
