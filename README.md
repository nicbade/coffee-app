# Brewgoblin

SwiftUI app for iOS 18 and later. Review cups of coffee. Nearby cafés stay on the map.

## This step

Sign in with Apple, sign out, and the database schema.

The map, list, town search, and Brewgoblin colors stay.

## Supabase config

The project URL and publishable client key live in `CoffeeApp/Config/SupabaseConfig.swift`.

## Database

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the SQL editor.
3. Turn on the Apple provider under Authentication.
4. Add this app’s bundle ID, `com.nicbade.coffeeapp`, as an Apple client ID.

Signed-in users can read cafés and reviews. A signed-in user can edit only their own data.

## Open the app

Open `CoffeeApp.xcodeproj` in Xcode, pick an iPhone simulator or device, and run.

- The first screen is Sign in with Apple.
- After sign-in, allow location to see nearby cafés on the map and in the list.
- Deny location to search by town.
- Use Sign out to return to the sign-in screen.
