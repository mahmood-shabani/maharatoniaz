import 'package:flutter/material.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
 const ChatScreen({super.key, required this.conversationId, required this.title});
 final String conversationId; final String title;
 @override State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
 final _service = ChatService(); final _controller = TextEditingController(); final _scroll = ScrollController();
 late final Stream<List<Map<String,dynamic>>> _messages;
 bool _sending = false; bool _markingRead = false;
 @override void initState() { super.initState(); _messages = _service.messagesStream(widget.conversationId); _markRead(); }
 @override void dispose() { _controller.dispose(); _scroll.dispose(); super.dispose(); }
 Future<void> _markRead() async {
  if (_markingRead) return; _markingRead = true;
  try { await _service.markIncomingMessagesRead(widget.conversationId); } catch (_) {}
  _markingRead = false;
 }
 Future<void> _send() async {
  if (_sending) return; final value = _controller.text.trim(); if (value.isEmpty) return;
  setState(() => _sending = true);
  try { await _service.sendMessage(widget.conversationId, value); _controller.clear(); }
  catch (error) {
   if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
    error is StateError ? error.message.toString() : 'ارسال پیام انجام نشد. دوباره تلاش کنید.')));
  } finally { if (mounted) setState(() => _sending = false); }
 }
 String _time(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal(); if (date == null) return '';
  return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
 }
 @override Widget build(BuildContext context) {
  final userId = _service.currentUserId;
  return Scaffold(appBar: AppBar(title: Text(widget.title)), body: Column(children: [
   Expanded(child: StreamBuilder<List<Map<String,dynamic>>>(stream: _messages, builder: (context, snapshot) {
    if (snapshot.hasError) return const Center(child: Text('دریافت پیام‌ها با مشکل روبه‌رو شد.'));
    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
    final rows = snapshot.data!;
    if (rows.isEmpty) return const Center(child: Text('اولین پیام این گفتگو را بنویسید.'));
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
    return ListView.builder(controller: _scroll, padding: const EdgeInsets.all(12), itemCount: rows.length,
     itemBuilder: (context, index) {
      final row = rows[index]; final mine = row['sender_id'] == userId;
      return Align(alignment: mine ? Alignment.centerLeft : Alignment.centerRight, child: Container(
       constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
       margin: const EdgeInsets.symmetric(vertical: 4), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
       decoration: BoxDecoration(color: mine ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(15)),
       child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(row['content']?.toString() ?? ''), const SizedBox(height: 4),
        Row(mainAxisSize: MainAxisSize.min, children: [
         Text(_time(row['created_at']), style: Theme.of(context).textTheme.labelSmall),
         if (mine) ...[const SizedBox(width: 4), Icon(row['read_at'] == null ? Icons.done : Icons.done_all,
          size: 14, color: row['read_at'] == null ? Colors.grey : Colors.blue)]
        ])
       ])));
     });
   })),
   SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(10,8,10,10), child: Row(children: [
    Expanded(child: TextField(controller: _controller, minLines: 1, maxLines: 4, maxLength: 4000,
     decoration: const InputDecoration(hintText: 'پیام خود را بنویسید...', counterText: '',
      border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
     onSubmitted: (_) => _send())),
    const SizedBox(width: 8),
    IconButton.filled(onPressed: _sending ? null : _send, icon: _sending
     ? const SizedBox(width: 18,height: 18,child: CircularProgressIndicator(strokeWidth: 2))
     : const Icon(Icons.send))
   ])))
  ]));
 }
}