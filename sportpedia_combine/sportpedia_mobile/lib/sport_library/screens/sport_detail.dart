import 'dart:convert'; // WAJIB ADA
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:sportpedia_mobile/sport_library/models/sport.dart';
import 'sport_form.dart';

class SportDetailPage extends StatefulWidget {
  final Sport sport;
  final bool isAdmin;

  const SportDetailPage({super.key, required this.sport, this.isAdmin = false});

  @override
  State<SportDetailPage> createState() => _SportDetailPageState();
}

class _SportDetailPageState extends State<SportDetailPage> {
  static const String baseUrl = 'http://localhost:8000';

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();
    final sport = widget.sport;

    return Scaffold(
      appBar: AppBar(
        title: Text(sport.name),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              sport.isSaved ? Icons.favorite : Icons.favorite_border,
              color: sport.isSaved ? Colors.red : Colors.white,
            ),
            onPressed: () async {
              try {
                // PERBAIKAN DI SINI: jsonEncode({})
                final response = await request.post(
                  '$baseUrl/sportlibrary/api/toggle-saved-sport/${sport.id}/',
                  jsonEncode({}), 
                );
                
                if (response['status'] == 'saved' || response['status'] == 'removed') {
                  setState(() {
                    sport.isSaved = !sport.isSaved;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(response['message'])),
                  );
                }
              } catch (e) {
                print('Error toggling saved sport: $e');
              }
            },
          ),
        ],
      ),
      // ... (Sisa kode body sama persis, tidak perlu diubah)
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (sport.image.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    sport.image,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, error, stackTrace) =>
                        const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                  ),
                ),
              ),
            Row(
              children: [
                Chip(
                  label: Text(sport.category),
                  backgroundColor: Colors.blue[100],
                  avatar: const Icon(Icons.category, size: 18),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(sport.difficulty),
                  backgroundColor: Colors.orange[100],
                  avatar: const Icon(Icons.signal_cellular_alt, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSectionTitle("Deskripsi"),
            Text(sport.description),
            const SizedBox(height: 12),
            _buildSectionTitle("Sejarah"),
            Text(sport.history),
            const SizedBox(height: 12),
            _buildSectionTitle("Aturan Dasar"),
            if (sport.rules.isEmpty)
              const Text("-")
            else
              ...sport.rules.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text("• $e"),
                  )),
            const SizedBox(height: 12),
            _buildSectionTitle("Teknik Dasar"),
            if (sport.techniques.isEmpty)
              const Text("-")
            else
              ...sport.techniques.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text("• $e"),
                  )),
            const SizedBox(height: 24),
            
            if (widget.isAdmin)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SportFormPage(sport: sport)),
                      ).then((_) {
                        Navigator.pop(context);
                      });
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text("Edit", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      bool confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Hapus Olahraga?'),
                              content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                              ],
                            ),
                          ) ?? false;

                      if (confirm) {
                        try {
                          final response = await request.postJson(
                            "$baseUrl/sportlibrary/api/delete-sport-flutter/${sport.id}/",
                            jsonEncode({}),
                          );
                          if (context.mounted) {
                            if (response['status'] == 'success') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Berhasil menghapus olahraga")),
                              );
                              Navigator.pop(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Gagal menghapus.")),
                              );
                            }
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.delete, color: Colors.white),
                    label: const Text("Hapus", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
      ),
    );
  }
}