# FormSaathi

FormSaathi is a Flutter mobile application that helps people understand and prepare banking and Karnataka public service forms. It guides users through questions, explains the requested information, and produces a filled sample they can review before visiting the institution.

FormSaathi is developed by [Punith](https://github.com/punith-1013) for people who may prefer spoken guidance, larger text, or Kannada. It helps users prepare applications and coordinate visits with participating offices.

## What the app does

- **Guided forms** — Choose a service and answer questions one at a time. Each service has its own fields, guidance, validation rules, and document checklist.
- **Banking services** — Prepare samples for savings account opening, cash deposits and withdrawals, NEFT/RTGS transfers, personal loans, credit cards, cheque books, mobile and address changes, fixed deposits, and account closure.
- **Public services** — Prepare a Karnataka Seva Sindhu caste and income certificate request with a checklist of supporting documents.
- **Bank and branch search** — Search the bundled Karnataka branch directory by bank, branch, city, district, or IFSC. A manual entry option is available when a branch is missing.
- **Document scanning** — Capture a document or select an image or PDF. OCR extracts text and suggests matching answers for review. The Android camera flow can use the document scanner provided by Google Play services when available.
- **Guided Form Scanner (CG Overlay)** — Scan a paper form and follow an interactive step-by-step spotlight overlay drawn directly over the image (`CustomPainter`). The active box is highlighted with a cyan glow, corner L-bracket ticks, a `FILL THIS SECTION` / `ಇಲ್ಲಿ ಭರ್ತಿ ಮಾಡಿ` badge, and smooth `RectTween` transitions inside a zoomable `InteractiveViewer`. Completed steps show a green checkmark, upcoming steps show dashed outlines, and tapping any box jumps straight to it. Pre-mapped templates cover Canara Bank Savings, SBI Account Opening, and Karnataka Seva Sindhu Caste & Income, while unrecognized banks (e.g., HDFC, ICICI, Axis) are detected honestly and offered OCR-based auto-generated steps or manual template selection.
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
| `lib/screens/guided_form_scan_screen.dart` | Guided Form Scanner with `English` \| `ಕನ್ನಡ` pill toggle, zoomable viewport, TTS/STT guidance sheet, and Review & Save summary |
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

## Data and limitations

- The bank branch directory is a bundled snapshot. Its source and coverage are described in [assets/README_bank_branches.md](assets/README_bank_branches.md). Confirm the latest branch details with the bank.
- The banking previews are FormSaathi sample forms based on the service catalogue. They are intended as guidance for filling out the institution's current form. The app does not submit applications to banks or government offices.
- Appointment slots and requests sync through the configured Supabase project. Staff accounts must be provisioned and associated with an institution by an administrator. Each customer's anonymous appointment identity is tied to that app installation; reinstalling or changing devices will not restore that identity. Account recovery requires a future customer sign-in feature.
- Slots and queue numbers are managed by authorized participating staff in FormSaathi. The app is not integrated with bank or government appointment systems, and a FormSaathi queue number does not by itself reserve an institution's official appointment or guarantee service. Institutions must authorize and operate this workflow before relying on it.
- Scanning quality depends on the image, language, platform, and available OCR components. PDF scanning processes up to six pages. Always review suggested values.
- In the Guided Form Scanner, exact normalized box layouts are currently pre-mapped for Canara Bank Savings, SBI Account Opening, and Karnataka Seva Sindhu Caste & Income. Other recognized banks (such as HDFC, ICICI, or Axis) use approximate OCR-derived sequential boxes until their exact page layouts are mapped.
- Saved drafts and settings are stored on the current device or browser profile. Appointment requests send the customer's name and optional visit note to the configured Supabase project for authorized staff to review. Never enter passwords, PINs, CVVs, or one-time codes.
- Kannada speech depends on the voice and recognition support available on the device. If a voice is unavailable, use the text controls.

## Technology

Flutter, Dart, Supabase Auth/Postgres with row-level security, Tesseract OCR, PDF and printing packages, speech to text, text to speech, image and file pickers, and shared preferences are used in the project.

## Project owner

Punith · [GitHub](https://github.com/punith-1013)
