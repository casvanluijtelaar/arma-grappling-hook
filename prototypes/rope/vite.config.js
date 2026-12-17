// SPDX-License-Identifier: GPL-2.0-or-later
import { defineConfig } from "vite";

export default defineConfig({
  // This machine only: nothing else on the network can open it.
  server: { host: "127.0.0.1", port: 5199, strictPort: true },
  preview: { host: "127.0.0.1", port: 5199, strictPort: true },
});
