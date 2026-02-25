import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class IngredientsAddOnsScreen extends StatefulWidget {
  const IngredientsAddOnsScreen({super.key});

  @override
  State<IngredientsAddOnsScreen> createState() => _IngredientsAddOnsScreenState();
}

class _IngredientsAddOnsScreenState extends State<IngredientsAddOnsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Carregar dados na primeira vez
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<PosState>().loadIngredients();
    context.read<PosState>().loadAddOns();
  }

  void _showAddDialog(BuildContext context) {
    if (_tabController.index == 0) {
      // Aba de Ingredientes
      showDialog(
        context: context,
        builder: (context) => _IngredientDialog(),
      );
    } else {
      // Aba de Adicionais
      showDialog(
        context: context,
        builder: (context) => _AddOnDialog(),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Ingredientes & Adicionais'),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(
                  icon: Icon(Icons.restaurant_menu),
                  text: 'Ingredientes',
                ),
                Tab(
                  icon: Icon(Icons.add_circle),
                  text: 'Adicionais',
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => _loadData(),
                icon: const Icon(Icons.refresh),
                tooltip: 'Atualizar tudo',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddDialog(context),
            backgroundColor: Colors.white,
            child: Icon(
              _tabController.index == 0 ? Icons.restaurant_menu : Icons.add_circle,
              color: Colors.black,
            ),
            tooltip: _tabController.index == 0 ? 'Adicionar Ingrediente' : 'Adicional',
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _IngredientsTab(state: state),
              _AddOnsTab(state: state),
            ],
          ),
        );
      },
    );
  }
}

class _IngredientsTab extends StatelessWidget {
  final PosState state;

  const _IngredientsTab({required this.state});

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
            const SizedBox(height: 16),
            const Text(
              'Nenhum ingrediente cadastrado',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use o botão + para cadastrar',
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
        final ingredient = state.ingredients[i];
        return Card(
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green[100],
              child: Icon(Icons.restaurant_menu, color: Colors.green[800]),
            ),
            title: Text(
              ingredient.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Ingrediente base (sem custo)',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.blue),
                  onPressed: () => _copyToAddOn(context, ingredient),
                  tooltip: 'Copiar para Adicionais',
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => _editIngredient(context, ingredient),
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteIngredient(context, ingredient),
                  tooltip: 'Excluir',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _copyToAddOn(BuildContext context, Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (dialogContext) => _CopyToAddOnDialog(ingredient: ingredient),
    );
  }

  void _editIngredient(BuildContext context, Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (dialogContext) => _IngredientDialog(ingredient: ingredient),
    );
  }

  void _deleteIngredient(BuildContext context, Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir Ingrediente'),
        content: Text('Deseja excluir "${ingredient.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PosState>().deleteIngredient(ingredient.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

class _AddOnsTab extends StatelessWidget {
  final PosState state;

  const _AddOnsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.loadingAddOns) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.addOnsError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red[400], size: 48),
            const SizedBox(height: 16),
            Text(
              'Erro ao carregar adicionais',
              style: TextStyle(color: Colors.red[400]),
            ),
            const SizedBox(height: 8),
            Text(
              state.addOnsError!,
              style: TextStyle(color: Colors.red[300], fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => state.loadAddOns(),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (state.addOns.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Nenhum adicional cadastrado',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use o botão + para cadastrar',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.addOns.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final addOn = state.addOns[i];
        return Card(
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange[100],
              child: Icon(Icons.add_circle, color: Colors.orange[800]),
            ),
            title: Text(
              addOn.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'R\$ ${addOn.price.toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.green[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => _editAddOn(context, addOn),
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteAddOn(context, addOn),
                  tooltip: 'Excluir',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _editAddOn(BuildContext context, AddOn addOn) {
    showDialog(
      context: context,
      builder: (dialogContext) => _AddOnDialog(existingAddOn: addOn),
    );
  }

  void _deleteAddOn(BuildContext context, AddOn addOn) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir Adicional'),
        content: Text('Deseja excluir "${addOn.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PosState>().deleteAddOn(addOn.id);
              Navigator.pop(dialogContext);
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

class _AddOnDialog extends StatefulWidget {
  final AddOn? existingAddOn;

  const _AddOnDialog({this.existingAddOn});

  @override
  State<_AddOnDialog> createState() => _AddOnDialogState();
}

class _AddOnDialogState extends State<_AddOnDialog> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingAddOn != null) {
      _nameCtrl.text = widget.existingAddOn!.name;
      _priceCtrl.text = widget.existingAddOn!.price.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingAddOn == null ? 'Novo Adicional' : 'Editar Adicional'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nome do Adicional',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _priceCtrl,
            decoration: InputDecoration(
              labelText: 'Preço (R\$)',
              border: OutlineInputBorder(),
              prefixText: 'R\$ ',
            ),
            keyboardType: TextInputType.number,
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
    final priceText = _priceCtrl.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do adicional.')),
      );
      return;
    }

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
      await context.read<PosState>().saveAddOn(name: name, price: price);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar adicional: $e')),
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
