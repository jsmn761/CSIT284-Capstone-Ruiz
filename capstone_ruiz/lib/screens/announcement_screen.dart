import 'dart:async';
 
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
 
import '../models/announcement.dart';
import '../widgets/announcement_card.dart';
import '../services/notification_service.dart';
import 'announcement_detail_screen.dart';
import 'create_announcement_screen.dart';
 
class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});
 
  @override
  State<AnnouncementScreen> createState() =>
      _AnnouncementScreenState();
}
 
class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final CollectionReference<Map<String, dynamic>> announcementsRef =
      FirebaseFirestore.instance.collection('announcements');
 
  late final StreamSubscription<
      QuerySnapshot<Map<String, dynamic>>> _announcementSubscription;
 
  bool _hasReceivedInitialSnapshot = false;
 
  final Set<String> _locallyCreatedAnnouncementIds = {};
 
  @override
  void initState() {
    super.initState();
 
    _announcementSubscription = announcementsRef.snapshots().listen(
      (snapshot) {
        if (!_hasReceivedInitialSnapshot) {
          _hasReceivedInitialSnapshot = true;
          return;
        }
 
        for (final change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final documentId = change.doc.id;
 
            if (_locallyCreatedAnnouncementIds.remove(documentId)) {
              continue;
            }
 
            final data = change.doc.data();
 
            if (data == null) {
              continue;
            }
 
            if (!kIsWeb &&
                defaultTargetPlatform == TargetPlatform.android) {
              NotificationService.showNotification(
                title: data['title']?.toString() ?? 'Campus Bulletin',
                body: data['content']?.toString() ??
                    'A new announcement is available.',
              );
            }
          }
        }
      },
      onError: (error) {
        debugPrint('Announcement listener error: $error');
      },
    );
  }
 
  @override
  void dispose() {
    _announcementSubscription.cancel();
    super.dispose();
  }
 
  
  Future<void> _openCreateAnnouncement() async {
  final result = await Navigator.push<Map<String, String>>(
    context,
    MaterialPageRoute(
      builder: (context) {
        return const CreateAnnouncementScreen();
      },
    ),
  );
 
  if (result != null) {
    DocumentReference<Map<String, dynamic>>? newAnnouncement;
 
    try {
      newAnnouncement = announcementsRef.doc();
 
      _locallyCreatedAnnouncementIds.add(newAnnouncement.id);
 
      await newAnnouncement.set({
        'title': result['title'],
        'content': result['content'],
        'date': result['date'],
        'createdAt': FieldValue.serverTimestamp(),
      });
 
      if (!mounted) return;
 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(
                Icons.check_circle_outline, color: Color(0xFF4D8061),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                'Announcement published successfully!',
                style: TextStyle(
                  color: Color(0xFF333333),
                ),
              ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFF5F3EF),
          behavior: SnackBarBehavior.floating,
        ),
      );

    } catch (error) {
      if (newAnnouncement != null) {
        _locallyCreatedAnnouncementIds.remove(newAnnouncement.id);
      }
 
      if (!mounted) return;
 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to publish announcement: $error'),
        ),
      );
    }
  }
}
 
 
 
  Future<void> _openEditAnnouncement(
    Announcement announcement,
  ) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return CreateAnnouncementScreen(
            announcement: announcement,
          );
        },
      ),
    );
 
    if (result != null && announcement.id != null) {
      try {
        await announcementsRef.doc(announcement.id).update({
          'title': result['title'],
          'content': result['content'],
          'date': result['date'],
        });
 
        if (!mounted) return;
 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Announcement updated successfully!'),
          ),
        );
      } catch (error) {
        if (!mounted) return;
 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update announcement: $error'),
          ),
        );
      }
    }
  }
 
  
  Future<bool> _deleteAnnouncement(
  Announcement announcement,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Delete Announcement?'),
        content: const Text(
          'Are you sure you want to delete this announcement? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      );
    },
  );
 
  if (shouldDelete != true || announcement.id == null) {
    return false;
  }
 
  try {
    await announcementsRef.doc(announcement.id).delete();
 
    if (!mounted) return false;
 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: Color(0xFF4D8061),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Announcement deleted successfully!',
                style: TextStyle(color: Color(0xFF333333)),
              ),
            ),
          ],
        ),
        backgroundColor: Color(0xFFF5F3EF),
        behavior: SnackBarBehavior.floating,
      ),
    );
 
    return true;
  } catch (error) {
    if (!mounted) return false;
 
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to delete announcement: $error'),
      ),
    );
 
    return false;
  }
}
 
 
  void _openAnnouncementDetails(Announcement announcement) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AnnouncementDetailScreen(
            announcement: announcement,
            onEdit: () {
              Navigator.pop(context);
              _openEditAnnouncement(announcement);
            },
            onDelete: () async {
              final deleted = await _deleteAnnouncement(announcement);
 
             if (deleted && mounted) {
             Navigator.pop(context);
              }
            },
          );
        },
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Bulletin'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: announcementsRef
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong while loading announcements.',
              ),
            );
          }
 
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
 
          final documents = snapshot.data!.docs;
 
          if (documents.isEmpty) {
            return const Center(
              child: Text('No announcements available yet.'),
            );
          }
 
          final announcements = documents.map((document) {
            final data = document.data();
            final timestamp = data['createdAt'];
 
            return Announcement(
              id: document.id,
              title: data['title']?.toString() ?? '',
              date: data['date']?.toString() ?? '',
              content: data['content']?.toString() ?? '',
              createdAt: timestamp is Timestamp
                  ? timestamp.toDate()
                  : null,
            );
          }).toList();
 
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Latest Announcements',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Stay updated with the latest campus news and reminders.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...announcements.map((announcement) {
                return AnnouncementCard(
                  announcement: announcement,
                  onTap: () {
                    _openAnnouncementDetails(announcement);
                  },
                );
              }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateAnnouncement,
        icon: const Icon(Icons.add),
        label: const Text('Create'),
      ),
    );
  }
}
 