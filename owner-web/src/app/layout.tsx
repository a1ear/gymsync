import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "GymSync Owner", template: "%s · GymSync Owner" },
  description: "Gym owner dashboard for GymSync: memberships, coaches and member reports.",
  // A signed-in tool, not a public site.
  robots: { index: false, follow: false },
};

export const viewport: Viewport = { themeColor: "#f5f5f7" };

// System font (San Francisco on Apple devices, Segoe on Windows): optical sizing
// and tracking tables come for free, and nothing extra downloads.
export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" className="h-full">
      <body className="flex min-h-full flex-col">{children}</body>
    </html>
  );
}
