import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/screen/payment_method.dart';
import 'package:shopfee/home_screen/screen/payment_state.dart';
import 'package:shopfee/home_screen/screen/voucher.dart';
import '../models/cart_state.dart';
import 'home.dart';
import 'loading_checkout.dart';

class CheckOut extends StatefulWidget {
  const CheckOut({super.key});

  @override
  State<CheckOut> createState() => _CheckOutState();
}

class _CheckOutState extends State<CheckOut> {
  final cart = CartState();
  final PaymentState _paymentState = PaymentState();
  final VoucherState _voucherState = VoucherState();
  final Map<int, int> quantities = {};

  String selectedTimeOption = 'asap';
  int selectedHour = 8;
  int selectedMinute = 45;
  bool isAM = true;
  String confirmedTime = '08.45 A.M';

  @override
  void initState() {
    super.initState();
    _paymentState.addListener(_rebuild);
    _voucherState.addListener(_rebuild);
    _paymentState.setPickupTime('ASAP');
  }

  @override
  void dispose() {
    _paymentState.removeListener(_rebuild);
    _voucherState.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  String formatPrice(int price) {
    final s = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return 'Rp. ${buffer.toString()}';
  }

  String formatPriceShort(int price) {
    final s = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return 'Rp${buffer.toString()}';
  }

  TextStyle get brownStyle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Color(0xFF5D4037),
  );

  TextStyle get smallBrownStyle => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Color(0xFF5D4037),
  );

  String _buildTimeLabel(int hour, int minute, bool am) {
    final h = hour == 0 ? 12 : hour;
    final m = minute.toString().padLeft(2, '0');
    final period = am ? 'A.M' : 'P.M';
    return '${h.toString().padLeft(2, '0')}.$m $period';
  }

  void _showTimePicker() {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder: (ctx) => _TimePickerDialog(
        initialHour: selectedHour,
        initialMinute: selectedMinute,
        initialAM: isAM,
        onConfirm: (hour, minute, am) {
          setState(() {
            selectedHour = hour;
            selectedMinute = minute;
            isAM = am;
            confirmedTime = _buildTimeLabel(hour, minute, am);
            _paymentState.setPickupTime(confirmedTime);
          });
        },
      ),
    );
  }

  int get _subTotal {
    int total = 0;
    for (int i = 0; i < cart.items.length; i++) {
      final item = cart.items[i];
      quantities[i] ??= item.quantity;
      final unitPrice = item.totalPrice ~/ item.quantity;
      total += unitPrice * quantities[i]!;
    }
    return total;
  }

  int get _discount => _voucherState.calculateDiscount(_subTotal);

  int get _grandTotal => (_subTotal - _discount).clamp(0, _subTotal);

  String get _paymentLabel {
    final method = _paymentState.selectedMethod;
    if (method == 'gopay') return 'Gopay (${formatPriceShort(_grandTotal)})';
    if (method == 'card')
      return 'Credit / Debit Card (${formatPriceShort(_grandTotal)})';
    if (method == 'bank') {
      final bank = _paymentState.selectedBank;
      return 'Transfer Bank${bank.isNotEmpty ? ' - $bank' : ''} (${formatPriceShort(_grandTotal)})';
    }
    return 'Gopay (${formatPriceShort(_grandTotal)})';
  }

  @override
  Widget build(BuildContext context) {
    final subTotal = _subTotal;
    final discount = _discount;
    final grandTotal = _grandTotal;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Checkout',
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
      body: ListView(
        children: [
          ...List.generate(cart.items.length, (index) {
            final item = cart.items[index];
            quantities[index] ??= item.quantity;
            final unitPrice = item.totalPrice ~/ item.quantity;
            final newTotal = unitPrice * quantities[index]!;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0EAE4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          item.item.image,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const Home()),
                        ),
                        child: Row(
                          children: const [
                            Text('<',
                                style: TextStyle(
                                    color: Color(0xFF5D4037),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            SizedBox(width: 4),
                            Text('Add Order',
                                style: TextStyle(
                                    color: Color(0xFF5D4037),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.item.name,
                            style: brownStyle,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(
                          '${item.variant} • ${item.size} • ${item.sugar} Sugar • ${item.ice} Ice',
                          style: smallBrownStyle,
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const Home()),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 16, color: Color(0xFF5D4037)),
                              SizedBox(width: 4),
                              Text('Edit',
                                  style: TextStyle(
                                      color: Color(0xFF5D4037),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatPrice(newTotal), style: brownStyle),
                      const SizedBox(height: 4),
                      Text('x${quantities[index]}', style: smallBrownStyle),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                cart.removeItemAt(index);
                                quantities.remove(index);
                              });
                            },
                            child: const Icon(Icons.delete_outline,
                                color: Color(0xFF5D4037), size: 18),
                          ),
                          const SizedBox(width: 8),
                          _boxButton(
                            icon: Icons.remove,
                            color: Colors.grey,
                            onTap: () {
                              if (quantities[index]! > 1) {
                                setState(() => quantities[index] =
                                    quantities[index]! - 1);
                              }
                            },
                          ),
                          Container(
                            width: 35,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFEBE9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('${quantities[index]}',
                                style: brownStyle),
                          ),
                          _boxButton(
                            icon: Icons.add,
                            color: const Color(0xFF5D4037),
                            onTap: () {
                              setState(() => quantities[index] =
                                  quantities[index]! + 1);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF0EAE4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('When do you want your order?',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5D4037),
                        fontFamily: 'Poppins')),
                const SizedBox(height: 4),
                const Text('*We are open from 08.00 - 20.00 WIB',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF5D4037),
                        fontFamily: 'Poppins')),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('As Soon as Possible',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins')),
                    GestureDetector(
                      onTap: () => setState(() {
                        selectedTimeOption = 'asap';
                        // ← احفظ ASAP في الـ state
                        _paymentState.setPickupTime('ASAP');
                      }),
                      child: _radioCircle(selectedTimeOption == 'asap'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Now - 10 Minute',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF5D4037),
                        fontFamily: 'Poppins')),
                const SizedBox(height: 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Later',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins')),
                    GestureDetector(
                      onTap: () {
                        setState(() => selectedTimeOption = 'later');
                        _showTimePicker();
                      },
                      child: _radioCircle(selectedTimeOption == 'later'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Schedule Pick Up ($confirmedTime)',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF5D4037),
                      fontFamily: 'Poppins'),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PaymentMethod()),
              );
              setState(() {});
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0EAE4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Payment Method',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: Color(0xFF5D4037),
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        _paymentLabel,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                  const Text('>',
                      style: TextStyle(
                          color: Color(0xFF5D4037),
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),


          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Voucher()),
              );
              setState(() {});
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0EAE4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Voucher',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Color(0xFF5D4037),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _voucherState.selectedVoucher.isEmpty
                            ? 'No voucher added'
                            : _voucherState.selectedVoucher,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins'),
                      ),
                      if (discount > 0)
                        Text(
                          '- ${formatPriceShort(discount)}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.green,
                              fontFamily: 'Poppins'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF0EAE4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Payment Summary',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: Color(0xFF5D4037),
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Price',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins')),
                    Text(formatPriceShort(subTotal),
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF5D4037),
                            fontFamily: 'Poppins')),
                  ],
                ),
                if (discount > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _voucherState.selectedVoucher,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.green,
                            fontFamily: 'Poppins'),
                      ),
                      Text(
                        '- ${formatPriceShort(discount)}',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.green,
                            fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF5D4037),
                                fontFamily: 'Poppins')),
                        Text(
                          formatPriceShort(grandTotal),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontFamily: 'Poppins'),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoadingCheckout(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff5D4037),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(132, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _radioCircle(bool selected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? const Color(0xFF1565C0)
              : const Color(0xFF5D4037),
          width: 2,
        ),
      ),
      child: selected
          ? Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF1565C0),
          ),
        ),
      )
          : null,
    );
  }

  Widget _boxButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD7CCC8)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ── Time Picker Dialog ────────────────────────────────────────
class _TimePickerDialog extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final bool initialAM;
  final void Function(int hour, int minute, bool am) onConfirm;

  const _TimePickerDialog({
    required this.initialHour,
    required this.initialMinute,
    required this.initialAM,
    required this.onConfirm,
  });

  @override
  State<_TimePickerDialog> createState() => _TimePickerDialogState();
}

class _TimePickerDialogState extends State<_TimePickerDialog> {
  late int tempHour;
  late int tempMinute;
  late bool tempAM;

  late final FixedExtentScrollController hourCtrl;
  late final FixedExtentScrollController minCtrl;

  static const int _bigCount = 100000;

  @override
  void initState() {
    super.initState();
    tempHour = widget.initialHour;
    tempMinute = widget.initialMinute;
    tempAM = widget.initialAM;

    final hourMid = (_bigCount ~/ 2);
    final minMid = (_bigCount ~/ 2);
    final hourStart = hourMid - (hourMid % 12) + tempHour;
    final minStart = minMid - (minMid % 60) + tempMinute;

    hourCtrl = FixedExtentScrollController(initialItem: hourStart);
    minCtrl = FixedExtentScrollController(initialItem: minStart);
  }

  @override
  void dispose() {
    hourCtrl.dispose();
    minCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 160,
                    height: 106,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EFEB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 106,
                          child: ListWheelScrollView.useDelegate(
                            controller: hourCtrl,
                            itemExtent: 40,
                            perspective: 0.003,
                            diameterRatio: 1.5,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (val) {
                              setState(() => tempHour = val % 12);
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: _bigCount,
                              builder: (ctx, i) {
                                final h = i % 12;
                                final isSelected = h == tempHour;
                                return Center(
                                  child: Text(
                                    h.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins',
                                      color: isSelected
                                          ? const Color(0xFF5D4037)
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const Text(':',
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF5D4037))),
                        SizedBox(
                          width: 60,
                          height: 106,
                          child: ListWheelScrollView.useDelegate(
                            controller: minCtrl,
                            itemExtent: 40,
                            perspective: 0.003,
                            diameterRatio: 1.5,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (val) {
                              setState(() => tempMinute = val % 60);
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: _bigCount,
                              builder: (ctx, i) {
                                final m = i % 60;
                                final isSelected = m == tempMinute;
                                return Center(
                                  child: Text(
                                    m.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins',
                                      color: isSelected
                                          ? const Color(0xFF5D4037)
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 64,
                    height: 106,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF5D4037), width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Column(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => tempAM = true),
                              child: Container(
                                color: Colors.white,
                                alignment: Alignment.center,
                                child: Text('AM',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: tempAM
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontFamily: 'Poppins',
                                        color: const Color(0xFF5D4037))),
                              ),
                            ),
                          ),
                          Container(
                              height: 1.5,
                              color: const Color(0xFF5D4037)),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => tempAM = false),
                              child: Container(
                                color: Colors.white,
                                alignment: Alignment.center,
                                child: Text('PM',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: !tempAM
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontFamily: 'Poppins',
                                        color: const Color(0xFF5D4037))),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 114,
                      height: 36,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32)),
                      alignment: Alignment.center,
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF5D4037),
                              fontFamily: 'Poppins')),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      widget.onConfirm(tempHour, tempMinute, tempAM);
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 114,
                      height: 36,
                      decoration: BoxDecoration(
                          color: const Color(0xFF3E2723),
                          borderRadius: BorderRadius.circular(32)),
                      alignment: Alignment.center,
                      child: const Text('Continue',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontFamily: 'Poppins')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}