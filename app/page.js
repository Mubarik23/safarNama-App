'use client';

import { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { INITIAL_ROAD_ALERTS } from '../lib/data/roadAlerts';

export default function HomePage() {
  const router = useRouter();
  const [searchQuery, setSearchQuery] = useState('');
  const [activeCategory, setActiveCategory] = useState('all');
  const [selectedRegion, setSelectedRegion] = useState('all');
  const [travelSeason, setTravelSeason] = useState('all');

  const categories = [
    { id: 'all', label: 'All Places', icon: 'fa-globe' },
    { id: 'Mountains & Valleys', label: 'Mountains & Valleys', icon: 'fa-mountain' },
    { id: 'Trekking & Adventure', label: 'Alpine Lakes', icon: 'fa-water' },
    { id: 'Cultural & Heritage', label: 'Heritage Sites', icon: 'fa-landmark' },
  ];

  // Search submit handler
  const handleSearchSubmit = (e) => {
    e.preventDefault();
    const params = new URLSearchParams();
    if (searchQuery.trim()) params.set('q', searchQuery.trim());
    if (selectedRegion !== 'all') params.set('region', selectedRegion);
    if (activeCategory !== 'all') params.set('category', activeCategory);
    if (travelSeason !== 'all') params.set('season', travelSeason);
    const qs = params.toString();
    router.push(qs ? `/explore?${qs}` : '/explore');
  };

  const roadAlertsSnapshot = INITIAL_ROAD_ALERTS.slice(0, 3);

  return (
    <div className="home-page-container">
      {/* HERO SECTION - COMPACT & WINDOW-FITTING BOOKING HUB */}
      <section className="yt-hero-section">
        <div className="container-inner">
          <div className="yt-hero-content">
            <div className="yt-hero-badge">
              <span>EXPEDITION REGISTRY &amp; FIELD GUIDE</span>
            </div>

            <h1 className="yt-hero-title">
              Travel across the valleys, passes, and coast of Pakistan
            </h1>

            <p className="yt-hero-subtitle">
              Curated routes for 50+ northern valleys, mountain stays, and high-altitude 4x4 tracks. Road reference guidance for KKH, Babusar, and Lowari — confirm live conditions before travel.
            </p>

            {/* Comprehensive Liquid Glass Booking Search Card */}
            <div className="yt-hero-booking-card">
              {/* Category Filter Tabs */}
              <div className="booking-cat-tabs">
                {categories.map((cat) => (
                  <button
                    key={cat.id}
                    type="button"
                    className={`booking-cat-tab ${activeCategory === cat.id ? 'active' : ''}`}
                    onClick={() => setActiveCategory(cat.id)}
                  >
                    <i className={`fa-solid ${cat.icon}`}></i>
                    <span>{cat.label}</span>
                  </button>
                ))}
              </div>

              {/* Booking Search Form */}
              <form onSubmit={handleSearchSubmit} className="booking-form-grid">
                <div className="booking-field">
                  <label htmlFor="hero-dest-input">
                    <i className="fa-solid fa-location-dot text-teal"></i> Destination / Valley
                  </label>
                  <div className="booking-input-wrap">
                    <input
                      id="hero-dest-input"
                      type="text"
                      className="booking-input"
                      placeholder="e.g. Hunza, Skardu, Swat, Gwadar..."
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                      aria-label="Search destinations in Pakistan"
                    />
                    {searchQuery && (
                      <button
                        type="button"
                        className="booking-input-clear"
                        onClick={() => setSearchQuery('')}
                        title="Clear destination"
                      >
                        <i className="fa-solid fa-xmark"></i>
                      </button>
                    )}
                  </div>
                </div>

                <div className="booking-field">
                  <label htmlFor="hero-region-select">
                    <i className="fa-solid fa-map text-gold"></i> Province / Region
                  </label>
                  <select
                    id="hero-region-select"
                    className="booking-input booking-select"
                    value={selectedRegion}
                    onChange={(e) => setSelectedRegion(e.target.value)}
                  >
                    <option value="all">All Pakistan</option>
                    <option value="Gilgit-Baltistan">Gilgit-Baltistan</option>
                    <option value="Khyber Pakhtunkhwa">Khyber Pakhtunkhwa</option>
                    <option value="Azad Jammu & Kashmir">Azad Kashmir</option>
                    <option value="Balochistan">Balochistan</option>
                    <option value="Punjab">Punjab</option>
                    <option value="Sindh">Sindh</option>
                  </select>
                </div>

                <div className="booking-field">
                  <label htmlFor="hero-season-select">
                    <i className="fa-solid fa-calendar-check text-cyan"></i> Best Travel Season
                  </label>
                  <select
                    id="hero-season-select"
                    className="booking-input booking-select"
                    value={travelSeason}
                    onChange={(e) => setTravelSeason(e.target.value)}
                  >
                    <option value="all">Any Season</option>
                    <option value="summer">Summer Peak (May - Sep)</option>
                    <option value="autumn">Autumn Foliage (Oct - Nov)</option>
                    <option value="spring">Spring Blossom (Mar - Apr)</option>
                    <option value="winter">Winter Snow (Dec - Feb)</option>
                  </select>
                </div>

                <div className="booking-action-field">
                  <button type="submit" className="btn-primary btn-booking-search">
                    <i className="fa-solid fa-compass"></i>
                    <span>Search Booking Places</span>
                  </button>
                </div>
              </form>

              {/* Direct Places Links */}
              <div className="booking-quick-direct">
                <span className="direct-hint">
                  <i className="fa-solid fa-sparkles text-gold"></i> Direct Catalog:
                </span>
                <Link href="/explore" className="direct-link">
                  Browse All 50+ Places &rarr;
                </Link>
                <span className="direct-sep">•</span>
                <Link href="/map" className="direct-link">
                  <i className="fa-solid fa-map-location-dot text-teal"></i> Interactive Map
                </Link>
              </div>
            </div>

            {/* Quick Popular Places Shortcuts */}
            <div className="hero-quick-places-pills">
              <span className="quick-pill-label">
                <i className="fa-solid fa-location-dot text-teal"></i> Popular:
              </span>
              <Link href="/explore?region=Gilgit-Baltistan&q=Hunza" className="quick-place-pill">
                Hunza Valley
              </Link>
              <Link href="/explore?region=Gilgit-Baltistan&q=Skardu" className="quick-place-pill">
                Skardu &amp; Deosai
              </Link>
              <Link href="/explore?region=Khyber+Pakhtunkhwa&q=Swat" className="quick-place-pill">
                Swat &amp; Kalam
              </Link>
              <Link href="/explore?region=Azad+Jammu+%26+Kashmir&q=Neelum" className="quick-place-pill">
                Neelum Valley
              </Link>
              <Link href="/explore?region=Balochistan&q=Gwadar" className="quick-place-pill">
                Gwadar Coast
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* QUICK CORE QUESTIONS NAVIGATION STRIP */}
      <section className="hero-questions-section">
        <div className="container-inner">
          <div className="hero-questions-strip">
            <Link href="/explore" className="question-pill">
              <span className="q-tag">Where can I travel?</span>
              <span className="q-link">Browse 14+ Valleys &amp; Regions &rarr;</span>
            </Link>
            <div className="q-divider"></div>
            <Link href="/budget-calculator" className="question-pill">
              <span className="q-tag">What will it cost?</span>
              <span className="q-link">Smart Fuel &amp; Toll Calculator &rarr;</span>
            </Link>
            <div className="q-divider"></div>
            <Link href="/map" className="question-pill">
              <span className="q-tag">How do I find a place?</span>
              <span className="q-link">Interactive Pakistan Map &rarr;</span>
            </Link>
            <div className="q-divider"></div>
            <Link href="/trips" className="question-pill">
              <span className="q-tag">How do I plan?</span>
              <span className="q-link">Step-by-Step Trip Builder &rarr;</span>
            </Link>
          </div>
        </div>
      </section>

      {/* SMART TRAVEL BUDGET & FUEL CALCULATOR SHOWCASE BANNER */}
      <section className="section-block">
        <div className="container-inner">
          <div className="home-calc-banner">
            <div className="home-calc-banner-content">
              <div className="badge-subtle">
                <i className="fa-solid fa-calculator text-emerald"></i> Interactive Road Trip Estimator
              </div>
              <h2 className="home-calc-title">
                Know Your Exact Travel Costs <span className="text-gradient-emerald">Before You Depart</span>
              </h2>
              <p className="home-calc-desc">
                Calculate realistic vehicle fuel consumption on steep northern mountain gradients, verified M-2 &amp; M-15 motorway tolls,
                hotel stays, and local 4x4 mountain jeep hire for Hunza, Skardu, Swat, Naran, and Gwadar.
              </p>
              <div className="home-calc-chips">
                <span className="home-calc-chip"><i className="fa-solid fa-gas-pump text-amber"></i> Real Fuel Rates</span>
                <span className="home-calc-chip"><i className="fa-solid fa-road-barrier text-sky"></i> M-Tag Tolls</span>
                <span className="home-calc-chip"><i className="fa-solid fa-truck-monster text-emerald"></i> 4x4 Jeep Rentals</span>
                <span className="home-calc-chip"><i className="fa-solid fa-bed text-purple"></i> Verified Stays</span>
              </div>
              <div className="home-calc-actions">
                <Link href="/budget-calculator" className="btn-primary" id="btn-home-calc-cta">
                  <i className="fa-solid fa-calculator"></i>
                  <span>Launch Budget &amp; Fuel Calculator</span>
                </Link>
                <Link href="/ai-planner" className="btn-secondary">
                  <i className="fa-solid fa-wand-magic-sparkles"></i>
                  <span>AI Trip Planner</span>
                </Link>
              </div>
            </div>

            <div className="home-calc-preview-card">
              <div className="home-calc-preview-header">
                <span className="calc-pulse-dot"></span>
                <span>Corridor: Islamabad ➔ Hunza Valley</span>
              </div>
              <div className="home-calc-preview-total">
                <span className="preview-label">Estimated 5-Day Round Trip</span>
                <div className="preview-amount">PKR 78,400</div>
                <div className="preview-per-person">≈ PKR 19,600 / person (4 travelers)</div>
              </div>
              <div className="home-calc-preview-breakdown">
                <div className="preview-row"><span>⛽ Fuel (1,170 KM)</span><strong>PKR 24,750</strong></div>
                <div className="preview-row"><span>🛣️ Motorway &amp; KKH Tolls</span><strong>PKR 2,500</strong></div>
                <div className="preview-row"><span>🏨 Stays (4 Nights, 2 Rooms)</span><strong>PKR 30,000</strong></div>
                <div className="preview-row"><span>🍲 Food &amp; Refreshments</span><strong>PKR 14,000</strong></div>
              </div>
              <Link href="/budget-calculator" className="home-calc-preview-link">
                Customize with your car &amp; route &rarr;
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* HOW TO PLAN YOUR TRIP: 3-STEP INTUITIVE WORKFLOW */}
      <section className="section-block">
        <div className="container-inner">
          <div className="planning-guide-card">
            <div className="badge-subtle">
              <i className="fa-solid fa-route text-teal"></i> Simple Travel Guide
            </div>
            <h2 className="section-heading" style={{ marginBottom: '12px' }}>
              How to Plan Your Pakistan Trip with SafarNama PK
            </h2>
            <p className="section-subtext" style={{ maxWidth: '640px', margin: '0 auto 36px' }}>
              Follow three simple steps to discover places, check real highway alerts, and organize your journey.
            </p>

            <div className="planning-steps-grid">
              <div className="planning-step-item">
                <div className="step-circle-icon text-teal">
                  <i className="fa-solid fa-magnifying-glass"></i>
                </div>
                <div className="step-number-tag">Step 1</div>
                <h3 className="step-item-title">Discover a Destination</h3>
                <p className="step-item-desc">
                  Browse Hunza, Skardu, Swat, Fairy Meadows, or coastal Gwadar. Save the places you love with one click.
                </p>
                <Link href="/explore" className="step-link">
                  Browse Places &rarr;
                </Link>
              </div>

              <div className="planning-step-item">
                <div className="step-circle-icon text-amber">
                  <i className="fa-solid fa-shield-halved"></i>
                </div>
                <div className="step-number-tag">Step 2</div>
                <h3 className="step-item-title">Check Highway Status</h3>
                <p className="step-item-desc">
                  View live clearance on KKH, Babusar Pass, Jaglot-Skardu, and Lowari Tunnel verified by NHMP before traveling.
                </p>
                <Link href="/road-status" className="step-link">
                  Check Road Alerts &rarr;
                </Link>
              </div>

              <div className="planning-step-item">
                <div className="step-circle-icon text-cyan">
                  <i className="fa-solid fa-calendar-check"></i>
                </div>
                <div className="step-number-tag">Step 3</div>
                <h3 className="step-item-title">Build Your Itinerary</h3>
                <p className="step-item-desc">
                  Organize daily stops, estimate realistic local PKR costs, and export or print your customized travel plan.
                </p>
                <Link href="/trips" className="step-link">
                  Start Planning &rarr;
                </Link>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* USEFUL TRAVEL INFORMATION & HIGHWAY UPDATES SNAPSHOT */}
      <section className="section-block section-alt-bg">
        <div className="container-inner">
          <div className="section-header-flex">
            <div>
              <div className="badge-subtle">
                <i className="fa-solid fa-satellite-dish text-emerald"></i> Route Reference Guide
              </div>
              <h2 className="section-heading">Northern Highway Advisory Snapshot</h2>
              <p className="section-subtext">
                Curated reference guidance for major northern corridors and mountain passes. Confirm current conditions with NHMP (130) before you travel.
              </p>
            </div>
            <Link href="/road-status" className="btn-link-action">
              <span>View All 7 Highways</span>
              <i className="fa-solid fa-arrow-right"></i>
            </Link>
          </div>

          <div className="road-snapshot-grid">
            {roadAlertsSnapshot.map((alert) => {
              const isOpen = alert.statusLevel === 'success' || alert.status.includes('OPEN');
              return (
                <div key={alert.id} className="road-snapshot-card yt-card">
                  <div className="road-snapshot-top">
                    <span className={`status-pill ${isOpen ? 'open' : 'caution'}`}>
                      {isOpen ? 'OPEN' : alert.status}
                    </span>
                    <span className="road-weather-pill">
                      <i className="fa-solid fa-cloud-sun text-cyan"></i> {alert.weather}
                    </span>
                  </div>
                  <h3 className="road-snapshot-title">{alert.highway}</h3>
                  <p className="road-snapshot-section">{alert.section}</p>
                  <p className="road-snapshot-advisory">{alert.advisory}</p>
                  <div className="road-snapshot-footer">
                    <span className="freshness-text">
                      <i className="fa-regular fa-clock"></i> {alert.lastUpdated || 'Verified recently'}
                    </span>
                    <Link href="/road-status" className="btn-link-sm">
                      Details &gt;
                    </Link>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </section>
    </div>
  );
}
