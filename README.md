# Check Price by Udit

A Flutter (Android-first, iOS-ready) price comparison & quick-delivery deal finder built for **India**.

## Features

- **Cross-Platform Price Comparison (14 Indian Platforms)**
  - **Quick Delivery (10–45 min, PIN code aware):** Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, BigBasket Now (BBNow), JioMart Quick, Amazon Fresh
  - **Standard E-Commerce (1–5 days):** Amazon.in, Flipkart, Croma, Reliance Digital, Myntra, Ajio, Tata CLiQ
- **Indian PIN Code Serviceability Engine**
  - Enter any 6-digit Indian PIN code (validated + resolved via `api.postalpincode.in` with offline Indian postal circle fallback).
  - Evaluates quick-delivery app availability, estimated ETA, dark-store distance, delivery/handling fees, and surge hints per PIN code.
  - Compares **Cheapest Deal** vs **Fastest at PIN** side by side.
- **Real API + Smart Fallback**
  - Optional **SerpApi Google Shopping (India)** integration right from **Settings → Live Price API**.
  - Works out of the box with a built-in Indian catalog + direct live search deep links across all 14 stores for any product.
- **Link Paste & Android Share Sheet**
  - Paste or share product URLs directly from Amazon.in, Flipkart, Blinkit, Zepto, etc. into **Check Price by Udit** to auto-extract the product name and compare prices.
- **30-Day Price Trend, Alerts & Wishlist**
  - Custom sparkline chart with lowest/average/highest stats and target-price line.
  - Persistent price drop alerts and saved wishlist stored locally via `shared_preferences`.

## Running Locally

```bash
flutter pub get
flutter test
flutter run
```

## Building Android APK

```bash
flutter build apk --release
```

The compiled APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

## Enabling Live Web Prices (Optional)

1. Sign up for a free key at [serpapi.com](https://serpapi.com).
2. Open **Check Price by Udit → Settings → Live Price API (SerpApi)**.
3. Paste your key, tap **Test Key**, and tap **Save Key**.
