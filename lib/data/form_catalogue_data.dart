import 'package:material_ui/material_ui.dart';

import '../models/form_catalogue_model.dart';
import 'additional_banking_forms.dart';

// Brand Color Palette
const Color kInk = Color(0xFF173A3B);
const Color kTeal = Color(0xFF087E78);
const Color kMint = Color(0xFFE5F4EF);
const Color kPaper = Color(0xFFF7F8F4);
const Color kMuted = Color(0xFF667777);

// High-contrast Palette
const Color kHighContrastBackground = Color(0xFFFFFFFF);
const Color kHighContrastSurface = Color(0xFFF0F0F0);
const Color kHighContrastText = Color(0xFF000000);
const Color kHighContrastPrimary = Color(0xFF003830);
const Color kHighContrastBorder = Color(0xFF000000);

final ValueNotifier<String> appLanguageNotifier = ValueNotifier<String>('en');

String t(String english) => appLanguageNotifier.value == 'kn'
    ? (kannadaTranslations[english] ?? english)
    : english;

// Backward-compatible alias

const Map<String, String> kannadaTranslations = <String, String>{
  'Forms, made easier': 'ಫಾರ್ಮ್‌ಗಳನ್ನು ಸುಲಭಗೊಳಿಸುವ ಸಂಗಾತಿ',
  'Home': 'ಮುಖಪುಟ',
  'My drafts': 'ನನ್ನ ಕರಡುಗಳು',
  'Help': 'ಸಹಾಯ',
  'Namaste 👋': 'ನಮಸ್ಕಾರ 👋',
  'What can we help\nyou do today?': 'ಇಂದು ನಾವು ನಿಮಗೆ\nಹೇಗೆ ಸಹಾಯ ಮಾಡಬಹುದು?',
  'YOUR PERSONAL FORM GUIDE': 'ನಿಮ್ಮ ವೈಯಕ್ತಿಕ ಫಾರ್ಮ್ ಮಾರ್ಗದರ್ಶಿ',
  'One question at a time.\nAt your own pace.':
      'ಒಂದು ಸಮಯದಲ್ಲಿ ಒಂದು ಪ್ರಶ್ನೆ.\nನಿಮ್ಮ ಅನುಕೂಲಕ್ಕೆ ತಕ್ಕಂತೆ.',
  'We explain what each question means and what documents you may need.':
      'ಪ್ರತಿ ಪ್ರಶ್ನೆಯ ಅರ್ಥ ಮತ್ತು ಬೇಕಾಗಬಹುದಾದ ದಾಖಲೆಗಳನ್ನು ನಾವು ವಿವರಿಸುತ್ತೇವೆ.',
  'Explore bank services': 'ಬ್ಯಾಂಕ್ ಸೇವೆಗಳನ್ನು ನೋಡಿ',
  'Chat with FormSaathi': 'FormSaathi ಜೊತೆ ಚಾಟ್ ಮಾಡಿ',
  'Voice input': 'ಧ್ವನಿ ಇನ್‌ಪುಟ್',
  'Send': 'ಕಳುಹಿಸಿ',
  'Bank assistant': 'ಬ್ಯಾಂಕ್ ಸಹಾಯಕ',
  'Banking guide · sample only': 'ಬ್ಯಾಂಕಿಂಗ್ ಮಾರ್ಗದರ್ಶಿ · ಮಾದರಿ ಮಾತ್ರ',
  'Tell me what you need help with. You can type naturally, or choose a request below.': 'ನಿಮಗೆ ಯಾವ ಸಹಾಯ ಬೇಕು ಎಂದು ತಿಳಿಸಿ. ನಿಮ್ಮ ಮಾತಿನಲ್ಲಿ ಟೈಪ್ ಮಾಡಿ ಅಥವಾ ಕೆಳಗಿನ ವಿನಂತಿಯನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
  'For example: I want to open an account, deposit cash, apply for a loan, or change my phone number.': 'ಉದಾಹರಣೆಗೆ: ಖಾತೆ ತೆರೆಯಬೇಕು, ನಗದು ಠೇವಣಿ ಮಾಡಬೇಕು, ಸಾಲಕ್ಕೆ ಅರ್ಜಿ ಹಾಕಬೇಕು ಅಥವಾ ಫೋನ್ ಸಂಖ್ಯೆ ಬದಲಾಯಿಸಬೇಕು.',
  'I couldn’t find a close match. Try one of these banking services, or describe what you want to do another way.': 'ಹತ್ತಿರದ ಹೊಂದಾಣಿಕೆ ಸಿಗಲಿಲ್ಲ. ಈ ಬ್ಯಾಂಕ್ ಸೇವೆಗಳಲ್ಲಿ ಒಂದನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಬೇರೆ ರೀತಿಯಲ್ಲಿ ವಿವರಿಸಿ.',
  'I think this service may fit what you asked for. Check it before continuing.': 'ನಿಮ್ಮ ವಿನಂತಿಗೆ ಈ ಸೇವೆ ಹೊಂದಬಹುದು ಎಂದು ತೋರುತ್ತದೆ. ಮುಂದುವರಿಯುವ ಮೊದಲು ಪರಿಶೀಲಿಸಿ.',
  'View steps and documents': 'ಹಂತಗಳು ಮತ್ತು ದಾಖಲೆಗಳನ್ನು ನೋಡಿ',
  'Try a request': 'ವಿನಂತಿಯನ್ನು ಪ್ರಯತ್ನಿಸಿ',
  'More services': 'ಇನ್ನಷ್ಟು ಸೇವೆಗಳು',
  'Fewer services': 'ಕಡಿಮೆ ಸೇವೆಗಳು',
  'Type what you need': 'ನಿಮಗೆ ಬೇಕಾದುದನ್ನು ಟೈಪ್ ಮಾಡಿ',
  'This demo matches your message to the listed bank services. It does not contact or submit anything to a bank.': 'ಈ ಮಾದರಿ ನಿಮ್ಮ ಸಂದೇಶವನ್ನು ಪಟ್ಟಿ ಮಾಡಿರುವ ಬ್ಯಾಂಕ್ ಸೇವೆಗಳಿಗೆ ಹೊಂದಿಸುತ್ತದೆ. ಇದು ಬ್ಯಾಂಕ್ ಸಂಪರ್ಕಿಸುವುದಿಲ್ಲ ಅಥವಾ ಏನನ್ನೂ ಸಲ್ಲಿಸುವುದಿಲ್ಲ.',
  'Choose a service': 'ಸೇವೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
  'See all': 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ',
  'Banking services': 'ಬ್ಯಾಂಕಿಂಗ್ ಸೇವೆಗಳು',
  'Accounts, deposits, loans, cards and more.':
      'ಖಾತೆಗಳು, ಠೇವಣಿಗಳು, ಸಾಲಗಳು, ಕಾರ್ಡ್‌ಗಳು ಮತ್ತು ಇನ್ನಷ್ಟು.',
  'Government forms': 'ಸರ್ಕಾರಿ ಫಾರ್ಮ್‌ಗಳು',
  'PUBLIC SERVICES': 'ಸಾರ್ವಜನಿಕ ಸೇವೆಗಳು',
  'BANKING': 'ಬ್ಯಾಂಕಿಂಗ್',
  'BANKING · SAMPLE': 'ಬ್ಯಾಂಕಿಂಗ್ · ಮಾದರಿ',
  'Choose language': 'ಭಾಷೆ ಆಯ್ಕೆಮಾಡಿ',
  'Guided help for selected public services.':
      'ಆಯ್ದ ಸಾರ್ವಜನಿಕ ಸೇವೆಗಳಿಗಾಗಿ ಹಂತ ಹಂತದ ಸಹಾಯ.',
  'Drafts are saved on this device. Use sample details; never enter PINs, passwords, CVV, or one-time codes. Voice recognition may use your browser or device speech service.': 'ಕರಡುಗಳು ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಯುತ್ತವೆ. ಕಲ್ಪಿತ ವಿವರಗಳನ್ನು ಬಳಸಿ; PIN, ಪಾಸ್‌ವರ್ಡ್, CVV ಅಥವಾ OTP ನಮೂದಿಸಬೇಡಿ. ಧ್ವನಿ ಗುರುತಿಸುವಿಕೆಗೆ ಬ್ರೌಸರ್ ಅಥವಾ ಸಾಧನದ ಸೇವೆ ಬಳಸಬಹುದು.',
  'More guided forms will be added to this prototype.':
      'ಇನ್ನಷ್ಟು ಮಾರ್ಗದರ್ಶಿತ ಫಾರ್ಮ್‌ಗಳನ್ನು ಮುಂದೆ ಸೇರಿಸಲಾಗುತ್ತದೆ.',
  'Continue a form you started.': 'ನೀವು ಆರಂಭಿಸಿದ ಫಾರ್ಮ್ ಮುಂದುವರಿಸಿ.',
  'No drafts yet': 'ಇನ್ನೂ ಯಾವುದೇ ಕರಡುಗಳಿಲ್ಲ',
  'Your saved form drafts will appear here.':
      'ನೀವು ಉಳಿಸಿದ ಫಾರ್ಮ್ ಕರಡುಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.',
  'Drafts are saved on this device.': 'ಕರಡುಗಳು ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಯುತ್ತವೆ.',
  'How can we help?': 'ನಾವು ಹೇಗೆ ಸಹಾಯ ಮಾಡಬಹುದು?',
  'FormSaathi guides you through a form. It does not submit forms or decide official eligibility.': 'FormSaathi ಫಾರ್ಮ್ ತುಂಬಲು ಮಾರ್ಗದರ್ಶನ ನೀಡುತ್ತದೆ. ಇದು ಫಾರ್ಮ್ ಸಲ್ಲಿಸುವುದಿಲ್ಲ ಅಥವಾ ಅಧಿಕೃತ ಅರ್ಹತೆಯನ್ನು ನಿರ್ಧರಿಸುವುದಿಲ್ಲ.',
  'About this demo': 'ಈ ಮಾದರಿ ಆಪ್ ಬಗ್ಗೆ',
  'The bank form is a sample for a college project.':
      'ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಕಾಲೇಜು ಪ್ರಾಜೆಕ್ಟ್‌ಗಾಗಿ ಮಾಡಿದ ಮಾದರಿ.',
  'Your information': 'ನಿಮ್ಮ ಮಾಹಿತಿ',
  'Avoid entering real sensitive information in this prototype.':
      'ಈ ಮಾದರಿ ಆಪ್‌ನಲ್ಲಿ ನಿಜವಾದ ಗೌಪ್ಯ ಮಾಹಿತಿಯನ್ನು ನಮೂದಿಸಬೇಡಿ.',
  'Official requirements': 'ಅಧಿಕೃತ ಅವಶ್ಯಕತೆಗಳು',
  'Document requirements can vary. Confirm them with the bank or agency.': 'ದಾಖಲೆಗಳ ಅವಶ್ಯಕತೆಗಳು ಬದಲಾಗಬಹುದು. ಬ್ಯಾಂಕ್ ಅಥವಾ ಸಂಸ್ಥೆಯೊಂದಿಗೆ ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Bank services': 'ಬ್ಯಾಂಕ್ ಸೇವೆಗಳು',
  'For bank and service combinations with a mapped official layout, FormSaathi fills selected fields on the bank’s form. Other services use a FormSaathi draft; the published PDFs below are reference copies to view.': 'ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್‌ಗೆ ಕ್ಷೇತ್ರಗಳನ್ನು ಹೊಂದಿಸಿರುವ ಸೇವೆಗಳಲ್ಲಿ FormSaathi ಆಯ್ದ ವಿವರಗಳನ್ನು ತುಂಬುತ್ತದೆ. ಇತರೆ ಸೇವೆಗಳಿಗೆ FormSaathi ಕರಡು ಸಿದ್ಧಪಡಿಸುತ್ತದೆ; ಕೆಳಗಿನ ಪ್ರಕಟಿತ PDF ಗಳು ವೀಕ್ಷಣೆಗೆ ಮಾತ್ರದ ಉಲ್ಲೇಖ ಪ್ರತಿಗಳು.',
  'Published bank forms': 'ಬ್ಯಾಂಕ್ ಪ್ರಕಟಿಸಿದ ಫಾರ್ಮ್‌ಗಳು',
  'View the bank’s original form. Guided filling is available for mapped bank and service combinations.': 'ಬ್ಯಾಂಕ್‌ನ ಮೂಲ ಫಾರ್ಮ್ ನೋಡಿ. ಹೊಂದಾಣಿಕೆ ಮಾಡಿರುವ ಬ್ಯಾಂಕ್ ಮತ್ತು ಸೇವೆಗಳಿಗೆ ಮಾತ್ರ ಮಾರ್ಗದರ್ಶಿತ ಭರ್ತಿ ಲಭ್ಯವಿದೆ.',
  'What would you like to do?': 'ನೀವು ಯಾವ ಸೇವೆ ಪಡೆಯಲು ಬಯಸುತ್ತೀರಿ?',
  'Choose a service to see a sample checklist and prepare a draft.':
      'ಮಾದರಿ ದಾಖಲೆಗಳ ಪಟ್ಟಿಯನ್ನು ನೋಡಿ ಕರಡು ತಯಾರಿಸಲು ಸೇವೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
  'These are general examples, not official bank forms. Use fictional details in this prototype and confirm exact requirements with your bank.': 'ಇವು ಸಾಮಾನ್ಯ ಮಾದರಿಗಳು, ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್‌ಗಳಲ್ಲ. ಈ ಆಪ್‌ನಲ್ಲಿ ಕಲ್ಪಿತ ವಿವರಗಳನ್ನು ಬಳಸಿ; ನಿಖರ ಅವಶ್ಯಕತೆಗಳನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Documents and items to prepare': 'ಸಿದ್ಧಪಡಿಸಬೇಕಾದ ದಾಖಲೆಗಳು ಮತ್ತು ವಸ್ತುಗಳು',
  'Check what the bank requires. Originals may be for viewing only; do not leave originals unless the bank gives an official receipt.': 'ಬ್ಯಾಂಕ್ ಕೇಳುವ ದಾಖಲೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ. ಮೂಲ ದಾಖಲೆಗಳನ್ನು ತೋರಿಸಲು ಮಾತ್ರ ಕೇಳಬಹುದು; ಅಧಿಕೃತ ರಸೀದಿ ಇಲ್ಲದೆ ಮೂಲ ದಾಖಲೆಗಳನ್ನು ನೀಡಬೇಡಿ.',
  'ORIGINAL': 'ಮೂಲ ಪ್ರತಿ',
  'PHOTOCOPY': 'ಜೆರಾಕ್ಸ್ ಪ್ರತಿ',
  'Use fictional details here. Never enter your PIN, password, CVV, or one-time code. This demo does not contact a bank.': 'ಇಲ್ಲಿ ಕಲ್ಪಿತ ವಿವರಗಳನ್ನು ಬಳಸಿ. PIN, ಪಾಸ್‌ವರ್ಡ್, CVV ಅಥವಾ OTP ನಮೂದಿಸಬೇಡಿ. ಈ ಮಾದರಿ ಆಪ್ ಬ್ಯಾಂಕ್‌ಗೆ ಸಂಪರ್ಕಿಸುವುದಿಲ್ಲ.',
  'Fill this sample form': 'ಈ ಮಾದರಿ ಫಾರ್ಮ್ ತುಂಬಿ',
  'Guided form': 'ಹಂತ ಹಂತದ ಫಾರ್ಮ್',
  'For this college demo, enter sample information only.':
      'ಈ ಕಾಲೇಜು ಮಾದರಿಗಾಗಿ ಕಲ್ಪಿತ ಮಾಹಿತಿಯನ್ನು ಮಾತ್ರ ನಮೂದಿಸಿ.',
  'Back': 'ಹಿಂದಕ್ಕೆ',
  'Continue': 'ಮುಂದುವರಿಸಿ',
  'Create draft preview': 'ಕರಡು ಪೂರ್ವವೀಕ್ಷಣೆ ರಚಿಸಿ',
  'Your draft preview': 'ನಿಮ್ಮ ಕರಡು ಪೂರ್ವವೀಕ್ಷಣೆ',
  'Copy each answer into the matching field on your bank’s official form. This preview is not an official bank form and has not been submitted.': 'ಪ್ರತಿ ಉತ್ತರವನ್ನು ಬ್ಯಾಂಕ್‌ನ ಅಧಿಕೃತ ಫಾರ್ಮ್‌ನ ಹೊಂದುವ ಕ್ಷೇತ್ರದಲ್ಲಿ ಬರೆಯಿರಿ. ಇದು ಅಧಿಕೃತ ಫಾರ್ಮ್ ಅಲ್ಲ ಮತ್ತು ಸಲ್ಲಿಸಲಾಗಿಲ್ಲ.',
  'SAMPLE FORM · FIELD-BY-FIELD GUIDE': 'ಮಾದರಿ ಫಾರ್ಮ್ · ಕ್ಷೇತ್ರವಾರು ಮಾರ್ಗದರ್ಶಿ',
  'Write this in the matching field on the bank form.':
      'ಇದನ್ನು ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್‌ನ ಹೊಂದುವ ಕ್ಷೇತ್ರದಲ್ಲಿ ಬರೆಯಿರಿ.',
  'Request letter draft': 'ವಿನಂತಿ ಪತ್ರದ ಕರಡು',
  'For this service, a bank slip or official application form is usually the main document. Ask the branch whether a separate letter is needed.': 'ಈ ಸೇವೆಗೆ ಸಾಮಾನ್ಯವಾಗಿ ಬ್ಯಾಂಕ್ ಸ್ಲಿಪ್ ಅಥವಾ ಅಧಿಕೃತ ಅರ್ಜಿ ಫಾರ್ಮ್ ಮುಖ್ಯ. ಪ್ರತ್ಯೇಕ ಪತ್ರ ಬೇಕೇ ಎಂದು ಶಾಖೆಯಲ್ಲಿ ಕೇಳಿ.',
  'Bring these documents': 'ಈ ದಾಖಲೆಗಳನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ',
  'Save this draft': 'ಈ ಕರಡನ್ನು ಉಳಿಸಿ',
  'Back to my drafts': 'ನನ್ನ ಕರಡುಗಳಿಗೆ ಹಿಂದಿರುಗಿ',
  'Draft saved on this device.': 'ಕರಡು ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ.',
  'Could not save this draft.': 'ಈ ಕರಡನ್ನು ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.',
  'Delete draft': 'ಕರಡನ್ನು ಅಳಿಸಿ',
  'Draft deleted.': 'ಕರಡು ಅಳಿಸಲಾಗಿದೆ.',
  'Edit answers': 'ಉತ್ತರಗಳನ್ನು ತಿದ್ದುಪಡಿ ಮಾಡಿ',
  'Choose bank and branch': 'ಬ್ಯಾಂಕ್ ಮತ್ತು ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
  'Search and select bank branch': 'ಬ್ಯಾಂಕ್ ಶಾಖೆಯನ್ನು ಹುಡುಕಿ ಆಯ್ಕೆಮಾಡಿ',
  'Change bank or branch': 'ಬ್ಯಾಂಕ್ ಅಥವಾ ಶಾಖೆ ಬದಲಾಯಿಸಿ',
  'Find your bank branch': 'ನಿಮ್ಮ ಬ್ಯಾಂಕ್ ಶಾಖೆಯನ್ನು ಹುಡುಕಿ',
  'Search bank, branch, district or IFSC':
      'ಬ್ಯಾಂಕ್, ಶಾಖೆ, ಜಿಲ್ಲೆ ಅಥವಾ IFSC ಹುಡುಕಿ',
  'Popular banks': 'ಜನಪ್ರಿಯ ಬ್ಯಾಂಕ್‌ಗಳು',
  'Type a bank, branch, city, district or IFSC to search.':
      'ಹುಡುಕಲು ಬ್ಯಾಂಕ್, ಶಾಖೆ, ನಗರ, ಜಿಲ್ಲೆ ಅಥವಾ IFSC ಟೈಪ್ ಮಾಡಿ.',
  'Search for the bank and the area. You can search by district too.':
      'ಬ್ಯಾಂಕ್ ಮತ್ತು ಪ್ರದೇಶವನ್ನು ಹುಡುಕಿ. ಜಿಲ್ಲೆ ಹೆಸರಿನಿಂದಲೂ ಹುಡುಕಬಹುದು.',
  'Showing the first 150 matches. Add a district or area to narrow your search.': 'ಮೊದಲ 150 ಫಲಿತಾಂಶಗಳನ್ನು ತೋರಿಸಲಾಗಿದೆ. ಹುಡುಕಾಟವನ್ನು ಕಡಿಮೆ ಮಾಡಲು ಜಿಲ್ಲೆ ಅಥವಾ ಪ್ರದೇಶ ಸೇರಿಸಿ.',
  'matching branches': 'ಹೊಂದುವ ಶಾಖೆಗಳು',
  'Branch list unavailable': 'ಶಾಖೆಗಳ ಪಟ್ಟಿ ಲಭ್ಯವಿಲ್ಲ',
  'No matches found. Check the spelling or try the district name.':
      'ಹೊಂದಾಣಿಕೆ ಸಿಗಲಿಲ್ಲ. ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ ಅಥವಾ ಜಿಲ್ಲೆಯ ಹೆಸರನ್ನು ಪ್ರಯತ್ನಿಸಿ.',
  'Branch details come from a public IFSC directory. Confirm them with your bank.': 'ಶಾಖೆಯ ವಿವರಗಳು ಸಾರ್ವಜನಿಕ IFSC ಪಟ್ಟಿಯಿಂದ ಬಂದಿವೆ. ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Clear search': 'ಹುಡುಕಾಟ ಅಳಿಸಿ',
  'Add': 'ಸೇರಿಸಿ',
  'Enter branch manually': 'ಶಾಖೆಯ ವಿವರವನ್ನು ಕೈಯಾರೆ ನಮೂದಿಸಿ',
  'Search banks': 'ಬ್ಯಾಂಕ್‌ಗಳನ್ನು ಹುಡುಕಿ',
  'Search branches, city or district': 'ಶಾಖೆ, ನಗರ ಅಥವಾ ಜಿಲ್ಲೆಯನ್ನು ಹುಡುಕಿ',
  'Choose a bank': 'ಬ್ಯಾಂಕ್ ಆಯ್ಕೆಮಾಡಿ',
  'Choose a branch': 'ಶಾಖೆ ಆಯ್ಕೆಮಾಡಿ',
  'No matches found. Try another search or enter the branch manually.': 'ಹೊಂದಾಣಿಕೆ ಕಂಡುಬಂದಿಲ್ಲ. ಬೇರೆ ಪದ ಹುಡುಕಿ ಅಥವಾ ಶಾಖೆಯ ವಿವರವನ್ನು ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Branch data uses a public IFSC directory. Verify branch details with your bank.': 'ಶಾಖೆಯ ಮಾಹಿತಿ ಸಾರ್ವಜನಿಕ IFSC ಪಟ್ಟಿಯಿಂದ ಬಂದಿದೆ. ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ವಿವರಗಳನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Could not load the branch list. Enter the branch manually.':
      'ಶಾಖೆ ಪಟ್ಟಿಯನ್ನು ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಶಾಖೆಯ ವಿವರವನ್ನು ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Copy guide text': 'ಮಾರ್ಗದರ್ಶಿ ಪಠ್ಯವನ್ನು ನಕಲಿಸಿ',
  'Prepared details copied.': 'ಸಿದ್ಧಪಡಿಸಿದ ವಿವರಗಳನ್ನು ನಕಲಿಸಲಾಗಿದೆ.',
  'Could not copy. Please try again.':
      'ನಕಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
  'Save and finish later': 'ಉಳಿಸಿ ನಂತರ ಮುಂದುವರಿಸಿ',
  'Progress saved on this device.': 'ಪ್ರಗತಿ ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ.',
  'Requirements vary by bank, branch, account type and applicant. Confirm the current checklist with the bank before visiting.': 'ಬ್ಯಾಂಕ್, ಶಾಖೆ, ಖಾತೆಯ ಪ್ರಕಾರ ಮತ್ತು ಅರ್ಜಿದಾರರ ಆಧಾರದಲ್ಲಿ ಅವಶ್ಯಕತೆಗಳು ಬದಲಾಗುತ್ತವೆ. ಹೋಗುವ ಮೊದಲು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಇತ್ತೀಚಿನ ಪಟ್ಟಿಯನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Read question aloud': 'ಪ್ರಶ್ನೆಯನ್ನು ಧ್ವನಿಯಲ್ಲಿ ಕೇಳಿ',
  'Stop reading': 'ಧ್ವನಿ ನಿಲ್ಲಿಸಿ',
  'Speak your answer': 'ನಿಮ್ಮ ಉತ್ತರವನ್ನು ಮಾತನಾಡಿ',
  'Stop listening': 'ಮೈಕ್ರೊಫೋನ್ ನಿಲ್ಲಿಸಿ',
  'Listening… speak now': 'ಕೇಳುತ್ತಿದ್ದೇವೆ… ಈಗ ಮಾತನಾಡಿ',
  'Tap the microphone and allow access to use voice input.':
      'ಮೈಕ್ರೊಫೋನ್ ಒತ್ತಿ ಮತ್ತು ಧ್ವನಿ ಇನ್‌ಪುಟ್‌ಗೆ ಅನುಮತಿ ನೀಡಿ.',
  'Voice input is not available in this browser or device. You can type your answer instead.': 'ಈ ಬ್ರೌಸರ್ ಅಥವಾ ಸಾಧನದಲ್ಲಿ ಧ್ವನಿ ಇನ್‌ಪುಟ್ ಲಭ್ಯವಿಲ್ಲ. ಬದಲಾಗಿ ಟೈಪ್ ಮಾಡಬಹುದು.',
  'Kannada speech recognition may need Kannada enabled on your device.':
      'ಕನ್ನಡ ಧ್ವನಿ ಗುರುತಿಸುವಿಕೆಗೆ ನಿಮ್ಮ ಸಾಧನದಲ್ಲಿ ಕನ್ನಡ ಸಕ್ರಿಯಗೊಳಿಸಬೇಕಾಗಬಹುದು.',
  'The speech could not be understood. Please try again or type your answer.':
      'ಮಾತು ಅರ್ಥವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ ಅಥವಾ ಉತ್ತರ ಟೈಪ್ ಮಾಡಿ.',
  'Could not read aloud in this language on this device.':
      'ಈ ಸಾಧನದಲ್ಲಿ ಈ ಭಾಷೆಯಲ್ಲಿ ಧ್ವನಿಯಾಗಿ ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.',
  'No Kannada voice is installed or available here. Install a Kannada text-to-speech voice in your device settings, then try again.': 'ಇಲ್ಲಿ ಕನ್ನಡ ಧ್ವನಿ ಲಭ್ಯವಿಲ್ಲ. ಸಾಧನದ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಕನ್ನಡ ಪಠ್ಯ-ಧ್ವನಿ ಆಯ್ಕೆಯನ್ನು ಸ್ಥಾಪಿಸಿ, ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
  'Kannada voice is not available yet. On Android, open Settings > Accessibility > Text-to-speech output, choose your speech engine, and install Kannada voice data. Return to FormSaathi and try again.': 'ಕನ್ನಡ ಧ್ವನಿ ಇನ್ನೂ ಲಭ್ಯವಿಲ್ಲ. Android ನಲ್ಲಿ ಸೆಟ್ಟಿಂಗ್‌ಗಳು > ಪ್ರವೇಶಸಾಧ್ಯತೆ > ಪಠ್ಯದಿಂದ ಧ್ವನಿ ಔಟ್‌ಪುಟ್ ತೆರೆಯಿರಿ, ಧ್ವನಿ ಎಂಜಿನ್ ಆಯ್ಕೆಮಾಡಿ ಮತ್ತು ಕನ್ನಡ ಧ್ವನಿ ಡೇಟಾ ಸ್ಥಾಪಿಸಿ. FormSaathi ಗೆ ಹಿಂದಿರುಗಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
  'No Kannada voice was found in this browser or device. Install a Kannada speech voice in your device speech settings, reopen the app, and try again. Voice availability depends on the speech engine.': 'ಈ ಬ್ರೌಸರ್ ಅಥವಾ ಸಾಧನದಲ್ಲಿ ಕನ್ನಡ ಧ್ವನಿ ಸಿಗಲಿಲ್ಲ. ಸಾಧನದ ಧ್ವನಿ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಕನ್ನಡ ಧ್ವನಿ ಸ್ಥಾಪಿಸಿ, ಆಪ್ ಮತ್ತೆ ತೆರೆಯಿರಿ ಮತ್ತು ಪ್ರಯತ್ನಿಸಿ. ಧ್ವನಿ ಲಭ್ಯತೆ ಎಂಜಿನ್ ಮೇಲೆ ಅವಲಂಬಿತವಾಗಿದೆ.',
  'Take a photo': 'ಫೋಟೋ ತೆಗೆದುಕೊಳ್ಳಿ',
  'Choose from gallery': 'ಗ್ಯಾಲರಿಯಿಂದ ಆಯ್ಕೆಮಾಡಿ',
  'Choose a photo or PDF': 'ಫೋಟೋ ಅಥವಾ PDF ಆಯ್ಕೆಮಾಡಿ',
  'Scan a document': 'ದಾಖಲೆಯನ್ನು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
  'Reading document…': 'ದಾಖಲೆಯನ್ನು ಓದುತ್ತಿದ್ದೇವೆ…',
  'Review scanned details': 'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ',
  'We found possible answers in the image. Check each one before using it.':
      'ಚಿತ್ರದಲ್ಲಿ ಕೆಲವು ಉತ್ತರಗಳು ಕಂಡಿವೆ. ಬಳಸುವ ಮೊದಲು ಪ್ರತಿಯೊಂದನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Selecting the name will also fill other answers detected in this document. Review them as you continue.': 'ಹೆಸರನ್ನು ಆಯ್ಕೆಮಾಡಿದರೆ ಈ ದಾಖಲೆಯಲ್ಲಿ ಕಂಡ ಇತರ ಉತ್ತರಗಳೂ ತುಂಬುತ್ತವೆ. ಮುಂದುವರಿಸುವಾಗ ಅವುಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Other detected answers were added to later questions. Review them as you continue.': 'ಕಂಡ ಇತರ ಉತ್ತರಗಳನ್ನು ಮುಂದಿನ ಪ್ರಶ್ನೆಗಳಿಗೆ ಸೇರಿಸಲಾಗಿದೆ. ಮುಂದುವರಿಸುವಾಗ ಅವುಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Use other detected details': 'ಕಂಡ ಇತರ ವಿವರಗಳನ್ನು ಬಳಸಿ',
  'Choose an option': 'ಒಂದು ಆಯ್ಕೆಯನ್ನು ಆರಿಸಿ',
  'Choose from the listed options': 'ಪಟ್ಟಿಯಲ್ಲಿರುವ ಆಯ್ಕೆಗಳಲ್ಲಿ ಒಂದನ್ನು ಆರಿಸಿ',
  'Download guide as PDF': 'ಮಾರ್ಗದರ್ಶಿಯನ್ನು PDF ಆಗಿ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ',
  'Print or save as PDF': 'PDF ಆಗಿ ಮುದ್ರಿಸಿ ಅಥವಾ ಉಳಿಸಿ',
  'Could not create the PDF. Please try again.':
      'PDF ರಚಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
  'Could not open printing. Please try again.':
      'ಮುದ್ರಣ ತೆರೆಯಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
  'This is a preparation guide, not an official bank form. It has not been submitted.': 'ಇದು ಸಿದ್ಧತಾ ಮಾರ್ಗದರ್ಶಿ ಮಾತ್ರ; ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಅಲ್ಲ. ಇದನ್ನು ಸಲ್ಲಿಸಲಾಗಿಲ್ಲ.',
  'Choose an example account type. The bank may offer different options.': 'ಖಾತೆಯ ಪ್ರಕಾರಕ್ಕೆ ಉದಾಹರಣೆಯ ಆಯ್ಕೆಮಾಡಿ. ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಬೇರೆ ಆಯ್ಕೆಗಳು ಇರಬಹುದು.',
  'Regular savings account': 'ಸಾಮಾನ್ಯ ಉಳಿತಾಯ ಖಾತೆ',
  'Student account (if offered)': 'ವಿದ್ಯಾರ್ಥಿ ಖಾತೆ (ಲಭ್ಯವಿದ್ದರೆ)',
  'Salary account (if offered)': 'ವೇತನ ಖಾತೆ (ಲಭ್ಯವಿದ್ದರೆ)',
  'Withdrawal slip': 'ಹಣ ಹಿಂಪಡೆಯುವ ಸ್ಲಿಪ್',
  'Cheque': 'ಚೆಕ್',
  'Salaried': 'ವೇತನ ಪಡೆಯುವ ಉದ್ಯೋಗಿ',
  'Self-employed': 'ಸ್ವಯಂ ಉದ್ಯೋಗಿ',
  'Student': 'ವಿದ್ಯಾರ್ಥಿ',
  'Retired': 'ನಿವೃತ್ತ',
  'Basic card (if offered)': 'ಮೂಲ ಕಾರ್ಡ್ (ಲಭ್ಯವಿದ್ದರೆ)',
  'Rewards card (if offered)': 'ಬಹುಮಾನ ಕಾರ್ಡ್ (ಲಭ್ಯವಿದ್ದರೆ)',
  'Travel card (if offered)': 'ಪ್ರಯಾಣ ಕಾರ್ಡ್ (ಲಭ್ಯವಿದ್ದರೆ)',
  'Education expenses': 'ಶಿಕ್ಷಣ ವೆಚ್ಚಗಳು',
  'Medical expenses': 'ವೈದ್ಯಕೀಯ ವೆಚ್ಚಗಳು',
  'Home repairs': 'ಮನೆ ದುರಸ್ತಿ',
  'Business expenses': 'ವ್ಯವಹಾರದ ವೆಚ್ಚಗಳು',
  '7 days': '7 ದಿನಗಳು',
  '1 month': '1 ತಿಂಗಳು',
  '3 months': '3 ತಿಂಗಳುಗಳು',
  '6 months': '6 ತಿಂಗಳುಗಳು',
  '1 year': '1 ವರ್ಷ',
  '2 years': '2 ವರ್ಷಗಳು',
  'Monthly': 'ಮಾಸಿಕ',
  'Quarterly': 'ತ್ರೈಮಾಸಿಕ',
  'At maturity': 'ಅವಧಿ ಪೂರ್ಣಗೊಂಡಾಗ',
  'Transfer to linked account': 'ಲಿಂಕ್ ಮಾಡಿದ ಖಾತೆಗೆ ವರ್ಗಾಯಿಸಿ',
  'Request bank cheque': 'ಬ್ಯಾಂಕ್ ಚೆಕ್ ಕೇಳಿ',
  'Other (type below)': 'ಇತರೆ (ಕೆಳಗೆ ನಮೂದಿಸಿ)',
  'Use detected details': 'ಕಂಡ ವಿವರಗಳನ್ನು ಬಳಸಿ',
  'Use text for this answer': 'ಈ ಉತ್ತರಕ್ಕೆ ಪಠ್ಯ ಬಳಸಿ',
  'No clear text was found. Try a brighter, sharper photo.':
      'ಸ್ಪಷ್ಟ ಪಠ್ಯ ಸಿಗಲಿಲ್ಲ. ಹೆಚ್ಚು ಬೆಳಕು ಇರುವ ಸ್ಪಷ್ಟ ಫೋಟೋ ತೆಗೆದು ಪ್ರಯತ್ನಿಸಿ.',
  'This document has no readable text. Use a searchable PDF or a clear photo.': 'ಈ ದಾಖಲೆಯಲ್ಲಿ ಓದಬಹುದಾದ ಪಠ್ಯ ಸಿಗಲಿಲ್ಲ. ಪಠ್ಯ ಹುಡುಕಬಹುದಾದ PDF ಅಥವಾ ಸ್ಪಷ್ಟ ಫೋಟೋ ಬಳಸಿ.',
  'Photo scan error': 'ಫೋಟೋ ಸ್ಕ್ಯಾನ್ ದೋಷ',
  'Choose the correct name': 'ಸರಿಯಾದ ಹೆಸರನ್ನು ಆಯ್ಕೆಮಾಡಿ',
  'Tap the name exactly as it appears on the document.':
      'ದಾಖಲೆಯಲ್ಲಿ ಇರುವ ಹೆಸರನ್ನು ಹಾಗೆಯೇ ಆಯ್ಕೆಮಾಡಿ.',
  'No clear name label was found. Choose the matching line or try a clearer photo.': 'ಹೆಸರಿನ ಲೇಬಲ್ ಸ್ಪಷ್ಟವಾಗಿ ಸಿಗಲಿಲ್ಲ. ಹೊಂದುವ ಸಾಲನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಸ್ಪಷ್ಟ ಫೋಟೋ ಬಳಸಿ.',
  'Photos are processed on this device and are not uploaded or added to drafts by this demo. Use sample documents only.': 'ಫೋಟೋಗಳನ್ನು ಈ ಸಾಧನದಲ್ಲೇ ಸಂಸ್ಕರಿಸಲಾಗುತ್ತದೆ; ಈ ಮಾದರಿ ಆಪ್ ಅವುಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡುವುದಿಲ್ಲ ಅಥವಾ ಕರಡುಗಳಿಗೆ ಸೇರಿಸುವುದಿಲ್ಲ. ಮಾದರಿ ದಾಖಲೆಗಳನ್ನು ಮಾತ್ರ ಬಳಸಿ.',
  'Read this option aloud': 'ಈ ಆಯ್ಕೆಯನ್ನು ಧ್ವನಿಯಲ್ಲಿ ಕೇಳಿ',
  'Accounts': 'ಖಾತೆಗಳು',
  'Everyday banking': 'ದೈನಂದಿನ ಬ್ಯಾಂಕಿಂಗ್',
  'Loans and credit': 'ಸಾಲಗಳು ಮತ್ತು ಕ್ರೆಡಿಟ್',
  'Account changes': 'ಖಾತೆ ಬದಲಾವಣೆಗಳು',
  'Open a savings account': 'ಉಳಿತಾಯ ಖಾತೆ ತೆರೆಯಿರಿ',
  'Apply for a new savings account.': 'ಹೊಸ ಉಳಿತಾಯ ಖಾತೆಗೆ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ.',
  'Deposit cash': 'ನಗದು ಠೇವಣಿ ಮಾಡಿ',
  'Prepare a cash deposit slip and counterfoil.':
      'ನಗದು ಠೇವಣಿ ಚೀಟಿ ಮತ್ತು ಸ್ವೀಕೃತಿ ಭಾಗ ಸಿದ್ಧಪಡಿಸಿ.',
  'Withdraw cash': 'ನಗದು ಹಿಂಪಡೆಯಿರಿ',
  'Understand a withdrawal slip or cheque.':
      'ಹಣ ಹಿಂಪಡೆಯುವ ಚೀಟಿ ಅಥವಾ ಚೆಕ್ ಅರ್ಥಮಾಡಿಕೊಳ್ಳಿ.',
  'Transfer money by NEFT / RTGS': 'NEFT / RTGS ಮೂಲಕ ಹಣ ವರ್ಗಾಯಿಸಿ',
  'Prepare the remitter and beneficiary details requested for a bank transfer.':
      'ಬ್ಯಾಂಕ್ ವರ್ಗಾವಣೆಗೆ ಕಳುಹಿಸುವವರು ಮತ್ತು ಫಲಾನುಭವಿಯ ವಿವರಗಳನ್ನು ಸಿದ್ಧಪಡಿಸಿ.',
  'Apply for a personal loan': 'ವೈಯಕ್ತಿಕ ಸಾಲಕ್ಕೆ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ',
  'Prepare a sample personal loan application.':
      'ವೈಯಕ್ತಿಕ ಸಾಲದ ಮಾದರಿ ಅರ್ಜಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Apply for a credit card': 'ಕ್ರೆಡಿಟ್ ಕಾರ್ಡ್‌ಗೆ ಅರ್ಜಿ ಸಲ್ಲಿಸಿ',
  'Prepare a sample credit card application.':
      'ಕ್ರೆಡಿಟ್ ಕಾರ್ಡ್‌ನ ಮಾದರಿ ಅರ್ಜಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Request a cheque book': 'ಚೆಕ್ ಪುಸ್ತಕಕ್ಕಾಗಿ ವಿನಂತಿಸಿ',
  'Prepare a cheque book request.': 'ಚೆಕ್ ಪುಸ್ತಕದ ವಿನಂತಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Update mobile number': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ನವೀಕರಿಸಿ',
  'Prepare a request to change your registered number.':
      'ನೋಂದಾಯಿತ ಸಂಖ್ಯೆಯನ್ನು ಬದಲಾಯಿಸಲು ವಿನಂತಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Update address': 'ವಿಳಾಸ ನವೀಕರಿಸಿ',
  'Prepare a request to change your address.':
      'ವಿಳಾಸ ಬದಲಾಯಿಸಲು ವಿನಂತಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Open a fixed deposit': 'ನಿಶ್ಚಿತ ಠೇವಣಿ ತೆರೆಯಿರಿ',
  'Prepare a sample fixed deposit request.':
      'ನಿಶ್ಚಿತ ಠೇವಣಿಯ ಮಾದರಿ ವಿನಂತಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Close a bank account': 'ಬ್ಯಾಂಕ್ ಖಾತೆ ಮುಚ್ಚಿ',
  'Prepare an account closure request.': 'ಖಾತೆ ಮುಚ್ಚುವ ವಿನಂತಿ ಸಿದ್ಧಪಡಿಸಿ.',
  'Bank and branch': 'ಬ್ಯಾಂಕ್ ಮತ್ತು ಶಾಖೆ',
  'Does the bank require a form for this request?':
      'ಈ ಬ್ಯಾಂಕ್ ವಿನಂತಿಗೆ ಫಾರ್ಮ್ ಬೇಕೇ?',
  'Yes — scan the bank form': 'ಹೌದು — ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
  'No — skip the bank form': 'ಇಲ್ಲ — ಫಾರ್ಮ್ ಹಂತ ಬಿಟ್ಟುಬಿಡಿ',
  'Scan the bank form': 'ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
  'Open live camera scan': 'ಕ್ಯಾಮೆರಾ ತೆರೆಯಿರಿ ಮತ್ತು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
  'Scan document with camera': 'ಕ್ಯಾಮೆರಾದಿಂದ ದಾಖಲೆ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
  'Tap "Scan document" while answering a question. On Android, the document scanner detects page edges and straightens/crops the page; it may need internet the first time to download the scanner from Google Play services. If it is unavailable, FormSaathi opens the regular camera. OCR runs on the device. You can also choose a photo or PDF. FormSaathi only fills values it recognizes; check each value. If a bank form label is missed, add it manually. Do not scan or enter PINs, passwords, CVV, or OTPs.': 'ಪ್ರಶ್ನೆಗೆ ಉತ್ತರಿಸುವಾಗ “ದಾಖಲೆ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ” ಆಯ್ಕೆಮಾಡಿ. Android ನಲ್ಲಿ ಸ್ಕ್ಯಾನರ್ ಪುಟದ ಅಂಚುಗಳನ್ನು ಗುರುತಿಸಿ ನೇರಗೊಳಿಸಿ ಕತ್ತರಿಸುತ್ತದೆ; ಮೊದಲ ಬಾರಿ Google Play ಸೇವೆಯಿಂದ ಸ್ಕ್ಯಾನರ್ ಪಡೆಯಲು ಇಂಟರ್ನೆಟ್ ಬೇಕಾಗಬಹುದು. ಅದು ಲಭ್ಯವಿಲ್ಲದಿದ್ದರೆ FormSaathi ಸಾಮಾನ್ಯ ಕ್ಯಾಮೆರಾ ತೆರೆಯುತ್ತದೆ. OCR ಸಾಧನದಲ್ಲೇ ನಡೆಯುತ್ತದೆ. ಫೋಟೋ ಅಥವಾ PDF ಕೂಡ ಆಯ್ಕೆಮಾಡಬಹುದು. ಗುರುತಿಸಿದ ವಿವರಗಳನ್ನು ಮಾತ್ರ FormSaathi ತುಂಬುತ್ತದೆ; ಪ್ರತಿಯೊಂದನ್ನು ಪರಿಶೀಲಿಸಿ. ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್‌ನ ಲೇಬಲ್ ತಪ್ಪಿದರೆ ಅದನ್ನು ಕೈಯಾರೆ ಸೇರಿಸಿ. PIN, ಪಾಸ್‌ವರ್ಡ್, CVV ಅಥವಾ OTP ಸ್ಕ್ಯಾನ್ ಅಥವಾ ನಮೂದಿಸಬೇಡಿ.',
  'Choose a photo': 'ಫೋಟೋ ಆಯ್ಕೆಮಾಡಿ',
  'Choose a PDF or image': 'PDF ಅಥವಾ ಚಿತ್ರ ಆಯ್ಕೆಮಾಡಿ',
  'Continue without scanning': 'ಸ್ಕ್ಯಾನ್ ಮಾಡದೆ ಮುಂದುವರಿಸಿ',
  'Use a blank form or slip. Do not scan a card, passbook, PIN, password, CVV, or OTP. Check every suggested field before using it.': 'ಖಾಲಿ ಫಾರ್ಮ್ ಅಥವಾ ಚೀಟಿಯನ್ನು ಬಳಸಿ. ಕಾರ್ಡ್, ಪಾಸ್‌ಬುಕ್, PIN, ಪಾಸ್‌ವರ್ಡ್, CVV ಅಥವಾ OTP ಸ್ಕ್ಯಾನ್ ಮಾಡಬೇಡಿ. ಸೂಚಿಸಿದ ಪ್ರತಿಯೊಂದು ಕ್ಷೇತ್ರವನ್ನೂ ಪರಿಶೀಲಿಸಿ.',
  'Check the detected form fields': 'ಗುರುತಿಸಿದ ಫಾರ್ಮ್ ಕ್ಷೇತ್ರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ',
  'OCR can misread printed text. Uncheck anything that is not a blank field on your form.': 'ಸ್ಕ್ಯಾನಿಂಗ್‌ನಲ್ಲಿ ಮುದ್ರಿತ ಪಠ್ಯ ತಪ್ಪಾಗಿ ಓದಬಹುದು. ನಿಮ್ಮ ಫಾರ್ಮ್‌ನ ಖಾಲಿ ಕ್ಷೇತ್ರವಲ್ಲದ ಯಾವುದನ್ನಾದರೂ ಆಯ್ಕೆ ತೆಗೆದುಹಾಕಿ.',
  'Use selected fields': 'ಆಯ್ದ ಕ್ಷೇತ್ರಗಳನ್ನು ಬಳಸಿ',
  'Form fields added. Review each answer carefully.': 'ಫಾರ್ಮ್ ಕ್ಷೇತ್ರಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ. ಪ್ರತಿಯೊಂದು ಉತ್ತರವನ್ನು ಎಚ್ಚರಿಕೆಯಿಂದ ಪರಿಶೀಲಿಸಿ.',
  'No form field labels were detected. You can continue without scanning.':
      'ಫಾರ್ಮ್ ಕ್ಷೇತ್ರಗಳನ್ನು ಗುರುತಿಸಲಾಗಲಿಲ್ಲ. ಸ್ಕ್ಯಾನ್ ಮಾಡದೆ ಮುಂದುವರಿಯಬಹುದು.',
  'No fields selected. You can continue without scanning.':
      'ಯಾವುದೇ ಕ್ಷೇತ್ರ ಆಯ್ಕೆಮಾಡಿಲ್ಲ. ಸ್ಕ್ಯಾನ್ ಮಾಡದೆ ಮುಂದುವರಿಯಬಹುದು.',
  'Reading form…': 'ಫಾರ್ಮ್ ಓದಲಾಗುತ್ತಿದೆ…',
  'Visit planning & online steps': 'ಭೇಟಿ ಯೋಜನೆ ಮತ್ತು ಆನ್‌ಲೈನ್ ಹಂತಗಳು',
  'Choose a sample visit time, save a demo token, or prepare for an official portal.': 'ಮಾದರಿ ಭೇಟಿ ಸಮಯ ಆಯ್ಕೆಮಾಡಿ, ಡೆಮೊ ಟೋಕನ್ ಉಳಿಸಿ ಅಥವಾ ಅಧಿಕೃತ ಪೋರ್ಟಲ್‌ಗೆ ಸಿದ್ಧರಾಗಿ.',
  'Plan your visit or prepare for an official online service.':
      'ನಿಮ್ಮ ಭೇಟಿಯನ್ನು ಯೋಜಿಸಿ ಅಥವಾ ಅಧಿಕೃತ ಆನ್‌ಲೈನ್ ಸೇವೆಗೆ ಸಿದ್ಧರಾಗಿ.',
  'Slots & tokens': 'ಸಮಯ ಮತ್ತು ಟೋಕನ್‌ಗಳು',
  'Online verification': 'ಆನ್‌ಲೈನ್ ಪರಿಶೀಲನೆ',
  'Prototype slots only': 'ಮಾದರಿ ಸಮಯಗಳು ಮಾತ್ರ',
  'Banks and government offices must connect their official appointment system before real availability or counter tokens can be shown. These sample slots are saved only on this device.': 'ನೈಜ ಲಭ್ಯತೆ ಅಥವಾ ಕೌಂಟರ್ ಟೋಕನ್ ತೋರಿಸಲು ಬ್ಯಾಂಕ್ ಅಥವಾ ಸರ್ಕಾರಿ ಕಚೇರಿಯ ಅಧಿಕೃತ ಅಪಾಯಿಂಟ್‌ಮೆಂಟ್ ವ್ಯವಸ್ಥೆ ಸಂಪರ್ಕಿಸಬೇಕು. ಈ ಮಾದರಿ ಸಮಯಗಳು ಈ ಸಾಧನದಲ್ಲಷ್ಟೇ ಉಳಿಯುತ್ತವೆ.',
  'Service provider': 'ಸೇವಾ ಸಂಸ್ಥೆ',
  'Government service center': 'ಸರ್ಕಾರಿ ಸೇವಾ ಕೇಂದ್ರ',
  'What do you need to do?': 'ನಿಮಗೆ ಯಾವ ಸೇವೆ ಬೇಕು?',
  'Account opening': 'ಖಾತೆ ತೆರೆಯುವುದು',
  'Cash deposit': 'ನಗದು ಠೇವಣಿ',
  'Cash withdrawal': 'ನಗದು ಹಿಂಪಡೆಯುವುದು',
  'NEFT / RTGS / IMPS': 'NEFT / RTGS / IMPS',
  'Loan enquiry': 'ಸಾಲ ವಿಚಾರಣೆ',
  'Other bank service': 'ಇತರೆ ಬ್ಯಾಂಕ್ ಸೇವೆ',
  'Certificate or government form': 'ಪ್ರಮಾಣಪತ್ರ ಅಥವಾ ಸರ್ಕಾರಿ ಫಾರ್ಮ್',
  'Aadhaar enrolment or update': 'ಆಧಾರ್ ನೋಂದಣಿ ಅಥವಾ ನವೀಕರಣ',
  'Application document check': 'ಅರ್ಜಿ ದಾಖಲೆ ಪರಿಶೀಲನೆ',
  'Other government service': 'ಇತರೆ ಸರ್ಕಾರಿ ಸೇವೆ',
  'Bank or office name': 'ಬ್ಯಾಂಕ್ ಅಥವಾ ಕಚೇರಿ ಹೆಸರು',
  'Area or branch location': 'ಪ್ರದೇಶ ಅಥವಾ ಶಾಖೆಯ ಸ್ಥಳ',
  'Choose visit date': 'ಭೇಟಿ ದಿನಾಂಕ ಆಯ್ಕೆಮಾಡಿ',
  'Choose a sample time': 'ಮಾದರಿ ಸಮಯ ಆಯ್ಕೆಮಾಡಿ',
  'Save visit plan and demo token': 'ಭೇಟಿ ಯೋಜನೆ ಮತ್ತು ಡೆಮೊ ಟೋಕನ್ ಉಳಿಸಿ',
  'Saved visit plans': 'ಉಳಿಸಿದ ಭೇಟಿ ಯೋಜನೆಗಳು',
  'Your saved visit plans will appear here.':
      'ನಿಮ್ಮ ಉಳಿಸಿದ ಭೇಟಿ ಯೋಜನೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.',
  'Visit plan saved': 'ಭೇಟಿ ಯೋಜನೆ ಉಳಿಸಲಾಗಿದೆ',
  'Preparation token': 'ಸಿದ್ಧತಾ ಟೋಕನ್',
  'This is a FormSaathi demo token only. It does not reserve a real slot or give queue priority.': 'ಇದು FormSaathi ಡೆಮೊ ಟೋಕನ್ ಮಾತ್ರ. ನೈಜ ಸಮಯವನ್ನು ಕಾಯ್ದಿರಿಸುವುದಿಲ್ಲ ಅಥವಾ ಸರದಿ ಆದ್ಯತೆ ನೀಡುವುದಿಲ್ಲ.',
  'Demo token only — not an official queue token.':
      'ಡೆಮೊ ಟೋಕನ್ ಮಾತ್ರ — ಅಧಿಕೃತ ಸರದಿ ಟೋಕನ್ ಅಲ್ಲ.',
  'Online checks need official systems':
      'ಆನ್‌ಲೈನ್ ಪರಿಶೀಲನೆಗೆ ಅಧಿಕೃತ ವ್ಯವಸ್ಥೆ ಅಗತ್ಯ',
  'FormSaathi can prepare your checklist and open an official portal. Only that bank or government portal can verify identity or accept an application. Some services still require originals, biometrics, a signature, or an in-person visit.': 'FormSaathi ದಾಖಲೆ ಪಟ್ಟಿಯನ್ನು ಸಿದ್ಧಪಡಿಸಿ ಅಧಿಕೃತ ಪೋರ್ಟಲ್ ತೆರೆಯಬಹುದು. ಗುರುತನ್ನು ಪರಿಶೀಲಿಸಲು ಅಥವಾ ಅರ್ಜಿ ಸ್ವೀಕರಿಸಲು ಆ ಬ್ಯಾಂಕ್ ಅಥವಾ ಸರ್ಕಾರಿ ಪೋರ್ಟಲ್ ಮಾತ್ರ ಸಾಧ್ಯ. ಕೆಲವು ಸೇವೆಗಳಿಗೆ ಮೂಲ ದಾಖಲೆ, ಬಯೋಮೆಟ್ರಿಕ್, ಸಹಿ ಅಥವಾ ನೇರ ಭೇಟಿ ಬೇಕಾಗುತ್ತದೆ.',
  'Choose a government service': 'ಸರ್ಕಾರಿ ಸೇವೆ ಆಯ್ಕೆಮಾಡಿ',
  'Prepare these documents': 'ಈ ದಾಖಲೆಗಳನ್ನು ಸಿದ್ಧಪಡಿಸಿ',
  'I completed the step on the official portal':
      'ಅಧಿಕೃತ ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ಹಂತ ಪೂರ್ಣಗೊಳಿಸಿದ್ದೇನೆ',
  'This is your own progress note. FormSaathi cannot see or confirm the portal result.': 'ಇದು ನಿಮ್ಮ ಪ್ರಗತಿ ಟಿಪ್ಪಣಿ ಮಾತ್ರ. FormSaathi ಪೋರ್ಟಲ್ ಫಲಿತಾಂಶವನ್ನು ನೋಡಲು ಅಥವಾ ಖಚಿತಪಡಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.',
  'For bank verification, use your bank’s official app or website. FormSaathi never asks for your OTP, PIN, CVV, or password.': 'ಬ್ಯಾಂಕ್ ಪರಿಶೀಲನೆಗೆ ನಿಮ್ಮ ಬ್ಯಾಂಕ್‌ನ ಅಧಿಕೃತ ಆಪ್ ಅಥವಾ ವೆಬ್‌ಸೈಟ್ ಬಳಸಿ. FormSaathi ಎಂದಿಗೂ OTP, PIN, CVV ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ಕೇಳುವುದಿಲ್ಲ.',
  'Portal link copied. Open it in your browser.':
      'ಪೋರ್ಟಲ್ ಲಿಂಕ್ ನಕಲಿಸಲಾಗಿದೆ. ಅದನ್ನು ಬ್ರೌಸರ್‌ನಲ್ಲಿ ತೆರೆಯಿರಿ.',
  'Enter the institution and area first.': 'ಮೊದಲು ಸಂಸ್ಥೆ ಮತ್ತು ಪ್ರದೇಶ ನಮೂದಿಸಿ.',
  'Remove plan': 'ಯೋಜನೆ ತೆಗೆದುಹಾಕಿ',
  'The photo was readable, but no supported details were recognized. Try a clearer, closer photo or enter the answer manually.': 'ಫೋಟೋ ಓದಬಹುದಾಗಿತ್ತು, ಆದರೆ ಬೆಂಬಲಿತ ವಿವರಗಳು ಗುರುತಿಸಲಿಲ್ಲ. ಸ್ಪಷ್ಟವಾದ ಹತ್ತಿರದ ಫೋಟೋ ಪ್ರಯತ್ನಿಸಿ ಅಥವಾ ಉತ್ತರವನ್ನು ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'The enhanced scanner is unavailable right now. Opening the regular camera instead.':
      'ಸುಧಾರಿತ ಸ್ಕ್ಯಾನರ್ ಈಗ ಲಭ್ಯವಿಲ್ಲ. ಸಾಮಾನ್ಯ ಕ್ಯಾಮೆರಾವನ್ನು ತೆರೆಯಲಾಗುತ್ತಿದೆ.',
  'Text was recognized, but it did not match a question in this form. Please enter the answer manually.': 'ಪಠ್ಯವನ್ನು ಗುರುತಿಸಲಾಗಿದೆ, ಆದರೆ ಈ ಫಾರ್ಮ್‌ನ ಪ್ರಶ್ನೆಗೆ ಹೊಂದಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಉತ್ತರವನ್ನು ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Scan complete. Please verify the filled answers.':
      'ಸ್ಕ್ಯಾನ್ ಪೂರ್ಣಗೊಂಡಿದೆ. ತುಂಬಿದ ಉತ್ತರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Review scanned answers': 'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಉತ್ತರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ',
  'Check and edit the values found in your scan before filling them into the form.': 'ಫಾರ್ಮ್‌ಗೆ ತುಂಬುವ ಮೊದಲು ನಿಮ್ಮ ಸ್ಕ್ಯಾನ್‌ನಲ್ಲಿ ಕಂಡುಬಂದ ಮೌಲ್ಯಗಳನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ತಿದ್ದುಪಡಿ ಮಾಡಿ.',
  'Apply selected answers': 'ಆಯ್ದ ಉತ್ತರಗಳನ್ನು ಅನ್ವಯಿಸಿ',
  'No scanned answers were applied.':
      'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಯಾವುದೇ ಉತ್ತರಗಳನ್ನು ಅನ್ವಯಿಸಲಾಗಿಲ್ಲ.',
  'Applied scanned answers to the form.':
      'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಉತ್ತರಗಳನ್ನು ಫಾರ್ಮ್‌ಗೆ ತುಂಬಲಾಗಿದೆ.',
  'Text read from the scan:': 'ಸ್ಕ್ಯಾನ್‌ನಿಂದ ಓದಿದ ಪಠ್ಯ:',
  'Add a field label if the scan missed it. Put one label on each line.': 'ಸ್ಕ್ಯಾನ್‌ನಲ್ಲಿ ತಪ್ಪಿದ ಕ್ಷೇತ್ರದ ಹೆಸರನ್ನು ಸೇರಿಸಿ. ಪ್ರತಿ ಸಾಲಿನಲ್ಲಿ ಒಂದು ಹೆಸರು ಬರೆಯಿರಿ.',
  'For example: Account number': 'ಉದಾಹರಣೆ: ಖಾತೆ ಸಂಖ್ಯೆ',
  'Staff demo': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊ',
  'Staff demo access': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊ ಪ್ರವೇಶ',
  'Demo access only. This is not an employee account.':
      'ಡೆಮೊ ಪ್ರವೇಶ ಮಾತ್ರ. ಇದು ಉದ್ಯೋಗಿಯ ನಿಜವಾದ ಖಾತೆಯಲ್ಲ.',
  'Demo staff ID': 'ಡೆಮೊ ಸಿಬ್ಬಂದಿ ಐಡಿ',
  'Demo access code': 'ಡೆಮೊ ಪ್ರವೇಶ ಕೋಡ್',
  'Demo ID': 'ಡೆಮೊ ಐಡಿ',
  'Code': 'ಕೋಡ್',
  'Enter demo staff mode': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊಗೆ ಪ್ರವೇಶಿಸಿ',
  'Demo login did not match. Try the sample ID and code.':
      'ಡೆಮೊ ಲಾಗಿನ್ ಹೊಂದಲಿಲ್ಲ. ಮಾದರಿ ಐಡಿ ಮತ್ತು ಕೋಡ್ ಪ್ರಯತ್ನಿಸಿ.',
  'Staff demo desk': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊ ಕೌಂಟರ್',
  'Publish slots for the customer view, then follow each demo token from booking to counter service. This staff board is stored on this device only.': 'ಗ್ರಾಹಕರ ವೀಕ್ಷಣೆಗೆ ಸಮಯಗಳನ್ನು ಪ್ರಕಟಿಸಿ; ಪ್ರತಿ ಡೆಮೊ ಟೋಕನ್ ಅನ್ನು ಕಾಯ್ದಿರಿಸುವಿಕೆಯಿಂದ ಕೌಂಟರ್ ಸೇವೆಯವರೆಗೆ ಗಮನಿಸಿ. ಈ ಸಿಬ್ಬಂದಿ ಫಲಕ ಈ ಸಾಧನದಲ್ಲಷ್ಟೇ ಉಳಿಯುತ್ತದೆ.',
  'Publish a visit slot': 'ಭೇಟಿ ಸಮಯ ಪ್ರಕಟಿಸಿ',
  'Service': 'ಸೇವೆ',
  'Slot date': 'ಸಮಯದ ದಿನಾಂಕ',
  'Choose time': 'ಸಮಯ ಆಯ್ಕೆಮಾಡಿ',
  'Counter': 'ಕೌಂಟರ್',
  'Places': 'ಸ್ಥಾನಗಳು',
  'Publish demo slot': 'ಡೆಮೊ ಸಮಯ ಪ್ರಕಟಿಸಿ',
  'Published slots': 'ಪ್ರಕಟಿಸಿದ ಸಮಯಗಳು',
  'No demo slots published yet.': 'ಇನ್ನೂ ಡೆಮೊ ಸಮಯ ಪ್ರಕಟಿಸಿಲ್ಲ.',
  'Token queue': 'ಟೋಕನ್ ಸರದಿ',
  'open': 'ತೆರೆದಿವೆ',
  'Customer bookings will appear here.':
      'ಗ್ರಾಹಕರ ಕಾಯ್ದಿರಿಸುವಿಕೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.',
  'Exit staff demo mode': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊದಿಂದ ನಿರ್ಗಮಿಸಿ',
  'Enter an office, area and a capacity from 1 to 200.':
      'ಕಚೇರಿ, ಪ್ರದೇಶ ಮತ್ತು 1 ರಿಂದ 200 ರವರೆಗಿನ ಸಾಮರ್ಥ್ಯ ನಮೂದಿಸಿ.',
  'Demo slot published for customer view.':
      'ಗ್ರಾಹಕರ ವೀಕ್ಷಣೆಗೆ ಡೆಮೊ ಸಮಯ ಪ್ರಕಟಿಸಲಾಗಿದೆ.',
  'Remove slot': 'ಸಮಯ ತೆಗೆದುಹಾಕಿ',
  'places left': 'ಸ್ಥಾನಗಳು ಉಳಿದಿವೆ',
  'Book this demo slot': 'ಈ ಡೆಮೊ ಸಮಯ ಕಾಯ್ದಿರಿಸಿ',
  'Demo booking board': 'ಡೆಮೊ ಕಾಯ್ದಿರಿಸುವಿಕೆ ಫಲಕ',
  'Slots published in Staff demo mode appear here on this device. A real booking needs the institution’s approved appointment system.': 'ಸಿಬ್ಬಂದಿ ಡೆಮೊದಲ್ಲಿ ಪ್ರಕಟಿಸಿದ ಸಮಯಗಳು ಈ ಸಾಧನದಲ್ಲಿ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ. ನೈಜ ಕಾಯ್ದಿರಿಸುವಿಕೆಗೆ ಸಂಸ್ಥೆಯ ಅನುಮೋದಿತ ಅಪಾಯಿಂಟ್‌ಮೆಂಟ್ ವ್ಯವಸ್ಥೆ ಅಗತ್ಯ.',
  'Slots published by demo staff': 'ಡೆಮೊ ಸಿಬ್ಬಂದಿ ಪ್ರಕಟಿಸಿದ ಸಮಯಗಳು',
  'No open slots for this service and date. Staff can publish a demo slot.': 'ಈ ಸೇವೆ ಮತ್ತು ದಿನಾಂಕಕ್ಕೆ ತೆರೆದ ಸಮಯಗಳಿಲ್ಲ. ಸಿಬ್ಬಂದಿ ಡೆಮೊ ಸಮಯ ಪ್ರಕಟಿಸಬಹುದು.',
  'Status': 'ಸ್ಥಿತಿ',
  'Booked': 'ಕಾಯ್ದಿರಿಸಲಾಗಿದೆ',
  'Arrived': 'ಬಂದಿದ್ದಾರೆ',
  'Called to counter': 'ಕೌಂಟರ್‌ಗೆ ಕರೆಯಲಾಗಿದೆ',
  'Completed': 'ಪೂರ್ಣಗೊಂಡಿದೆ',
  'Mark customer arrived': 'ಗ್ರಾಹಕರು ಬಂದಿದ್ದಾರೆ ಎಂದು ಗುರುತಿಸಿ',
  'Call to counter': 'ಕೌಂಟರ್‌ಗೆ ಕರೆ ಮಾಡಿ',
  'Mark service completed': 'ಸೇವೆ ಪೂರ್ಣವಾಗಿದೆ ಎಂದು ಗುರುತಿಸಿ',
  'Search institution or area': 'ಸಂಸ್ಥೆ ಅಥವಾ ಪ್ರದೇಶ ಹುಡುಕಿ',
  'This demo slot is already published.': 'ಈ ಡೆಮೊ ಸಮಯ ಈಗಾಗಲೇ ಪ್ರಕಟಿಸಲಾಗಿದೆ.',
  'Counter is serving another token.':
      'ಕೌಂಟರ್‌ನಲ್ಲಿ ಇನ್ನೊಂದು ಟೋಕನ್‌ಗೆ ಸೇವೆ ನೀಡಲಾಗುತ್ತಿದೆ.',
  'Wait for earlier tokens.': 'ಹಿಂದಿನ ಟೋಕನ್‌ಗಳಿಗಾಗಿ ಕಾಯಿರಿ.',
  'Will new features appear without updating the app?':
      'ಆಪ್ ಅಪ್‌ಡೇಟ್ ಮಾಡದೆ ಹೊಸ ವೈಶಿಷ್ಟ್ಯಗಳು ಕಾಣಿಸುತ್ತವೆಯೇ?',
  'New slots and service information can update from a shared online service once one is connected. New app features and code still need an app update through Google Play or the App Store. This project does not have a bank/government server or store release connection yet.': 'ಹಂಚಿದ ಆನ್‌ಲೈನ್ ಸೇವೆ ಸಂಪರ್ಕಿಸಿದ ನಂತರ ಹೊಸ ಸಮಯಗಳು ಮತ್ತು ಸೇವಾ ಮಾಹಿತಿ ಅಪ್‌ಡೇಟ್ ಆಗಬಹುದು. ಹೊಸ ವೈಶಿಷ್ಟ್ಯಗಳು ಮತ್ತು ಕೋಡ್‌ಗೆ Google Play ಅಥವಾ App Store ಮೂಲಕ ಆಪ್ ಅಪ್‌ಡೇಟ್ ಬೇಕು. ಈ ಪ್ರಾಜೆಕ್ಟ್‌ಗೆ ಇನ್ನೂ ಬ್ಯಾಂಕ್/ಸರ್ಕಾರಿ ಸರ್ವರ್ ಅಥವಾ ಸ್ಟೋರ್ ಬಿಡುಗಡೆ ಸಂಪರ್ಕವಿಲ್ಲ.',
  'Choose or enter a bank and branch':
      'ಬ್ಯಾಂಕ್ ಮತ್ತು ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ನಮೂದಿಸಿ',
  'Select your bank and branch from the Karnataka list, or enter them manually.': 'ಕರ್ನಾಟಕ ಪಟ್ಟಿಯಿಂದ ಬ್ಯಾಂಕ್ ಮತ್ತು ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Select the branch where you will make the deposit, or enter it manually.':
      'ಠೇವಣಿ ಮಾಡುವ ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Select the branch where you will withdraw cash, or enter it manually.':
      'ಹಣ ತೆಗೆಯುವ ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'Select the branch that maintains your account, or enter it manually.':
      'ನಿಮ್ಮ ಖಾತೆಯ ಶಾಖೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಕೈಯಾರೆ ನಮೂದಿಸಿ.',
  'e.g. Example Bank, Main Street': 'ಉದಾ. ಉದಾಹರಣೆ ಬ್ಯಾಂಕ್, ಮುಖ್ಯ ರಸ್ತೆ',
  'Full name': 'ಪೂರ್ಣ ಹೆಸರು',
  'Write your name exactly as it appears on your identity document.':
      'ಗುರುತಿನ ದಾಖಲೆಯಲ್ಲಿ ಇರುವಂತೆಯೇ ನಿಮ್ಮ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.',
  'Use your name as shown on your identity document.':
      'ಗುರುತಿನ ದಾಖಲೆಯಲ್ಲಿರುವ ಹೆಸರನ್ನು ಬಳಸಿ.',
  'e.g. Asha Kumar': 'ಉದಾ. ಆಶಾ ಕುಮಾರ್',
  'Sample name': 'ಕಲ್ಪಿತ ಹೆಸರು',
  'Date of birth': 'ಜನ್ಮ ದಿನಾಂಕ',
  'Use the date format requested on the bank form.':
      'ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಕೇಳುವ ದಿನಾಂಕದ ಮಾದರಿಯನ್ನು ಬಳಸಿ.',
  'DD / MM / YYYY': 'ದಿನ / ತಿಂಗಳು / ವರ್ಷ',
  'Mobile number': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
  'Use a fictional number in this demo.':
      'ಈ ಮಾದರಿಯಲ್ಲಿ ಕಲ್ಪಿತ ಸಂಖ್ಯೆಯನ್ನು ಬಳಸಿ.',
  '10-digit sample number': '10 ಅಂಕಿಯ ಕಲ್ಪಿತ ಸಂಖ್ಯೆ',
  'Sample number': 'ಕಲ್ಪಿತ ಸಂಖ್ಯೆ',
  'Current address': 'ಪ್ರಸ್ತುತ ವಿಳಾಸ',
  'Include house or street, area, city, state and PIN code.':
      'ಮನೆ ಅಥವಾ ರಸ್ತೆ, ಪ್ರದೇಶ, ನಗರ, ರಾಜ್ಯ ಮತ್ತು ಪಿನ್ ಕೋಡ್ ಸೇರಿಸಿ.',
  'Enter your current residential address.':
      'ನಿಮ್ಮ ಪ್ರಸ್ತುತ ವಾಸದ ವಿಳಾಸ ನಮೂದಿಸಿ.',
  'Sample address': 'ಕಲ್ಪಿತ ವಿಳಾಸ',
  'Account type requested': 'ಬೇಕಾದ ಖಾತೆಯ ಪ್ರಕಾರ',
  'For example, regular savings or student account. Ask the bank about eligibility.': 'ಉದಾಹರಣೆಗೆ ಸಾಮಾನ್ಯ ಉಳಿತಾಯ ಅಥವಾ ವಿದ್ಯಾರ್ಥಿ ಖಾತೆ. ಅರ್ಹತೆಯನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಕೇಳಿ.',
  'e.g. Savings account': 'ಉದಾ. ಉಳಿತಾಯ ಖಾತೆ',
  'Account holder name': 'ಖಾತೆದಾರರ ಹೆಸರು',
  'Write the name linked to the account.': 'ಖಾತೆಗೆ ಸಂಬಂಧಿಸಿದ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.',
  'Account number': 'ಖಾತೆ ಸಂಖ್ಯೆ',
  'Sample account number': 'ಕಲ್ಪಿತ ಖಾತೆ ಸಂಖ್ಯೆ',
  'Deposit amount': 'ಠೇವಣಿ ಮೊತ್ತ',
  'Enter the amount in figures as requested on the slip.':
      'ಚೀಟಿ ಕೇಳುವಂತೆ ಮೊತ್ತವನ್ನು ಅಂಕಿಗಳಲ್ಲಿ ನಮೂದಿಸಿ.',
  'Depositor name': 'ಠೇವಣಿದಾರರ ಹೆಸರು',
  'If you are depositing for someone else, enter your name.':
      'ಬೇರೆಯವರಿಗಾಗಿ ಠೇವಣಿ ಮಾಡುತ್ತಿದ್ದರೆ ನಿಮ್ಮ ಹೆಸರನ್ನು ನಮೂದಿಸಿ.',
  'Your sample name': 'ನಿಮ್ಮ ಕಲ್ಪಿತ ಹೆಸರು',
  'Withdrawal amount': 'ಹಿಂಪಡೆಯುವ ಮೊತ್ತ',
  'Enter the amount in figures; the bank slip may also request words.':
      'ಮೊತ್ತವನ್ನು ಅಂಕಿಗಳಲ್ಲಿ ನಮೂದಿಸಿ; ಬ್ಯಾಂಕ್ ಚೀಟಿ ಪದಗಳಲ್ಲಿಯೂ ಕೇಳಬಹುದು.',
  'Withdrawal method': 'ಹಣ ಹಿಂಪಡೆಯುವ ವಿಧಾನ',
  'Choose the method the branch accepts.': 'ಶಾಖೆ ಸ್ವೀಕರಿಸುವ ವಿಧಾನ ಆಯ್ಕೆಮಾಡಿ.',
  'Withdrawal slip or cheque': 'ಹಿಂಪಡೆಯುವ ಚೀಟಿ ಅಥವಾ ಚೆಕ್',
  'Employer or occupation': 'ಉದ್ಯೋಗದಾತ ಅಥವಾ ವೃತ್ತಿ',
  'For example, salaried, self-employed or student.':
      'ಉದಾಹರಣೆಗೆ ಸಂಬಳದ ಕೆಲಸ, ಸ್ವಯಂ ಉದ್ಯೋಗ ಅಥವಾ ವಿದ್ಯಾರ್ಥಿ.',
  'Occupation': 'ವೃತ್ತಿ',
  'Monthly income': 'ಮಾಸಿಕ ಆದಾಯ',
  'Enter an approximate sample amount.': 'ಅಂದಾಜು ಕಲ್ಪಿತ ಮೊತ್ತ ನಮೂದಿಸಿ.',
  'Loan amount requested': 'ಬೇಕಾದ ಸಾಲದ ಮೊತ್ತ',
  'This is a request; the bank decides eligibility and terms.':
      'ಇದು ವಿನಂತಿ ಮಾತ್ರ; ಅರ್ಹತೆ ಮತ್ತು ಷರತ್ತುಗಳನ್ನು ಬ್ಯಾಂಕ್ ನಿರ್ಧರಿಸುತ್ತದೆ.',
  'Loan purpose': 'ಸಾಲದ ಉದ್ದೇಶ',
  'Briefly explain what the loan is for.':
      'ಸಾಲ ಏಕೆ ಬೇಕೆಂದು ಸಂಕ್ಷಿಪ್ತವಾಗಿ ತಿಳಿಸಿ.',
  'e.g. Education expenses': 'ಉದಾ. ಶಿಕ್ಷಣದ ವೆಚ್ಚ',
  'Employment type': 'ಉದ್ಯೋಗದ ಪ್ರಕಾರ',
  'For example, salaried or self-employed.':
      'ಉದಾಹರಣೆಗೆ ಸಂಬಳದ ಕೆಲಸ ಅಥವಾ ಸ್ವಯಂ ಉದ್ಯೋಗ.',
  'Card type requested': 'ಬೇಕಾದ ಕಾರ್ಡ್ ಪ್ರಕಾರ',
  'The bank can explain available cards and fees.':
      'ಲಭ್ಯವಿರುವ ಕಾರ್ಡ್‌ಗಳು ಮತ್ತು ಶುಲ್ಕಗಳನ್ನು ಬ್ಯಾಂಕ್ ವಿವರಿಸುತ್ತದೆ.',
  'e.g. Basic card': 'ಉದಾ. ಮೂಲ ಕಾರ್ಡ್',
  'Number of cheque leaves': 'ಚೆಕ್ ಹಾಳೆಗಳ ಸಂಖ್ಯೆ',
  'Select a quantity offered by your bank.':
      'ನಿಮ್ಮ ಬ್ಯಾಂಕ್ ನೀಡುವ ಸಂಖ್ಯೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
  'Delivery address': 'ವಿತರಣೆಯ ವಿಳಾಸ',
  'Enter where the bank should send the cheque book, if delivery is offered.':
      'ವಿತರಣೆ ಇದ್ದರೆ ಚೆಕ್ ಪುಸ್ತಕ ಕಳುಹಿಸಬೇಕಾದ ವಿಳಾಸ ನಮೂದಿಸಿ.',
  'Old mobile number': 'ಹಳೆಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
  'Old sample number': 'ಹಳೆಯ ಕಲ್ಪಿತ ಸಂಖ್ಯೆ',
  'New mobile number': 'ಹೊಸ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
  'New sample number': 'ಹೊಸ ಕಲ್ಪಿತ ಸಂಖ್ಯೆ',
  'Current address on bank record': 'ಬ್ಯಾಂಕ್ ದಾಖಲೆಯಲ್ಲಿರುವ ವಿಳಾಸ',
  'Enter the old address.': 'ಹಳೆಯ ವಿಳಾಸ ನಮೂದಿಸಿ.',
  'Old sample address': 'ಹಳೆಯ ಕಲ್ಪಿತ ವಿಳಾಸ',
  'New address': 'ಹೊಸ ವಿಳಾಸ',
  'Enter the address you want the bank to update.':
      'ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ನವೀಕರಿಸಬೇಕಾದ ವಿಳಾಸ ನಮೂದಿಸಿ.',
  'New sample address': 'ಹೊಸ ಕಲ್ಪಿತ ವಿಳಾಸ',
  'Amount to deposit': 'ಠೇವಣಿ ಮಾಡುವ ಮೊತ್ತ',
  'Deposit period': 'ಠೇವಣಿ ಅವಧಿ',
  'Choose a period offered by the bank.': 'ಬ್ಯಾಂಕ್ ನೀಡುವ ಅವಧಿಯನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
  'Interest payout preference': 'ಬಡ್ಡಿ ಪಾವತಿ ಆಯ್ಕೆ',
  'Ask the bank about available payout choices.':
      'ಲಭ್ಯವಿರುವ ಪಾವತಿ ಆಯ್ಕೆಗಳನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಕೇಳಿ.',
  'Linked account number': 'ಸಂಬಂಧಿತ ಖಾತೆ ಸಂಖ್ಯೆ',
  'Reason for closure': 'ಮುಚ್ಚುವ ಕಾರಣ',
  'A short reason may be requested.': 'ಸಂಕ್ಷಿಪ್ತ ಕಾರಣ ಕೇಳಬಹುದು.',
  'Optional reason': 'ಐಚ್ಛಿಕ ಕಾರಣ',
  'How should remaining balance be handled?': 'ಉಳಿದ ಹಣವನ್ನು ಹೇಗೆ ನಿರ್ವಹಿಸಬೇಕು?',
  'Ask the bank what options are available.':
      'ಲಭ್ಯವಿರುವ ಆಯ್ಕೆಗಳನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಕೇಳಿ.',
  'Transfer or pay out as advised': 'ಸಲಹೆಯಂತೆ ವರ್ಗಾಯಿಸಿ ಅಥವಾ ಪಾವತಿಸಿ',
  'Identity and address proof accepted by your bank':
      'ಬ್ಯಾಂಕ್ ಸ್ವೀಕರಿಸುವ ಗುರುತು ಮತ್ತು ವಿಳಾಸದ ದಾಖಲೆ',
  'Bring the original for bank verification.':
      'ಬ್ಯಾಂಕ್ ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆಯನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry a photocopy; ask the bank whether it must be self-attested.':
      'ಜೆರಾಕ್ಸ್ ಪ್ರತಿ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ; ಸ್ವಯಂ ದೃಢೀಕರಣ ಬೇಕೇ ಎಂದು ಕೇಳಿ.',
  'Accepted documents vary by bank and service.':
      'ಸ್ವೀಕರಿಸುವ ದಾಖಲೆಗಳು ಬ್ಯಾಂಕ್ ಮತ್ತು ಸೇವೆಯ ಪ್ರಕಾರ ಬದಲಾಗುತ್ತವೆ.',
  'PAN card or Form 60, if applicable': 'ಅನ್ವಯಿಸಿದರೆ PAN ಕಾರ್ಡ್ ಅಥವಾ Form 60',
  'Bring original if available.': 'ಇದ್ದರೆ ಮೂಲ ದಾಖಲೆಯನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry a photocopy if requested.': 'ಕೇಳಿದರೆ ಜೆರಾಕ್ಸ್ ಪ್ರತಿ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Confirm the bank’s current KYC requirements.':
      'ಬ್ಯಾಂಕ್‌ನ ಇತ್ತೀಚಿನ KYC ಅವಶ್ಯಕತೆಗಳನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Recent passport-size photographs': 'ಇತ್ತೀಚಿನ ಪಾಸ್‌ಪೋರ್ಟ್ ಅಳತೆಯ ಫೋಟೋಗಳು',
  'Bring originals.': 'ಮೂಲ ಫೋಟೋಗಳನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry 2 recent copies as a sample; confirm quantity.': 'ಮಾದರಿಗಾಗಿ 2 ಇತ್ತೀಚಿನ ಪ್ರತಿಗಳನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ; ಸಂಖ್ಯೆಯನ್ನು ಖಚಿತಪಡಿಸಿ.',
  'Some banks capture a photo digitally.':
      'ಕೆಲವು ಬ್ಯಾಂಕ್‌ಗಳು ಡಿಜಿಟಲ್ ಫೋಟೋ ತೆಗೆದುಕೊಳ್ಳುತ್ತವೆ.',
  'Cash deposit slip': 'ನಗದು ಠೇವಣಿ ಚೀಟಿ',
  'Complete it at the branch or use the bank’s digital process.':
      'ಶಾಖೆಯಲ್ಲಿ ತುಂಬಿ ಅಥವಾ ಬ್ಯಾಂಕ್‌ನ ಡಿಜಿಟಲ್ ವಿಧಾನ ಬಳಸಿ.',
  'Keep the customer counterfoil after the cashier stamps it.':
      'ಕ್ಯಾಷಿಯರ್ ಮುದ್ರೆ ಹಾಕಿದ ನಂತರ ಗ್ರಾಹಕರ ಸ್ವೀಕೃತಿ ಭಾಗವನ್ನು ಇಟ್ಟುಕೊಳ್ಳಿ.',
  'Check the account number and amount before handing over cash.':
      'ನಗದು ನೀಡುವ ಮೊದಲು ಖಾತೆ ಸಂಖ್ಯೆ ಮತ್ತು ಮೊತ್ತ ಪರಿಶೀಲಿಸಿ.',
  'Passbook or account details': 'ಪಾಸ್‌ಬುಕ್ ಅಥವಾ ಖಾತೆ ವಿವರಗಳು',
  'Carry the passbook if your bank uses one.':
      'ನಿಮ್ಮ ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್ ಬಳಸಿದರೆ ಅದನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'No photocopy is usually needed; confirm with the branch.':
      'ಸಾಮಾನ್ಯವಾಗಿ ಜೆರಾಕ್ಸ್ ಬೇಕಾಗುವುದಿಲ್ಲ; ಶಾಖೆಯಲ್ಲಿ ಖಚಿತಪಡಿಸಿ.',
  'Ask for a receipt for the transaction.': 'ವಹಿವಾಟಿನ ರಸೀದಿ ಕೇಳಿ.',
  'Identity document': 'ಗುರುತಿನ ದಾಖಲೆ',
  'Carry an original if the bank asks to verify you.':
      'ಬ್ಯಾಂಕ್ ಪರಿಶೀಲನೆ ಕೇಳಿದರೆ ಮೂಲ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Photocopy only if the bank requests it.':
      'ಬ್ಯಾಂಕ್ ಕೇಳಿದರೆ ಮಾತ್ರ ಜೆರಾಕ್ಸ್ ನೀಡಿ.',
  'Requirements can depend on the transaction and branch.':
      'ಅವಶ್ಯಕತೆಗಳು ವಹಿವಾಟು ಮತ್ತು ಶಾಖೆಯ ಮೇಲೆ ಅವಲಂಬಿತವಾಗಿರುತ್ತವೆ.',
  'Complete and sign the original at the branch.':
      'ಶಾಖೆಯಲ್ಲಿ ಮೂಲ ಚೀಟಿ ತುಂಬಿ ಸಹಿ ಮಾಡಿ.',
  'No photocopy is normally needed.':
      'ಸಾಮಾನ್ಯವಾಗಿ ಜೆರಾಕ್ಸ್ ಪ್ರತಿ ಬೇಕಾಗುವುದಿಲ್ಲ.',
  'Never share a PIN or one-time code with anyone.':
      'PIN ಅಥವಾ OTP ಅನ್ನು ಯಾರೊಂದಿಗೂ ಹಂಚಿಕೊಳ್ಳಬೇಡಿ.',
  'Passbook': 'ಪಾಸ್‌ಬುಕ್',
  'Carry the original if your bank uses one.':
      'ನಿಮ್ಮ ಬ್ಯಾಂಕ್ ಬಳಸಿದರೆ ಮೂಲ ಪಾಸ್‌ಬುಕ್ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Some banks may ask for additional verification.':
      'ಕೆಲವು ಬ್ಯಾಂಕ್‌ಗಳು ಹೆಚ್ಚುವರಿ ಪರಿಶೀಲನೆ ಕೇಳಬಹುದು.',
  'Carry an original for verification if requested.':
      'ಕೇಳಿದರೆ ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Photocopy only if the branch asks.': 'ಶಾಖೆ ಕೇಳಿದರೆ ಮಾತ್ರ ಜೆರಾಕ್ಸ್ ನೀಡಿ.',
  'Confirm requirements with your bank.':
      'ನಿಮ್ಮ ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಅವಶ್ಯಕತೆಗಳನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Income proof': 'ಆದಾಯದ ದಾಖಲೆ',
  'Bring originals for verification.':
      'ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆಗಳನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Recent salary slips or income documents; quantity varies.':
      'ಇತ್ತೀಚಿನ ಸಂಬಳದ ಚೀಟಿಗಳು ಅಥವಾ ಆದಾಯದ ದಾಖಲೆಗಳು; ಸಂಖ್ಯೆ ಬದಲಾಗಬಹುದು.',
  'Self-employed applicants may need different records.':
      'ಸ್ವಯಂ ಉದ್ಯೋಗಿಗಳಿಗೆ ಬೇರೆ ದಾಖಲೆಗಳು ಬೇಕಾಗಬಹುದು.',
  'Bank statements': 'ಬ್ಯಾಂಕ್ ಖಾತೆ ವಿವರ ಪತ್ರಗಳು',
  'Show originals or official digital statements as requested.':
      'ಕೇಳಿದಂತೆ ಮೂಲ ಅಥವಾ ಅಧಿಕೃತ ಡಿಜಿಟಲ್ ವಿವರಗಳನ್ನು ತೋರಿಸಿ.',
  'Often several recent months; confirm the period with the bank.': 'ಸಾಮಾನ್ಯವಾಗಿ ಇತ್ತೀಚಿನ ಕೆಲವು ತಿಂಗಳುಗಳು; ಅವಧಿಯನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಖಚಿತಪಡಿಸಿ.',
  'Do not provide online banking passwords.':
      'ಆನ್‌ಲೈನ್ ಬ್ಯಾಂಕಿಂಗ್ ಪಾಸ್‌ವರ್ಡ್ ನೀಡಬೇಡಿ.',
  'Employment or business proof': 'ಉದ್ಯೋಗ ಅಥವಾ ವ್ಯವಹಾರದ ದಾಖಲೆ',
  'Bring original or official evidence if available.':
      'ಇದ್ದರೆ ಮೂಲ ಅಥವಾ ಅಧಿಕೃತ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Exact requirements depend on the loan and applicant.':
      'ನಿಖರ ಅವಶ್ಯಕತೆಗಳು ಸಾಲ ಮತ್ತು ಅರ್ಜಿದಾರರ ಮೇಲೆ ಅವಲಂಬಿತವಾಗಿವೆ.',
  'Income or employment proof': 'ಆದಾಯ ಅಥವಾ ಉದ್ಯೋಗದ ದಾಖಲೆ',
  'Bring original proof for verification.':
      'ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry recent proof as a photocopy if requested.':
      'ಕೇಳಿದರೆ ಇತ್ತೀಚಿನ ದಾಖಲೆಗಳ ಜೆರಾಕ್ಸ್ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Requirements vary by card and applicant.':
      'ಅವಶ್ಯಕತೆಗಳು ಕಾರ್ಡ್ ಮತ್ತು ಅರ್ಜಿದಾರರ ಪ್ರಕಾರ ಬದಲಾಗುತ್ತವೆ.',
  'Recent photograph': 'ಇತ್ತೀಚಿನ ಫೋಟೋ',
  'Bring an original if requested.': 'ಕೇಳಿದರೆ ಮೂಲ ಫೋಟೋ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry a recent copy if requested.':
      'ಕೇಳಿದರೆ ಇತ್ತೀಚಿನ ಪ್ರತಿ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'The bank may take a photo digitally.':
      'ಬ್ಯಾಂಕ್ ಡಿಜಿಟಲ್ ಫೋಟೋ ತೆಗೆದುಕೊಳ್ಳಬಹುದು.',
  'Carry the original passbook if you have one.':
      'ಪಾಸ್‌ಬುಕ್ ಇದ್ದರೆ ಮೂಲ ಪ್ರತಿಯನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'The bank may accept a request through online banking instead.':
      'ಬ್ಯಾಂಕ್ ಬದಲಾಗಿ ಆನ್‌ಲೈನ್ ಬ್ಯಾಂಕಿಂಗ್ ಮೂಲಕ ವಿನಂತಿ ಸ್ವೀಕರಿಸಬಹುದು.',
  'Bring original for verification if requested.':
      'ಕೇಳಿದರೆ ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Never share PINs or one-time codes.': 'PIN ಅಥವಾ OTP ಹಂಚಿಕೊಳ್ಳಬೇಡಿ.',
  'Passbook or account proof': 'ಪಾಸ್‌ಬುಕ್ ಅಥವಾ ಖಾತೆಯ ದಾಖಲೆ',
  'Bring the original if available.': 'ಇದ್ದರೆ ಮೂಲ ದಾಖಲೆ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Carry a photocopy if the branch requests it.':
      'ಶಾಖೆ ಕೇಳಿದರೆ ಜೆರಾಕ್ಸ್ ಪ್ರತಿ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Some banks require a signed change request in person.':
      'ಕೆಲವು ಬ್ಯಾಂಕ್‌ಗಳು ಖುದ್ದಾಗಿ ಸಹಿ ಮಾಡಿದ ಬದಲಾವಣೆ ವಿನಂತಿ ಕೇಳುತ್ತವೆ.',
  'New address proof accepted by your bank':
      'ಬ್ಯಾಂಕ್ ಸ್ವೀಕರಿಸುವ ಹೊಸ ವಿಳಾಸದ ದಾಖಲೆ',
  'Carry a photocopy; ask whether it must be self-attested.':
      'ಜೆರಾಕ್ಸ್ ತೆಗೆದುಕೊಂಡು ಹೋಗಿ; ಸ್ವಯಂ ದೃಢೀಕರಣ ಬೇಕೇ ಎಂದು ಕೇಳಿ.',
  'The bank decides which address proofs it accepts.':
      'ಯಾವ ವಿಳಾಸದ ದಾಖಲೆಗಳನ್ನು ಸ್ವೀಕರಿಸಬೇಕು ಎಂಬುದನ್ನು ಬ್ಯಾಂಕ್ ನಿರ್ಧರಿಸುತ್ತದೆ.',
  'A signed bank request form may also be required.':
      'ಸಹಿ ಮಾಡಿದ ಬ್ಯಾಂಕ್ ವಿನಂತಿ ಫಾರ್ಮ್ ಕೂಡ ಬೇಕಾಗಬಹುದು.',
  'Linked account passbook or proof': 'ಸಂಬಂಧಿತ ಖಾತೆಯ ಪಾಸ್‌ಬುಕ್ ಅಥವಾ ದಾಖಲೆ',
  'Photocopy only if requested.': 'ಕೇಳಿದರೆ ಮಾತ್ರ ಜೆರಾಕ್ಸ್ ನೀಡಿ.',
  'Some banks allow opening a deposit through online banking.':
      'ಕೆಲವು ಬ್ಯಾಂಕ್‌ಗಳಲ್ಲಿ ಆನ್‌ಲೈನ್ ಬ್ಯಾಂಕಿಂಗ್ ಮೂಲಕ ಠೇವಣಿ ತೆರೆಯಬಹುದು.',
  'Confirm tax documentation requirements with the bank.':
      'ತೆರಿಗೆ ದಾಖಲೆಗಳ ಅವಶ್ಯಕತೆಗಳನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ.',
  'Bring the original if issued.': 'ನೀಡಿದ್ದರೆ ಮೂಲ ಪ್ರತಿಯನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'The bank may retain or cancel it.':
      'ಬ್ಯಾಂಕ್ ಅದನ್ನು ಉಳಿಸಿಕೊಳ್ಳಬಹುದು ಅಥವಾ ರದ್ದುಪಡಿಸಬಹುದು.',
  'Unused cheque leaves and debit card':
      'ಬಳಸದ ಚೆಕ್ ಹಾಳೆಗಳು ಮತ್ತು ಡೆಬಿಟ್ ಕಾರ್ಡ್',
  'Bring originals for cancellation if issued.':
      'ನೀಡಿದ್ದರೆ ರದ್ದುಪಡಿಸಲು ಮೂಲಗಳನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'Ask the bank how to securely destroy cancelled cards.': 'ರದ್ದಾದ ಕಾರ್ಡ್‌ಗಳನ್ನು ಸುರಕ್ಷಿತವಾಗಿ ನಾಶಪಡಿಸುವ ವಿಧಾನವನ್ನು ಬ್ಯಾಂಕ್‌ನಲ್ಲಿ ಕೇಳಿ.',
  'I request you to kindly process my':
      'ದಯವಿಟ್ಟು ನನ್ನ ವಿನಂತಿಯನ್ನು ಪ್ರಕ್ರಿಯೆಗೊಳಿಸಲು ಕೋರುತ್ತೇನೆ',
  'Subject: Request for': 'ವಿಷಯ: ವಿನಂತಿ',
  'address update': 'ವಿಳಾಸ ನವೀಕರಣ',
  'bank account closure': 'ಬ್ಯಾಂಕ್ ಖಾತೆ ಮುಚ್ಚುವಿಕೆ',
  'Bring the original for verification.':
      'ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆಯನ್ನು ತೆಗೆದುಕೊಂಡು ಹೋಗಿ.',
  'cheque book': 'ಚೆಕ್ ಪುಸ್ತಕ',
  'credit card application': 'ಕ್ರೆಡಿಟ್ ಕಾರ್ಡ್ ಅರ್ಜಿ',
  'e.g. 1 year': 'ಉದಾ. 1 ವರ್ಷ',
  'e.g. 2000': 'ಉದಾ. 2000',
  'e.g. 200000': 'ಉದಾ. 200000',
  'e.g. 25': 'ಉದಾ. 25',
  'e.g. 45000': 'ಉದಾ. 45000',
  'e.g. 5000': 'ಉದಾ. 5000',
  'e.g. 50000': 'ಉದಾ. 50000',
  'e.g. At maturity': 'ಉದಾ. ಅವಧಿ ಪೂರ್ಣಗೊಂಡಾಗ',
  'No photocopy is usually needed.':
      'ಸಾಮಾನ್ಯವಾಗಿ ಜೆರಾಕ್ಸ್ ಪ್ರತಿ ಬೇಕಾಗುವುದಿಲ್ಲ.',
  'Photocopy only if the bank asks.': 'ಬ್ಯಾಂಕ್ ಕೇಳಿದರೆ ಮಾತ್ರ ಜೆರಾಕ್ಸ್ ನೀಡಿ.',
  'registered mobile number update': 'ನೋಂದಾಯಿತ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ನವೀಕರಣ',
  'The slip normally asks for the account number. Use a fictional number in this demo.': 'ಚೀಟಿಯಲ್ಲಿ ಸಾಮಾನ್ಯವಾಗಿ ಖಾತೆ ಸಂಖ್ಯೆ ಕೇಳಲಾಗುತ್ತದೆ. ಈ ಮಾದರಿಯಲ್ಲಿ ಕಲ್ಪಿತ ಸಂಖ್ಯೆಯನ್ನು ಬಳಸಿ.',
  'personal loan': 'ವೈಯಕ್ತಿಕ ಸಾಲ',
  'Tap to view your saved form': 'ಉಳಿಸಿದ ಫಾರ್ಮ್ ನೋಡಲು ಒತ್ತಿ',
  'Please enter an answer to continue.': 'ಮುಂದುವರಿಸಲು ಉತ್ತರ ನಮೂದಿಸಿ.',
  'Use letters only for the name.': 'ಹೆಸರಿಗಾಗಿ ಅಕ್ಷರಗಳನ್ನು ಮಾತ್ರ ಬಳಸಿ.',
  'Use digits only for this answer.': 'ಈ ಉತ್ತರಕ್ಕೆ ಅಂಕಿಗಳನ್ನು ಮಾತ್ರ ಬಳಸಿ.',
  'Enter a 10-digit mobile number.': '10 ಅಂಕಿಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ.',
  'Enter the date as DD/MM/YYYY.': 'ದಿನಾಂಕವನ್ನು DD/MM/YYYY ರೂಪದಲ್ಲಿ ನಮೂದಿಸಿ.',
  'Question': 'ಪ್ರಶ್ನೆ',

  // Accessibility & System
  'Accessibility': 'ಪ್ರವೇಶಿಸುವಿಕೆ',
  'Accessibility Settings': 'ಪ್ರವೇಶಿಸುವಿಕೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
  'Text Size': 'ಪಠ್ಯದ ಗಾತ್ರ',
  'Default (100%)': 'ಸಾಮಾನ್ಯ (100%)',
  'Large (125%)': 'ದೊಡ್ಡದು (125%)',
  'Extra Large (150%)': 'ಅತ್ಯಂತ ದೊಡ್ಡದು (150%)',
  'High Contrast Mode': 'ಹೆಚ್ಚಿನ ಕಾಂಟ್ರಾಸ್ಟ್ ಮೋಡ್',
  'Easier to read with dark text and sharp outlines':
      'ಗಾಢವಾದ ಪಠ್ಯ ಮತ್ತು ಸ್ಪಷ್ಟ ಬಾಹ್ಯರೇಖೆಗಳೊಂದಿಗೆ ಓದಲು ಸುಲಭ',
  'Auto-read Questions Aloud': 'ಪ್ರಶ್ನೆಗಳನ್ನು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಗಟ್ಟಿಯಾಗಿ ಓದಿ',
  'Automatically speak question text when arriving on each step':
      'ಪ್ರತಿ ಹಂತಕ್ಕೆ ಬಂದಾಗ ಪ್ರಶ್ನೆಯನ್ನು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಧ್ವನಿಯಲ್ಲಿ ಓದಿ',
  'Close': 'ಮುಚ್ಚಿ',
  'Save and Apply': 'ಉಳಿಸಿ ಮತ್ತು ಅನ್ವಯಿಸಿ',

  // Guardrails & Trust Banners
  'Draft Only — Not an Official Submission or Eligibility Guarantee':
      'ಕರಡು ಪ್ರತಿ ಮಾತ್ರ — ಇದು ಅಧಿಕೃತ ಸಲ್ಲಿಕೆ ಅಥವಾ ಅರ್ಹತೆಯ ಖಾತರಿಯಲ್ಲ',
  'Official Source:': 'ಅಧಿಕೃತ ಮೂಲ:',
  'Last checked:': 'ಕೊನೆಯದಾಗಿ ಪರಿಶೀಲಿಸಿದ ದಿನಾಂಕ:',
  'Form Overview': 'ಫಾರ್ಮ್ ಪರಿಶೀಲನೆ',
  'Review & Edit': 'ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಸಂಪಾದಿಸಿ',
  'Draft Review': 'ಕರಡು ಪರಿಶೀಲನೆ',
  'FormSaathi sample form': 'FormSaathi ಮಾದರಿ ಫಾರ್ಮ್',
  'Bank and branch details': 'ಬ್ಯಾಂಕ್ ಮತ್ತು ಶಾಖೆಯ ವಿವರಗಳು',
  'Applicant details': 'ಅರ್ಜಿದಾರರ ವಿವರಗಳು',
  'Account details': 'ಖಾತೆಯ ವಿವರಗಳು',
  'Beneficiary details': 'ಫಲಾನುಭವಿಯ ವಿವರಗಳು',
  'Request details': 'ವಿನಂತಿಯ ವಿವರಗಳು',
  'Tap a field to edit its value.':
      'ವಿವರವನ್ನು ಬದಲಾಯಿಸಲು ಕ್ಷೇತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
  'Review the completed fields below.':
      'ಕೆಳಗಿನ ಭರ್ತಿ ಮಾಡಿದ ಕ್ಷೇತ್ರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Your completed sample form is ready to review or export.':
      'ಭರ್ತಿ ಮಾಡಿದ ಮಾದರಿ ಫಾರ್ಮ್ ಪರಿಶೀಲಿಸಲು ಅಥವಾ ರಫ್ತು ಮಾಡಲು ಸಿದ್ಧವಾಗಿದೆ.',
  'Letter copied.': 'ಪತ್ರವನ್ನು ನಕಲಿಸಲಾಗಿದೆ.',
  'FormSaathi sample form — filled':
      'FormSaathi ಮಾದರಿ ಫಾರ್ಮ್ — ಭರ್ತಿ ಮಾಡಲಾಗಿದೆ',
  'The app automatically selects a FormSaathi sample form for this service and fills it with your answers.': 'ಈ ಸೇವೆಗೆ FormSaathi ಮಾದರಿ ಫಾರ್ಮ್ ಅನ್ನು ಆಪ್ ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಆಯ್ಕೆಮಾಡಿ, ನಿಮ್ಮ ಉತ್ತರಗಳಿಂದ ಭರ್ತಿ ಮಾಡುತ್ತದೆ.',
  'FormSaathi has filled this sample form from your answers. It is for demonstration and guidance only, not official bank use. Check every detail before you use the preview.': 'ನಿಮ್ಮ ಉತ್ತರಗಳಿಂದ FormSaathi ಈ ಮಾದರಿ ಫಾರ್ಮ್ ಅನ್ನು ಭರ್ತಿ ಮಾಡಿದೆ. ಇದು ಪ್ರದರ್ಶನ ಮತ್ತು ಮಾರ್ಗದರ್ಶನಕ್ಕಾಗಿ ಮಾತ್ರ; ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಬಳಕೆಗೆ ಅಲ್ಲ. ಪೂರ್ವವೀಕ್ಷಣೆ ಬಳಸುವ ಮೊದಲು ಪ್ರತಿಯೊಂದು ವಿವರವನ್ನು ಪರಿಶೀಲಿಸಿ.',
  'Review and edit answers': 'ಉತ್ತರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಸಂಪಾದಿಸಿ',
  'Applicant signature': 'ಅರ್ಜಿದಾರರ ಸಹಿ',
  'FormSaathi sample form; not an official bank document or submission.':
      'FormSaathi ಮಾದರಿ ಫಾರ್ಮ್; ಇದು ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ದಾಖಲೆ ಅಥವಾ ಸಲ್ಲಿಕೆ ಅಲ್ಲ.',
  'Open official source': 'ಅಧಿಕೃತ ಮೂಲ ತೆರೆಯಿರಿ',
  'Could not open the link.': 'ಲಿಂಕ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ.',
  'Export & Submit Guide': 'ರಫ್ತು ಮತ್ತು ಸಲ್ಲಿಕೆ ಮಾರ್ಗದರ್ಶಿ',
  'Privacy & Help': 'ಗೌಪ್ಯತೆ ಮತ್ತು ಸಹಾಯ',
  'Security Warning': 'ಸುರಕ್ಷತಾ ಎಚ್ಚರಿಕೆ',
  'FormSaathi never asks for passwords, ATM PINs, CVVs, or OTPs. Please remove this sensitive secret immediately.': 'FormSaathi ಎಂದಿಗೂ ಪಾಸ್‌ವರ್ಡ್‌ಗಳು, ATM ಪಿನ್‌ಗಳು, CVV ಅಥವಾ OTP ಗಳನ್ನು ಕೇಳುವುದಿಲ್ಲ. ದಯವಿಟ್ಟು ಈ ಸೂಕ್ಷ್ಮ ರಹಸ್ಯವನ್ನು ತಕ್ಷಣ ತೆಗೆದುಹಾಕಿ.',
  'Save Draft Locally?': 'ಕರಡನ್ನು ಮೊಬೈಲ್‌ನಲ್ಲಿ ಉಳಿಸಬೇಕೆ?',
  'Your information will only be stored locally on your device so you can continue later. FormSaathi does not transmit your personal data to any external server. Do you consent to saving this draft?': 'ನಿಮ್ಮ ಮಾಹಿತಿಯನ್ನು ನಿಮ್ಮ ಸಾಧನದಲ್ಲಿ ಮಾತ್ರ ಸ್ಥಳೀಯವಾಗಿ ಉಳಿಸಲಾಗುತ್ತದೆ, ಇದರಿಂದ ನೀವು ನಂತರ ಮುಂದುವರಿಯಬಹುದು. FormSaathi ನಿಮ್ಮ ವೈಯಕ್ತಿಕ ಡೇಟಾವನ್ನು ಯಾವುದೇ ಬಾಹ್ಯ ಸರ್ವರ್‌ಗೆ ಕಳುಹಿಸುವುದಿಲ್ಲ. ಈ ಕರಡನ್ನು ಉಳಿಸಲು ನೀವು ಸಮ್ಮತಿಸುತ್ತೀರಾ?',
  'Yes, Save Draft': 'ಹೌದು, ಕರಡು ಉಳಿಸಿ',
  'Do Not Save': 'ಉಳಿಸಬೇಡಿ',
  'Delete Draft': 'ಕರಡು ಅಳಿಸಿ',
  'Delete All My Data': 'ನನ್ನ ಎಲ್ಲಾ ಡೇಟಾವನ್ನು ಅಳಿಸಿ',
  'Are you sure you want to delete all saved drafts and reset your settings? This action cannot be undone.': 'ಉಳಿಸಲಾದ ಎಲ್ಲಾ ಕರಡುಗಳನ್ನು ಅಳಿಸಲು ಮತ್ತು ನಿಮ್ಮ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಮರುಹೊಂದಿಸಲು ನೀವು ಖಚಿತವಾಗಿ ಬಯಸುವಿರಾ? ಈ ಕ್ರಿಯೆಯನ್ನು ರದ್ದುಗೊಳಿಸಲಾಗುವುದಿಲ್ಲ.',
  'All data has been deleted.': 'ಎಲ್ಲಾ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ.',
  'Delete': 'ಅಳಿಸಿ',
  'Cancel': 'ರದ್ದುಮಾಡಿ',

  // Karnataka Seva Sindhu Form
  'Karnataka Public Services': 'ಕರ್ನಾಟಕ ಸಾರ್ವಜನಿಕ ಸೇವೆಗಳು',
  'Banking': 'ಬ್ಯಾಂಕಿಂಗ್',
  'All Services': 'ಎಲ್ಲಾ ಸೇವೆಗಳು',
  'Seva Sindhu - Caste & Income Certificate':
      'ಸೇವಾ ಸಿಂಧು - ಜಾತಿ ಮತ್ತು ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ',
  'Official Karnataka Revenue Department certificate for scholarships, welfare schemes, and reservations.': 'ವಿದ್ಯಾರ್ಥಿವೇತನ, ಕಲ್ಯಾಣ ಯೋಜನೆಗಳು ಮತ್ತು ಮೀಸಲಾತಿಗಾಗಿ ಕರ್ನಾಟಕ ಕಂದಾಯ ಇಲಾಖೆಯ ಅಧಿಕೃತ ಪ್ರಮಾಣಪತ್ರ.',
  'Applicant full name': 'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
  'Aadhaar number': 'ಆಧಾರ್ ಸಂಖ್ಯೆ',
  'Ration card number': 'ಪಡಿತರ ಚೀಟಿ ಸಂಖ್ಯೆ',
  'District in Karnataka': 'ಕರ್ನಾಟಕದ ಜಿಲ್ಲೆ',
  'Taluk and Hobli / Village': 'ತಾಲೂಕು ಮತ್ತು ಹೋಬಳಿ / ಗ್ರಾಮ',
  'Residential address': 'ವಾಸಸ್ಥಳದ ವಿಳಾಸ',
  'PIN code': 'ಪಿನ್ ಕೋಡ್',
  'Caste category': 'ಜಾತಿ ವರ್ಗ',
  'Total annual household income': 'ಕುಟುಂಬದ ಒಟ್ಟು ವಾರ್ಷಿಕ ಆದಾಯ',
  'Purpose of certificate': 'ಪ್ರಮಾಣಪತ್ರದ ಉದ್ದೇಶ',
  'Self-declaration agreement': 'ಸ್ವಯಂ ಘೋಷಣಾ ಒಪ್ಪಂದ',
  'Nominee full name': 'ನಾಮಿನಿ ಪೂರ್ಣ ಹೆಸರು',
  'PAN card number': 'ಪ್ಯಾನ್ ಕಾರ್ಡ್ ಸಂಖ್ಯೆ',
  'Why is this asked?': 'ಇದನ್ನು ಏಕೆ ಕೇಳಲಾಗುತ್ತದೆ?',
  'Example:': 'ಉದಾಹರಣೆ:',
  'Download / Share PDF': 'PDF ಡೌನ್‌ಲೋಡ್ / ಹಂಚಿಕೊಳ್ಳಿ',
  'Print PDF': 'PDF ಮುದ್ರಿಸಿ',
  'Submission Guidance': 'ಸಲ್ಲಿಕೆ ಮಾರ್ಗದರ್ಶನ',
  'What to do next': 'ಮುಂದೆ ಏನು ಮಾಡಬೇಕು',
  'Print or carry this draft with required documents to your local Bangalore One / Karnataka One center, Grama One center, or Bank branch.': 'ಈ ಕರಡು ಪ್ರತಿಯನ್ನು ಪ್ರಿಂಟ್ ಮಾಡಿ ಅಥವಾ ತೆಗೆದುಕೊಂಡು ಅಗತ್ಯ ದಾಖಲೆಗಳೊಂದಿಗೆ ನಿಮ್ಮ ಸಮೀಪದ ಬೆಂಗಳೂರು ಒನ್ / ಕರ್ನಾಟಕ ಒನ್ ಕೇಂದ್ರ, ಗ್ರಾಮ ಒನ್ ಕೇಂದ್ರ ಅಥವಾ ಬ್ಯಾಂಕ್ ಶಾಖೆಗೆ ಭೇಟಿ ನೀಡಿ.',
  'Start answering questions': 'ಪ್ರಶ್ನೆಗಳಿಗೆ ಉತ್ತರಿಸಲು ಪ್ರಾರಂಭಿಸಿ',
  'Resume draft': 'ಕರಡನ್ನು ಮುಂದುವರಿಸಿ',
  'Previous': 'ಹಿಂದಿನದು',
  'Next': 'ಮುಂದಿನದು',
  'Finish & Review': 'ಮುಕ್ತಾಯ ಮತ್ತು ಪರಿಶೀಲನೆ',
  'Tap any field to modify your answers before final export.': 'ಅಂತಿಮ ರಫ್ತು ಮಾಡುವ ಮೊದಲು ನಿಮ್ಮ ಉತ್ತರಗಳನ್ನು ಮಾರ್ಪಡಿಸಲು ಯಾವುದೇ ಜಾಗವನ್ನು ಸ್ಪರ್ಶಿಸಿ.',
  'Ready to Export': 'ರಫ್ತು ಮಾಡಲು ಸಿದ್ಧವಾಗಿದೆ',
  'Please correct invalid answers marked in red before exporting.': 'ರಫ್ತು ಮಾಡುವ ಮೊದಲು ಕೆಂಪು ಬಣ್ಣದಲ್ಲಿ ಗುರುತಿಸಲಾದ ಅಮಾನ್ಯ ಉತ್ತರಗಳನ್ನು ಸರಿಪಡಿಸಿ.',
  'Welcome to FormSaathi': 'FormSaathi ಗೆ ಸುಸ್ವಾಗತ',
  'Your friendly bilingual assistant for banking and public-service forms in Karnataka': 'ಕರ್ನಾಟಕದ ಬ್ಯಾಂಕಿಂಗ್ ಮತ್ತು ಸಾರ್ವಜನಿಕ ಸೇವಾ ಫಾರ್ಮ್‌ಗಳಿಗಾಗಿ ನಿಮ್ಮ ಆಪ್ತ ದ್ವಿಭಾಷಾ ಸಹಾಯಕ',
  'Choose your preferred language': 'ನಿಮ್ಮ ಆದ್ಯತೆಯ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
  'Get Started': 'ಪ್ರಾರಂಭಿಸಿ',
};

// Backward-compatible alias

const FormDocumentItem commonIdentity = FormDocumentItem(
  name: 'Identity and address proof accepted by your bank',
  original: 'Bring the original for bank verification.',
  copy: 'Carry a photocopy; ask the bank whether it must be self-attested.',
  note: 'Accepted documents vary by bank and service.',
);

/// Comprehensive catalogue of forms (Banking + Karnataka Public Services).
final List<FormCatalogueItem> formCatalogueList = <FormCatalogueItem>[
  // 1. BANK ACCOUNT OPENING FORM
  FormCatalogueItem(
    id: 'bank_savings_account',
    title: 'Open a savings account',
    category: 'Banking',
    summary:
        'Apply for a new savings bank account with branch and KYC details.',
    icon: Icons.account_balance_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    isPublicService: false,
    fields: [
      FormFieldItem(
        label: 'Bank and branch',
        help: 'Select your bank and branch from the Karnataka list, or enter them manually.',
        hint: 'Choose or enter a bank and branch',
        example: 'State Bank of India, Gandhinagar Branch, Bengaluru',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.ifsc),
        ],
      ),
      FormFieldItem(
        label: 'Full name',
        help:
            'Write your name exactly as it appears on your identity document.',
        hint: 'e.g. Asha Kumar',
        example: 'e.g. Asha Kumar',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Date of birth',
        help: 'Use the date format requested on the bank form.',
        hint: 'DD/MM/YYYY',
        example: '15/08/1995',
        keyboardType: TextInputType.datetime,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.dob),
        ],
      ),
      FormFieldItem(
        label: 'Mobile number',
        help: '10-digit mobile number linked to your bank alerts.',
        hint: '10-digit number',
        example: '9876543210',
        keyboardType: TextInputType.phone,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.phone),
        ],
      ),
      FormFieldItem(
        label: 'Current address',
        help: 'Include house or street, area, city, state and PIN code.',
        hint: 'Residential address',
        example: 'No. 12, 4th Cross, Malleshwaram, Bengaluru',
        keyboardType: TextInputType.streetAddress,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'PIN code',
        help: '6-digit postal code of your residential address.',
        hint: '6-digit PIN code',
        example: '560003',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.pincode),
        ],
      ),
      FormFieldItem(
        label: 'PAN card number',
        help: 'Permanent Account Number issued by Income Tax Dept (if available).',
        hint: 'e.g. ABCDE1234F',
        example: 'ABCDE1234F',
        validationRules: [FormValidationRule(type: FormValidationType.pan)],
      ),
      FormFieldItem(
        label: 'Aadhaar number',
        help: '12-digit Aadhaar number for KYC verification.',
        hint: '12-digit Aadhaar',
        example: '123456789012',
        keyboardType: TextInputType.number,
        validationRules: [FormValidationRule(type: FormValidationType.aadhaar)],
      ),
      FormFieldItem(
        label: 'Account type requested',
        help: 'Choose an example account type. The bank may offer different options.',
        hint: 'e.g. Savings account',
        example: 'Regular savings account',
        options: [
          'Regular savings account',
          'Student account (if offered)',
          'Salary account (if offered)',
          'Other (type below)',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Nominee full name',
        help: 'Name of the person who will receive the account funds in case of emergency (optional).',
        hint: 'Optional nominee name',
        example: 'Ramesh Kumar',
        validationRules: [],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'PAN card or Form 60, if applicable',
        original: 'Bring original if available.',
        copy: 'Carry a photocopy if requested.',
        note: 'Confirm the bank’s current KYC requirements.',
      ),
      FormDocumentItem(
        name: 'Recent passport-size photographs',
        original: 'Bring originals.',
        copy: 'Carry 2 recent copies as a sample; confirm quantity.',
        note: 'Some banks capture a photo digitally.',
      ),
    ],
  ),

  // 2. KARNATAKA PUBLIC SERVICE FORM: SEVA SINDHU CASTE & INCOME CERTIFICATE
  FormCatalogueItem(
    id: 'karnataka_seva_sindhu_income_caste',
    title: 'Seva Sindhu - Caste & Income Certificate',
    category: 'Karnataka Public Services',
    summary: 'Official Karnataka Revenue Department certificate for scholarships, welfare schemes, and reservations.',
    icon: Icons.assignment_ind_rounded,
    officialSourceUrl: 'https://sevasindhu.karnataka.gov.in',
    lastCheckedDate: 'November 2026',
    isPublicService: true,
    fields: [
      FormFieldItem(
        label: 'Applicant full name',
        help: 'Enter your full name exactly as registered in your Aadhaar / school records.',
        hint: 'e.g. Basavaraj Patil',
        example: 'Basavaraj Patil',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Aadhaar number',
        help: '12-digit Aadhaar number of applicant for biometric identity verification in Karnataka.',
        hint: '12-digit number',
        example: '987654321012',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.aadhaar),
        ],
      ),
      FormFieldItem(
        label: 'Mobile number',
        help: 'Active 10-digit mobile number for Seva Sindhu OTP and SMS status alerts.',
        hint: '10-digit mobile number',
        example: '9845012345',
        keyboardType: TextInputType.phone,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.phone),
        ],
      ),
      FormFieldItem(
        label: 'Ration card number',
        help:
            'Food & Civil Supplies Ration Card (Ahaara RC) number or Voter ID.',
        hint: 'e.g. 100234567890',
        example: '100234567890',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.rationCard),
        ],
      ),
      FormFieldItem(
        label: 'District in Karnataka',
        help: 'Select the Karnataka district where you reside permanently.',
        hint: 'Select your district',
        example: 'Bengaluru Urban',
        options: [
          'Bengaluru Urban',
          'Bengaluru Rural',
          'Mysuru',
          'Belagavi',
          'Kalaburagi',
          'Dakshina Kannada',
          'Shivamogga',
          'Ballari',
          'Tumakuru',
          'Dharwad',
          'Hassan',
          'Mandya',
          'Udupi',
          'Other District',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Taluk and Hobli / Village',
        help: 'Specify your local revenue jurisdiction (Taluk and Hobli or Village name).',
        hint: 'e.g. Bengaluru North Taluk, Yelahanka Hobli',
        example: 'Bengaluru North, Yelahanka',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Residential address',
        help: 'Complete permanent residential address in Karnataka with house number.',
        hint: 'Street, door number, landmark',
        example: 'House No 45, Gandhi Nagar, Yelahanka, Bengaluru',
        keyboardType: TextInputType.streetAddress,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'PIN code',
        help: '6-digit Karnataka postal code.',
        hint: 'e.g. 560064',
        example: '560064',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.pincode),
        ],
      ),
      FormFieldItem(
        label: 'Caste category',
        help: 'Select the caste category you are claiming as recognized by the Government of Karnataka.',
        hint: 'Select caste category',
        example: 'Category IIA',
        options: [
          'General (GM)',
          'Category I (Cat-1)',
          'Category IIA (Cat-2A)',
          'Category IIB (Cat-2B)',
          'Category IIIA (Cat-3A)',
          'Category IIIB (Cat-3B)',
          'Scheduled Caste (SC)',
          'Scheduled Tribe (ST)',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Total annual household income',
        help: 'Total yearly earnings in Rupees (INR) from all sources for the entire household.',
        hint: 'e.g. 120000',
        example: '120000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Purpose of certificate',
        help: 'State whether this certificate is for school/college scholarship, govt job, or housing scheme.',
        hint: 'Select or specify purpose',
        example: 'Post-Matric Education Scholarship',
        options: [
          'Post-Matric Education Scholarship',
          'Government Employment / KPSC Application',
          'Gruha Lakshmi / Social Welfare Scheme',
          'Housing Allotment Scheme',
          'School / College Admission Reservation',
          'Other (specify below)',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Self-declaration agreement',
        help: 'Confirm that all details provided are true and accurate under the Karnataka Public Records rules.',
        hint: 'Choose agreement',
        example: 'Yes - I solemnly declare the information is true',
        options: [
          'Yes - I solemnly declare the information is true',
          'No - Need to verify details first',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
    ],
    documents: [
      FormDocumentItem(
        name: 'Applicant Aadhaar Card',
        original: 'Carry original Aadhaar card for verification.',
        copy: 'One self-attested photocopy.',
        note: 'Biometric verification or OTP will be performed at the center.',
      ),
      FormDocumentItem(
        name: 'Food & Civil Supplies Ration Card / Voter ID',
        original: 'Carry original ration card.',
        copy: 'One photocopy showing all family members.',
        note: 'Required to cross-verify family composition.',
      ),
      FormDocumentItem(
        name: 'Salary Slip / Income Affidavit / Land Records',
        original: 'Original income certificate or employer payslip.',
        copy: 'One copy for filing.',
        note: 'Agriculturalists can provide RTC (Pahani) records.',
      ),
      FormDocumentItem(
        name: 'Recent Electricity or Water Bill (Address Proof)',
        original: 'Original bill within last 3 months.',
        copy: 'One photocopy.',
        note: 'Helps Revenue Inspector verify address.',
      ),
    ],
  ),

  // 3. RETAINED BANKING SERVICES
  FormCatalogueItem(
    id: 'deposit_cash',
    title: 'Deposit cash',
    category: 'Banking',
    summary: 'Fill a deposit slip to add cash to an account.',
    icon: Icons.payments_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number',
        help: 'Enter the account number receiving the deposit.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Account holder name',
        help: 'Name of the person or entity holding the account.',
        hint: 'e.g. Ramesh Kumar',
        example: 'Ramesh Kumar',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Deposit amount (INR)',
        help: 'Total cash amount being deposited.',
        hint: 'e.g. 5000',
        example: '5000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Depositor contact number',
        help: 'Phone number of the person presenting the cash at the counter.',
        hint: '10-digit number',
        example: '9876543210',
        keyboardType: TextInputType.phone,
        validationRules: [FormValidationRule(type: FormValidationType.phone)],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'PAN card (for cash deposits of Rs 50,000 and above)',
        original: 'Bring original PAN card.',
        copy: 'Carry a photocopy.',
        note: 'Mandatory under Indian tax rules for cash >= Rs 50,000.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'withdraw_cash',
    title: 'Withdraw cash',
    category: 'Banking',
    summary: 'Prepare a withdrawal slip or cheque details for cash withdrawal.',
    icon: Icons.local_atm_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number',
        help: 'Enter your bank account number.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Account holder name',
        help: 'Your full name as registered in the bank.',
        hint: 'e.g. Asha Kumar',
        example: 'Asha Kumar',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Withdrawal amount (INR)',
        help: 'Amount in cash you wish to withdraw.',
        hint: 'e.g. 10000',
        example: '10000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'Original Bank Passbook / Cheque Book',
        original: 'Mandatory for counter withdrawal slip.',
        copy: 'Not required.',
        note: 'Withdrawal slips are usually valid only with the original passbook.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'neft_rtgs_transfer',
    title: 'Transfer money by NEFT / RTGS',
    category: 'Banking',
    summary: 'Prepare the remitter and beneficiary details requested for a bank transfer.',
    icon: Icons.swap_horiz_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'December 2026',
    fields: [
      FormFieldItem(
        label: 'Your account number',
        help: 'Account at the selected bank branch to debit for the transfer.',
        hint: 'Your bank account number',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Your full name',
        help: 'Name of the account holder sending the money.',
        hint: 'Name as recorded by your bank',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Beneficiary full name',
        help: 'Name of the person or organization receiving the money.',
        hint: 'Beneficiary name',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Beneficiary account number',
        help:
            'Carefully copy the receiving account number from the beneficiary.',
        hint: 'Beneficiary account number',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Confirm beneficiary account number',
        help: 'Enter the account number again to help catch typing mistakes.',
        hint: 'Re-enter beneficiary account number',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(
            type: FormValidationType.crossField,
            errorMessageEn: 'The account numbers do not match.',
            errorMessageKn: 'ಖಾತೆ ಸಂಖ್ಯೆಗಳು ಹೊಂದಿಕೆಯಾಗುತ್ತಿಲ್ಲ.',
            customCheck: (value, answers) =>
                value == answers['Beneficiary account number'],
          ),
        ],
      ),
      FormFieldItem(
        label: 'Beneficiary bank and branch',
        help:
            'Enter the receiving bank and the branch shown by the beneficiary.',
        hint: 'Bank name and branch',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Beneficiary IFSC code',
        help: 'The 11-character IFSC of the beneficiary branch.',
        hint: 'e.g. SBIN0000800',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.ifsc),
        ],
      ),
      FormFieldItem(
        label: 'Transfer amount (INR)',
        help: 'Amount to transfer. Confirm it with the recipient before submission.',
        hint: 'Amount in rupees',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Transfer purpose or remarks',
        help: 'Optional note requested by some transfer forms.',
        hint: 'Optional',
        validationRules: const [],
      ),
    ],
    documents: [
      FormDocumentItem(
        name: 'Beneficiary account and IFSC details',
        original: 'Use details confirmed directly with the recipient.',
        copy: 'No photocopy is normally needed for the transfer details.',
        note: 'Verify the account number and IFSC before authorizing payment.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'apply_personal_loan',
    title: 'Apply for a personal loan',
    category: 'Banking',
    summary: 'Apply for an unsecured personal loan for personal, medical, or family needs.',
    icon: Icons.monetization_on_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Applicant full name',
        help: 'Your full legal name.',
        hint: 'e.g. Suresh Kumar',
        example: 'Suresh Kumar',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Monthly net income (INR)',
        help: 'Your monthly take-home salary or net business income.',
        hint: 'e.g. 35000',
        example: '35000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Requested loan amount (INR)',
        help: 'Total loan amount needed.',
        hint: 'e.g. 200000',
        example: '200000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Mobile number',
        help: '10-digit mobile number.',
        hint: '10-digit phone',
        example: '9876543210',
        keyboardType: TextInputType.phone,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.phone),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'Salary slips (last 3 months) or ITR (last 2 years)',
        original: 'Original or digitally verified.',
        copy: 'One self-attested set.',
        note: 'Proof of steady income for loan repayment capacity.',
      ),
      FormDocumentItem(
        name: 'Bank statement (last 6 months)',
        original: 'Bank stamped or digitally signed statement.',
        copy: 'One copy.',
        note: 'Shows salary credits and existing loan EMI deductions.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'apply_credit_card',
    title: 'Apply for a credit card',
    category: 'Banking',
    summary: 'Apply for a retail credit card with reward benefits.',
    icon: Icons.credit_card_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Applicant full name',
        help: 'Name to be printed on the credit card.',
        hint: 'e.g. Priyadarshini M',
        example: 'Priyadarshini M',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'PAN card number',
        help: 'Mandatory 10-character PAN for credit bureau evaluation.',
        hint: 'ABCDE1234F',
        example: 'ABCDE1234F',
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.pan),
        ],
      ),
      FormFieldItem(
        label: 'Annual income (INR)',
        help: 'Total yearly income.',
        hint: 'e.g. 500000',
        example: '500000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'PAN card',
        original: 'Original PAN.',
        copy: 'One self-attested copy.',
        note: 'Mandatory for credit score checking.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'request_supplementary_credit_card_kn',
    title: 'Request a supplementary credit card (Kannada)',
    category: 'Banking',
    summary: 'Prepare the Kannada supplementary card request for an existing cardholder.',
    icon: Icons.credit_card_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'December 2026',
    fields: [],
    documents: [commonIdentity],
  ),

  FormCatalogueItem(
    id: 'request_cheque_book',
    title: 'Request a cheque book',
    category: 'Banking',
    summary: 'Request a new personalized cheque book for your account.',
    icon: Icons.menu_book_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number',
        help: 'Bank account number requiring cheque leaves.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Number of cheque leaves',
        help: 'Number of leaves requested (e.g. 25, 50, 100).',
        hint: 'e.g. 25 leaves',
        example: '25 leaves',
        options: ['25 leaves', '50 leaves', '100 leaves'],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
    ],
    documents: [commonIdentity],
  ),

  FormCatalogueItem(
    id: 'update_mobile_number',
    title: 'Update mobile number',
    category: 'Banking',
    summary: 'Request to update your registered mobile number for SMS alerts and OTPs.',
    icon: Icons.phone_android_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number',
        help: 'Your existing bank account number.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Old mobile number',
        help: 'Your previously registered mobile number (if known).',
        hint: '10-digit number',
        example: '9876543210',
        keyboardType: TextInputType.phone,
        validationRules: [FormValidationRule(type: FormValidationType.phone)],
      ),
      FormFieldItem(
        label: 'New mobile number',
        help: 'The new 10-digit mobile number you want linked.',
        hint: '10-digit number',
        example: '9845012345',
        keyboardType: TextInputType.phone,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.phone),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'Aadhaar / Passport / Voter ID',
        original: 'Original identity document.',
        copy: 'One self-attested photocopy.',
        note: 'Biometric or physical verification is usually mandatory for mobile updates to prevent SIM-swap fraud.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'update_address',
    title: 'Update address',
    category: 'Banking',
    summary: 'Submit address change request with valid proof of residency.',
    icon: Icons.home_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number',
        help: 'Your bank account number.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'New residential address',
        help: 'Your full new residential address.',
        hint: 'Street, area, city, state',
        example: 'Flat 302, Green Meadows, JP Nagar, Bengaluru',
        keyboardType: TextInputType.streetAddress,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'PIN code',
        help: '6-digit PIN code.',
        hint: 'e.g. 560078',
        example: '560078',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.pincode),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'Valid Address Proof (Aadhaar / Voter ID / Passport / Utility Bill)',
        original: 'Original document.',
        copy: 'One self-attested photocopy.',
        note: 'Must reflect the new address being updated.',
      ),
    ],
  ),

  FormCatalogueItem(
    id: 'open_fixed_deposit',
    title: 'Open a fixed deposit',
    category: 'Banking',
    summary: 'Invest money in a term deposit with guaranteed interest return.',
    icon: Icons.savings_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Debit account number',
        help: 'Account from which the deposit funds will be debited.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Deposit amount (INR)',
        help: 'Amount you want to lock into the Fixed Deposit.',
        hint: 'e.g. 50000',
        example: '50000',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.numberOnly),
        ],
      ),
      FormFieldItem(
        label: 'Tenure (months or years)',
        help: 'Duration for which you want to deposit.',
        hint: 'e.g. 1 Year (12 Months)',
        example: '1 Year (12 Months)',
        options: [
          '6 Months',
          '1 Year (12 Months)',
          '2 Years',
          '3 Years',
          '5 Years (Tax Saver)',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
    ],
    documents: [commonIdentity],
  ),

  FormCatalogueItem(
    id: 'close_bank_account',
    title: 'Close a bank account',
    category: 'Banking',
    summary:
        'Request formal closure of your bank account and transfer of balance.',
    icon: Icons.cancel_rounded,
    officialSourceUrl: '',
    lastCheckedDate: 'November 2026',
    fields: [
      FormFieldItem(
        label: 'Account number to close',
        help: 'Bank account number to be closed.',
        hint: 'Account number',
        example: '12345678901',
        keyboardType: TextInputType.number,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Reason for closure',
        help: 'Why do you want to close the account?',
        hint: 'e.g. Relocated to another city / Excess accounts',
        example: 'Relocated to another city',
        options: [
          'Relocated to another city / area',
          'Not using this account anymore',
          'Dissatisfied with charges / services',
          'Other reason',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
      FormFieldItem(
        label: 'Balance settlement mode',
        help: 'How should the remaining funds be given to you?',
        hint: 'Choose mode',
        example: 'Transfer to another bank account',
        options: [
          'Transfer to another bank account (NEFT / RTGS)',
          'Bankers Cheque / Demand Draft',
          'Cash withdrawal at branch (up to bank limit)',
        ],
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
        ],
      ),
    ],
    documents: [
      commonIdentity,
      FormDocumentItem(
        name: 'Unused cheque leaves, Debit card, and Passbook',
        original: 'Must be physically surrendered at branch.',
        copy: 'Not applicable.',
        note: 'Bank policy requires destruction of active cards and unused cheque leaves upon closure.',
      ),
    ],
  ),
  ...additionalBankingForms(commonIdentity),
];

// Backward-compatible alias
