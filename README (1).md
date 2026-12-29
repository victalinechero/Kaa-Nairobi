# Kaa Nairobi

A short-stay finder for Nairobi. Guests say where they need to be, see the nearest areas and homes, and write to the host. "Kaa" is Swahili for "stay".

## What works now

- Ranks 13 areas and all listings by distance from 8 destinations, such as JKIA, Gigiri and Nairobi National Park
- Filters by price, guests, area and must-haves (Wi-Fi, backup power, water, parking, desk, lift or ground floor)
- Hosts create an account, then add, edit and remove their own listings
- Hosts add up to 5 photos. The site shrinks them and removes hidden location data
- You approve each new or edited listing before guests see it
- Guests get a ready-written message that opens in WhatsApp, plus a link to the home's Airbnb page if the host added one

## Files

- `index.html`: the site
- `config.js`: your database address and publishable key
- `supabase.sql`: creates the listings table and its security rules

## Run it

Open `index.html` in a browser. While `config.js` is empty, the site runs as a demo and saves listings in that browser only.

To put it online with GitHub Pages: **Settings > Pages > Deploy from a branch**, then choose `main` and `/ (root)`.

## Connect the shared database

1. Create a free project at https://supabase.com. Keep the database password private.
2. Open **SQL Editor**, paste everything in `supabase.sql`, and run it. This creates the listings table and the photo storage. It is safe to run again after an update.
3. In the project's API settings, copy the **project URL** and the **publishable key** (it starts with `sb_publishable_`) into `config.js`. Never use a key that starts with `sb_secret_`.
4. While testing, turn off **Confirm email** in the email sign-in settings under **Authentication**. Supabase's built-in email only reaches members of your own project team.
5. Commit `config.js` and reload the site.

To approve a listing, open **Table Editor > listings** and tick `approved`. Editing a listing sends it back for approval. Example homes disappear after the first approval.

## Before real hosts use it

- Set up an email service (custom SMTP) in Supabase and turn **Confirm email** back on.
- Add a "forgot password" page. There isn't one yet.
- Hosts' WhatsApp numbers are public. Publish a privacy notice, and check your duties under Kenya's Data Protection Act.
- Free Supabase projects pause after a week with little activity. You can resume them from the dashboard.
- There are no payments or identity checks. Approve only hosts you have checked.

## Next steps

1. An availability calendar
2. AI search, such as "quiet place near the UN with a desk, under KSh 8,000". This needs a small server function so the AI key stays private.

Independent project, not affiliated with Airbnb or WhatsApp.
