'use client';

import Image from 'next/image';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useState, useEffect } from 'react';
import { createClient } from '../lib/supabase/client';

function resolveUserDisplay(sbUser) {
  if (!sbUser) return null;
  const email = sbUser.email || '';
  const rawName =
    sbUser.user_metadata?.full_name ||
    (email ? email.split('@')[0].replace(/[._-]+/g, ' ') : 'Traveler');
  const fullName = rawName
    .split(/\s+/)
    .filter(Boolean)
    .map((p) => p.charAt(0).toUpperCase() + p.slice(1))
    .join(' ');
  return { email, fullName: fullName || 'Traveler', isCloud: true };
}

export default function Header() {
  const pathname = usePathname();
  const [theme, setTheme] = useState('light');
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [savedCount, setSavedCount] = useState(0);
  const [placesDropdownOpen, setPlacesDropdownOpen] = useState(false);
  const [user, setUser] = useState(null);
  const [userMenuOpen, setUserMenuOpen] = useState(false);

  useEffect(() => {
    let currentTheme = document.documentElement.getAttribute('data-theme') || 'light';
    try {
      const savedTheme = localStorage.getItem('safarnama_theme');
      if (savedTheme === 'dark' || savedTheme === 'light') currentTheme = savedTheme;
    } catch {
      // localStorage may be blocked; keep the DOM theme.
    }
    document.documentElement.setAttribute('data-theme', currentTheme);
    setTheme(currentTheme);

    const updateCount = () => {
      try {
        const saved = JSON.parse(localStorage.getItem('yt_saved_places') || '[]');
        setSavedCount(Array.isArray(saved) ? saved.length : 0);
      } catch {
        setSavedCount(0);
      }
    };

    const syncLocalUser = () => {
      try {
        const raw = localStorage.getItem('safarnama_web_user');
        if (raw) {
          setUser(JSON.parse(raw));
        } else {
          setUser(null);
        }
      } catch {
        setUser(null);
      }
    };

    updateCount();
    window.addEventListener('storage', updateCount);
    window.addEventListener('yt_saved_updated', updateCount);

    const supabase = createClient();
    let subscription = null;
    let refreshCloudUser = null;
    let handleStorageSync = null;

    if (supabase) {
      refreshCloudUser = () => {
        supabase.auth
          .getUser()
          .then(({ data }) => {
            setUser(resolveUserDisplay(data?.user));
          })
          .catch(() => {});
      };

      refreshCloudUser();

      const authRes = supabase.auth.onAuthStateChange((_event, session) => {
        setUser(resolveUserDisplay(session?.user));
      });
      subscription = authRes?.data?.subscription || null;

      handleStorageSync = (e) => {
        if (e.key === 'safarnama_auth_sync') {
          refreshCloudUser();
        }
      };

      window.addEventListener('focus', refreshCloudUser);
      window.addEventListener('safarnama_auth_changed', refreshCloudUser);
      window.addEventListener('storage', handleStorageSync);
    } else {
      syncLocalUser();
      window.addEventListener('safarnama_auth_changed', syncLocalUser);
    }

    return () => {
      window.removeEventListener('storage', updateCount);
      window.removeEventListener('yt_saved_updated', updateCount);
      window.removeEventListener('safarnama_auth_changed', syncLocalUser);
      if (refreshCloudUser) {
        window.removeEventListener('focus', refreshCloudUser);
        window.removeEventListener('safarnama_auth_changed', refreshCloudUser);
      }
      if (handleStorageSync) {
        window.removeEventListener('storage', handleStorageSync);
      }
      subscription?.unsubscribe();
    };
  }, []);

  // Lock body scroll on mobile when drawer is open
  useEffect(() => {
    if (mobileMenuOpen) {
      document.body.style.overflow = 'hidden';
    } else {
      document.body.style.overflow = '';
    }
    return () => {
      document.body.style.overflow = '';
    };
  }, [mobileMenuOpen]);

  // Close drawer on Escape key
  useEffect(() => {
    const handleKeyDown = (e) => {
      if (e.key === 'Escape' && mobileMenuOpen) {
        setMobileMenuOpen(false);
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => {
      window.removeEventListener('keydown', handleKeyDown);
    };
  }, [mobileMenuOpen]);

  // Close mobile drawer on route change
  useEffect(() => {
    setMobileMenuOpen(false);
    setPlacesDropdownOpen(false);
    setUserMenuOpen(false);
  }, [pathname]);

  const handleSignOut = async () => {
    const supabase = createClient();
    if (supabase) {
      try {
        await supabase.auth.signOut();
      } catch {
        // continue local cleanup
      }
    }
    try {
      localStorage.removeItem('safarnama_web_user');
    } catch {
      // ignore
    }
    setUser(null);
    setUserMenuOpen(false);
    setMobileMenuOpen(false);
    if (typeof window !== 'undefined') {
      window.dispatchEvent(new Event('safarnama_auth_changed'));
    }
  };

  const toggleTheme = () => {
    const nextTheme = theme === 'dark' ? 'light' : 'dark';
    setTheme(nextTheme);
    document.documentElement.setAttribute('data-theme', nextTheme);
    try {
      localStorage.setItem('safarnama_theme', nextTheme);
    } catch {
      // Theme still applies for this session if storage is unavailable.
    }
  };

  const navLinks = [
    { href: '/', label: 'Home', icon: 'fa-house' },
    { href: '/explore', label: 'Places', icon: 'fa-compass' },
    { href: '/tours', label: 'Tours', icon: 'fa-map-location-dot' },
    { href: '/hotels', label: 'Stays', icon: 'fa-hotel' },
    { href: '/transport', label: '4x4 Fleet', icon: 'fa-truck-monster' },
    { href: '/budget-calculator', label: 'Budget Calc', icon: 'fa-calculator' },
    { href: '/road-status', label: 'Road Status', icon: 'fa-route' },
  ];

  const drawerLinks = [
    { href: '/', label: 'Home', icon: 'fa-house' },
    { href: '/explore', label: 'Places to Book', icon: 'fa-compass' },
    { href: '/tours', label: 'Tour Packages', icon: 'fa-map-location-dot' },
    { href: '/hotels', label: 'Resorts & Stays', icon: 'fa-hotel' },
    { href: '/transport', label: '4x4 Rentals & Jeeps', icon: 'fa-truck-monster' },
    { href: '/budget-calculator', label: 'Budget & Fuel Calc', icon: 'fa-calculator' },
    { href: '/road-status', label: 'Road Clearance Radar', icon: 'fa-route' },
    { href: '/map', label: 'Pakistan Map', icon: 'fa-map' },
    { href: '/saved', label: 'Saved Places', icon: 'fa-bookmark', badge: savedCount },
    { href: '/trips', label: 'Plan Trip', icon: 'fa-calendar-days' },
  ];

  return (
    <header className="app-header">
      <div className="header-inner">
        {/* SafarNama PK Brand Logo */}
        <Link href="/" className="header-brand" onClick={() => setMobileMenuOpen(false)}>
          <div className="brand-logo-img-wrap">
            <Image
              src="/images/logo-icon.png"
              alt="SafarNama"
              width={40}
              height={40}
              className="brand-logo-img"
            />
          </div>
          <div className="brand-text">
            <span className="brand-name">
              SafarNama <span className="brand-badge-pk">PK</span>
            </span>
            <span className="brand-tagline">Pakistan Domestic Tourism Directory</span>
          </div>
        </Link>

        {/* Desktop Navigation Track */}
        <nav className="header-nav" aria-label="Main Navigation">
          {navLinks.map((link) => {
            const isActive = pathname === link.href || (link.href === '/explore' && pathname.startsWith('/explore'));
            
            if (link.href === '/explore') {
              return (
                <div
                  key={link.href}
                  className="nav-dropdown-wrapper"
                  onMouseEnter={() => setPlacesDropdownOpen(true)}
                  onMouseLeave={() => setPlacesDropdownOpen(false)}
                >
                  <Link
                    href="/explore"
                    className={`next-nav-link ${isActive ? 'active' : ''}`}
                    onClick={() => setPlacesDropdownOpen(false)}
                  >
                    <i className={`fa-solid ${link.icon}`}></i>
                    <span>{link.label}</span>
                    <i className="fa-solid fa-chevron-down nav-dropdown-arrow"></i>
                  </Link>
                  {placesDropdownOpen && (
                    <div className="nav-dropdown-menu">
                      <div className="nav-dropdown-header">Explore by Region &amp; Type</div>
                      <Link href="/explore" className="nav-dropdown-item" onClick={() => setPlacesDropdownOpen(false)}>
                        <div className="dropdown-item-icon emerald"><i className="fa-solid fa-globe"></i></div>
                        <div className="dropdown-item-text">
                          <strong>All Destinations</strong>
                          <small>Browse all 50+ valleys &amp; places</small>
                        </div>
                      </Link>
                      <Link href="/explore?region=Gilgit-Baltistan" className="nav-dropdown-item" onClick={() => setPlacesDropdownOpen(false)}>
                        <div className="dropdown-item-icon cyan"><i className="fa-solid fa-mountain"></i></div>
                        <div className="dropdown-item-text">
                          <strong>Gilgit-Baltistan</strong>
                          <small>Hunza, Skardu, Fairy Meadows, Deosai</small>
                        </div>
                      </Link>
                      <Link href="/explore?region=Khyber+Pakhtunkhwa" className="nav-dropdown-item" onClick={() => setPlacesDropdownOpen(false)}>
                        <div className="dropdown-item-icon emerald"><i className="fa-solid fa-tree"></i></div>
                        <div className="dropdown-item-text">
                          <strong>Khyber Pakhtunkhwa</strong>
                          <small>Swat, Kalam, Kumrat, Malam Jabba</small>
                        </div>
                      </Link>
                      <Link href="/explore?region=Azad+Jammu+%26+Kashmir" className="nav-dropdown-item" onClick={() => setPlacesDropdownOpen(false)}>
                        <div className="dropdown-item-icon ruby"><i className="fa-solid fa-water"></i></div>
                        <div className="dropdown-item-text">
                          <strong>Azad Kashmir</strong>
                          <small>Neelum Valley, Sharda, Arang Kel</small>
                        </div>
                      </Link>
                      <Link href="/explore?region=Balochistan" className="nav-dropdown-item" onClick={() => setPlacesDropdownOpen(false)}>
                        <div className="dropdown-item-icon gold"><i className="fa-solid fa-umbrella-beach"></i></div>
                        <div className="dropdown-item-text">
                          <strong>Balochistan Coast</strong>
                          <small>Gwadar, Hingol, Ormara Beach</small>
                        </div>
                      </Link>
                      <div className="nav-dropdown-divider"></div>
                      <div className="nav-dropdown-footer">
                        <Link href="/map" onClick={() => setPlacesDropdownOpen(false)}>
                          <i className="fa-solid fa-map-location-dot"></i> Interactive Pakistan Map &rarr;
                        </Link>
                      </div>
                    </div>
                  )}
                </div>
              );
            }

            return (
              <Link
                key={link.href}
                href={link.href}
                className={`next-nav-link ${isActive ? 'active' : ''}`}
              >
                <i className={`fa-solid ${link.icon}`}></i>
                <span>{link.label}</span>
                {link.badge > 0 && (
                  <span className="nav-badge-tag">{link.badge}</span>
                )}
              </Link>
            );
          })}
        </nav>

        {/* Header Right Actions */}
        <div className="header-actions">
          {/* Saved Destinations Shortcut */}
          <Link
            href="/saved"
            className={`header-action-btn ${pathname === '/saved' ? 'active' : ''}`}
            title="Saved Places & Bookmarks"
            aria-label="Saved Destinations"
          >
            <i className="fa-solid fa-bookmark"></i>
            {savedCount > 0 && <span className="nav-badge-tag">{savedCount}</span>}
          </Link>

          {/* Quick CTA to Plan Trip */}
          <Link href="/trips" className="btn-plan-header" title="Plan your customized Pakistan journey">
            <i className="fa-solid fa-route"></i>
            <span className="plan-label">Plan Journey</span>
          </Link>

          {/* Theme Toggler */}
          <button
            type="button"
            className="theme-toggle-btn"
            onClick={toggleTheme}
            title={theme === 'dark' ? 'Switch to Light Theme' : 'Switch to Dark Theme'}
            aria-label="Toggle color theme"
          >
            <i className={`fa-solid ${theme === 'dark' ? 'fa-sun' : 'fa-moon'}`}></i>
          </button>

          {/* Sign In / Traveler Account */}
          {user ? (
            <div className="header-user-wrapper">
              <button
                type="button"
                className="header-user-btn"
                onClick={() => setUserMenuOpen((prev) => !prev)}
                aria-expanded={userMenuOpen}
                aria-label="Traveler Account Menu"
              >
                <span className="header-user-avatar-dot">
                  {(user.fullName || user.email || 'T').charAt(0).toUpperCase()}
                </span>
                <span className="header-user-name">
                  {(user.fullName || 'Account').split(' ')[0]}
                </span>
                <i className="fa-solid fa-chevron-down" style={{ fontSize: '0.68rem' }}></i>
              </button>
              {userMenuOpen && (
                <div className="header-user-dropdown">
                  <div className="header-user-dropdown-meta">
                    <strong>{user.fullName}</strong>
                    <small>{user.email}</small>
                  </div>
                  <Link
                    href="/auth"
                    className="header-user-dropdown-item"
                    onClick={() => setUserMenuOpen(false)}
                  >
                    <i className="fa-solid fa-user"></i> My Account &amp; Profile
                  </Link>
                  <Link
                    href="/saved"
                    className="header-user-dropdown-item"
                    onClick={() => setUserMenuOpen(false)}
                  >
                    <i className="fa-solid fa-bookmark"></i> Saved Places
                  </Link>
                  <button
                    type="button"
                    className="header-user-dropdown-item signout"
                    onClick={handleSignOut}
                  >
                    <i className="fa-solid fa-right-from-bracket"></i> Sign Out
                  </button>
                </div>
              )}
            </div>
          ) : (
            <Link href="/auth" className="header-auth-btn" title="Sign In or Create Account">
              <i className="fa-solid fa-right-to-bracket"></i>
              <span>Sign In</span>
            </Link>
          )}

          {/* Responsive Mobile Menu Toggle Button */}
          <button
            type="button"
            className="mobile-menu-toggle-btn"
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            aria-label={mobileMenuOpen ? 'Close Navigation Menu' : 'Open Navigation Menu'}
            aria-expanded={mobileMenuOpen}
            aria-controls="mobile-drawer-menu"
          >
            <i className={`fa-solid ${mobileMenuOpen ? 'fa-xmark' : 'fa-bars'}`}></i>
          </button>
        </div>
      </div>

      {/* Backdrop overlay for outside tap */}
      {mobileMenuOpen && (
        <div
          className="mobile-drawer-backdrop"
          onClick={() => setMobileMenuOpen(false)}
          aria-hidden="true"
        />
      )}

      {/* Responsive Slide-Down Mobile Drawer */}
      {mobileMenuOpen && (
        <div
          id="mobile-drawer-menu"
          className="mobile-drawer-menu"
          role="dialog"
          aria-modal="true"
          aria-label="Mobile Navigation Menu"
        >
          <nav className="mobile-drawer-nav">
            {drawerLinks.map((link) => {
              const isActive = pathname === link.href;
              return (
                <div key={link.href}>
                  <Link
                    href={link.href}
                    className={`mobile-drawer-link ${isActive ? 'active' : ''}`}
                    onClick={() => setMobileMenuOpen(false)}
                  >
                    <div className="mobile-drawer-link-content">
                      <i className={`fa-solid ${link.icon}`}></i>
                      <span>{link.label}</span>
                    </div>
                    {link.badge > 0 && (
                      <span className="nav-badge-tag">{link.badge}</span>
                    )}
                  </Link>
                  {link.href === '/explore' && (
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px', padding: '4px 14px 8px 36px' }}>
                      <Link href="/explore?region=Gilgit-Baltistan" className="category-pill-btn" style={{ padding: '3px 8px', fontSize: '0.75rem', borderRadius: '9999px' }} onClick={() => setMobileMenuOpen(false)}>
                        Gilgit-Baltistan
                      </Link>
                      <Link href="/explore?region=Khyber+Pakhtunkhwa" className="category-pill-btn" style={{ padding: '3px 8px', fontSize: '0.75rem', borderRadius: '9999px' }} onClick={() => setMobileMenuOpen(false)}>
                        KPK
                      </Link>
                      <Link href="/explore?region=Azad+Jammu+%26+Kashmir" className="category-pill-btn" style={{ padding: '3px 8px', fontSize: '0.75rem', borderRadius: '9999px' }} onClick={() => setMobileMenuOpen(false)}>
                        Kashmir
                      </Link>
                      <Link href="/explore?region=Balochistan" className="category-pill-btn" style={{ padding: '3px 8px', fontSize: '0.75rem', borderRadius: '9999px' }} onClick={() => setMobileMenuOpen(false)}>
                        Balochistan
                      </Link>
                    </div>
                  )}
                </div>
              );
            })}

            <div className="mobile-drawer-footer">
              {user ? (
                <div className="mobile-drawer-auth-row">
                  <Link
                    href="/auth"
                    className="header-auth-btn"
                    style={{ flex: 1, justifyContent: 'center' }}
                    onClick={() => setMobileMenuOpen(false)}
                  >
                    <i className="fa-solid fa-user"></i>
                    <span>{user.fullName}</span>
                  </Link>
                  <button
                    type="button"
                    className="header-auth-btn"
                    onClick={handleSignOut}
                  >
                    <i className="fa-solid fa-right-from-bracket"></i>
                    <span>Sign Out</span>
                  </button>
                </div>
              ) : (
                <div className="mobile-drawer-auth-row">
                  <Link
                    href="/auth"
                    className="header-auth-btn"
                    style={{ flex: 1, justifyContent: 'center' }}
                    onClick={() => setMobileMenuOpen(false)}
                  >
                    <i className="fa-solid fa-right-to-bracket"></i>
                    <span>Sign In</span>
                  </Link>
                  <Link
                    href="/auth?tab=signup"
                    className="header-auth-btn"
                    style={{ flex: 1, justifyContent: 'center' }}
                    onClick={() => setMobileMenuOpen(false)}
                  >
                    <i className="fa-solid fa-user-plus"></i>
                    <span>Sign Up</span>
                  </Link>
                </div>
              )}
              <Link
                href="/trips"
                className="btn-primary"
                style={{ textAlign: 'center', justifyContent: 'center', width: '100%' }}
                onClick={() => setMobileMenuOpen(false)}
              >
                <i className="fa-solid fa-route"></i> Plan a Trip
              </Link>
              <div className="mobile-drawer-help">
                <span><i className="fa-solid fa-phone text-gold"></i> Helpline: (051) 111-72327</span>
                <span className="brand-badge-pk">Pakistan 🇵🇰</span>
              </div>
            </div>
          </nav>
        </div>
      )}
    </header>
  );
}
