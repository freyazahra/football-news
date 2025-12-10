import 'dart:convert'; // WAJIB ADA
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:sportpedia_mobile/sport_library/models/sport.dart';
import 'sport_detail.dart';

class SavedSportsPage extends StatefulWidget {
  const SavedSportsPage({super.key});

  @override
  State<SavedSportsPage> createState() => _SavedSportsPageState();
}

class _SavedSportsPageState extends State<SavedSportsPage> {
  final String baseUrl = 'http://localhost:8000';

  Future<List<Sport>> fetchSavedSports(CookieRequest request) async {
    try {
      final response = await request.get('$baseUrl/sportlibrary/api/saved-sports-json/');
      List<Sport> listSport = [];
      for (var d in response) {
        if (d != null) {
          listSport.add(Sport.fromJson(d));
        }
      }
      return listSport;
    } catch (e) {
      print('Error fetching saved sports: $e');
      return [];
    }
  }

  Future<void> removeSavedSport(int sportId) async {
    final request = context.read<CookieRequest>();
    try {
      // PERBAIKAN DI SINI: jsonEncode({})
      final response = await request.post(
        '$baseUrl/sportlibrary/api/toggle-saved-sport/$sportId/',
        jsonEncode({}),
      );
      if (response['status'] == 'removed') {
        setState(() {}); // Refresh list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Dihapus dari Favorit")),
        );
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Olahraga Favorit Saya'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: fetchSavedSports(request),
        builder: (context, AsyncSnapshot<List<Sport>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      "Belum ada olahraga favorit.",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              );
            } else {
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final sport = snapshot.data![index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo[100],
                        backgroundImage: (sport.image.isNotEmpty) ? NetworkImage(sport.image) : null,
                        child: (sport.image.isEmpty)
                            ? Text(sport.name[0], style: const TextStyle(fontWeight: FontWeight.bold))
                            : null,
                      ),
                      title: Text(sport.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(sport.category),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => removeSavedSport(sport.id),
                        tooltip: "Hapus dari Favorit",
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SportDetailPage(
                              sport: sport,
                              isAdmin: false, 
                            ),
                          ),
                        ).then((_) => setState((){}));
                      },
                    ),
                  );
                },
              );
            }
          }
        },
      ),
    );
  }
}