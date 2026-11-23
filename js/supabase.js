/**
 * SafarNama PK - Supabase Client & Backend Integration Layer
 * Provides access to Supabase database, authentication, and storage
 */

import { ENV } from './config.js';

let supabaseClient = null;

/**
 * Checks whether Supabase URL and Anon Key are provided and non-placeholder
 */
export function isSupabaseConfigured() {
  const url = ENV.SUPABASE_URL?.trim();
  const key = ENV.SUPABASE_ANON_KEY?.trim();
  return (
    !!url &&
    !!key &&
    !url.includes('your-project-id') &&
    !key.includes('your-supabase-anon-key-here')
  );
}

/**
 * Initializes or returns the cached Supabase client
 */
export function initSupabase(customUrl = null, customKey = null) {
  let url = (customUrl || ENV.SUPABASE_URL || '').trim();
  const key = (customKey || ENV.SUPABASE_ANON_KEY || '').trim();

  // Clean trailing /rest/v1 or trailing slashes if present
  url = url.replace(/\/rest\/v1\/?$/, '').replace(/\/+$/, '');

  if (!url || !key || url.includes('your-project-id') || key.includes('your-supabase-anon-key-here')) {
    return null;
  }

  // Guard the optional CDN SDK: when it is unavailable (offline, blocked CDN,
  // or a build that omits it) we simply stay in local mode rather than throwing.
  if (typeof window === 'undefined' || !window.supabase?.createClient) {
    console.info('[SafarNama Supabase] SDK global window.supabase is unavailable; using local mode.');
    return null;
  }

  try {
    if (typeof window !== 'undefined' && window.supabase?.createClient) {
      supabaseClient = window.supabase.createClient(url, key, {
        auth: {
          persistSession: true,
          autoRefreshToken: true,
          detectSessionInUrl: true
        }
      });
      return supabaseClient;
    }
  } catch (err) {
    console.error('[SafarNama Supabase] Initialization error:', err);
  }
  return null;
}

/**
 * Get current Supabase client instance (or initialize if not yet done)
 */
export function getSupabase() {
  if (!supabaseClient) {
    return initSupabase();
  }
  return supabaseClient;
}

/**
 * Tests connectivity to Supabase project
 * Returns { success: boolean, message: string, details?: any }
 */
export async function checkSupabaseConnection() {
  if (!isSupabaseConfigured()) {
    return {
      success: false,
      message: 'Supabase is not configured yet. Operating in local mode.'
    };
  }

  const client = getSupabase();
  if (!client) {
    const sdkMissing = typeof window === 'undefined' || !window.supabase?.createClient;
    return {
      success: false,
      message: sdkMissing
        ? 'Supabase SDK is not loaded in this browser. Running in local mode.'
        : 'Failed to initialize Supabase client. Check your URL and Key syntax.'
    };
  }

  try {
    const { data, error } = await client.auth.getSession();
    if (error) {
      return {
        success: false,
        message: `Supabase error: ${error.message}`,
        details: error
      };
    }

    return {
      success: true,
      projectUrl: ENV.SUPABASE_URL,
      message: 'Successfully connected to your Supabase project! 🚀',
      authReady: true,
      currentSession: data?.session ? 'Active' : 'No active session'
    };
  } catch (err) {
    return {
      success: false,
      message: `Network or connectivity error: ${err.message}`,
      details: err
    };
  }
}

// Named export of client instance getter
export const supabase = {
  get client() {
    return getSupabase();
  }
};
