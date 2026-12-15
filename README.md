# CryptoTest

iOS app that shows Bitcoin's last 30 days from the [CoinGecko API](https://docs.coingecko.com/demo/reference/coins-id-market-chart): price, market cap and volume on a chart.

## Features

- Segmented control to switch between **Price**, **Market cap** and **Volume**. Each switch reloads the data.
- Line chart (Swift Charts) with compact axis labels.
- Loading, error and retry states, with errors mapped to user-facing messages (offline, not found, rate limited).

## Architecture

Clean Architecture with MVVM-C, split into local Swift packages:

```
CryptoTest (app)
 ├─ App/CompositionRoot     wires the dependencies
 └─ Packages/
     ├─ Core/Networking      generic HTTP layer (Endpoint, NetworkProvider)
     └─ CryptoFeatureFeature
          ├─ Domain          Coin, Price, CoinError, repository protocol, use case
          ├─ Data            DTOs, endpoints, repository implementation
          └─ Presentation    coordinator, view model, SwiftUI view
```

Flow: `View → ViewModel → GetCryptoFeatureUseCase → CryptoFeatureRepository → NetworkProvider → CoinGecko`.

- **Networking**: `URLSessionNetworkProvider` uses typed throws (`throws(NetworkError)`); an `HTTPClient` protocol makes it testable without the network.
- **Errors**: the Data layer maps `NetworkError` to the domain `CoinError`, so the UI never sees transport details.
- **Loading**: a single `.task(id:)` drives every load, so a new load (segment change or retry) cancels the previous one.

## Requirements

- Xcode 27 or later (the project uses the new project file format)
- iOS 18+
- Swift 6

## Setup

The API base URL lives in `Config/Shared.xcconfig`. The CoinGecko demo API key is kept out of git:

1. Get a free demo key from [CoinGecko](https://www.coingecko.com/en/api).
2. Create `Config/Secrets.xcconfig`:
   ```
   COINGECKO_API_KEY = your-key-here
   ```
3. Open `CryptoTest.xcodeproj` and run.

Without a key the app still sends requests, but CoinGecko may rate-limit them.

## Tests

Swift Testing, run per package:

```bash
cd Packages/Core && swift test
cd Packages/CryptoFeatureFeature && swift test
```
