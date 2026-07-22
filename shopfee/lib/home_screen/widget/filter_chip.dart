import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/home_data.dart';

class FilterChipsWidget extends StatefulWidget {
  final List<MenuItem> items;
  final ValueChanged<List<MenuItem>> onFiltered;

  const FilterChipsWidget({
    super.key,
    required this.items,
    required this.onFiltered,
  });

  @override
  State<FilterChipsWidget> createState() => _FilterChipsWidgetState();
}

class _FilterChipsWidgetState extends State<FilterChipsWidget> {
  bool _highRating = false;
  bool _priceLow = false;

  void _apply() {
    List<MenuItem> result = List.from(widget.items);

    if (_highRating) {
      result = result.where((item) => item.rating >= 4.5).toList();
    }

    if (_priceLow) {
      result.sort((a, b) {
        final pa = double.tryParse(
                a.price.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
        final pb = double.tryParse(
                b.price.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
        return pa.compareTo(pb);
      });
    }

    widget.onFiltered(result);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // ── Filter (opens bottom sheet) ──
          GestureDetector(
            onTap: () => _openFilterSheet(context),
            child: _Chip(
              label: 'Filter',
              icon: Icons.tune,
              filled: _highRating || _priceLow,
            ),
          ),
          const SizedBox(width: 8),

          // ── Rating 4.5+ ──
          GestureDetector(
            onTap: () {
              setState(() => _highRating = !_highRating);
              _apply();
            },
            child: _Chip(
              label: 'Rating 4.5+',
              icon: Icons.star_outline,
              filled: _highRating,
            ),
          ),
          const SizedBox(width: 8),

          // ── Price ──
          GestureDetector(
            onTap: () {
              setState(() => _priceLow = !_priceLow);
              _apply();
            },
            child: _Chip(
              label: _priceLow ? 'Price ↑' : 'Price',
              icon: Icons.attach_money,
              filled: _priceLow,
            ),
          ),
          const SizedBox(width: 8),

          // ── Promo (placeholder) ──
          _Chip(label: 'Promo', icon: Icons.local_offer_outlined),
        ],
      ),
    );
  }

  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheet(
        highRating: _highRating,
        priceLow: _priceLow,
        onApply: (rating, price) {
          setState(() {
            _highRating = rating;
            _priceLow = price;
          });
          _apply();
          Navigator.pop(context);
        },
        onReset: () {
          setState(() {
            _highRating = false;
            _priceLow = false;
          });
          _apply();
          Navigator.pop(context);
        },
      ),
    );
  }
}

// ─── Reusable chip ────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;

  const _Chip({
    required this.label,
    required this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF5C3317) : Colors.white,
        border: Border.all(
          color: filled ? const Color(0xFF5C3317) : const Color(0xFFDDD5CC),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 14,
              color: filled ? Colors.white : const Color(0xFF777777)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: filled ? Colors.white : const Color(0xFF555555),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter bottom sheet ──────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  final bool highRating;
  final bool priceLow;
  final void Function(bool rating, bool price) onApply;
  final VoidCallback onReset;

  const _FilterSheet({
    required this.highRating,
    required this.priceLow,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late bool _highRating;
  late bool _priceLow;

  @override
  void initState() {
    super.initState();
    _highRating = widget.highRating;
    _priceLow = widget.priceLow;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: Color(0xFFFEFEFE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFDDD5CC),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const Text(
            'Filter',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3C3C3C),
            ),
          ),
          const SizedBox(height: 20),

          // Rating toggle
          _buildToggleRow(
            title: 'Rating 4.5+',
            subtitle: 'Show only highly-rated items',
            icon: Icons.star_outline,
            value: _highRating,
            onChanged: (v) => setState(() => _highRating = v),
          ),
          const Divider(color: Color(0xFFF0EAE4), height: 24),

          // Price sort toggle
          _buildToggleRow(
            title: 'Price: Low to High',
            subtitle: 'Sort items by price ascending',
            icon: Icons.attach_money,
            value: _priceLow,
            onChanged: (v) => setState(() => _priceLow = v),
          ),
          const SizedBox(height: 28),

          // Buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: widget.onReset,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFDDD5CC)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF777777),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => widget.onApply(_highRating, _priceLow),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5C3317),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: value
                ? const Color(0xFF5C3317).withOpacity(0.1)
                : const Color(0xFFF5ECD8),
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              size: 18,
              color: value
                  ? const Color(0xFF5C3317)
                  : const Color(0xFFAAAAAA)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3C3C3C))),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFFAAAAAA))),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF5C3317),
        ),
      ],
    );
  }
}