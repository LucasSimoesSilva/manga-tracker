import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/manga.dart';
import '../services/cover_service.dart';

class EditMangaDialog extends StatefulWidget {
  final Manga manga;
  final Future<void> Function({
    required Manga manga,
    required String title,
    required String coverUrl,
    required String type,
    required String status,
    required int currentChapter,
    required int totalChapters,
    required String? readingUrl,
    required bool isCompleted,
  })
  onSave;

  const EditMangaDialog({super.key, required this.manga, required this.onSave});

  @override
  State<EditMangaDialog> createState() => _EditMangaDialogState();
}

class _EditMangaDialogState extends State<EditMangaDialog> {
  late TextEditingController _titleController;
  late TextEditingController _currentController;
  late TextEditingController _totalController;
  late TextEditingController _urlController;
  late String _type;
  late String _status;
  late bool _isCompleted;
  Uint8List? _newCoverBytes;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.manga.title);
    _currentController = TextEditingController(
      text: widget.manga.currentChapter.toString(),
    );
    _totalController = TextEditingController(
      text: widget.manga.totalChapters.toString(),
    );
    _urlController = TextEditingController(text: widget.manga.readingUrl ?? '');
    _type = ['Manga', 'Manhwa', 'Manhua'].contains(widget.manga.type)
        ? widget.manga.type
        : 'Manga';
    _status = ['ongoing', 'completed', 'hiatus'].contains(widget.manga.status)
        ? widget.manga.status
        : 'ongoing';
    _isCompleted = widget.manga.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Manga'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () async {
                final bytes = await CoverService.pickAndCompressCover();
                if (bytes != null) setState(() => _newCoverBytes = bytes);
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _newCoverBytes != null
                        ? Image.memory(
                            _newCoverBytes!,
                            width: 90,
                            height: 130,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            widget.manga.coverUrl,
                            width: 90,
                            height: 130,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 90,
                              height: 130,
                              color: Colors.grey,
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Manga', child: Text('Manga')),
                      DropdownMenuItem(value: 'Manhwa', child: Text('Manhwa')),
                      DropdownMenuItem(value: 'Manhua', child: Text('Manhua')),
                    ],
                    onChanged: (v) => setState(() => _type = v!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ongoing',
                        child: Text('Ongoing'),
                      ),
                      DropdownMenuItem(
                        value: 'completed',
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem(value: 'hiatus', child: Text('Hiatus')),
                    ],
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _currentController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Current Ch.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _totalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total Ch.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Reading Link',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Completed'),
              value: _isCompleted,
              onChanged: (v) => setState(() => _isCompleted = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: _isSaving
              ? null
              : () async {
                  setState(() => _isSaving = true);
                  try {
                    String finalCoverUrl = widget.manga.coverUrl;
                    if (_newCoverBytes != null) {
                      finalCoverUrl = await CoverService.uploadCover(
                        mangaId: widget.manga.id,
                        bytes: _newCoverBytes!,
                      );
                    }

                    await widget.onSave(
                      manga: widget.manga,
                      title: _titleController.text.trim().isEmpty
                          ? widget.manga.title
                          : _titleController.text.trim(),
                      coverUrl: finalCoverUrl,
                      type: _type,
                      status: _status,
                      currentChapter:
                          int.tryParse(_currentController.text) ??
                          widget.manga.currentChapter,
                      totalChapters:
                          int.tryParse(_totalController.text) ??
                          widget.manga.totalChapters,
                      readingUrl: _urlController.text.trim().isEmpty
                          ? null
                          : _urlController.text.trim(),
                      isCompleted: _isCompleted,
                    );

                    if (context.mounted) Navigator.pop(context);
                  } finally {
                    if (mounted) setState(() => _isSaving = false);
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.black,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
