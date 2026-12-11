import type { MetadataRoute } from "next";

export const dynamic = "force-static";

export default function manifest(): MetadataRoute.Manifest {
  return {
    id: "/",
    name: "EMP Space",
    short_name: "EMP Space",
    description: "مساحتك الرقمية للتواصل والمجتمعات والمحتوى.",
    lang: "ar",
    dir: "rtl",
    start_url: "/",
    scope: "/",
    display: "standalone",
    orientation: "portrait-primary",
    background_color: "#090d18",
    theme_color: "#101827",
    icons: [
      {
        src: "/emp-icon.svg",
        sizes: "any",
        type: "image/svg+xml",
        purpose: "any"
      }
    ]
  };
}
