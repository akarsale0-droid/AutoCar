import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/supabase/supabase_init.dart';

/// In-app chat backed by Supabase Realtime:
/// subscribe to `messages` inserts on this conversation channel.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});
  final String conversationId;
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _ctrl = TextEditingController();
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  final _msgs = <Map<String, String>>[
    {'from': 'them', 'text': 'مرحباً 👋 السيارة متاحة، هل تريد حجز موعد للمعاينة؟', 'time': '10:24'},
    {'from': 'me', 'text': 'أهلاً، نعم أرغب بالمعاينة غداً بعد العصر', 'time': '10:26'},
    {'from': 'them', 'text': 'تمام، أرسل لك الموقع. السعر نهائي؟', 'time': '10:27'},
  ];

  @override
  void initState() {
    super.initState();
    final client = supabaseClient;
    if (client != null) {
      _sub = client.from('messages').stream(primaryKey: ['id'])
          .eq('conversation_id', widget.conversationId)
          .listen((rows) { /* append new messages */ });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => _msgs.add({'from': 'me', 'text': t, 'time': 'الآن'}));
    _ctrl.clear();
    // Production: insert into `messages` table; Realtime broadcasts to peer.
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المحادثة'), actions: [
          IconButton(icon: const Icon(Icons.call), onPressed: () {}),
        ]),
        body: Column(children: [
          Expanded(child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _msgs.length,
            itemBuilder: (_, i) {
              final m = _msgs[i];
              final me = m['from'] == 'me';
              return Align(
                alignment: me ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: me ? const Color(0xFFFF6B1A) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: me ? null : Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m['text']!, style: TextStyle(color: me ? Colors.white : null, height: 1.6)),
                    Text(m['time']!, style: TextStyle(fontSize: 10, color: me ? Colors.white70 : Colors.grey)),
                  ]),
                ),
              );
            },
          )),
          SafeArea(child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'اكتب رسالتك...'), onSubmitted: (_) => _send())),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
            ]),
          )),
        ]),
      );
}
