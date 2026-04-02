import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class FAQPage extends StatefulWidget {
  const FAQPage({super.key});

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _expandedIndex;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FAQItem> _getFAQItems(LanguageProvider lang) {
    return [
      FAQItem(
        category: lang.t('faq_category_account'),
        icon: Iconsax.user,
        color: Colors.blue,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_change_username'),
            answer: lang.t('faq_a_change_username'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_cannot_change_password'),
            answer: lang.t('faq_a_cannot_change_password'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_change_photo'),
            answer: lang.t('faq_a_change_photo'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_forgot_password'),
            answer: lang.t('faq_a_forgot_password'),
          ),
        ],
      ),
      FAQItem(
        category: lang.t('faq_category_attendance'),
        icon: Iconsax.scan_barcode,
        color: Colors.green,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_qr_attendance'),
            answer: lang.t('faq_a_qr_attendance'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_absence_request'),
            answer: lang.t('faq_a_absence_request'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_absence_process'),
            answer: lang.t('faq_a_absence_process'),
          ),
        ],
      ),
      FAQItem(
        category: lang.t('faq_category_class'),
        icon: Iconsax.calendar,
        color: Colors.orange,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_view_schedule'),
            answer: lang.t('faq_a_view_schedule'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_view_materials'),
            answer: lang.t('faq_a_view_materials'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_view_grades'),
            answer: lang.t('faq_a_view_grades'),
          ),
        ],
      ),
      FAQItem(
        category: lang.t('faq_category_news'),
        icon: Iconsax.notification,
        color: AppColors.accentTeal,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_notification_settings'),
            answer: lang.t('faq_a_notification_settings'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_interact_news'),
            answer: lang.t('faq_a_interact_news'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_view_all_news'),
            answer: lang.t('faq_a_view_all_news'),
          ),
        ],
      ),
      FAQItem(
        category: lang.t('faq_category_chat'),
        icon: Iconsax.message,
        color: Colors.teal,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_use_chatbot'),
            answer: lang.t('faq_a_use_chatbot'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_disable_chat'),
            answer: lang.t('faq_a_disable_chat'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_contact_instructor'),
            answer: lang.t('faq_a_contact_instructor'),
          ),
        ],
      ),
      FAQItem(
        category: lang.t('faq_category_security'),
        icon: Iconsax.shield_tick,
        color: Colors.red,
        questions: [
          FAQQuestion(
            question: lang.t('faq_q_data_security'),
            answer: lang.t('faq_a_data_security'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_report_security'),
            answer: lang.t('faq_a_report_security'),
          ),
          FAQQuestion(
            question: lang.t('faq_q_account_suspended'),
            answer: lang.t('faq_a_account_suspended'),
          ),
        ],
      ),
    ];
  }

  List<FAQItem> _getFilteredFAQs(LanguageProvider lang) {
    final faqItems = _getFAQItems(lang);
    if (_searchQuery.isEmpty) return faqItems;

    return faqItems
        .map((category) {
          final filteredQuestions = category.questions
              .where((q) =>
                  q.question
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ||
                  q.answer.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();

          if (filteredQuestions.isEmpty) return null;

          return FAQItem(
            category: category.category,
            icon: category.icon,
            color: category.color,
            questions: filteredQuestions,
          );
        })
        .whereType<FAQItem>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final filteredFAQs = _getFilteredFAQs(lang);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lang.t('faq_title')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.primary,
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _expandedIndex = null;
                });
              },
              decoration: InputDecoration(
                hintText: lang.t('search_faq'),
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Iconsax.close_circle),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: AppSpacing.roundedMd,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredFAQs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.search_normal,
                            size: 64, color: AppColors.border),
                        SizedBox(height: AppSpacing.lg),
                        Text(
                          lang.t('no_results_found'),
                          style:
                              TextStyle(fontSize: AppTypography.titleLarge, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: filteredFAQs.length,
                    itemBuilder: (context, categoryIndex) {
                      final category = filteredFAQs[categoryIndex];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color:
                                        category.color.withValues(alpha: 0.1),
                                    borderRadius: AppSpacing.roundedSm,
                                  ),
                                  child: Icon(category.icon,
                                      color: category.color, size: 20),
                                ),
                                SizedBox(width: AppSpacing.md),
                                Text(
                                  category.category,
                                  style: const TextStyle(
                                      fontSize: AppTypography.headlineSmall,
                                      fontWeight: AppTypography.bold),
                                ),
                              ],
                            ),
                          ),
                          ...category.questions.asMap().entries.map((entry) {
                            final questionIndex = entry.key;
                            final question = entry.value;
                            final globalIndex =
                                categoryIndex * 100 + questionIndex;
                            final isExpanded = _expandedIndex == globalIndex;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: AppSpacing.roundedMd,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Theme(
                                data: Theme.of(context)
                                    .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color:
                                          category.color.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Q',
                                        style: TextStyle(
                                          color: category.color,
                                          fontWeight: AppTypography.bold,
                                          fontSize: AppTypography.headlineSmall,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    question.question,
                                    style: const TextStyle(
                                        fontWeight: AppTypography.semiBold,
                                        fontSize: AppTypography.titleMedium),
                                  ),
                                  trailing: Icon(
                                    isExpanded
                                        ? Iconsax.arrow_up_2
                                        : Iconsax.arrow_down_1,
                                    color: category.color,
                                  ),
                                  onExpansionChanged: (expanded) {
                                    setState(() {
                                      _expandedIndex =
                                          expanded ? globalIndex : null;
                                    });
                                  },
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(AppSpacing.lg),
                                      decoration: BoxDecoration(
                                        color: AppColors.backgroundGrey,
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(12),
                                          bottomRight: Radius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.green
                                                  .withValues(alpha: 0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: Text(
                                                'A',
                                                style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: AppTypography.bold,
                                                  fontSize: AppTypography.headlineSmall,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: AppSpacing.md),
                                          Expanded(
                                            child: Text(
                                              question.answer,
                                              style: TextStyle(
                                                fontSize: AppTypography.titleSmall,
                                                color: AppColors.textPrimary,
                                                height: 1.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          SizedBox(height: AppSpacing.sm),
                        ],
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  lang.t('cant_find_answer'),
                  style: TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary),
                ),
                SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(lang.t('feature_in_development'))),
                      );
                    },
                    icon: const Icon(Iconsax.message_question),
                    label: Text(lang.t('contact_admin')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FAQItem {
  final String category;
  final IconData icon;
  final Color color;
  final List<FAQQuestion> questions;

  FAQItem({
    required this.category,
    required this.icon,
    required this.color,
    required this.questions,
  });
}

class FAQQuestion {
  final String question;
  final String answer;

  FAQQuestion({
    required this.question,
    required this.answer,
  });
}
