import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        // Carregar categorias na primeira vez
        if (!state.loadingCategories && state.categories.isEmpty && state.categoriesError == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<PosState>().loadCategories();
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Categorias'),
            actions: [
              IconButton(
                onPressed: state.loadingCategories ? null : state.loadCategories,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                onPressed: () => _openCategoryDialog(context),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: _Body(state: state),
        );
      },
    );
  }

  Future<void> _openCategoryDialog(BuildContext context, {Category? category}) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _CategoryDialog(category: category),
    );
  }
}

class _Body extends StatelessWidget {
  final PosState state;

  const _Body({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.loadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.categoriesError != null) {
      return Center(child: Text(state.categoriesError!));
    }

    if (state.categories.isEmpty) {
      return const Center(child: Text('Nenhuma categoria cadastrada.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.categories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final cat = state.categories[i];
        return Card(
          child: ListTile(
            title: Text(cat.name),
            trailing: IconButton(
              tooltip: 'Excluir',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Excluir categoria'),
                    content: Text('Deseja excluir "${cat.name}"?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Excluir'),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await context.read<PosState>().deleteCategory(cat.id);
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final Category? category;

  const _CategoryDialog({required this.category});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.category?.name ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome da categoria.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await context.read<PosState>().saveCategory(name: name);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Nova categoria' : 'Editar categoria'),
      content: TextField(
        controller: _nameCtrl,
        decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }
}
