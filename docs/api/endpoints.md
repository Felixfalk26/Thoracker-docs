# Thoracker API Endpoints

This document describes every REST endpoint exposed by the Thoracker API, grouped by feature area. All paths are relative to the server root.

## Authentication & access control

* **Firebase ID token required** for every `/api/**` endpoint unless explicitly noted.
* **Admin-only** routes live under `/api/admin/**` and require the `admin` custom claim (`ROLE_ADMIN`).
* **Public** endpoints are limited to `/api/webhooks/stripe`, `/public/**`, and `/media/**`.

Include the Firebase token via:

```
Authorization: Bearer <firebase-id-token>
```

## Pagination conventions

Endpoints returning `Page<T>` or `PageResponse<T>` accept the following query params unless otherwise noted:

* `page` (default `0`)
* `size` (default `10`)

Admin voucher and wallet list endpoints also accept standard Spring `Pageable` parameters such as `sort`.

---

## User profile (`/api/me`)

### GET `/api/me`
Return the caller’s profile.

* **Auth:** required
* **Response:** `UserProfileResponse` or `404` if profile not found.

### GET `/api/me/status`
Return profile status flags (existence, completeness, deletion state).

* **Auth:** required
* **Response:** `UserProfileStatusResponse` with `exists`, `profileComplete`, `deletionPending`, `purgeAfter`.

### POST `/api/me`
Create a profile for the authenticated user.

* **Auth:** required
* **Request body:** `UserProfileRequest`
  * `email` (optional)
  * `fullName`
  * `phoneNumber`
  * `companyName` (optional)
  * `vatId` (optional)
  * `street`
  * `houseNumber` (optional)
  * `addressLine2` (optional)
  * `postalCode`
  * `city`
  * `countryCode` (ISO-3166-1 alpha-2)
* **Response:** `201 Created` with `UserProfileResponse`.

### PUT `/api/me`
Update the caller’s profile.

* **Auth:** required
* **Request body:** `UserProfileRequest`
* **Response:** `UserProfileResponse`.

### POST `/api/me/delete-request`
Request account deletion (marks deletion pending and returns purge timestamp).

* **Auth:** required
* **Response:** `UserDeletionResponse`.

---

## Admin user management (`/api/admin/users`, `/api/users/me`)

### GET `/api/users/me/admin-status`
Check the caller’s admin status.

* **Auth:** required
* **Response:** `{ "uid": "...", "admin": true|false }`.

### GET `/api/admin/users/{identifier}`
### GET `/api/admin/users/{identifier}/admin-status`
Fetch admin status for a user by Firebase UID or email.

* **Auth:** admin
* **Path params:** `identifier` (UID or email)
* **Response:** `{ "uid": "...", "admin": true|false }`.

### POST `/api/admin/users/{identifier}/grant-admin`
Grant admin role to a user.

* **Auth:** admin
* **Path params:** `identifier` (UID or email)
* **Response:** `{ "uid": "...", "admin": true }`.

### POST `/api/admin/users/{identifier}/revoke-admin`
Revoke admin role from a user.

* **Auth:** admin
* **Path params:** `identifier` (UID or email)
* **Response:** `{ "uid": "...", "admin": false }`.

---

## Menu items (`/api/menu-items`)

### GET `/api/menu-items`
List all menu items.

* **Auth:** required
* **Response:** array of `MenuItem` entities.

### GET `/api/menu-items/{id}`
Fetch a single menu item by ID.

* **Auth:** required
* **Response:** `MenuItem` or `404`.

### POST `/api/menu-items`
Create a menu item with optional image upload.

* **Auth:** required
* **Content-Type:** `multipart/form-data`
* **Form fields:**
  * `name` (string, required)
  * `description` (string, optional)
  * `price` (decimal, required)
  * `enabled` (boolean, optional, defaults to `true`)
  * `seasonal` (boolean, optional, defaults to `false`)
  * `image` (file, optional)
* **Response:** `201 Created` with `MenuItem`.

### PUT `/api/menu-items/{id}`
Update a menu item with optional image upload.

* **Auth:** required
* **Content-Type:** `multipart/form-data`
* **Form fields:** any of `name`, `description`, `price`, `enabled`, `seasonal`, `image`
* **Response:** updated `MenuItem`.

### DELETE `/api/menu-items/{id}`
Delete a menu item.

* **Auth:** required
* **Response:** `204 No Content`.

---

## Voucher purchase and redemption (`/api/vouchers`)

### POST `/api/vouchers/purchase`
Create a voucher purchase and Stripe PaymentIntent.

* **Auth:** required
* **Request body:** `VoucherPurchaseRequest`
  * `amountCents` (min 500, max 50000)
  * `recipientType` (`SELF` or other enum value)
  * `recipientEmail` (optional)
  * `recipientPhone` (optional)
  * `messageTemplateKey` (optional)
  * `messageCustom` (optional)
* **Response:** `VoucherPurchaseResponse` containing `voucherId`, `amountCents`, `currency`, `paymentIntentClientSecret`, `voucherCodeDisplay`.

### POST `/api/vouchers/redeem`
Redeem a voucher and credit the wallet.

* **Auth:** required
* **Request body:** `VoucherRedeemRequest` with `code`.
* **Response:** `VoucherRedeemResponse` containing `walletBalanceCents`, `currency`, `redeemedAmountCents`.

---

## Voucher administration (`/api/admin/vouchers`)

### GET `/api/admin/vouchers`
List vouchers with optional filters.

* **Auth:** admin
* **Query params:**
  * `status` (optional)
  * `q` (optional free-text search)
  * `purchaserUid` (optional)
  * `redeemedByUid` (optional)
  * `page`, `size`, `sort`
* **Response:** `Page<Voucher>`.

### GET `/api/admin/vouchers/{id}`
Fetch a voucher by ID.

* **Auth:** admin
* **Response:** `Voucher` or `404`.

### POST `/api/admin/vouchers/{id}/void`
Void a voucher (cannot void already redeemed vouchers).

* **Auth:** admin
* **Request body:** `{ "reason": "..." }` (optional)
* **Response:** updated `Voucher`.

### POST `/api/admin/vouchers/{id}/force-redeem`
Force-redeem a voucher to a target user and credit their wallet.

* **Auth:** admin
* **Request body:** `{ "uid": "firebase-uid" }`
* **Response:** updated `Voucher`.

---

## Wallet (`/api/me/wallet`)

### GET `/api/me/wallet`
Return the caller’s wallet balance.

* **Auth:** required
* **Response:** `{ "balanceCents": number, "currency": "CHF" }`.

### GET `/api/me/wallet/transactions`
List the caller’s wallet transactions.

* **Auth:** required
* **Query params:** `page`, `size`, `sort`
* **Response:** `Page<WalletTransaction>`.

---

## Wallet administration (`/api/admin/wallets`)

### POST `/api/admin/wallets/{identifier}/adjust`
Adjust a wallet balance for a given UID or email.

* **Auth:** admin
* **Path params:** `identifier` (UID or email)
* **Request body:** `{ "amountCents": number, "note": "..." }`
* **Response:** `{ "balanceCents": number, "currency": "CHF" }`.

### GET `/api/admin/wallets/{identifier}`
Return wallet balance and transactions for a UID or email.

* **Auth:** admin
* **Path params:** `identifier` (UID or email)
* **Query params:** `page`, `size`, `sort`
* **Response:** `{ "balanceCents": number, "currency": "CHF", "transactions": Page<WalletTransaction> }`.

---

## Reservations (legacy) (`/api/reservations`, `/api/me/reservations`, `/api/admin/reservations`)

### POST `/api/reservations`
Create a reservation request.

* **Auth:** required
* **Request body:** `ReservationCreateRequest`
  * `date` (YYYY-MM-DD)
  * `time` (HH:mm)
  * `guests`
  * `name`
  * `phone`
  * `email` (optional)
  * `wishes` (optional)
* **Response:** `201 Created` with `ReservationResponse`.

### GET `/api/me/reservations`
List the caller’s reservations.

* **Auth:** required
* **Query params:** `status` (optional), `page`, `size`
* **Response:** `PageResponse<ReservationResponse>`.

### GET `/api/me/reservations/{id}`
Fetch a single reservation belonging to the caller.

* **Auth:** required
* **Response:** `ReservationResponse`.

### POST `/api/me/reservations/{id}/cancel`
Cancel the caller’s reservation.

* **Auth:** required
* **Response:** `ReservationResponse` with updated status.

### GET `/api/admin/reservations`
List reservations for staff review.

* **Auth:** admin
* **Query params:**
  * `status` (optional)
  * `dateFrom` / `dateTo` (optional, ISO date)
  * `q` (optional search)
  * `page`, `size`
* **Response:** `PageResponse<ReservationResponse>`.

### POST `/api/admin/reservations/{id}/accept`
Accept a reservation and optionally attach a note/table assignment.

* **Auth:** admin
* **Request body:** `AdminDecisionRequest` (optional): `adminNote`, `tableNumber`
* **Response:** `ReservationResponse`.

### POST `/api/admin/reservations/{id}/decline`
Decline a reservation and optionally attach a note.

* **Auth:** admin
* **Request body:** `AdminDecisionRequest` (optional): `adminNote`, `tableNumber`
* **Response:** `ReservationResponse`.

---

## Reservations v2 (`/api/v2/**`)

### POST `/api/v2/reservations`
Create a v2 reservation for specific tables.

* **Auth:** required (anonymous UID fallback used if unauthenticated)
* **Request body:** `ReservationCreateV2Request`
  * `restaurantId`
  * `date`, `time`
  * `partySize`
  * `guestName`, `guestPhone`, `guestEmail` (optional)
  * `durationMinutes` (optional)
  * `customerNote` (optional)
  * `tableIds` (list of table IDs)
* **Response:** `201 Created` with `ReservationV2Response`.

### POST `/api/v2/admin/reservations/{id}/decision`
Accept/decline a v2 reservation and assign tables.

* **Auth:** admin
* **Query params:** `restaurantId`
* **Request body:** `AdminDecisionV2Request` with `accept`, `adminNote` (optional), `tableIds`.
* **Response:** `ReservationV2Response`.

### GET `/api/v2/admin/reservations`
List v2 reservations for a restaurant with optional filters.

* **Auth:** admin
* **Query params:**
  * `restaurantId` (required)
  * `status` (optional, e.g. `REQUESTED`, `ACCEPTED`, `REJECTED`, `CANCELLED`)
  * `dateFrom` (optional, ISO date)
  * `dateTo` (optional, ISO date)
  * `tableId` (optional)
  * `q` (optional, guest name/email/phone search)
  * `page`, `size`, `sort` (optional, standard Spring pagination)
* **Response:** `PageResponse<ReservationV2Response>`

Example request:
```
GET /api/v2/admin/reservations?restaurantId=resto-1&status=REQUESTED&dateFrom=2024-10-01&dateTo=2024-10-31&q=smith&page=0&size=20
```

Example response:
```json
{
  "items": [
    {
      "id": 42,
      "code": "5d58d5d8-9c7f-4c1d-9b31-7a0cfb9c63b1",
      "restaurantId": "resto-1",
      "guestName": "Jordan Smith",
      "guestPhone": "+12065551234",
      "guestEmail": "jordan@example.com",
      "partySize": 4,
      "status": "REQUESTED",
      "start": "2024-10-12T18:30:00",
      "end": "2024-10-12T20:00:00",
      "durationMinutes": 90,
      "customerNote": "Window table if possible",
      "adminNote": null,
      "tableIds": [12, 13]
    }
  ],
  "page": 0,
  "size": 20,
  "totalItems": 1,
  "totalPages": 1
}
```

### POST `/api/v2/admin/table-blocks`
Create manual blocks for specific tables.

* **Auth:** admin
* **Request body:** `TableBlockRequest` with `restaurantId`, `date`, `start`, `end`, `tableIds`, `reason` (optional).
* **Response:** `204 No Content`.

### GET `/api/v2/admin/areas`
List areas for a restaurant.

* **Auth:** admin
* **Query params:** `restaurantId`
* **Response:** list of `AreaResponse`.

### POST `/api/v2/admin/areas`
Create an area.

* **Auth:** admin
* **Request body:** `CreateAreaRequest` with `restaurantId`, `name`, `sortOrder` (optional).
* **Response:** `201 Created` with `AreaResponse`.

### PUT `/api/v2/admin/areas/{areaId}`
Update an area.

* **Auth:** admin
* **Request body:** `UpdateAreaRequest` with `restaurantId`, `name` (optional), `sortOrder` (optional).
* **Response:** `AreaResponse`.

### DELETE `/api/v2/admin/areas/{areaId}`
Delete an area.

* **Auth:** admin
* **Query params:** `restaurantId`
* **Response:** `204 No Content`.

### GET `/api/v2/admin/tables`
List tables for a restaurant (optionally filtered by area).

* **Auth:** admin
* **Query params:** `restaurantId`, `areaId` (optional)
* **Response:** list of `TableResponse`.

### POST `/api/v2/admin/tables`
Create a table.

* **Auth:** admin
* **Request body:** `CreateTableRequest` with `restaurantId`, `areaId`, `label`, `capacity`, `positionX`, `positionY`.
* **Response:** `201 Created` with `TableResponse`.

### PUT `/api/v2/admin/tables/{tableId}`
Update a table.

* **Auth:** admin
* **Request body:** `UpdateTableRequest` with `restaurantId` plus optional updates for `areaId`, `label`, `capacity`, `positionX`, `positionY`, `status`.
* **Response:** `TableResponse`.

### DELETE `/api/v2/admin/tables/{tableId}`
Delete a table.

* **Auth:** admin
* **Query params:** `restaurantId`
* **Response:** `204 No Content`.

---

## Business lunch orders (`/api/business-lunch/orders`)

### POST `/api/business-lunch/orders`
Create a business lunch order.

* **Auth:** required
* **Request body:** `BusinessLunchCreateRequest`
  * `reservationTime` (future `LocalDateTime`)
  * `noteFromCustomer` (optional)
  * `items` (list of `{ menuItemId, quantity }`)
  * `applyWalletCents` (optional)
* **Response:** `201 Created` with `BusinessLunchResponse` including items and Stripe payment intent info.

### GET `/api/business-lunch/orders/{id}`
Fetch a single order belonging to the caller.

* **Auth:** required
* **Response:** `BusinessLunchResponse`.

### GET `/api/business-lunch/orders`
List orders for the caller.

* **Auth:** required
* **Query params:** `status`, `paymentStatus`, `page`, `size`
* **Response:** `Page<BusinessLunchResponse>`.

### POST `/api/business-lunch/orders/{id}/cancel`
Cancel a customer order.

* **Auth:** required
* **Request body:** `BusinessLunchCancelRequest` (optional `reason`).
* **Response:** `BusinessLunchResponse` with updated status.

### POST `/api/business-lunch/orders/{id}/comments`
Add a customer comment to an order.

* **Auth:** required
* **Request body:** `BusinessLunchCommentRequest` with `message`.
* **Response:** `BusinessLunchCommentResponse`.

### GET `/api/business-lunch/orders/{id}/comments`
Fetch comments visible to the customer.

* **Auth:** required
* **Response:** list of `BusinessLunchCommentResponse`.

---

## Business lunch administration (`/api/admin/business-lunch/orders`)

### GET `/api/admin/business-lunch/orders`
List all business lunch orders.

* **Auth:** admin
* **Query params:** `status`, `paymentStatus`, `page`, `size`
* **Response:** `Page<BusinessLunchResponse>`.

### GET `/api/admin/business-lunch/orders/{id}`
Fetch a single order.

* **Auth:** admin
* **Response:** `BusinessLunchResponse`.

### POST `/api/admin/business-lunch/orders/{id}/accept`
### POST `/api/admin/business-lunch/orders/{id}/decline`
### POST `/api/admin/business-lunch/orders/{id}/cancel`
### POST `/api/admin/business-lunch/orders/{id}/complete`
Update order status with an optional staff decision comment.

* **Auth:** admin
* **Request body:** `BusinessLunchDecisionRequest` with `decisionComment` (optional).
* **Response:** `BusinessLunchResponse`.

### PATCH `/api/admin/business-lunch/orders/{id}`
Patch internal staff notes or reservation time.

* **Auth:** admin
* **Request body:** `BusinessLunchAdminPatchRequest` with optional `internalStaffNote`, `reservationTime`.
* **Response:** `BusinessLunchResponse`.

### POST `/api/admin/business-lunch/orders/{id}/comments`
Add a staff comment to the order.

* **Auth:** admin
* **Request body:** `BusinessLunchCommentRequest` with `message`.
* **Response:** `BusinessLunchCommentResponse`.

### GET `/api/admin/business-lunch/orders/{id}/comments`
Fetch all comments (customer + staff).

* **Auth:** admin
* **Response:** list of `BusinessLunchCommentResponse`.

---

## Stripe webhook (`/api/webhooks/stripe`)

### POST `/api/webhooks/stripe`
Handle Stripe webhooks for payment status updates.

* **Auth:** none (public endpoint)
* **Headers:** `Stripe-Signature` (optional but required for validation)
* **Request body:** raw Stripe event payload (string)
* **Response:** `204 No Content`.
