import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Oeffentlich sichtbare Anzeige-Daten eines Nutzers (Name + Avatar).
@immutable
class UserDisplay {
  const UserDisplay({
    required this.uid,
    required this.displayName,
    required this.avatarUrl,
  });

  final String uid;
  final String displayName;

  /// Leer, wenn der Nutzer keinen Avatar hat. Enthaelt einen Versions-
  /// Parameter (?v=updatedAt), damit ein ausgetauschtes Bild nicht aus dem
  /// Cache der alten URL geladen wird.
  final String avatarUrl;

  bool get hasAvatar => avatarUrl.isNotEmpty;

  /// Grossbuchstabe fuer den Platzhalter-Avatar.
  String get initial {
    final name = displayName.trim();
    if (name.isEmpty) return '?';
    return String.fromCharCode(name.runes.first).toUpperCase();
  }
}

class _CacheEntry {
  _CacheEntry(this.value) : loadedAt = DateTime.now();
  final UserDisplay value;
  final DateTime loadedAt;
}

/// Laedt Name/Avatar beliebiger Nutzer aus `users/{uid}`.
///
/// - Anfragen innerhalb weniger Millisekunden werden zu einer `whereIn`-Query
///   gebuendelt (eine Mitgliederliste mit 30 Personen = 3 Reads statt 30).
/// - Ergebnisse werden 5 Minuten im Speicher gehalten.
/// - Es wird bewusst eine Query statt `doc.get()` benutzt: die Rules erlauben
///   `get` nur dem Besitzer, `list` aber jedem eingeloggten Nutzer.
class UserDisplayService {
  UserDisplayService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  static const _ttl = Duration(minutes: 5);
  static const _batchDelay = Duration(milliseconds: 20);
  static const _whereInLimit = 10;

  final Map<String, _CacheEntry> _cache = {};
  final Map<String, Completer<UserDisplay?>> _inflight = {};
  final Set<String> _queue = {};
  Timer? _timer;

  /// Anzeige-Daten eines Nutzers; `null`, wenn er nicht (mehr) existiert
  /// oder nicht geladen werden konnte.
  Future<UserDisplay?> load(String uid) {
    final id = uid.trim();
    if (id.isEmpty || Firebase.apps.isEmpty) return Future.value(null);

    final cached = _cache[id];
    if (cached != null && DateTime.now().difference(cached.loadedAt) < _ttl) {
      return Future.value(cached.value);
    }

    final pending = _inflight[id];
    if (pending != null) return pending.future;

    final completer = Completer<UserDisplay?>();
    _inflight[id] = completer;
    _queue.add(id);
    _timer ??= Timer(_batchDelay, _flush);
    return completer.future;
  }

  /// Mehrere Nutzer auf einmal (z.B. fuer Listen).
  Future<Map<String, UserDisplay>> loadMany(Iterable<String> uids) async {
    final unique = uids.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    final results = await Future.wait(unique.map(load));
    return {
      for (final display in results)
        if (display != null) display.uid: display,
    };
  }

  /// Nach einer Profilaenderung aufrufen, damit sofort neu geladen wird.
  void invalidate(String uid) => _cache.remove(uid.trim());

  void clear() => _cache.clear();

  Future<void> _flush() async {
    _timer = null;
    final ids = _queue.toList();
    _queue.clear();

    final chunks = <List<String>>[
      for (var i = 0; i < ids.length; i += _whereInLimit)
        ids.sublist(
          i,
          i + _whereInLimit > ids.length ? ids.length : i + _whereInLimit,
        ),
    ];

    await Future.wait(chunks.map(_loadChunk));
  }

  Future<void> _loadChunk(List<String> chunk) async {
    try {
      final snapshot = await _db
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();

      final found = {
        for (final doc in snapshot.docs) doc.id: _fromData(doc.id, doc.data()),
      };

      for (final id in chunk) {
        final value = found[id];
        if (value != null) _cache[id] = _CacheEntry(value);
        _inflight.remove(id)?.complete(value);
      }
    } catch (error) {
      debugPrint('UserDisplayService: loading users failed: $error');
      for (final id in chunk) {
        _inflight.remove(id)?.complete(null);
      }
    }
  }

  static UserDisplay _fromData(String uid, Map<String, dynamic> data) {
    final avatar = (data['avatarPhotoUrl'] as String?)?.trim() ?? '';
    final updatedAt = data['updatedAt'];
    final version = updatedAt is Timestamp ? updatedAt.millisecondsSinceEpoch : 0;

    return UserDisplay(
      uid: uid,
      displayName: (data['displayName'] as String?)?.trim() ?? '',
      avatarUrl: avatar.isEmpty || version == 0
          ? avatar
          : '$avatar${avatar.contains('?') ? '&' : '?'}v=$version',
    );
  }
}

final userDisplayServiceProvider = Provider<UserDisplayService>((ref) {
  return UserDisplayService();
});

/// `ref.watch(userDisplayProvider(uid))` -> AsyncValue<UserDisplay?>
final userDisplayProvider = FutureProvider.autoDispose
    .family<UserDisplay?, String>((ref, uid) {
      return ref.watch(userDisplayServiceProvider).load(uid);
    });

/// Loest Name/Avatar auf. Waehrend des Ladens bzw. bei Fehlern greifen die
/// Fallbacks (z.B. der bei Nachrichten/Mitgliedern gespeicherte Snapshot).
/// Wurde der Nutzer geladen, gilt sein aktueller Avatar - auch wenn er leer
/// ist (Nutzer hat sein Bild entfernt).
UserDisplay resolveUserDisplay(
  AsyncValue<UserDisplay?> async, {
  required String uid,
  String fallbackName = '',
  String fallbackAvatarUrl = '',
}) {
  final loaded = async.when(
    data: (value) => value,
    loading: () => null,
    error: (_, __) => null,
  );

  if (loaded == null) {
    return UserDisplay(
      uid: uid,
      displayName: fallbackName,
      avatarUrl: fallbackAvatarUrl,
    );
  }
  return UserDisplay(
    uid: uid,
    displayName: loaded.displayName.isNotEmpty
        ? loaded.displayName
        : fallbackName,
    avatarUrl: loaded.avatarUrl,
  );
}

/// Eigener Builder, falls Name UND Avatar gemeinsam gebraucht werden.
class UserDisplayBuilder extends ConsumerWidget {
  const UserDisplayBuilder({
    super.key,
    required this.uid,
    required this.builder,
    this.fallbackName = '',
    this.fallbackAvatarUrl = '',
  });

  final String uid;
  final String fallbackName;
  final String fallbackAvatarUrl;
  final Widget Function(BuildContext context, UserDisplay user) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = resolveUserDisplay(
      ref.watch(userDisplayProvider(uid)),
      uid: uid,
      fallbackName: fallbackName,
      fallbackAvatarUrl: fallbackAvatarUrl,
    );
    return builder(context, user);
  }
}

/// Runder Avatar. Der Initialbuchstabe liegt darunter und ist sichtbar,
/// solange das Bild laedt oder fehlt.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    required this.uid,
    this.radius = 20,
    this.fallbackName = '',
    this.fallbackAvatarUrl = '',
  });

  final String uid;
  final double radius;
  final String fallbackName;
  final String fallbackAvatarUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = resolveUserDisplay(
      ref.watch(userDisplayProvider(uid)),
      uid: uid,
      fallbackName: fallbackName,
      fallbackAvatarUrl: fallbackAvatarUrl,
    );

    return CircleAvatar(
      radius: radius,
      foregroundImage: user.hasAvatar ? NetworkImage(user.avatarUrl) : null,
      onForegroundImageError: user.hasAvatar ? (_, __) {} : null,
      child: Text(user.initial, style: TextStyle(fontSize: radius * 0.8)),
    );
  }
}

/// Anzeigename als Text.
class UserNameText extends ConsumerWidget {
  const UserNameText({
    super.key,
    required this.uid,
    this.fallbackName = '',
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String uid;
  final String fallbackName;
  final TextStyle? style;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = resolveUserDisplay(
      ref.watch(userDisplayProvider(uid)),
      uid: uid,
      fallbackName: fallbackName,
    );
    return Text(
      user.displayName,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
