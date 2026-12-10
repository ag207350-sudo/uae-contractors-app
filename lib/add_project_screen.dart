import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  static const List<String> _emirates = [
    'أبوظبي',
    'دبي',
    'الشارقة',
    'عجمان',
    'أم القيوين',
    'رأس الخيمة',
    'الفجيرة',
  ];

  static const List<String> _specialties = [
    'تشطيبات داخلية وديكور',
    'بناء وملاحق',
    'أصباغ وواجهات',
    'صيانة عامة وسباكة',
    'تنسيق حدائق ومسابح',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  String _selectedEmirate = _emirates.first;
  String _selectedSpecialty = _specialties.first;
  XFile? _beforeImage;
  XFile? _afterImage;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isBefore) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1400,
    );
    if (picked == null) return;
    setState(() {
      if (isBefore) {
        _beforeImage = picked;
      } else {
        _afterImage = picked;
      }
    });
  }

  Future<String?> _uploadToStorage(XFile? file, String stage) async {
    if (file == null) return null;
    final bytes = await File(file.path).readAsBytes();
    final rawExt = file.path.split('.').last.toLowerCase();
    final ext = rawExt.isEmpty || rawExt.length > 5 ? 'jpg' : rawExt;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${stage}.$ext';
    final storagePath = 'uploads/$fileName';

    await Supabase.instance.client.storage
        .from('project-images')
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/$ext',
            upsert: false,
          ),
        );

    return Supabase.instance.client.storage
        .from('project-images')
        .getPublicUrl(storagePath);
  }

  Future<void> _submitProject() async {
    if (!_formKey.currentState!.validate()) return;
    if (_beforeImage == null || _afterImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار صورة قبل التنفيذ وصورة بعد التنفيذ'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final beforeUrl = await _uploadToStorage(_beforeImage, 'before');
      final afterUrl = await _uploadToStorage(_afterImage, 'after');

      await Supabase.instance.client.from('projects').insert({
        'title': _titleController.text.trim(),
        'emirate': _selectedEmirate,
        'specialty': _selectedSpecialty,
        'description': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim(),
        'before_image_url': beforeUrl,
        'after_image_url': afterUrl,
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ المشروع: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildPickerBox({
    required String label,
    required XFile? image,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: _isSaving ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          clipBehavior: Clip.antiAlias,
          child: image != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(image.path), fit: BoxFit.cover),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 32,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const Text(
                      'اضغط للاختيار',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('إضافة مشروع مقاولات'),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المشروع',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل عنوان المشروع' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedEmirate,
              decoration: const InputDecoration(
                labelText: 'الإمارة',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: _emirates
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedEmirate = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedSpecialty,
              decoration: const InputDecoration(
                labelText: 'التخصص',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: _specialties
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedSpecialty = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم التواصل / واتساب (مثال: 971501234567)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل رقم التواصل' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'وصف الأعمال المنفذة',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'صور المشروع من الهاتف (قبل وبعد)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildPickerBox(
                  label: 'صورة قبل',
                  image: _beforeImage,
                  onTap: () => _pickImage(true),
                ),
                const SizedBox(width: 10),
                _buildPickerBox(
                  label: 'صورة بعد',
                  image: _afterImage,
                  onTap: () => _pickImage(false),
                ),
              ],
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _isSaving ? null : _submitProject,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'رفع الصور ونشر المشروع',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
