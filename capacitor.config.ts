import type { CapacitorConfig } from "@capacitor/cli";

const config: CapacitorConfig = {
  appId: "com.emp.space",
  appName: "EMP Space",
  webDir: "out",
  backgroundColor: "#090d18",
  android: { allowMixedContent: false, captureInput: true },
  plugins: {
    SplashScreen: {
      launchShowDuration: 1800,
      backgroundColor: "#090d18",
      showSpinner: false
    }
  }
};

export default config;
