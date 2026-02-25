import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/pos_state.dart';
import '../services/printer_service.dart';

class AdminPrinterScreen extends StatefulWidget {
  const AdminPrinterScreen({super.key});

  @override
  State<AdminPrinterScreen> createState() => _AdminPrinterScreenState();
}

class _AdminPrinterScreenState extends State<AdminPrinterScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Impressora & Caixa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFD32F2F),
        foregroundColor: Colors.white,
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(
              icon: Icon(Icons.print),
              text: 'Impressora',
            ),
            Tab(
              icon: Icon(Icons.point_of_sale),
              text: 'Fluxo de Caixa',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _PrinterTab(),
          _CashFlowTab(),
        ],
      ),
    );
  }
}

class _PrinterTab extends StatefulWidget {
  const _PrinterTab({super.key});

  @override
  State<_PrinterTab> createState() => _PrinterTabState();
}

class _PrinterTabState extends State<_PrinterTab> {
  List<dynamic> _printers = [];
  bool _isLoading = true;
  String? _selectedPrinter;

  @override
  void initState() {
    super.initState();
    _loadPrinters();
  }

  Future<void> _loadPrinters() async {
    setState(() => _isLoading = true);
    
    try {
      final printers = await PrinterService.getAvailablePrinters();
      setState(() {
        _printers = printers;
        _selectedPrinter = PrinterService.selectedPrinter;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar impressoras: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _refreshPrinters() async {
    await PrinterService.refreshPrinters();
    await _loadPrinters();
  }

  Future<void> _testPrint(dynamic printer) async {
    try {
      final success = await PrinterService.testPrint(printer);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Teste de impressão enviado!' : 'Falha no teste de impressão'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro no teste: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.print, color: Color(0xFFD32F2F)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Configuração de Impressora',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _refreshPrinters,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar lista',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Lista de impressoras
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _printers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.print_disabled, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'Nenhuma impressora encontrada',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Verifique se há impressoras instaladas',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _printers.length,
                        itemBuilder: (context, index) {
                          final printer = _printers[index];
                          final isSelected = _selectedPrinter == printer.name;
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: Icon(
                                Icons.print,
                                color: isSelected ? const Color(0xFFD32F2F) : Colors.grey,
                              ),
                              title: Text(
                                printer.name,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? const Color(0xFFD32F2F) : null,
                                ),
                              ),
                              subtitle: printer.isDefault ?? false
                                  ? const Text(
                                      'Impressora padrão',
                                      style: TextStyle(
                                        color: Color(0xFFD32F2F),
                                        fontSize: 12,
                                      ),
                                    )
                                  : null,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSelected)
                                    const Icon(Icons.check_circle, color: Colors.green),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () => _testPrint(printer),
                                    icon: const Icon(Icons.play_arrow),
                                    tooltip: 'Testar impressão',
                                  ),
                                ],
                              ),
                              selected: isSelected,
                              selectedTileColor: const Color(0xFFD32F2F).withOpacity(0.1),
                              onTap: () async {
                                await PrinterService.selectPrinter(printer.name);
                                setState(() => _selectedPrinter = printer.name);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Impressora selecionada com sucesso!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _CashFlowTab extends StatefulWidget {
  const _CashFlowTab({super.key});

  @override
  State<_CashFlowTab> createState() => _CashFlowTabState();
}

class _CashFlowTabState extends State<_CashFlowTab> {
  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabeçalho
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.point_of_sale, color: Color(0xFFD32F2F)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Fluxo de Caixa',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Color(0xFFD32F2F),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _refreshCashFlow(context),
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Atualizar dados',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Cards de Resumo
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    // Card de Vendas do Dia
                    _buildSummaryCard(
                      title: 'Vendas do Dia',
                      value: 'R\$ ${state.cart.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity)).toStringAsFixed(2)}',
                      icon: Icons.trending_up,
                      color: Colors.green,
                    ),
                    
                    // Card de Total de Itens
                    _buildSummaryCard(
                      title: 'Total de Itens',
                      value: '${state.cart.length}',
                      icon: Icons.shopping_cart,
                      color: Colors.blue,
                    ),
                    
                    // Card de Ticket Médio
                    _buildSummaryCard(
                      title: 'Ticket Médio',
                      value: state.cart.isEmpty ? 'R\$ 0,00' : 'R\$ ${(state.cart.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity)) / state.cart.length).toStringAsFixed(2)}',
                      icon: Icons.receipt_long,
                      color: Colors.orange,
                    ),
                    
                    // Card de Status
                    _buildSummaryCard(
                      title: 'Status do Caixa',
                      value: state.cart.isEmpty ? 'Fechado' : 'Aberto',
                      icon: Icons.account_balance,
                      color: state.cart.isEmpty ? Colors.grey : Colors.green,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Lista de Pedidos Recentes
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pedidos Recentes',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFFD32F2F),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.cart.isEmpty)
                      const Center(
                        child: Column(
                          children: [
                            Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'Nenhum pedido no carrinho',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    else
                      ...state.cart.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD32F2F).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Qty: ${item.quantity}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'R\$ ${(item.product.price * item.quantity).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFFD32F2F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _refreshCashFlow(BuildContext context) {
    context.read<PosState>().loadProducts();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dados do fluxo de caixa atualizados!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
