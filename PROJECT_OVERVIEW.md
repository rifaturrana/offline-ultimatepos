# UltimatePOS - Project Overview

> **Comprehensive documentation of the UltimatePOS codebase architecture, features, and structure**

---

## 📋 Executive Summary

**UltimatePOS** is a full-featured **Point of Sale (POS) and Inventory Management System** built on **Laravel 9.x** with a modular architecture. It's a multi-tenant SaaS platform designed for retail, restaurant, and wholesale businesses with subscription-based licensing managed through a Superadmin panel.

| Property | Details |
|----------|---------|
| **Framework** | Laravel 9.51+ (PHP 8.0+) |
| **Architecture** | Modular (nwidart/laravel-modules) |
| **Database** | MySQL/MariaDB (200+ migrations) |
| **Authentication** | Laravel Passport (OAuth2) + Session-based |
| **Authorization** | spatie/laravel-permission (RBAC) |
| **Frontend** | Blade templates + jQuery/DataTables + Chart.js |
| **Deployment** | Single-tenant or Multi-tenant (Superadmin) |

---

## 🏗️ Architecture Overview

### High-Level Structure

```
UltimatePOS/
├── app/                          # Core application (shared across tenants)
│   ├── Http/Controllers/         # 60+ Controllers (SellPos: 134KB, Report: 200KB, Product: 109KB)
│   ├── Models/                   # 50+ Eloquent Models
│   ├── Events/Listeners/         # Event-driven architecture
│   ├── Utils/                    # Business logic services
│   ├── Exceptions/Rules/         # Custom validation & error handling
│   └── Providers/                # Service providers
├── Modules/
│   └── Superadmin/               # Multi-tenant management module
│       ├── Entities/             # Package, Subscription, Business, Coupon
│       ├── Http/Controllers/     # 14 Controllers (Subscription: 35KB)
│       ├── Routes/web.php        # Superadmin + Public subscription routes
│       └── Resources/views/      # Superadmin panel views
├── config/                       # 30+ configuration files
├── database/
│   ├── migrations/               # 200+ migrations (2014-2026)
│   └── seeders/                  # Default data seeders
├── resources/
│   ├── views/                    # 60+ view directories (Blade templates)
│   ├── lang/                     # Multi-language support
│   └── js/sass/                  # Frontend assets
├── routes/
│   ├── web.php                   # Main web routes (35KB)
│   ├── api.php                   # API routes
│   └── install_r.php             # Installation routes
└── tests/                        # PHPUnit tests
```

### Module System (nwidart/laravel-modules)

The **Superadmin** module is the only custom module, handling:
- **Multi-tenancy**: Business registration, activation, suspension
- **Subscription Management**: Packages, coupons, payment gateways (Stripe, PayPal, Razorpay, Pesapal, Paystack, Flutterwave, MyFatoorah)
- **Communicator**: Broadcast messages to all tenants
- **Frontend Pages**: Marketing pages (pricing, landing)

---

## 🗄️ Database Schema (Key Tables)

### Core Business Tables
| Table | Purpose |
|-------|---------|
| `business` | Tenant configuration (settings, GST, POS, currencies) |
| `business_locations` | Multi-location support per business |
| `users` | Staff/users with role-based permissions |
| `roles` / `permissions` | RBAC via spatie/laravel-permission |

### Product & Inventory
| Table | Purpose |
|-------|---------|
| `products` | Core products (single, variable, combo, service) |
| `variations` / `variation_templates` | Product variants (size, color, etc.) |
| `variation_location_details` | Stock per location per variation |
| `categories` / `brands` / `units` | Product organization |
| `product_racks` | Physical shelf locations |

### Transactions (Unified Model)
| Table | Purpose |
|-------|---------|
| `transactions` | **Unified table** for sales, purchases, transfers, adjustments, expenses, bookings |
| `transaction_sell_lines` | Sale line items |
| `purchase_lines` | Purchase line items |
| `transaction_payments` | Payment records (multi-tender) |
| `stock_transfers` | Inter-location transfers |

### Accounting & Finance
| Table | Purpose |
|-------|---------|
| `accounts` / `account_types` | Chart of accounts |
| `account_transactions` | Double-entry ledger |
| `contacts` | Customers & Suppliers (unified) |
| `customer_groups` | Customer segmentation |

### Restaurant Module
| Table | Purpose |
|-------|---------|
| `res_tables` | Table management |
| `bookings` | Reservations |
| `service_staff` | Waiter/service tracking |

### Superadmin (Multi-tenant)
| Table | Purpose |
|-------|---------|
| `packages` | Subscription plans |
| `subscriptions` | Tenant subscriptions |
| `coupons` | Discount codes |

---

## ⚙️ Core Features

### 1. **Point of Sale (POS)**
- **SellPosController** (134KB) - Full-featured POS screen
- Touch-friendly interface, barcode scanning
- Multiple payment methods (cash, card, mobile money, custom)
- Hold/recall orders, suspended sales
- Customer-facing display support
- Kitchen Order Ticket (KOT) printing
- Weighing scale integration

### 2. **Inventory Management**
- **ProductController** (109KB) - CRUD + variations + modifiers
- Multi-location stock tracking
- Stock transfers between locations
- Stock adjustments (waste, damage, count)
- Opening stock import (CSV/Excel)
- Product expiry & lot tracking
- Product racks/shelves

### 3. **Purchasing & Suppliers**
- **PurchaseController** (66KB) - Purchase orders, receiving
- **PurchaseReturnController** (20KB) - Return to supplier
- **PurchaseRequisitionController** (19KB) - Internal requisitions
- Supplier management, credit terms

### 4. **Sales & Customers**
- **SellController** (94KB) - Invoicing, quotations, drafts
- **SellReturnController** (31KB) - Returns & refunds
- **ContactController** (77KB) - Unified Customer/Supplier management
- Customer groups, credit limits, reward points
- Sales commission agents

### 5. **Reporting & Analytics**
- **ReportController** (200KB) - 30+ reports
  - Sales, Purchase, Stock, Payment, Tax (GST/VAT)
  - Profit/Loss, Customer/Supplier ledger
  - Register/Z-reports, Shift reports
  - Charts via consoletvs/charts

### 6. **Accounting**
- Double-entry accounting (AccountController 58KB)
- Chart of accounts, journal entries
- Payment accounts (bank, cash, mobile money)
- Transaction payment allocation

### 7. **Restaurant Module**
- Table management, floor plans
- Table bookings/reservations
- Kitchen display system (KDS)
- Service staff tracking & tips
- Modifier support (add-ons, cooking instructions)

### 8. **Multi-Language & Localization**
- 10+ languages in `resources/lang/`
- RTL support
- Currency formatting per business
- Date/time formats per business

### 9. **Import/Export**
- Products, Sales, Purchases, Opening Stock via Excel/CSV
- maatwebsite/excel integration
- Barcode generation & printing (milon/barcode)

### 10. **Notifications & Communication**
- Email, SMS, WhatsApp (Twilio, etc.)
- Notification templates per event
- Scheduled/recurring invoices
- Activity logging (spatie/laravel-activitylog)

---

## 🔐 Authentication & Authorization

### Authentication
- **Laravel Passport** (OAuth2) for API tokens
- Session-based web authentication
- Password reset, email verification
- **Two-factor** ready (service staff PIN)

### Authorization (spatie/laravel-permission)
- **Roles**: Admin, Cashier, Manager, Waiter, etc. (customizable)
- **Permissions**: Granular (view_sales, create_purchase, manage_users, etc.)
- **Location-based**: Restrict users to specific business locations
- **Contact access**: Limit to assigned customers only

---

## 💳 Payment Gateway Integrations (Superadmin)

| Gateway | Status | Use Case |
|---------|--------|----------|
| **Stripe** | ✅ | International cards |
| **PayPal** | ✅ (Standard + Express) | International |
| **Razorpay** | ✅ | India |
| **Pesapal** | ✅ | Kenya/East Africa |
| **Paystack** | ✅ | Nigeria/West Africa |
| **Flutterwave** | ✅ | Africa |
| **MyFatoorah** | ✅ | Middle East (Kuwait, KSA, etc.) |

---

## 📦 Key Dependencies (composer.json)

### Core Framework
- `laravel/framework` ^9.51
- `nwidart/laravel-modules` ^9.0
- `laravel/passport` 11.6.1

### Authorization & Auth
- `spatie/laravel-permission` ^5.5
- `laravel/ui` 4.x

### Business Features
- `yajra/laravel-datatables-oracle` ^9.19 (server-side tables)
- `maatwebsite/excel` ^3.1.8 (import/export)
- `barryvdh/laravel-dompdf` ^2.0 (PDF generation)
- `mpdf/mpdf` ^8.1 (advanced PDF)
- `milon/barcode` ^9.0 (barcode generation)
- `consoletvs/charts` ^6.5 (charts)

### Integrations
- `openai-php/laravel` ^0.4.1 (AI assistance)
- `automattic/woocommerce` ^3.0 (WooCommerce sync)
- `guzzlehttp/guzzle` ^7.2 (HTTP client)
- `pusher/pusher-php-server` ^5.0 (realtime)

### Utilities
- `spatie/laravel-activitylog` ^4.4
- `spatie/laravel-backup` ^8.0
- `spatie/flysystem-dropbox` ^2.0
- `league/flysystem-aws-s3-v3` ^3.0
- `giggsey/libphonenumber-for-php` ^8.12
- `knox/pesapal` 1.5

### Dev Tools
- `barryvdh/laravel-debugbar` ^3.6
- `knuckleswtf/scribe` ^4.14 (API docs)
- `phpunit/phpunit` ^9.5

---

## 🛣️ Routing Structure

### Main Application (web.php - 35KB)
```
/                                    → Dashboard
/login, /register                    → Auth
/business/*                          → Business settings
/location/*                          → Location management
/product/*                           → Products & variations
/sell/*                              → POS & Sales
/sell-pos                            → POS Screen
/purchase/*                          → Purchases
/contact/*                           → Customers/Suppliers
/report/*                            → Reports
/expense/*                           → Expenses
/stock-transfer/*                    → Transfers
/stock-adjustment/*                  → Adjustments
/account/*                           → Accounting
/restaurant/*                        → Restaurant module
/user/*                              → User management
/role/*                              → Roles & permissions
/tax-rate/*, /tax-group/*            → Tax management
/discount/*                          → Discounts
/backup, /import-*, /barcode         → Utilities
```

### API Routes (api.php)
```
/api/v1/products
/api/v1/contacts
/api/v1/sell
/api/v1/purchase
... (RESTful resources)
```

### Superadmin Routes
```
/superadmin/                         → Superadmin dashboard
/superadmin/business                 → Tenant management
/superadmin/packages                 → Subscription plans
/superadmin/subscriptions            → Tenant subscriptions
/superadmin/coupons                  → Coupon codes
/superadmin/communicator             → Broadcast messages
/pricing                             → Public pricing page
/subscription/*                      → Public subscription flow
```

---

## 🎨 Frontend Architecture

### Technology Stack
- **Blade Templates** - Server-side rendering
- **jQuery 3.x** + **Bootstrap 4/5** - UI interactions
- **DataTables** (yajra) - Server-side data grids
- **Select2, DatePicker, TimePicker** - Form controls
- **Chart.js** (via consoletvs/charts) - Dashboards
- **SweetAlert2** - Modals/confirmations

### View Organization
```
resources/views/
├── layouts/                 # Master layouts (app, pos, print)
├── components/              # Reusable Blade components
├── home/                    # Dashboard widgets
├── sell_pos/                # POS screen (critical)
├── product/                 # Product management
├── sell/                    # Sales invoicing
├── purchase/                # Purchasing
├── contact/                 # Customer/Supplier
├── report/                  # Reports
├── restaurant/              # Restaurant views
├── account/                 # Accounting
└── auth/                    # Login/Register
```

### Asset Compilation
- **Laravel Mix** (webpack.mix.js in Superadmin module)
- Compiles JS/SASS to `public/`

---

## 🔄 Event-Driven Architecture

### Key Events
- `TransactionCreated` → Stock deduction, accounting entries
- `StockUpdated` → Reorder alerts, webhook triggers
- `ContactCreated` → Welcome notifications
- `PaymentReceived` → Invoice allocation, receipts

### Listeners (app/Listeners/)
- Update variation location details
- Send notifications (email/SMS/WhatsApp)
- Generate PDF invoices
- Sync with WooCommerce
- Update dashboard caches

---

## 🛠️ Development & Deployment

### Environment Setup
```bash
# Requirements
PHP 8.0+
Composer
Node.js + NPM (for assets)
MySQL 5.7+ / MariaDB 10.2+

# Install
composer install
npm install && npm run prod
cp .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan passport:install
php artisan storage:link
```

### Key Artisan Commands
```bash
php artisan module:list                # List modules
php artisan module:make Superadmin     # Create module
php artisan backup:run                 # Spatie backup
php artisan activitylog:clean          # Clean activity log
php artisan telescope:prune            # Debug cleanup
```

### Testing
```bash
./vendor/bin/phpunit                   # Run tests
php artisan test                       # Laravel test runner
```

### Superadmin Installation
```
/superadmin/install                    → Setup multi-tenancy
/superadmin/install/update             → Update tenant databases
```

---

## 📈 Business Logic Highlights

### Transaction Types (transactions.type)
| Type | Description |
|------|-------------|
| `sell` | Retail sale |
| `purchase` | Buy from supplier |
| `stock_transfer` | Move between locations |
| `stock_adjustment` | Waste/count/damage |
| `expense` | Business expense |
| `sell_return` | Customer return |
| `purchase_return` | Supplier return |
| `booking` | Restaurant reservation |
| `quotation` | Quote/estimate |
| `draft` | Saved draft |

### Product Types (products.type)
| Type | Description |
|------|-------------|
| `single` | Simple product |
| `variable` | Has variations (size/color) |
| `combo` | Bundle of products |
| `service` | Non-inventory service |
| `modifier` | Add-on for restaurant |

### Tax System
- **Inclusive/Exclusive** per business
- **Group taxes** (CGST+SGST, VAT+Service Tax)
- **Location-based** tax rates
- **GST India** / **VAT** / **Custom** reports

---

## 🚀 Multi-Tenant (Superadmin) Flow

```
1. Superadmin creates Package (pricing, features, duration)
2. Customer visits /pricing → selects package
3. Customer registers → /subscription/{id}/register-pay
4. Payment via gateway → /subscription/confirm
5. Superadmin approves/activates → Business created
6. Tenant accesses /login → isolated database prefix
7. Superadmin manages via /superadmin/business
```

### Tenant Isolation
- **Shared database, prefixed tables** (default)
- Each business gets `business_id` foreign key on all tables
- Superadmin can toggle business active/inactive
- Separate storage, backup per tenant

---

## 📝 Configuration Files (config/)

| File | Purpose |
|------|---------|
| `app.php` | Core app config |
| `auth.php` | Guards, providers, passwords |
| `permission.php` | Spatie permission config |
| `datatables.php` | Yajra DataTables |
| `backup.php` | Spatie backup schedules |
| `activitylog.php` | Activity logging |
| `cors.php` | API CORS |
| `filesystems.php` | S3, Dropbox, Local disks |
| `paypal.php`, `razorpay.php`, etc. | Payment gateways |

---

## 🧪 Testing Structure

```
tests/
├── Feature/           # Integration tests
│   ├── AuthTest.php
│   ├── ProductTest.php
│   ├── SellTest.php
│   └── ...
└── Unit/              # Unit tests
    └── ...
```

---

## 🔮 Extension Points for New Features

### Adding a New Module
1. `php artisan module:make ModuleName`
2. Define Entities, Controllers, Routes, Views
3. Register in `modules_statuses.json`
4. Add migrations, seeders
5. Update Superadmin packages if billable

### Adding a Payment Gateway
1. Add credentials to `.env` + `config/payment.php`
2. Create Controller in `Modules/Superadmin/Http/Controllers/`
3. Add routes in `Modules/Superadmin/Routes/web.php`
4. Implement `pay()`, `confirm()`, `callback()` methods
5. Add gateway to Package features

### Adding a Report
1. Create method in `ReportController`
2. Add route in `routes/web.php`
3. Create view in `resources/views/report/`
4. Add permission in seeder
5. Add to sidebar menu

### Adding POS Feature
1. Modify `SellPosController` (main POS logic)
2. Update `resources/views/sell_pos/`
3. Add JavaScript in `resources/js/sell_pos.js`
4. Add backend endpoints in `SellController`/`TransactionPaymentController`

---

## 📌 Known Technical Debt / Considerations

| Area | Notes |
|------|-------|
| **Laravel Version** | On 9.x (EOL Feb 2024) → Plan upgrade to 10.x/11.x |
| **Large Controllers** | `SellPosController` 134KB, `ReportController` 200KB, `ProductController` 109KB → Consider splitting |
| **JavaScript** | jQuery-heavy, no modern build (Vite) → Consider gradual Vue/React migration |
| **Tests** | Limited coverage → Expand test suite |
| **API** | No formal API versioning → Add if external integrations needed |
| **Real-time** | Pusher configured but limited usage → Expand for KDS, live dashboard |

---

## 📂 File Size Reference (Largest Files)

| File | Size | Purpose |
|------|------|---------|
| `app/Http/Controllers/ReportController.php` | 200KB | 30+ reports |
| `app/Http/Controllers/SellPosController.php` | 134KB | POS screen logic |
| `app/Http/Controllers/ProductController.php` | 109KB | Product management |
| `app/Http/Controllers/SellController.php` | 94KB | Sales invoicing |
| `app/Http/Controllers/ContactController.php` | 77KB | Customer/Supplier |
| `app/Http/Controllers/PurchaseController.php` | 66KB | Purchasing |
| `Modules/Superadmin/Http/Controllers/SubscriptionController.php` | 35KB | Subscription flow |
| `routes/web.php` | 35KB | Main routes |

---

## 🎯 Summary for Feature Development

**UltimatePOS is a mature, feature-complete POS system** with:
- ✅ Multi-tenant SaaS ready (Superadmin)
- ✅ Comprehensive retail + restaurant features
- ✅ 7+ payment gateways integrated
- ✅ Robust RBAC & multi-location
- ✅ Accounting & reporting built-in
- ⚠️ Laravel 9.x (needs upgrade)
- ⚠️ Large controllers (refactoring opportunity)
- ⚠️ Legacy frontend (jQuery/Blade)

**Best approach for new features**: Follow existing patterns — create focused controllers, use service classes in `Utils/`, leverage Events/Listeners for side effects, and maintain the unified `transactions` table pattern.

---

*Generated: 2026-12-14 | Project: UltimatePOS | Framework: Laravel 9.x*