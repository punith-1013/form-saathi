# FormSaathi

FormSaathi is a Flutter mobile application that helps people understand and prepare banking and Karnataka public service forms. It guides users through questions, explains the requested information, and produces a filled sample they can review before visiting the institution.

The project is a college demonstration by [Punith](https://github.com/punith-1013). It is designed for people who may prefer spoken guidance, larger text, or Kannada.

## What the app does

- **Guided forms** — Choose a service and answer questions one at a time. Each service has its own fields, guidance, validation rules, and document checklist.
- **Banking services** — Prepare samples for savings account opening, cash deposits and withdrawals, NEFT/RTGS transfers, personal loans, credit cards, cheque books, mobile and address changes, fixed deposits, and account closure.
- **Public services** — Prepare a Karnataka Seva Sindhu caste and income certificate request with a checklist of supporting documents.
- **Bank and branch search** — Search the bundled Karnataka branch directory by bank, branch, city, district, or IFSC. A manual entry option is available when a branch is missing.
- **Document scanning** — Capture a document or select an image or PDF. OCR extracts text and suggests matching answers for review. The Android camera flow can use the document scanner provided by Google Play services when available.
- **Voice and accessibility** — Switch between English and Kannada, use speech input or read-aloud guidance, adjust text size, and select high contrast or dark mode. Voice availability depends on the device and installed speech engines.
- **Form preview and export** — Review and edit answers, view a service-specific filled FormSaathi sample, generate a request letter, and export or print a PDF with the document checklist.
- **Local drafts** — Save a draft with consent and reopen it later on the same device or browser profile.
- **Visit planning** — A staff demo desk can publish slots and manage booking requests, tokens, and counter status. Customers can choose a published slot or use the built-in recommendation and track their demo token.
- **Online guidance** — The visit planning screen includes a checklist for steps that may be completed through an official portal.

## How the workflow works

1. Choose a language and accessibility preferences.
2. Select a banking or public service from the dashboard, or describe the request in the assistant.
3. For banking, select the bank and branch. The app uses the selected service to choose its sample form automatically.
4. Answer the guided questions by typing, speaking, or reviewing values suggested from a scanned document.
5. Review and correct the filled sample and letter. Check the list of originals and photocopies.
6. Save a draft or export the PDF for reference when completing the institution's process.

For visit planning, open the staff demo on the same device, publish a slot, then switch to the customer view to request it. Staff can accept or decline requests and update the token's progress.

## Implementation

The app uses Dart and Flutter. The main components are organized as follows.

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | App startup, theme, and accessibility settings |
| `lib/data/form_catalogue_data.dart` | Service definitions and English/Kannada text |
| `lib/models/form_catalogue_model.dart` | Form fields, validation rules, and document checklist models |
| `lib/screens/` | Dashboard, guided questions, branch picker, review, assistant, and appointment screens |
| `lib/services/ocr_service.dart` | OCR, text extraction, and matching recognized values to fields |
| `lib/services/voice_service.dart` | Speech input and text to speech |
| `lib/services/bank_lookup_service.dart` | Loading and searching the bundled branch directory |
| `lib/services/storage_service.dart` | Local drafts and preferences |
| `lib/services/appointment_service.dart` | Local slot publishing, recommendations, requests, and token tracking |
| `lib/services/letter_generator_service.dart` | Service-specific request letters |
| `lib/services/pdf_export_service.dart` | PDF generation, sharing, and printing |
| `lib/src/` | Platform-specific document scanning and image input |
| `assets/` | Branch data, OCR language data, and Kannada font |
| `android/` | Android app configuration and native scanner integration |

The assistant matches requests against the service catalogue. Slot recommendations use published availability and user preferences. OCR suggestions and generated forms should be checked by the user.

## Getting started

Install Flutter and its Dart SDK. For Android, also install Android Studio with the Android SDK, command-line tools, and the SDK components requested by the build. For web development, install Chrome.

Open the project folder in VS Code and run these commands in its terminal.

```powershell
flutter doctor
flutter pub get
flutter run -d chrome
```

To run on an Android phone, connect it with USB debugging enabled and select it from the device list.

```powershell
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the ID shown by `flutter devices`. If Flutter requests Windows Developer Mode for plugin symlinks, enable it in Windows Settings and reopen the terminal.

To create an Android APK for a device, run

```powershell
flutter build apk --release
```

The output is `build/app/outputs/flutter-apk/app-release.apk`. A new build is needed after changing the source. Install the new APK on the phone to see those changes.

## Data and limitations

- The bank branch directory is a bundled snapshot. Its source and coverage are described in [assets/README_bank_branches.md](assets/README_bank_branches.md). Confirm the latest branch details with the bank.
- The banking previews are FormSaathi sample forms based on the service catalogue. They are intended as guidance for filling out the institution's current form. The app does not submit applications to banks or government offices.
- Appointment slots, staff demo activity, and tokens are stored locally. They do not reserve real appointments or give queue priority. A real deployment would require an institution's appointment system and staff accounts.
- Scanning quality depends on the image, language, platform, and available OCR components. PDF scanning processes up to six pages. Always review suggested values.
- Saved drafts and settings are stored on the current device or browser profile. Use fictional information for demonstrations. Avoid entering passwords, PINs, CVVs, or one-time codes.
- Kannada speech depends on the voice and recognition support available on the device. If a voice is unavailable, use the text controls.

## Technology

Flutter, Dart, Tesseract OCR, PDF and printing packages, speech to text, text to speech, image and file pickers, and shared preferences are used in the project.

## Project owner

Punith · [GitHub](https://github.com/punith-1013)
