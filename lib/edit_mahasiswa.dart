import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class EditMahasiswa extends StatefulWidget {
  final List list;
  final int index;
  const EditMahasiswa({super.key, required this.list, required this.index});

  @override
  _EditMahasiswaState createState() => _EditMahasiswaState();
}

class _EditMahasiswaState extends State<EditMahasiswa> {
  late TextEditingController controllerNim;
  late TextEditingController controllerNama;
  late TextEditingController controllerAngkatan;
  String? selectedJurusan;
  List<String> listJurusan = [
    "Teknik Informatika",
    "Teknologi Informasi",
    "Teknik Komputer",
  ];

  @override
  void initState() {
    var data = widget.list[widget.index];
    controllerNim = TextEditingController(
      text: data['nim'].toString().toUpperCase(),
    );
    controllerNama = TextEditingController(text: data['nama']);
    controllerAngkatan = TextEditingController(
      text: data['angkatan'].toString(),
    );
    selectedJurusan = data['jurusan'];
    super.initState();
  }

  void updateData() async {
    final response = await http.put(
      apiUri('api/mahasiswa/${widget.list[widget.index]['id']}'),
      body: {
        "nama": controllerNama.text,
        "jurusan": selectedJurusan,
        "angkatan": controllerAngkatan.text,
      },
    );

    if (!mounted) return;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Data Mahasiswa Berhasil Diperbarui")),
      );

      Navigator.pop(context, {
        'id': widget.list[widget.index]['id'],
        'nim': controllerNim.text,
        'nama': controllerNama.text,
        'jurusan': selectedJurusan,
        'angkatan': controllerAngkatan.text,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memperbarui data. Coba lagi.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Mahasiswa")),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          TextField(
            controller: controllerNim,
            readOnly: true,
            textCapitalization: TextCapitalization.characters,
            style: TextStyle(
              color: Colors.blueGrey,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              labelText: "NIM",
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
          ),
          TextField(
            controller: controllerNama,
            decoration: InputDecoration(labelText: "Nama"),
          ),
          DropdownButtonFormField<String>(
            initialValue: selectedJurusan,
            items: listJurusan
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => selectedJurusan = v),
            decoration: InputDecoration(labelText: "Jurusan"),
          ),
          TextField(
            controller: controllerAngkatan,
            decoration: InputDecoration(labelText: "Angkatan"),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: updateData,
            child: Text("SIMPAN PERUBAHAN"),
          ),
        ],
      ),
    );
  }
}
