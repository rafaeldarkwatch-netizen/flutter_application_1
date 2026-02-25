import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final deliveryFeeCtrl = TextEditingController();
  String selectedStatus = 'Aberto';

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    deliveryFeeCtrl.text = state.deliveryFee.toString();
    selectedStatus = state.isStoreOpen ? 'Aberto' : 'Fechado';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Configurações', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red[600],
            foregroundColor: Colors.white,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // System Status
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status do Sistema',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              state.isSupabaseConnected ? Icons.cloud_done : Icons.cloud_off,
                              color: state.isSupabaseConnected ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              state.isSupabaseConnected ? 'Online' : 'Offline',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: state.isSupabaseConnected ? Colors.green : Colors.orange,
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => state.toggleSupabaseConnection(),
                              icon: Icon(
                                state.isSupabaseConnected ? Icons.cloud_off : Icons.cloud_sync,
                              ),
                              label: Text(
                                state.isSupabaseConnected ? 'Desconectar' : 'Conectar',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: state.isSupabaseConnected ? Colors.orange : Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'URL Supabase: ${state.supabaseConfig['url'] ?? 'Não configurado'}',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${state.supabaseConfig['status'] ?? 'Desconhecido'}',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Store Settings
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Configurações da Loja',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: deliveryFeeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Taxa de Entrega (R\$)',
                            border: OutlineInputBorder(),
                            prefixText: 'R\$ ',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status da Loja',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Aberto', 'Fechado']
                              .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                              .toList(),
                          onChanged: (value) => setState(() => selectedStatus = value!),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final fee = double.tryParse(deliveryFeeCtrl.text) ?? 0;
                              final isOpen = selectedStatus == 'Aberto';
                              state.updateStoreSettings(deliveryFee: fee, isOpen: isOpen);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Configurações salvas com sucesso!')),
                              );
                            },
                            icon: const Icon(Icons.save),
                            label: const Text('Salvar Configurações'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Add-ons Management
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Adicionais',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.red),
                              onPressed: () => _showAddAddOnDialog(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...state.addOns.map((addOn) => ListTile(
                          leading: const Icon(Icons.add_circle, color: Colors.red),
                          title: Text(addOn.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'R\$ ${addOn.price.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[600],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteAddOn(context, addOn),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // System Actions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ações do Sistema',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _backupData(context),
                                icon: const Icon(Icons.backup),
                                label: const Text('Backup Dados'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _restoreData(context),
                                icon: const Icon(Icons.restore),
                                label: const Text('Restaurar Dados'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _clearAllData(context),
                            icon: const Icon(Icons.delete_forever),
                            label: const Text('Limpar Todos os Dados'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddAddOnDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Novo Adicional'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nome do Adicional *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Preço *',
                  border: OutlineInputBorder(),
                  prefixText: 'R\$ ',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text;
              final price = double.tryParse(priceCtrl.text);

              if (name.isEmpty || price == null) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Preencha todos os campos')),
                );
                return;
              }

              final newAddOn = AddOn(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                price: price,
              );

              context.read<AppState>().addAddOn(newAddOn);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(content: Text('Adicional adicionado com sucesso!')),
              );
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _deleteAddOn(BuildContext context, AddOn addOn) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir o adicional "${addOn.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppState>().deleteAddOn(addOn.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(content: Text('Adicional excluído com sucesso!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _backupData(BuildContext context) {
    context.read<AppState>().backupData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup realizado com sucesso!')),
    );
  }

  void _restoreData(BuildContext context) {
    context.read<AppState>().restoreData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dados restaurados com sucesso!')),
    );
  }

  void _clearAllData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Limpeza'),
        content: const Text('ATENÇÃO: Esta ação irá apagar TODOS os dados do sistema (produtos, pedidos, etc). Deseja continuar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppState>().clearAllData();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(content: Text('Todos os dados foram limpos!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Limpar Tudo'),
          ),
        ],
      ),
    );
  }
}
