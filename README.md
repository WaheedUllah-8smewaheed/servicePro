# Kasib - Home-Services Marketplace Backend (MVP)

The [.NET 10 migration report](docs/dotnet-migration-report.md) tracks offline checks, the [API and schema inventory](docs/contract-inventory.md), and remaining cutover requirements. The Django instructions below still apply until validation is complete.

Backend REST API for **Kasib**, a home-services marketplace tailored for Pakistan (e.g. Islamabad & Rawalpindi). Customers post jobs (e.g., *"fix water tap"* or *"AC gas refilling"*), verified service workers (plumbers, electricians, AC technicians) send price bids, and customers accept an offer (inDrive-style bidding model).

Built with **Python 3.11+**, **Django 5**, **Django REST Framework**, and **PostgreSQL**.

---

## Features

- **Email/Password and Phone OTP Authentication**: Email accounts use `/api/v1/auth/signup/` and `/api/v1/auth/login/`; existing phone OTP authentication remains supported. Built-in `DEV_OTP` mode is available for local OTP testing.
- **Role-based Access Control**: Distinct capabilities for `customer`, `worker`, and `admin` with dedicated DRF permission classes.
- **Worker Verification & Tiering**: A valid 13-digit CNIC is saved in canonical `#####-#######-#` format and verifies the worker profile; business photos are shown on public profiles.
- **Privacy by Design**: Customer and worker phone numbers remain masked until an offer is accepted. CNIC details are private; only business photos appear on public worker profiles.
- **Real-time Marketplace Bidding**: Workers place price bids with ETA and messages (maximum 5 offers per job).
- **Atomic Wallet & Ledger**: Atomic credit deductions (`select_for_update`) for bid fees (10 credits) and completion commission (10%). Direct balance manipulation is blocked.
- **Strict State Machine**: Centralized job status transitions (`posted` → `offers_received` → `accepted` → `in_progress` → `completed` / `cancelled`).
- **Review & Rating Math**: Verified customer reviews update worker average ratings and completed job stats atomically.
- **Interactive OpenAPI/Swagger**: Full interactive documentation at `/api/docs/`.

---

## Tech Stack

- **Framework**: Django 5.2, Django REST Framework 3.18
- **Authentication**: `djangorestframework-simplejwt` (Bearer token JWT)
- **API Documentation**: `drf-spectacular` (OpenAPI 3.0.3 + Swagger UI)
- **Database**: PostgreSQL 16 (psycopg 3)
- **Image Processing**: Pillow 13.0
- **Configuration**: `django-environ` reading `backend/.env`
- **Timezone**: `Asia/Karachi`

---

## Directory Structure

```
servicehub/
├── docs/
│   └── job-lifecycle.md          # State machine, statuses & fee logic
├── backend/
│   ├── manage.py
│   ├── requirements.txt
│   ├── .env                      # Local config (PostgreSQL, secrets)
│   ├── .env.example
│   ├── config/                   # settings.py, urls.py, asgi.py, wsgi.py
│   ├── apps/
│   │   ├── accounts/             # Custom User, OTPCode, auth endpoints
│   │   ├── workers/              # Category, Area, WorkerProfile, admin verification
│   │   ├── jobs/                 # Job, JobImage, status flow, feed
│   │   ├── offers/               # Offer, bidding limit, atomic acceptance
│   │   ├── reviews/              # Review, rating aggregation & tiering
│   │   ├── wallet/               # Wallet, Transaction ledger, bid credits
│   │   └── core/                 # Seed data command, exceptions, validators
│   └── media/                    # Local file uploads (git-ignored)
└── README.md
```

---

## Local Setup & Run Guide

### 1. Prerequisites
- **Python 3.11+** installed
- **PostgreSQL 14+** running locally on port 5432

### 2. Configure PostgreSQL Database
Log in to PostgreSQL and create the user and database:
```sql
CREATE USER servicehub_user WITH PASSWORD 'ChangeMe123' CREATEDB;
CREATE DATABASE servicehub OWNER servicehub_user;
```

### 3. Create and Activate Virtual Environment
```bash
# In the project root directory
python -m venv venv

# Windows (PowerShell):
.\venv\Scripts\Activate.ps1

# Linux / macOS:
source venv/bin/activate
```

### 4. Install Dependencies
```bash
cd servicehub/backend
pip install -r requirements.txt
```

### 5. Environment Variables
Verify or adjust `servicehub/backend/.env` (defaults match PostgreSQL credentials):
```ini
DEBUG=True
SECRET_KEY=servicehub-dev-secret-key-32-chars-long-xyz-1234567890
TIME_ZONE=Asia/Karachi
ALLOWED_HOSTS=*
CORS_ALLOW_ALL_ORIGINS=True

DB_NAME=servicehub
DB_USER=servicehub_user
DB_PASSWORD=ChangeMe123
DB_HOST=localhost
DB_PORT=5432

DEV_OTP=123456
MAX_OFFERS_PER_JOB=5
BID_FEE=10
COMMISSION_PERCENT=10
```

### 6. Run Migrations
```bash
python manage.py migrate
```

### 7. Seed Initial Data
Run the custom seed command to populate initial categories, operational areas, superuser, test customers, and verified test workers:
```bash
python manage.py seed_data
```

**Seeded Accounts:**
- **Superadmin**: Phone `03000000000` | Password `admin123`
- **Customer 1**: Phone `03001111111` (*Ali Ahmed*)
- **Customer 2**: Phone `03002222222` (*Fatima Khan*)
- **Worker 1**: Phone `03003333333` (*Tariq Mehmood* - Plumber, 500 bid credits)
- **Worker 2**: Phone `03004444444` (*Kamran Electrician* - Electrician, 500 bid credits)
- **Worker 3**: Phone `03005555555` (*Zahid AC Expert* - AC Tech, 500 bid credits)

### 8. Start the Development Server
```bash
python manage.py runserver 127.0.0.1:8000
```

The API will be available at:
- **Swagger Documentation**: [http://127.0.0.1:8000/api/docs/](http://127.0.0.1:8000/api/docs/)
- **Django Admin Panel**: [http://127.0.0.1:8000/admin/](http://127.0.0.1:8000/admin/)
- **OpenAPI Schema**: [http://127.0.0.1:8000/api/schema/](http://127.0.0.1:8000/api/schema/)

### Reviewing Worker Verification

Sign in to Django Admin at `/admin/`, open **Workers → Worker profiles**, and filter
by **Pending**. Open a profile to inspect the CNIC front/back and business photo.
Select one or more complete profiles and choose **Verify selected worker profiles**
or **Reject selected worker profiles** from the actions menu. Profiles missing any
required image are skipped by the verify action.

---

## Running the Automated Test Suite

Run the Django test suite across the marketplace applications:
```bash
python manage.py test apps.accounts apps.workers apps.jobs apps.offers apps.wallet apps.reviews apps.payments
```

Tests run against an isolated test database.

---

## End-to-End API Workflow (cURL Examples)

### Step 1: Customer Authentication (OTP)
```bash
# 1. Request OTP
curl -X POST http://127.0.0.1:8000/api/v1/auth/request-otp/ \
  -H "Content-Type: application/json" \
  -d '{"phone": "03001111111"}'

# Response: {"success": true, "message": "OTP generated...", "dev_otp": "123456"}

# 2. Verify OTP to receive JWT tokens
curl -X POST http://127.0.0.1:8000/api/v1/auth/verify-otp/ \
  -H "Content-Type: application/json" \
  -d '{"phone": "03001111111", "code": "123456", "name": "Ali Ahmed", "role": "customer"}'
```
*Save the returned `access` token as `CUSTOMER_TOKEN`.*

---

### Step 2: Worker Authentication (OTP)
```bash
# Verify Worker OTP (03003333333 is pre-seeded with verified Plumber profile + 500 credits)
curl -X POST http://127.0.0.1:8000/api/v1/auth/verify-otp/ \
  -H "Content-Type: application/json" \
  -d '{"phone": "03003333333", "code": "123456"}'
```
*Save the returned `access` token as `WORKER_TOKEN`.*

---

### Step 3: Browse Categories and Areas
```bash
# Get categories
curl -X GET http://127.0.0.1:8000/api/v1/categories/

# Get areas in Islamabad
curl -X GET "http://127.0.0.1:8000/api/v1/areas/?city=Islamabad"
```

---

### Step 4: Customer Posts a Job
```bash
curl -X POST http://127.0.0.1:8000/api/v1/jobs/ \
  -H "Authorization: Bearer $CUSTOMER_TOKEN" \
  -F "category=1" \
  -F "area=2" \
  -F "title=Fix leaking kitchen tap" \
  -F "description=Kitchen sink main pipe is leaking water." \
  -F "address_text=House 15, Street 4, Sector F-7/2" \
  -F "preferred_time=Today 3:00 PM" \
  -F "budget_min=1000.00" \
  -F "budget_max=2000.00"
```
*Returns `Job #1` in `posted` status.*

---

### Step 5: Worker Views Job Feed
Verified workers see all active jobs:
```bash
curl -X GET http://127.0.0.1:8000/api/v1/jobs/feed/ \
  -H "Authorization: Bearer $WORKER_TOKEN"
```
*(Notice `customer_phone` is masked as `null` to ensure customer privacy before acceptance).*

---

### Step 6: Worker Places an Offer (Bidding)
Deducts 10 credits from worker's wallet atomically:
```bash
curl -X POST http://127.0.0.1:8000/api/v1/jobs/1/offers/ \
  -H "Authorization: Bearer $WORKER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "price": "1400.00",
    "eta_text": "30 minutes",
    "message": "I am in F-7 right now and have replacement valves."
  }'
```
*Job status automatically advances from `posted` to `offers_received`.*

---

### Step 7: Customer Reviews Offers & Accepts One
```bash
# Customer checks incoming offers
curl -X GET http://127.0.0.1:8000/api/v1/jobs/1/offers/ \
  -H "Authorization: Bearer $CUSTOMER_TOKEN"

# Customer accepts Offer #1
curl -X POST http://127.0.0.1:8000/api/v1/offers/1/accept/ \
  -H "Authorization: Bearer $CUSTOMER_TOKEN"
```
*Atomically accepts Offer #1, rejects competing offers, marks Job #1 as `accepted`, and unlocks direct contact phone numbers to both parties.*

---

### Step 8: Worker Starts Work
```bash
curl -X POST http://127.0.0.1:8000/api/v1/jobs/1/start/ \
  -H "Authorization: Bearer $WORKER_TOKEN"
```
*Job status advances to `in_progress`. Customer cancellation is now blocked.*

---

### Step 9: Customer Confirms Job Completion
```bash
curl -X POST http://127.0.0.1:8000/api/v1/jobs/1/complete/ \
  -H "Authorization: Bearer $CUSTOMER_TOKEN"
```
*Atomically: job status becomes `completed`, worker's `jobs_completed` increments, and a 10% platform commission (`Rs. 140.00`) is deducted from the worker's wallet.*

---

### Step 10: Customer Submits Review & Rating
```bash
curl -X POST http://127.0.0.1:8000/api/v1/jobs/1/review/ \
  -H "Authorization: Bearer $CUSTOMER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "rating": 5,
    "comment": "Tariq arrived in 20 minutes and fixed the leak professionally!"
  }'
```
*Recalculates worker's average rating and updates tier progression.*

---

### Step 11: Worker Checks Wallet Ledger
```bash
curl -X GET http://127.0.0.1:8000/api/v1/wallet/ \
  -H "Authorization: Bearer $WORKER_TOKEN"
```
*Displays current balance and complete transaction history (`bid_fee` of -10, `commission` of -140, etc.).*

### Worker Wallet Top-Ups

Apply migrations before using top-ups:
```bash
python manage.py migrate
```

In Django Admin, add active business accounts under **Payments → Platform accounts**
using **Bank Transfer** or **Raast**. Workers can then open **Wallet → Top up wallet**,
choose an account, enter a custom amount and transfer transaction ID, and upload the
receipt. The request stays pending and does not change the wallet until staff approve it.
Approval credits the submitted amount atomically (first reducing a negative balance);
rejection leaves the balance unchanged.

Review requests under **Wallet → Wallet top-up requests**. Select pending requests and
use **Approve selected pending top-up requests** or **Reject selected pending top-up
requests**; rejection requires a review reason. Staff can also select wallets under
**Wallets** and use **Apply custom adjustment to selected wallets** with a positive
credit or negative debit and an audit reason. Debits that would make a wallet negative
are skipped.
