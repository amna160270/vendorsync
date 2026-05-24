<<<<<<< HEAD
# VendorSync

VendorSync is a multi-vendor marketplace built with **Flutter** and **Supabase**. Customers browse shops, add items to a cart, and check out. Vendors manage products, orders, and in-store POS sales. Admins approve vendors, adjust commissions, and review platform metrics.

## Features

| Role | Capabilities |
|------|----------------|
| **Customer** | Browse active vendors & products, cart, checkout with shipping & payment |
| **Vendor** | Product CRUD with image upload, order fulfillment, POS (online + offline sync) |
| **Admin** | Vendor approval/suspension, commission rates, payout workflow (UI + wallet balance) |

Backend data lives in Supabase (PostgreSQL, Auth, Storage). Stock is enforced in SQL triggers—orders cannot reduce inventory below zero.

## Tech stack

- Flutter 3.x, Provider
- [supabase_flutter](https://pub.dev/packages/supabase_flutter)
- [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) for local configuration
- Supabase: Auth, Postgres, Row Level Security, Storage (`product-images` bucket)

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (SDK ^3.9.2)
- A [Supabase](https://supabase.com) project
- Supabase CLI (optional, for applying migrations)

## Setup

### 1. Clone and install dependencies

```bash
cd vendorsync
flutter pub get
```

### 2. Environment variables

Copy the example env file and add your project credentials from **Supabase Dashboard → Project Settings → API**:

```bash
cp .env.example .env
```

Edit `.env`:

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_anon_public_key
```

> Use only the **anon (public)** key in the app. Never commit `.env` or expose the `service_role` key.

### 3. Database schema

Apply the base schema and migrations in order (SQL Editor or Supabase CLI):

1. `supabase/schema.sql` — tables, RLS, triggers, storage policies
2. `supabase/migrations/*.sql` — incremental updates (products fields, orders, POS, images, stock validation)

Key tables: `profiles`, `vendors`, `products`, `cart_items`, `orders`, `order_items`, `pos_sales`, `pos_sale_items`.

### 4. Auth & vendor onboarding

- Sign-up creates a `profiles` row (via `handle_new_user` trigger).
- **Vendor** registration collects shop name and category, then inserts a `vendors` row with `status = pending`.
- Admins set vendors to `active` before they appear on the customer marketplace.

### 5. Run the app

```bash
flutter run
```

## Project structure

```
lib/
  config/          # Supabase config (.env)
  core/            # Theme, routing, errors
  models/          # Data models
  providers/       # Auth, catalog, cart, orders, vendors, POS
  screens/         # UI by role
  services/        # Supabase API wrappers
  widgets/         # Shared UI components
supabase/
  schema.sql       # Full schema reference
  migrations/      # Ordered SQL migrations
```

## Stock & checkout

- Client-side validation runs before order creation.
- Postgres triggers `decrement_product_stock_on_order_item` and `decrement_product_stock_on_pos_item` raise an error if `quantity > stock` (no silent clamp to zero).
- Failed checkouts roll back partially created orders and show a clear message; cart and catalog refresh.

## Storage

Product images upload to the `product-images` bucket at `{vendorId}/{productId}.ext`. Configure policies via `20250527_product_images_storage.sql`.

## Demo roles

Register accounts with role **customer**, **vendor**, or **admin** on the sign-up screen. Vendor shops require admin approval (`pending` → `active`).

## License

Private project — not published to pub.dev (`publish_to: 'none'`).
=======
# vendorsync
VendorSync is a multi-vendor marketplace &amp; cloud-based POS system built with Flutter and Supabase. It enables vendors to manage online and offline sales with real-time inventory synchronization, secure checkout, role-based dashboards, order tracking, product management, and integrated POS functionality.
>>>>>>> f6c2791da0d127e87d253229c5cb7aa2184a27f8
