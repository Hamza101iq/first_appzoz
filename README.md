# Elara — Flutter E-commerce App

A Flutter client for the Elara.API e-commerce backend (`https://elara3.runasp.net`).
Three roles in one app: **Customer**, **Seller** and **Admin**.

## Features

### Customer
- Register, login, forgot / reset password
- Home screen: banners, categories, product grid
- Product list with search, sorting and paged loading
- Product details with quantity picker and add to cart
- Cart: update quantity, remove items, live totals from the server
- Checkout: shipping address, shipping method, promo code, payment method, order summary
- My orders: list, details, cancel
- Profile, saved addresses, promotions, referrals

### Seller
- My products: create, edit, delete, hide/show, pick category
- My orders
- Shipments: mark as shipped with carrier and tracking number
- Store profile

### Admin
- Orders: list and change status
- Categories: create, edit, delete
- Promo codes: create, activate/deactivate, delete
- Shipping methods: create, edit
- Users: list, suspend / unsuspend

## Architecture

```
lib/
  core/
    api/api_client.dart      one HTTP client: base URL, bearer token, response envelope, errors
    utils/parsers.dart       safe JSON parsing helpers + price formatting
    constants/app_colors.dart
    widgets/                 shared widgets (product card, image with fallback)
  models/                    Product, Category, Cart, Order, ShippingMethod, PromoCode, User...
  services/                  one service per API area (product, cart, checkout, order, seller, admin, session)
  screens/                   buyer screens + screens/seller + screens/admin
```

- No third-party state management: `StatefulWidget` + `FutureBuilder` style, `setState` only.
- Only dependency: `http`.
- Every response goes through `ApiClient`, which understands the API envelope
  (`{success: true, data: ...}` / `{success: false, error: {detail}}`) and throws a readable `ApiException`.
- Roles are read from `GET /api/v1/users/me`, and the Seller / Admin panels appear only for those accounts.

## Getting started

```bash
flutter pub get
flutter run
```

Then sign in with an account from the backend. Seller screens appear for a Seller account,
admin screens for an Admin account.

## Notes / known gaps

- The API has **no returns endpoints**, so the Returns screen is UI only (static data).
- Product images are uploaded from the admin side (multipart); until images exist the UI shows a placeholder.
- Card payments are not implemented on purpose (no real payment gateway); Cash on Delivery, Wallet and PayPal are offered.
- Order and shipment response shapes are not documented in the API, so the models parse defensively.

## API

Base URL: `https://elara3.runasp.net` — Swagger: `/swagger`, Postman collection available.
