import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/external_launcher.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  static const String _contactEmail = 'contact@chittortech.in';
  static const int _maxFeedbackChars = 1500;

  final _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _feedbackCtrl = TextEditingController();
  final _actCtrl = TextEditingController();
  final _sectionCtrl = TextEditingController();
  final _discrepancyCtrl = TextEditingController();
  final _sourceRefCtrl = TextEditingController();

  String? _selectedCategoryKey;
  String? _categoryError;
  String _lastAutoSubject = '';
  bool _subjectManuallyEdited = false;
  String _appVersion = AppConstants.appVersion;

  static const _categorySpecs = [
    ('fbCatGeneral', 'fbSubGeneral'),
    ('fbCatFeature', 'fbSubFeature'),
    ('fbCatUiUx', 'fbSubUiUx'),
    ('fbCatBug', 'fbSubBug'),
    ('fbCatLegalInfo', 'fbSubLegalInfo'),
    ('fbCatMapping', 'fbSubMapping'),
    ('fbCatHindi', 'fbSubHindi'),
    ('fbCatIncident', 'fbSubIncident'),
    ('fbCatOther', 'fbSubOther'),
  ];

  bool get _isLegalDiscrepancyCategory =>
      _selectedCategoryKey == 'fbCatLegalInfo' ||
      _selectedCategoryKey == 'fbCatMapping' ||
      _selectedCategoryKey == 'fbCatHindi';

  @override
  void initState() {
    super.initState();
    ExternalLauncher.getAppVersion().then((ver) {
      if (mounted && ver != null && ver.isNotEmpty) {
        setState(() => _appVersion = ver);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    _feedbackCtrl.dispose();
    _actCtrl.dispose();
    _sectionCtrl.dispose();
    _discrepancyCtrl.dispose();
    _sourceRefCtrl.dispose();
    super.dispose();
  }

  void _onSelectCategory(String catKey, String subKey, AppLanguage lang) {
    final autoSubject = AppStrings.get(lang, subKey);
    final currentText = _subjectCtrl.text.trim();
    final canAutoFill = !_subjectManuallyEdited ||
        currentText.isEmpty ||
        currentText == _lastAutoSubject;

    setState(() {
      _selectedCategoryKey = catKey;
      _categoryError = null;
      if (canAutoFill) {
        _subjectCtrl.text = autoSubject;
        _subjectCtrl.selection = TextSelection.collapsed(offset: autoSubject.length);
        _lastAutoSubject = autoSubject;
        _subjectManuallyEdited = false;
      }
    });
  }

  String _buildProfessionalEmailBody(AppLanguage lang) {
    final categoryLabel = AppStrings.get(lang, _selectedCategoryKey!);
    final subjectText = _subjectCtrl.text.trim();
    final messageText = _feedbackCtrl.text.trim();
    final nameText = _nameCtrl.text.trim();
    final emailText = _emailCtrl.text.trim();

    final buf = StringBuffer()
      ..writeln('Dear ChittorTech Development Team,')
      ..writeln()
      ..writeln(
        'I would like to share the following feedback regarding the NyayaSetu by ChittorTech application.',
      )
      ..writeln()
      ..writeln('Feedback Category: $categoryLabel')
      ..writeln('Subject: $subjectText')
      ..writeln()
      ..writeln('Feedback Details:')
      ..writeln(messageText);

    final hasLegalDetails = _isLegalDiscrepancyCategory &&
        (_actCtrl.text.trim().isNotEmpty ||
            _sectionCtrl.text.trim().isNotEmpty ||
            _discrepancyCtrl.text.trim().isNotEmpty ||
            _sourceRefCtrl.text.trim().isNotEmpty);

    if (hasLegalDetails) {
      buf
        ..writeln()
        ..writeln('Legal Reference Details:');
      if (_actCtrl.text.trim().isNotEmpty) {
        buf.writeln('Act Name: ${_actCtrl.text.trim()}');
      }
      if (_sectionCtrl.text.trim().isNotEmpty) {
        buf.writeln('Section Number: ${_sectionCtrl.text.trim()}');
      }
      if (_discrepancyCtrl.text.trim().isNotEmpty) {
        buf.writeln('Discrepancy: ${_discrepancyCtrl.text.trim()}');
      }
      if (_sourceRefCtrl.text.trim().isNotEmpty) {
        buf.writeln('Official Source Reference: ${_sourceRefCtrl.text.trim()}');
      }
    }

    if (nameText.isNotEmpty || emailText.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('Submitted By:');
      if (nameText.isNotEmpty) buf.writeln('Name: $nameText');
      if (emailText.isNotEmpty) buf.writeln('Email: $emailText');
    }

    buf
      ..writeln()
      ..writeln('Application Information:')
      ..writeln('Application: ${AppConstants.appName}')
      ..writeln('Version: $_appVersion')
      ..writeln()
      ..writeln('Thank you for your time and consideration.')
      ..writeln()
      ..writeln('Regards,');
    if (nameText.isNotEmpty) {
      buf.writeln(nameText);
    }

    return buf.toString().trimRight();
  }

  void _reviewAndSubmit(AppLanguage lang) {
    FocusScope.of(context).unfocus();
    final validForm = _formKey.currentState?.validate() ?? false;
    if (_selectedCategoryKey == null) {
      setState(() => _categoryError = AppStrings.get(lang, 'fbCategoryRequired'));
      return;
    }
    setState(() => _categoryError = null);
    if (!validForm) return;

    final categoryLabel = AppStrings.get(lang, _selectedCategoryKey!);
    final userSubject = _subjectCtrl.text.trim();
    final emailSubject = '${AppConstants.appName} — $userSubject';
    final emailBody = _buildProfessionalEmailBody(lang);
    final nameText = _nameCtrl.text.trim();
    final emailText = _emailCtrl.text.trim();
    final isHi = lang == AppLanguage.hi;

    showClaudeDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final tokens = ctx.tokens;
        return AlertDialog(
          title: Text(AppStrings.get(lang, 'fbReviewModalTitle')),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ReviewFieldRow(
                    label: isHi ? 'प्राप्तकर्ता' : 'Recipient',
                    value: _contactEmail,
                  ),
                  _ReviewFieldRow(
                    label: AppStrings.get(lang, 'fbCategoryLabel'),
                    value: categoryLabel,
                  ),
                  _ReviewFieldRow(
                    label: AppStrings.get(lang, 'fbSubjectLabel'),
                    value: emailSubject,
                  ),
                  if (nameText.isNotEmpty)
                    _ReviewFieldRow(
                      label: isHi ? 'नाम' : 'Name',
                      value: nameText,
                    ),
                  if (emailText.isNotEmpty)
                    _ReviewFieldRow(
                      label: isHi ? 'ईमेल' : 'Email',
                      value: emailText,
                    ),
                  _ReviewFieldRow(
                    label: AppStrings.get(lang, 'fbMessageLabel'),
                    value: _feedbackCtrl.text.trim(),
                  ),
                  if (_isLegalDiscrepancyCategory &&
                      (_actCtrl.text.trim().isNotEmpty ||
                          _sectionCtrl.text.trim().isNotEmpty ||
                          _discrepancyCtrl.text.trim().isNotEmpty ||
                          _sourceRefCtrl.text.trim().isNotEmpty))
                    _ReviewFieldRow(
                      label: AppStrings.get(lang, 'fbLegalSectionHeader'),
                      value: [
                        if (_actCtrl.text.trim().isNotEmpty)
                          '${isHi ? 'अधिनियम' : 'Act'}: ${_actCtrl.text.trim()}',
                        if (_sectionCtrl.text.trim().isNotEmpty)
                          '${isHi ? 'धारा' : 'Section'}: ${_sectionCtrl.text.trim()}',
                        if (_discrepancyCtrl.text.trim().isNotEmpty)
                          _discrepancyCtrl.text.trim(),
                        if (_sourceRefCtrl.text.trim().isNotEmpty)
                          '${isHi ? 'स्रोत' : 'Source'}: ${_sourceRefCtrl.text.trim()}',
                      ].join('\n'),
                    ),
                  _ReviewFieldRow(
                    label: isHi ? 'ऐप संस्करण' : 'Application Version',
                    value: '${AppConstants.appName} v$_appVersion',
                    isLast: true,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tokens.bg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Text(
                      AppStrings.get(lang, 'fbEmailReviewNote'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(AppStrings.get(lang, 'fbEditBtn')),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: 'To: $_contactEmail\nSubject: $emailSubject\n\n$emailBody',
                      ),
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.get(lang, 'fbCopiedToast'))),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: Text(AppStrings.get(lang, 'fbCopyEmail')),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    final opened = await ExternalLauncher.openEmail(
                      to: _contactEmail,
                      subject: emailSubject,
                      body: emailBody,
                    );
                    if (!mounted) return;
                    if (!opened) {
                      _showNoEmailAppDialog(lang, emailSubject, emailBody);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.get(lang, 'fbEmailOpenedToast'))),
                      );
                    }
                  },
                  icon: const Icon(Icons.mail_outline_rounded, size: 17),
                  label: Text(AppStrings.get(lang, 'fbOpenEmailApp')),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showNoEmailAppDialog(AppLanguage lang, String subject, String body) {
    showClaudeDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get(lang, 'fbNoEmailAppTitle')),
        content: Text(AppStrings.get(lang, 'fbNoEmailAppBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppStrings.get(lang, 'close')),
          ),
          FilledButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: 'To: $_contactEmail\nSubject: $subject\n\n$body'),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.get(lang, 'fbCopiedToast'))),
                );
              }
            },
            child: Text(AppStrings.get(lang, 'fbCopyEmail')),
          ),
        ],
      ),
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: MotionKit.dur(context, const Duration(milliseconds: 380)),
      curve: MotionKit.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final isHi = lang == AppLanguage.hi;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'feedbackTitle')),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                NoticeBanner(
                  tone: NoticeTone.gold,
                  icon: Icons.mail_outline_rounded,
                  title: AppStrings.get(lang, 'feedbackTitle'),
                  message: AppStrings.get(lang, 'fbOfflineComposeNote'),
                ),
                const SizedBox(height: AppSpacing.md),

                // 1. Feedback Category Selector (High-Contrast Selected State)
                Text(
                  '${AppStrings.get(lang, 'fbCategoryLabel')} *',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _categorySpecs.map((spec) {
                    final catKey = spec.$1;
                    final subKey = spec.$2;
                    final selected = _selectedCategoryKey == catKey;
                    return ChoiceChip(
                      label: Text(AppStrings.get(lang, catKey)),
                      selected: selected,
                      selectedColor: tokens.navy,
                      backgroundColor: tokens.surface,
                      checkmarkColor: tokens.gold,
                      showCheckmark: true,
                      side: BorderSide(
                        color: selected ? tokens.navy : tokens.border,
                        width: selected ? 1.5 : 1.0,
                      ),
                      labelStyle: theme.textTheme.bodySmall?.copyWith(
                        color: selected ? Colors.white : tokens.navy,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => _onSelectCategory(catKey, subKey, lang),
                    );
                  }).toList(),
                ),
                AnimatedSwitcher(
                  duration: MotionKit.dur(context, const Duration(milliseconds: 180)),
                  child: _categoryError == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _categoryError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: tokens.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 2. Subject (Auto-populated & Customizable)
                TextFormField(
                  controller: _subjectCtrl,
                  textInputAction: TextInputAction.next,
                  onChanged: (val) {
                    final trimmed = val.trim();
                    if (trimmed.isEmpty) {
                      _subjectManuallyEdited = false;
                    } else if (trimmed != _lastAutoSubject) {
                      _subjectManuallyEdited = true;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: '${AppStrings.get(lang, 'fbSubjectLabel')} *',
                    hintText: AppStrings.get(lang, 'fbSubjectHint'),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return AppStrings.get(lang, 'fbSubjectRequired');
                    }
                    if (v.trim().length < 3) {
                      return AppStrings.get(lang, 'fbSubjectTooShort');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),

                // 3. Feedback / Suggestion (Mandatory + Counter)
                TextFormField(
                  controller: _feedbackCtrl,
                  minLines: 4,
                  maxLines: 7,
                  maxLength: _maxFeedbackChars,
                  decoration: InputDecoration(
                    labelText: '${AppStrings.get(lang, 'fbMessageLabel')} *',
                    hintText: AppStrings.get(lang, 'fbMessageHint'),
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return AppStrings.get(lang, 'fbMessageRequired');
                    }
                    if (v.trim().length < 10) {
                      return AppStrings.get(lang, 'fbMessageTooShort');
                    }
                    return null;
                  },
                ),

                // 4. Optional Legal Discrepancy Fields
                AnimatedSize(
                  duration: MotionKit.dur(context, MotionKit.cardExpandDuration),
                  curve: MotionKit.easeOutQuad,
                  child: _isLegalDiscrepancyCategory
                      ? Card(
                          margin: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get(lang, 'fbLegalSectionHeader'),
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi
                                      ? 'वैकल्पिक — कृपया आधार, केस या FIR विवरण न लिखें।'
                                      : 'Optional — do not include Aadhaar, case details, or FIR documents.',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _actCtrl,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.get(lang, 'fbActNameLabel'),
                                    hintText: isHi ? 'IPC 1860 / BNS 2023' : 'IPC 1860 / BNS 2023',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                TextFormField(
                                  controller: _sectionCtrl,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.get(lang, 'fbSectionNumberLabel'),
                                    hintText: isHi ? 'जैसे 302 / 103(1)' : 'e.g. 302 / 103(1)',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                TextFormField(
                                  controller: _discrepancyCtrl,
                                  minLines: 2,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.get(lang, 'fbDiscrepancyLabel'),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                TextFormField(
                                  controller: _sourceRefCtrl,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.get(lang, 'fbSourceRefLabel'),
                                    hintText: isHi ? 'इंडिया कोड / राजपत्र / NCRB' : 'India Code / Gazette / NCRB',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),

                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.get(lang, 'fbOptionalContactHeader'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: AppStrings.get(lang, 'fbNameLabel'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: AppStrings.get(lang, 'fbEmailLabel'),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                    return emailOk ? null : AppStrings.get(lang, 'fbEmailInvalid');
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // 5. Prominent Gold-Accented Review Feedback Button
                PressScale(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.gold,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 52),
                      ),
                      onPressed: () => _reviewAndSubmit(lang),
                      icon: const Icon(Icons.rate_review_outlined),
                      label: Text(AppStrings.get(lang, 'fbReviewBtn')),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 6. Compact Official Contact Section
                Text(
                  isHi ? 'प्रत्यक्ष संपर्क चैनल' : 'Official Contact Channels',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  child: Column(
                    children: [
                      _CompactContactTile(
                        icon: Icons.support_agent_outlined,
                        label: isHi ? 'सामान्य सहायता एवं प्रतिक्रिया' : 'General Support & Feedback',
                        value: 'contact@chittortech.in',
                        isHi: isHi,
                        onCopy: () => _copyValue(context, 'contact@chittortech.in', isHi),
                      ),
                      Divider(color: tokens.border, height: 1),
                      _CompactContactTile(
                        icon: Icons.business_center_outlined,
                        label: isHi ? 'व्यापार एवं व्यावसायिक पूछताछ' : 'Business & Enquiries',
                        value: 'business@chittortech.in',
                        isHi: isHi,
                        onCopy: () => _copyValue(context, 'business@chittortech.in', isHi),
                      ),
                      Divider(color: tokens.border, height: 1),
                      _CompactContactTile(
                        icon: Icons.alternate_email_outlined,
                        label: isHi ? 'वैकल्पिक संपर्क' : 'Alternative Contact',
                        value: 'chittortech@gmail.com',
                        isHi: isHi,
                        onCopy: () => _copyValue(context, 'chittortech@gmail.com', isHi),
                      ),
                      Divider(color: tokens.border, height: 1),
                      ListTile(
                        leading: Icon(Icons.language_outlined, color: tokens.navy),
                        title: Text(
                          isHi ? 'आधिकारिक वेबसाइट' : 'Official Website',
                          style: theme.textTheme.bodySmall,
                        ),
                        subtitle: Text(
                          'https://chittortech.in',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Icon(Icons.open_in_new_rounded, size: 18, color: tokens.textMuted),
                        onTap: () => ExternalLauncher.openUrl('https://chittortech.in'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TricolourDeveloperFooter(
                lang: lang,
                onBackToTop: _scrollToTop,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyValue(BuildContext context, String value, bool isHi) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isHi ? 'कॉपी किया गया: $value' : 'Copied: $value'),
        ),
      );
    }
  }
}

class _ReviewFieldRow extends StatelessWidget {
  const _ReviewFieldRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: tokens.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
          ),
        ],
      ),
    );
  }
}

class _CompactContactTile extends StatelessWidget {
  const _CompactContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.isHi,
    required this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isHi;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: tokens.navy),
      title: Text(label, style: theme.textTheme.bodySmall),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: tokens.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: IconButton(
        tooltip: isHi ? 'कॉपी करें' : 'Copy',
        onPressed: onCopy,
        icon: Icon(Icons.copy_rounded, size: 18, color: tokens.textMuted),
      ),
      onTap: onCopy,
    );
  }
}
