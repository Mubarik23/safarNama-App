'use client';

import { useState } from 'react';
import Image from 'next/image';
import { INITIAL_TRANSPORT } from '../../lib/data/transport';

export default function TransportPage() {
  const [bookingNotice, setBookingNotice] = useState('');

  const selectVehicle = (vehicle) => {
    try {
      const saved = JSON.parse(localStorage.getItem('safarnama_vehicle_requests') || '[]');
      const requests = Array.isArray(saved) ? saved : [];
      requests.unshift({ vehicleId: vehicle.id, name: vehicle.name, savedAt: new Date().toISOString() });
      localStorage.setItem('safarnama_vehicle_requests', JSON.stringify(requests.slice(0, 20)));
      setBookingNotice(`${vehicle.name} saved to this browser. Vehicle booking is not connected yet.`);
    } catch (err) {
      console.error('Could not save vehicle selection:', err);
      setBookingNotice(`You selected ${vehicle.name}. Vehicle booking is not connected yet.`);
    }
  };

  return (
    <div className="section-container">
      <div className="page-header-box">
        <div className="badge-subtle">
          <i className="fa-solid fa-truck-monster text-emerald"></i> Mountain Fleet
        </div>
        <h1 className="page-title">4x4 Mountain Jeeps & Executive Chauffeurs</h1>
        <p className="page-description">
          Vetted high-clearance 4WD vehicles (Toyota Prado, Land Cruiser V8, Revo, and Hiace Cabin)
          with seasoned mountain drivers experienced on Babusar Pass, Deosai, and the Karakoram Highway.
        </p>
      </div>

      {bookingNotice && (
        <div className="transport-booking-notice" role="status">
          <i className="fa-solid fa-circle-info text-teal"></i>
          <span>{bookingNotice}</span>
          <button type="button" onClick={() => setBookingNotice('')} aria-label="Dismiss notice">
            <i className="fa-solid fa-xmark"></i>
          </button>
        </div>
      )}

      <div className="fleet-grid">
        {INITIAL_TRANSPORT.map((vehicle) => (
          <article key={vehicle.id} className="fleet-card">
            <div className="fleet-image-wrap">
              <Image
                src={vehicle.image}
                alt={vehicle.name}
                fill
                sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"
              />
              <span className="fleet-category">{vehicle.category}</span>
              <span className="fleet-capacity">
                <i className="fa-solid fa-users"></i> {vehicle.capacity}
              </span>
            </div>

            <div className="fleet-card-body">
              <h3>{vehicle.name}</h3>
              <p className="fleet-meta">
                <strong>Capacity:</strong> {vehicle.capacity} · {vehicle.driverIncluded ? 'Chauffeur Included' : 'Self Drive'}
              </p>

              <div className="fleet-terrain">
                <i className="fa-solid fa-route"></i>
                <span><strong>Suitable for</strong> {vehicle.terrainSuitability}</span>
              </div>

              <div className="fleet-features">
                {vehicle.features.slice(0, 3).map((feature, index) => (
                  <span key={index}><i className="fa-solid fa-check"></i> {feature}</span>
                ))}
              </div>

              <div className="fleet-card-footer">
                <div>
                  <span className="fleet-rate-label">Rate per day</span>
                  <div className="fleet-rate">PKR {vehicle.ratePerDayPKR.toLocaleString()}</div>
                </div>
                <button className="btn-primary-sm" onClick={() => selectVehicle(vehicle)}>
                  Book vehicle
                </button>
              </div>
            </div>
          </article>
        ))}
      </div>
    </div>
  );
}
