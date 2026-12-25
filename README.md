# FormSaathi

FormSaathi is a Flutter mobile application that helps people understand and prepare banking and Karnataka public service forms. It guides users through questions, explains the requested information, and produces a filled sample they can review before visiting the institution.

FormSaathi is developed by [Punith](https://github.com/punith-1013) for people who may prefer spoken guidance, larger text, or Kannada. It helps users prepare applications and coordinate visits with participating offices.

## What the app does

- **Guided forms** — Choose a service and answer questions one at a time. Each service has its own fields, guidance, validation rules, and document checklist.
- **Banking services** — Prepare samples for savings account opening, cash deposits and withdrawals, NEFT/RTGS transfers, personal loans, credit cards, cheque books, mobile and address changes, fixed deposits, and account closure.
- **Public services** — Prepare a Karnataka Seva Sindhu caste and income certificate request with a checklist of supporting documents.
- **Bank and branch search** — Search the bundled Karnataka branch directory by bank, branch, city, district, or IFSC. A manual entry option is available when a branch is missing.
- **Document scanning** — Capture a document or select an image or PDF. OCR extracts text and suggests matching answers for review. The Android camera flow can use the document scanner provided by Google Play services when available.
- **Guided Form Scanner (CG Overlay)** — Scan a paper form OR choose any of the 67 mapped official bank source forms across 10 banks (`BankFormTemplates.all`) and follow an interactive step-by-step spotlight overlay drawn directly over the actual form pages (`CustomPainter`). The active box is highlighted with a cyan glow, corner L-bracket ticks, a `FILL THIS SECTION` / `ಇಲ್ಲಿ ಭರ್ತಿ ಮಾಡಿ` badge, live overlaid entered values, multi-page navigation, and smooth `RectTween` transitions inside a zoomable `InteractiveViewer`. Completed steps show a green checkmark, upcoming steps show dashed outlines, tapping any box jumps straight to it, and exporting opens the exact filled PDF (`FilledPdfPreviewScreen`) with blank signatures preserved. Unrecognized scans are detected honestly and offered OCR-based auto-generated steps or manual template selection.
- **Voice and accessibility** — Switch between English and Kannada, use speech input or read-aloud guidance, adjust text size, and select high contrast or dark mode. Voice availability depends on the device and installed speech engines.
- **Form preview and export** — Review and edit answers, view a service-specific filled FormSaathi sample, generate a request letter, and export or print a PDF with the document checklist.
- **Local drafts** — Save a draft with consent and reopen it later on the same device or browser profile.
- **Shared appointments** — Authorized institution staff publish service slots, review customer requests, accept or decline them, issue FormSaathi queue numbers, and update counter status. Customers can find published slots and request visits from another device.
- **Online guidance** — The visit planning screen includes a checklist for steps that may be completed through an official portal.

## How the workflow works

1. Choose a language and accessibility preferences.
2. Select a banking or public service from the dashboard, or describe the request in the assistant.
3. For banking, select the bank and branch. The app uses the selected service to choose its sample form automatically.
4. Answer the guided questions by typing, speaking, or reviewing values suggested from a scanned document.
5. Review and correct the filled sample and letter. Check the list of originals and photocopies.
6. Save a draft or export the PDF for reference when completing the institution's process.

For visit planning, an authorized staff account signs in and publishes slots for its institution. Customers can then request a slot; the request is pending until staff accepts it. The resulting FormSaathi queue number is managed by the participating office through this app. It does not automatically book a bank or government portal appointment or replace the institution's official queue process.

## Implementation

The app uses Dart and Flutter. The main components are organized as follows.

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | App startup, theme, and accessibility settings |
| `lib/data/form_catalogue_data.dart` | Service definitions and English/Kannada text |
| `lib/models/form_catalogue_model.dart` | Form fields, validation rules, and document checklist models |
| `lib/screens/` | Dashboard, guided questions, branch picker, review, assistant, and appointment screens |
| `lib/models/bank_form_template.dart` | Core `BankFormSlot`, `BankFormTemplate`, and `BankFormTemplates.resolve` (bank alias normalization + prefers exact `formId` over `alsoFor` fallbacks) |
| `lib/models/additional_bank_form_templates.dart` | Additional mapped bank source templates (BoB NACH, IDFC FIRST, Canara Nomination) |
| `lib/models/expanded_bank_form_templates.dart` | 42 newly mapped official bank source templates across HDFC, ICICI, Axis, SBI, PNB, Canara, IDFC FIRST, Union Bank, and BoB |
| `lib/services/bank_guided_adapter.dart` | Bridges any `BankFormTemplate` into the interactive `GuidedFormScanScreen` with bilingual prompts, page mapping, and exact PDF export |
| `lib/screens/guided_form_scan_screen.dart` | Guided Form Scanner with bank/service template picker, multi-page controls, live value overlays, `English` \| `ಕನ್ನಡ` pill toggle, zoomable viewport, TTS/STT guidance sheet, and exact PDF export |
| `lib/widgets/form_overlay_painter.dart` | `CustomPainter` CG overlay with `PathFillType.evenOdd` spotlight cutout, glowing active box, L-bracket ticks, floating badge, and step status styling |
| `lib/services/form_matcher.dart` | Institution-locked OCR form matching, Indian bank name detection, and EXIF-aware `BoxFit.contain` coordinate mapping |
| `lib/data/guided_form_templates.dart` | Normalized (`0.0–1.0`) guided templates (Canara, SBI, Seva Sindhu) and field-aware OCR fallback generator |
| `lib/data/guided_form_strings.dart` | Bilingual (`English` / `ಕನ್ನಡ`) UI strings for the Guided Form Scanner |
| `lib/models/guided_form_template.dart` | `FormTemplate` and `FormSectionStep` data models |
| `lib/services/ocr_service.dart` | OCR, text extraction, and matching recognized values to fields |
| `lib/services/voice_service.dart` | Speech input and text to speech |
| `lib/services/bank_lookup_service.dart` | Loading and searching the bundled branch directory |
| `lib/services/storage_service.dart` | Local drafts and preferences |
| `lib/services/appointment_service.dart` | Shared slot publishing, recommendations, requests, staff decisions, and queue tracking |
| `lib/services/backend_config.dart` | Supabase client configuration supplied at run/build time |
| `supabase/migrations/` | Shared appointments database, access policies, and transactional booking procedures |
| `lib/services/letter_generator_service.dart` | Service-specific request letters |
| `lib/services/pdf_export_service.dart` | PDF generation, sharing, and printing |
| `lib/src/` | Platform-specific document scanning and image input |
| `assets/` | Branch data, OCR language data, and Kannada font |
| `android/` | Android app configuration and native scanner integration |

The assistant matches requests against the service catalogue. Slot recommendations use published availability and user preferences. OCR suggestions and generated forms should be checked by the user.

## Getting started

Install Flutter and its Dart SDK. For Android, also install Android Studio with the Android SDK, command-line tools, and the SDK components requested by the build. For web development, install Chrome.

Create a Supabase project for the participating organization. In its SQL Editor, run `supabase/migrations/202612010001_shared_appointments.sql`. Enable anonymous sign-ins for customers in Supabase Authentication. An administrator creates each staff Auth account, copies its user ID from Authentication, then adds the approved account in the SQL Editor:

```sql
insert into public.staff_memberships
  (user_id, full_name, institution_name, default_location, role, active)
values
  ('AUTH_USER_UUID', 'Staff member name', 'Institution or bank name', 'Branch or office', 'staff', true);
```

For staff email OTP registration, run `supabase/migrations/202612190001_staff_otp_registration.sql` and `supabase/migrations/202612200001_staff_email_otp_auto_activation.sql`. Configure custom SMTP, then set the Supabase Magic Link email template to include `{{ .Token }}` so Auth sends a code instead of a link. The built-in email service is limited to two messages per hour per project. After the OTP is verified, the database trigger automatically creates an active staff membership. Any verified email can register as staff in this demo, so do not connect real customer data or rely on this self-registration flow for a real institution without adding institution-controlled authorization.

Use the project URL and publishable key from the Supabase project settings when starting the app. The publishable key is intended for the client; never put a `service_role` or secret key in the app or repository. Row-level security is required and is included in the migration.

Open the project folder in VS Code and run these commands in its terminal. Replace the sample values with your project's URL and publishable key.

```powershell
flutter doctor
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

To run on an Android phone, connect it with USB debugging enabled and select it from the device list.

```powershell
flutter devices
flutter run -d DEVICE_ID --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Replace `DEVICE_ID` with the ID shown by `flutter devices`. If Flutter requests Windows Developer Mode for plugin symlinks, enable it in Windows Settings and reopen the terminal.

To create an Android APK for a device, run

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The output is `build/app/outputs/flutter-apk/app-release.apk`. A new build is needed after changing the source. Install the new APK on the phone to see those changes.

## Supported Official Bank Source Forms (76 Mapped Entries)

All mapped templates render the bundled official bank PDF page images from `assets/bank_forms/pages/`, overlay user answers directly into mapped text boxes and mutually-exclusive checkbox/radio controls (`ChoiceChip` inside **Fill this section**), show centered `✓` marks on live overlays, leave signatures and bank-use-only boxes blank, preserve the selected `Bank and branch` (including IFSC), and export the same filled PDF with a Draft Only banner.

| Service | Axis | BoB | BoM | Canara | HDFC | ICICI | IDFC | PNB | SBI | Union |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `bank_savings_account` | YES | YES* | YES* | YES* | YES | MISS | MISS | YES* | YES* | YES |
| `deposit_cash` | MISS | MISS | MISS | YES | YES | YES | YES* | MISS | MISS | YES |
| `withdraw_cash` | MISS | MISS | MISS | YES | MISS | YES | YES | MISS | MISS | MISS |
| `neft_rtgs_transfer` | YES | YES | MISS | MISS | YES* | YES | YES* | MISS | MISS | MISS |
| `close_bank_account` | YES* | YES | MISS | COMM | YES | MISS | YES* | COMM | COMM | COMM |
| `request_cheque_book` | COMM | YES | COMM | COMM | MISS | MISS | MISS | COMM | COMM | COMM |
| `apply_debit_card` | YES* | YES* | MISS | MISS | MISS | MISS | MISS | YES | COMM | YES |
| `open_fixed_deposit` | YES | MISS | MISS | MISS | YES | MISS | YES* | YES | MISS | COMM |
| `update_mobile_number` | YES | MISS | YES | YES | MISS | YES | MISS | YES | YES | YES |
| `update_address` | COMM | YES* | COMM | COMM | MISS | COMM | MISS | COMM | COMM | COMM |
| `update_nomination` | YES | MISS | COMM | YES* | YES | YES | MISS | YES | COMM | COMM |
| `locker_request` | MISS | MISS | MISS | YES | YES | MISS | YES | COMM | COMM | MISS |
| `apply_personal_loan` | MISS | MISS | MISS | MISS | YES* | YES | MISS | MISS | MISS | YES* |
| `apply_home_loan` | MISS | MISS | MISS | MISS | MISS | YES | MISS | YES | MISS | YES |

*Legend: **YES\*** = dedicated official form mapped with text + checkbox/radio controls · **YES** = dedicated official form mapped with text fields · **COMM** = routed to bank's common Customer/Service Request form · **MISS** = no bundled mapped official form.*

| Bank | Mapped Source Forms (folder) | Pages |
| --- | --- | --- |
| **Axis Bank** | Savings Closure (`axis_closure`), Debit Card (`axis_debit`), FD Opening (`axis_fd`), FD Closure (`axis_fd_close`), NEFT/RTGS (`axis_transfer`), Nomination (`axis_nomination`), Customer Request (`axis_request`, also covers address/email/KYC/cheque book/stop cheque/mobile banking/statement/complaint) | 1–4 |
| **Bank of Baroda** | Savings Account (`bob`), NEFT/RTGS (`bob_neft`), Debit Card (`bob_debit`), Credit Card (`bob_credit`), NACH Mandate (`bob_nach`), Customer Request (`bob_request`: address/email/close/cheque book/stop cheque/statement/mobile & internet banking) | 1–10 |
| **Bank of Maharashtra** | Savings Account Opening (`bom`) | 6 |
| **Canara Bank** | Savings Account (`canara`), Cash Deposit (`canara_deposit`), Cash Withdrawal (`canara_withdraw`), Nomination (`canara_nomination`), Locker (`canara_locker`), Customer Request (`canara_request`) | 1–10 |
| **HDFC Bank** | Savings Account (`hdfc_account_open`), Account Closure (`hdfc_account_close`), Cash Deposit Kannada (`hdfc_deposit_kn`), NEFT/RTGS (`hdfc_neft_rtgs`), FD/RD Slip (`hdfc_fd_slip`), Locker (`hdfc_locker`), Nomination (`hdfc_nomination`), Debit Card Block (`hdfc_debit_block`), Personal Loan (`hdfc_personal_loan`), Education Loan (`hdfc_education_loan`) | 1–6 |
| **ICICI Bank** | Cash Deposit Kannada (`icici_cash_deposit_kn`), Cash Withdrawal Kannada (`icici_withdraw_kn`), NEFT/RTGS Kannada (`icici_neft_kn`), Customer Update (`icici_customer_update`), Nomination (`icici_nomination`), Closure Refund (`icici_account_close_refund`), Supplementary Credit Card (`icici_credit_supplementary`), Dormant Account (`icici_dormant`), Personal Loan (`icici_personal_loan`), Home Loan (`icici_home_loan`) | 1–4 |
| **IDFC FIRST Bank** | Cash Deposit (`idfc_deposit`), Cash Withdrawal (`idfc_withdraw`), NEFT/RTGS (`idfc_transfer`), FD Existing (`idfc_fd`), FD New-to-Bank (`idfc_fd_new`), FD Closure (`idfc_liquidation`), Account Closure (`idfc_close`), Standing Instruction (`idfc_standing`), Stop Cheque (`idfc_stop`), Locker (`idfc_locker`), Business Loan (`idfc_business`) | 1–5 |
| **Punjab National Bank** | Customer Request (`pnb_request`), Debit Card (`pnb_debit`), FD Opening (`pnb_fd`), Nomination (`pnb_nomination`), Home Loan (`pnb_home`) | 2–6 |
| **State Bank of India (SBI)** | Savings Account (`sbi`), Customer Request (`sbi_request`: mobile/address/email/KYC/close/cheque book/stop cheque/nomination/mobile banking/statement/locker/account type/dormant/debit card) | 3–6 |
| **Union Bank of India** | Savings Account Kannada (`union_account_kn`), Cash Deposit Kannada (`union_deposit_kn`), Service Request Kannada (`union_service_req_kn`), Debit Card (`union_debit`), Personal Loan Kannada (`union_personal_loan_kn`), Home Loan Kannada (`union_home_loan_kn`), Education Loan Kannada (`union_education_loan_kn`) | 1–4 |

> **Genuine Limitations:** Bundled scanned-only / legacy-encoded PDFs without machine-readable Unicode text layers (such as `bom_request`, `canara_fd`, `canara_loan`, `canara_home`, `canara_business`, `bob_home`, `bob_corporate`, `hdfc_personal_loan`, `hdfc_billpay_si`, `icici_account_application_kn`, `icici_credit_replace`, `icici_credit_auto_debit`, `icici_complaint`, `axis_debit`, `axis_standing`, `union_locker_kn`, `union_personal_loan_kn`, `union_vehicle_loan_kn`) are bundled as page images for reference rather than claiming unverified auto-filled coordinates. Services without a public official bank PDF are not fabricated.

## Data and limitations

- The bank branch directory is a bundled snapshot. Its source and coverage are described in [assets/README_bank_branches.md](assets/README_bank_branches.md). Confirm the latest branch details with the bank.
- The banking previews are FormSaathi sample forms based on the service catalogue. They are intended as guidance for filling out the institution's current form. The app does not submit applications to banks or government offices.
- Appointment slots and requests sync through the configured Supabase project. Staff accounts must be provisioned and associated with an institution by an administrator. Each customer's anonymous appointment identity is tied to that app installation; reinstalling or changing devices will not restore that identity. Account recovery requires a future customer sign-in feature.
- Slots and queue numbers are managed by authorized participating staff in FormSaathi. The app is not integrated with bank or government appointment systems, and a FormSaathi queue number does not by itself reserve an institution's official appointment or guarantee service. Institutions must authorize and operate this workflow before relying on it.
- Scanning quality depends on the image, language, platform, and available OCR components. PDF scanning processes up to six pages. Always review suggested values.
- In the Guided Form Scanner, 76 official bank source form entries across 10 banks (plus Canara/SBI/Seva Sindhu scanned templates) are mapped for automatic selection, live overlaid filling (including centered `✓` marks for checkboxes/radios), multi-page navigation, and exact PDF export. Duplicate `canara_locker` was removed so the 7-slot official layout always resolves. Unrecognized paper scans use OCR-derived sequential boxes until mapped.
- Saved drafts and settings are stored on the current device or browser profile. Appointment requests send the customer's name and optional visit note to the configured Supabase project for authorized staff to review. Never enter passwords, PINs, CVVs, or one-time codes.
- Kannada speech depends on the voice and recognition support available on the device. If a voice is unavailable, use the text controls.

## Technology

Flutter, Dart, Supabase Auth/Postgres with row-level security, Tesseract OCR, PDF and printing packages, speech to text, text to speech, image and file pickers, and shared preferences are used in the project.

## Project owner

Punith · [GitHub](https://github.com/punith-1013)
