-- Nine Health Database Schema
-- SQLite Database

-- Members table
CREATE TABLE IF NOT EXISTS members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT NOT NULL,
    national_id TEXT,
    membership_type TEXT DEFAULT 'individual', -- individual, family, corporate
    status TEXT DEFAULT 'pending', -- pending, active, expired, cancelled
    payment_status TEXT DEFAULT 'unpaid', -- unpaid, paid, refunded
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    activated_at DATETIME,
    expires_at DATETIME
);

-- Family members (linked to primary member)
CREATE TABLE IF NOT EXISTS family_members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    primary_member_id INTEGER NOT NULL,
    full_name TEXT NOT NULL,
    relationship TEXT NOT NULL, -- spouse, child, parent
    age INTEGER,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (primary_member_id) REFERENCES members(id)
);

-- Corporate inquiries
CREATE TABLE IF NOT EXISTS corporate_inquiries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    company_name TEXT NOT NULL,
    contact_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    employee_count TEXT,
    message TEXT,
    status TEXT DEFAULT 'new', -- new, contacted, demo_scheduled, closed
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Appointments
CREATE TABLE IF NOT EXISTS appointments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    clinic_id INTEGER NOT NULL,
    appointment_date DATETIME NOT NULL,
    treatment_type TEXT,
    status TEXT DEFAULT 'scheduled', -- scheduled, completed, cancelled, no_show
    notes TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(id),
    FOREIGN KEY (clinic_id) REFERENCES clinics(id)
);

-- Clinics
CREATE TABLE IF NOT EXISTS clinics (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name_ar TEXT NOT NULL,
    name_en TEXT NOT NULL,
    neighborhood_ar TEXT NOT NULL,
    neighborhood_en TEXT NOT NULL,
    address TEXT,
    phone TEXT,
    website TEXT,
    latitude REAL,
    longitude REAL,
    status TEXT DEFAULT 'active', -- active, coming_soon, inactive
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Treatments catalog
CREATE TABLE IF NOT EXISTS treatments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name_ar TEXT NOT NULL,
    name_en TEXT NOT NULL,
    category TEXT NOT NULL, -- aligners, implants, whitening, fillings, kids
    market_price REAL NOT NULL,
    nine_price REAL NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    is_active BOOLEAN DEFAULT 1
);

-- Payments
CREATE TABLE IF NOT EXISTS payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    amount REAL NOT NULL,
    currency TEXT DEFAULT 'SAR',
    payment_method TEXT, -- card, bank_transfer, apple_pay
    transaction_id TEXT,
    status TEXT DEFAULT 'pending', -- pending, completed, failed, refunded
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(id)
);

-- Newsletter subscribers
CREATE TABLE IF NOT EXISTS subscribers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    source TEXT DEFAULT 'website', -- website, app, corporate
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
