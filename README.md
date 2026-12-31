# AFTE Electronics Center

A responsive electronics product-catalogue website with a Supabase-backed admin area. The customer flow is catalogue → product details → WhatsApp enquiry (no online checkout/payment). The UI uses the requested navy / electric-blue / neon-lime palette.

## Included

- Customer homepage, catalogue search/filter/sort, product detail pages.
- WhatsApp product enquiry links (configure the store number first).
- Customer support ticket submission and phone-based reply lookup through a restricted database function.
- Customer reviews with admin approval before public display.
- Admin sign-in through Supabase Auth and an `admin_users` allow-list.
- Admin CRUD for products, categories, brands, discounts and homepage banner records; support replies/resolution; review approval/rejection/deletion.
- Discount activation/deactivation and start/end dates. Disabled or out-of-date discounts are not shown to customers.
- PostgreSQL schema and Row Level Security policies, including storage policies for the `product-images` bucket.

## 1. Create Supabase project

1. Create a new Supabase project.
2. Open **SQL Editor** and run `sql/schema.sql`.
3. In **Project Settings → API**, copy the Project URL and anon/public key.
4. Edit `assets/js/config.js` and replace `YOUR_SUPABASE_PROJECT_URL`, `YOUR_SUPABASE_ANON_KEY`, and `2519XXXXXXXX` with your actual values.
5. Never put the Supabase `service_role` key in browser JavaScript or commit it to GitHub.

## 2. Create the first administrator

1. In Supabase **Authentication → Users**, create the first admin user with a verified email and a strong password.
2. Copy that user's UUID.
3. Run this SQL after replacing the UUID and name:

```sql
insert into public.admin_users(id, full_name, role, active)
values ('PASTE_AUTH_USER_UUID_HERE', 'Store Owner', 'super_admin', true);
```

Only users in `admin_users` with `active=true` can enter the dashboard. Do not make public admin sign-up available.

## 3. Run locally

Because browser modules and Supabase work best from an HTTP origin, use a local static server (not `file://`). For example:

```bash
python -m http.server 8000
```

Open `http://localhost:8000`. Or deploy the folder to Vercel as a static site. No build command is required; output directory is the project root.

## 4. Configure WhatsApp

In `assets/js/config.js`, set `WHATSAPP_NUMBER` to the store's international number with digits only (country code included; no `+`, spaces or leading local zero). Example format: `2519XXXXXXXX`.

## 5. Upload product images

The SQL creates a public `product-images` bucket and admin-only upload policies. The current admin form accepts an image URL, so upload images to Supabase Storage (or another image host) and paste the resulting public URL in the product form. Do not paste private storage URLs.

## Database tables

`admin_users`, `categories`, `brands`, `products`, `discounts`, `reviews`, `support_messages`, `homepage_banners`, `activity_logs`.

## Important production notes

- The browser uses only the Supabase anon key; RLS is the security boundary. Keep RLS enabled.
- The first admin is provisioned manually. Admin role changes should be performed by a trusted super-admin; do not expose role assignment to anonymous users.
- Support reply lookup returns only records matching the submitted phone number. For stronger identity verification, add an OTP flow before exposing sensitive support replies.
- The current build is a product catalogue and enquiry system, not a checkout, order, payment, delivery, or sales-accounting platform.
- The schema includes role-aware policies. The supplied dashboard UI currently exposes the main management screens; role-specific screen hiding and a dedicated admin-user management screen can be added as a subsequent iteration.
- Add your real business contact details, policies, product photos, and store information before public launch.

## Brand

AFTE ELECTRONICS CENTER — Dark Navy `#001D2B`, Electric Blue `#0077B6`, Deep Blue `#003B63`, Neon Lime `#B8F52A`, White `#FFFFFF`.
