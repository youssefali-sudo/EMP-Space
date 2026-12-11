import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  // Static output is shared by Capacitor (Android) and Tauri (desktop).
  // Server-backed features will use the external EMP API/Supabase.
  output: "export",
  images: { unoptimized: true },
};

export default nextConfig;
