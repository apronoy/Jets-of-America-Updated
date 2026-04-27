# Search Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         HOME SCREEN                              │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │              HomeTabBar (Search Form)                   │    │
│  │                                                          │    │
│  │  From: [Vancouver Intl (CYVR)]                          │    │
│  │  To: [Calgary International (CYYC)]                     │    │
│  │  Passengers: [12]                                        │    │
│  │  Date: [25/05/2026]                                      │    │
│  │                                                          │    │
│  │  ┌──────────────────────────────────────┐               │    │
│  │  │     🔍 Search Flights                │  ◄── Click    │    │
│  │  └──────────────────────────────────────┘               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  [Default Aircraft Cards - Gulfstream, etc.]                    │
└─────────────────────────────────────────────────────────────────┘
                            │
                            │ 1. searchAircraftAvailability()
                            │ 2. Get.toNamed('/allAircraft')
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API CALL                                    │
│                                                                  │
│  URL: https://api.aviapages.com/v3/availabilities/              │
│  Params:                                                         │
│    - dep_airport_code_in=CYVR                                   │
│    - arr_airport_code_in=CYYC                                   │
│    - from_date_utc=2026-05-25T00:00                            │
│    - to_date_utc=2026-05-25T00:00                              │
│                                                                  │
│  Response: [                                                     │
│    {                                                             │
│      "aircraft_type": "Challenger 604",                         │
│      "price": 8900.0,                                           │
│      "currency_code": "CAD",                                    │
│      "comment": "12 PAX",                                       │
│      "dep_airport": {...},                                      │
│      "arr_airport": {...}                                       │
│    }                                                             │
│  ]                                                               │
└─────────────────────────────────────────────────────────────────┘
                            │
                            │ Store in homeController.searchResults
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                    ALL AIRCRAFT PAGE                             │
│                                                                  │
│  [Search Bar with Filter Icon]                                  │
│                                                                  │
│  📊 1 Aircraft found                                             │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ┌──────────────┐                                      │    │
│  │  │   [Image]    │  Challenger 604                      │    │
│  │  │              │  Vancouver → Calgary                 │    │
│  │  └──────────────┘                                      │    │
│  │                                                          │    │
│  │  Capacity: 12 person  Range: 7500 km  Speed: 700 km/h  │    │
│  │                                                          │    │
│  │  From                              ┌──────────────────┐ │    │
│  │  $8900 CAD                         │ View Details  →  │ │    │
│  │                                    └──────────────────┘ │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Component Interaction

```
HomeTabBar (Search Form)
    │
    ├─► HomeControler.searchAircraftAvailability()
    │       │
    │       ├─► Extract ICAO codes from airport selections
    │       ├─► Format dates to API format
    │       ├─► Make HTTP GET request to API
    │       ├─► Parse JSON response
    │       ├─► Filter by passenger capacity
    │       └─► Store in searchResults (Observable)
    │
    └─► Get.toNamed('/allAircraft')
            │
            ▼
        AllAircraft Page
            │
            ├─► Obx() watches homeController.searchResults
            │
            ├─► If isSearching → Show Loading Spinner
            │
            ├─► If searchResults.isNotEmpty
            │       └─► Map results to AllAircraftCard widgets
            │           with aircraftData parameter
            │
            └─► If searchResults.isEmpty
                    └─► Show default demo aircraft cards
```

## Data Flow

```
User Input (Form)
    ↓
HomeControler
    ↓
API Request
    ↓
JSON Response
    ↓
AircraftAvailability Model
    ↓
searchResults (Observable List)
    ↓
AllAircraft Page (Obx)
    ↓
AllAircraftCard Widget
    ↓
Display to User
```
