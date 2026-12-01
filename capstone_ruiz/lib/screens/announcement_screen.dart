import 'package:capstone_ruiz/widgets/announcement_card.dart';
import 'package:capstone_ruiz/models/announcement.dart';
import 'package:flutter/material.dart';
import 'announcement_detail_screen.dart';
import 'create_announcement_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
 
class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});
 
  @override
  State<AnnouncementScreen> createState() =>
      _AnnouncementScreenState();
}
 
class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final CollectionReference<Map<String, dynamic>> announcementsRef =
      FirebaseFirestore.instance.collection('announcements');
 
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
      try {
        await announcementsRef.add({
          'title': result['title'],
          'content': result['content'],
          'date': result['date'],
        });
      } catch (error) {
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
        stream: announcementsRef.snapshots(),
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
 
            return Announcement(
              id: document.id,
              title: data['title'] ?? '',
              date: data['date'] ?? '',
              content: data['content'] ?? '',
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
 