import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'add_mahasiswa.dart';
import 'detail_mahasiswa.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future<List> getData() async {
    final uri = apiUri();

    http.Response response;
    try {
      response = await http.get(uri);
    } catch (error) {
      throw Exception(
        "Gagal terhubung ke $uri.\n"
        "Pastikan backend berjalan dan dapat diakses dari browser. "
        "Jika menggunakan Flutter Web, backend juga harus mengizinkan CORS.\n"
        "Detail: $error",
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        "Server error ${response.statusCode}: ${response.reasonPhrase}\n"
        "Pastikan backend berjalan di $uri",
      );
    }

    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('application/json')) {
      throw Exception(
        "Respons bukan JSON. Content-Type: $contentType\n"
        "URL: $uri\n"
        "Body: ${response.body.substring(0, response.body.length.clamp(0, 200))}...",
      );
    }

    final decoded = json.decode(response.body);
    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map && decoded.containsKey('data')) {
      return decoded['data'] as List;
    }

    throw Exception(
      "Struktur JSON tidak terduga: ${decoded.runtimeType}. "
      "Pastikan API mengembalikan daftar mahasiswa.",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Data Mahasiswa")),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddMahasiswa()),
        ).then((_) => setState(() {})),
      ),
      body: FutureBuilder<List>(
        future: getData(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          return snapshot.hasData && snapshot.data!.isNotEmpty
              ? ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, i) {
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(snapshot.data![i]['nama'][0]),
                        ),
                        title: Text(snapshot.data![i]['nama']),
                        subtitle: Text(
                          "${snapshot.data![i]['nim']} - ${snapshot.data![i]['jurusan']}",
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailMahasiswa(list: snapshot.data!, index: i),
                          ),
                        ).then((_) => setState(() {})),
                      ),
                    );
                  },
                )
              : Center(child: Text("Belum ada data mahasiswa."));
        },
      ),
    );
  }
}
