import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class IngredientsScreen extends StatelessWidget {
  const IngredientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        // Carregar ingredientes na primeira vez
        if (!state.loadingIngredients && state.ingredients.isEmpty && state.ingredientsError == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<PosState>().loadIngredients();
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Ingredientes'),
            actions: [
              IconButton(
                onPressed: state.loadingIngredients ? null : state.loadIngredients,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                onPressed: () => _openIngredientDialog(context),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: _Body(state: state),
        );
      },
    );
  }

  Future<void> _openIngredientDialog(BuildContext context, {Ingredient? ingredient}) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _IngredientDialog(ingredient: ingredient),
    );
  }
}

class _Body extends StatelessWidget {
  final PosState state;

  const _Body({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.loadingIngredients) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.ingredientsError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red[400], size: 48),
            const SizedBox(height: 16),
            Text(
              'Erro ao carregar ingredientes',
              style: TextStyle(color: Colors.red[400]),
            ),
            const SizedBox(height: 8),
            Text(
              state.ingredientsError!,
              style: TextStyle(color: Colors.red[300], fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => state.loadIngredients(),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (state.ingredients.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Nenhum ingrediente cadastrado',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              'Clique no + para cadastrar',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.ingredients.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final ing = state.ingredients[i];
        return Card(
          child: ListTile(
            title: Text(ing.name),
            subtitle: const Text('Ingrediente base (sem custo)'),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToAddOn(context, ing),
                  tooltip: 'Copiar para Adicionais',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteIngredient(context, ing),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _copyToAddOn(BuildContext context, Ingredient ing) {
    showDialog(
      context: context,
      builder: (context) => _CopyToAddOnDialog(ingredient: ing),
    );
  }

  void _deleteIngredient(BuildContext context, Ingredient ing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir ingrediente'),
        content: Text('Deseja excluir "${ing.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PosState>().deleteIngredient(ing.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

class _IngredientDialog extends StatefulWidget {
  final Ingredient? ingredient;

  const _IngredientDialog({this.ingredient});

  @override
  State<_IngredientDialog> createState() => _IngredientDialogState();
}

class _IngredientDialogState extends State<_IngredientDialog> {
  final _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.ingredient?.name ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.ingredient == null ? 'Novo Ingrediente' : 'Editar Ingrediente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nome do Ingrediente',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
        ],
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
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do ingrediente.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await context.read<PosState>().saveIngredient(name: name);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar ingrediente: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _CopyToAddOnDialog extends StatefulWidget {
  final Ingredient ingredient;

  const _CopyToAddOnDialog({required this.ingredient});

  @override
  State<_CopyToAddOnDialog> createState() => _CopyToAddOnDialogState();
}

class _CopyToAddOnDialogState extends State<_CopyToAddOnDialog> {
  final _priceCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Copiar "${widget.ingredient.name}" para Adicionais'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Defina o preço para este adicional:',
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Preço (R\$)',
              border: OutlineInputBorder(),
              prefixText: 'R\$ ',
            ),
          ),
        ],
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
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Copiar'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final priceText = _priceCtrl.text.trim();

    if (priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o preço do adicional.')),
      );
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preço inválido.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await context.read<PosState>().copyIngredientToAddOn(
        ingredient: widget.ingredient,
        price: price,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copiado para Adicionais com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao copiar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
