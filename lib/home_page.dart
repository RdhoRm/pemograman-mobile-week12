import 'dart:async';

import 'package:flutter/material.dart';
import 'package:week12/http_controller.dart';
import 'package:week12/user_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<UserModel> _listUser = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshData());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final users = await HttpController.getUsers();
      if (!mounted) return;
      setState(() {
        _listUser
          ..clear()
          ..addAll(users);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openFormModal({UserModel? user}) async {
    _titleController.text = user?.title ?? '';
    _descriptionController.text = user?.description ?? '';
    _isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () =>
                            _saveUser(sheetContext, setSheetState, user: user),
                  child: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(user == null ? 'Simpan' : 'Update'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveUser(
    BuildContext sheetContext,
    StateSetter setSheetState, {
    UserModel? user,
  }) async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || description.isEmpty) {
      _showMessage('Title dan description wajib diisi.');
      return;
    }

    setState(() => _isSaving = true);
    setSheetState(() => _isSaving = true);

    try {
      if (user == null) {
        await HttpController.createUser(title: title, description: description);
      } else {
        await HttpController.updateUser(
          UserModel(id: user.id, title: title, description: description),
        );
      }

      await _refreshData();
      if (!mounted || !sheetContext.mounted) return;
      Navigator.of(sheetContext).pop();
      _showMessage(
        user == null
            ? 'Data berhasil ditambahkan.'
            : 'Data berhasil diperbarui.',
      );
    } catch (error) {
      if (mounted) _showMessage('Gagal menyimpan data: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
      if (sheetContext.mounted) {
        setSheetState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete(String? id) async {
    if (id == null || id.isEmpty) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data?'),
        content: const Text('Data ini akan dihapus. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    try {
      await HttpController.deleteUser(id);
      await _refreshData();
      if (mounted) _showMessage('Data berhasil dihapus.');
    } catch (error) {
      if (mounted) _showMessage('Gagal menghapus data: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jurnal 12 - HTTP')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFormModal(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gagal memuat data:\n$_loadError',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => unawaited(_refreshData()),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (_listUser.isEmpty) {
      return const Center(child: Text('Belum ada data.'));
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        itemCount: _listUser.length,
        itemBuilder: (context, index) {
          final user = _listUser[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(user.title ?? ''),
              subtitle: Text(user.description ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    onPressed: () => _openFormModal(user: user),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: () => _confirmDelete(user.id),
                    icon: const Icon(Icons.delete),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
