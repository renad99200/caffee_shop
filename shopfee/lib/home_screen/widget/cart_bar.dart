import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/cart_state.dart';

import '../screen/check_out.dart';

class CartBarWidget extends StatefulWidget {
  const CartBarWidget({super.key});

  @override
  State<CartBarWidget> createState() => _CartBarWidgetState();
}

class _CartBarWidgetState extends State<CartBarWidget> {
  late final CartState _cart;

  @override
  void initState() {
    super.initState();
    _cart = CartState();
    _cart.addListener(_rebuild);
  }

  @override
  void dispose() {
    _cart.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  String _formatPrice(int price) {
    final s = price.toString();
    final result = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) result.write('.');
      result.write(s[i]);
    }
    return 'Rp${result.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final last = _cart.lastAdded;
    if (last == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CheckOut(),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF5D4037),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5D4037).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Badge
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${_cart.totalItems}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontFamily: 'pop',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
      
            // Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_cart.totalItems} item${_cart.totalItems > 1 ? 's' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontFamily: 'pop',
                    ),
                  ),
                  Text(
                    last.item.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontFamily: 'pop',
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
      
            // Price
            Text(
              _formatPrice(_cart.totalPrice),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'pop',
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
      
            // Icon
            const Icon(Icons.shopping_bag_outlined,
                color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}