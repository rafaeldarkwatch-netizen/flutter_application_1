import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../services/printer_service.dart';

class PrinterSelectorDialog extends StatefulWidget {
  const PrinterSelectorDialog({super.key});

  @override
  State<PrinterSelectorDialog> createState() => _PrinterSelectorDialogState();
}

class _PrinterSelectorDialogState extends State<PrinterSelectorDialog> {
  List<Printer> _printers = [];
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

  Future<void> _testPrint(Printer printer) async {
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
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.print, color: Color(0xFFD32F2F)),
          const SizedBox(width: 8),
          const Text('Selecionar Impressora'),
          const Spacer(),
          IconButton(
            onPressed: _refreshPrinters,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar lista',
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        height: 300,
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
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: _printers.length,
                          itemBuilder: (context, index) {
                            final printer = _printers[index];
                            final isSelected = _selectedPrinter == printer.name;
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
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
                                subtitle: (printer.isDefault ?? false)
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
                                onTap: () {
                                  setState(() => _selectedPrinter = printer.name);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _selectedPrinter != null
              ? () async {
                  await PrinterService.selectPrinter(_selectedPrinter);
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Impressora selecionada com sucesso!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD32F2F),
            foregroundColor: Colors.white,
          ),
          child: const Text('Selecionar'),
        ),
      ],
    );
  }
}
