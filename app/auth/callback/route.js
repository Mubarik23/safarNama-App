import { NextResponse } from 'next/server';
import { createClient } from '../../../lib/supabase/server';

export async function GET(request) {
  const requestUrl = new URL(request.url);
  const code = requestUrl.searchParams.get('code');
  const rawNext = requestUrl.searchParams.get('next') || '/auth';
  const next = rawNext.startsWith('/') && !rawNext.startsWith('//') ? rawNext : '/auth';

  if (code) {
    const supabase = await createClient();
    if (supabase) {
      try {
        await supabase.auth.exchangeCodeForSession(code);
      } catch (err) {
        console.warn('[Supabase Auth Callback] exchangeCodeForSession failed:', err.message);
      }
    }
  }

  return NextResponse.redirect(new URL(next, requestUrl.origin));
}
