import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/chat_message.dart';

// week 4: the crew chat for whichever hike is open, listens for new chat messages live
class ChatProvider extends ChangeNotifier {
  ChatProvider(this._repository);

  final HikeRepository _repository;
  StreamSubscription<List<ChatMessage>>? _sub;
  String? _hikeId; // the hike whose chat we're listening to
  String? _userId;
  String _userName = '';

  List<ChatMessage>? _messages; // null while it's loading
  bool _failed = false;

  List<ChatMessage>? get messages => _messages;
  bool get failed => _failed;
  String? get userId => _userId;

  // runs whenever someone logs in or out, stops the old chat
  void setUser(AppUser? user) {
    _userName = user?.name ?? '';
    if (user?.id == _userId) return;
    _userId = user?.id;
    _stop();
  }

  // starts listening to one hike's chat, does nothing if it's already the open one
  void open(String hikeId) {
    if (_userId == null || (_hikeId == hikeId && !_failed)) return;
    _stop();
    _hikeId = hikeId;
    _sub = _repository
        .watchMessages(hikeId)
        .listen(
          (messages) {
            _messages = messages;
            _failed = false;
            notifyListeners();
          },
          onError: (_) {
            _failed = true;
            notifyListeners();
          },
        );
  }

  // the try again button
  void retry() {
    final hikeId = _hikeId;
    if (hikeId == null) return;
    _failed = false;
    _hikeId = null;
    notifyListeners();
    open(hikeId);
  }

  // sends a message as you, hands back false if it didn't go
  Future<bool> send(String text) async {
    final hikeId = _hikeId;
    final userId = _userId;
    final clean = text.trim();
    if (hikeId == null || userId == null || clean.isEmpty) return false;
    try {
      await _repository.sendMessage(hikeId, userId, _userName, clean);
      return true;
    } catch (_) {
      return false;
    }
  }

  // deletes a message, yours or any of them if you're the host
  Future<bool> delete(ChatMessage message) async {
    final hikeId = _hikeId;
    if (hikeId == null) return false;
    try {
      await _repository.deleteMessage(hikeId, message.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  // stops listening and forgets the old messages
  void _stop() {
    _sub?.cancel();
    _sub = null;
    _hikeId = null;
    _messages = null;
    _failed = false;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
