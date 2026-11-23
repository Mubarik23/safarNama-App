import TravelBudgetCalculator from '../../components/TravelBudgetCalculator';

export const metadata = {
  title: 'Smart Travel Budget & Fuel Calculator | SafarNama',
  description:
    'Plan your Pakistan road trip expenses with precision: calculate real fuel consumption, motorway M-Tag tolls, hotel stays, and mountain 4x4 jeep excursions for Hunza, Skardu, Swat, Naran & Gwadar.',
  keywords:
    'Pakistan travel cost calculator, Hunza trip cost, Skardu road trip budget, Pakistan fuel calculator, motorway toll calculator, Babusar Pass travel cost, SafarNama budget',
  openGraph: {
    title: 'Smart Travel Budget & Fuel Calculator | SafarNama',
    description:
      'Real fuel estimation, motorway tolls, stays and dining budgets tailored for Pakistan highway corridors.',
    url: 'https://safarnama.pk/budget-calculator',
    siteName: 'SafarNama PK',
    locale: 'en_PK',
    type: 'website',
  },
};

export default function BudgetCalculatorPage() {
  return (
    <div className="budget-page-container">
      {/* Hero Intro Header */}
      <div className="budget-hero-section">
        <div className="container-inner">
          <div className="budget-hero-content">
            <div className="budget-pill-badge">
              <i className="fa-solid fa-calculator text-emerald"></i>
              <span>Pakistan Road Trip Intelligence</span>
            </div>

            <h1 className="budget-main-title">
              Smart Travel Budget & <span className="text-gradient-emerald">Fuel Calculator</span>
            </h1>

            <p className="budget-lead-description">
              Estimate your domestic trip budget across Pakistan with pinpoint accuracy.
              Real highway distances, verified motorway tolls, actual vehicle fuel efficiencies,
              and localized mountain accommodation benchmarks for Gilgit-Baltistan, KPK, Kashmir, and Balochistan.
            </p>

            <div className="budget-stats-strip">
              <div className="budget-stat-item">
                <i className="fa-solid fa-route"></i>
                <div>
                  <strong>7 Major Origins</strong>
                  <span>Islamabad, Lahore, Karachi & more</span>
                </div>
              </div>
              <div className="budget-stat-divider"></div>
              <div className="budget-stat-item">
                <i className="fa-solid fa-gas-pump"></i>
                <div>
                  <strong>6 Vehicle Profiles</strong>
                  <span>Bikes, Sedans, SUVs & 4x4s</span>
                </div>
              </div>
              <div className="budget-stat-divider"></div>
              <div className="budget-stat-item">
                <i className="fa-solid fa-road-barrier"></i>
                <div>
                  <strong>Real Motorway Tolls</strong>
                  <span>M-2, M-15, M-16, KKH tolls</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Main Interactive Tool Section */}
      <section className="budget-calc-section" aria-label="Interactive Travel Calculator">
        <div className="container-inner">
          <TravelBudgetCalculator />
        </div>
      </section>

      {/* Educational & Practical FAQs / Travel Advice */}
      <section className="budget-guide-section">
        <div className="container-inner">
          <div className="guide-header-block">
            <h2 className="guide-title">
              How Travel Cost Estimation Works in Pakistan
            </h2>
            <p className="guide-subtitle">
              Expert tips gathered from thousands of journeys along the Karakoram Highway and National Highways
            </p>
          </div>

          <div className="guide-cards-grid">
            <article className="guide-tip-card">
              <div className="guide-tip-icon">
                <i className="fa-solid fa-gas-pump"></i>
              </div>
              <h3>Mountain Altitude & Fuel Mileage</h3>
              <p>
                Vehicles travelling on steep high-altitude passes like Babusar (4,173m) or Lowari Tunnel consume
                approximately 15% to 25% more fuel than on flat motorways due to thinner air and lower gears.
                Our calculator accounts for these real-world mountain factors.
              </p>
            </article>

            <article className="guide-tip-card">
              <div className="guide-tip-icon">
                <i className="fa-solid fa-tag"></i>
              </div>
              <h3>M-Tag Cashless Toll Clearance</h3>
              <p>
                All motorways including M-2 (Lahore-Islamabad), M-1 (Islamabad-Peshawar), and M-15 (Hazara Motorway)
                require an active One Network M-Tag. Ensure your M-Tag has sufficient recharge balance before departing
                to avoid entry delays.
              </p>
            </article>

            <article className="guide-tip-card">
              <div className="guide-tip-icon">
                <i className="fa-solid fa-shield-halved"></i>
              </div>
              <h3>Remote 4x4 Jeep Regulations</h3>
              <p>
                Certain scenic attractions such as Lake Saif-ul-Malook (Naran), Deosai Plains (Skardu), and
                Fairy Meadows (Raikot) are strictly restricted by local driver associations to local high-axle 4WD jeeps
                to protect passenger safety on steep cliff tracks.
              </p>
            </article>
          </div>
        </div>
      </section>
    </div>
  );
}
