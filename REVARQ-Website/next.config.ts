import path from "node:path";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  // Pin the workspace root: this project sits inside a directory tree that
  // contains other lockfiles, and Turbopack would otherwise infer a parent.
  turbopack: { root: path.resolve(".") },
  images: {
    formats: ["image/avif", "image/webp"],
    // Next 16 rejects any `quality` prop not declared here. 90 is for the ARC-6
    // product render, where panel cell detail matters; 75 stays the default
    // for everything else.
    qualities: [75, 90],
  },
};

export default nextConfig;
