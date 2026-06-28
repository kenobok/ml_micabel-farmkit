import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../models/note.dart';
import '../../theme/app_theme.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(
      () => setState(() => _query = _searchCtrl.text.toLowerCase().trim()),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Box<Note> get _box => Hive.box<Note>('notes');

  List<Note> _filtered(List<Note> all) {
    if (_query.isEmpty) return all;
    return all.where((n) {
      return n.title.toLowerCase().contains(_query) ||
          n.content.toLowerCase().contains(_query) ||
          (n.cropTag?.toLowerCase().contains(_query) ?? false);
    }).toList();
  }

  Future<void> _deleteNote(Note note) async {
    await note.delete();

    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);

      messenger.hideCurrentSnackBar();

      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: const Text('Note deleted'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppTheme.goldLight,
            onPressed: () async {
              await _box.put(note.id, note);
            },
          ),
        ),
      );

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          messenger.hideCurrentSnackBar();
        }
      });
    }
  }

  void _openEditor({Note? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorScreen(existingNote: note)),
    );
  }

  Widget _buildNoteCard(Note note) {
    final dateStr = DateFormat('d MMM yyyy · HH:mm').format(note.updatedAt);
    final preview = note.content.replaceAll('\n', ' ').trim();

    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text('Delete', style: TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Text('Delete note?'),
                content: Text(
                  'Are you sure you want to delete "${note.title}"?',
                  style: AppTheme.bodyMedium,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(
                      'Delete',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => _deleteNote(note),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: () => _openEditor(note: note),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        style: AppTheme.headingSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (note.cropTag != null && note.cropTag!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.mint.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.eco_outlined,
                              size: 11,
                              color: AppTheme.forest,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              note.cropTag!,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.forest,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.mid),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_outlined,
                      size: 12,
                      color: AppTheme.lightText,
                    ),
                    const SizedBox(width: 4),
                    Text(dateStr, style: AppTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📓', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('No notes yet', style: AppTheme.headingMedium),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to write your first\nfarming note or observation.',
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _emptySearch() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text('No notes match "$_query"', style: AppTheme.bodyMedium),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _searchCtrl.clear(),
            child: const Text('Clear search'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      appBar: AppBar(
        title: const Text('My Notes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppTheme.charcoal),
              decoration: InputDecoration(
                hintText: 'Search notes…',
                fillColor: Colors.white,
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppTheme.lightText,
                  size: 20,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppTheme.lightText,
                        ),
                        onPressed: _searchCtrl.clear,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (_, __, ___) {
          final all = _box.values.toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

          if (all.isEmpty) return _emptyState();

          final filtered = _filtered(all);
          if (filtered.isEmpty) return _emptySearch();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  '${filtered.length} note${filtered.length == 1 ? '' : 's'}',
                  style: AppTheme.label,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => _buildNoteCard(filtered[i]),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        tooltip: 'New note',
        child: const Icon(Icons.add),
      ),
    );
  }
}
