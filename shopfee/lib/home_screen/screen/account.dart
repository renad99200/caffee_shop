import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopfee/home_screen/screen/payment_state.dart';
import 'package:shopfee/home_screen/screen/coffe_assistant.dart';

class Account extends StatefulWidget {
  const Account({super.key});

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  File? imageFile;
  String? imageUrl;
  String? userName;
  String? userPhone;

  final _supabase = Supabase.instance.client;
  final _paymentState = PaymentState();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final phone = firebaseUser?.phoneNumber ?? '';
    try {
      final uid = firebaseUser?.uid ?? '';
      final response = await _supabase
          .from('avatars')
          .select('name, avatar_url')
          .eq('id', uid)
          .maybeSingle();
      if (mounted) {
        setState(() {
          userPhone = phone;
          userName = response?['name'];
          imageUrl = response?['avatar_url'];
        });
      }
    } catch (e) {
      if (mounted) setState(() => userPhone = phone);
    }
  }

  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    setState(() => imageFile = file);

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final path = "avatars/$uid.png";

    try {
      await _supabase.storage
          .from('avatars')
          .upload(path, file, fileOptions: const FileOptions(upsert: true));

      final publicUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      final urlWithCache =
          '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.from('avatars').upsert({
        'id': uid,
        'avatar_url': urlWithCache,
      });

      if (mounted) setState(() => imageUrl = urlWithCache);
    } catch (e) {
      debugPrint('UPLOAD ERROR: $e');
    }
  }

  String get _paymentLabel {
    final method = _paymentState.selectedMethod;
    final bank = _paymentState.selectedBank;
    switch (method) {
      case 'card':
        return 'Credit / Debit Card';
      case 'bank':
        return bank.isEmpty ? 'Transfer Bank' : 'Transfer Bank - $bank';
      default:
        return 'Gopay';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Account',
          style: TextStyle(
              color: Color(0xff3C3C3C),
              fontWeight: FontWeight.w500,
              fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Profile ──
              Row(
                children: [
                  GestureDetector(
                    onTap: pickAndUploadImage,
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: const Color(0xFFD7CCC8),
                      backgroundImage: imageFile != null
                          ? FileImage(imageFile!) as ImageProvider
                          : (imageUrl != null
                          ? NetworkImage(imageUrl!)
                          : const AssetImage('assets/default.png')
                      as ImageProvider),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName ?? '...',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      if (userPhone != null && userPhone!.isNotEmpty)
                        Text(userPhone!,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF777777))),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Points Card ──
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 90,
                      color: const Color(0xFF5D4037),
                      padding: const EdgeInsets.only(left: 16, top: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Available points',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w300)),
                          const SizedBox(height: 4),
                          Text(userName ?? '',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Image.asset(
                        'assets/image-removebg- 1.png',
                        width: 115,
                        height: 90,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Sections ──
              buildItem('👤', 'Personal Info', userName ?? '...'),
              buildItem('📍', 'Saved Addresses', '2 addresses saved'),
              buildItem('💳', 'Payment Methods', _paymentLabel),
              buildItem('🔔', 'Notifications', 'Offers & order updates'),

              // ── Help & Support بأيقونة قهوة ──
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CoffeAssistant()),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5D4037).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.coffee,
                            color: Color(0xFF5D4037),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Help & Support',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Chat with our coffee assistant',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xffC4C4C4)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildItem(String icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xffC4C4C4))),
          const SizedBox(height: 10),
          const Divider(),
        ],
      ),
    );
  }
}