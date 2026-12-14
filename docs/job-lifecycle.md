# Service Pro Job Lifecycle Documentation

This document describes the state machine, statuses, transitions, business permissions, and financial credit rules for jobs on **Service Pro** (a home-services marketplace in Pakistan with inDrive-style bidding).

---

## 1. Status Overview

A job posting progresses through well-defined lifecycle states:

| Status | Code | Description | Next Allowed States |
| :--- | :--- | :--- | :--- |
| **Posted** | `posted` | Customer created job with title, area, category, description, and up to 5 photos. | `offers_received`, `accepted`, `cancelled` |
| **Offers Received** | `offers_received` | At least one verified worker has placed an offer. Other verified workers can submit offers (up to max 5). | `accepted`, `cancelled` |
| **Accepted** | `accepted` | Customer accepted one offer. All other pending offers are rejected. Contact details are revealed to both parties. | `in_progress`, `cancelled`, `disputed` |
| **In Progress** | `in_progress` | The awarded worker has arrived or started the job. Job cannot be cancelled by customer anymore. | `completed`, `disputed` |
| **Completed** | `completed` | Customer confirmed job completion. 10% platform commission is deducted from worker's wallet. Customer can now review. | *(Terminal state)* |
| **Cancelled** | `cancelled` | Customer cancelled job before work began (`posted`, `offers_received`, or `accepted`). | *(Terminal state)* |
| **Disputed** | `disputed` | Disagreement raised during work execution. Requires platform admin mediation. | `completed`, `cancelled` |

---

## 2. State Transition Diagram

```
       [ Customer creates job ]
                  │
                  ▼
              ┌────────┐
        ┌────▶│ posted │◀──────────────────┐
        │     └────────┘                   │
        │         │                        │
        │         │ (1st worker offer)     │
        │         ▼                        │
        │  ┌─────────────────┐             │ (Customer cancels
        │  │ offers_received │             │  before in_progress)
        │  └─────────────────┘             │
        │         │                        │
        │         │ (Customer accepts)     │
        │         ▼                        │
        │    ┌──────────┐                  │
        │    │ accepted │──────────────────┘
        │    └──────────┘
        │         │
        │         │ (Worker starts)
        │         ▼
        │   ┌─────────────┐
        │   │ in_progress │──────────┐
        │   └─────────────┘          │
        │         │                  ▼
        │         │ (Customer  ┌──────────┐
        │         │  confirms) │ disputed │
        │         ▼            └──────────┘
        │   ┌───────────┐            │
        │   │ completed │◀───────────┘
        │   └───────────┘
        ▼
   ┌───────────┐
   │ cancelled │
   └───────────┘
```

---

## 3. Business & Financial Rules

### 3.1 Bidding Fee (Worker)
- Placing an offer costs **10 bid credits** (`BID_FEE=10`).
- The credits are deducted atomically from the worker's wallet at the moment `POST /api/v1/jobs/<id>/offers/` is called.
- If the worker's wallet balance is less than 10 credits, the offer is rejected immediately with HTTP 400.

### 3.2 Maximum Offers Per Job
- A job accepts a maximum of **5 active offers** (`MAX_OFFERS_PER_JOB=5`).
- Once 5 offers exist, any subsequent offer submission attempt is rejected with HTTP 400.

### 3.3 Acceptance Atomicity (`transaction.atomic`)
When a customer accepts an offer via `POST /api/v1/offers/<id>/accept/`:
1. The selected offer status becomes `accepted`.
2. All other pending offers on this job are automatically marked as `rejected`.
3. The job status transitions to `accepted`.
4. `job.accepted_offer` is linked to the chosen offer.
5. All operations run in a single atomic database transaction.

### 3.4 Contact Privacy (Phone Protection)
- Workers **cannot** see the customer's phone number while browsing the feed or viewing open jobs (`customer_phone` returns `null`).
- Customer phone number is **only revealed** to the winning worker once their offer has been accepted.
- Customer only sees the winning worker's phone number once the offer is accepted.

### 3.5 Cancellation Guard
- A customer can only cancel a job while it is `posted`, `offers_received`, or `accepted`.
- Once the worker starts the job (`in_progress`), customer cancellation is blocked.

### 3.6 Platform Commission
- Upon job completion (`POST /api/v1/jobs/<id>/complete/`):
  - Job status becomes `completed`.
  - Worker's `jobs_completed` counter increases by 1.
  - A **10% commission** (`COMMISSION_PERCENT=10`) based on the agreed offer price is deducted from the worker's wallet as an atomic `Transaction` of type `commission`.

### 3.7 Reviews & Rating Aggregation
- Customers can only review a job after it reaches `completed` status (`POST /api/v1/jobs/<id>/review/`).
- Reviews are 1–5 stars with an optional comment, permitted only once per job.
- Submitting a review recalculates the worker's `rating_avg` and `rating_count`.
- Worker tier upgrades automatically based on performance:
  - **Top Rated**: `rating_avg >= 4.50` and `jobs_completed >= 5`
  - **Pro**: `rating_avg >= 4.80` and `jobs_completed >= 20`
