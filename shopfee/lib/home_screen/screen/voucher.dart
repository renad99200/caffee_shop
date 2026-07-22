import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/cart_state.dart';
import 'package:shopfee/home_screen/screen/payment_state.dart';

class _VoucherDef {
  final String id;
  final String title;
  final String subtitle;
  final String asset;
  final double percent;
  final int fixedDiscount;
  final int cap;
  final int minSpend;
  final bool Function(int total) isUnlocked;

  const _VoucherDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.percent,
    required this.fixedDiscount,
    required this.cap,
    required this.minSpend,
    required this.isUnlocked,
  });
}

class Voucher extends StatefulWidget {
  const Voucher({super.key});

  @override
  State<Voucher> createState() => _VoucherState();
}

class _VoucherState extends State<Voucher> {
  final VoucherState _voucherState = VoucherState();
  final CartState _cart = CartState();
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';
  String? _selectedId;

  late final List<_VoucherDef> _allVouchers;

  @override
  void initState() {
    super.initState();
    _selectedId = _voucherState.selectedVoucher.isEmpty
        ? null
        : _voucherState.selectedVoucher;

    _allVouchers = [
      _VoucherDef(
        id: 'disc10',
        title: 'Disc 10% up to Rp20.000',
        subtitle: 'No minimum purchase',
        asset: 'assets/Rectangle 4234.png',
        percent: 0.10,
        fixedDiscount: 0,
        cap: 20000,
        minSpend: 0,
        isUnlocked: (_) => true,
      ),
      _VoucherDef(
        id: 'disc15',
        title: 'Disc 15% up to Rp25.000',
        subtitle: 'Minimum spend Rp20.000',
        asset: 'assets/Rectangle 4234.png',
        percent: 0.15,
        fixedDiscount: 0,
        cap: 25000,
        minSpend: 20000,
        isUnlocked: (total) => total >= 20000,
      ),
      _VoucherDef(
        id: 'disc75k',
        title: 'Disc Rp75.000',
        subtitle: 'Minimum spend Rp280.000',
        asset: 'assets/dis.png',
        percent: 0,
        fixedDiscount: 75000,
        cap: 0,
        minSpend: 280000,
        isUnlocked: (total) => total >= 280000,
      ),
      _VoucherDef(
        id: 'disc20k',
        title: 'Disc Rp20.000',
        subtitle: 'Minimum spend Rp80.000',
        asset: 'assets/dis2.png',
        percent: 0,
        fixedDiscount: 20000,
        cap: 0,
        minSpend: 80000,
        isUnlocked: (total) => total >= 80000,
      ),
      _VoucherDef(
        id: 'disc30',
        title: 'Disc 30% up to Rp30.000',
        subtitle: 'Minimum spend Rp40.000',
        asset: 'assets/dis3.png',
        percent: 0.30,
        fixedDiscount: 0,
        cap: 30000,
        minSpend: 40000,
        isUnlocked: (total) => total >= 40000,
      ),
      _VoucherDef(
        id: 'disc35',
        title: 'Disc 35% up to Rp55.000',
        subtitle: 'Minimum spend Rp85.000',
        asset: 'assets/dis3.png',
        percent: 0.35,
        fixedDiscount: 0,
        cap: 55000,
        minSpend: 85000,
        isUnlocked: (total) => total >= 85000,
      ),
    ];
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_VoucherDef> get _filtered {
    if (_searchText.isEmpty) return _allVouchers;
    final q = _searchText.toLowerCase();
    return _allVouchers
        .where((v) => v.title.toLowerCase().contains(q) ||
        v.id.toLowerCase().contains(q))
        .toList();
  }

  int get _cartTotal => _cart.totalPrice;

  String _needMore(_VoucherDef v) {
    final diff = v.minSpend - _cartTotal;
    if (diff <= 0) return '';
    return 'Spend another Rp${_formatNum(diff)} to enjoy this voucher';
  }

  String _formatNum(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Voucher',
          style: TextStyle(
            color: Color(0xff3C3C3C),
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        elevation: 4,
        shadowColor: Colors.black26,
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xffEDEDED),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xffD6D6D6), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xff8A8A8A), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchText = v),
                      style: const TextStyle(
                          fontSize: 14, color: Colors.black87),
                      decoration: const InputDecoration(
                        hintText: 'Enter the voucher code here',
                        hintStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff8A8A8A)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchText.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _searchText = '');
                      },
                      child: const Icon(Icons.close,
                          color: Color(0xff8A8A8A), size: 18),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(
                    thickness: 1, color: Color(0xffE0E0E0)),
                itemBuilder: (context, index) {
                  final v = filtered[index];
                  final unlocked = v.isUnlocked(_cartTotal);
                  final needMore = _needMore(v);
                  final isSelected = _selectedId == v.id;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Opacity(
                          opacity: unlocked ? 1.0 : 0.4,
                          child: Image.asset(v.asset,
                              width: 47, height: 41),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: unlocked
                                      ? Colors.black
                                      : const Color(0xffE0E0E0),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                v.subtitle,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                              ),
                              if (needMore.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  needMore,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (unlocked)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedId =
                                isSelected ? null : v.id;
                              });
                            },
                            child: _radioCircle(isSelected),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(thickness: 1, color: Color(0xffE0E0E0)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedId == null
                      ? 'No promo selected'
                      : '1 promo dipilih',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_selectedId == null) {
                      _voucherState.clearVoucher();
                    } else {
                      final v = _allVouchers
                          .firstWhere((x) => x.id == _selectedId);
                      _voucherState.selectVoucher(
                        label: v.title,
                        percent: v.percent,
                        fixedDiscount: v.fixedDiscount,
                        cap: v.cap,
                      );
                    }
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff5D4037),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(132, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Gunakan'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _radioCircle(bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey,
          width: 1,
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