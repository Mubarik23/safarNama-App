import { NextResponse } from 'next/server';
import { createClient } from '../../../lib/supabase/server';

function buildAuthErrorRedirect(origin, message) {
  const errorUrl = new URL('/auth', origin);
  if (message) {
    errorUrl.searchParams.set('auth_error', message);
  }
  return NextResponse.redirect(errorUrl);
}

export async function GET(request) {
  const requestUrl = new URL(request.url);
  const code = requestUrl.searchParams.get('code');
  const tokenHash = requestUrl.searchParams.get('token_hash');
  const type = requestUrl.searchParams.get('type');
  const authError = requestUrl.searchParams.get('error');
  const errorDescription = requestUrl.searchParams.get('error_description');
  const rawNext = requestUrl.searchParams.get('next') || '/auth';
  const next = rawNext.startsWith('/') && !rawNext.startsWith('//') ? rawNext : '/auth';

  if (authError || errorDescription) {
    return buildAuthErrorRedirect(
      requestUrl.origin,
      errorDescription || authError || 'Email verification failed.'
    );
  }

  const supabase = await createClient();

  if (supabase && code) {
    try {
      const { error: exchangeError } = await supabase.auth.exchangeCodeForSession(code);
      if (exchangeError) {
        return buildAuthErrorRedirect(requestUrl.origin, exchangeError.message);
      }
      const redirectUrl = new URL(next, requestUrl.origin);
      redirectUrl.searchParams.set('confirmed', '1');
      return NextResponse.redirect(redirectUrl);
    } catch (err) {
      return buildAuthErrorRedirect(
        requestUrl.origin,
        err?.message || 'Unable to verify email confirmation code.'
      );
    }
  }

  if (supabase && tokenHash && type) {
    try {
      const { error: verifyError } = await supabase.auth.verifyOtp({
        token_hash: tokenHash,
        type,
      });
      if (verifyError) {
        return buildAuthErrorRedirect(requestUrl.origin, verifyError.message);
      }
      const redirectUrl = new URL(next, requestUrl.origin);
      redirectUrl.searchParams.set('confirmed', '1');
      return NextResponse.redirect(redirectUrl);
    } catch (err) {
      return buildAuthErrorRedirect(
        requestUrl.origin,
        err?.message || 'Unable to verify confirmation token.'
      );
    }
  }

  return NextResponse.redirect(new URL(next, requestUrl.origin));
}
