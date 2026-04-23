import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../core/api_client.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<dynamic> _notifs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiClient.instance.get('/notifications/');
    setState(() { _notifs = res.data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [TextButton(onPressed: () async {
          await ApiClient.instance.post('/notifications/read-all/');
          _load();
        }, child: const Text('Mark all read'))],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifs.isEmpty
              ? const Center(child: Text('No notifications yet'))
              : ListView.builder(
                  itemCount: _notifs.length,
                  itemBuilder: (_, i) {
                    final n = _notifs[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: n['is_read'] ? Colors.grey.shade200 : Colors.blue.shade100,
                        child: Icon(Icons.home, color: n['is_read'] ? Colors.grey : Colors.blue),
                      ),
                      title: Text(n['title'], style: TextStyle(
                        fontWeight: n['is_read'] ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Text(n['body'], maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: Text(timeago.format(DateTime.parse(n['created_at'])),
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      onTap: () {
                        if (n['listing_id'] != null) {
                          context.push('/listing/${n['listing_id']}');
                        }
                      },
                    );
                  }),
    );
  }
}
