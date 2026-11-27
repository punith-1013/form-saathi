import 'package:material_ui/material_ui.dart';
import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import 'accessibility_dialog.dart';
import 'assistant_chat_screen.dart';
import 'conversation_flow_screen.dart';
import 'form_overview_screen.dart';
import 'privacy_help_screen.dart';

/// Uniquely styled, accessible home dashboard for FormSaathi.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  String _selectedCategory = 'All Services';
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
        final bg = isHigh ? Colors.white : kPaper;
        final cardColor = isHigh ? const Color(0xFFF0F0F0) : Colors.white;
        final textCol = isHigh ? Colors.black : kInk;
        final primary = isHigh ? kHighContrastPrimary : kTeal;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: isHigh ? Colors.white : Colors.white,
            elevation: isHigh ? 2 : 0.8,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kMint,
                    borderRadius: BorderRadius.circular(10),
                    border: isHigh ? Border.all(color: Colors.black, width: 1.5) : null,
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: kTeal,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FormSaathi',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 20 * a11y.textScale,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      isKn ? 'ಫಾರ್ಮ್ ಸಂಗಾತಿ · ಕರ್ನಾಟಕ' : 'Public Forms Assistant',
                      style: TextStyle(
                        fontSize: 10 * a11y.textScale,
                        color: isHigh ? Colors.black87 : kMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
                    color: isHigh ? Colors.grey.shade200 : kMint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isHigh ? Colors.black : kTeal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: const Size(48, 36),
                    ),
                    icon: Icon(Icons.language_rounded, size: 16, color: primary),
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
              _buildUniqueDashboardTab(a11y, isHigh, bg, cardColor, textCol, primary, isKn),

              // Tab 1: Assistant Chat
              const AssistantChatScreen(),

              // Tab 2: My Drafts
              _buildDraftsTab(a11y, isHigh, bg, cardColor, textCol, primary, isKn),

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
                label: t('Bank assistant'),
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
    Color bg,
    Color cardColor,
    Color textCol,
    Color primary,
    bool isKn,
  ) {
    final filteredForms = formCatalogueList.where((form) {
      if (_selectedCategory == 'Banking') return !form.isPublicService;
      if (_selectedCategory == 'Karnataka Public Services') {
        return form.isPublicService;
      }
      return true;
    }).toList();

    final now = DateTime.now();
    final dateDisplay = '${now.day} ${_getMonthName(now.month, isKn)} ${now.year}';

    return RefreshIndicator(
      onRefresh: _loadDrafts,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        children: [
          // ==========================================
          // 1. UNIQUE CIVIC HERO BANNER
          // ==========================================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isHigh
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xFF095A54), Color(0xFF0F7A72), Color(0xFF148A81)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              color: isHigh ? Colors.black : null,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isHigh
                  ? null
                  : [
                      BoxShadow(
                        color: const Color(0xFF095A54).withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded, size: 14, color: Color(0xFFFDE047)),
                          const SizedBox(width: 5),
                          Text(
                            isKn ? 'ಕರ್ನಾಟಕ ಸೇವಾ ಮಾರ್ಗದರ್ಶಿ' : 'Karnataka Civic Guide',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11 * a11y.textScale,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      dateDisplay,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11 * a11y.textScale,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  isKn ? 'ನಮಸ್ಕಾರ \u{1F44B}' : 'Namaste \u{1F44B}',
                  style: TextStyle(
                    fontSize: 26 * a11y.textScale,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t('What can we help\nyou do today?'),
                  style: TextStyle(
                    fontSize: 15 * a11y.textScale,
                    color: Colors.white.withValues(alpha: 0.92),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ==========================================
          // 2. QUICK FAST-TRACK SERVICES SHORTCUTS
          // ==========================================
          Row(
            children: [
              Text(
                isKn ? 'ಜನಪ್ರಿಯ ಸೇವೆಗಳು' : 'Fast-Track Services',
                style: TextStyle(
                  fontSize: 15 * a11y.textScale,
                  fontWeight: FontWeight.bold,
                  color: textCol,
                ),
              ),
              const Spacer(),
              Text(
                isKn ? '೧-ಟ್ಯಾಪ್ ಪ್ರಾರಂಭ' : '1-Tap Start',
                style: TextStyle(
                  fontSize: 11 * a11y.textScale,
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Fast Track 1: Seva Sindhu
              Expanded(
                child: _buildFastTrackCard(
                  title: isKn ? 'ಸೇವಾ ಸಿಂಧು ಪ್ರಮಾಣಪತ್ರ' : 'Seva Sindhu Certificate',
                  subtitle: isKn ? 'ಜಾತಿ ಮತ್ತು ಆದಾಯ' : 'Caste & Income',
                  icon: Icons.assignment_ind_rounded,
                  badgeColor: const Color(0xFFFEF3C7),
                  badgeTextColor: const Color(0xFF92400E),
                  badgeLabel: isKn ? 'ಸರಕಾರಿ' : 'Govt',
                  a11y: a11y,
                  isHigh: isHigh,
                  cardColor: cardColor,
                  textCol: textCol,
                  onTap: () {
                    final form = formCatalogueList.firstWhere(
                      (f) => f.id == 'karnataka_seva_sindhu_income_caste',
                      orElse: () => formCatalogueList.first,
                    );
                    _openFormOverview(form);
                  },
                ),
              ),
              const SizedBox(width: 10),
              // Fast Track 2: Savings Account
              Expanded(
                child: _buildFastTrackCard(
                  title: isKn ? 'ಉಳಿತಾಯ ಖಾತೆ' : 'Savings Account',
                  subtitle: isKn ? 'ಬ್ಯಾಂಕ್ ಶಾಖೆ ಅರ್ಜಿ' : 'Open Account',
                  icon: Icons.account_balance_rounded,
                  badgeColor: const Color(0xFFE0F2FE),
                  badgeTextColor: const Color(0xFF0369A1),
                  badgeLabel: isKn ? 'ಬ್ಯಾಂಕಿಂಗ್' : 'Banking',
                  a11y: a11y,
                  isHigh: isHigh,
                  cardColor: cardColor,
                  textCol: textCol,
                  onTap: () {
                    final form = formCatalogueList.firstWhere(
                      (f) => f.id == 'bank_savings_account',
                      orElse: () => formCatalogueList.first,
                    );
                    _openFormOverview(form);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ==========================================
          // 3. VOICE AI ASSISTANT CARD TRIGGER
          // ==========================================
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _selectedTabIndex = 1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isHigh ? Colors.white : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isHigh ? Colors.black : const Color(0xFFBBF7D0),
                  width: isHigh ? 2 : 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('Chat with FormSaathi'),
                          style: TextStyle(
                            fontSize: 14 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                            color: textCol,
                          ),
                        ),
                        Text(
                          isKn ? 'ಮಾತನಾಡಿ ಅಥವಾ ಟೈಪ್ ಮಾಡಿ ಹುಡುಕಿ' : 'Ask questions or speak naturally',
                          style: TextStyle(
                            fontSize: 11.5 * a11y.textScale,
                            color: isHigh ? Colors.black87 : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ==========================================
          // 4. ACTIVE DRAFTS PROMINENT RESUME CARD (If any)
          // ==========================================
          if (_savedDrafts.isNotEmpty) ...[
            _buildActiveDraftBanner(a11y, isHigh, primary, cardColor, textCol, isKn),
            const SizedBox(height: 18),
          ],

          // ==========================================
          // 5. CATEGORY FILTER PILLS WITH BADGE COUNTS
          // ==========================================
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryPill(
                  'All Services',
                  '${formCatalogueList.length}',
                  a11y,
                  primary,
                ),
                const SizedBox(width: 8),
                _buildCategoryPill(
                  'Karnataka Public Services',
                  '1',
                  a11y,
                  primary,
                ),
                const SizedBox(width: 8),
                _buildCategoryPill(
                  'Banking',
                  '10',
                  a11y,
                  primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ==========================================
          // 6. ENHANCED FORM CARDS WITH BADGES & TTS
          // ==========================================
          ...filteredForms.map((form) {
            final draft = _savedDrafts.cast<SavedDraft?>().firstWhere(
                  (d) => d?.formTitle == form.title,
                  orElse: () => null,
                );

            final isKarnatakaGovt = form.isPublicService;

            return Semantics(
              button: true,
              label: '${form.title}, category ${form.category}. Tap to view.',
              child: Card(
                color: cardColor,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isHigh
                        ? Colors.black
                        : (isKarnatakaGovt ? const Color(0xFFFDE68A) : Colors.grey.shade200),
                    width: isHigh ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openFormOverview(form, existingDraft: draft),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: isKarnatakaGovt
                                    ? const Color(0xFFFEF3C7)
                                    : kMint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                form.icon,
                                color: isKarnatakaGovt ? const Color(0xFFB45309) : primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isKarnatakaGovt
                                              ? const Color(0xFFFDE68A)
                                              : const Color(0xFFCCECE6),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          t(form.category),
                                          style: TextStyle(
                                            color: isKarnatakaGovt
                                                ? const Color(0xFF78350F)
                                                : primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10 * a11y.textScale,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    t(form.title),
                                    style: TextStyle(
                                      fontSize: 16 * a11y.textScale,
                                      fontWeight: FontWeight.bold,
                                      color: textCol,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Audio read aloud button
                            Semantics(
                              button: true,
                              label: t('Read this option aloud'),
                              child: IconButton(
                                icon: const Icon(Icons.volume_up_rounded),
                                color: primary,
                                tooltip: t('Read this option aloud'),
                                onPressed: () {
                                  VoiceService.instance.speak(
                                    '${t(form.title)}. ${t(form.summary)}',
                                    language: appLanguageNotifier.value,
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
                            fontSize: 13 * a11y.textScale,
                            color: isHigh ? Colors.black87 : kMuted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.verified_outlined, size: 14, color: kTeal),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${t('Official Source:')} ${form.officialSourceUrl}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5 * a11y.textScale,
                                  color: kMuted,
                                ),
                              ),
                            ),
                            if (draft != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(6),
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
    );
  }

  Widget _buildFastTrackCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color badgeColor,
    required Color badgeTextColor,
    required String badgeLabel,
    required AccessibilityService a11y,
    required bool isHigh,
    required Color cardColor,
    required Color textCol,
    required VoidCallback onTap,
  }) {
    return Card(
      color: cardColor,
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isHigh ? Colors.black : Colors.grey.shade200,
          width: isHigh ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: kTeal, size: 22),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 9.5 * a11y.textScale,
                        fontWeight: FontWeight.bold,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * a11y.textScale,
                  color: textCol,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11 * a11y.textScale,
                  color: kMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveDraftBanner(
    AccessibilityService a11y,
    bool isHigh,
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
        color: isHigh ? Colors.white : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHigh ? Colors.black : const Color(0xFF86EFAC),
          width: isHigh ? 2 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: Color(0xFF16A34A), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isKn ? 'ಕರಡನ್ನು ಮುಂದುವರಿಸಿ' : 'Resume Your Saved Draft',
                  style: TextStyle(
                    fontSize: 14 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF15803D),
                  ),
                ),
              ),
              Text(
                '$answered/$total',
                style: TextStyle(
                  fontSize: 12 * a11y.textScale,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF15803D),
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
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF16A34A)),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ConversationFlowScreen(
                      form: form,
                      initialAnswers: latestDraft.answers,
                      initialIndex: latestDraft.nextQuestionIndex,
                    ),
                  ),
                ).then((_) => _loadDrafts());
              },
              child: Text(
                t('Resume draft'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13 * a11y.textScale),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(
    String category,
    String count,
    AccessibilityService a11y,
    Color primary,
  ) {
    final isSelected = _selectedCategory == category;
    return ChoiceChip(
      label: Text(
        '${t(category)} ($count)',
        style: TextStyle(
          fontSize: 12.5 * a11y.textScale,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
      ),
      onSelected: (selected) {
        if (selected) setState(() => _selectedCategory = category);
      },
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
              Icon(Icons.drafts_outlined, size: 64, color: Colors.grey.shade400),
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
                t('When you start answering questions on any form, you can save your progress and continue here.'),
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
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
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
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ConversationFlowScreen(
                            form: form,
                            initialAnswers: draft.answers,
                            initialIndex: draft.nextQuestionIndex,
                          ),
                        ),
                      ).then((_) => _loadDrafts());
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FormOverviewScreen(
          form: form,
          existingDraft: existingDraft,
        ),
      ),
    ).then((_) => _loadDrafts());
  }

  String _getMonthName(int month, bool isKn) {
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const kn = ['ಜನವರಿ', 'ಫೆಬ್ರವರಿ', 'ಮಾರ್ಚ್', 'ಏಪ್ರಿಲ್', 'ಮೇ', 'ಜೂನ್', 'ಜುಲೈ', 'ಆಗಸ್ಟ್', 'ಸೆಪ್ಟೆಂಬರ್', 'ಅಕ್ಟೋಬರ್', 'ನವೆಂಬರ್', 'ಡಿಸೆಂಬರ್'];
    final idx = (month - 1).clamp(0, 11);
    return isKn ? kn[idx] : en[idx];
  }
}
