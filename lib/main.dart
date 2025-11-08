import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:html' as html; // khusus web
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const CaesarCipherApp());

class CaesarCipherApp extends StatelessWidget {
  const CaesarCipherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caesar Cipher Lengkap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeTabs(),
    );
  }
}

class HomeTabs extends StatelessWidget {
  const HomeTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          title: const Text('🔐 Caesar Cipher', style: TextStyle(color: Colors.white)),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.message), text: "Pesan Teks"),
              Tab(icon: Icon(Icons.insert_drive_file), text: "File Dokumen"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PesanTeksTab(),
            FileDokumenTab(),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// 🔹 ALGORITMA CAESAR CIPHER
// ===========================================================
String caesarEncrypt(String text, int shift) {
  shift = shift % 26;
  return String.fromCharCodes(text.codeUnits.map((c) {
    if (c >= 65 && c <= 90) {
      return 65 + ((c - 65 + shift) % 26);
    } else if (c >= 97 && c <= 122) {
      return 97 + ((c - 97 + shift) % 26);
    } else {
      return c;
    }
  }));
}

String caesarDecrypt(String text, int shift) {
  shift = shift % 26;
  return String.fromCharCodes(text.codeUnits.map((c) {
    if (c >= 65 && c <= 90) {
      return 65 + ((c - 65 - shift + 26) % 26);
    } else if (c >= 97 && c <= 122) {
      return 97 + ((c - 97 - shift + 26) % 26);
    } else {
      return c;
    }
  }));
}

// ===========================================================
// 🔹 TAB 1: PESAN TEKS
// ===========================================================
class PesanTeksTab extends StatefulWidget {
  const PesanTeksTab({super.key});

  @override
  State<PesanTeksTab> createState() => _PesanTeksTabState();
}

class _PesanTeksTabState extends State<PesanTeksTab> {
  final TextEditingController _controller = TextEditingController();
  double _shift = 3;
  String _result = "";
  String _original = "";

  void _encrypt() {
    setState(() {
      _original = _controller.text;
      _result = caesarEncrypt(_controller.text, _shift.toInt());
    });
  }

  void _decrypt() {
    setState(() {
      _result = caesarDecrypt(_result, _shift.toInt());
    });
  }

  Future<void> _shareViaWhatsApp() async {
    if (_result.isEmpty) return;

    final text = "🔐 *Pesan Caesar Cipher:*\n\n$_result\n\n"
        "Teks Asli: ${_original.isEmpty ? '(Belum ada)' : _original}";
    final encodedText = Uri.encodeComponent(text);

    // ✅ Web dan mobile sama-sama bisa
    final url = "https://wa.me/?text=$encodedText";
    html.window.open(url, "_blank");
  }

  Future<void> _shareViaEmail() async {
    if (_result.isEmpty) return;

    final subject = Uri.encodeComponent("Pesan Caesar Cipher");
    final body = Uri.encodeComponent(
        "🔐 Hasil Enkripsi/Dekripsi:\n\n$_result\n\nTeks Asli: ${_original.isEmpty ? '(Belum ada)' : _original}");

    final gmailUrl =
        "https://mail.google.com/mail/?view=cm&fs=1&to=&su=$subject&body=$body";
    html.window.open(gmailUrl, "_blank");
  }

  Future<void> _saveToFile() async {
    if (_result.isEmpty) return;

    final content = "Teks Asli: $_original\nHasil Enkripsi/Dekripsi: $_result";
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'hasil_caesar_cipher.txt')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  void _reset() {
    setState(() {
      _controller.clear();
      _result = "";
      _original = "";
      _shift = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(children: [
          const Text("Masukkan Pesan:", style: TextStyle(fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Tulis teks di sini...",
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Text("Perpindahan:"),
            Expanded(
              child: Slider(
                value: _shift,
                min: 1,
                max: 25,
                divisions: 24,
                label: _shift.toInt().toString(),
                onChanged: (v) => setState(() => _shift = v),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton.icon(
                onPressed: _encrypt,
                icon: const Icon(Icons.lock),
                label: const Text("Enkripsi"),
              ),
              OutlinedButton.icon(
                onPressed: _decrypt,
                icon: const Icon(Icons.lock_open),
                label: const Text("Dekripsi"),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Align(
              alignment: Alignment.centerLeft,
              child:
                  Text("Hasil:", style: TextStyle(fontWeight: FontWeight.bold))),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(_result.isEmpty ? "-" : _result),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _shareViaWhatsApp,
                icon: const Icon(Icons.share),
                label: const Text("Kirim WA"),
              ),
              ElevatedButton.icon(
                onPressed: _shareViaEmail,
                icon: const Icon(Icons.email),
                label: const Text("Kirim Email"),
              ),
              ElevatedButton.icon(
                onPressed: _saveToFile,
                icon: const Icon(Icons.download),
                label: const Text("Simpan File"),
              ),
              OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text("Reset"),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

// ===========================================================
// 🔹 TAB 2: FILE DOKUMEN
// ===========================================================
class FileDokumenTab extends StatefulWidget {
  const FileDokumenTab({super.key});

  @override
  State<FileDokumenTab> createState() => _FileDokumenTabState();
}

class _FileDokumenTabState extends State<FileDokumenTab> {
  String _fileContent = "";
  String _result = "";
  String? _fileName;
  double _shift = 3;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: true,
    );

    if (result != null) {
      String content = '';
      Uint8List? fileBytes = result.files.single.bytes;
      if (fileBytes != null) content = utf8.decode(fileBytes);

      setState(() {
        _fileName = result.files.single.name;
        _fileContent = content;
      });
    }
  }

  void _encrypt() {
    setState(() {
      _result = caesarEncrypt(_fileContent, _shift.toInt());
    });
  }

  void _decrypt() {
    setState(() {
      _result = caesarDecrypt(_result, _shift.toInt());
    });
  }

  Future<void> _saveFile() async {
    if (_result.isEmpty) return;

    final bytes = utf8.encode(_result);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'hasil_file.txt')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(children: [
          Row(children: [
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.upload_file),
              label: const Text("Pilih File .txt"),
            ),
            const SizedBox(width: 8),
            Expanded(
                child: Text(_fileName ?? "Belum ada file dipilih",
                    overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: TextEditingController(text: _fileContent),
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: "Isi File",
            ),
            readOnly: true,
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Text("Perpindahan:"),
            Expanded(
              child: Slider(
                value: _shift,
                min: 1,
                max: 25,
                divisions: 24,
                label: _shift.toInt().toString(),
                onChanged: (v) => setState(() => _shift = v),
              ),
            ),
          ]),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _encrypt,
                icon: const Icon(Icons.lock),
                label: const Text("Enkripsi"),
              ),
              OutlinedButton.icon(
                onPressed: _decrypt,
                icon: const Icon(Icons.lock_open),
                label: const Text("Dekripsi"),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Align(
              alignment: Alignment.centerLeft,
              child:
                  Text("Hasil:", style: TextStyle(fontWeight: FontWeight.bold))),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10)),
            child: Text(_result.isEmpty ? "-" : _result),
          ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: _saveFile,
            icon: const Icon(Icons.download),
            label: const Text("Simpan ke File"),
          ),
        ]),
      ),
    );
  }
}
