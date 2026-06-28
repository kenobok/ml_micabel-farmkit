import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../data/crops_data.dart';
import '../../models/note.dart';
import '../../theme/app_theme.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.existingNote});

  /// If null, a new note is being created.
  final Note? existingNote;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleCtrl   = TextEditingController();
  final _contentCtrl = TextEditingController();
  String? _cropTag;
  bool _hasChanges = false;

  bool get _isEditing => widget.existingNote != null;

  Box<Note> get _box => Hive.box<Note>('notes');

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text   = widget.existingNote!.title;
      _contentCtrl.text = widget.existingNote!.content;
      _cropTag = widget.existingNote!.cropTag;
    }
    _titleCtrl.addListener(_markChanged);
    _contentCtrl.addListener(_markChanged);
  }

  void _markChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  // ── Save ─────────────────────────────────────────────────────
  Future<void> _save() async {
    final title   = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (title.isEmpty && content.isEmpty) {
      // Nothing to save — just go back
      Navigator.pop(context);
      return;
    }

    final now = DateTime.now();

    if (_isEditing) {
      final note = widget.existingNote!;
      note.title     = title;
      note.content   = content;
      note.cropTag   = _cropTag?.isEmpty ?? true ? null : _cropTag;
      note.updatedAt = now;
      await note.save();
    } else {
      final id = now.millisecondsSinceEpoch.toString();
      final note = Note(
        id:        id,
        title:     title,
        content:   content,
        cropTag:   _cropTag?.isEmpty ?? true ? null : _cropTag,
        createdAt: now,
        updatedAt: now,
      );
      await _box.put(id, note);
    }

    if (mounted) Navigator.pop(context);
  }

  // ── Delete ───────────────────────────────────────────────────
  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete note?'),
        content: Text(
          'This cannot be undone.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.existingNote!.delete();
      Navigator.pop(context);
    }
  }

  // ── Back — prompt if unsaved ─────────────────────────────────
  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Save changes?'),
        content: Text(
          'You have unsaved changes.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, 'discard'),
              child: const Text('Discard')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              child: const Text('Save')),
        ],
      ),
    );
    if (result == 'save') {
      await _save();
      return false; // _save already pops
    }
    return result == 'discard';
  }

  // ── Crop tag picker ──────────────────────────────────────────
  void _pickCropTag() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollCtrl) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Tag a Crop',
                            style: AppTheme.headingMedium),
                      ),
                      if (_cropTag != null)
                        TextButton(
                          onPressed: () {
                            setState(() => _cropTag = null);
                            _markChanged();
                            Navigator.pop(ctx);
                          },
                          child: const Text('Remove tag'),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: kCrops.length,
                    itemBuilder: (_, i) {
                      final crop = kCrops[i];
                      final isSelected = _cropTag == crop.name;
                      return ListTile(
                        leading: Text(crop.emoji,
                            style: const TextStyle(fontSize: 22)),
                        title: Text(crop.name,
                            style: AppTheme.headingSmall
                                .copyWith(fontSize: 14)),
                        subtitle: Text(crop.category,
                            style: AppTheme.bodySmall),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: AppTheme.forest)
                            : null,
                        tileColor: isSelected
                            ? AppTheme.mint.withOpacity(0.15)
                            : null,
                        onTap: () {
                          setState(() => _cropTag = crop.name);
                          _markChanged();
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final createdAt = _isEditing
        ? DateFormat('d MMM yyyy').format(widget.existingNote!.createdAt)
        : null;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.charcoal,
          elevation: 0,
          titleSpacing: 0,
          title: Text(
            _isEditing ? 'Edit Note' : 'New Note',
            style: AppTheme.headingSmall.copyWith(fontSize: 16),
          ),
          actions: [
            // Delete (edit mode only)
            if (_isEditing)
              IconButton(
                icon: Icon(Icons.delete_outline,
                    color: Colors.red.shade600),
                tooltip: 'Delete note',
                onPressed: _confirmDelete,
              ),
            // Save
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            const Divider(height: 1),

            // ── Crop tag strip ─────────────────────────────
            GestureDetector(
              onTap: _pickCropTag,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                color: AppTheme.cream,
                child: Row(
                  children: [
                    const Icon(Icons.eco_outlined,
                        size: 16, color: AppTheme.sage),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _cropTag ?? 'Tag a crop (optional)',
                        style: TextStyle(
                          fontSize: 13,
                          color: _cropTag != null
                              ? AppTheme.forest
                              : AppTheme.lightText,
                          fontWeight: _cropTag != null
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    Icon(
                      _cropTag != null
                          ? Icons.edit_outlined
                          : Icons.add,
                      size: 16,
                      color: AppTheme.sage,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),

            // ── Title ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _titleCtrl,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                  height: 1.3,
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Note title…',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  hintStyle: TextStyle(
                    color: AppTheme.lightText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),

            // Date info
            if (createdAt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Row(
                  children: [
                    Text(
                      'Created $createdAt',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 8),
            const Divider(indent: 16, endIndent: 16),

            // ── Content ────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: TextField(
                  controller: _contentCtrl,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.charcoal,
                    height: 1.7,
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Write your farming note here…\n\n'
                        'Ideas:\n'
                        '• Observations about your crops\n'
                        '• Weather notes\n'
                        '• Fertiliser batch details\n'
                        '• Market prices received\n'
                        '• Pest sightings\n'
                        '• Lessons for next season',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: TextStyle(
                      color: AppTheme.lightText,
                      height: 1.7,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
