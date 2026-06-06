#!/bin/bash
# Nine Health Backend — Setup Script
# This script installs dependencies, creates the database, seeds initial data, and starts the server.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "╔══════════════════════════════════════════╗"
echo "║   Nine Health Backend — Setup Script     ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Step 1: Install dependencies
echo "→ Installing Python dependencies..."
pip3 install flask flask-cors --quiet 2>/dev/null || sudo pip3 install flask flask-cors --quiet
echo "  ✓ Flask and Flask-CORS installed"
echo ""

# Step 2: Create the SQLite database from schema
echo "→ Creating database from schema..."
if [ -f "ninehealth.db" ]; then
    echo "  ⚠ Database already exists. Backing up..."
    cp ninehealth.db "ninehealth_backup_$(date +%Y%m%d_%H%M%S).db"
fi

sqlite3 ninehealth.db < schema.sql
echo "  ✓ Database created successfully"
echo ""

# Step 3: Seed initial data
echo "→ Seeding initial data..."
sqlite3 ninehealth.db <<'EOF'
-- Seed Clinics
INSERT OR IGNORE INTO clinics (id, name_ar, name_en, neighborhood_ar, neighborhood_en, address, phone, website, status)
VALUES 
(1, 'عيادة ألبا', 'Alba Dental Clinic', 'حي الغدير', 'Al Ghadeer', 'الرياض، حي الغدير', '055 917 0566', '#', 'active'),
(2, 'عيادة ألبا', 'Alba Dental Clinic', 'حي الربوة', 'Al Rabwah', 'الرياض، حي الربوة', '050 619 3171', '#', 'active'),
(3, 'قريباً', 'Coming Soon', 'حي الياسمين', 'Al Yasmin', 'الرياض، حي الياسمين', NULL, NULL, 'coming_soon');

-- Seed Treatments
INSERT OR IGNORE INTO treatments (id, name_ar, name_en, category, market_price, nine_price, description_ar, description_en)
VALUES
(1, 'تقويم شفاف', 'Clear Aligners (Invisalign)', 'aligners', 15000, 9000, 'تبي تركب تقويم شفاف؟ مع نايـن، تقويمك الشفاف (إنفيزالاين) بتكلفة أقل مما توقعت.', 'Want clear aligners? With Nine, get Invisalign at a lower cost than you expected.'),
(2, 'زراعة أسنان', 'Dental Implants', 'implants', 8000, 5000, 'سألت عن زراعة الأسنان والسعر خلّاك تأجّل؟ مع نايـن، زراعة أسنان بتكلفة أقل.', 'Asked about implants and the price made you delay? With Nine, dental implants at a lower cost.'),
(3, 'تبييض أسنان', 'Teeth Whitening', 'whitening', 1500, 750, 'تبييض احترافي بنص التكلفة. ابتسامة مشرقة وواثقة بسعر أعضاء نايـن.', 'Professional whitening at half the cost. A bright, confident smile at Nine member pricing.'),
(4, 'حشوات', 'Dental Fillings', 'fillings', 600, 300, 'علاج تسوس سريع وبسعر واضح. بدون مفاجآت في الفاتورة.', 'Fast cavity treatment at a clear price. No surprise billing.'),
(5, 'تقويم أطفال', 'Kids Aligners', 'kids', 12000, 7000, 'طفلك يحتاج تقويم شفاف؟ لا تأجّل ابتسامة طفلك.', 'Your child needs clear aligners? Don''t delay their smile.');

EOF
echo "  ✓ Initial data seeded (clinics + treatments)"
echo ""

# Step 4: Start the Flask server
echo "→ Starting Flask server on port 5000..."
echo "  URL: http://localhost:5000"
echo "  Health check: http://localhost:5000/api/health"
echo ""
echo "  Press Ctrl+C to stop the server."
echo "─────────────────────────────────────────────"
echo ""

python3 app.py
