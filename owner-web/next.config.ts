import path from "node:path";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Every owner page is private and per-user, so prerendering and shared caching buy nothing.
  // Off = plain request-time rendering, no Suspense boundaries required around session reads.
  cacheComponents: false,
  turbopack: {
    root: path.join(__dirname),
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
