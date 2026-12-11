import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "EMP Space — مساحتك الرقمية",
  description: "تواصل، شارك، واكتشف مجتمعك داخل EMP Space.",
  applicationName: "EMP Space",
  manifest: "/manifest.webmanifest",
  appleWebApp: { capable: true, statusBarStyle: "black-translucent", title: "EMP Space" },
  icons: { icon: "/emp-icon.svg", apple: "/emp-icon.svg" },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ar" dir="rtl">
      <body>{children}</body>
    </html>
  );
}
