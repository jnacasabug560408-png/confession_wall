import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/community.dart';
import '../models/membership.dart';
import '../services/community_service.dart';

/// How the signed-in user relates to a community.
enum CommunityAccess { owner, member, pending, none }

/// Holds all communities and the current user's memberships.
class CommunityProvider extends ChangeNotifier {
  CommunityProvider(this._service);

  final CommunityService _service;

  String? _uid;
  StreamSubscription<List<Community>>? _allSub;
  StreamSubscription<List<Membership>>? _memSub;
  List<Community> _all = const [];
  List<Membership> _memberships = const [];
  bool _loaded = false;

  bool get loaded => _loaded;
  List<Community> get all => _all;

  /// Called by the ProxyProvider whenever the signed-in user changes.
  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _allSub?.cancel();
    _memSub?.cancel();
    _all = const [];
    _memberships = const [];
    _loaded = false;
    if (uid == null) return;

    _allSub = _service.streamAll().listen((list) {
      _all = list;
      _loaded = true;
      notifyListeners();
    }, onError: (_) {
      _loaded = true;
      notifyListeners();
    });

    _memSub = _service.streamMyMemberships(uid).listen((list) {
      _memberships = list;
      notifyListeners();
    }, onError: (_) {});
  }

  Community? byId(String id) {
    for (final c in _all) {
      if (c.id == id) return c;
    }
    return null;
  }

  CommunityAccess accessFor(Community c) {
    if (c.ownerUid == _uid) return CommunityAccess.owner;
    for (final m in _memberships) {
      if (m.communityId == c.id) {
        return m.status == MembershipStatus.active
            ? CommunityAccess.member
            : CommunityAccess.pending;
      }
    }
    return CommunityAccess.none;
  }

  /// Communities the user owns or has joined (can read and post in).
  List<Community> get accessible => _all.where((c) {
        final a = accessFor(c);
        return a == CommunityAccess.owner || a == CommunityAccess.member;
      }).toList();

  @override
  void dispose() {
    _allSub?.cancel();
    _memSub?.cancel();
    super.dispose();
  }
}