import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import 'accessibility_dialog.dart';
import 'appointments_screen.dart';
import 'assistant_chat_screen.dart';
import 'conversation_flow_screen.dart';
import 'form_overview_screen.dart';
import 'guided_form_scan_screen.dart';
import 'privacy_help_screen.dart';

/// Uniquely styled, accessible home dashboard for FormSaathi.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  String? _selectedCategory;
  List<SavedDraft> _savedDrafts = [];

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    final drafts = await StorageService.loadDrafts(formCatalogueList);
    if (mounted) {
      setState(() => _savedDrafts = drafts);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final isKn = appLanguageNotifier.value == 'kn';
        final isHigh = a11y.isHighContrast;
        final isDark = a11y.isDarkMode && !isHigh;
        final bg = isHigh
            ? Colors.white
            : isDark
            ? const Color(0xFF101817)
            : kPaper;
        final cardColor = isHigh
            ? const Color(0xFFF0F0F0)
            : isDark
            ? const Color(0xFF1C2928)
            : Colors.white;
        final textCol = isHigh
            ? Colors.black
            : isDark
            ? const Color(0xFFE7F2F0)
            : kInk;
        final mutedCol = isHigh
            ? Colors.black87
            : isDark
            ? const Color(0xFFA7BDB9)
            : kMuted;
        final primary = isHigh
            ? kHighContrastPrimary
            : isDark
            ? const Color(0xFF72D8CB)
            : kTeal;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: cardColor,
            elevation: isHigh ? 2 : 0.8,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF28413D) : kMint,
                    borderRadius: BorderRadius.circular(10),
                    border: isHigh
                        ? Border.all(color: Colors.black, width: 1.5)
                        : null,
                  ),
                  child: Icon(
                    Icons.account_balance_rounded,
                    color: primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FormSaathi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 20 * a11y.textScale,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        isKn
                            ? 'ಫಾರ್ಮ್ ಸಂಗಾತಿ · ಕರ್ನಾಟಕ'
                            : 'Public Forms Assistant',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10 * a11y.textScale,
                          color: mutedCol,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // Language switch pill button
              Semantics(
                button: true,
                label: isKn ? 'Switch to English' : 'ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಿ',
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isHigh
                        ? Colors.grey.shade200
                        : isDark
                        ? const Color(0xFF28413D)
                        : kMint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isHigh
                          ? Colors.black
                          : kTeal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: const Size(48, 36),
                    ),
                    icon: Icon(
                      Icons.language_rounded,
                      size: 16,
                      color: primary,
                    ),
                    label: Text(
                      isKn ? 'English' : 'ಕನ್ನಡ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * a11y.textScale,
                        color: primary,
                      ),
                    ),
                    onPressed: () {
                      appLanguageNotifier.value = isKn ? 'en' : 'kn';
                      StorageService.saveLanguage(appLanguageNotifier.value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Accessibility button
              Semantics(
                button: true,
                label: t('Accessibility Settings'),
                child: IconButton(
                  icon: const Icon(Icons.accessibility_new_rounded),
                  color: primary,
                  tooltip: t('Accessibility Settings'),
                  onPressed: () => AccessibilitySettingsDialog.show(context),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: IndexedStack(
            index: _selectedTabIndex,
            children: [
              // Tab 0: Unique Dashboard & Forms Catalog
              _buildUniqueDashboardTab(
                a11y,
                isHigh,
                isDark,
                bg,
                cardColor,
                textCol,
                mutedCol,
                primary,
                isKn,
              ),

              // Tab 1: Assistant Chat
              const AssistantChatScreen(),

              // Tab 2: My Drafts
              _buildDraftsTab(
                a11y,
                isHigh,
                bg,
                cardColor,
                textCol,
                primary,
                isKn,
              ),

              // Tab 3: Privacy & Help
              PrivacyHelpScreen(onDraftsChanged: _loadDrafts),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedTabIndex,
            onDestinationSelected: (idx) {
              setState(() => _selectedTabIndex = idx);
              if (idx == 0 || idx == 2) _loadDrafts();
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard_rounded),
                label: t('Home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: const Icon(Icons.chat_bubble_rounded),
                label: isKn ? 'ಸಹಾಯಕ' : 'Assistant',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: _savedDrafts.isNotEmpty,
                  label: Text('${_savedDrafts.length}'),
                  child: const Icon(Icons.description_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: _savedDrafts.isNotEmpty,
                  label: Text('${_savedDrafts.length}'),
                  child: const Icon(Icons.description_rounded),
                ),
                label: t('My drafts'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.shield_outlined),
                selectedIcon: const Icon(Icons.shield_rounded),
                label: t('Privacy & Help'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUniqueDashboardTab(
    AccessibilityService a11y,
    bool isHigh,
    bool isDark,
    Color bg,
    Color cardColor,
    Color textCol,
    Color mutedCol,
    Color primary,
    bool isKn,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bankFormsCount = formCatalogueList
        .where((form) => !form.isPublicService)
        .length;
    final govtFormsCount = formCatalogueList
        .where((form) => form.isPublicService)
        .length;

    final filteredForms = formCatalogueList.where((form) {
      if (_selectedCategory == 'Banking') return !form.isPublicService;
      if (_selectedCategory == 'Karnataka Public Services') {
        return form.isPublicService;
      }
      return false;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadDrafts,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        children: [
          // ==========================================
          // 1. POLISHED CIVIC HERO BANNER
          // ==========================================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isHigh
                  ? null
                  : const LinearGradient(
                      colors: [
                        Color(0xFF0A4E49),
                        Color(0xFF0E6F67),
                        Color(0xFF13867D),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              color: isHigh ? Colors.black : null,
              borderRadius: BorderRadius.circular(24),
              border: isHigh
                  ? Border.all(color: Colors.black, width: 2)
                  : Border.all(color: Colors.white.withValues(alpha: 0.14)),
              boxShadow: isHigh
                  ? null
                  : [
                      BoxShadow(
                        color: const Color(0xFF095A54).withValues(alpha: 0.22),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -12,
                  top: 16,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      size: 54,
                      color: Color(0x66FFFFFF),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isKn
                                ? 'ನಿಮ್ಮ ವೈಯಕ್ತಿಕ ಫಾರ್ಮ್ ಮಾರ್ಗದರ್ಶಿ'
                                : 'YOUR PERSONAL FORM GUIDE',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 10.5 * a11y.textScale,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isKn ? 'ನಮಸ್ಕಾರ 👋' : 'Namaste 👋',
                      style: TextStyle(
                        fontSize: 27 * a11y.textScale,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        isKn
                            ? 'ನಿಮ್ಮ ಮುಂದಿನ ಫಾರ್ಮ್‌ನ್ನು ಸುಲಭವಾಗಿ ಅರ್ಥಮಾಡಿಕೊಂಡು ಸಿದ್ಧಪಡಿಸೋಣ.'
                            : 'Let’s make your next form easier to understand and prepare.',
                        style: TextStyle(
                          fontSize: 14.5 * a11y.textScale,
                          color: Colors.white.withValues(alpha: 0.94),
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildHeroBadge(
                          icon: Icons.lock_outline_rounded,
                          label: isKn
                              ? 'ಸಾಧನದಲ್ಲೇ ಸುರಕ್ಷಿತ'
                              : 'Stays on device',
                          textScale: a11y.textScale,
                        ),
                        _buildHeroBadge(
                          icon: Icons.translate_rounded,
                          label: isKn ? 'ಕನ್ನಡ ಮತ್ತು English' : 'EN & ಕನ್ನಡ',
                          textScale: a11y.textScale,
                        ),
                        _buildHeroBadge(
                          icon: Icons.picture_as_pdf_outlined,
                          label: isKn
                              ? 'ಮುದ್ರಿಸಬಹುದಾದ ಕರಡು'
                              : 'Printable draft',
                          textScale: a11y.textScale,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Independent Project Trust Notice (explicit non-affiliation)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isHigh
                  ? const Color(0xFFF0F0F0)
                  : isDark
                  ? const Color(0xFF162523)
                  : const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isHigh ? Colors.black : primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_user_outlined, color: primary, size: 19),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    isKn
                        ? 'ಸ್ವತಂತ್ರ ಮಾರ್ಗದರ್ಶಿ: FormSaathi ಯಾವುದೇ ಬ್ಯಾಂಕ್ ಅಥವಾ ಸರ್ಕಾರಿ ಇಲಾಖೆಯ ಅಧಿಕೃತ ಆ್ಯಪ್ ಅಲ್ಲ ಅಥವಾ ಅವುಗಳಿಂದ ಮಾನ್ಯತೆ ಪಡೆದಿಲ್ಲ. ನಿಮ್ಮ ಕರಡು ಮತ್ತು ಸ್ಕ್ಯಾನ್‌ಗಳು ಈ ಸಾಧನದಲ್ಲೇ ಉಳಿಯುತ್ತವೆ.'
                        : 'Independent guide: FormSaathi is not an official bank or government app, and is not affiliated with or endorsed by any agency. Drafts and scans stay on this device.',
                    style: TextStyle(
                      fontSize: 12 * a11y.textScale,
                      color: textCol,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Step 1 <-> Step 2 smooth reduced-motion-aware transition
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              if (reduceMotion) return child;
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: _selectedCategory == null
                ? Column(
                    key: const ValueKey('dashboard_step_1'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isKn
                            ? 'ಹಂತ 1 · ನಿಮಗೆ ಯಾವ ಸೇವೆ ಬೇಕು?'
                            : 'Step 1 · What do you need help with?',
                        style: TextStyle(
                          fontSize: 18 * a11y.textScale,
                          fontWeight: FontWeight.w800,
                          color: textCol,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isKn
                            ? 'ಮೊದಲು ಬ್ಯಾಂಕಿಂಗ್ ಅಥವಾ ಸರ್ಕಾರಿ ಸೇವೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ. ಮುಂದೆ ಸರಿಯಾದ ಫಾರ್ಮ್ ತೋರಿಸುತ್ತೇವೆ.'
                            : 'First choose Banking or Government services. We’ll guide you to the right form next.',
                        style: TextStyle(
                          fontSize: 13.5 * a11y.textScale,
                          color: mutedCol,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildServiceChoiceCard(
                        title: isKn ? 'ಬ್ಯಾಂಕಿಂಗ್' : 'Banking',
                        subtitle: isKn
                            ? 'ಖಾತೆ, ಹಣ ವರ್ಗಾವಣೆ, ಠೇವಣಿ, ಸಾಲ ಮತ್ತು ಇತರೆ'
                            : 'Accounts, deposits, withdrawals, transfers, loans and more',
                        countBadge: isKn
                            ? '$bankFormsCount ಫಾರ್ಮ್‌ಗಳು'
                            : '$bankFormsCount forms',
                        icon: Icons.account_balance_rounded,
                        cardColor: cardColor,
                        textColor: textCol,
                        mutedColor: mutedCol,
                        accent: isDark ? const Color(0xFF72D8CB) : kTeal,
                        isHighContrast: isHigh,
                        textScale: a11y.textScale,
                        reduceMotion: reduceMotion,
                        onTap: () =>
                            setState(() => _selectedCategory = 'Banking'),
                      ),
                      const SizedBox(height: 12),
                      _buildServiceChoiceCard(
                        title: isKn ? 'ಸರ್ಕಾರಿ ಸೇವೆಗಳು' : 'Government services',
                        subtitle: isKn
                            ? 'ಕರ್ನಾಟಕದ ಸಾರ್ವಜನಿಕ ಸೇವೆಗಳು ಮತ್ತು ಅರ್ಜಿಗಳು'
                            : 'Karnataka public services and applications',
                        countBadge: isKn
                            ? '$govtFormsCount ಫಾರ್ಮ್'
                            : '$govtFormsCount form',
                        icon: Icons.assignment_ind_rounded,
                        cardColor: cardColor,
                        textColor: textCol,
                        mutedColor: mutedCol,
                        accent: isDark
                            ? const Color(0xFFFFC66D)
                            : const Color(0xFFB45309),
                        isHighContrast: isHigh,
                        textScale: a11y.textScale,
                        reduceMotion: reduceMotion,
                        onTap: () => setState(
                          () => _selectedCategory = 'Karnataka Public Services',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InteractiveDashboardCard(
                        cardColor: cardColor,
                        borderColor: isDark
                            ? const Color(0xFF22D3EE).withValues(alpha: 0.4)
                            : const Color(0xFFBAE6FD),
                        borderWidth: 1.2,
                        borderRadius: 16,
                        reduceMotion: reduceMotion,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const GuidedFormScanScreen(),
                          ),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.document_scanner_rounded,
                            color: Color(0xFF1B5E83),
                          ),
                          title: Text(
                            isKn
                                ? 'ಮಾರ್ಗದರ್ಶಿ ಫಾರ್ಮ್ ಸ್ಕ್ಯಾನರ್'
                                : 'Guided Form Scanner',
                            style: TextStyle(
                              color: textCol,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            isKn
                                ? 'ಕಾಗದದ ಫಾರ್ಮ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಮತ್ತು ಪ್ರತಿ ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಹಂತ ಹಂತವಾಗಿ ಬರೆಯಿರಿ.'
                                : 'Scan a paper form and get step-by-step box highlights.',
                            style: TextStyle(color: mutedCol),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InteractiveDashboardCard(
                        cardColor: cardColor,
                        borderColor: isDark
                            ? const Color(0xFF334A47)
                            : const Color(0xFFD6E7E2),
                        borderWidth: 1,
                        borderRadius: 16,
                        reduceMotion: reduceMotion,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AppointmentsScreen(),
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.event_available_rounded,
                            color: primary,
                          ),
                          title: Text(
                            t('Visit planning & online steps'),
                            style: TextStyle(
                              color: textCol,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            t(
                              'Find a published visit time, request a queue number, or prepare for an official portal.',
                            ),
                            style: TextStyle(color: mutedCol),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  )
                : Column(
                    key: ValueKey('dashboard_step_2_$_selectedCategory'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isKn
                                  ? 'ಹಂತ 2 · ${_selectedCategory == 'Banking' ? 'ಬ್ಯಾಂಕಿಂಗ್' : 'ಸರ್ಕಾರಿ'} ಸೇವೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ'
                                  : 'Step 2 · Choose a ${_selectedCategory == 'Banking' ? 'banking' : 'government'} service',
                              style: TextStyle(
                                fontSize: 17 * a11y.textScale,
                                fontWeight: FontWeight.w800,
                                color: textCol,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: isKn
                                ? 'ಸೇವಾ ವರ್ಗವನ್ನು ಬದಲಿಸಿ'
                                : 'Change service category',
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _selectedCategory = null),
                              icon: const Icon(Icons.edit_rounded, size: 17),
                              label: Text(isKn ? 'ಬದಲಿಸಿ' : 'Change'),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        isKn
                            ? 'ನಿಮ್ಮ ಕೆಲಸಕ್ಕೆ ಹೊಂದುವ ಆಯ್ಕೆಯನ್ನು ಒತ್ತಿ. ಮುಂದಿನ ಹಂತಗಳನ್ನು ಆ್ಯಪ್ ತೋರಿಸುತ್ತದೆ.'
                            : 'Tap the request that matches what you want to do. FormSaathi will guide you through the next steps.',
                        style: TextStyle(
                          fontSize: 13.5 * a11y.textScale,
                          color: mutedCol,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...filteredForms.map((form) {
                        final draft = _savedDrafts
                            .cast<SavedDraft?>()
                            .firstWhere(
                              (d) => d?.formTitle == form.title,
                              orElse: () => null,
                            );
                        final isKarnatakaGovt = form.isPublicService;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Semantics(
                            button: true,
                            label:
                                '${t(form.title)}, ${t(form.category)}. ${t(form.summary)}',
                            child: _InteractiveDashboardCard(
                              cardColor: cardColor,
                              borderColor: isHigh
                                  ? Colors.black
                                  : isDark
                                  ? const Color(0xFF334A47)
                                  : (isKarnatakaGovt
                                        ? const Color(0xFFFDE68A)
                                        : Colors.grey.shade200),
                              borderWidth: isHigh ? 2 : 1,
                              borderRadius: 16,
                              reduceMotion: reduceMotion,
                              onTap: () =>
                                  _openFormOverview(form, existingDraft: draft),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(11),
                                          decoration: BoxDecoration(
                                            color: isKarnatakaGovt
                                                ? const Color(0xFFFEF3C7)
                                                : (isDark
                                                      ? const Color(0xFF28413D)
                                                      : kMint),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            form.icon,
                                            color: isKarnatakaGovt
                                                ? const Color(0xFFB45309)
                                                : primary,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isKarnatakaGovt
                                                      ? const Color(0xFFFDE68A)
                                                      : (isDark
                                                            ? const Color(
                                                                0xFF28413D,
                                                              )
                                                            : const Color(
                                                                0xFFCCECE6,
                                                              )),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  t(form.category),
                                                  style: TextStyle(
                                                    color: isKarnatakaGovt
                                                        ? const Color(
                                                            0xFF78350F,
                                                          )
                                                        : primary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize:
                                                        10.5 * a11y.textScale,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                t(form.title),
                                                style: TextStyle(
                                                  fontSize: 16 * a11y.textScale,
                                                  fontWeight: FontWeight.bold,
                                                  color: textCol,
                                                  height: 1.25,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Semantics(
                                          button: true,
                                          label: t('Read this option aloud'),
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.volume_up_rounded,
                                            ),
                                            color: primary,
                                            tooltip: t(
                                              'Read this option aloud',
                                            ),
                                            onPressed: () {
                                              VoiceService.instance.speak(
                                                '${t(form.title)}. ${t(form.summary)}',
                                                language:
                                                    appLanguageNotifier.value,
                                                onMissingVoice: (message) {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(t(message)),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t(form.summary),
                                      style: TextStyle(
                                        fontSize: 13.5 * a11y.textScale,
                                        color: mutedCol,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.link_rounded,
                                          size: 14,
                                          color: primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${t('Official Source:')} ${form.officialSourceUrl}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11 * a11y.textScale,
                                              color: mutedCol,
                                            ),
                                          ),
                                        ),
                                        if (draft != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE0F2FE),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${draft.answers.length}/${form.fields.length} ${t('answered')}',
                                              style: TextStyle(
                                                fontSize: 11 * a11y.textScale,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFF0369A1),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
          ),

          if (_savedDrafts.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildActiveDraftBanner(
              a11y,
              isHigh,
              isDark,
              primary,
              cardColor,
              textCol,
              isKn,
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroBadge({
    required IconData icon,
    required String label,
    required double textScale,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11 * textScale,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChoiceCard({
    required String title,
    required String subtitle,
    required String countBadge,
    required IconData icon,
    required Color cardColor,
    required Color textColor,
    required Color mutedColor,
    required Color accent,
    required bool isHighContrast,
    required double textScale,
    required bool reduceMotion,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: '$title. $subtitle. $countBadge',
      child: _InteractiveDashboardCard(
        cardColor: cardColor,
        borderColor: isHighContrast
            ? Colors.black
            : accent.withValues(alpha: 0.35),
        borderWidth: isHighContrast ? 2 : 1.2,
        borderRadius: 18,
        reduceMotion: reduceMotion,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16.5 * textScale,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            countBadge,
                            style: TextStyle(
                              color: accent,
                              fontSize: 10.5 * textScale,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 13 * textScale,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, color: accent, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveDraftBanner(
    AccessibilityService a11y,
    bool isHigh,
    bool isDark,
    Color primary,
    Color cardColor,
    Color textCol,
    bool isKn,
  ) {
    final latestDraft = _savedDrafts.first;
    final form = formCatalogueList.firstWhere(
      (f) => f.title == latestDraft.formTitle,
      orElse: () => formCatalogueList.first,
    );
    final answered = latestDraft.answers.length;
    final total = form.fields.length;
    final progress = (answered / (total == 0 ? 1 : total)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHigh
            ? Colors.white
            : isDark
            ? const Color(0xFF1D332D)
            : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHigh
              ? Colors.black
              : isDark
              ? const Color(0xFF416F5D)
              : const Color(0xFF86EFAC),
          width: isHigh ? 2 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                color: Color(0xFF16A34A),
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isKn ? 'ಕರಡನ್ನು ಮುಂದುವರಿಸಿ' : 'Resume Your Saved Draft',
                  style: TextStyle(
                    fontSize: 14 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFF15803D),
                  ),
                ),
              ),
              Text(
                '$answered/$total',
                style: TextStyle(
                  fontSize: 12 * a11y.textScale,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? const Color(0xFF86EFAC)
                      : const Color(0xFF15803D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t(latestDraft.formTitle),
            style: TextStyle(
              fontSize: 15 * a11y.textScale,
              fontWeight: FontWeight.bold,
              color: textCol,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFDCFCE7),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF16A34A),
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => ConversationFlowScreen(
                          form: form,
                          initialAnswers: latestDraft.answers,
                          initialIndex: latestDraft.nextQuestionIndex,
                        ),
                      ),
                    )
                    .then((_) => _loadDrafts());
              },
              child: Text(
                t('Resume draft'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * a11y.textScale,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftsTab(
    AccessibilityService a11y,
    bool isHigh,
    Color bg,
    Color cardColor,
    Color textCol,
    Color primary,
    bool isKn,
  ) {
    if (_savedDrafts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.drafts_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                t('No drafts saved yet'),
                style: TextStyle(
                  fontSize: 18 * a11y.textScale,
                  fontWeight: FontWeight.bold,
                  color: textCol,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(
                  'When you start answering questions on any form, you can save your progress and continue here.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13 * a11y.textScale,
                  color: isHigh ? Colors.black87 : kMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: _savedDrafts.length,
      itemBuilder: (context, idx) {
        final draft = _savedDrafts[idx];
        final form = formCatalogueList.firstWhere(
          (f) => f.title == draft.formTitle,
          orElse: () => formCatalogueList.first,
        );

        return Card(
          color: cardColor,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        t(draft.formTitle),
                        style: TextStyle(
                          fontSize: 16 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                          color: textCol,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                      ),
                      tooltip: t('Delete Draft'),
                      onPressed: () async {
                        await StorageService.deleteDraft(draft.formTitle);
                        await _loadDrafts();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${draft.answers.length} / ${form.fields.length} ${t('Questions answered')}',
                  style: TextStyle(
                    fontSize: 13 * a11y.textScale,
                    color: isHigh ? Colors.black87 : kMuted,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => ConversationFlowScreen(
                                form: form,
                                initialAnswers: draft.answers,
                                initialIndex: draft.nextQuestionIndex,
                              ),
                            ),
                          )
                          .then((_) => _loadDrafts());
                    },
                    child: Text(t('Resume draft')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openFormOverview(FormCatalogueItem form, {SavedDraft? existingDraft}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) =>
                FormOverviewScreen(form: form, existingDraft: existingDraft),
          ),
        )
        .then((_) => _loadDrafts());
  }
}

/// Lightweight, accessible card with subtle press/hover feedback that respects
/// OS/user reduced-motion settings.
class _InteractiveDashboardCard extends StatefulWidget {
  const _InteractiveDashboardCard({
    required this.cardColor,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.reduceMotion,
    required this.onTap,
    required this.child,
  });

  final Color cardColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final bool reduceMotion;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_InteractiveDashboardCard> createState() =>
      _InteractiveDashboardCardState();
}

class _InteractiveDashboardCardState extends State<_InteractiveDashboardCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final duration = widget.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 140);
    final scale = !widget.reduceMotion && _isPressed ? 0.985 : 1.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: _isHovered
                  ? widget.borderColor.withValues(alpha: 0.85)
                  : widget.borderColor,
              width: widget.borderWidth,
            ),
            boxShadow: _isHovered && !widget.reduceMotion
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapCancel: () => setState(() => _isPressed = false),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTap: widget.onTap,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
