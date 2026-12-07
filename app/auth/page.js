'use client';

import Image from 'next/image';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import { Suspense, useEffect, useState } from 'react';
import { createClient } from '../../lib/supabase/client';

const DEMO_USER_STORAGE_KEY = 'safarnama_web_user';

function formatNameFromEmail(email) {
  const prefix = (email || '').split('@')[0].replace(/[._-]+/g, ' ').trim();
  if (!prefix) return 'Traveler';
  return prefix
    .split(/\s+/)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

function dispatchAuthUpdate() {
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new Event('safarnama_auth_changed'));
    try {
      localStorage.setItem('safarnama_auth_sync', String(Date.now()));
    } catch {
      // ignore storage errors
    }
  }
}

function AuthContent() {
  const searchParams = useSearchParams();
  const initialTab = searchParams.get('tab') === 'signup' ? 'signup' : 'login';

  const [tab, setTab] = useState(initialTab);
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [pendingVerificationEmail, setPendingVerificationEmail] = useState('');

  // Auth form fields
  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');

  // Profile fields when signed in
  const [profileName, setProfileName] = useState('');
  const [profilePhone, setProfilePhone] = useState('');
  const [profileCity, setProfileCity] = useState('Islamabad');
  const [profileSaving, setProfileSaving] = useState(false);

  // Feedback banners
  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const supabase = createClient();
  const isCloudConfigured = Boolean(supabase);

  useEffect(() => {
    setTab(searchParams.get('tab') === 'signup' ? 'signup' : 'login');

    const confirmed = searchParams.get('confirmed');
    const authErrorParam = searchParams.get('auth_error');

    if (confirmed === '1') {
      setPendingVerificationEmail('');
      setErrorMsg('');
      setSuccessMsg('Email confirmed! You are now signed in.');
      dispatchAuthUpdate();
    } else if (authErrorParam) {
      setPendingVerificationEmail('');
      setSuccessMsg('');
      if (/code verifier|pkce/i.test(authErrorParam)) {
        setErrorMsg(
          'Your email link was opened in a different browser or session. Your email may already be confirmed — please sign in below.'
        );
      } else {
        setErrorMsg(authErrorParam);
      }
    }
  }, [searchParams]);

  useEffect(() => {
    let active = true;

    async function loadSession() {
      if (supabase) {
        try {
          const { data } = await supabase.auth.getUser();
          const sbUser = data?.user;
          if (active && sbUser) {
            let metaName = sbUser.user_metadata?.full_name || formatNameFromEmail(sbUser.email);
            let metaPhone = sbUser.user_metadata?.phone || '';
            let metaCity = 'Islamabad';

            try {
              const { data: prof } = await supabase
                .from('profiles')
                .select('full_name, phone, city')
                .eq('id', sbUser.id)
                .maybeSingle();
              if (prof) {
                if (prof.full_name) metaName = prof.full_name;
                if (prof.phone) metaPhone = prof.phone;
                if (prof.city) metaCity = prof.city;
              }
            } catch {
              // profiles table may not be migrated yet; keep auth metadata
            }

            if (active) {
              setUser({
                id: sbUser.id,
                email: sbUser.email || '',
                fullName: metaName,
                phone: metaPhone,
                city: metaCity,
                isCloud: true,
              });
              setProfileName(metaName);
              setProfilePhone(metaPhone);
              setProfileCity(metaCity);
              setPendingVerificationEmail('');
              dispatchAuthUpdate();
            }
          }
        } catch {
          // keep signed-out view
        } finally {
          if (active) setLoading(false);
        }
        return;
      }

      // Demo local auth fallback when Supabase .env.local is not configured
      try {
        const raw = localStorage.getItem(DEMO_USER_STORAGE_KEY);
        if (raw && active) {
          const parsed = JSON.parse(raw);
          setUser(parsed);
          setProfileName(parsed.fullName || '');
          setProfilePhone(parsed.phone || '');
          setProfileCity(parsed.city || 'Islamabad');
        }
      } catch {
        // ignore storage errors
      } finally {
        if (active) setLoading(false);
      }
    }

    loadSession();

    if (!supabase) return () => { active = false; };

    const { data: listener } = supabase.auth.onAuthStateChange((_event, session) => {
      if (!active) return;
      if (session?.user) {
        const sbUser = session.user;
        const resolvedName =
          sbUser.user_metadata?.full_name || formatNameFromEmail(sbUser.email);
        const resolvedPhone = sbUser.user_metadata?.phone || '';
        setPendingVerificationEmail('');
        setUser({
          id: sbUser.id,
          email: sbUser.email || '',
          fullName: resolvedName,
          phone: resolvedPhone,
          city: 'Islamabad',
          isCloud: true,
        });
        setProfileName(resolvedName);
        setProfilePhone(resolvedPhone);
      } else {
        setUser(null);
      }
      dispatchAuthUpdate();
    });

    const handleStorageSync = (e) => {
      if (e.key === 'safarnama_auth_sync') {
        loadSession();
      }
    };
    const handleFocusSync = () => {
      loadSession();
    };
    const handleVisibilitySync = () => {
      if (document.visibilityState === 'visible') {
        loadSession();
      }
    };

    window.addEventListener('storage', handleStorageSync);
    window.addEventListener('focus', handleFocusSync);
    document.addEventListener('visibilitychange', handleVisibilitySync);

    return () => {
      active = false;
      listener?.subscription?.unsubscribe();
      window.removeEventListener('storage', handleStorageSync);
      window.removeEventListener('focus', handleFocusSync);
      document.removeEventListener('visibilitychange', handleVisibilitySync);
    };
  }, [supabase]);

  function clearFeedback() {
    setErrorMsg('');
    setSuccessMsg('');
  }

  async function handleSignIn(e) {
    e.preventDefault();
    clearFeedback();

    const trimmedEmail = email.trim();
    if (!trimmedEmail.includes('@') || password.length < 6) {
      setErrorMsg('Please enter a valid email address and a password of at least 6 characters.');
      return;
    }

    setSubmitting(true);
    if (supabase) {
      try {
        const { data, error } = await supabase.auth.signInWithPassword({
          email: trimmedEmail,
          password,
        });
        if (error) {
          setErrorMsg(error.message);
          setSubmitting(false);
          return;
        }
        if (data?.user) {
          setSuccessMsg('Signed in successfully.');
          dispatchAuthUpdate();
        }
      } catch {
        setErrorMsg('Unable to reach Supabase right now. Check your connection.');
      } finally {
        setSubmitting(false);
      }
      return;
    }

    // Demo local fallback
    const localUser = {
      id: `local-${Date.now()}`,
      email: trimmedEmail,
      fullName: formatNameFromEmail(trimmedEmail),
      phone: '',
      city: 'Islamabad',
      isCloud: false,
    };
    try {
      localStorage.setItem(DEMO_USER_STORAGE_KEY, JSON.stringify(localUser));
    } catch {
      // ignore storage errors
    }
    setUser(localUser);
    setProfileName(localUser.fullName);
    setProfileCity(localUser.city);
    setSuccessMsg('Signed in with local demo session.');
    dispatchAuthUpdate();
    setSubmitting(false);
  }

  async function handleSignUp(e) {
    e.preventDefault();
    clearFeedback();

    const trimmedName = fullName.trim();
    const trimmedEmail = email.trim();
    if (trimmedName.length < 2) {
      setErrorMsg('Please enter your full name.');
      return;
    }
    if (!trimmedEmail.includes('@')) {
      setErrorMsg('Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      setErrorMsg('Password must be at least 6 characters.');
      return;
    }

    setSubmitting(true);
    if (supabase) {
      try {
        const { data, error } = await supabase.auth.signUp({
          email: trimmedEmail,
          password,
          options: {
            data: {
              full_name: trimmedName,
              phone: phone.trim(),
            },
            emailRedirectTo:
              typeof window !== 'undefined'
                ? `${window.location.origin}/auth/callback`
                : undefined,
          },
        });
        if (error) {
          setErrorMsg(error.message);
          setSubmitting(false);
          return;
        }
        if (data?.user && !data?.session) {
          setPendingVerificationEmail(trimmedEmail);
          setSuccessMsg(`Verification link sent to ${trimmedEmail}.`);
          setSubmitting(false);
          return;
        }
        if (data?.user && data?.session) {
          setSuccessMsg('Account created and signed in.');
          dispatchAuthUpdate();
        }
      } catch {
        setErrorMsg('Could not create account. Please try again.');
      } finally {
        setSubmitting(false);
      }
      return;
    }

    // Demo local fallback
    const localUser = {
      id: `local-${Date.now()}`,
      email: trimmedEmail,
      fullName: trimmedName,
      phone: phone.trim(),
      city: 'Islamabad',
      isCloud: false,
    };
    try {
      localStorage.setItem(DEMO_USER_STORAGE_KEY, JSON.stringify(localUser));
    } catch {
      // ignore
    }
    setUser(localUser);
    setProfileName(localUser.fullName);
    setProfilePhone(localUser.phone);
    setProfileCity(localUser.city);
    setSuccessMsg('Account created in local demo mode.');
    dispatchAuthUpdate();
    setSubmitting(false);
  }

  async function handleResendVerification() {
    if (!pendingVerificationEmail) return;
    clearFeedback();
    setSubmitting(true);
    if (supabase) {
      try {
        const { error } = await supabase.auth.resend({
          type: 'signup',
          email: pendingVerificationEmail,
          options: {
            emailRedirectTo:
              typeof window !== 'undefined'
                ? `${window.location.origin}/auth/callback`
                : undefined,
          },
        });
        if (error) {
          setErrorMsg(error.message);
        } else {
          setSuccessMsg(`Confirmation email resent to ${pendingVerificationEmail}.`);
        }
      } catch {
        setErrorMsg('Failed to resend confirmation email.');
      } finally {
        setSubmitting(false);
      }
      return;
    }
    setSuccessMsg(`Confirmation email resent to ${pendingVerificationEmail}.`);
    setSubmitting(false);
  }

  async function handleForgotPassword() {
    clearFeedback();
    const trimmedEmail = email.trim();
    if (!trimmedEmail.includes('@')) {
      setErrorMsg('Enter your email address above first, then click Forgot password.');
      return;
    }

    setSubmitting(true);
    if (supabase) {
      try {
        const { error } = await supabase.auth.resetPasswordForEmail(trimmedEmail, {
          redirectTo:
            typeof window !== 'undefined'
              ? `${window.location.origin}/auth/callback`
              : undefined,
        });
        if (error) {
          setErrorMsg(error.message);
        } else {
          setSuccessMsg(`Password reset instructions sent to ${trimmedEmail}.`);
        }
      } catch {
        setErrorMsg('Could not send password reset link.');
      } finally {
        setSubmitting(false);
      }
      return;
    }

    setSuccessMsg(`If an account exists for ${trimmedEmail}, reset instructions were queued.`);
    setSubmitting(false);
  }

  async function handleSaveProfile(e) {
    e.preventDefault();
    clearFeedback();
    if (!user) return;

    setProfileSaving(true);
    const trimmedName = profileName.trim() || user.fullName;
    const trimmedPhone = profilePhone.trim();
    const trimmedCity = profileCity.trim() || 'Islamabad';

    if (supabase && user.isCloud) {
      try {
        const { error } = await supabase.from('profiles').upsert({
          id: user.id,
          full_name: trimmedName,
          phone: trimmedPhone,
          city: trimmedCity,
          updated_at: new Date().toISOString(),
        });
        if (error) {
          setErrorMsg(error.message);
          setProfileSaving(false);
          return;
        }
        await supabase.auth.updateUser({
          data: { full_name: trimmedName, phone: trimmedPhone },
        });
      } catch {
        setErrorMsg('Failed to update Supabase profile.');
        setProfileSaving(false);
        return;
      }
    }

    const updatedUser = {
      ...user,
      fullName: trimmedName,
      phone: trimmedPhone,
      city: trimmedCity,
    };
    if (!user.isCloud) {
      try {
        localStorage.setItem(DEMO_USER_STORAGE_KEY, JSON.stringify(updatedUser));
      } catch {
        // ignore
      }
    }
    setUser(updatedUser);
    setSuccessMsg('Traveler profile updated.');
    dispatchAuthUpdate();
    setProfileSaving(false);
  }

  async function handleSignOut() {
    clearFeedback();
    if (supabase) {
      try {
        await supabase.auth.signOut();
      } catch {
        // continue local cleanup
      }
    }
    try {
      localStorage.removeItem(DEMO_USER_STORAGE_KEY);
    } catch {
      // ignore
    }
    setUser(null);
    setPendingVerificationEmail('');
    setPassword('');
    setSuccessMsg('Signed out. You can continue browsing as a guest.');
    dispatchAuthUpdate();
  }

  return (
    <section className="auth-page-section">
      <div className="auth-card-panel">
        <div className="auth-brand-header">
          <div className="auth-logo-wrap">
            <Image
              src="/images/logo-icon.png"
              alt="SafarNama"
              width={56}
              height={56}
              className="brand-logo-img auth-logo-img"
            />
          </div>
          <h1 className="auth-page-title">
            SafarNama <span className="brand-badge-pk">PK</span>
          </h1>
          <p className="auth-page-subtitle">
            Domestic Tourism Registry · Tours, Stays, 4x4 Fleet &amp; Road Status
          </p>
          <div className="auth-env-pill">
            <i className={`fa-solid ${isCloudConfigured ? 'fa-shield-halved' : 'fa-flask'}`}></i>{' '}
            {isCloudConfigured
              ? 'Connected to Supabase Cloud Auth'
              : 'Demo Local Auth (Add .env.local for Supabase)'}
          </div>
        </div>

        {errorMsg && (
          <div className="auth-alert-error" role="alert">
            <i className="fa-solid fa-circle-exclamation"></i>
            <span>{errorMsg}</span>
          </div>
        )}

        {successMsg && (
          <div className="auth-alert-success" role="status">
            <i className="fa-solid fa-circle-check"></i>
            <span>{successMsg}</span>
          </div>
        )}

        {loading ? (
          <div className="auth-loading-state">Checking traveler session...</div>
        ) : user ? (
          <div className="auth-account-view">
            <div className="auth-account-banner">
              <div className="auth-avatar-badge">
                {(user.fullName || user.email || 'T').charAt(0).toUpperCase()}
              </div>
              <div className="auth-account-meta">
                <h2>{user.fullName}</h2>
                <p>{user.email}</p>
              </div>
              <span className="auth-role-pill">TRAVELER</span>
            </div>

            <form onSubmit={handleSaveProfile} className="auth-form">
              <div className="auth-field-group">
                <label htmlFor="profile-name">Full Name</label>
                <input
                  id="profile-name"
                  type="text"
                  className="auth-input"
                  value={profileName}
                  onChange={(e) => setProfileName(e.target.value)}
                  placeholder="Muhammad Hamza Khan"
                />
              </div>

              <div className="auth-profile-grid">
                <div className="auth-field-group">
                  <label htmlFor="profile-phone">Mobile Number (PK)</label>
                  <input
                    id="profile-phone"
                    type="tel"
                    className="auth-input"
                    value={profilePhone}
                    onChange={(e) => setProfilePhone(e.target.value)}
                    placeholder="+92 300 1234567"
                  />
                </div>
                <div className="auth-field-group">
                  <label htmlFor="profile-city">Home City</label>
                  <input
                    id="profile-city"
                    type="text"
                    className="auth-input"
                    value={profileCity}
                    onChange={(e) => setProfileCity(e.target.value)}
                    placeholder="Islamabad"
                  />
                </div>
              </div>

              <button type="submit" className="auth-submit-btn" disabled={profileSaving}>
                <i className="fa-solid fa-floppy-disk"></i>{' '}
                {profileSaving ? 'Saving Profile...' : 'Save Profile'}
              </button>
            </form>

            <div className="auth-account-links">
              <Link href="/saved" className="auth-secondary-btn">
                <i className="fa-solid fa-bookmark"></i> Saved Places
              </Link>
              <Link href="/trips" className="auth-secondary-btn">
                <i className="fa-solid fa-calendar-days"></i> Plan Trip
              </Link>
            </div>

            <button
              type="button"
              className="auth-signout-btn"
              onClick={handleSignOut}
            >
              <i className="fa-solid fa-right-from-bracket"></i> Sign Out
            </button>
          </div>
        ) : pendingVerificationEmail ? (
          <div className="auth-verify-box">
            <div className="auth-verify-icon">
              <i className="fa-solid fa-envelope-open-text"></i>
            </div>
            <h2>Confirm Your Email</h2>
            <p>
              We sent a verification link to <strong>{pendingVerificationEmail}</strong>. Open
              your inbox and confirm your email to activate your SafarNama account.
            </p>
            <button
              type="button"
              className="auth-submit-btn"
              disabled={submitting}
              onClick={handleResendVerification}
            >
              <i className="fa-solid fa-paper-plane"></i>{' '}
              {submitting ? 'Sending...' : 'Resend Verification Email'}
            </button>
            <button
              type="button"
              className="auth-secondary-btn"
              onClick={() => {
                setPendingVerificationEmail('');
                setTab('login');
                clearFeedback();
              }}
            >
              Back to Sign In
            </button>
          </div>
        ) : (
          <>
            <div className="auth-mode-tabs" role="tablist">
              <button
                type="button"
                role="tab"
                aria-selected={tab === 'login'}
                className={`auth-mode-tab ${tab === 'login' ? 'active' : ''}`}
                onClick={() => {
                  setTab('login');
                  clearFeedback();
                }}
              >
                Sign In
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={tab === 'signup'}
                className={`auth-mode-tab ${tab === 'signup' ? 'active' : ''}`}
                onClick={() => {
                  setTab('signup');
                  clearFeedback();
                }}
              >
                Create Account
              </button>
            </div>

            {tab === 'login' ? (
              <form onSubmit={handleSignIn} className="auth-form">
                <div className="auth-field-group">
                  <label htmlFor="auth-login-email">Email Address</label>
                  <input
                    id="auth-login-email"
                    type="email"
                    autoComplete="email"
                    className="auth-input"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="traveler@safarnama.pk"
                    required
                  />
                </div>

                <div className="auth-field-group">
                  <label htmlFor="auth-login-password">Password</label>
                  <div className="auth-pw-field">
                    <input
                      id="auth-login-password"
                      type={showPassword ? 'text' : 'password'}
                      autoComplete="current-password"
                      className="auth-input"
                      value={password}
                      onChange={(e) => setPassword(e.target.value)}
                      placeholder="Enter your password"
                      required
                    />
                    <button
                      type="button"
                      className="auth-pw-toggle"
                      aria-label={showPassword ? 'Hide password' : 'Show password'}
                      onClick={() => setShowPassword((prev) => !prev)}
                    >
                      <i className={`fa-regular ${showPassword ? 'fa-eye-slash' : 'fa-eye'}`}></i>
                    </button>
                  </div>
                </div>

                <div className="auth-forgot-row">
                  <button
                    type="button"
                    className="auth-link-btn"
                    onClick={handleForgotPassword}
                  >
                    Forgot password?
                  </button>
                </div>

                <button type="submit" className="auth-submit-btn" disabled={submitting}>
                  <i className="fa-solid fa-right-to-bracket"></i>{' '}
                  {submitting ? 'Signing In...' : 'Sign In'}
                </button>
              </form>
            ) : (
              <form onSubmit={handleSignUp} className="auth-form">
                <div className="auth-field-group">
                  <label htmlFor="auth-signup-name">Full Name</label>
                  <input
                    id="auth-signup-name"
                    type="text"
                    autoComplete="name"
                    className="auth-input"
                    value={fullName}
                    onChange={(e) => setFullName(e.target.value)}
                    placeholder="Ayesha Tariq"
                    required
                  />
                </div>

                <div className="auth-field-group">
                  <label htmlFor="auth-signup-phone">Mobile Number (Optional)</label>
                  <input
                    id="auth-signup-phone"
                    type="tel"
                    autoComplete="tel"
                    className="auth-input"
                    value={phone}
                    onChange={(e) => setPhone(e.target.value)}
                    placeholder="+92 300 1234567"
                  />
                </div>

                <div className="auth-field-group">
                  <label htmlFor="auth-signup-email">Email Address</label>
                  <input
                    id="auth-signup-email"
                    type="email"
                    autoComplete="email"
                    className="auth-input"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="traveler@safarnama.pk"
                    required
                  />
                </div>

                <div className="auth-field-group">
                  <label htmlFor="auth-signup-password">Password (min 6 characters)</label>
                  <div className="auth-pw-field">
                    <input
                      id="auth-signup-password"
                      type={showPassword ? 'text' : 'password'}
                      autoComplete="new-password"
                      className="auth-input"
                      value={password}
                      onChange={(e) => setPassword(e.target.value)}
                      placeholder="Create a strong password"
                      minLength={6}
                      required
                    />
                    <button
                      type="button"
                      className="auth-pw-toggle"
                      aria-label={showPassword ? 'Hide password' : 'Show password'}
                      onClick={() => setShowPassword((prev) => !prev)}
                    >
                      <i className={`fa-regular ${showPassword ? 'fa-eye-slash' : 'fa-eye'}`}></i>
                    </button>
                  </div>
                </div>

                <button type="submit" className="auth-submit-btn" disabled={submitting}>
                  <i className="fa-solid fa-user-plus"></i>{' '}
                  {submitting ? 'Creating Account...' : 'Create Traveler Account'}
                </button>
              </form>
            )}

            <div className="auth-guest-footer">
              <Link href="/explore">Continue browsing as Guest &rarr;</Link>
            </div>
          </>
        )}
      </div>
    </section>
  );
}

export default function AuthPage() {
  return (
    <Suspense
      fallback={
        <section className="auth-page-section">
          <div className="auth-card-panel">
            <div className="auth-loading-state">Loading SafarNama account...</div>
          </div>
        </section>
      }
    >
      <AuthContent />
    </Suspense>
  );
}
