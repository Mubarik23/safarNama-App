'use client';

import { useState, useEffect, Suspense } from 'react';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import { POPULAR_DESTINATIONS } from '../../lib/data/budgetData';

function AIPlannerContent() {
  const searchParams = useSearchParams();
  const destinationParam = searchParams.get('destination');

  const [destination, setDestination] = useState('hunza');
  const [days, setDays] = useState(5);
  const [travelers, setTravelers] = useState('Family (2 Adults + Kids)');
  const [itinerary, setItinerary] = useState(null);
  const [loading, setLoading] = useState(false);

  // Accept links such as /ai-planner?destination=skardu from the budget calculator.
  useEffect(() => {
    if (!destinationParam) return;
    const match = POPULAR_DESTINATIONS.find(
      (d) =>
        d.id.toLowerCase() === destinationParam.toLowerCase() ||
        d.name.toLowerCase() === destinationParam.toLowerCase()
    );
    if (match) setDestination(match.id);
  }, [destinationParam]);

  const selectedDestination =
    POPULAR_DESTINATIONS.find((d) => d.id === destination) || POPULAR_DESTINATIONS[0];

  const generatePlan = () => {
    setLoading(true);
    setTimeout(() => {
      const highlights = selectedDestination.highlights || [];
      const schedule = [];

      for (let day = 1; day <= days; day++) {
        if (day === 1) {
          schedule.push({
            day,
            title: `Arrival & Acclimatization in ${selectedDestination.name}`,
            details: `Travel to ${selectedDestination.name} via the main highway. Check in, rest, and enjoy an evening walk through the local bazaar. ${selectedDestination.jeepRequiredNotes || ''}`,
            stay: 'Verified local hotel or guesthouse',
          });
        } else if (day === days) {
          schedule.push({
            day,
            title: 'Scenic Return Journey',
            details: `Breakfast at the hotel, final souvenir shopping in ${selectedDestination.name}, and a safe drive back with daylight stops along the route.`,
            stay: 'Return journey',
          });
        } else {
          const highlight = highlights[(day - 2) % Math.max(highlights.length, 1)] || 'Local exploration';
          schedule.push({
            day,
            title: `Explore ${highlight}`,
            details: `Spend the day visiting ${highlight} in ${selectedDestination.name}. Allow time for photography, a regional lunch, and an early return before dark on mountain roads.`,
            stay: 'Verified local hotel or guesthouse',
          });
        }
      }

      setItinerary({
        destination: selectedDestination.name,
        days,
        travelers,
        schedule,
      });
      setLoading(false);
    }, 600);
  };

  return (
    <div className="section-container">
      {/* Top Quick Navigation Bar */}
      <div style={{ display: 'flex', gap: '8px', alignItems: 'center', marginBottom: '16px', flexWrap: 'wrap' }}>
        <Link href="/" style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', textDecoration: 'none', padding: '8px 16px', borderRadius: '10px', background: '#10b981', color: '#fff', fontWeight: 700, fontSize: '0.88rem' }}>
          <i className="fa-solid fa-house"></i> Return to Home Page
        </Link>
        <Link href="/tours" style={{ padding: '8px 14px', borderRadius: '10px', border: '1px solid rgba(255,255,255,0.15)', color: '#f8fafc', textDecoration: 'none', fontSize: '0.85rem' }}>
          <i className="fa-solid fa-map-location-dot text-emerald"></i> Tours
        </Link>
        <Link href="/hotels" style={{ padding: '8px 14px', borderRadius: '10px', border: '1px solid rgba(255,255,255,0.15)', color: '#f8fafc', textDecoration: 'none', fontSize: '0.85rem' }}>
          <i className="fa-solid fa-hotel text-gold"></i> Hotels
        </Link>
        <Link href="/transport" style={{ padding: '8px 14px', borderRadius: '10px', border: '1px solid rgba(255,255,255,0.15)', color: '#f8fafc', textDecoration: 'none', fontSize: '0.85rem' }}>
          <i className="fa-solid fa-truck-monster text-cyan"></i> 4x4 Jeeps
        </Link>
        <Link href="/road-status" style={{ padding: '8px 14px', borderRadius: '10px', border: '1px solid rgba(255,255,255,0.15)', color: '#f8fafc', textDecoration: 'none', fontSize: '0.85rem' }}>
          <i className="fa-solid fa-satellite-dish text-ruby"></i> Road Radar
        </Link>
      </div>

      <div className="page-header-box">
        <div className="badge-subtle" style={{ color: '#38bdf8', borderColor: 'rgba(56,189,248,0.4)' }}>
          <i className="fa-solid fa-wand-magic-sparkles text-cyan"></i> Smart Itinerary Builder
        </div>
        <h1 className="page-title">SafarAI Domestic Itinerary Generator</h1>
        <p className="page-description">
          Build a day-by-day Pakistan itinerary from verified destination highlights, seasonal notes, and road guidance.
          Plans are generated locally from the SafarNama dataset; no external AI service is connected.
        </p>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '30px', marginTop: '30px' }}>
        {/* Form Panel */}
        <div className="glass-panel" style={{ padding: '28px', borderRadius: '20px' }}>
          <h3 style={{ fontSize: '1.25rem', color: '#f8fafc', marginBottom: '20px' }}>Trip Parameters</h3>

          <div style={{ marginBottom: '16px' }}>
            <label htmlFor="ai-destination" style={{ display: 'block', fontSize: '0.85rem', color: '#94a3b8', marginBottom: '6px' }}>
              Where do you want to go?
            </label>
            <select
              id="ai-destination"
              value={destination}
              onChange={(e) => setDestination(e.target.value)}
              style={{ width: '100%', padding: '10px 14px', borderRadius: '10px', background: 'rgba(15,23,42,0.8)', border: '1px solid rgba(255,255,255,0.1)', color: '#f8fafc' }}
            >
              {POPULAR_DESTINATIONS.map((dest) => (
                <option key={dest.id} value={dest.id}>{dest.name}</option>
              ))}
            </select>
          </div>

          <div style={{ marginBottom: '16px' }}>
            <label htmlFor="ai-days" style={{ display: 'block', fontSize: '0.85rem', color: '#94a3b8', marginBottom: '6px' }}>
              Trip Duration (Days): {days} Days
            </label>
            <input
              id="ai-days"
              type="range"
              min="3"
              max="12"
              value={days}
              onChange={(e) => setDays(Number(e.target.value))}
              style={{ width: '100%', accentColor: '#10b981' }}
            />
          </div>

          <div style={{ marginBottom: '16px' }}>
            <label htmlFor="ai-travelers" style={{ display: 'block', fontSize: '0.85rem', color: '#94a3b8', marginBottom: '6px' }}>
              Travel Group:
            </label>
            <select
              id="ai-travelers"
              value={travelers}
              onChange={(e) => setTravelers(e.target.value)}
              style={{ width: '100%', padding: '10px 14px', borderRadius: '10px', background: 'rgba(15,23,42,0.8)', border: '1px solid rgba(255,255,255,0.1)', color: '#f8fafc' }}
            >
              <option value="Solo Traveler">Solo Traveler</option>
              <option value="Couple / Honeymoon">Couple / Honeymoon</option>
              <option value="Family (2 Adults + Kids)">Family (2 Adults + Kids)</option>
              <option value="Friends Group (4-8 Pax)">Friends Group (4-8 Pax)</option>
            </select>
          </div>

          <button
            onClick={generatePlan}
            disabled={loading}
            className="btn-primary"
            style={{ width: '100%', marginTop: '10px', padding: '14px' }}
          >
            <i className={`fa-solid ${loading ? 'fa-spinner fa-spin' : 'fa-wand-magic-sparkles'}`}></i>{' '}
            {loading ? 'Building itinerary...' : 'Generate Itinerary'}
          </button>
        </div>

        {/* Results Panel */}
        <div className="glass-panel" style={{ padding: '28px', borderRadius: '20px' }}>
          <h3 style={{ fontSize: '1.25rem', color: '#f8fafc', marginBottom: '20px' }}>
            {itinerary ? `Your Itinerary: ${itinerary.destination} (${itinerary.days} Days)` : 'Generated Itinerary Preview'}
          </h3>

          {!itinerary && (
            <div style={{ textAlign: 'center', padding: '50px 20px', color: '#64748b' }}>
              <i className="fa-solid fa-route" style={{ fontSize: '3rem', marginBottom: '16px', opacity: 0.5 }}></i>
              <p>Configure your destination and click &quot;Generate Itinerary&quot; to build your personalized plan.</p>
            </div>
          )}

          {itinerary && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {itinerary.schedule.map((item) => (
                <div key={item.day} style={{ background: 'rgba(15,23,42,0.6)', padding: '14px 18px', borderRadius: '12px', borderLeft: '3px solid #38bdf8' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                    <span style={{ fontSize: '0.8rem', fontWeight: 700, color: '#38bdf8' }}>DAY {item.day}</span>
                    <span style={{ fontSize: '0.75rem', color: '#94a3b8' }}>
                      <i className="fa-solid fa-bed text-emerald"></i> {item.stay}
                    </span>
                  </div>
                  <h4 style={{ fontSize: '1rem', color: '#f8fafc', marginBottom: '4px' }}>{item.title}</h4>
                  <p style={{ fontSize: '0.85rem', color: '#94a3b8', margin: 0 }}>{item.details}</p>
                </div>
              ))}
              {/* Post-Plan Navigation Hub */}
              <div style={{ marginTop: '24px', padding: '22px', borderRadius: '16px', background: 'linear-gradient(135deg, rgba(16, 185, 129, 0.08) 0%, rgba(15, 23, 42, 0.9) 100%)', border: '1px solid rgba(16, 185, 129, 0.35)' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '14px', borderBottom: '1px solid rgba(255,255,255,0.08)', paddingBottom: '12px' }}>
                  <div>
                    <h4 style={{ margin: '0 0 4px 0', fontSize: '1.15rem', color: '#fff', display: 'flex', alignItems: 'center', gap: '8px' }}>
                      <i className="fa-solid fa-compass text-emerald"></i> Where would you like to go next?
                    </h4>
                    <p style={{ margin: 0, fontSize: '0.85rem', color: '#94a3b8' }}>
                      Your itinerary is ready! Return to Home or browse verified domestic bookings.
                    </p>
                  </div>
                  <Link href="/" style={{ padding: '10px 20px', borderRadius: '10px', background: '#10b981', color: '#fff', fontWeight: 700, textDecoration: 'none', fontSize: '0.9rem', display: 'inline-flex', alignItems: 'center', gap: '6px' }}>
                    <i className="fa-solid fa-house"></i> Return to Home Page
                  </Link>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(130px, 1fr))', gap: '10px' }}>
                  <Link href="/" style={{ padding: '12px', textAlign: 'center', borderRadius: '12px', background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.12)', color: '#fff', textDecoration: 'none', fontSize: '0.88rem' }}>
                    <i className="fa-solid fa-house text-emerald" style={{ display: 'block', fontSize: '1.2rem', marginBottom: '4px' }}></i> Home Page
                  </Link>
                  <Link href="/tours" style={{ padding: '12px', textAlign: 'center', borderRadius: '12px', background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.12)', color: '#fff', textDecoration: 'none', fontSize: '0.88rem' }}>
                    <i className="fa-solid fa-map-location-dot text-emerald" style={{ display: 'block', fontSize: '1.2rem', marginBottom: '4px' }}></i> Tours
                  </Link>
                  <Link href="/hotels" style={{ padding: '12px', textAlign: 'center', borderRadius: '12px', background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.12)', color: '#fff', textDecoration: 'none', fontSize: '0.88rem' }}>
                    <i className="fa-solid fa-hotel text-gold" style={{ display: 'block', fontSize: '1.2rem', marginBottom: '4px' }}></i> Hotels
                  </Link>
                  <Link href="/transport" style={{ padding: '12px', textAlign: 'center', borderRadius: '12px', background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.12)', color: '#fff', textDecoration: 'none', fontSize: '0.88rem' }}>
                    <i className="fa-solid fa-truck-monster text-cyan" style={{ display: 'block', fontSize: '1.2rem', marginBottom: '4px' }}></i> 4x4 Jeeps
                  </Link>
                  <Link href="/road-status" style={{ padding: '12px', textAlign: 'center', borderRadius: '12px', background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.12)', color: '#fff', textDecoration: 'none', fontSize: '0.88rem' }}>
                    <i className="fa-solid fa-satellite-dish text-ruby" style={{ display: 'block', fontSize: '1.2rem', marginBottom: '4px' }}></i> Road Radar
                  </Link>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default function AIPlannerPage() {
  return (
    <Suspense fallback={<div className="page-loading-skeleton">Loading Trip Planner...</div>}>
      <AIPlannerContent />
    </Suspense>
  );
}
