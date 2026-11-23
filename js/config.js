/**
 * SafarNama PK - Build-time public configuration (LEGACY STATIC SPA)
 *
 * SECURITY: this code runs in the browser. Never commit real secrets here (or to
 * a source-controlled .env file) — anything shipped to the client is public.
 * Supply public config at BUILD/DEPLOY time by injecting a global before
 * js/app.js loads, e.g.:
 *
 *   <script>window.__SAFARNAMA_CONFIG__ = {
 *     SUPABASE_URL: "...", SUPABASE_ANON_KEY: "...",
 *     GEMINI_API_ENDPOINT: "/api/ai"   // optional server-side proxy
 *   };</script>
 *
 * Use a server-side proxy for private keys (Gemini, payment gateways); the
 * browser should only ever see public identifiers or a session-only demo key.
 */

const injectedConfig =
  (typeof window !== 'undefined' && window.__SAFARNAMA_CONFIG__) || {};

function configValue(key) {
  if (Object.prototype.hasOwnProperty.call(injectedConfig, key) && injectedConfig[key]) {
    return String(injectedConfig[key]).trim();
  }
  if (typeof window !== 'undefined' && window[key]) {
    return String(window[key]).trim();
  }
  return '';
}

export const ENV = {
  // Public Supabase identifier + anon key. Access control MUST be enforced by RLS.
  SUPABASE_URL: configValue('SUPABASE_URL').replace(/\/rest\/v1\/?$/, '').replace(/\/+$/, ''),
  SUPABASE_ANON_KEY: configValue('SUPABASE_ANON_KEY'),

  // Optional server-side SafarAI proxy. When set, the key is sent as a request
  // header to this endpoint instead of being embedded in a Google API URL.
  GEMINI_API_ENDPOINT: configValue('GEMINI_API_ENDPOINT'),

  // Placeholder only: supply at build/deploy time, never hardcode a real key.
  GEMINI_API_KEY: configValue('GEMINI_API_KEY'),
  CARTO_API_KEY: configValue('CARTO_API_KEY')
};

/**
 * Kept async for backwards compatibility with callers that previously tried to
 * fetch '.env' files. Static hosts do not serve dotfiles, and reading secrets
 * from the client is an anti-pattern, so no network request is made here.
 */
export async function loadEnv() {
  return ENV;
}
