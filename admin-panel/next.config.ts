import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "standalone",
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'files.furqonaugust.id',
        port: '',
        pathname: '/**',
      },
      {
        // Old domain: stored URLs may still point here.
        protocol: 'https',
        hostname: 'capstone-image.furqonaugust.site',
        port: '',
        pathname: '/**',
      },
      {
        protocol: 'https',
        hostname: 'api.dicebear.com',
        port: '',
        pathname: '/**',
      },
    ],
  },
};

export default nextConfig;
