import { defineCloudflareConfig } from "@opennextjs/cloudflare";

// Default config — in-memory caching only for now. Once this project is
// actually deployed, revisit this for R2-backed incremental cache (the
// OpenNext Cloudflare docs cover this under "Caching") so ISR/ on-demand
// revalidation persists across Worker restarts instead of resetting.
export default defineCloudflareConfig();
