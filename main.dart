import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const PhotoKingApp());

class PhotoKingApp extends StatelessWidget {
  const PhotoKingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFC857);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Photo King',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101014),
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const EditorHome(),
    );
  }
}

class EditorHome extends StatefulWidget {
  const EditorHome({super.key});

  @override
  State<EditorHome> createState() => _EditorHomeState();
}

class _EditorHomeState extends State<EditorHome> {
  Uint8List? originalBytes;
  Uint8List? previewBytes;
  String selectedFilter = 'Original';
  bool busy = false;
  String? savedPath;

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      originalBytes = bytes;
      previewBytes = bytes;
      selectedFilter = 'Original';
      savedPath = null;
    });
  }

  Future<void> applyFilter(String filter) async {
    if (originalBytes == null || busy) return;
    setState(() => busy = true);
    try {
      final decoded = img.decodeImage(originalBytes!);
      if (decoded == null) throw Exception('Could not read this image.');
      img.Image edited = img.copyResize(decoded, width: decoded.width);
      if (filter == 'B&W') {
        edited = img.grayscale(edited);
      } else if (filter == 'Sepia') {
        edited = img.sepia(edited);
      } else if (filter == 'Warm') {
        edited = img.adjustColor(edited, saturation: 1.12, brightness: 1.04);
        edited = img.colorOffset(edited, red: 8, green: 3, blue: -5);
      } else if (filter == 'Cool') {
        edited = img.colorOffset(edited, red: -5, green: 1, blue: 10);
      }
      final encoded = img.encodeJpg(edited, quality: 92);
      setState(() {
        previewBytes = Uint8List.fromList(encoded);
        selectedFilter = filter;
        savedPath = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Edit failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> saveImage() async {
    if (previewBytes == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/photo_king_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(previewBytes!);
    setState(() => savedPath = file.path);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edited photo saved in app storage.')),
      );
    }
  }

  void resetImage() {
    if (originalBytes == null) return;
    setState(() {
      previewBytes = originalBytes;
      selectedFilter = 'Original';
      savedPath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Original', 'B&W', 'Sepia', 'Warm', 'Cool'];
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.diamond_outlined, color: Color(0xFFFFC857)),
            SizedBox(width: 9),
            Text('PHOTO KING', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          ],
        ),
        actions: [
          TextButton(onPressed: resetImage, child: const Text('RESET')),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1B22),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF38333A)),
                ),
                child: previewBytes == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 68, color: Color(0xFFFFC857)),
                          SizedBox(height: 14),
                          Text('Your creativity starts here', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('Choose a photo to start editing', style: TextStyle(color: Colors.white60)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: Image.memory(previewBytes!, fit: BoxFit.contain),
                      ),
              ),
            ),
            if (busy) const LinearProgressIndicator(minHeight: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('QUICK FILTERS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const Spacer(),
                  Text(selectedFilter, style: const TextStyle(color: Color(0xFFFFC857))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final f = filters[index];
                  return ChoiceChip(
                    label: Text(f),
                    selected: selectedFilter == f,
                    onSelected: previewBytes == null ? null : (_) => applyFilter(f),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('OPEN PHOTO'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: previewBytes == null ? null : saveImage,
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('SAVE EDIT'),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                savedPath == null ? 'AI tools • Coming in the next version' : 'Saved: ${savedPath!.split('/').last}',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
