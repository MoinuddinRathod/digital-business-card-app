import 'package:flutter/material.dart';

class ContactFiltersBottomSheet extends StatefulWidget {
  const ContactFiltersBottomSheet({super.key});

  @override
  State<ContactFiltersBottomSheet> createState() =>
      _ContactFiltersBottomSheetState();
}

class _ContactFiltersBottomSheetState extends State<ContactFiltersBottomSheet> {
  String? _selectedSort;
  final Set<String> _selectedGroups = {};
  final Set<String> _selectedCards = {};

  final List<Map<String, dynamic>> _sortOptions = [
    {'value': 'date_added', 'label': 'Date Added'},
    {'value': 'last_name', 'label': 'Last Name'},
    {'value': 'first_name', 'label': 'First Name'},
  ];

  final List<String> _groupOptions = ['Live Contacts', 'Scanned', 'Recents'];
  final List<String> _cardOptions = ['Work', 'Personal'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const Text(
            'Filters',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 28),

          // ── SORTING ──
          _buildSectionTitle('Sorting'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _sortOptions.map((option) {
              final isSelected = _selectedSort == option['value'];
              return FilterChip(
                label: Text(option['label']),
                selected: isSelected,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() {
                    _selectedSort = isSelected
                        ? null
                        : option['value'] as String;
                  });
                },
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),

          // ── GROUPS ──
          _buildSectionTitle('Groups'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _groupOptions.map((group) {
              final isSelected = _selectedGroups.contains(group);
              return FilterChip(
                label: Text(group),
                selected: isSelected,
                avatar: isSelected
                    ? const Icon(Icons.check_circle, size: 18)
                    : null,
                onSelected: (_) {
                  setState(() {
                    if (isSelected) {
                      _selectedGroups.remove(group);
                    } else {
                      _selectedGroups.add(group);
                    }
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 32),

          // ── CARDS ──
          _buildSectionTitle('Cards'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _cardOptions.map((card) {
              final isSelected = _selectedCards.contains(card);
              return FilterChip(
                label: Text(card),
                selected: isSelected,
                avatar: isSelected
                    ? const Icon(Icons.check_circle, size: 18)
                    : null,
                onSelected: (_) {
                  setState(() {
                    if (isSelected) {
                      _selectedCards.remove(card);
                    } else {
                      _selectedCards.add(card);
                    }
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        letterSpacing: 0.2,
      ),
    );
  }
}
