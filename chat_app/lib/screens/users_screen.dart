import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/colors.dart';
import '../services/auth_service.dart';
import '../main.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  // Get unread message count for a chat
  String _getChatRoomId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1A1A2E) : celesteColor;
    final cardColor = isDark ? const Color(0xFF16213E) : Colors.white;
    final textColor = isDark ? celesteColor : eastBayColor;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: eastBayColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: celesteColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chat_bubble_rounded,
                  color: celesteColor, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'ChatApp',
              style: TextStyle(
                color: celesteColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: celesteColor,
            ),
            onPressed: () => MyApp.of(context)?.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: celesteColor),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Logged in banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            color: eastBayColor.withOpacity(0.08),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: eastBayColor,
                  child: Text(
                    currentUser?.email?[0].toUpperCase() ?? '?',
                    style: const TextStyle(
                        color: celesteColor, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    currentUser?.email ?? '',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Online',
                        style: TextStyle(
                            color: Colors.green, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Section title
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Users list with unread badges
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: eastBayColor),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}',
                        style: TextStyle(color: textColor)),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return _emptyState(textColor);
                }

                final users = snapshot.data!.docs
                    .where((doc) => doc['uid'] != currentUser?.uid)
                    .toList();

                if (users.isEmpty) return _emptyState(textColor);

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final data =
                        users[index].data() as Map<String, dynamic>;
                    final name = data['name'] ?? 'Unknown';
                    final email = data['email'] ?? '';
                    final uid = data['uid'] ?? '';
                    final chatRoomId =
                        _getChatRoomId(currentUser!.uid, uid);

                    return StreamBuilder<QuerySnapshot>(
                      // Count unread messages
                      stream: FirebaseFirestore.instance
                          .collection('chats')
                          .doc(chatRoomId)
                          .collection('messages')
                          .where('senderId', isEqualTo: uid)
                          .where('isRead', isEqualTo: false)
                          .snapshots(),
                      builder: (context, unreadSnapshot) {
                        final unreadCount =
                            unreadSnapshot.data?.docs.length ?? 0;

                        // Get last message
                        return StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('chats')
                              .doc(chatRoomId)
                              .collection('messages')
                              .orderBy('timestamp', descending: true)
                              .limit(1)
                              .snapshots(),
                          builder: (context, lastMsgSnapshot) {
                            String lastMessage = 'Tap to start chatting';
                            String lastTime = '';

                            if (lastMsgSnapshot.hasData &&
                                lastMsgSnapshot
                                    .data!.docs.isNotEmpty) {
                              final lastMsg = lastMsgSnapshot
                                  .data!.docs.first
                                  .data() as Map<String, dynamic>;
                              lastMessage = lastMsg['text'] ?? '';
                              final ts = lastMsg['timestamp']
                                  as Timestamp?;
                              if (ts != null) {
                                final dt = ts.toDate();
                                final now = DateTime.now();
                                if (dt.day == now.day) {
                                  lastTime =
                                      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                                } else {
                                  lastTime =
                                      '${dt.day}/${dt.month}';
                                }
                              }
                            }

                            return Container(
                              margin: const EdgeInsets.only(
                                  bottom: 8),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius:
                                    BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withOpacity(0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8),
                                leading: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: eastBayColor,
                                      child: Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : '?',
                                        style: const TextStyle(
                                          color: celesteColor,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    // Online dot
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: cardColor,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: unreadCount > 0
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      lastTime,
                                      style: TextStyle(
                                        color: unreadCount > 0
                                            ? eastBayColor
                                            : textColor
                                                .withOpacity(0.4),
                                        fontSize: 11,
                                        fontWeight: unreadCount > 0
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        lastMessage,
                                        style: TextStyle(
                                          color: unreadCount > 0
                                              ? textColor
                                                  .withOpacity(0.8)
                                              : textColor
                                                  .withOpacity(0.4),
                                          fontSize: 13,
                                          fontWeight: unreadCount > 0
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    // Unread badge
                                    if (unreadCount > 0)
                                      Container(
                                        margin: const EdgeInsets.only(
                                            left: 8),
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 3),
                                        decoration: BoxDecoration(
                                          color: eastBayColor,
                                          borderRadius:
                                              BorderRadius.circular(
                                                  20),
                                        ),
                                        child: Text(
                                          unreadCount > 99
                                              ? '99+'
                                              : '$unreadCount',
                                          style: const TextStyle(
                                            color: celesteColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                        receiverId: uid,
                                        receiverName: name,
                                        receiverEmail: email,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search,
              size: 60, color: eastBayColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'No other users yet.\nInvite friends to join!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor.withOpacity(0.5),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}