import 'package:first_project/features/announcements/models/announcement_item.dart';

class AnnouncementService {
  AnnouncementService._();

  static final AnnouncementService instance = AnnouncementService._();

  final List<AnnouncementItem> _items = <AnnouncementItem>[];

  Stream<List<AnnouncementItem>> watchAnnouncements({int limit = 100}) {
    return Stream<List<AnnouncementItem>>.value(_items.take(limit).toList());
  }

  Future<List<AnnouncementItem>> fetchAnnouncements({int limit = 100}) async {
    return _items.take(limit).toList();
  }

  Future<AnnouncementItem?> fetchLatestActiveModalAnnouncement() async {
    final items = await fetchAnnouncements(limit: 60);
    final now = DateTime.now();
    for (final item in items) {
      if (item.active && item.showModal && item.isLiveAt(now)) {
        return item;
      }
    }
    return null;
  }

  Future<String> upsertAnnouncement({
    String? id,
    required String titleBn,
    required String messageBn,
    String titleEn = '',
    String messageEn = '',
    String? posterUrl,
    required bool active,
    required bool showModal,
    required bool sendPush,
    DateTime? startAt,
    DateTime? endAt,
  }) async {
    final normalizedPoster = (posterUrl ?? '').trim();
    final payload = <String, dynamic>{
      'title_bn': titleBn.trim(),
      'message_bn': messageBn.trim(),
      'title_en': titleEn.trim(),
      'message_en': messageEn.trim(),
      'poster_url': normalizedPoster.isEmpty ? null : normalizedPoster,
      'active': active,
      'show_modal': showModal,
      'send_push': sendPush,
      'push_topic': 'noorify_all',
      'start_at': startAt?.toUtc(),
      'end_at': endAt?.toUtc(),
      'updated_at': DateTime.now().toUtc(),
    };

    if (sendPush) {
      payload['push_status'] = 'pending';
      payload['push_requested_at'] = DateTime.now().toUtc();
      payload['push_sent_at'] = null;
      payload['push_error'] = null;
    }

    final itemId = id ?? 'local_${DateTime.now().microsecondsSinceEpoch}';
    payload['created_at'] = DateTime.now().toUtc();
    _items.removeWhere((item) => item.id == itemId);
    _items.insert(0, AnnouncementItem.fromMap(itemId, payload));
    return itemId;
  }

  Future<void> setActive(String id, bool active) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final map = _items[index].toMap()
      ..['active'] = active
      ..['updated_at'] = DateTime.now().toUtc();
    _items[index] = AnnouncementItem.fromMap(id, map);
  }

  Future<void> setShowModal(String id, bool showModal) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final map = _items[index].toMap()
      ..['show_modal'] = showModal
      ..['updated_at'] = DateTime.now().toUtc();
    _items[index] = AnnouncementItem.fromMap(id, map);
  }

  Future<void> queuePush(String id) async {}

  Future<void> deleteAnnouncement(String id) async {
    _items.removeWhere((item) => item.id == id);
  }
}
