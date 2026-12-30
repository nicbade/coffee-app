# Brewgoblin

SwiftUI app for iOS 18 and later. Review cups of coffee. Nearby cafés stay on the map.

## This step

Add, view, edit, and delete your own cup reviews. A review has a café, drink, 1 to 5 beans, flavor tags, photo, and note.

The map, café address list, sign-in, and Brewgoblin colors stay. The café address list is the non-map alternative.

## Supabase config

The project URL and publishable client key live in `CoffeeApp/Config/SupabaseConfig.swift`.

## Database and Auth

1. Run `supabase/schema.sql` in the SQL editor if it is not already run.
2. Run `supabase/reviews.sql` in the SQL editor. This adds the café MapKit place identifier and the review photo bucket.
3. Turn on the Apple provider. Add bundle ID `com.nicbade.coffeeapp` as an Apple client ID.
4. Turn on the Google provider. Add a Google client ID and secret. Add `https://<project>.supabase.co/auth/v1/callback` in the Google console. Add `brewgoblin://auth-callback` to Supabase Redirect URLs.
5. Keep the email provider on. Confirm email is on, so a new account must confirm the email before sign-in.

Signed-in users can read cafés and reviews. A signed-in user can edit only their own data.

## Open the app

Open `CoffeeApp.xcodeproj` in Xcode, pick an iPhone simulator or device, and run.

- Sign in.
- Allow location to see nearby cafés on the map and in the list.
- Deny location to search by town.
- Pick a café, then tap Review this cup. Fill drink, beans, and a note, then save.
- Open My reviews to view, edit, or delete your reviews.
- Use Sign out to return to the sign-in screen.
