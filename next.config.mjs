/** @type {import('next').NextConfig} */
const nextConfig = {
  // evita che Turbopack risalga oltre la cartella del progetto
  turbopack: { root: import.meta.dirname },

  // Header di sicurezza su tutte le risposte (nessun effetto su contenuti o ruoli)
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          { key: "X-Frame-Options", value: "SAMEORIGIN" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
          { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=(), payment=()" },
          { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains" },
        ],
      },
    ];
  },
};

export default nextConfig;
