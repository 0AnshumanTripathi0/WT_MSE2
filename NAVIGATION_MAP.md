# App Navigation & Routing Map

## Entry flow
`main.dart` -> `TripPlannerApp` -> `RootGate`

## Root gate
- Logged out -> `LoginPage`
- Logged in -> `HomeShell`

## Bottom navigation
`HomeShell`
- Trips -> `HomePage`
- Bookings -> `BookingsPage`
- Profile -> `ProfilePage`

## Trips flow
`HomePage`
- search/filter trips
- open a trip card -> `TripDetailsPage`
- create trip -> `AddTripSheet`

## Trip details flow
`TripDetailsPage`
- Itinerary section
- Maps & places section
- Packing checklist section
- Reminders section
- Collaboration section
- Book trip -> `CheckoutPage`

## Data persistence
- Trips: `shared_preferences`
- Bookings: `shared_preferences`
- Auth session: `shared_preferences`

## Feature modules
- `features/itinerary`
- `features/maps`
- `features/checklist`
- `features/reminders`
- `features/collaboration`
