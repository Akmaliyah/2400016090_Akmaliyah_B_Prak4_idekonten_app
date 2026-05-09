import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Ide Konten',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const DashboardPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 215, 204, 228),
      appBar: AppBar(
        title: const Text(
          "Dashboard Ide Konten",
          style: TextStyle(color: Color.fromARGB(255, 16, 16, 17)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Aplikasi Katalog Ide v1.0"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Icon(Icons.info_outline),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FormIdePage()),
                );
              },
              child: const Text("Tambah Ide Baru"),
            ),

            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReferensiTrenPage(),
                  ),
                );
              },
              child: const Text("Lihat Referensi Tren"),
            ),
          ],
        ),
      ),
    );
  }
}

class FormIdePage extends StatefulWidget {
  const FormIdePage({super.key});

  @override
  State<FormIdePage> createState() => _FormIdePageState();
}

class _FormIdePageState extends State<FormIdePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _platformController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Input Ide Konten")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(
                  labelText: "Judul Konten",
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Judul konten tidak boleh kosong!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _platformController,
                decoration: const InputDecoration(
                  labelText: "Platform (contoh: TikTok/Instagram)",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Platform harus diisi!";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Ide ditambahkan (Simulasi)"),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 104, 116, 245),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    "Simpan Ide",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReferensiTrenPage extends StatefulWidget {
  const ReferensiTrenPage({super.key});

  @override
  State<ReferensiTrenPage> createState() => _ReferensiTrenPageState();
}

class _ReferensiTrenPageState extends State<ReferensiTrenPage> {
  Future<List<dynamic>> fetchIdeDariAPI() async {
    const String urlMockApi =
        'https://69fea12b8c70b15fa3ca981e.mockapi.io/ide_konten';
    final response = await http.get(Uri.parse(urlMockApi));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal memuat data dari API");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Referensi dari MockAPI")),
      body: FutureBuilder<List<dynamic>>(
        future: fetchIdeDariAPI(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada ide konten di API."));
          } else {
            final dataIde = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: dataIde.length,
              itemBuilder: (context, index) {
                final item = dataIde[index];

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  color: Colors.indigo.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.video_library,
                        color: Color.fromARGB(255, 104, 116, 245),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      item['judul'] ?? 'Tanpa Judul',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          "Platform: ${item['platform'] ?? '-'}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          "Skrip: ${item['skripsingkat'] ?? '-'}",
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.black45,
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
