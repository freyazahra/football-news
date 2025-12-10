import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:sportpedia_mobile/sport_library/models/sport.dart';

class SportFormPage extends StatefulWidget {
  final Sport? sport;
  const SportFormPage({super.key, this.sport});

  @override
  State<SportFormPage> createState() => _SportFormPageState();
}

class _SportFormPageState extends State<SportFormPage> {
  final _formKey = GlobalKey<FormState>();
  
  static const String baseUrl = 'http://localhost:8000';

  String _name = "";
  // Default values for dropdowns (must match options)
  String? _category;
  String? _difficulty; 
  
  String _description = "";
  String _history = "";
  String _rulesStr = "";
  String _techniquesStr = "";
  String _benefitsStr = "";

  // Dropdown Options
  final List<String> _categoryOptions = ["Indoor", "Outdoor"];
  final List<String> _difficultyOptions = ["Pemula", "Menengah", "Lanjutan"];

  @override
  void initState() {
    super.initState();
    if (widget.sport != null) {
      _name = widget.sport!.name;
      _category = widget.sport!.category;
      _difficulty = widget.sport!.difficulty;
      _description = widget.sport!.description;
      _history = widget.sport!.history;
      _rulesStr = widget.sport!.rules.join(", ");
      _techniquesStr = widget.sport!.techniques.join(", ");
      _benefitsStr = widget.sport!.benefits.join(", ");
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();
    final isEdit = widget.sport != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Olahraga" : "Tambah Olahraga"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: "Nama Olahraga", border: OutlineInputBorder()),
                onChanged: (String? value) => setState(() => _name = value!),
                validator: (value) => value!.isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              const SizedBox(height: 12),
              
              // --- CHANGED: Dropdown for Category ---
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  border: OutlineInputBorder(),
                ),
                items: _categoryOptions.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _category = newValue!;
                  });
                },
                validator: (value) => value == null ? "Pilih kategori" : null,
              ),
              
              const SizedBox(height: 12),

              // --- CHANGED: Dropdown for Difficulty ---
              DropdownButtonFormField<String>(
                value: _difficulty,
                decoration: const InputDecoration(
                  labelText: "Tingkat Kesulitan",
                  border: OutlineInputBorder(),
                ),
                items: _difficultyOptions.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _difficulty = newValue!;
                  });
                },
                validator: (value) => value == null ? "Pilih tingkat kesulitan" : null,
              ),

              const SizedBox(height: 12),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: "Deskripsi Singkat", border: OutlineInputBorder(), alignLabelWithHint: true),
                maxLines: 3,
                onChanged: (value) => setState(() => _description = value!),
                validator: (value) => value!.isEmpty ? "Deskripsi tidak boleh kosong" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _history,
                decoration: const InputDecoration(labelText: "Sejarah", border: OutlineInputBorder(), alignLabelWithHint: true),
                maxLines: 3,
                onChanged: (value) => setState(() => _history = value!),
                validator: (value) => value!.isEmpty ? "Sejarah tidak boleh kosong" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _rulesStr,
                decoration: const InputDecoration(labelText: "Aturan (pisahkan dengan koma)", border: OutlineInputBorder()),
                onChanged: (value) => setState(() => _rulesStr = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _techniquesStr,
                decoration: const InputDecoration(labelText: "Teknik (pisahkan dengan koma)", border: OutlineInputBorder()),
                onChanged: (value) => setState(() => _techniquesStr = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _benefitsStr,
                decoration: const InputDecoration(labelText: "Manfaat (pisahkan dengan koma)", border: OutlineInputBorder()),
                onChanged: (value) => setState(() => _benefitsStr = value!),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final body = jsonEncode({
                        "name": _name,
                        "category": _category,
                        "difficulty": _difficulty,
                        "description": _description,
                        "history": _history,
                        "rules": _rulesStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                        "techniques": _techniquesStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                        "benefits": _benefitsStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                      });

                      String url = "$baseUrl/sportlibrary/api/create-sport-flutter/";
                      if (isEdit) {
                        url = "$baseUrl/sportlibrary/api/edit-sport-flutter/${widget.sport!.id}/";
                      }

                      try {
                        final response = await request.postJson(url, body);
                        if (context.mounted) {
                          if (response['status'] == 'success') {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil menyimpan!")));
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Gagal menyimpan: ${response['message'] ?? 'Unknown error'}"))
                            );
                          }
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }
                      }
                    }
                  },
                  child: const Text("Simpan", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}