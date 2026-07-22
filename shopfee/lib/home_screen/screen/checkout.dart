import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/cart_state.dart';
import 'package:shopfee/home_screen/screen/payment_state.dart';
import 'package:shopfee/home_screen/screen/rating_and_review.dart';

class Checkout1 extends StatefulWidget {
  const Checkout1({super.key});

  @override
  State<Checkout1> createState() => _Checkout1State();
}

class _Checkout1State extends State<Checkout1> {
  final CartState _cart = CartState();
  final PaymentState _paymentState = PaymentState();
  final VoucherState _voucherState = VoucherState();
  late final int _transactionId;

  @override
  void initState() {
    super.initState();
    _transactionId = ReceiptCounter().next;
  }

  String _formatNum(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp${buf.toString()}';
  }

  String get _transactionIdStr =>
      'D${_transactionId.toString().padLeft(9, '0')}ABC';

  String get _todayDate {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${now.day} ${months[now.month - 1]}'${now.year.toString().substring(2)}";
  }

  String get _nowTime {
    final now = DateTime.now();
    int h = now.hour;
    final m = now.minute.toString().padLeft(2, '0');
    final ampm = h >= 12 ? 'PM' : 'AM';
    if (h > 12) h -= 12;
    if (h == 0) h = 12;
    return '${h.toString().padLeft(2, '0')}:$m $ampm';
  }

  int get _subTotal => _cart.totalPrice;
  int get _discount => _voucherState.calculateDiscount(_subTotal);
  int get _grandTotal => (_subTotal - _discount).clamp(0, _subTotal);

  String get _paymentMethodLabel {
    final method = _paymentState.selectedMethod;
    if (method == 'gopay') return 'Gopay';
    if (method == 'card') return 'Credit / Debit Card';
    if (method == 'bank') {
      final bank = _paymentState.selectedBank;
      return bank.isEmpty ? 'Transfer Bank' : 'Transfer Bank - $bank';
    }
    return 'Gopay';
  }

  String get _pickupTime => _paymentState.pickupTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Receipt Order',
          style: TextStyle(
            color: Color(0xff3C3C3C),
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        elevation: 4,
        shadowColor: Colors.black26,
        backgroundColor: const Color(0xffFEFEFE),
      ),
      body: SizedBox.expand(
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Container(
                margin: const EdgeInsets.only(top: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                            color: Color(0xffE0E0E0), width: 1),
                      ),
                      child: Padding(
                        padding:
                        const EdgeInsets.fromLTRB(30, 50, 30, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Thank you!',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 10),
                            const Text('Your transaction was successful',
                                textAlign: TextAlign.center),
                            const SizedBox(height: 25),
                            _infoRow('ID Transaction', _transactionIdStr),
                            const SizedBox(height: 10),
                            _infoRow('Date', _todayDate),
                            const SizedBox(height: 10),
                            _infoRow('Time', _nowTime),
                          ],
                        ),
                      ),
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                            color: Color(0xffE0E0E0), width: 1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Item',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(height: 10),
                            ..._cart.items.map((cartItem) {
                              return Padding(
                                padding:
                                const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${cartItem.item.name}  x${cartItem.quantity}',
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight:
                                                FontWeight.w500),
                                          ),
                                        ),
                                        Text(
                                          _formatNum(cartItem.totalPrice),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Color(0xff6B6B6B)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${cartItem.variant}, ${cartItem.size}, ${cartItem.sugar} Sugar, ${cartItem.ice} Ice',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xff6B6B6B)),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 10),
                            const Text('Payment Summary',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(height: 10),
                            _infoRow('Price', _formatNum(_subTotal)),

                            if (_discount > 0) ...[
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Voucher: ${_voucherState.selectedVoucher}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.green),
                                    ),
                                  ),
                                  Text(
                                    '- ${_formatNum(_discount)}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.green),
                                  ),
                                ],
                              ),
                            ],

                            const SizedBox(height: 6),
                            _infoRow(
                                'Payment Method', _paymentMethodLabel),
                            const SizedBox(height: 10),
                            _infoRow('Schedule Pick Up', _pickupTime),
                            const Divider(height: 20),
                            _infoRow('Total', _formatNum(_grandTotal),
                                bold: true),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 0,
              child: SizedBox(
                width: 80,
                height: 80,
                child: ClipOval(
                  child: Image.asset('assets/Group 94.png',
                      fit: BoxFit.cover),
                ),
              ),
            ),

            Positioned(
              bottom: 20,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const RatingAndReview()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff5D4037),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 14,
                fontWeight:
                bold ? FontWeight.w700 : FontWeight.w500)),
        Text(value,
            style: TextStyle(
                fontSize: 14,
                fontWeight:
                bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? Colors.black : const Color(0xff6B6B6B))),
      ],
    );
  }
}