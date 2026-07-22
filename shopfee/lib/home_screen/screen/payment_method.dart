import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/screen/payment_state.dart';

class PaymentMethod extends StatefulWidget {
  const PaymentMethod({super.key});

  @override
  State<PaymentMethod> createState() => _PaymentMethodState();
}

class _PaymentMethodState extends State<PaymentMethod> {
  final PaymentState _paymentState = PaymentState();

  bool _bankExpanded = false;

  final List<String> _banks = [
    'BCA',
    'BNI',
    'BRI',
    'Mandiri',
    'CIMB Niaga',
    'Permata Bank',
  ];

  @override
  Widget build(BuildContext context) {
    final selected = _paymentState.selectedMethod;
    final selectedBank = _paymentState.selectedBank;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment Method',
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
      body: Padding(
        padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
        child: Column(
          children: [
            _buildRow(
              imageAsset: 'assets/Frame 2118.png',
              title: 'GoPay',
              subtitle: 'Saldo:  Rp85.000',
              trailing: _radioCircle(selected == 'gopay'),
              onTrailingTap: () {
                setState(() {
                  _paymentState.selectMethod('gopay');
                  _bankExpanded = false;
                });
              },
            ),
            const SizedBox(height: 10),
            const Divider(thickness: 1, color: Color(0xffE0E0E0)),

            _buildRow(
              imageAsset: 'assets/Frame 2118.png',
              title: 'Credit or debit card',
              subtitle: 'Visa, Mastercard, AMEX,\nand JCB',
              trailing: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _paymentState.selectMethod('card');
                    _bankExpanded = false;
                  });
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: selected == 'card'
                      ? const Color(0xff3E2723)
                      : const Color(0xff5D4037),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(80, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(selected == 'card' ? 'Selected' : 'Add'),
              ),
              onTrailingTap: null,
            ),
            const SizedBox(height: 10),
            const Divider(thickness: 1, color: Color(0xffE0E0E0)),

            _buildRow(
              imageAsset: 'assets/Frame 2118.png',
              title: 'Transfer Bank debit card',
              subtitle: '(Automatic Check)',
              trailing: IconButton(
                onPressed: () {
                  setState(() {
                    _bankExpanded = !_bankExpanded;
                  });
                },
                icon: AnimatedRotation(
                  turns: _bankExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.expand_more,
                      color: Color(0xff5D4037)),
                ),
              ),
              onTrailingTap: null,
            ),

            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: _bankExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                margin: const EdgeInsets.only(top: 4, bottom: 8),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F5F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF0EAE4)),
                ),
                child: Column(
                  children: _banks.map((bank) {
                    final isSelected =
                        selected == 'bank' && selectedBank == bank;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _paymentState.selectMethod('bank', bank: bank);
                          _bankExpanded = false;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              bank,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFF5D4037)
                                    : Colors.black87,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            _radioCircle(isSelected),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow({
    required String imageAsset,
    required String title,
    required String subtitle,
    required Widget trailing,
    required VoidCallback? onTrailingTap,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(imageAsset, width: 48, height: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Color(0xff777777),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        onTrailingTap != null
            ? GestureDetector(onTap: onTrailingTap, child: trailing)
            : trailing,
      ],
    );
  }

  Widget _radioCircle(bool isSelected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey,
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue,
          ),
        ),
      )
          : null,
    );
  }
}