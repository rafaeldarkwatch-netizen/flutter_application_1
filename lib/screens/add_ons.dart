import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class AddOnsScreen extends StatelessWidget {
  const AddOnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        // Carregar adicionais na primeira vez
        if (!state.loadingAddOns && state.addOns.isEmpty && state.addOnsError == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<PosState>().loadAddOns();
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Adicionais'),
            actions: [
              IconButton(
                onPressed: state.loadingAddOns ? null : state.loadAddOns,
                icon: const Icon(Icons.refresh),
                tooltip: 'Atualizar adicionais',
              ),
              IconButton(
                onPressed: () => _openAddOnEditor(context),
                icon: const Icon(Icons.add),
                tooltip: 'Novo adicional',
              ),
            ],
          ),
          body: _Body(state: state),
        );
      },
    );
  }

  void _openAddOnEditor(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddOnDialog(),
    );
  }
}

class _Body extends StatelessWidget {
  final PosState state;

  const _Body({required this.state});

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
            SizedBox(height: 16),
            Text(
              'Nenhum adicional cadastrado',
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
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'R\$ ${addOn.price.toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.green[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _editAddOn(context, addOn);
                } else if (value == 'delete') {
                  _deleteAddOn(context, addOn);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Excluir', style: TextStyle(color: Colors.red)),
                    ],
                  ),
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
      builder: (context) => _AddOnDialog(existingAddOn: addOn),
    );
  }

  void _deleteAddOn(BuildContext context, AddOn addOn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Adicional'),
        content: Text('Deseja excluir "${addOn.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PosState>().deleteAddOn(addOn.id);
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

class _AddOnDialog extends StatefulWidget {
  final AddOn? existingAddOn;

  const _AddOnDialog({this.existingAddOn});

  @override
  State<_AddOnDialog> createState() => _AddOnDialogState();
}

class _AddOnDialogState extends State<_AddOnDialog> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingAddOn != null) {
      _nameController.text = widget.existingAddOn!.name;
      _priceController.text = widget.existingAddOn!.price.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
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
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nome do Adicional',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _priceController,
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
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do adicional')),
      );
      return;
    }

    if (priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o preço do adicional')),
      );
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preço inválido')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      if (widget.existingAddOn == null) {
        await context.read<PosState>().saveAddOn(name: name, price: price);
      } else {
        // Para editar, precisaríamos de um método updateAddOn
        // Por enquanto, apenas salva como novo
        await context.read<PosState>().saveAddOn(name: name, price: price);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicional salvo com sucesso!')),
      );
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
