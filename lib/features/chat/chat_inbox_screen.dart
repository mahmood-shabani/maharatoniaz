import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

class ChatInboxScreen extends StatefulWidget {
 const ChatInboxScreen({super.key});
 @override State<ChatInboxScreen> createState() => _ChatInboxScreenState();
}
class _ChatInboxScreenState extends State<ChatInboxScreen> {
 final _service = ChatService();
 late Future<List<Map<String, dynamic>>> _future;
 @override void initState() { super.initState(); _future = _service.getMyConversations(); }
 Future<void> _refresh() async { final next = _service.getMyConversations(); setState(() => _future = next); await next; }
 @override Widget build(BuildContext context) {
  if (_service.currentUserId == null) return Scaffold(appBar: AppBar(title: const Text('پیام‌ها')), body: const Center(child: Text('برای مشاهده پیام‌ها وارد حساب کاربری شوید.')));
  return Scaffold(appBar: AppBar(title: const Text('پیام‌ها')), body: FutureBuilder<List<Map<String,dynamic>>>(
   future: _future, builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
    if (snapshot.hasError) return const Center(child: Text('دریافت گفتگوها ناموفق بود. دوباره تلاش کنید.'));
    final rows = snapshot.data ?? [];
    if (rows.isEmpty) return RefreshIndicator(onRefresh: _refresh, child: ListView(children: const [
     SizedBox(height: 140), Icon(Icons.forum_outlined, size: 56, color: Colors.grey), SizedBox(height: 16),
     Center(child: Text('هنوز گفتگویی ندارید.')), SizedBox(height: 8),
     Center(child: Text('از صفحه پروفایل یک استادکار، گفتگو را شروع کنید.'))
    ]));
    return RefreshIndicator(onRefresh: _refresh, child: ListView.separated(
     itemCount: rows.length, separatorBuilder: (_, __) => const Divider(height: 1),
     itemBuilder: (context, index) {
      final row = rows[index]; final avatar = row['other_avatar_url'] as String?;
      return ListTile(
       leading: CircleAvatar(backgroundImage: avatar == null || avatar.isEmpty ? null : NetworkImage(avatar),
        child: avatar == null || avatar.isEmpty ? const Icon(Icons.person_outline) : null),
       title: Text(row['other_name']?.toString() ?? 'کاربر مهارت و نیاز'),
       subtitle: Text(row['last_message_preview']?.toString() ?? 'گفتگو را شروع کنید', maxLines: 1, overflow: TextOverflow.ellipsis),
       trailing: const Icon(Icons.chevron_left),
       onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(
         conversationId: row['id'].toString(), title: row['other_name']?.toString() ?? 'گفتگو')));
        if (mounted) _refresh();
       });
     }));
   }));
 }
}