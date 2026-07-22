import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/home_data.dart';
import 'package:shopfee/home_screen/models/cart_state.dart';

class ItemDetailScreen extends StatefulWidget {
  final MenuItem item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  int _quantity = 1;
  String _variant = 'Ice';
  String _size = 'Regular';
  String _sugar = 'Normal';
  String _ice = 'Normal';
  final TextEditingController _notesController = TextEditingController();
  String _getItemType() {
    if (coffeeItems.contains(widget.item)) return 'coffee';
    if (pastryItems.contains(widget.item)) return 'pastry';
    return 'nonCoffee';
  }

  final Map<String, int> _toppings = {
    'Extra Espresso': 5000,
    'Cincau': 6000,
    'Coffe Jelly': 3000,
    'Chocolate Ice Cream': 7000,
  };
  String _coffeeType = 'Arabica';

  final List<String> _coffeeTypes = ['Arabica', 'Robusta', 'Espresso'];
  final Set<String> _selectedToppings = {};

  int get _basePrice =>
      int.tryParse(widget.item.price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  int get _toppingTotal =>
      _selectedToppings.fold(0, (sum, t) => sum + (_toppings[t] ?? 0));

  int get _sizeExtra => _size == 'Large' ? 3000 : 0;

  int get _total => (_basePrice + _sizeExtra + _toppingTotal) * _quantity;

  String _formatPrice(int price) {
    final s = price.toString();
    final result = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) result.write('.');
      result.write(s[i]);
    }
    return 'Rp${result.toString()}';
  }

  static const _pop = 'pop';

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFEFE),
      body: Column(
        children: [
          // ── AppBar ───────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: Color(0xFF3C3C3C),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Customize Order',
                    style: TextStyle(
                      fontSize: 17,
                      fontFamily: _pop,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF3C3C3C),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Scrollable body ──────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item image
                  Container(
                    width: double.infinity,
                    height: 200,
                    color: const Color(0xFFEFEBE9),
                    child: Image.asset(
                      widget.item.image,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.coffee,
                        size: 80,
                        color: Color(0xFF8B5E3C),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category
                        const Text(
                          'Coffee',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: _pop,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Name + Price + Quantity
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.item.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontFamily: _pop,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF3C3C3C),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.item.description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontFamily: _pop,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatPrice(_basePrice),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontFamily: _pop,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF3C3C3C),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _qtyBtn(Icons.remove, () {
                                      if (_quantity > 1) {
                                        setState(() => _quantity--);
                                      }
                                    }),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        '$_quantity',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontFamily: _pop,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF3C3C3C),
                                        ),
                                      ),
                                    ),
                                    _qtyBtn(
                                      Icons.add,
                                      () => setState(() => _quantity++),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Rating row
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: Color(0xFFF5A623),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.item.rating.toStringAsFixed(1)} (23)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: _pop,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3C3C3C),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFFCACACA),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Ratings and reviews',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: _pop,
                                color: Color(0xFF777777),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: Color(0xFFCACACA),
                            ),
                          ],
                        ),
                        if (_getItemType() != 'pastry')
                          const SizedBox(height: 16),
                        if (_getItemType() != 'pastry')
                          const Divider(color: Color(0xFFF0EAE4), height: 1),
                        const SizedBox(height: 16),

                        // Customize
                        if (_getItemType() != 'pastry')
                          const Text(
                            'Customize',
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: _pop,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3C3C3C),
                            ),
                          ),
                        const SizedBox(height: 14),
                        if (_getItemType() != 'pastry')
                          const SizedBox(height: 16),
                        if (_getItemType() != 'pastry')
                          const Divider(color: Color(0xFFF0EAE4), height: 1),
                        const SizedBox(height: 16),

                        // Customize
                        if (_getItemType() != 'pastry')
                          const Text(
                            'Customize',
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: _pop,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3C3C3C),
                            ),
                          ),
                        const SizedBox(height: 14),
                        if (_getItemType() == 'coffee')
                          _buildOptionRow(
                            'Coffee',
                            _coffeeTypes,
                            _coffeeType,
                            (v) => setState(() => _coffeeType = v),
                          ),
                        const SizedBox(height: 12),
                        if (_getItemType() != 'pastry')
                          _buildOptionRow(
                            'Variant',
                            ['Ice', 'Hot'],
                            _variant,
                            (v) => setState(() => _variant = v),
                          ),

                        const SizedBox(height: 12),
                        if (_getItemType() != 'pastry')
                          _buildOptionRow(
                            'Size',
                            ['Regular', 'Medium', 'Large'],
                            _size,
                            (v) => setState(() => _size = v),
                          ),
                        const SizedBox(height: 12),
                        if (_getItemType() != 'pastry')
                          _buildOptionRow(
                            'Sugar',
                            ['Normal', 'Less'],
                            _sugar,
                            (v) => setState(() => _sugar = v),
                          ),
                        const SizedBox(height: 12),
                        if (_getItemType() != 'pastry')
                          _buildOptionRow(
                            'Ice',
                            ['Normal', 'Less'],
                            _ice,
                            (v) => setState(() => _ice = v),
                          ),
                        if (_getItemType() != 'pastry')
                          const SizedBox(height: 16),
                        const Divider(color: Color(0xFFF0EAE4), height: 1),

                        const SizedBox(height: 16),

                        // Topping
                        if (_getItemType() != 'pastry')
                          const Text(
                            'Topping',
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: _pop,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3C3C3C),
                            ),
                          ),
                        if (_getItemType() != 'pastry')
                          if (_getItemType() != 'pastry')
                            const SizedBox(height: 8),
                        if (_getItemType() != 'pastry')
                          ..._toppings.entries.map(
                            (e) => _buildToppingRow(e.key, e.value),
                          ),
                        if (_getItemType() != 'pastry')
                          const SizedBox(height: 16),
                        if (_getItemType() != 'pastry')
                          const Divider(color: Color(0xFFF0EAE4), height: 1),
                        if (_getItemType() != 'pastry')
                          const SizedBox(height: 16),

                        // Notes
                        const Text(
                          'Notes',
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: _pop,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF3C3C3C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE0D8D2)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'Optional',
                              hintStyle: TextStyle(
                                fontFamily: _pop,
                                color: Color(0xFFCACACA),
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(12),
                            ),
                            style: const TextStyle(
                              fontFamily: _pop,
                              fontSize: 13,
                              color: Color(0xFF3C3C3C),
                            ),
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Total + Add Order ────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFFEFEFE),
              border: Border(top: BorderSide(color: Color(0xFFF0EAE4))),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: _pop,
                        color: Color(0xFF999999),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatPrice(_total),
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: _pop,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3C3C3C),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      CartState().addItem(
                        widget.item,
                        _quantity,
                        _total,
                        _variant,
                        _size,
                        _sugar,
                        _ice,
                      );
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5D4037),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'Add Order',
                          style: TextStyle(
                            fontFamily: _pop,
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

  Widget _buildOptionRow(
    String label,
    List<String> options,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontFamily: _pop,
              color: Color(0xFF777777),
            ),
          ),
        ),
        const Spacer(),
        Wrap(
          spacing: 8,
          children: options.map((o) {
            final isActive = o == selected;
            return GestureDetector(
              onTap: () => onSelect(o),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF5D4037) : Colors.white,
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFF5D4037)
                        : const Color(0xFFDDD5CC),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  o,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: _pop,
                    fontWeight: FontWeight.w500,
                    color: isActive ? Colors.white : const Color(0xFF555555),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildToppingRow(String name, int price) {
    final selected = _selectedToppings.contains(name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 13,
              fontFamily: _pop,
              color: Color(0xFF3C3C3C),
            ),
          ),
          const Spacer(),
          Text(
            '+ Rp. ${(price / 1000).toStringAsFixed(0)}.000',
            style: const TextStyle(
              fontSize: 13,
              fontFamily: _pop,
              color: Color(0xFF777777),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              setState(() {
                if (selected) {
                  _selectedToppings.remove(name);
                } else {
                  _selectedToppings.add(name);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF5D4037) : Colors.white,
                border: Border.all(
                  color: selected
                      ? const Color(0xFF5D4037)
                      : const Color(0xFFCACACA),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFF5D4037),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
