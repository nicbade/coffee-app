# Brewgoblin

SwiftUI app for iOS 18 and later. Review cups of coffee. Nearby cafés stay on the map.

## This step

Sign in with Apple, Google, or email. Sign out. Database schema.

The map, list, town search, and Brewgoblin colors stay. The café address list is the non-map alternative.

## Supabase config

The project URL and publishable client key live in `CoffeeApp/Config/SupabaseConfig.swift`.

## Database and Auth

1. Run `supabase/schema.sql` in the SQL editor if it is not already run.
2. Turn on the Apple provider. Add bundle ID `com.nicbade.coffeeapp` as an Apple client ID.
3. Turn on the Google provider. Add a Google client ID and secret. Add `https://<project>.supabase.co/auth/v1/callback` in the Google console. Add `brewgoblin://auth-callback` to Supabase Redirect URLs.
4. Keep the email provider on. Confirm email is on, so a new account must confirm the email before sign-in.

Signed-in users can read cafés and reviews. A signed-in user can edit only their own data.

## Open the app

Open `CoffeeApp.xcodeproj` in Xcode, pick an iPhone simulator or device, and run.

- The first screen offers Sign in with Apple, Sign in with Google, and Use email.
- After sign-in, allow location to see nearby cafés on the map and in the list.
- Deny location to search by town.
- Use Sign out to return to the sign-in screen.
