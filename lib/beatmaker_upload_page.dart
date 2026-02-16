import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class BeatmakerUploadPage extends StatefulWidget {
  const BeatmakerUploadPage({super.key});

  @override
  State<BeatmakerUploadPage> createState() => _BeatmakerUploadPageState();
}

class _BeatmakerUploadPageState extends State<BeatmakerUploadPage> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bpmController = TextEditingController();
  final _keyController = TextEditingController();
  final _mp3PriceController = TextEditingController();
  final _wavPriceController = TextEditingController();
  final _stemsPriceController = TextEditingController();

  String? _selectedGenre;
  File? _imageFile;
  Uint8List? _imageBytes;

  PlatformFile? _mp3File;
  PlatformFile? _wavFile;
  PlatformFile? _stemsFile;

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _bpmController.dispose();
    _keyController.dispose();
    _mp3PriceController.dispose();
    _wavPriceController.dispose();
    _stemsPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickAudioFile(void Function(PlatformFile) onFilePicked) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      withData: kIsWeb, // Only load bytes into memory on web
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        onFilePicked(result.files.single);
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        if (!kIsWeb) {
          _imageFile = File(image.path);
        } else {
          _imageFile = null;
        }
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    _bpmController.clear();
    _keyController.clear();
    _mp3PriceController.clear();
    _wavPriceController.clear();
    _stemsPriceController.clear();
    setState(() {
      _selectedGenre = null;
      _imageFile = null;
      _imageBytes = null;
      _mp3File = null;
      _wavFile = null;
      _stemsFile = null;
    });
  }

  Future<String> _uploadFile(String beatId, String folder, String fileName, {Uint8List? bytes, String? path}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");

    final storagePath = 'beats/${user.uid}/$beatId/$folder/$fileName';
    final ref = FirebaseStorage.instance.ref().child(storagePath);

    UploadTask uploadTask;
    if (kIsWeb) {
      if (bytes == null) throw Exception("File bytes are missing for web upload.");
      uploadTask = ref.putData(bytes);
    } else {
      if (path == null) throw Exception("File path is missing for mobile upload.");
      uploadTask = ref.putFile(File(path));
    }

    final snapshot = await uploadTask.whenComplete(() => {});
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> _submitBeat() async {
    if (!_formKey.currentState!.validate()) return;

    if (_mp3File == null && _wavFile == null && _stemsFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir au moins un fichier audio.')),
      );
      return;
    }
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir une image de couverture.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Vous devez être connecté pour uploader un beat.");

      final beatId = const Uuid().v4();

      final imageUrl = await _uploadFile(beatId, 'cover', 'cover.jpg', bytes: _imageBytes, path: _imageFile?.path);

      String? mp3Url;
      if (_mp3File != null) {
        mp3Url = await _uploadFile(beatId, 'audio', _mp3File!.name, bytes: _mp3File!.bytes, path: _mp3File!.path);
      }

      String? wavUrl;
      if (_wavFile != null) {
        wavUrl = await _uploadFile(beatId, 'audio', _wavFile!.name, bytes: _wavFile!.bytes, path: _wavFile!.path);
      }

      String? stemsUrl;
      if (_stemsFile != null) {
        stemsUrl = await _uploadFile(beatId, 'audio', _stemsFile!.name, bytes: _stemsFile!.bytes, path: _stemsFile!.path);
      }

      final beatData = {
        'id': beatId,
        'beatmakerId': user.uid,
        'beatmakerName': user.displayName ?? 'Beatmaker Anonyme',
        'title': _titleController.text,
        'description': _descriptionController.text,
        'genre': _selectedGenre,
        'bpm': int.tryParse(_bpmController.text),
        'key': _keyController.text,
        'imageUrl': imageUrl,
        'mp3Url': mp3Url,
        'wavUrl': wavUrl,
        'stemsUrl': stemsUrl,
        'mp3Price': double.tryParse(_mp3PriceController.text),
        'wavPrice': double.tryParse(_wavPriceController.text),
        'stemsPrice': double.tryParse(_stemsPriceController.text),
        'createdAt': FieldValue.serverTimestamp(),
      };
      
      beatData.removeWhere((key, value) => value == null);

      await FirebaseFirestore.instance.collection('beats').doc(beatId).set(beatData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Beat mis en vente avec succès!')),
      );
      _resetForm();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Une erreur est survenue: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        centerTitle: true,
        title: const Text('Uploader un Beat',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImagePicker(context),
                  const SizedBox(height: 24),
                  _buildTextField(label: 'Titre *', controller: _titleController),
                  const SizedBox(height: 16),
                  _buildTextField(
                      label: 'Description',
                      controller: _descriptionController,
                      maxLines: 3),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildGenreDropdown(theme)),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _buildTextField(
                              label: 'BPM *',
                              controller: _bpmController,
                              keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(label: 'Tonalité', controller: _keyController),
                  const SizedBox(height: 24),
                  _buildLeaseSection(
                    theme: theme,
                    title: 'Lease MP3',
                    file: _mp3File,
                    onTap: () =>
                        _pickAudioFile((file) => setState(() => _mp3File = file)),
                    priceController: _mp3PriceController,
                    priceLabel: 'Prix MP3 (€)',
                  ),
                  const SizedBox(height: 24),
                  _buildLeaseSection(
                    theme: theme,
                    title: 'Lease WAV',
                    file: _wavFile,
                    onTap: () =>
                        _pickAudioFile((file) => setState(() => _wavFile = file)),
                    priceController: _wavPriceController,
                    priceLabel: 'Prix WAV (€)',
                  ),
                  const SizedBox(height: 24),
                  _buildLeaseSection(
                    theme: theme,
                    title: 'Pistes Séparées (Stems)',
                    file: _stemsFile,
                    onTap: () =>
                        _pickAudioFile((file) => setState(() => _stemsFile = file)),
                    priceController: _stemsPriceController,
                    priceLabel: 'Prix Stems (€)',
                  ),
                  const SizedBox(height: 32),
                  _buildSubmitButton(theme),
                ],
              ),
            ),
          ),
           if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImagePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Image de couverture *',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: _imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                  )
                : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined,
                              color: Colors.white70, size: 40),
                          SizedBox(height: 8),
                          Text('Choisir une image',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
          ),
        ),
        const SizedBox(height: 4),
        const Text('Format carré recommandé',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildLeaseSection({
    required ThemeData theme,
    required String title,
    required PlatformFile? file,
    required VoidCallback onTap,
    required TextEditingController priceController,
    required String priceLabel,
  }) {
    bool isFileProvided = file != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.audiotrack_outlined, color: Colors.white70),
          label: Text(file?.name ?? 'Choisir un fichier',
              style: const TextStyle(color: Colors.white70)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.white24),
            minimumSize: const Size(double.infinity, 50),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: isFileProvided ? '$priceLabel *' : priceLabel,
          controller: priceController,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (isFileProvided && (value == null || value.isEmpty)) {
              return 'Un prix est requis';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade900,
      ),
      validator: validator ??
          (value) {
            if (label.endsWith('*') && (value == null || value.isEmpty)) {
              return 'Ce champ est obligatoire';
            }
            return null;
          },
    );
  }

  Widget _buildGenreDropdown(ThemeData theme) {
    final genres = ['Trap', 'Drill', 'Boom Bap', 'R&B', 'Pop', 'Afro'];
    return DropdownButtonFormField<String>(
      value: _selectedGenre,
      hint: const Text('Sélectionner'),
      decoration: InputDecoration(
        labelText: 'Genre *',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade900,
      ),
      items: genres.map((String genre) {
        return DropdownMenuItem<String>(
          value: genre,
          child: Text(genre),
        );
      }).toList(),
      onChanged: (newValue) {
        setState(() {
          _selectedGenre = newValue;
        });
      },
      validator: (value) => value == null ? 'Ce champ est obligatoire' : null,
    );
  }

  Widget _buildSubmitButton(ThemeData theme) {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitBeat,
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: _isLoading
          ? const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            )
          : const Text(
              'METTRE EN VENTE',
              style: TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
    );
  }
}
