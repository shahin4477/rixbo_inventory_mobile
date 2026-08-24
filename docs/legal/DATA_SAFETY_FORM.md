# Play Console — Data Safety Form Mapping

This is a working checklist for filling out **Play Console → App content → Data
safety**. It's based on what the app's code actually does (auth flow, camera
usage, backend calls to `app.rixbo.com`, no analytics/ads SDK present). Verify
against your actual backend behavior before submitting — this only covers what
the client app does; if your backend does anything additional (e.g. logs IP
addresses, runs analytics server-side), add that too.

## Does your app collect or share any of the required user data types?

**Yes** — the app collects data, transmits it to your own servers, and does
not share it with third parties for advertising.

## Data types to declare

| Category | Type | Collected? | Shared? | Why |
|---|---|---|---|---|
| Personal info | Name | ✅ Yes | ❌ No | Account registration (`_nameController` in register_page.dart) |
| Personal info | Email address | ✅ Yes | ❌ No | Login/registration, account identity |
| Personal info | User IDs | ✅ Yes | ❌ No | Auth/session tokens |
| Financial info | Purchase history | ✅ Yes (if using in-app purchases) | Shared with Google Play | `in_app_purchase` package — handled by Google Play Billing |
| Photos | Photos | ✅ Yes | ❌ No | Product photo capture/upload (`image_picker`) |
| Contacts | Contacts | ❌ No | — | Not accessed |
| App activity | App interactions | Optional — declare **No** unless your backend logs usage analytics | — | No analytics SDK found in the app (no Firebase/Sentry/etc.) |
| Location | Approximate/Precise location | ❌ No | — | `geolocator` dependency has been removed; not used anywhere in the app |
| Messages | — | ❌ No | — | Not applicable |
| Device or other IDs | Device ID | Check — `device_info_plus` is a dependency but currently unused in `lib/`. Declare **No** unless you confirm it's wired up server-side. | — | |

> **Business data note:** Customer/supplier/product/sales records you let your
> users enter (e.g., a customer's phone number) are transmitted to your
> backend. Google's Data Safety form is about data your app collects from the
> *end user of the app* (the shop owner/staff), but since this data includes
> personal information about other people (their customers) and is sent
> off-device, declare it under **Contact info → Phone number** and **Personal
> info → Name** as "collected" with purpose "App functionality."

## For each data type you mark "Collected"

You'll be asked:
1. **Is this data collected, shared, or both?** → Collected only (not shared
   with third parties), unless you use a third-party crash/analytics tool.
2. **Is collection required or optional?** → Required (name/email needed to
   create an account).
3. **Why is this data collected?** → Select **"App functionality"** for
   account data, product photos, and business records. Select
   **"Account management"** for name/email specifically.

## Security practices section

- **Data is encrypted in transit** → Yes, if `app.rixbo.com` is served over
  HTTPS (confirm your backend enforces TLS on all endpoints, not just some).
- **You can request data deletion** → Yes, if you provide a way for users to
  request account/data deletion (add a contact email or in-app option; Google
  requires this for accounts created in the app since late 2023 — an
  **account deletion** deep link or web form may be required in the Play
  Console "Account deletion" section, separate from Data Safety).
- **Data is encrypted at rest** → Confirm with whoever manages the
  `app.rixbo.com` database/infrastructure.

## Before you submit

1. Confirm with your backend/infra team whether the server logs anything not
   listed above (IP address, analytics, crash reports, server-side tracking).
2. Confirm whether `device_info_plus` is actually sent to the backend anywhere
   — if not, remove it as an unused dependency (like `geolocator`) to keep
   this form simple and accurate.
3. Fill in the **Account deletion** section in Play Console separately — since
   the app has user accounts, Google requires either an in-app deletion flow
   or a web URL where users can request deletion.
4. Re-check this table any time you add a new SDK (analytics, ads, crash
   reporting, push notifications) — those almost always add new data types.
