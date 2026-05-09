import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class AddMahasiswa extends StatefulWidget {
  const AddMahasiswa({super.key});

  @override
  _AddMahasiswaState createState() => _AddMahasiswaState();
}

class _AddMahasiswaState extends State<AddMahasiswa> {
  final _formKey = GlobalKey<FormState>(); // Untuk validasi
  TextEditingController controllerNim = TextEditingController();
  TextEditingController controllerNama = TextEditingController();
  TextEditingController controllerAngkatan = TextEditingController();

  String? selectedJurusan;
  List<String> listJurusan = [
    "Teknik Informatika",
    "Teknologi Informasi",
    "Teknik Komputer",
  ];

  void addData() async {
    if (_formKey.currentState!.validate()) {
      final response = await http.post(
        apiUri(),
        body: {
          "nim": controllerNim.text,
          "nama": controllerNama.text,
          "jurusan": selectedJurusan,
          "angkatan": controllerAngkatan.text,
        },
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Data Berhasil Disimpan")));
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal Simpan: NIM Mungkin Sudah Ada")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tambah Mahasiswa")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: controllerNim,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                UpperCaseTextFormatter(),
              ],
              decoration: InputDecoration(labelText: "NIM"),
              validator: (value) =>
                  value!.isEmpty ? "NIM harus diisi" : null, // Validasi
            ),
            TextFormField(
              controller: controllerNama,
              decoration: InputDecoration(labelText: "Nama Mahasiswa"),
              validator: (value) => value!.isEmpty ? "Nama harus diisi" : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: selectedJurusan,
              hint: Text("Pilih Jurusan"),
              items: listJurusan
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => selectedJurusan = v),
              validator: (value) => value == null ? "Pilih jurusan" : null,
            ),
            TextFormField(
              controller: controllerAngkatan,
              decoration: InputDecoration(labelText: "Angkatan"),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              validator: (value) =>
                  value!.isEmpty ? "Angkatan harus diisi" : null,
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: addData, child: Text("Simpan Data")),
          ],
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
      composing: newValue.composing,
    );
  }
}
