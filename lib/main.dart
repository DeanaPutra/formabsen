import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(FormAbsenApp());
}

class FormAbsenApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FormAbsenPage(),
    );
  }
}

class FormAbsenPage extends StatefulWidget {
  @override
  State<FormAbsenPage> createState() => _FormAbsenPageState();
}

class _FormAbsenPageState extends State<FormAbsenPage> {
  final namaC = TextEditingController();
  final kelasC = TextEditingController();
  final nimC = TextEditingController();
  final deviceC = TextEditingController();

  String? selectedJK;

  bool loading = false;
  String jsonResponse = "";

  Future<void> submitFormAbsen() async {
    if (namaC.text.isEmpty ||
        kelasC.text.isEmpty ||
        nimC.text.isEmpty ||
        deviceC.text.isEmpty ||
        selectedJK == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Semua form wajib diisi")));
      return;
    }

    setState(() => loading = true);

    final data = {
      "nama": namaC.text,
      "kelas": kelasC.text,
      "nim": nimC.text,
      "jenis_kelamin": selectedJK!,
      "device": deviceC.text,
    };

    try {
      final response = await http.post(
        Uri.parse(
          "https://absensi-mobile.primakarauniversity.ac.id/api/absensi",
        ),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      setState(() {
        loading = false;
        jsonResponse = response.body;
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Berhasil submit!")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal (${response.statusCode})")),
        );
      }
    } catch (e) {
      setState(() {
        loading = false;
        jsonResponse = "Error: $e";
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Terjadi error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFDEE7FF),
      body: Center(
        child: Container(
          width: 420,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                blurRadius: 14,
                color: Colors.black26,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Form Absen",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2B3A67),
                  ),
                ),
                SizedBox(height: 20),

                _label("Nama"),
                _input(namaC),

                _label("Kelas"),
                _input(kelasC),

                _label("NIM"),
                _input(nimC),

                _label("Jenis Kelamin"),
                _dropdownJK(),

                _label("Device"),
                _input(deviceC),

                SizedBox(height: 25),
                Center(
                  child: ElevatedButton(
                    onPressed: loading ? null : submitFormAbsen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF5468C2),
                      padding: EdgeInsets.symmetric(
                        horizontal: 80,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: loading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            "Submit",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                  ),
                ),

                SizedBox(height: 25),
                Text(
                  "Response JSON:",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2B3A67),
                  ),
                ),
                SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFFEFF2FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFBDC7F0)),
                  ),
                  child: Text(
                    jsonResponse.isEmpty
                        ? "Belum ada response..."
                        : jsonResponse,
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: Color(0xFF2B3A67),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        filled: true,
        fillColor: Color(0xFFF4F6FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF9BA7D9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF5468C2), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _dropdownJK() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Color(0xFFF4F6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF9BA7D9)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedJK,
          hint: Text("Pilih jenis kelamin"),
          isExpanded: true,
          items: ["Laki-Laki", "Perempuan"].map((value) {
            return DropdownMenuItem(value: value, child: Text(value));
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedJK = value;
            });
          },
        ),
      ),
    );
  }
}
