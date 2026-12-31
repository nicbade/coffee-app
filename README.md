# Brewgoblin

SwiftUI app for iOS 18 and later. Review cups of coffee. Nearby cafés stay on the map.

## This step

After sign-in the app opens on Feed.

- Feed shows The Goblin Den and Recent brews from your own cup reviews.
- Explore is the nearby-café map and the café address list.
- Review opens the cup form and keeps the tab bar visible.
- Hoard still says badges and progress come later.
- Profile shows My reviews and Sign out.

The five tabs stay Feed, Explore, Review, Hoard, and Profile. Hoard keeps the treasure chest icon. The map, café address list, sign-in, cup reviews, and Brewgoblin colors stay. The café address list is the non-map alternative.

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

- Sign in. Feed opens on The Goblin Den.
- Allow location to see your city on the Feed chip. Deny location, then tap Find cafés to open Explore and town search.
- If you have no cups yet, Feed says the journal is empty. Open Explore, pick a café, then Review to add a cup.
- Return to Feed. Recent brews shows your real cups, not sample cards. Tap a card to see the café address.
- Log a cup opens Review. Explore cafés opens Explore. My journal opens Profile.
- Hoard is still the placeholder, with the treasure chest icon.
- Check the five tabs: Feed, Explore, Review, Hoard, Profile.
- Open Profile to view, edit, or delete your reviews, then Sign out.
