SET client_min_messages TO WARNING;
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS SL_TD_Zones (
    place_id     SERIAL PRIMARY KEY,
    name         VARCHAR(200) NOT NULL,
    description  TEXT,
    longitude    NUMERIC(12, 8) NOT NULL,
    latitude     NUMERIC(12, 8) NOT NULL,
    altitude     NUMERIC(10, 4) DEFAULT 0,
    category     VARCHAR(100),   
    geom         GEOMETRY(Point, 4326)
);

CREATE INDEX IF NOT EXISTS idx_my_places_geom ON SL_TD_Zones USING GIST(geom);

-- Allow script to be re-run: replace existing data instead of duplicating
TRUNCATE TABLE SL_TD_Zones RESTART IDENTITY;

INSERT INTO SL_TD_Zones (name, description, longitude, latitude, altitude, category, geom) VALUES
('Negombo', 'Coastal city, gateway to airport, beach hotels, lagoon', 79.85125620, 7.20552080, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.85125620, 7.20552080), 4326)),
('Colombo', 'Commercial capital, business tourism, conferences, shopping', 79.86124300, 6.92707860, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.86124300, 6.92707860), 4326)),
('Mount Lavinia', 'Suburban beach, historic hotel, dining, nightlife', 79.86124300, 6.92707860, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.86124300, 6.92707860), 4326)),
('Wadduwa', 'Coastal town, beach resorts, citrus cultivation', 79.95284509, 6.63628230, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.95284509, 6.63628230), 4326)),
('Kalutara', 'Coastal town, Buddhist temple, river estuary, resorts', 79.96074000, 6.58539480, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.96074000, 6.58539480), 4326)),
('Beruwala', 'Beach resort area, historic mosque, water sports', 79.98414370, 6.47592350, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(79.98414370, 6.47592350), 4326)),
('Bentota', 'Famous beach, Bentota River, luxury resorts, water sports', 80.00245500, 6.41876041, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.00245500, 6.41876041), 4326)),
('Dedduwa', 'Lake resort area, wetlands, eco-tourism, water activities', 80.02833653, 6.40359531, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.02833653, 6.40359531), 4326)),
('Madu Ganga', 'River estuary, mangrove islands, boat safaris, biodiversity', 80.09164363, 6.31410317, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.09164363, 6.31410317), 4326)),
('Balapitiya', 'Coastal town, Madu River estuary, boat tours, resorts', 80.04030470, 6.27835460, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.04030470, 6.27835460), 4326)),
('Ahungalla', 'Coastal stretch, famous beach hotels, luxury resorts', 80.04091780, 6.31327760, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.04091780, 6.31327760), 4326)),
('Hikkaduwa', 'Coral reefs, surfing, beach parties, national park', 80.10903749, 6.13961640, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.10903749, 6.13961640), 4326)),
('Galle', 'UNESCO World Heritage Fort, colonial architecture, heritage tourism', 80.21679120, 6.03289480, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.21679120, 6.03289480), 4326)),
('Unawatuna', 'Popular crescent beach, snorkeling, coral reefs, nightlife', 80.24807230, 6.01782616, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.24807230, 6.01782616), 4326)),
('Koggala', 'Lake, beach, stilt fishermen, turtle hatchery, historic villas', 80.33148991, 6.00143021, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.33148991, 6.00143021), 4326)),
('Weligama', 'Stilt fishing, surfing bay, beach resorts', 80.42935451, 5.97371090, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.42935451, 5.97371090), 4326)),
('Mirissa', 'Whale watching, beautiful beach, nightlife, dining', 80.47158660, 5.94826200, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.47158660, 5.94826200), 4326)),
('Matara', 'Fort, colonial buildings, Nilwala River, beaches', 80.54669987, 5.94962812, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.54669987, 5.94962812), 4326)),
('Tangalle', 'Wide bays, quieter beaches, rocky coastline, lagoons', 80.79465800, 6.02854880, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(80.79465800, 6.02854880), 4326)),
('Hambantota', 'Port, wildlife parks (Yala, Bundala), salt pans', 81.12477300, 6.12594140, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.12477300, 6.12594140), 4326)),
('Tissamaharama', 'Gateway to Yala National Park, ancient stupas, Tissa Wewa', 81.28603150, 6.27756600, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.28603150, 6.27756600), 4326)),
('Arugam Bay', 'World-class surfing point, relaxed vibe, lagoons', 81.82516870, 6.83797710, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.82516870, 6.83797710), 4326)),
('Pasikudah', 'Shallow, calm bay with reef, luxury resorts, water sports', 81.56512700, 7.92282300, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.56512700, 7.92282300), 4326)),
('Trincomalee', 'Natural deep-water harbor, Fort Frederick, Koneswaram Temple, beaches', 81.21521211, 8.58736381, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.21521211, 8.58736381), 4326)),
('Nilaveli', 'Pristine white-sand beach, Pigeon Island National Park, diving, snorkeling', 81.18661000, 8.69236209, 0, 'Sri Lanka', ST_SetSRID(ST_MakePoint(81.18661000, 8.69236209), 4326));

