import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../auth/presentation/auth_controller.dart';

class _BotMessage {
  const _BotMessage({required this.text, required this.isUser});
  final String text;
  final bool isUser;
}

class HubMitraScreen extends ConsumerStatefulWidget {
  const HubMitraScreen({
    super.key,
    this.initialTab = 0,
    this.initialBargainPrompt,
  });

  final int initialTab;
  final String? initialBargainPrompt;

  @override
  ConsumerState<HubMitraScreen> createState() => _HubMitraScreenState();
}

class _HubMitraScreenState extends ConsumerState<HubMitraScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _chatCtrl = TextEditingController();
  final _translateCtrl = TextEditingController();
  final _bargainCtrl = TextEditingController();

  final List<_BotMessage> _messages = [
    const _BotMessage(
      text:
          'Namaskara! I am Hub Mitra (powered by Botpress). Ask me in Kannada, English, or Hindi about temples, jathras, 1-day heritage plans, folk stories, reel captions, or polite bargaining!',
      isUser: false,
    ),
  ];

  bool _isSending = false;
  bool _voiceListening = false;
  String _translateTarget = 'kn';
  String? _translatedOutput;
  String? _bargainOutput;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 3),
    );
    if (widget.initialBargainPrompt != null) {
      _bargainCtrl.text = widget.initialBargainPrompt!;
      _bargainOutput = _buildBargainAdvice(widget.initialBargainPrompt!);
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _chatCtrl.dispose();
    _translateCtrl.dispose();
    _bargainCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final botpress = ref.watch(botpressServiceProvider);
    final lang = ref.watch(languageProvider);
    final district = ref.watch(authControllerProvider).user?.district ??
        ref.watch(onboardingProvider).district;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hub Mitra AI'),
            Text(
              botpress.isConfigured
                  ? 'Botpress Cloud Connected • ${lang.nativeName}'
                  : 'Botpress Ready (Multilingual Local Engine) • ${lang.nativeName}',
              style: const TextStyle(fontSize: 11, color: HeritageColors.mutedUmber),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: HeritageColors.deepMaroon,
          indicatorColor: HeritageColors.saffron,
          tabs: const [
            Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Chat & Plan'),
            Tab(icon: Icon(Icons.translate), text: 'Translate & Voice'),
            Tab(icon: Icon(Icons.handshake_outlined), text: 'Bargain Coach'),
            Tab(icon: Icon(Icons.record_voice_over_outlined), text: 'Phrases'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildChatTab(lang, district),
          _buildTranslatorTab(),
          _buildBargainTab(),
          _buildConversationHelperTab(),
        ],
      ),
    );
  }

  Widget _buildChatTab(AppLanguage lang, String district) {
    final quickPrompts = [
      'Plan a 1-day heritage trip in $district',
      'Tell a 2-minute story behind Bengaluru Karaga',
      'Write a Kannada + English caption & hashtags for Dollu Kunitha reel',
      'Translate folk phrase: "Banni namma oorina jathrege"',
      'Events near me this weekend',
    ];

    return Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: quickPrompts.map((q) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(q, style: const TextStyle(fontSize: 11.5)),
                  onPressed: () => _sendChat(q, lang, district),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final m = _messages[i];
              return Align(
                alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(13),
                  constraints: const BoxConstraints(maxWidth: 310),
                  decoration: BoxDecoration(
                    color: m.isUser ? HeritageColors.deepMaroon : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: m.isUser
                        ? null
                        : Border.all(color: HeritageColors.gold.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    m.text,
                    style: TextStyle(
                      color: m.isUser ? Colors.white : HeritageColors.charcoal,
                      height: 1.4,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ask in Kannada, English, or Hindi...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSending
                      ? null
                      : () {
                          final txt = _chatCtrl.text.trim();
                          if (txt.isEmpty) return;
                          _chatCtrl.clear();
                          _sendChat(txt, lang, district);
                        },
                  child: _isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _sendChat(String prompt, AppLanguage lang, String district) async {
    setState(() {
      _messages.add(_BotMessage(text: prompt, isUser: true));
      _isSending = true;
    });

    final bpReply = await ref.read(botpressServiceProvider).sendMessage(
          text: prompt,
          languageCode: lang.code,
          district: district,
        );

    final reply = bpReply ?? _localBotAnswer(prompt, lang, district);
    if (!mounted) return;
    setState(() {
      _isSending = false;
      _messages.add(_BotMessage(text: reply, isUser: false));
    });
  }

  String _localBotAnswer(String prompt, AppLanguage lang, String district) {
    final p = prompt.toLowerCase();
    if (p.contains('trip') || p.contains('plan')) {
      return '1-Day $district Heritage Plan:\n'
          '• 7:30 AM: Start at the main historic temple precinct ($district).\n'
          '• 10:30 AM: Walk the Heritage Trail & visit local GI craft ateliers.\n'
          '• 1:00 PM: Traditional regional lunch (Ragi Mudde / Jolada Roti / Neer Dosa).\n'
          '• 5:30 PM: Evening cultural performance & Bazaar souvenir walk.';
    }
    if (p.contains('karaga') || p.contains('story')) {
      return '2-Minute Story — Bengaluru Karaga:\n'
          'Celebrated for over 300 years at Sri Dharmaraya Swamy Temple (Tigalarapete), the Karaga honors Draupadi as Adishakti. On Chaitra Purnima midnight, the priest balances a pyramid-shaped floral pot without touching it by hand, escorted by sword-bearing Veerakumaras.';
    }
    if (p.contains('caption') || p.contains('hashtag')) {
      return 'Caption Idea:\n'
          '"Rhythm of our roots! Feel the thunder of Dollu Kunitha echoes at Mysuru.\n'
          'ಮಣ್ಣಿನ ಸೊಗಡು, ಡೊಳ್ಳಿನ ನಾದ!"\n'
          'Hashtags: #HeritageHub #FolkDanceChallenge #MyJathra #KarnatakaCulture';
    }
    if (p.contains('banni') || p.contains('translate')) {
      return 'Phrase Meaning:\n'
          '"ಬನ್ನಿ ನಮ್ಮ ಊರಿನ ಜಾತ್ರೆಗೆ (Banni namma oorina jathrege)"\n'
          '• English: "Come, join our town’s jathra festival!"\n'
          '• Hindi: "आइए हमारे गाँव की जात्रा में शामिल हों!"';
    }
    if (p.contains('secret') || p.contains('alien') || p.contains('invent')) {
      return 'I don\'t know — I only share verified, source-based heritage history and cultural traditions.';
    }

    switch (lang) {
      case AppLanguage.kn:
        return 'ನಮಸ್ಕಾರ! $district ಕುರಿತು ನಿಮ್ಮ ಪ್ರಶ್ನೆಗೆ ಉತ್ತರ: ಹತ್ತಿರದ ಪ್ರಮುಖ ಜಾತ್ರೆಗಳು, ದೇವಾಲಯಗಳು ಮತ್ತು ಕರಕುಶಲ ಮಳಿಗೆಗಳನ್ನು Events ಹಾಗೂ Bazaar ನಲ್ಲಿ ನೋಡಿ. ಹೆಚ್ಚಿನ ವಿವರ ಬೇಕಾದರೆ ಕೇಳಿ!';
      case AppLanguage.hi:
        return 'नमस्कार! $district की विरासत से जुड़े उत्सव, मंदिर और शिल्प बाज़ार आप Events और Bazaar टैब में देख सकते हैं। किसी विशेष स्थान या कहानी के बारे में पूछें!';
      case AppLanguage.en:
        return 'Namaskara! For $district, check Events for upcoming jathras & heritage walks, or tap Translate / Bargain Coach tabs above for live shopping & travel assistance.';
    }
  }

  Widget _buildTranslatorTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: HeritageColors.warmIvory,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  _voiceListening ? HeritageColors.crimsonAlert : HeritageColors.deepMaroon,
              child: Icon(
                _voiceListening ? Icons.mic : Icons.mic_none,
                color: Colors.white,
              ),
            ),
            title: Text(_voiceListening
                ? 'Listening (Live Voice Translator Active)...'
                : 'Voice Mode — Live Shop & Jathra Translator'),
            subtitle: const Text(
              'Tap to simulate speaking; Bot speaks back & displays pronunciation.',
            ),
            onTap: () {
              setState(() {
                _voiceListening = !_voiceListening;
                if (!_voiceListening) {
                  _translateCtrl.text = 'How much is this silk saree?';
                  _translatedOutput = _translateNow(_translateCtrl.text, _translateTarget);
                }
              });
            },
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _translateCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Type or speak in English / Kannada / Hindi',
            hintText: 'e.g. How much is this? / Where is the temple?',
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _translateTarget,
          decoration: const InputDecoration(labelText: 'Translate To'),
          items: const [
            DropdownMenuItem(value: 'kn', child: Text('Kannada (with English pronunciation)')),
            DropdownMenuItem(value: 'hi', child: Text('Hindi (with English pronunciation)')),
            DropdownMenuItem(value: 'en', child: Text('English')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _translateTarget = v);
          },
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (_translateCtrl.text.trim().isEmpty) return;
            setState(() {
              _translatedOutput = _translateNow(_translateCtrl.text, _translateTarget);
            });
          },
          icon: const Icon(Icons.translate),
          label: const Text('Translate Instantly'),
        ),
        if (_translatedOutput != null) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(_translatedOutput!, style: const TextStyle(height: 1.5)),
            ),
          ),
        ],
      ],
    );
  }

  String _translateNow(String input, String target) {
    final lower = input.toLowerCase();
    if (lower.contains('how much') || lower.contains('price') || lower.contains('cost')) {
      if (target == 'kn') {
        return 'Kannada: ಇದರ ಬೆಲೆ ಎಷ್ಟು?\nPronunciation: "Idara bele eshtu?"\nTip: Always smile and say Namaskara first.';
      }
      if (target == 'hi') {
        return 'Hindi: इसकी कीमत कितनी है?\nPronunciation: "Iski keemat kitni hai?"';
      }
      return 'English: How much does this cost?';
    }
    if (lower.contains('temple') || lower.contains('where')) {
      if (target == 'kn') {
        return 'Kannada: ದೇವಾಲಯ ಎಲ್ಲಿದೆ?\nPronunciation: "Devalaya ellide?"';
      }
      return 'Hindi: मंदिर कहाँ है?\nPronunciation: "Mandir kahaan hai?"';
    }
    return target == 'kn'
        ? 'Kannada: ದಯವಿಟ್ಟು ಸಹಾಯ ಮಾಡಿ — "$input"\nPronunciation: "Dayavittu sahaya maadi"'
        : target == 'hi'
            ? 'Hindi: कृपया मदद करें — "$input"\nPronunciation: "Kripaya madad karein"'
            : 'English translation ready for: "$input"';
  }

  Widget _buildBargainTab() {
    const situations = [
      'Asking the real price',
      'Asking for a polite discount',
      'Asking for better quality',
      'Walking away politely',
      'Closing the deal happily',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Polite & Respectful Bargain Coach',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        const Text(
          'Supports local artisans fairly — never rude or cheating the seller.',
          style: TextStyle(fontSize: 12.5, color: HeritageColors.mutedUmber),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bargainCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Describe item & target price',
            hintText: 'e.g. This silk saree is ₹5000, I want it for ₹3500',
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: HeritageColors.saffron),
          onPressed: () {
            if (_bargainCtrl.text.trim().isEmpty) return;
            setState(() => _bargainOutput = _buildBargainAdvice(_bargainCtrl.text));
          },
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Get 3 Polite Lines + Fair Price'),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: situations.map((sit) {
            return ActionChip(
              label: Text(sit, style: const TextStyle(fontSize: 12)),
              onPressed: () => setState(() => _bargainOutput = _situationAdvice(sit)),
            );
          }).toList(),
        ),
        if (_bargainOutput != null) ...[
          const SizedBox(height: 14),
          Card(
            color: HeritageColors.warmIvory,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(_bargainOutput!, style: const TextStyle(height: 1.5)),
            ),
          ),
        ],
      ],
    );
  }

  String _buildBargainAdvice(String input) {
    return 'Fair Price Estimate: ~75%–85% of quoted price for handmade craft/silk.\n\n'
        '3 Polite Lines to Say (Kannada + Meaning):\n'
        '1) "ಅಣ್ಣಾ/ಅಕ್ಕಾ, ನಿಮ್ಮ ಕಲೆ ತುಂಬಾ ಚೆನ್ನಾಗಿದೆ. ನನ್ನ ಬಜೆಟ್‌ಗೆ ಸ್ವಲ್ಪ ಕಡಿಮೆ ಮಾಡಿಕೊಡ್ತೀರಾ?"\n'
        '   ("Anna/Akka, nimma kale tumba chennagide. Nanna budget-ge svalpa kadime maadikodteera?")\n'
        '   Meaning: Your craftsmanship is lovely! Could you adjust the price slightly for my budget?\n\n'
        '2) "ನಾನು ಎರಡು ತಗೊಂಡ್ರೆ ಒಳ್ಳೆಯ ಬೆಲೆ ಕೊಡ್ತೀರಾ?"\n'
        '   ("Naanu eradu tagondre olleya bele kodteera?")\n'
        '   Meaning: If I buy two items, could you give a good combined price?\n\n'
        '3) "ನಮ್ಮ ಕೊನೆಯ ಬೆಲೆ ₹3,800 – ₹4,000 ಒಳಗೆ ಆಗಬಹುದಾ?"\n'
        '   ("Namma koneya bele ₹3,800–₹4,000 olage aagabahudaa?")\n'
        '   Meaning: Can we meet around ₹3,800–₹4,000 fairly?';
  }

  String _situationAdvice(String situation) {
    switch (situation) {
      case 'Asking the real price':
        return 'Kannada: "ಇದರ ನಿಜವಾದ ಬೆಲೆ ಎಷ್ಟು ಅಣ್ಣಾ?" ("Idara nijavaada bele eshtu anna?")\nHindi: "भैया, इसका सही दाम क्या है?" ("Bhaiya, iska sahi daam kya hai?")';
      case 'Asking for better quality':
        return 'Kannada: "ಇದಕ್ಕಿಂತ ಉತ್ತಮ ಗುಣಮಟ್ಟದ ಬಟ್ಟೆ/ಕಲೆ ತೋರಿಸಿ" ("Idakkinta uttama gunamattada batte torisi")\nMeaning: Please show me your finest quality piece.';
      case 'Walking away politely':
        return 'Kannada: "ಧನ್ಯವಾದಗಳು, ನಾನು ಸ್ವಲ್ಪ ನೋಡಿ ವಾಪಸ್ ಬರ್ತೀನಿ" ("Dhanyavaadagalu, naanu svalpa nodi vaapas barteeni")\nMeaning: Thank you so much, I will look around and come back.';
      case 'Closing the deal happily':
        return 'Kannada: "ಸರಿ, ತುಂಬಾ ಸಂತೋಷ! ಪ್ಯಾಕ್ ಮಾಡಿ" ("Sari, tumba santosha! Pack maadi")\nMeaning: Deal! Very happy with this, please pack it!';
      default:
        return 'Kannada: "ದಯವಿಟ್ಟು ಸ್ವಲ್ಪ ರಿಯಾಯಿತಿ ಕೊಡಿ" ("Dayavittu svalpa riyaayiti kodi")\nMeaning: Kindly offer a small discount.';
    }
  }

  Widget _buildConversationHelperTab() {
    const packs = [
      (
        'Asking Directions to a Temple / Shop',
        'KN: "ದೇವಾಲಯಕ್ಕೆ ದಾರಿ ಯಾವುದು?" (Devalayakke daari yaavudu?)',
        'HI: "मंदिर का रास्ता किधर है?" (Mandir ka raasta kidhar hai?)',
      ),
      (
        'Asking About Food (Veg, Spicy, Price)',
        'KN: "ಇದು ಶುದ್ಧ ಸಸ್ಯಾಹಾರಿಯಾ? ಖಾರ ಕಡಿಮೆ ಇರಲಿ" (Idu shuddha sasyaahaariyaa? Khaara kadime irali)',
        'HI: "क्या यह शुद्ध शाकाहारी है? कम तीखा बनाना" (Kya yeh shuddh shakahari hai?)',
      ),
      (
        'Talking to a Folk Artist',
        'KN: "ನಿಮ್ಮ ಪ್ರದರ್ಶನ ಅದ್ಭುತವಾಗಿತ್ತು!" (Nimma pradarshana adbhutavaagittu!)',
        'HI: "आपकी लोक कला बहुत अद्भुत थी!" (Aapki lok kala bahut adbhut thi!)',
      ),
      (
        'Asking for a Photo',
        'KN: "ಒಂದು ಫೋಟೋ ತೆಗೆಯಬಹುದಾ?" (Ondu photo tegeyabahudaa?)',
        'HI: "क्या मैं एक फ़ोटो ले सकता हूँ?" (Kya main ek photo le sakta hoon?)',
      ),
      (
        'Asking Event Timings',
        'KN: "ಈ ಕಾರ್ಯಕ್ರಮ ಎಷ್ಟು ಗಂಟೆಗೆ ಶುರುವಾಗುತ್ತೆ?" (Ee kaaryakrama eshtu gantege shuruvaagutte?)',
        'HI: "यह कार्यक्रम कितने बजे शुरू होगा?" (Yeh karyakram kitne baje shuru hoga?)',
      ),
      (
        'Thanking Someone Warmly',
        'KN: "ತುಂಬಾ ಧನ್ಯವಾದಗಳು!" (Tumba dhanyavaadagalu!)',
        'HI: "बहुत-बहुत धन्यवाद!" (Bahut-bahut dhanyavaad!)',
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: packs.length,
      itemBuilder: (_, i) {
        final p = packs[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.$1, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(p.$2, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 4),
                Text(p.$3, style: const TextStyle(height: 1.4, color: HeritageColors.mutedUmber)),
              ],
            ),
          ),
        );
      },
    );
  }
}
