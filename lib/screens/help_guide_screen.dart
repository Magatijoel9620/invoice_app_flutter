import 'package:flutter/material.dart';

import '../app/design_tokens.dart';
import '../screens/onboarding/onboarding_screen.dart';

class HelpGuideScreen extends StatefulWidget {
  const HelpGuideScreen({super.key, this.userId});

  final String? userId;

  @override
  State<HelpGuideScreen> createState() => _HelpGuideScreenState();
}

class _HelpGuideScreenState extends State<HelpGuideScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _topics = <_HelpTopic>[
    _HelpTopic(
      title: 'Business profile and branding',
      category: 'Business settings',
      summary: 'The details shown on your invoices and receipts.',
      icon: Icons.storefront_outlined,
      instructions: [
        'Open More → Business settings.',
        'Review your business name, phone, email, address and optional KRA PIN.',
        'Choose a logo and currency code under Branding & currency.',
        'Save your changes. The saved business profile is used by invoice presentation.',
      ],
    ),
    _HelpTopic(
      title: 'Invoice defaults and payment details',
      category: 'Business settings',
      summary: 'Set the defaults used when preparing invoices.',
      icon: Icons.tune_rounded,
      instructions: [
        'Open Business settings and find Invoice defaults.',
        'Set the invoice prefix and default due period.',
        'Enable VAT only when it applies to your business, then review the configured rate.',
        'Add the M-Pesa Till, Paybill or bank details you want displayed, plus your invoice footer message.',
      ],
    ),
    _HelpTopic(
      title: 'Customers',
      category: 'Records',
      summary: 'Create and find the customer records used on invoices.',
      icon: Icons.people_alt_outlined,
      instructions: [
        'Open Customers from the main navigation.',
        'Use the search field to find an existing customer.',
        'Create a customer record with the available contact details, then open the profile when you need to review it.',
      ],
    ),
    _HelpTopic(
      title: 'Products and services',
      category: 'Records',
      summary: 'Maintain reusable catalogue entries for invoice line items.',
      icon: Icons.inventory_2_outlined,
      instructions: [
        'Open Catalog from the main navigation.',
        'Add a product or service and enter its available description and price details.',
        'Choose catalogue entries while preparing an invoice, or update the catalogue when details change.',
      ],
    ),
    _HelpTopic(
      title: 'Create and manage invoices',
      category: 'Invoices',
      summary: 'Prepare, review and find invoice records.',
      icon: Icons.receipt_long_outlined,
      instructions: [
        'Choose Invoice from Home or Invoices to start a new invoice.',
        'Select a customer, add line items and review the totals before saving.',
        'Open an invoice from the invoice list to review its details and use the actions available for that record.',
        'Use Archived invoices under More to find archived records and access the available restore or delete actions.',
      ],
    ),
    _HelpTopic(
      title: 'Invoice documents',
      category: 'Invoices',
      summary: 'Preview and share invoice documents.',
      icon: Icons.picture_as_pdf_outlined,
      instructions: [
        'Open the invoice you want to share.',
        'Use the document or share action provided on that invoice screen.',
        'The PDF uses the business identity, branding and invoice details saved in the app.',
      ],
    ),
    _HelpTopic(
      title: 'Dashboard and reports',
      category: 'Review activity',
      summary: 'Understand the business overview and report summaries.',
      icon: Icons.insights_outlined,
      instructions: [
        'Home opens the dashboard and its current business summary.',
        'Open Reports under More to review the available report periods and summaries.',
        'Use the report export actions when you need a PDF or CSV copy.',
        'Archived invoices are not part of the active invoice list; use the archive destination to review them.',
      ],
    ),
    _HelpTopic(
      title: 'Offline work and cloud sync',
      category: 'Account and sync',
      summary: 'Understand local work, pending changes and sync status.',
      icon: Icons.cloud_sync_outlined,
      instructions: [
        'InvoiceEasy keeps local business records available on the device.',
        'When connectivity is available, the app can synchronize pending changes with the cloud.',
        'Open Account to review sync status and use the manual sync action.',
        'Pending or failed changes should be treated as not yet confirmed in the cloud. Review the status and retry when appropriate.',
      ],
    ),
    _HelpTopic(
      title: 'Account, password and subscription',
      category: 'Account and sync',
      summary: 'Manage sign-in details and review subscription access.',
      icon: Icons.manage_accounts_outlined,
      instructions: [
        'Open Account under More to review your account profile and sign-in actions.',
        'Use Reset password to request password-reset instructions for the signed-in email address.',
        'Open Subscription from the app bar to review the current plan, access state and payment history.',
        'Sign out and Delete account are separate actions. Read their confirmation messages before proceeding.',
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_HelpTopic> get _filteredTopics {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _topics;

    return _topics.where((topic) {
      final searchable = [
        topic.title,
        topic.category,
        topic.summary,
        ...topic.instructions,
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  Future<void> _replayOnboarding() async {
    final userId = widget.userId?.trim();
    if (userId == null || userId.isEmpty) return;

    await Navigator.of(context).push<void>(
      AppMotion.pageRoute(context,
        builder: (_) => OnboardingScreen(
          userId: userId,
          onFinished: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final topics = _filteredTopics;

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Guide')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find your way around InvoiceEasy',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Search a topic or expand a guide below. The instructions describe the current app workflows.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (widget.userId?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: _replayOnboarding,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Replay welcome tour'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: 'Search help topics',
                  hintText: 'Search by topic, feature or keyword',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                label: topics.isEmpty
                    ? 'No help topics found for ${_query.trim()}.'
                    : '${topics.length} ${topics.length == 1 ? 'help topic' : 'help topics'} found.',
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      topics.isEmpty
                          ? 'No results'
                          : '${topics.length} ${topics.length == 1 ? 'topic' : 'topics'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AppMotion.standard,
                child: topics.isEmpty
                    ? _NoHelpResults(query: _query, key: const ValueKey('empty'))
                    : Column(
                        key: ValueKey('results-${_query.toLowerCase()}'),
                        children: [
                          for (final topic in topics)
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: ExpansionTile(
                                key: PageStorageKey<String>(topic.title),
                                leading: Icon(topic.icon),
                                title: Text(
                                  topic.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  topic.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  18,
                                ),
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Chip(label: Text(topic.category)),
                                  ),
                                  for (var i = 0; i < topic.instructions.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            radius: 12,
                                            backgroundColor: theme
                                                .colorScheme
                                                .secondaryContainer,
                                            child: Text(
                                              '${i + 1}',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: theme.colorScheme
                                                        .onSecondaryContainer,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              topic.instructions[i],
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(height: 1.4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoHelpResults extends StatelessWidget {
  const _NoHelpResults({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 36,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          const Text('No matching help topics'),
          const SizedBox(height: 4),
          Text(
            'Try another search term for “$query”.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _HelpTopic {
  const _HelpTopic({
    required this.title,
    required this.category,
    required this.summary,
    required this.icon,
    required this.instructions,
  });

  final String title;
  final String category;
  final String summary;
  final IconData icon;
  final List<String> instructions;
}
