import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'edit_mahasiswa.dart';
import 'home.dart';

class DetailMahasiswa extends StatefulWidget {
  final List list;
  final int index;
  const DetailMahasiswa({super.key, required this.list, required this.index});

  @override
  _DetailMahasiswaState createState() => _DetailMahasiswaState();
}

class _DetailMahasiswaState extends State<DetailMahasiswa> {
  // Fungsi Hapus Data (Delete) sesuai spesifikasi poin 4
  void deleteData() async {
    await http.delete(
      apiUri('api/mahasiswa/${widget.list[widget.index]['id']}'),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Data Mahasiswa Berhasil Dihapus")));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Home()),
      (route) => false,
    );
  }

  // Dialog Konfirmasi sesuai spesifikasi poin 4
  void confirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text("Yakin ingin menghapus data ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("BATAL"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteData();
            },
            child: Text("YA, HAPUS", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var data = widget.list[widget.index];
    return Scaffold(
      appBar: AppBar(title: Text("Detail Mahasiswa")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "NIM: ${data['nim']}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Divider(),
                Text("Nama: ${data['nama']}", style: TextStyle(fontSize: 16)),
                Text(
                  "Jurusan: ${data['jurusan']}",
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  "Angkatan: ${data['angkatan']}",
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditMahasiswa(
                                list: widget.list,
                                index: widget.index,
                              ),
                            ),
                          );

                          if (updated != null &&
                              updated is Map<String, dynamic>) {
                            setState(() {
                              widget.list[widget.index] = updated;
                            });
                          }
                        },
                        child: Text("EDIT"),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () => confirm(),
                        child: Text("HAPUS"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
