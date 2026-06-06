# Nine Health — Premium Saudi Dental Membership

A modern, bilingual (Arabic/English) dental membership platform built for the Saudi market. Nine Health connects members with partner clinics (Alba Dental) at significantly reduced treatment costs through an annual membership model.

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | HTML5, Tailwind CSS (CDN), Vanilla JavaScript |
| Backend | Python 3.11+, Flask, Flask-CORS |
| Database | SQLite |
| Fonts | IBM Plex Sans Arabic (Google Fonts) |
| Deployment | Railway, Render, or any VPS |

---

## Quick Start

### Prerequisites

- Python 3.11 or higher
- pip (Python package manager)
- SQLite3

### Run Locally

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/ninehealth-website.git
cd ninehealth-website

# 2. Install dependencies
cd backend
pip install -r requirements.txt

# 3. Create the database and seed data
chmod +x setup.sh
./setup.sh
```

The setup script will:
1. Install Flask and Flask-CORS
2. Create the SQLite database from `schema.sql`
3. Seed initial clinic and treatment data
4. Start the Flask server on port 5000

Visit **http://localhost:5000** to view the website.

### Manual Setup (Alternative)

```bash
cd backend
pip install -r requirements.txt
sqlite3 ninehealth.db < schema.sql
python app.py
```

Then seed the database manually or via the API.

---

## File Structure

```
ninehealth-website/
├── README.md              # This file — project documentation
├── index.html             # Main website (single-page app with multi-page navigation)
├── .gitignore             # Git ignore rules
├── backend/
│   ├── app.py             # Flask API application (also serves index.html)
│   ├── schema.sql         # SQLite database schema
│   ├── setup.sh           # Automated setup and run script
│   └── requirements.txt   # Python dependencies
└── deploy/
    ├── Procfile           # Process file for Railway/Render
    ├── railway.json       # Railway deployment config
    └── render.yaml        # Render deployment config
```

---

## API Documentation

### Base URL

- **Local:** `http://localhost:5000`
- **Production:** Your deployed domain

### Public Endpoints

#### `POST /api/register`

Register a new member for Nine Health membership.

**Request Body:**
```json
{
    "full_name": "أحمد محمد",
    "email": "ahmed@example.com",
    "phone": "0551234567",
    "national_id": "1234567890",
    "membership_type": "individual"
}
```

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| full_name | string | Yes | Full name in Arabic or English |
| email | string | Yes | Must be unique |
| phone | string | Yes | Saudi phone number |
| national_id | string | No | National ID or Iqama number |
| membership_type | string | No | `individual`, `family`, or `corporate` |

**Success (201):**
```json
{
    "success": true,
    "member_id": 1,
    "message_ar": "تم التسجيل بنجاح! سنتواصل معك قريباً.",
    "message_en": "Registration successful! We will contact you soon."
}
```

**Error (409 — duplicate email):**
```json
{
    "success": false,
    "error_ar": "البريد الإلكتروني مسجل مسبقاً",
    "error_en": "Email already registered"
}
```

---

#### `POST /api/corporate-inquiry`

Submit a corporate plan inquiry.

**Request Body:**
```json
{
    "company_name": "شركة المستقبل",
    "contact_name": "سارة أحمد",
    "email": "sara@company.com",
    "phone": "0509876543",
    "employee_count": "51-200",
    "message": "نريد خطة لموظفينا"
}
```

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| company_name | string | Yes | Company name |
| contact_name | string | Yes | Contact person name |
| email | string | Yes | Business email |
| phone | string | Yes | Contact phone |
| employee_count | string | No | `1-50`, `51-200`, `201-500`, `500+` |
| message | string | No | Additional details |

**Success (201):**
```json
{
    "success": true,
    "inquiry_id": 1,
    "message_ar": "تم إرسال طلبك بنجاح! فريقنا سيتواصل معك خلال ٢٤ ساعة.",
    "message_en": "Your inquiry has been submitted! Our team will contact you within 24 hours."
}
```

---

#### `POST /api/subscribe-newsletter`

Subscribe an email to the newsletter.

**Request Body:**
```json
{
    "email": "user@example.com",
    "source": "website"
}
```

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| email | string | Yes | Must be unique |
| source | string | No | Default: `website` |

**Success (201):**
```json
{
    "success": true,
    "message_ar": "تم الاشتراك بنجاح!",
    "message_en": "Successfully subscribed!"
}
```

---

#### `GET /api/health`

Health check endpoint.

**Response (200):**
```json
{
    "status": "healthy",
    "service": "Nine Health API",
    "timestamp": "2026-06-06T12:00:00.000000"
}
```

---

### Admin Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/members` | List all registered members |
| GET | `/api/corporate-inquiries` | List all corporate inquiries |
| GET | `/api/subscribers` | List all newsletter subscribers |

> **Note:** Admin endpoints have no authentication. Add middleware before production use.

---

## Deployment Guide

### Option 1: Railway

1. Push this repo to GitHub
2. Go to [railway.app](https://railway.app) and create a new project
3. Connect your GitHub repository
4. Railway will auto-detect the Python app
5. Set the start command: `cd backend && pip install -r requirements.txt && python app.py`
6. Deploy

### Option 2: Render

1. Push this repo to GitHub
2. Go to [render.com](https://render.com) and create a new Web Service
3. Connect your GitHub repository
4. Set:
   - **Build Command:** `pip install -r backend/requirements.txt`
   - **Start Command:** `cd backend && python app.py`
5. Deploy

### Option 3: Any VPS (Ubuntu)

```bash
# SSH into your server
ssh user@your-server

# Clone and setup
git clone https://github.com/YOUR_USERNAME/ninehealth-website.git
cd ninehealth-website/backend
pip3 install -r requirements.txt
sqlite3 ninehealth.db < schema.sql

# Seed data (run the INSERT statements from setup.sh)
# Then start with a process manager:
pip3 install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```

For production, use Nginx as a reverse proxy in front of Gunicorn.

---

## How to Edit Content

### Website Text and Sections

The entire frontend is in `index.html`. Key sections to modify:

| Section | What to Edit | Location |
|---------|-------------|----------|
| Hero | Main headline, CTA text | Search for `hero-gradient` |
| Treatments | Prices, treatment names | Search for `treatment-tab` |
| Clinics | Clinic names, addresses | Search for `clinic` section |
| Testimonials | Customer quotes | Search for `testimonial-card` |
| FAQ | Questions and answers | Search for `faq-item` |
| Footer | Contact info, links | Search for `<footer` |

### Pricing

Treatment prices are displayed in the HTML and also stored in the database. To update:

1. **Frontend:** Edit the price values in `index.html` (search for `SAR` or `ر.س`)
2. **Database:** Update the `treatments` table via SQL or the admin API

### Adding New Clinics

Insert into the `clinics` table:
```sql
INSERT INTO clinics (name_ar, name_en, neighborhood_ar, neighborhood_en, address, phone, status)
VALUES ('اسم العيادة', 'Clinic Name', 'الحي', 'Neighborhood', 'العنوان', '05XXXXXXXX', 'active');
```

### Language Toggle

The site supports Arabic (RTL) and English (LTR). The toggle is handled by the `toggleLanguage()` function in the JavaScript section. Text elements use `data-ar` and `data-en` attributes.

---

## Database Schema

| Table | Purpose |
|-------|---------|
| `members` | Registered members with contact info and membership type |
| `family_members` | Family members linked to a primary member |
| `corporate_inquiries` | Corporate plan inquiries from companies |
| `appointments` | Scheduled appointments linking members to clinics |
| `clinics` | Clinic locations with contact details |
| `treatments` | Treatment catalog with market and Nine pricing |
| `payments` | Payment records for members |
| `subscribers` | Newsletter email subscribers |

---

## License

This project is proprietary. All rights reserved by Nine Health.
