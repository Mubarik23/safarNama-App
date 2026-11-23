'use client';

import { useState, useMemo, useEffect } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import {
  ORIGIN_CITIES,
  POPULAR_DESTINATIONS,
  ROUTE_MATRIX,
  VEHICLE_OPTIONS,
  DEFAULT_FUEL_PRICES,
  ACCOMMODATION_TIERS,
  DINING_TIERS,
  POPULAR_ADDONS,
} from '../lib/data/budgetData';

export default function TravelBudgetCalculator() {
  // 1. Origin & Destination State
  const [origin, setOrigin] = useState('islamabad');
  const [destination, setDestination] = useState('hunza');
  const [isRoundTrip, setIsRoundTrip] = useState(true);
  const [customDistanceKm, setCustomDistanceKm] = useState(null);

  // 2. Travelers & Duration
  const [travelers, setTravelers] = useState(4);
  const [durationDays, setDurationDays] = useState(5);
  const [roomsCount, setRoomsCount] = useState(2);

  // Auto-update rooms count when travelers change if not explicitly overridden
  const handleTravelersChange = (newCount) => {
    const validCount = Math.max(1, Math.min(20, Number(newCount) || 1));
    setTravelers(validCount);
    // suggest 2 persons per room, respecting the room stepper's limit
    const suggestedRooms = Math.min(10, Math.ceil(validCount / 2));
    setRoomsCount(suggestedRooms);
  };

  // 3. Vehicle & Fuel State
  const [vehicleId, setVehicleId] = useState('sedan');
  const [fuelType, setFuelType] = useState('petrol');
  const [fuelPricePerLiter, setFuelPricePerLiter] = useState(DEFAULT_FUEL_PRICES.petrol);
  const [customEfficiency, setCustomEfficiency] = useState(null);

  // 4. Stays & Dining
  const [accommodationTier, setAccommodationTier] = useState('standard');
  const [diningTier, setDiningTier] = useState('standard');

  // 5. Addons & Contingency
  const [selectedAddons, setSelectedAddons] = useState(['localJeep', 'parkEntry']);
  const [contingencyPercent, setContingencyPercent] = useState(10); // 10% emergency reserve

  // 6. UI Notification / Toast
  const [copyToast, setCopyToast] = useState(false);
  const [saveToast, setSaveToast] = useState(false);
  const [savedBudgetsCount, setSavedBudgetsCount] = useState(0);

  // Sync saved count
  useEffect(() => {
    try {
      const saved = JSON.parse(localStorage.getItem('safarnama_saved_budgets') || '[]');
      setSavedBudgetsCount(Array.isArray(saved) ? saved.length : 0);
    } catch {
      setSavedBudgetsCount(0);
    }
  }, []);

  // Update default fuel price when fuel type or vehicle changes
  useEffect(() => {
    const selectedVeh = VEHICLE_OPTIONS.find((v) => v.id === vehicleId);
    if (selectedVeh) {
      const defaultType = selectedVeh.fuelType;
      setFuelType(defaultType);
      setFuelPricePerLiter(DEFAULT_FUEL_PRICES[defaultType] || 275);
      setCustomEfficiency(selectedVeh.avgKmPerLiter);
    }
  }, [vehicleId]);

  // Selected vehicle object
  const currentVehicle = useMemo(() => {
    return VEHICLE_OPTIONS.find((v) => v.id === vehicleId) || VEHICLE_OPTIONS[2];
  }, [vehicleId]);

  // Selected destination object
  const currentDestObj = useMemo(() => {
    return POPULAR_DESTINATIONS.find((d) => d.id === destination) || POPULAR_DESTINATIONS[0];
  }, [destination]);

  // Route Matrix lookup
  const routeKey = `${origin}-${destination}`;
  const routeInfo = useMemo(() => {
    return (
      ROUTE_MATRIX[routeKey] || {
        distanceKm: 600,
        tollPKR: 1500,
        highway: 'National Highway & Expressways Network',
      }
    );
  }, [routeKey]);

  // Effective distance & tolls based on round-trip multiplier
  const effectiveDistanceKm = useMemo(() => {
    const baseOneWay = customDistanceKm !== null ? customDistanceKm : routeInfo.distanceKm;
    return isRoundTrip ? baseOneWay * 2 : baseOneWay;
  }, [customDistanceKm, routeInfo.distanceKm, isRoundTrip]);

  const effectiveTollPKR = useMemo(() => {
    return isRoundTrip ? routeInfo.tollPKR * 2 : routeInfo.tollPKR;
  }, [routeInfo.tollPKR, isRoundTrip]);

  // Current Fuel Efficiency
  const effectiveKmPerLiter = useMemo(() => {
    return customEfficiency !== null && customEfficiency > 0
      ? customEfficiency
      : currentVehicle.avgKmPerLiter;
  }, [customEfficiency, currentVehicle.avgKmPerLiter]);

  // Fuel Calculation
  const fuelLitersNeeded = useMemo(() => {
    if (!effectiveKmPerLiter || effectiveKmPerLiter <= 0) return 0;
    return Math.round((effectiveDistanceKm / effectiveKmPerLiter) * 10) / 10;
  }, [effectiveDistanceKm, effectiveKmPerLiter]);

  const totalFuelCostPKR = useMemo(() => {
    return Math.round(fuelLitersNeeded * fuelPricePerLiter);
  }, [fuelLitersNeeded, fuelPricePerLiter]);

  // Accommodation Calculation (Nights = Duration - 1, minimum 1)
  const nightsCount = Math.max(1, durationDays - 1);
  const selectedAccommObj = useMemo(() => {
    return ACCOMMODATION_TIERS.find((a) => a.id === accommodationTier) || ACCOMMODATION_TIERS[1];
  }, [accommodationTier]);

  const totalStayCostPKR = useMemo(() => {
    return selectedAccommObj.pricePerRoomNight * roomsCount * nightsCount;
  }, [selectedAccommObj.pricePerRoomNight, roomsCount, nightsCount]);

  // Dining Calculation
  const selectedDiningObj = useMemo(() => {
    return DINING_TIERS.find((d) => d.id === diningTier) || DINING_TIERS[1];
  }, [diningTier]);

  const totalFoodCostPKR = useMemo(() => {
    return selectedDiningObj.costPerPersonDay * travelers * durationDays;
  }, [selectedDiningObj.costPerPersonDay, travelers, durationDays]);

  // Addons Calculation
  const totalAddonsCostPKR = useMemo(() => {
    let sum = 0;
    selectedAddons.forEach((addonId) => {
      const item = POPULAR_ADDONS.find((a) => a.id === addonId);
      if (item) {
        if (item.unit === 'per person') {
          sum += item.costPKR * travelers;
        } else {
          sum += item.costPKR;
        }
      }
    });
    return sum;
  }, [selectedAddons, travelers]);

  // Subtotal before contingency
  const subtotalPKR = useMemo(() => {
    return totalFuelCostPKR + effectiveTollPKR + totalStayCostPKR + totalFoodCostPKR + totalAddonsCostPKR;
  }, [totalFuelCostPKR, effectiveTollPKR, totalStayCostPKR, totalFoodCostPKR, totalAddonsCostPKR]);

  // Emergency Contingency
  const contingencyCostPKR = useMemo(() => {
    return Math.round((subtotalPKR * contingencyPercent) / 100);
  }, [subtotalPKR, contingencyPercent]);

  // Grand Total
  const grandTotalPKR = useMemo(() => {
    return subtotalPKR + contingencyCostPKR;
  }, [subtotalPKR, contingencyCostPKR]);

  // Cost Per Traveler
  const costPerPersonPKR = useMemo(() => {
    return Math.round(grandTotalPKR / Math.max(1, travelers));
  }, [grandTotalPKR, travelers]);

  // Category Percentages for Visual Progress Bar
  const breakdownPercentages = useMemo(() => {
    if (grandTotalPKR === 0) return { fuel: 20, tolls: 5, stays: 40, food: 25, addons: 10 };
    return {
      fuel: Math.round((totalFuelCostPKR / grandTotalPKR) * 100),
      tolls: Math.round((effectiveTollPKR / grandTotalPKR) * 100),
      stays: Math.round((totalStayCostPKR / grandTotalPKR) * 100),
      food: Math.round((totalFoodCostPKR / grandTotalPKR) * 100),
      addons: Math.round(((totalAddonsCostPKR + contingencyCostPKR) / grandTotalPKR) * 100),
    };
  }, [grandTotalPKR, totalFuelCostPKR, effectiveTollPKR, totalStayCostPKR, totalFoodCostPKR, totalAddonsCostPKR, contingencyCostPKR]);

  // Toggle Addon
  const toggleAddon = (addonId) => {
    setSelectedAddons((prev) =>
      prev.includes(addonId) ? prev.filter((id) => id !== addonId) : [...prev, addonId]
    );
  };

  // Copy Plan
  const copyPlanToClipboard = () => {
    const originName = ORIGIN_CITIES.find((c) => c.id === origin)?.name || origin;
    const destName = currentDestObj.name;
    const tripText = `🏔️ SafarNama PK - Travel Budget Estimation
------------------------------------------
📍 Route: ${originName} ➔ ${destName} (${isRoundTrip ? 'Round Trip' : 'One-Way'})
🚗 Total Distance: ${effectiveDistanceKm.toLocaleString()} KM via ${routeInfo.highway}
🚙 Vehicle: ${currentVehicle.name} (${effectiveKmPerLiter} km/L @ PKR ${fuelPricePerLiter}/L)
👥 Group: ${travelers} Travelers • ⏳ ${durationDays} Days (${nightsCount} Nights, ${roomsCount} Rooms)

💰 COST BREAKDOWN:
• ⛽ Fuel (${fuelLitersNeeded} Litres): PKR ${totalFuelCostPKR.toLocaleString()}
• 🛣️ Motorway & KKH Tolls: PKR ${effectiveTollPKR.toLocaleString()}
• 🏨 Accommodation (${selectedAccommObj.name}): PKR ${totalStayCostPKR.toLocaleString()}
• 🍲 Dining & Food (${selectedDiningObj.name}): PKR ${totalFoodCostPKR.toLocaleString()}
• 🚙 Mountain Excursions & Permits: PKR ${totalAddonsCostPKR.toLocaleString()}
• 🛡️ Emergency Contingency (${contingencyPercent}%): PKR ${contingencyCostPKR.toLocaleString()}

==========================================
⭐ GRAND TOTAL: PKR ${grandTotalPKR.toLocaleString()}
👤 PER PERSON: PKR ${costPerPersonPKR.toLocaleString()}
------------------------------------------
Generated on SafarNama.pk - Pakistan Domestic Tourism Directory`;

    const showCopyToast = () => {
      setCopyToast(true);
      setTimeout(() => setCopyToast(false), 3000);
    };

    // Fallback for browsers/contexts where the async Clipboard API is blocked.
    const copyWithFallback = () => {
      try {
        const textarea = document.createElement('textarea');
        textarea.value = tripText;
        textarea.style.position = 'fixed';
        textarea.style.opacity = '0';
        document.body.appendChild(textarea);
        textarea.select();
        document.execCommand('copy');
        document.body.removeChild(textarea);
        showCopyToast();
      } catch (err) {
        console.error('Could not copy budget plan:', err);
      }
    };

    if (navigator?.clipboard?.writeText) {
      navigator.clipboard.writeText(tripText).then(showCopyToast).catch(copyWithFallback);
    } else {
      copyWithFallback();
    }
  };

  // Save to LocalStorage
  const saveBudget = () => {
    try {
      const saved = JSON.parse(localStorage.getItem('safarnama_saved_budgets') || '[]');
      const newEntry = {
        id: Date.now(),
        date: new Date().toLocaleDateString('en-PK', { month: 'short', day: 'numeric', year: 'numeric' }),
        origin: ORIGIN_CITIES.find((c) => c.id === origin)?.name || origin,
        destination: currentDestObj.name,
        travelers,
        durationDays,
        grandTotalPKR,
        costPerPersonPKR,
        vehicleName: currentVehicle.name,
      };
      const updated = [newEntry, ...saved.slice(0, 9)];
      localStorage.setItem('safarnama_saved_budgets', JSON.stringify(updated));
      setSavedBudgetsCount(updated.length);
      setSaveToast(true);
      setTimeout(() => setSaveToast(false), 3000);
    } catch (err) {
      console.error('Error saving budget plan:', err);
    }
  };

  // Reset to Defaults
  const resetDefaults = () => {
    setOrigin('islamabad');
    setDestination('hunza');
    setIsRoundTrip(true);
    setCustomDistanceKm(null);
    setTravelers(4);
    setDurationDays(5);
    setRoomsCount(2);
    setVehicleId('sedan');
    setFuelType('petrol');
    setFuelPricePerLiter(DEFAULT_FUEL_PRICES.petrol);
    setCustomEfficiency(null);
    setAccommodationTier('standard');
    setDiningTier('standard');
    setSelectedAddons(['localJeep', 'parkEntry']);
    setContingencyPercent(10);
  };

  return (
    <div className="budget-calc-wrapper" id="travel-budget-calculator">
      {/* Toast Feedback */}
      {copyToast && (
        <div className="calc-toast-notification animate-bounce-subtle">
          <i className="fa-solid fa-circle-check text-emerald"></i>
          <span>Complete Travel Budget copied to clipboard!</span>
        </div>
      )}
      {saveToast && (
        <div className="calc-toast-notification animate-bounce-subtle">
          <i className="fa-solid fa-bookmark text-emerald"></i>
          <span>Budget saved to your SafarNama Trip Blueprints!</span>
        </div>
      )}

      {/* Main Split Grid */}
      <div className="calc-main-grid">
        {/* Left Column: Interactive Inputs */}
        <div className="calc-inputs-column">
          {/* STEP 1: Route Selection */}
          <section className="calc-card-panel" aria-labelledby="step-route-heading">
            <div className="calc-step-header">
              <span className="calc-step-number">01</span>
              <div>
                <h3 id="step-route-heading" className="calc-step-title">
                  Route & Destination
                </h3>
                <p className="calc-step-subtitle">
                  Choose departure city and scenic destination across Pakistan
                </p>
              </div>
            </div>

            {/* Departure Origin Selector */}
            <div className="calc-field-group">
              <label htmlFor="origin-city-select" className="calc-field-label">
                <i className="fa-solid fa-location-crosshairs text-emerald"></i> Departure Origin
              </label>
              <div className="calc-origin-chips-row">
                {ORIGIN_CITIES.map((city) => (
                  <button
                    key={city.id}
                    type="button"
                    id={`origin-chip-${city.id}`}
                    className={`calc-chip-btn ${origin === city.id ? 'active' : ''}`}
                    onClick={() => {
                      setOrigin(city.id);
                      setCustomDistanceKm(null);
                    }}
                  >
                    <i className={`fa-solid ${city.icon}`}></i>
                    <span>{city.name}</span>
                  </button>
                ))}
              </div>
            </div>

            {/* Destination Cards Carousel / Grid */}
            <div className="calc-field-group" style={{ marginTop: '20px' }}>
              <label className="calc-field-label">
                <i className="fa-solid fa-mountain-sun text-emerald"></i> Destination Valley / Region
              </label>
              <div className="calc-dest-selection-grid">
                {POPULAR_DESTINATIONS.map((dest) => {
                  const isSelected = destination === dest.id;
                  return (
                    <button
                      key={dest.id}
                      type="button"
                      id={`dest-card-${dest.id}`}
                      className={`calc-dest-card ${isSelected ? 'active' : ''}`}
                      onClick={() => {
                        setDestination(dest.id);
                        setCustomDistanceKm(null);
                      }}
                    >
                      <div className="calc-dest-card-media">
                        <Image src={dest.image} alt={dest.name} fill sizes="(max-width: 768px) 50vw, 200px" style={{ objectFit: 'cover' }} />
                        <span className="calc-dest-alt-badge">
                          <i className="fa-solid fa-arrow-trend-up"></i> {dest.altitude}
                        </span>
                      </div>
                      <div className="calc-dest-card-content">
                        <h4 className="calc-dest-name">{dest.name}</h4>
                        <span className="calc-dest-region">{dest.region}</span>
                      </div>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Route Highway & Distance Status Bar */}
            <div className="calc-route-summary-bar">
              <div className="calc-route-meta-item">
                <span className="calc-route-meta-label">Selected Corridor</span>
                <span className="calc-route-meta-value">
                  <i className="fa-solid fa-road text-sky"></i> {routeInfo.highway}
                </span>
              </div>

              <div className="calc-route-meta-row">
                <div className="calc-route-stat">
                  <span className="calc-stat-sub">One-Way Distance</span>
                  <span className="calc-stat-val">{routeInfo.distanceKm} KM</span>
                </div>
                <div className="calc-route-stat">
                  <span className="calc-stat-sub">One-Way Tolls</span>
                  <span className="calc-stat-val">PKR {routeInfo.tollPKR.toLocaleString()}</span>
                </div>
                <div className="calc-trip-type-toggle">
                  <button
                    type="button"
                    className={`calc-toggle-btn ${!isRoundTrip ? 'active' : ''}`}
                    onClick={() => setIsRoundTrip(false)}
                  >
                    One-Way
                  </button>
                  <button
                    type="button"
                    className={`calc-toggle-btn ${isRoundTrip ? 'active' : ''}`}
                    onClick={() => setIsRoundTrip(true)}
                  >
                    Round Trip (2x)
                  </button>
                </div>
              </div>

              {/* Road Condition Tip */}
              <div className="calc-route-alert-box">
                <i className="fa-solid fa-shield-halved text-emerald"></i>
                <span>{currentDestObj.jeepRequiredNotes}</span>
              </div>
            </div>
          </section>

          {/* STEP 2: Vehicle & Fuel Intelligence */}
          <section className="calc-card-panel" aria-labelledby="step-vehicle-heading">
            <div className="calc-step-header">
              <span className="calc-step-number">02</span>
              <div>
                <h3 id="step-vehicle-heading" className="calc-step-title">
                  Vehicle & Fuel Economy
                </h3>
                <p className="calc-step-subtitle">
                  Tailored fuel consumption benchmarks for Pakistan mountain gradients
                </p>
              </div>
            </div>

            {/* Vehicle Card Selector */}
            <div className="calc-vehicle-cards-grid">
              {VEHICLE_OPTIONS.map((veh) => {
                const isSelected = vehicleId === veh.id;
                return (
                  <button
                    key={veh.id}
                    type="button"
                    id={`vehicle-opt-${veh.id}`}
                    className={`calc-vehicle-card ${isSelected ? 'active' : ''}`}
                    onClick={() => setVehicleId(veh.id)}
                  >
                    <div className="calc-veh-header">
                      <div className="calc-veh-icon-wrap">
                        <i className={`fa-solid ${veh.icon}`}></i>
                      </div>
                      <span className="calc-veh-cap">
                        <i className="fa-solid fa-users"></i> {veh.capacity}
                      </span>
                    </div>
                    <div className="calc-veh-title">{veh.name}</div>
                    <div className="calc-veh-sub">{veh.subtext}</div>
                    <div className="calc-veh-stat-badge">
                      <span>Avg:</span>
                      <strong>{veh.avgKmPerLiter} KM / L</strong>
                    </div>
                  </button>
                );
              })}
            </div>

            {/* Fuel Settings Controls */}
            <div className="calc-fine-tune-row">
              <div className="calc-input-block">
                <label className="calc-field-label" htmlFor="fuel-price-input">
                  Fuel Rate (PKR / Litre)
                </label>
                <div className="calc-input-wrapper">
                  <span className="calc-input-prefix">PKR</span>
                  <input
                    id="fuel-price-input"
                    type="number"
                    min="150"
                    max="500"
                    step="1"
                    className="calc-styled-input"
                    value={fuelPricePerLiter}
                    onChange={(e) => setFuelPricePerLiter(Number(e.target.value) || 275)}
                  />
                </div>
                <div className="calc-fuel-type-pills">
                  <button
                    type="button"
                    className={`calc-micro-pill ${fuelType === 'petrol' ? 'active' : ''}`}
                    onClick={() => {
                      setFuelType('petrol');
                      setFuelPricePerLiter(DEFAULT_FUEL_PRICES.petrol);
                    }}
                  >
                    Petrol (PKR {DEFAULT_FUEL_PRICES.petrol})
                  </button>
                  <button
                    type="button"
                    className={`calc-micro-pill ${fuelType === 'diesel' ? 'active' : ''}`}
                    onClick={() => {
                      setFuelType('diesel');
                      setFuelPricePerLiter(DEFAULT_FUEL_PRICES.diesel);
                    }}
                  >
                    Diesel (PKR {DEFAULT_FUEL_PRICES.diesel})
                  </button>
                  <button
                    type="button"
                    className={`calc-micro-pill ${fuelType === 'hobc' ? 'active' : ''}`}
                    onClick={() => {
                      setFuelType('hobc');
                      setFuelPricePerLiter(DEFAULT_FUEL_PRICES.hobc);
                    }}
                  >
                    High Octane (PKR {DEFAULT_FUEL_PRICES.hobc})
                  </button>
                </div>
              </div>

              <div className="calc-input-block">
                <label className="calc-field-label" htmlFor="custom-mileage-input">
                  Mileage Efficiency ({effectiveKmPerLiter} KM/L)
                </label>
                <div className="calc-slider-wrapper">
                  <input
                    id="custom-mileage-input"
                    type="range"
                    min="5"
                    max="45"
                    step="0.5"
                    className="calc-styled-slider"
                    value={effectiveKmPerLiter}
                    onChange={(e) => setCustomEfficiency(Number(e.target.value))}
                  />
                  <div className="calc-slider-labels">
                    <span>5 km/L (Heavy 4x4)</span>
                    <span>15 km/L (Sedan)</span>
                    <span>40 km/L (Bike)</span>
                  </div>
                </div>
              </div>
            </div>
          </section>

          {/* STEP 3: Travelers, Stays & Dining */}
          <section className="calc-card-panel" aria-labelledby="step-stays-heading">
            <div className="calc-step-header">
              <span className="calc-step-number">03</span>
              <div>
                <h3 id="step-stays-heading" className="calc-step-title">
                  Party Size, Nights & Hospitality Tier
                </h3>
                <p className="calc-step-subtitle">
                  Flexible accommodation and dining choices tailored to your travel comfort
                </p>
              </div>
            </div>

            {/* Group & Duration Steppers */}
            <div className="calc-counter-grid">
              <div className="calc-counter-card">
                <div className="calc-counter-info">
                  <span className="calc-counter-title">Travelers</span>
                  <span className="calc-counter-sub">Adults & kids sharing</span>
                </div>
                <div className="calc-stepper-wrap">
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => handleTravelersChange(travelers - 1)}
                    disabled={travelers <= 1}
                    aria-label="Decrease travelers"
                  >
                    <i className="fa-solid fa-minus"></i>
                  </button>
                  <span className="calc-stepper-val">{travelers}</span>
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => handleTravelersChange(travelers + 1)}
                    disabled={travelers >= 20}
                    aria-label="Increase travelers"
                  >
                    <i className="fa-solid fa-plus"></i>
                  </button>
                </div>
              </div>

              <div className="calc-counter-card">
                <div className="calc-counter-info">
                  <span className="calc-counter-title">Duration</span>
                  <span className="calc-counter-sub">{nightsCount} Nights Stay</span>
                </div>
                <div className="calc-stepper-wrap">
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => setDurationDays(Math.max(1, durationDays - 1))}
                    disabled={durationDays <= 1}
                    aria-label="Decrease duration days"
                  >
                    <i className="fa-solid fa-minus"></i>
                  </button>
                  <span className="calc-stepper-val">{durationDays}d</span>
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => setDurationDays(Math.min(21, durationDays + 1))}
                    disabled={durationDays >= 21}
                    aria-label="Increase duration days"
                  >
                    <i className="fa-solid fa-plus"></i>
                  </button>
                </div>
              </div>

              <div className="calc-counter-card">
                <div className="calc-counter-info">
                  <span className="calc-counter-title">Hotel Rooms</span>
                  <span className="calc-counter-sub">Occupancy allocation</span>
                </div>
                <div className="calc-stepper-wrap">
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => setRoomsCount(Math.max(1, roomsCount - 1))}
                    disabled={roomsCount <= 1}
                    aria-label="Decrease hotel rooms"
                  >
                    <i className="fa-solid fa-minus"></i>
                  </button>
                  <span className="calc-stepper-val">{roomsCount}</span>
                  <button
                    type="button"
                    className="calc-step-btn"
                    onClick={() => setRoomsCount(Math.min(10, roomsCount + 1))}
                    disabled={roomsCount >= 10}
                    aria-label="Increase hotel rooms"
                  >
                    <i className="fa-solid fa-plus"></i>
                  </button>
                </div>
              </div>
            </div>

            {/* Stay Tier Selection */}
            <div className="calc-field-group" style={{ marginTop: '24px' }}>
              <label className="calc-field-label">
                <i className="fa-solid fa-hotel text-emerald"></i> Accommodation Standard
              </label>
              <div className="calc-tier-cards-grid">
                {ACCOMMODATION_TIERS.map((tier) => {
                  const isSelected = accommodationTier === tier.id;
                  return (
                    <button
                      key={tier.id}
                      type="button"
                      id={`stay-tier-${tier.id}`}
                      className={`calc-tier-card ${isSelected ? 'active' : ''}`}
                      onClick={() => setAccommodationTier(tier.id)}
                    >
                      <div className="calc-tier-header">
                        <i className={`fa-solid ${tier.icon}`}></i>
                        <span className="calc-tier-tag">{tier.tag}</span>
                      </div>
                      <h4 className="calc-tier-title">{tier.name}</h4>
                      <div className="calc-tier-price">
                        PKR {tier.pricePerRoomNight.toLocaleString()}{' '}
                        <span className="calc-price-unit">/ room night</span>
                      </div>
                      <p className="calc-tier-desc">{tier.description}</p>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Dining Tier Selection */}
            <div className="calc-field-group" style={{ marginTop: '24px' }}>
              <label className="calc-field-label">
                <i className="fa-solid fa-utensils text-emerald"></i> Food & Dining Style
              </label>
              <div className="calc-dining-cards-grid">
                {DINING_TIERS.map((dining) => {
                  const isSelected = diningTier === dining.id;
                  return (
                    <button
                      key={dining.id}
                      type="button"
                      id={`dining-tier-${dining.id}`}
                      className={`calc-dining-card ${isSelected ? 'active' : ''}`}
                      onClick={() => setDiningTier(dining.id)}
                    >
                      <div className="calc-dining-top">
                        <i className={`fa-solid ${dining.icon}`}></i>
                        <strong>PKR {dining.costPerPersonDay.toLocaleString()}</strong>
                      </div>
                      <h4 className="calc-dining-name">{dining.name}</h4>
                      <p className="calc-dining-desc">{dining.details}</p>
                    </button>
                  );
                })}
              </div>
            </div>
          </section>

          {/* STEP 4: Mountain Excursions & Contingency */}
          <section className="calc-card-panel" aria-labelledby="step-addons-heading">
            <div className="calc-step-header">
              <span className="calc-step-number">04</span>
              <div>
                <h3 id="step-addons-heading" className="calc-step-title">
                  Mountain Excursions & Emergency Reserve
                </h3>
                <p className="calc-step-subtitle">
                  Local 4x4 permits, lake boating, and weather safety reserves
                </p>
              </div>
            </div>

            {/* Addon Checkboxes */}
            <div className="calc-addons-grid">
              {POPULAR_ADDONS.map((addon) => {
                const isChecked = selectedAddons.includes(addon.id);
                return (
                  <div
                    key={addon.id}
                    className={`calc-addon-box ${isChecked ? 'active' : ''}`}
                    onClick={() => toggleAddon(addon.id)}
                    role="checkbox"
                    aria-checked={isChecked}
                    tabIndex={0}
                    onKeyDown={(e) => {
                      if (e.key === ' ' || e.key === 'Enter') {
                        e.preventDefault();
                        toggleAddon(addon.id);
                      }
                    }}
                  >
                    <div className="calc-addon-check">
                      <i className={`fa-solid ${isChecked ? 'fa-square-check text-emerald' : 'fa-square'}`}></i>
                    </div>
                    <div className="calc-addon-body">
                      <div className="calc-addon-head">
                        <span className="calc-addon-name">{addon.name}</span>
                        <span className="calc-addon-price">
                          +PKR {addon.costPKR.toLocaleString()} <small>({addon.unit})</small>
                        </span>
                      </div>
                      <p className="calc-addon-desc">{addon.description}</p>
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Contingency Buffer Slider */}
            <div className="calc-field-group" style={{ marginTop: '24px' }}>
              <div className="calc-slider-header">
                <label htmlFor="contingency-slider" className="calc-field-label">
                  <i className="fa-solid fa-shield-heart text-amber"></i> Emergency & Mountain Reserve: {contingencyPercent}%
                </label>
                <span className="calc-reserve-badge">
                  +PKR {contingencyCostPKR.toLocaleString()} Reserve
                </span>
              </div>
              <p className="calc-step-subtitle" style={{ marginBottom: '10px' }}>
                Recommended for remote mountain roads where unexpected tire punctures, mountain landslide detours, or extra fuel reserves are required.
              </p>
              <div className="calc-buffer-buttons">
                {[0, 5, 10, 15, 20].map((pct) => (
                  <button
                    key={pct}
                    type="button"
                    className={`calc-buffer-btn ${contingencyPercent === pct ? 'active' : ''}`}
                    onClick={() => setContingencyPercent(pct)}
                  >
                    {pct === 0 ? 'No Buffer' : `${pct}% Recommended`}
                  </button>
                ))}
              </div>
            </div>
          </section>
        </div>

        {/* Right Column: Live Sticky Summary Blueprint */}
        <aside className="calc-summary-column" aria-label="Live Travel Budget Blueprint">
          <div className="calc-sticky-card">
            {/* Header Badge */}
            <div className="calc-blueprint-header">
              <div className="calc-blueprint-badge">
                <span className="calc-pulse-dot"></span>
                <span>Live Cost Estimate</span>
              </div>
              <button
                type="button"
                className="calc-reset-btn"
                onClick={resetDefaults}
                title="Reset all fields to defaults"
              >
                <i className="fa-solid fa-arrow-rotate-left"></i> Reset
              </button>
            </div>

            {/* Grand Total Hero Display */}
            <div className="calc-total-box">
              <span className="calc-total-label">Estimated Total Trip Cost</span>
              <div className="calc-total-figure">
                <span className="calc-currency">PKR</span>
                <span className="calc-amount">{grandTotalPKR.toLocaleString()}</span>
              </div>

              {/* Per Person Highlight Pill */}
              <div className="calc-per-person-pill">
                <i className="fa-solid fa-user-group"></i>
                <span>
                  <strong>PKR {costPerPersonPKR.toLocaleString()}</strong> per person ({travelers} travelers)
                </span>
              </div>
            </div>

            {/* Visual Segmented Progress Bar */}
            <div className="calc-progress-section">
              <div className="calc-segmented-bar" aria-hidden="true">
                <div
                  className="calc-bar-segment segment-fuel"
                  style={{ width: `${breakdownPercentages.fuel}%` }}
                  title={`Fuel: ${breakdownPercentages.fuel}%`}
                ></div>
                <div
                  className="calc-bar-segment segment-tolls"
                  style={{ width: `${breakdownPercentages.tolls}%` }}
                  title={`Tolls: ${breakdownPercentages.tolls}%`}
                ></div>
                <div
                  className="calc-bar-segment segment-stays"
                  style={{ width: `${breakdownPercentages.stays}%` }}
                  title={`Stays: ${breakdownPercentages.stays}%`}
                ></div>
                <div
                  className="calc-bar-segment segment-food"
                  style={{ width: `${breakdownPercentages.food}%` }}
                  title={`Food: ${breakdownPercentages.food}%`}
                ></div>
                <div
                  className="calc-bar-segment segment-addons"
                  style={{ width: `${breakdownPercentages.addons}%` }}
                  title={`Excursions & Reserve: ${breakdownPercentages.addons}%`}
                ></div>
              </div>

              {/* Legend */}
              <div className="calc-legend-grid">
                <div className="calc-legend-item">
                  <span className="calc-legend-dot segment-fuel"></span>
                  <span>Fuel ({breakdownPercentages.fuel}%)</span>
                </div>
                <div className="calc-legend-item">
                  <span className="calc-legend-dot segment-tolls"></span>
                  <span>Tolls ({breakdownPercentages.tolls}%)</span>
                </div>
                <div className="calc-legend-item">
                  <span className="calc-legend-dot segment-stays"></span>
                  <span>Stays ({breakdownPercentages.stays}%)</span>
                </div>
                <div className="calc-legend-item">
                  <span className="calc-legend-dot segment-food"></span>
                  <span>Food ({breakdownPercentages.food}%)</span>
                </div>
              </div>
            </div>

            {/* Itemized Line Items */}
            <div className="calc-itemized-list">
              <div className="calc-item-row">
                <div className="calc-item-meta">
                  <div className="calc-item-icon-box fuel-icon">
                    <i className="fa-solid fa-gas-pump"></i>
                  </div>
                  <div>
                    <span className="calc-item-title">Fuel Expenses</span>
                    <span className="calc-item-sub">
                      {fuelLitersNeeded}L @ {effectiveKmPerLiter} km/L ({effectiveDistanceKm} KM)
                    </span>
                  </div>
                </div>
                <div className="calc-item-val">PKR {totalFuelCostPKR.toLocaleString()}</div>
              </div>

              <div className="calc-item-row">
                <div className="calc-item-meta">
                  <div className="calc-item-icon-box toll-icon">
                    <i className="fa-solid fa-road-barrier"></i>
                  </div>
                  <div>
                    <span className="calc-item-title">Motorway & Highway Tolls</span>
                    <span className="calc-item-sub">{isRoundTrip ? 'Round-trip tolls' : 'One-way toll gates'}</span>
                  </div>
                </div>
                <div className="calc-item-val">PKR {effectiveTollPKR.toLocaleString()}</div>
              </div>

              <div className="calc-item-row">
                <div className="calc-item-meta">
                  <div className="calc-item-icon-box stay-icon">
                    <i className="fa-solid fa-bed"></i>
                  </div>
                  <div>
                    <span className="calc-item-title">Hotels & Stays</span>
                    <span className="calc-item-sub">
                      {nightsCount} Nights × {roomsCount} {roomsCount === 1 ? 'Room' : 'Rooms'} ({selectedAccommObj.name})
                    </span>
                  </div>
                </div>
                <div className="calc-item-val">PKR {totalStayCostPKR.toLocaleString()}</div>
              </div>

              <div className="calc-item-row">
                <div className="calc-item-meta">
                  <div className="calc-item-icon-box food-icon">
                    <i className="fa-solid fa-utensils"></i>
                  </div>
                  <div>
                    <span className="calc-item-title">Food & Refreshments</span>
                    <span className="calc-item-sub">
                      {durationDays} Days × {travelers} Travelers ({selectedDiningObj.name})
                    </span>
                  </div>
                </div>
                <div className="calc-item-val">PKR {totalFoodCostPKR.toLocaleString()}</div>
              </div>

              {totalAddonsCostPKR > 0 && (
                <div className="calc-item-row">
                  <div className="calc-item-meta">
                    <div className="calc-item-icon-box addon-icon">
                      <i className="fa-solid fa-mountain-sun"></i>
                    </div>
                    <div>
                      <span className="calc-item-title">Mountain Excursions</span>
                      <span className="calc-item-sub">{selectedAddons.length} Activities selected</span>
                    </div>
                  </div>
                  <div className="calc-item-val">PKR {totalAddonsCostPKR.toLocaleString()}</div>
                </div>
              )}

              {contingencyCostPKR > 0 && (
                <div className="calc-item-row">
                  <div className="calc-item-meta">
                    <div className="calc-item-icon-box reserve-icon">
                      <i className="fa-solid fa-shield-heart"></i>
                    </div>
                    <div>
                      <span className="calc-item-title">Contingency Reserve</span>
                      <span className="calc-item-sub">{contingencyPercent}% Safety buffer</span>
                    </div>
                  </div>
                  <div className="calc-item-val">PKR {contingencyCostPKR.toLocaleString()}</div>
                </div>
              )}
            </div>

            {/* Quick Pakistan Travel Advisory Note */}
            <div className="calc-advisory-box">
              <div className="calc-advisory-title">
                <i className="fa-solid fa-lightbulb text-amber"></i> Quick Route Tip
              </div>
              <p className="calc-advisory-text">
                For <strong>{currentDestObj.name}</strong>, always top up fuel at major towns (e.g. Abbottabad, Besham, or Balakot)
                before entering high mountain passes where petrol pumps can run dry during peak travel weekends.
              </p>
            </div>

            {/* Action CTAs */}
            <div className="calc-cta-stack">
              <button
                type="button"
                id="btn-copy-budget-plan"
                className="btn-primary calc-main-btn"
                onClick={copyPlanToClipboard}
              >
                <i className="fa-solid fa-copy"></i> Copy Budget Breakdown
              </button>

              <div className="calc-sub-btn-row">
                <button
                  type="button"
                  id="btn-save-budget-plan"
                  className="calc-outline-btn"
                  onClick={saveBudget}
                >
                  <i className="fa-solid fa-bookmark"></i> Save Plan {savedBudgetsCount > 0 ? `(${savedBudgetsCount})` : ''}
                </button>
                <Link
                  href={`/ai-planner?destination=${destination}`}
                  className="calc-outline-btn"
                >
                  <i className="fa-solid fa-wand-magic-sparkles text-emerald"></i> AI Itinerary
                </Link>
              </div>
            </div>
          </div>
        </aside>
      </div>
    </div>
  );
}
