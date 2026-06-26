# Flutter Goong Map Integration 

A Flutter application demonstrating how to integrate map services using MapLibre and the Goong API. This project includes features such as current location tracking, place search with autocomplete, and drawing routes between locations.

## Features
* **Interactive Map**: Display high-quality map tiles using Goong Map.
* **Location Tracking**: Get the user's current GPS location and display it on the map.
* **Place Search**: Search for addresses using the **Goong AutoComplete API**.
* **Geocoding**: Convert selected addresses into exact geographic coordinates (Latitude, Longitude) via the **Goong Place Detail API**.
* **Routing & Directions**: Calculate distance, travel time, and draw a route (Polyline) between a start and destination using the **Goong Direction API**.
* **Custom Polyline Decoding**: Encoded polyline strings are decoded algorithmically within the app using bitwise operations without relying on external routing libraries.

## Tech Stack
* **Framework:** Flutter / Dart
* **Map SDK:** maplibre_gl
* **Location:** geolocator
* **Network:** http (REST API)

## How to Run
1. Clone the repository:
   ```bash
   git clone https://github.com/YourUsername/flutter-goong-map-integration.git
