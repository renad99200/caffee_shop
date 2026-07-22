import 'package:flutter/material.dart';

class PaymentState extends ChangeNotifier {
  static final PaymentState _instance = PaymentState._internal();
  factory PaymentState() => _instance;
  PaymentState._internal();

  String _selectedMethod = 'gopay';
  String _selectedBank = '';
  String _pickupTime = 'ASAP';

  String get selectedMethod => _selectedMethod;
  String get selectedBank => _selectedBank;
  String get pickupTime => _pickupTime;

  String get displayLabel {
    switch (_selectedMethod) {
      case 'gopay':
        return 'Gopay (Rp85.000)';
      case 'card':
        return 'Credit / Debit Card';
      case 'bank':
        return _selectedBank.isEmpty
            ? 'Transfer Bank'
            : 'Transfer Bank - $_selectedBank';
      default:
        return 'Gopay (Rp85.000)';
    }
  }

  void selectMethod(String method, {String bank = ''}) {
    _selectedMethod = method;
    _selectedBank = bank;
    notifyListeners();
  }

  void setPickupTime(String time) {
    _pickupTime = time;
    notifyListeners();
  }
}

class VoucherState extends ChangeNotifier {
  static final VoucherState _instance = VoucherState._internal();
  factory VoucherState() => _instance;
  VoucherState._internal();

  String _selectedVoucher = '';
  double _discountPercent = 0;
  int _discountFixed = 0;
  int _discountCap = 0;

  String get selectedVoucher => _selectedVoucher;
  double get discountPercent => _discountPercent;

  String get displayLabel {
    if (_selectedVoucher.isEmpty) return 'No voucher added';
    return _selectedVoucher;
  }

  int calculateDiscount(int total) {
    if (_selectedVoucher.isEmpty) return 0;
    if (_discountPercent > 0) {
      final disc = (total * _discountPercent).round();
      return _discountCap > 0 ? disc.clamp(0, _discountCap) : disc;
    }
    if (_discountFixed > 0) {
      return _discountFixed.clamp(0, total);
    }
    return 0;
  }

  void selectVoucher({
    required String label,
    required double percent,
    required int fixedDiscount,
    required int cap,
  }) {
    _selectedVoucher = label;
    _discountPercent = percent;
    _discountFixed = fixedDiscount;
    _discountCap = cap;
    notifyListeners();
  }

  void clearVoucher() {
    _selectedVoucher = '';
    _discountPercent = 0;
    _discountFixed = 0;
    _discountCap = 0;
    notifyListeners();
  }
}

class ReceiptCounter {
  static final ReceiptCounter _instance = ReceiptCounter._internal();
  factory ReceiptCounter() => _instance;
  ReceiptCounter._internal();

  int _counter = 1;
  int get next {
    final v = _counter;
    _counter++;
    return v;
  }
}