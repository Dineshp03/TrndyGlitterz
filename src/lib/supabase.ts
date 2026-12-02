import { createBrowserClient } from '@supabase/ssr'

/**
 * Use this in Client Components ("use client")
 * and Zustand stores.
 */
export function createClient() {
  const url = (process.env.NEXT_PUBLIC_SUPABASE_URL && process.env.NEXT_PUBLIC_SUPABASE_URL !== 'undefined' ? process.env.NEXT_PUBLIC_SUPABASE_URL : 'https://placeholder.supabase.co').trim();
  const key = (process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY || 'placeholder').trim();
  
  if (!url || !key) {
    if (process.env.NODE_ENV === 'development') {
      console.warn('Supabase keys are missing from environment variables.');
    }
  }

  return createBrowserClient(url, key);
}

// Singleton instance for use in Zustand stores
let _browserClient: ReturnType<typeof createClient> | null = null

export function getSupabaseClient() {
  if (!_browserClient) {
    _browserClient = createClient()
  }
  return _browserClient
}
