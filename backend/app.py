"""
Nine Health — Backend API
Flask application providing registration, corporate inquiry, and newsletter endpoints.
"""

import sqlite3
import os
from datetime import datetime, timedelta
from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

HTML_DIR = os.path.dirname(os.path.abspath(__file__))


@app.route('/')
def serve_index():
    """Serve the main HTML file."""
    return send_from_directory(HTML_DIR, 'index.html')

DATABASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ninehealth.db')


def get_db():
    """Get database connection with row factory."""
    conn = sqlite3.connect(DATABASE)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def dict_from_row(row):
    """Convert sqlite3.Row to dictionary."""
    if row is None:
        return None
    return dict(row)


# ─────────────────────────────────────────────────────────────────────────────
# API ENDPOINTS
# ─────────────────────────────────────────────────────────────────────────────

@app.route('/api/register', methods=['POST'])
def register_member():
    """Register a new member."""
    data = request.get_json()

    # Validate required fields
    required_fields = ['full_name', 'email', 'phone']
    for field in required_fields:
        if not data.get(field):
            return jsonify({
                'success': False,
                'error_ar': f'الحقل {field} مطلوب',
                'error_en': f'Field {field} is required'
            }), 400

    full_name = data['full_name'].strip()
    email = data['email'].strip().lower()
    phone = data['phone'].strip()
    national_id = data.get('national_id', '').strip() or None
    membership_type = data.get('membership_type', 'individual')

    if membership_type not in ('individual', 'family', 'corporate'):
        membership_type = 'individual'

    try:
        db = get_db()
        cursor = db.execute(
            """INSERT INTO members (full_name, email, phone, national_id, membership_type)
               VALUES (?, ?, ?, ?, ?)""",
            (full_name, email, phone, national_id, membership_type)
        )
        db.commit()
        member_id = cursor.lastrowid
        db.close()

        return jsonify({
            'success': True,
            'member_id': member_id,
            'message_ar': 'تم التسجيل بنجاح! سنتواصل معك قريباً.',
            'message_en': 'Registration successful! We will contact you soon.'
        }), 201

    except sqlite3.IntegrityError:
        return jsonify({
            'success': False,
            'error_ar': 'البريد الإلكتروني مسجل مسبقاً',
            'error_en': 'Email already registered'
        }), 409
    except Exception as e:
        return jsonify({
            'success': False,
            'error_ar': 'حدث خطأ. حاول مرة أخرى.',
            'error_en': 'An error occurred. Please try again.'
        }), 500


@app.route('/api/corporate-inquiry', methods=['POST'])
def corporate_inquiry():
    """Submit a corporate inquiry."""
    data = request.get_json()

    required_fields = ['company_name', 'contact_name', 'email', 'phone']
    for field in required_fields:
        if not data.get(field):
            return jsonify({
                'success': False,
                'error_ar': f'الحقل {field} مطلوب',
                'error_en': f'Field {field} is required'
            }), 400

    company_name = data['company_name'].strip()
    contact_name = data['contact_name'].strip()
    email = data['email'].strip().lower()
    phone = data['phone'].strip()
    employee_count = data.get('employee_count', '').strip() or None
    message = data.get('message', '').strip() or None

    try:
        db = get_db()
        cursor = db.execute(
            """INSERT INTO corporate_inquiries 
               (company_name, contact_name, email, phone, employee_count, message)
               VALUES (?, ?, ?, ?, ?, ?)""",
            (company_name, contact_name, email, phone, employee_count, message)
        )
        db.commit()
        inquiry_id = cursor.lastrowid
        db.close()

        return jsonify({
            'success': True,
            'inquiry_id': inquiry_id,
            'message_ar': 'تم إرسال طلبك بنجاح! فريقنا سيتواصل معك خلال ٢٤ ساعة.',
            'message_en': 'Your inquiry has been submitted! Our team will contact you within 24 hours.'
        }), 201

    except Exception as e:
        return jsonify({
            'success': False,
            'error_ar': 'حدث خطأ. حاول مرة أخرى.',
            'error_en': 'An error occurred. Please try again.'
        }), 500


@app.route('/api/subscribe-newsletter', methods=['POST'])
def subscribe_newsletter():
    """Subscribe to the newsletter."""
    data = request.get_json()

    email = data.get('email', '').strip().lower()
    if not email:
        return jsonify({
            'success': False,
            'error_ar': 'البريد الإلكتروني مطلوب',
            'error_en': 'Email is required'
        }), 400

    source = data.get('source', 'website')

    try:
        db = get_db()
        db.execute(
            "INSERT INTO subscribers (email, source) VALUES (?, ?)",
            (email, source)
        )
        db.commit()
        db.close()

        return jsonify({
            'success': True,
            'message_ar': 'تم الاشتراك بنجاح!',
            'message_en': 'Successfully subscribed!'
        }), 201

    except sqlite3.IntegrityError:
        return jsonify({
            'success': False,
            'error_ar': 'البريد الإلكتروني مشترك مسبقاً',
            'error_en': 'Email already subscribed'
        }), 409
    except Exception as e:
        return jsonify({
            'success': False,
            'error_ar': 'حدث خطأ. حاول مرة أخرى.',
            'error_en': 'An error occurred. Please try again.'
        }), 500


@app.route('/api/members', methods=['GET'])
def list_members():
    """List all members (admin endpoint)."""
    try:
        db = get_db()
        rows = db.execute(
            "SELECT * FROM members ORDER BY created_at DESC"
        ).fetchall()
        db.close()

        members = [dict_from_row(row) for row in rows]
        return jsonify({
            'success': True,
            'count': len(members),
            'members': members
        }), 200

    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500


@app.route('/api/corporate-inquiries', methods=['GET'])
def list_corporate_inquiries():
    """List all corporate inquiries (admin endpoint)."""
    try:
        db = get_db()
        rows = db.execute(
            "SELECT * FROM corporate_inquiries ORDER BY created_at DESC"
        ).fetchall()
        db.close()

        inquiries = [dict_from_row(row) for row in rows]
        return jsonify({
            'success': True,
            'count': len(inquiries),
            'inquiries': inquiries
        }), 200

    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500


@app.route('/api/subscribers', methods=['GET'])
def list_subscribers():
    """List all newsletter subscribers (admin endpoint)."""
    try:
        db = get_db()
        rows = db.execute(
            "SELECT * FROM subscribers ORDER BY created_at DESC"
        ).fetchall()
        db.close()

        subscribers = [dict_from_row(row) for row in rows]
        return jsonify({
            'success': True,
            'count': len(subscribers),
            'subscribers': subscribers
        }), 200

    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500


@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint."""
    return jsonify({
        'status': 'healthy',
        'service': 'Nine Health API',
        'timestamp': datetime.now().isoformat()
    }), 200


# ─────────────────────────────────────────────────────────────────────────────
# RUN
# ─────────────────────────────────────────────────────────────────────────────

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
