import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:sportpedia_mobile/sport_library/models/sport.dart';
import 'sport_detail.dart';
import 'sport_form.dart';
import 'saved_sports_page.dart';

class SportListPage extends StatefulWidget {
  final bool isAdmin;
  const SportListPage({super.key, this.isAdmin = false});

  @override
  State<SportListPage> createState() => _SportListPageState();
}

class _SportListPageState extends State<SportListPage> {
  final String baseUrl = 'http://localhost:8000';

  String selectedCategory = 'All';
  String selectedDifficulty = 'All';
  bool showSavedOnly = false; 

  Future<List<Sport>> fetchSports(CookieRequest request) async {
    try {
      final response = await request.get('$baseUrl/sportlibrary/api/show-sports-json/');
      List<Sport> listSport = [];
      for (var d in response) {
        if (d != null) {
          listSport.add(Sport.fromJson(d));
        }
      }
      return listSport;
    } catch (e) {
      print('Error fetching sports: $e');
      return [];
    }
  }

  List<Sport> filterSports(List<Sport> sports) {
    return sports.where((sport) {
      final categoryMatch = selectedCategory == 'All' || sport.category == selectedCategory;
      final difficultyMatch = selectedDifficulty == 'All' || sport.difficulty == selectedDifficulty;
      final savedMatch = !showSavedOnly || sport.isSaved;
      return categoryMatch && difficultyMatch && savedMatch;
    }).toList();
  }

  Future<void> toggleSavedSport(int sportId) async {
    final request = context.read<CookieRequest>();
    try {
      // PERBAIKAN DI SINI: Gunakan jsonEncode({})
      final response = await request.post(
        '$baseUrl/sportlibrary/api/toggle-saved-sport/$sportId/',
        jsonEncode({}), 
      );

      if (response['status'] == 'saved' || response['status'] == 'removed') {
        setState(() {}); 
      }
    } catch (e) {
      print('Error toggling saved sport: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal mengubah status favorit")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (Kode UI bagian build TIDAK PERLU DIUBAH, sama seperti sebelumnya)
    // Langsung return Scaffold...
    final request = context.watch<CookieRequest>();
    final bool isAdmin = widget.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pustaka Olahraga'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmarks),
            tooltip: "Lihat Bookmark",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavedSportsPage()),
              ).then((_) => setState(() {})); 
            },
          )
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SportFormPage()),
                ).then((_) {
                  setState(() {}); 
                });
              },
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      body: FutureBuilder(
        future: fetchSports(request),
        builder: (context, AsyncSnapshot<List<Sport>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Belum ada data olahraga."));
            } else {
              final filteredSports = filterSports(snapshot.data!);

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.grey[50],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          title: const Text("Tampilkan Hanya Favorit", 
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          value: showSavedOnly,
                          activeColor: Colors.indigo,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          onChanged: (bool value) {
                            setState(() {
                              showSavedOnly = value;
                            });
                          },
                        ),
                        const Divider(),
                        const Text("Kategori:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Wrap(
                            spacing: 8,
                            children: ['All', 'Indoor', 'Outdoor'].map((String category) {
                              return ChoiceChip(
                                label: Text(category),
                                selected: selectedCategory == category,
                                onSelected: (bool selected) {
                                  setState(() {
                                    selectedCategory = category;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text("Kesulitan:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Wrap(
                            spacing: 8,
                            children: ['All', 'Pemula', 'Menengah', 'Lanjutan'].map((String diff) {
                              return ChoiceChip(
                                label: Text(diff),
                                selected: selectedDifficulty == diff,
                                onSelected: (bool selected) {
                                  setState(() {
                                    selectedDifficulty = diff;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filteredSports.isEmpty 
                    ? const Center(child: Text("Tidak ada olahraga yang cocok."))
                    : RefreshIndicator(
                      onRefresh: () async {
                        setState(() {});
                      },
                      child: ListView.builder(
                        itemCount: filteredSports.length,
                        itemBuilder: (context, index) {
                          final sport = filteredSports[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.indigo[100],
                                backgroundImage: (sport.image.isNotEmpty) ? NetworkImage(sport.image) : null,
                                child: (sport.image.isEmpty)
                                    ? Text(sport.name[0], style: const TextStyle(fontWeight: FontWeight.bold))
                                    : null,
                              ),
                              title: Text(sport.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("${sport.category} • ${sport.difficulty}"),
                              trailing: IconButton(
                                icon: Icon(
                                  sport.isSaved ? Icons.favorite : Icons.favorite_border,
                                  color: sport.isSaved ? Colors.red : Colors.grey,
                                ),
                                onPressed: () => toggleSavedSport(sport.id),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SportDetailPage(
                                      sport: sport,
                                      isAdmin: isAdmin
                                    ),
                                  ),
                                ).then((_) => setState((){}));
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            }
          }
        },
      ),
    );
  }
}