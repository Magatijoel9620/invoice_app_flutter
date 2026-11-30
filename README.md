# 🧾 InvoiceEasy V3.0 — Professional Invoicing. Simpler Business Management.

<p align="center">
  <img src="assets/invoiceeasy_banner.gif" alt="InvoiceEasy — Professional Invoicing" width="100%">
</p>

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=23&pause=1200&color=0F766E&center=true&vCenter=true&width=800&lines=Create+Invoices.+Manage+Your+Business.;Work+Offline.+Sync+When+Connected.;Simpler+Business+Management+Starts+Here." alt="InvoiceEasy animated introduction" />
</p>

<p align="center">
  **Create invoices. Manage customers. Track sales. Stay in control.**
  <br/>
  A modern, offline-first business invoicing and management application built for entrepreneurs, freelancers, retailers, consultants, and growing businesses.
</p>

<p align="center">
  <a href="https://invoiceeasy.hempongroup.co.ke/">
    <img src="https://img.shields.io/badge/🌐_Explore_InvoiceEasy-Visit_Product_Page-0F766E?style=for-the-badge&labelColor=111111" alt="Explore InvoiceEasy" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-3.0-0F766E?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Flutter-Cross_Platform-02569B?style=for-the-badge&logo=flutter" />
  <img src="https://img.shields.io/badge/Offline--First-Architecture-228B22?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Supabase-Cloud_Sync-3FCF8E?style=for-the-badge&logo=supabase" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Architecture-Local_First-0F766E?style=flat-square" />
  <img src="https://img.shields.io/badge/Security-Account_Scoped-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Platforms-5-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/Subscription-KSh_200%2Fmonth-orange?style=flat-square" />
</p>

---

## ✨ Overview

**InvoiceEasy** is a cross-platform invoicing and business management application designed to simplify everyday business operations.

Running a business should not mean spending hours preparing invoices, tracking payments, organising customer records, or maintaining disconnected business information.

InvoiceEasy brings essential business workflows together in one accessible workspace.

From creating professional invoices to managing customers, products, transactions, and reports, the application helps business owners maintain control over their operations.

V3.0 introduces a stronger cloud-connected foundation while preserving the application's offline-first operating model.

**The central idea:**

Work locally. Stay productive. Synchronise when connected.

## 🌟 Core Features

### 🧾 Professional Invoicing

Create and manage professional business invoices without complicated workflows.

- Create and organise invoices.
- Maintain invoice records.
- Manage business invoicing information.
- Export and share business documents.

### 👥 Customer Management

Keep customer information organised and accessible.

- Maintain customer records.
- Access customer information.
- Associate business activity with customer records.

### 📦 Products & Services

Organise the products and services offered by your business.

- Maintain product records.
- Manage service information.
- Keep business offerings organised.

### 💰 Business Transactions

Maintain visibility over everyday business activity.

- Track transactions and payments.
- Keep business records organised.
- Access relevant financial information.

### 📊 Business Reports

Get a clearer picture of business activity.

- Review business performance.
- Access business reports.
- Export relevant business information.

### 📄 Document Management

Make business information easier to access and share.

- Export business documents.
- Share supported business records.
- Maintain organised documentation.

## 🚀 What's New in V3.0?

V3.0 brings together the established InvoiceEasy experience with a stronger cloud-connected, account-scoped architecture.

Three major capabilities define this release.

### 📵 1. Offline-First Productivity

Your business should not stop because your internet connection does.

InvoiceEasy uses local-first data management, allowing the application to continue working with business records when connectivity is unavailable.

**Offline capabilities:**

- Local business data storage.
- Local-first data mutations.
- Persistent pending-operation queue.
- Continued access to working business records.
- Automatic synchronisation when connectivity returns.
- Manual synchronisation.
- Synchronisation status visibility.
- Retry handling for temporary failures.

### ☁️ 2. Connected Cloud Workspace

Supabase integration introduces authenticated cloud accounts and account-scoped business data.

**Cloud account capabilities:**

- Email and password authentication.
- Persistent login sessions.
- Business profile synchronisation.
- Customer synchronisation.
- Product synchronisation.
- Invoice synchronisation.
- Password recovery.
- Account management.
- Cloud account deletion.

### 🔄 3. Intelligent Synchronisation

A persistent synchronisation queue coordinates local and cloud operations.

The synchronisation architecture supports:

- Pending-operation tracking.
- Automatic synchronisation.
- Manual synchronisation.
- Transient failure retries.
- Timestamp-based conflict resolution.
- Cloud deletion records (tombstones).
- First-login local/cloud initialisation.
- Exponential retry and backoff.
- Failed-operation visibility.

<box>
  <title size="lg">How synchronisation works</title>
  <list connector="solid" marker="number" gap={2}>
    <list-item>
      **Work locally**

      Business changes are written to local storage.
    </list-item>
    <list-item>
      **Queue pending operations**

      Mutations and retry metadata are persisted.
    </list-item>
    <list-item>
      **Detect connectivity**

      The application checks actual network reachability.
    </list-item>
    <list-item>
      **Synchronise with Supabase**

      Pending changes are pushed and cloud records are retrieved.
    </list-item>
    <list-item>
      **Resolve and report**

      Conflict handling and synchronisation status keep the workspace informed.
    </list-item>
  </list>
</box>

## 🔐 Security & Account Architecture

InvoiceEasy follows a deliberately simple ownership model:

<box border radius="lg" padding={3} gap={2}>
  <title size="2xl" color="success" textAlign="center">1 User → 1 Business</title>
  <text color="secondary" textAlign="center" size="sm">One authenticated account owns one business workspace.</text>
</box>

Business data belongs to the authenticated account.

The V3.0 security architecture incorporates:

- Supabase authentication.
- Account-scoped cloud records.
- PostgreSQL Row Level Security (RLS).
- Ownership-based data access.
- Secure server-side account operations.
- Cloud account deletion through Supabase Edge Functions.

The Flutter client cannot independently grant itself subscription access.

## 💼 Designed for Everyday Business Operations

| Business need | InvoiceEasy solution |
|---|---|
| Preparing invoices | Professional invoice creation |
| Managing customers | Organised customer records |
| Managing products | Product and service records |
| Tracking business activity | Transactions and reports |
| Working without internet | Local-first data storage |
| Accessing cloud data | Authenticated synchronisation |
| Managing an account | Profile and account controls |
| Managing subscriptions | Server-authorised subscription access |

## 💳 Simple Subscription Options

InvoiceEasy offers a 14-day trial so users can explore the application.

| Plan | Price |
|---|---:|
| Free trial | 14 days |
| Monthly | KSh 200 |
| Annual | KSh 2,000 |

Subscription state and paid-write authorisation are enforced on the server through Supabase.

The Flutter client cannot self-activate a subscription or independently authorise paid operations.

For implementation and configuration details, see [SUBSCRIPTION_HARDENING.md](SUBSCRIPTION_HARDENING.md).

## 📱 Cross-Platform Availability

InvoiceEasy is built with Flutter and supports multiple deployment targets.

| Platform | Application |
|---|---|
| 🤖 Android | InvoiceEasy |
| 🍎 iOS | InvoiceEasy |
| 🖥️ Windows | InvoiceEasy |
| 🐧 Linux | InvoiceEasy |
| 💻 macOS | InvoiceEasy |

**Application identifier:**

```text
ke.co.hempongroup.invoiceeasy
```

## 🎨 Product Experience

InvoiceEasy combines a clean business-oriented interface with practical tools for everyday operations.

The design focuses on:

- Clear navigation.
- Consistent visual presentation.
- Responsive layouts.
- Persistent light and dark themes.
- Accessible business information.
- Straightforward account management.

The goal is to make routine business operations understandable and manageable without unnecessary complexity.

## 🏗️ Under the Hood

InvoiceEasy uses a local-first application architecture with Supabase providing authentication, cloud storage, synchronisation, and account-level security.

### Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application |
| Dart | Application development |
| Riverpod | State management |
| Supabase Auth | Authentication |
| Supabase PostgreSQL | Cloud database |
| Supabase RLS | Data ownership and isolation |
| Supabase Edge Functions | Secure server-side account operations |
| Local Storage | Offline business data |
| Persistent Sync Queue | Pending synchronisation operations |

### Architecture Highlights

**1. Local-first data management**

Local application data remains the working source used by the UI.

**2. Cloud synchronisation**

A dedicated synchronisation layer coordinates changes between local storage and Supabase.

**3. Account isolation**

Cloud records are associated with authenticated users, with RLS policies enforcing ownership.

**4. JSON-compatible cloud models**

Business information is stored in JSON `data` columns, preserving compatibility with existing application models while relational metadata handles ownership and synchronisation.

**5. Conflict management**

Timestamp-based last-write-wins resolution helps reconcile changes made across local and cloud environments.

## 📈 V3.0 Development Milestones

<details>
<summary><strong>✅ V3.0.1 — Cloud Foundation</strong></summary>

- Email/password authentication.
- Persistent sessions.
- Account profiles.
- One-user, one-business architecture.
- Cloud repositories and data mapping.
- Automatic profile creation.
- Row Level Security.

</details>

<details>
<summary><strong>✅ V3.0.2 — Offline-First Synchronisation</strong></summary>

- Local-first writes.
- Account-scoped local storage.
- Persistent pending-operation queue.
- Push and pull synchronisation.
- Three-attempt transient retry.
- Timestamp-based conflict resolution.
- Cloud tombstones for deletions.
- First-login local/cloud bootstrap.

</details>

<details>
<summary><strong>✅ V3.0.3 — Account Management</strong></summary>

- Account profile screen.
- Business data synchronisation.
- Manual synchronisation.
- Synchronisation status visibility.
- Password reset.
- Sign out.
- Cloud account deletion through Edge Functions.

</details>

<details>
<summary><strong>✅ Offline Connectivity Improvements</strong></summary>

- Network transport detection.
- HTTP reachability checks.
- Lifecycle-aware connectivity monitoring.
- Periodic connectivity checks.
- Automatic synchronisation on reconnection.
- Exponential retry/backoff.
- Failed-operation visibility.
- Global synchronisation status banner.

</details>

## 🚀 Getting Started

### Prerequisites

Ensure your development environment includes:

- Flutter SDK.
- Dart SDK.
- Android Studio or Visual Studio Code.
- Git.

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL
cd invoice_app_flutter
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run locally — Offline Mode

InvoiceEasy can run without Supabase configuration.

```bash
flutter run
```

### 4. Run with Supabase

Configure your Supabase project credentials:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
```

**Security reminder:** Never include Supabase secret keys or service-role keys in Flutter application code or build arguments distributed to users.

### 5. Configure the database

Apply the consolidated V3 cloud foundation migration:

```text
supabase/migrations/20260912_v3_cloud_foundation.sql
```

For subscription hardening, also apply:

```text
supabase/migrations/20260914_invoice_easy_subscription_hardening.sql
```

For complete configuration and deployment instructions, see:

📖 [SUPABASE_SETUP.md](SUPABASE_SETUP.md)

## 🔄 Offline-First Connectivity

InvoiceEasy includes a reusable connectivity and synchronisation layer.

| Component | Responsibility |
|---|---|
| ConnectivityService | Detects network transport and actual HTTP reachability |
| Riverpod | Exposes connectivity state to the application |
| Lifecycle monitoring | Handles application resume and periodic reachability checks |
| Global sync banner | Displays checking, offline, syncing, pending, and error states |
| SyncQueue | Persists pending mutations and retry metadata |
| Retry mechanism | Implements exponential retry/backoff |
| Conflict resolution | Preserves timestamp-based last-write-wins handling |
| Cloud tombstones | Maintains deletion records for synchronisation |

Returning online triggers automatic synchronisation, while local mutations can also trigger synchronisation when the application is connected.

For additional architecture details and Farmora porting notes:

📖 [docs/offline_first_connectivity.md](docs/offline_first_connectivity.md)

## 🔐 Subscription Hardening

InvoiceEasy incorporates subscription hardening adapted to its single-business architecture.

The subscription implementation includes:

- KSh 200 monthly plan.
- KSh 2,000 annual plan.
- 14-day trial.
- Server-enforced subscription state.
- Server-authorised paid writes.
- Protection against client-side subscription self-activation.

Implementation documentation:

📖 [SUBSCRIPTION_HARDENING.md](SUBSCRIPTION_HARDENING.md)

## 📦 Production Release

InvoiceEasy uses explicit production signing configuration for Android releases.

### Android signing setup

1. Copy `android/key.properties.example` to `android/key.properties`.
2. Configure your production keystore.
3. Verify your signing configuration.
4. Build the release bundle.

Example:

```bash
flutter pub get

flutter build appbundle \
  --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
```

Never include a Supabase secret key or service-role key in Flutter code or `--dart-define` values shipped to users.

See `SUPABASE_SETUP.md` for the complete setup walkthrough.

## 🧪 Development & Quality Assurance

Before publishing changes, verify:

- [ ] Dependencies resolve successfully.
- [ ] Application builds for the intended target.
- [ ] Authentication and persistent sessions work.
- [ ] One-user, one-business ownership is preserved.
- [ ] RLS policies enforce account isolation.
- [ ] Local-first operations work without connectivity.
- [ ] Pending synchronisation operations persist.
- [ ] Automatic and manual synchronisation work.
- [ ] Retry and backoff mechanisms behave correctly.
- [ ] Conflict resolution remains consistent.
- [ ] Cloud deletion records are handled correctly.
- [ ] Subscription authorisation is enforced server-side.
- [ ] Light and dark themes render correctly.
- [ ] Production signing configuration is valid.
- [ ] No privileged credentials are exposed.

## 🧭 Product Philosophy

InvoiceEasy is built around a simple principle:

**Business management should be straightforward, accessible, and reliable.**

The product focuses on five everyday business priorities:

- 🧾 **Create:** Generate professional invoices.
- 👥 **Organise:** Keep customers, products, and records structured.
- 📊 **Understand:** Monitor business activity and reports.
- 📵 **Continue:** Keep working when connectivity is unavailable.
- ☁️ **Synchronise:** Keep cloud data aligned when connected.

The result is a practical business workspace designed to help business owners spend less time managing paperwork and more time running their businesses.

## 🤝 Built & Maintained by Hempon Group

InvoiceEasy is developed and maintained by **[Hempon Group](https://hempongroup.co.ke/)**, a technology and digital products studio focused on building practical software solutions.

### Explore InvoiceEasy

- 🌐 **[InvoiceEasy Product Page](https://invoiceeasy.hempongroup.co.ke/)**
- 🏢 **[Hempon Group](https://hempongroup.co.ke/)**
- 💼 **[Hempon Portfolio](https://portfolio.hempongroup.co.ke/)**

---

<p align="center">
  <strong>INVOICEEASY</strong>
  <br/>
  <sub>Professional Invoicing. Simpler Business Management.</sub>
  <br/><br/>
  Built with ❤️ by <a href="https://hempongroup.co.ke/">Hempon Group</a>.
</p>

<p align="center">
  <sub>© Hempon Group. All rights reserved.</sub>
</p>
