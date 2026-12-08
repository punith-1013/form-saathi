import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/voice_service.dart';
import 'form_overview_screen.dart';

class ChatMessage {
  const ChatMessage(this.text, {this.isUser = false, this.form});

  final String text;
  final bool isUser;
  final FormCatalogueItem? form;
}

/// Bilingual conversational AI assistant helping low-literacy users find
/// the right public-service and banking forms.
class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({super.key});

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final VoiceService _voiceService = VoiceService.instance;

  late final List<ChatMessage> _messages;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _messages = [
      ChatMessage(
        t(
          'Tell me what you need help with. You can type naturally, or choose a request below.',
        ),
      ),
      ChatMessage(
        t(
          'For example: I want to open an account, apply for caste/income certificate, deposit cash, or update phone number.',
        ),
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  FormCatalogueItem? _matchForm(String rawText) {
    final text = ' ${rawText.toLowerCase()} ';
    bool hasAny(List<String> terms) => terms.any(text.contains);

    // Seva Sindhu / Caste / Income
    if (hasAny([
      'caste',
      'income',
      'certificate',
      'scholarship',
      'seva sindhu',
      'revenue',
      'ಜಾತಿ',
      'ಆದಾಯ',
      'ಪ್ರಮಾಣಪತ್ರ',
    ])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'karnataka_seva_sindhu_income_caste',
        orElse: () => formCatalogueList.first,
      );
    }

    // Savings account
    if (hasAny([
      'open',
      'savings',
      'new account',
      'bank account',
      'ಖಾತೆ',
      'ತೆರೆಯಲು',
    ])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'bank_savings_account',
        orElse: () => formCatalogueList.first,
      );
    }

    // Deposit cash
    if (hasAny(['deposit', 'add money', 'pay cash', 'ಠೇವಣಿ', 'ಜಮೆ'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'deposit_cash',
        orElse: () => formCatalogueList.first,
      );
    }

    // Withdraw cash
    if (hasAny(['withdraw', 'take cash', 'ಡ್ರಾ', 'ಹಣ ತೆಗೆಯಲು'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'withdraw_cash',
        orElse: () => formCatalogueList.first,
      );
    }

    // Personal loan
    if (hasAny(['loan', 'borrow', 'credit money', 'ಸಾಲ'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'apply_personal_loan',
        orElse: () => formCatalogueList.first,
      );
    }

    // Credit card
    if (hasAny(['credit card', 'card apply', 'ಕಾರ್ಡ್'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'apply_credit_card',
        orElse: () => formCatalogueList.first,
      );
    }

    // Cheque book
    if (hasAny(['cheque', 'check book', 'ಚೆಕ್ ಬುಕ್'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'request_cheque_book',
        orElse: () => formCatalogueList.first,
      );
    }

    // Mobile update
    if (hasAny(['mobile', 'phone', 'number change', 'ಫೋನ್', 'ಮೊಬೈಲ್'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'update_mobile_number',
        orElse: () => formCatalogueList.first,
      );
    }

    // Address update
    if (hasAny(['address', 'shift', 'relocate', 'ವಿಳಾಸ'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'update_address',
        orElse: () => formCatalogueList.first,
      );
    }

    // Fixed deposit
    if (hasAny(['fd', 'fixed deposit', 'fixed', 'ಮುದ್ದತಿ ಠೇವಣಿ'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'open_fixed_deposit',
        orElse: () => formCatalogueList.first,
      );
    }

    // Account closure
    if (hasAny(['close', 'closure', 'ಖಾತೆ ಮುಚ್ಚಲು'])) {
      return formCatalogueList.firstWhere(
        (f) => f.id == 'close_bank_account',
        orElse: () => formCatalogueList.first,
      );
    }

    return null;
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    final matched = _matchForm(text);

    setState(() {
      _messages.add(ChatMessage(text, isUser: true));
      if (matched != null) {
        _messages.add(
          ChatMessage(
            t(
              'I think this service fits what you requested. You can review requirements and start answering below:',
            ),
            form: matched,
          ),
        );
      } else {
        _messages.add(
          ChatMessage(
            t(
              'I couldn’t find an exact match. Try one of the services from the list or describe what you want to do.',
            ),
          ),
        );
      }
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleVoice() async {
    if (_isListening) {
      await _voiceService.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final success = await _voiceService.startListening(
      language: appLanguageNotifier.value,
      onListeningState: (val) {
        if (mounted) setState(() => _isListening = val);
      },
      onResult: (words) {
        if (mounted) {
          _controller.text = words;
          _sendMessage(words);
        }
      },
    );

    if (!success && mounted) {
      setState(() => _isListening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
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
        final primary = isHigh
            ? kHighContrastPrimary
            : isDark
            ? const Color(0xFF72D8CB)
            : kTeal;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            title: Text(
              t('Chat with FormSaathi'),
              style: TextStyle(
                color: textCol,
                fontSize: 18 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              // Messages list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: _messages.length,
                  itemBuilder: (context, idx) {
                    final msg = _messages[idx];
                    return Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.82,
                        ),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: msg.isUser
                              ? (isHigh ? Colors.black : primary)
                              : cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: isHigh
                              ? Border.all(color: Colors.black, width: 1.5)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(
                                fontSize: 14 * a11y.textScale,
                                color: msg.isUser ? Colors.white : textCol,
                                height: 1.35,
                              ),
                            ),
                            if (msg.form != null) ...[
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isHigh
                                      ? Colors.white
                                      : kMint,
                                  foregroundColor: primary,
                                  elevation: 0,
                                ),
                                icon: Icon(msg.form!.icon, size: 20),
                                label: Text(
                                  t(msg.form!.title),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * a11y.textScale,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          FormOverviewScreen(form: msg.form!),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Suggestion chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    _buildQuickPrompt('Open savings account'),
                    _buildQuickPrompt('Seva Sindhu Caste & Income Certificate'),
                    _buildQuickPrompt('Deposit cash'),
                    _buildQuickPrompt('Update mobile number'),
                  ],
                ),
              ),

              // Input Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border(
                    top: BorderSide(
                      color: isHigh ? Colors.black : Colors.grey.shade300,
                      width: isHigh ? 1.5 : 0.8,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Voice Input
                    Semantics(
                      button: true,
                      label: t('Voice input'),
                      child: IconButton(
                        icon: Icon(
                          _isListening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          color: _isListening ? Colors.red : primary,
                        ),
                        onPressed: _toggleVoice,
                        tooltip: t('Voice input'),
                      ),
                    ),
                    const SizedBox(width: 4),

                    // Text Field
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _sendMessage,
                        decoration: InputDecoration(
                          hintText: t('Type what you need...'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Send Button
                    Semantics(
                      button: true,
                      label: t('Send'),
                      child: IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send_rounded, size: 20),
                        onPressed: () => _sendMessage(_controller.text),
                        tooltip: t('Send'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickPrompt(String prompt) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(t(prompt), style: const TextStyle(fontSize: 12)),
        onPressed: () => _sendMessage(prompt),
      ),
    );
  }
}
