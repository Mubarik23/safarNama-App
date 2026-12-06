-- ============================================================================
-- SafarNama PK - Phase 3: Initial Seed Catalogue (Destinations, Tours, Stays,
-- 4x4 Vehicles & Live Road Statuses)
-- ============================================================================

insert into public.destinations (id, name, slug, region, tagline, badge, category, lat, lng, altitude, best_season, temperature, road_status, cover_image, highlights, average_tour_price, rating, featured)
values
  ('hunza', 'Hunza Valley', 'hunza', 'Gilgit-Baltistan', 'Terraced apricot orchards beneath Rakaposhi and the Passu Cones', 'Most Popular', 'Mountains & Valleys', 36.3167, 74.6500, '2,438 m', 'April – November', '14°C / 4°C', 'Open (KKH clear)', 'https://images.unsplash.com/photo-1589182373726-e4f658ab50f0?auto=format&fit=crop&w=1200&q=80', array['Altit & Baltit Forts', 'Passu Cones', 'Attabad Lake', 'Khunjerab Pass'], 68500, 4.94, true),
  ('skardu', 'Skardu & Baltistan', 'skardu', 'Gilgit-Baltistan', 'Gateway to 8,000m giants, Katpana Cold Desert and Deosai Plains', 'Adventure Capital', 'Mountains & Valleys', 35.2971, 75.6333, '2,228 m', 'May – October', '16°C / 2°C', 'Open (S-1 Skardu Expressway)', 'https://images.unsplash.com/photo-1627894483216-2138af692e32?auto=format&fit=crop&w=1200&q=80', array['Shangrila Lower Kachura', 'Deosai National Park', 'Shigar Fort', 'Katpana Cold Desert'], 88000, 4.95, true),
  ('swat', 'Swat & Kalam', 'swat', 'Khyber Pakhtunkhwa', 'Cedar forests, Malam Jabba ski slopes and alpine Mahodand Lake', 'Family Pick', 'Mountains & Valleys', 35.2227, 72.4258, '2,000 m', 'All Year Round', '18°C / 8°C', 'Open (M-16 Swat Motorway)', 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=1200&q=80', array['Mahodand Lake', 'Ushu Forest', 'Malam Jabba Chairlift', 'White Palace'], 44000, 4.86, true),
  ('kumrat', 'Kumrat Valley', 'kumrat', 'Khyber Pakhtunkhwa', 'Untamed deodar wilderness along the Panjkora River in Upper Dir', 'Wilderness', 'Trekking & Adventure', 35.5386, 72.2217, '2,400 m', 'May – September', '15°C / 5°C', '4x4 required beyond Thal', 'https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=1200&q=80', array['Panjkora River', 'Katora Lake Trek', 'Kumrat Waterfall', 'Kala Chashma'], 46000, 4.78, true),
  ('gwadar', 'Gwadar & Makran', 'gwadar', 'Balochistan', 'Sea cliffs, Hingol rock formations and turquoise Arabian Sea coves', 'Coastal Route', 'Coastal & Beaches', 25.1264, 62.3225, 'Sea Level', 'October – March', '26°C / 18°C', 'Open (N-10 Makran Coastal Hwy)', 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80', array['Princess of Hope', 'Kund Malir Beach', 'Hammerhead Rock', 'Astola Island'], 48000, 4.76, true),
  ('kashmir', 'Neelum & Kashmir', 'kashmir', 'Azad Jammu & Kashmir', 'Emerald river gorges, wooden hamlets in Arang Kel and Ratti Gali', 'Alpine Lakes', 'Mountains & Valleys', 34.5855, 73.9070, '1,615 m – 3,200 m', 'April – October', '17°C / 7°C', 'Open to Sharda; 4x4 for Ratti Gali', 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=1200&q=80', array['Arang Kel', 'Ratti Gali Lake', 'Sharda Ruins', 'Taobat'], 39000, 4.84, true)
on conflict (id) do update set
  name = excluded.name,
  tagline = excluded.tagline,
  road_status = excluded.road_status,
  average_tour_price = excluded.average_tour_price;

insert into public.road_status (id, road_name, section, status, status_label, weather, temperature, suitable_vehicles, note, lat, lng)
values
  ('road-kkh-main', 'N-35 Karakoram Highway (KKH)', 'Islamabad – Besham – Chilas – Gilgit – Hunza – Khunjerab', 'open', 'OPEN', 'Clear / Sunny', '16°C', 'All vehicles (Sedans, Hiace, Coasters)', 'Road surface clear across Hazara Motorway and Gilgit–Hunza corridor.', 35.9208, 74.3080),
  ('road-babusar-pass', 'N-15 Babusar Pass (4,173m)', 'Naran – Lulusar Lake – Babusar Top – Chilas', 'restricted', 'DAYLIGHT ONLY (6 AM – 6 PM)', 'Crisp / Windy', '6°C', 'Sedans, SUVs & Hiace (avoid night transit)', 'Open during daylight window; NHMP patrol active at summit.', 35.1481, 74.0483),
  ('road-jaglot-skardu', 'S-1 Jaglot–Skardu Expressway', 'Jaglot KKH Junction – Indus Gorge – Skardu', 'open', 'OPEN', 'Partly Cloudy', '14°C', 'All vehicles & Luxury Coasters', 'Widened two-lane carpeted expressway; ~3.5 hours from Jaglot.', 35.5684, 75.0125),
  ('road-raikot-tato', 'Raikot–Tato Cliff Track (Fairy Meadows)', 'Raikot Bridge – Tato Village', 'restricted', '4x4 LOCAL JEEP ONLY', 'Cool / Breezy', '8°C', 'Authorized local 4x4 mountain jeeps only', 'Private cars park safely at Raikot Bridge; transfer to union 4x4 jeep.', 35.3853, 74.5806),
  ('road-deosai-plains', 'Deosai High-Altitude Crossing', 'Skardu Sadpara – Sheosar Lake – Astore', 'closed', 'SEASONAL SNOW CLOSURE', 'Sub-zero / Snow', '-4°C', 'Closed for winter snowpack', 'High-altitude plateau closed after November snowfall; reopens early June.', 35.0167, 75.4000),
  ('road-makran-coastal', 'N-10 Makran Coastal Highway', 'Karachi Zero Point – Kund Malir – Ormara – Gwadar', 'open', 'OPEN', 'Sunny Sea Breeze', '27°C', 'All sedans, SUVs, coasters & tour bikes', 'Smooth asphalt throughout Hingol National Park. Refuel at Zero Point / Ormara.', 25.3850, 65.4710)
on conflict (id) do update set
  status = excluded.status,
  status_label = excluded.status_label,
  note = excluded.note,
  updated_at = now();
