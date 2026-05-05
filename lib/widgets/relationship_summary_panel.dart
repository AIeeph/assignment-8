import 'package:flutter/material.dart';

import '../state/app_state.dart';

class RelationshipSummaryPanel extends StatelessWidget {
  const RelationshipSummaryPanel({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ER Relationships',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            _RelationshipRow(
              icon: Icons.bookmark_added_outlined,
              label: 'USER saves MOVIE',
              value: appState.savedMovies.length.toString(),
            ),
            _RelationshipRow(
              icon: Icons.visibility_outlined,
              label: 'USER watches MOVIE',
              value: appState.watchEvents.length.toString(),
            ),
            _RelationshipRow(
              icon: Icons.manage_search_outlined,
              label: 'USER types SEARCH_HISTORY',
              value: appState.searchHistoryEntries.length.toString(),
            ),
            _RelationshipRow(
              icon: Icons.rate_review_outlined,
              label: 'USER writes REVIEW',
              value: appState.totalReviewsCount.toString(),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelationshipRow extends StatelessWidget {
  const _RelationshipRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
