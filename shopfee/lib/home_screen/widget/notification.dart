import 'package:flutter/material.dart';

class NotificationItem {
  final String title;
  final String message;
  final String time;
  final bool isRead;
  final IconData icon;

  const NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    this.icon = Icons.local_offer_outlined,
  });
}

final List<NotificationItem> dummyNotifications = [
  const NotificationItem(
    title: 'Special Offer!',
    message: 'Get 10% off on all beverages today. No minimum purchase.',
    time: '2 min ago',
    isRead: false,
    icon: Icons.local_offer_outlined,
  ),
  const NotificationItem(
    title: 'Order Ready ☕',
    message: 'Your Caramel Latte is ready for pickup!',
    time: '15 min ago',
    isRead: false,
    icon: Icons.coffee_outlined,
  ),
  const NotificationItem(
    title: 'New Item Added',
    message: 'Try our new Nitro Cold Brew — smooth, bold, refreshing.',
    time: '1 hour ago',
    isRead: true,
    icon: Icons.new_releases_outlined,
  ),
  const NotificationItem(
    title: 'Weekend Promo',
    message: 'Buy 2 pastries, get 1 free every Saturday & Sunday.',
    time: '1 day ago',
    isRead: true,
    icon: Icons.card_giftcard_outlined,
  ),
];

class NotificationWidget extends StatefulWidget {
  const NotificationWidget({super.key});

  @override
  State<NotificationWidget> createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<NotificationWidget> {
  late List<NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List.from(dummyNotifications);
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _openNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotificationModal(
        notifications: _notifications,
        onMarkAllRead: () {
          setState(() {
            _notifications = _notifications
                .map((n) => NotificationItem(
                      title: n.title,
                      message: n.message,
                      time: n.time,
                      isRead: true,
                      icon: n.icon,
                    ))
                .toList();
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openNotifications,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(
            Icons.notifications_outlined,
            color: Color(0xFF5D4037),
            size: 22,
          ),
          if (_unreadCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$_unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationModal extends StatelessWidget {
  final List<NotificationItem> notifications;
  final VoidCallback onMarkAllRead;

  const _NotificationModal({
    required this.notifications,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFFFEFEFE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDD5CC),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3C3C3C),
                      ),
                    ),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5C3317),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$unreadCount new',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (unreadCount > 0)
                  GestureDetector(
                    onTap: onMarkAllRead,
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5D4037),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(color: Color(0xFFF0EAE4), height: 1),

          // List
          Expanded(
            child: notifications.isEmpty
                ? _buildEmpty()
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Color(0xFFF0EAE4), height: 1),
                    itemBuilder: (_, i) =>
                        _buildNotificationItem(notifications[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 48, color: Colors.brown.shade100),
          const SizedBox(height: 12),
          const Text(
            'No notifications yet',
            style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationItem item) {
    return Container(
      color: item.isRead ? Colors.transparent : const Color(0xFFFFF8F2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon circle
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.isRead
                  ? const Color(0xFFF5ECD8)
                  : const Color(0xFF5C3317).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: item.isRead
                  ? const Color(0xFFAAAAAA)
                  : const Color(0xFF5C3317),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: item.isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: const Color(0xFF3C3C3C),
                        ),
                      ),
                    ),
                    if (!item.isRead)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF5C3317),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF777777),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFAAAAAA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}