import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';

class ChatService {
  SupabaseClient get _client => Supabase.instance.client;
  String? get currentUserId => AppConfig.isSupabaseConfigured ? _client.auth.currentUser?.id : null;
  bool get isSignedInWithPhone => AppConfig.isSupabaseConfigured && _client.auth.currentUser?.phone?.isNotEmpty == true;

  Future<String> startConversationWithWorker(String workerId) async {
    final user = _client.auth.currentUser;
    if (user == null || user.phone == null || user.phone!.isEmpty) {
      throw StateError('برای شروع گفتگو ابتدا با شماره موبایل وارد شوید.');
    }
    if (user.id == workerId) throw StateError('نمی‌توانید با حساب خودتان گفتگو شروع کنید.');
    final existing = await _client.from('conversations').select('id')
      .eq('customer_id', user.id).eq('worker_id', workerId).maybeSingle();
    if (existing != null) return existing['id'].toString();
    try {
      final created = await _client.from('conversations').insert({
        'customer_id': user.id, 'worker_id': workerId,
      }).select('id').single();
      return created['id'].toString();
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        final row = await _client.from('conversations').select('id')
          .eq('customer_id', user.id).eq('worker_id', workerId).single();
        return row['id'].toString();
      }
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getMyConversations() async {
    final userId = currentUserId;
    if (userId == null) return [];
    final rows = await _client.from('conversations')
      .select('id,customer_id,worker_id,last_message_at,last_message_preview,created_at')
      .or('customer_id.eq.$userId,worker_id.eq.$userId')
      .order('last_message_at', ascending: false, nullsFirst: false)
      .order('created_at', ascending: false);
    final items = List<Map<String, dynamic>>.from(rows);
    // Public worker directory data is safe to show to customers. Customer
    // profile details remain private, so workers see a neutral label.
    final workerIds = items
      .where((row) => row['customer_id'] == userId)
      .map((row) => row['worker_id'].toString())
      .toSet().toList();
    final directory = workerIds.isEmpty ? <dynamic>[] : await _client
      .from('worker_directory').select('user_id,display_name,avatar_url')
      .inFilter('user_id', workerIds);
    final workersById = <String, Map<String, dynamic>>{
      for (final worker in directory)
        worker['user_id'].toString(): Map<String, dynamic>.from(worker),
    };
    for (final row in items) {
      final isCustomer = row['customer_id'] == userId;
      final otherId = isCustomer ? row['worker_id'].toString() : row['customer_id'].toString();
      final profile = isCustomer ? (workersById[otherId] ?? {}) : <String, dynamic>{};
      final name = (profile['display_name'] as String?)?.trim() ?? '';
      row['other_user_id'] = otherId;
      row['other_name'] = isCustomer
        ? (name.isEmpty ? 'استادکار' : name)
        : 'کاربر';
      row['other_avatar_url'] = profile['avatar_url'];
    }
    return items;
  }

  Stream<List<Map<String, dynamic>>> messagesStream(String id) =>
    _client.from('messages').stream(primaryKey: ['id']).eq('conversation_id', id).order('created_at', ascending: true);

  Future<void> sendMessage(String id, String content) async {
    final userId = currentUserId;
    final text = content.trim();
    if (userId == null || !isSignedInWithPhone) throw StateError('برای ارسال پیام باید با شماره موبایل وارد شوید.');
    if (text.isEmpty || text.length > 4000) throw StateError('متن پیام باید بین ۱ تا ۴۰۰۰ نویسه باشد.');
    await _client.from('messages').insert({'conversation_id': id, 'sender_id': userId, 'content': text});
  }

  Future<void> markIncomingMessagesRead(String id) async {
    final userId = currentUserId;
    if (userId == null) return;
    final unread = await _client.from('messages').select('id')
      .eq('conversation_id', id).neq('sender_id', userId).isFilter('read_at', null);
    final ids = (unread as List).map((row) => row['id'].toString()).toList();
    if (ids.isEmpty) return;
    await _client.from('messages').update({'read_at': DateTime.now().toUtc().toIso8601String()}).inFilter('id', ids);
  }
}