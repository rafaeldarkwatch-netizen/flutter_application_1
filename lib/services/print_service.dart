import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PrintService {
  static List<Printer> _availablePrinters = [];
  static Printer? _defaultPrinter;

  /// Inicializa o serviço de impressão
  static Future<void> initialize() async {
    try {
      await _loadPrinters();
    } catch (e) {
      print('Erro ao inicializar serviço de impressão: $e');
    }
  }

  /// Carrega impressoras disponíveis
  static Future<void> _loadPrinters() async {
    try {
      _availablePrinters = await Printing.listPrinters();
      
      // Define impressora padrão (primeira da lista ou thermal)
      for (final printer in _availablePrinters) {
        if (printer.name.toLowerCase().contains('thermal') ||
            printer.name.toLowerCase().contains('epson') ||
            printer.name.toLowerCase().contains('bematech')) {
          _defaultPrinter = printer;
          break;
        }
      }
      
      // Se não encontrar thermal, usa a primeira
      _defaultPrinter ??= _availablePrinters.isNotEmpty ? _availablePrinters.first : null;
    } catch (e) {
      print('Erro ao carregar impressoras: $e');
    }
  }

  /// Lista impressoras disponíveis
  static List<Printer> get availablePrinters => _availablePrinters;
  static Printer? get defaultPrinter => _defaultPrinter;

  /// Define impressora padrão
  static void setDefaultPrinter(Printer printer) {
    _defaultPrinter = printer;
  }

  /// Imprime cupom do pedido
  static Future<bool> printOrder({
    required Map<String, dynamic> orderData,
    Printer? printer,
  }) async {
    try {
      final selectedPrinter = printer ?? _defaultPrinter;
      if (selectedPrinter == null) {
        throw Exception('Nenhuma impressora disponível');
      }

      final pdf = await _generateOrderPDF(orderData);
      
      final result = await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => pdf,
        name: 'Cupom_Pedido_${orderData['number']}',
        printer: selectedPrinter,
      );

      return result;
    } catch (e) {
      print('Erro ao imprimir pedido: $e');
      return false;
    }
  }

  /// Imprime relatório de vendas
  static Future<bool> printSalesReport({
    required List<Map<String, dynamic>> orders,
    required DateTime startDate,
    required DateTime endDate,
    Printer? printer,
  }) async {
    try {
      final selectedPrinter = printer ?? _defaultPrinter;
      if (selectedPrinter == null) {
        throw Exception('Nenhuma impressora disponível');
      }

      final pdf = await _generateSalesReportPDF(orders, startDate, endDate);
      
      final result = await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => pdf,
        name: 'Relatorio_Vendas_${DateTime.now().millisecondsSinceEpoch}',
        printer: selectedPrinter,
      );

      return result;
    } catch (e) {
      print('Erro ao imprimir relatório: $e');
      return false;
    }
  }

  /// Gera PDF do pedido
  static Future<pw.Document> _generateOrderPDF(Map<String, dynamic> orderData) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'HC HAMBURGUERIA',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Center(
                child: pw.Text(
                  'CUPOM NÃO FISCAL',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 5),

              // Informações do pedido
              pw.Text(
                'Pedido: #${orderData['number']}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              ),
              pw.Text(
                'Data/Hora: ${_formatDateTime(orderData['date'])}',
                style: pw.TextStyle(fontSize: 8),
              ),
              pw.Text(
                'Cliente: ${orderData['customerName']}',
                style: pw.TextStyle(fontSize: 8),
              ),
              if (orderData['type'] == 'Delivery') ...[
                pw.Text(
                  'Endereço: ${orderData['address'] ?? ''}',
                  style: pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'Telefone: ${orderData['phone'] ?? ''}',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ],
              pw.Divider(),
              pw.SizedBox(height: 5),

              // Itens do pedido
              pw.Text(
                'ITENS',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              ),
              pw.SizedBox(height: 3),
              ...orderData['items'].map<pw.Widget>((item) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            '${item['quantity']}x ${item['name']}',
                            style: pw.TextStyle(fontSize: 8),
                          ),
                        ),
                        pw.Text(
                          'R\$ ${item['price']}',
                          style: pw.TextStyle(fontSize: 8),
                        ),
                      ],
                    ),
                    if (item['obs'] != null && item['obs'].toString().isNotEmpty)
                      pw.Text(
                        'Obs: ${item['obs']}',
                        style: pw.TextStyle(fontSize: 6, fontStyle: pw.FontStyle.italic),
                      ),
                    pw.SizedBox(height: 2),
                  ],
                );
              }).toList(),
              pw.Divider(),
              pw.SizedBox(height: 5),

              // Totais
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Subtotal:',
                    style: pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'R\$ ${orderData['subtotal'] ?? '0.00'}',
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              if (orderData['deliveryFee'] != null && orderData['deliveryFee'] > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Taxa de entrega:',
                      style: pw.TextStyle(fontSize: 8),
                    ),
                    pw.Text(
                      'R\$ ${orderData['deliveryFee']}',
                      style: pw.TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL:',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  pw.Text(
                    'R\$ ${orderData['totalFinal']}',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 5),

              // Footer
              pw.Center(
                child: pw.Text(
                  'Obrigado pela preferência!',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Volte sempre!',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  /// Gera PDF do relatório de vendas
  static Future<pw.Document> _generateSalesReportPDF(
    List<Map<String, dynamic>> orders,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          double totalSales = 0;
          int totalOrders = orders.length;

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'RELATÓRIO DE VENDAS',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Período: ${_formatDate(startDate)} a ${_formatDate(endDate)}',
                  style: pw.TextStyle(fontSize: 12),
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Resumo
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total de Pedidos:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          totalOrders.toString(),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 5),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total de Vendas:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          'R\$ ${totalSales.toStringAsFixed(2)}',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Tabela de pedidos
              pw.Text(
                'DETALHES DOS PEDIDOS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                context: context,
                data: List<List<String>>.from([
                  ['Nº', 'Data', 'Cliente', 'Tipo', 'Total'],
                  ...orders.map((order) => [
                    order['number'].toString(),
                    _formatDateTime(order['date']),
                    order['customerName'].toString(),
                    order['type'].toString(),
                    'R\$ ${order['totalFinal']}',
                  ]).toList(),
                ]),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                border: pw.TableBorder.all(color: PdfColors.grey),
                cellAlignments: {
                  0: pw.Alignment.center,
                  1: pw.Alignment.center,
                  2: pw.Alignment.center,
                  3: pw.Alignment.center,
                  4: pw.Alignment.center,
                },
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  /// Formata data e hora
  static String _formatDateTime(dynamic dateTime) {
    if (dateTime is String) {
      final dt = DateTime.parse(dateTime);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (dateTime is DateTime) {
      return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  /// Formata apenas data
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// Testa impressão
  static Future<bool> testPrint() async {
    try {
      if (_defaultPrinter == null) {
        throw Exception('Nenhuma impressora padrão configurada');
      }

      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Text(
                'TESTE DE IMPRESSÃO\nHC HAMBURGUERIA\n\nSe você está lendo isso, a impressora está funcionando!',
                textAlign: pw.TextAlign.center,
              ),
            );
          },
        ),
      );

      final result = await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => pdf,
        name: 'Teste_Impressao',
        printer: _defaultPrinter,
      );

      return result;
    } catch (e) {
      print('Erro no teste de impressão: $e');
      return false;
    }
  }

  /// Configura impressora térmica
  static Future<void> configureThermalPrinter() async {
    try {
      await _loadPrinters();
      
      // Procura impressoras térmicas específicas
      for (final printer in _availablePrinters) {
        if (printer.name.toLowerCase().contains('thermal') ||
            printer.name.toLowerCase().contains('mp') ||
            printer.name.toLowerCase().contains('pos') ||
            printer.name.toLowerCase().contains('58mm') ||
            printer.name.toLowerCase().contains('80mm')) {
          _defaultPrinter = printer;
          break;
        }
      }
    } catch (e) {
      print('Erro ao configurar impressora térmica: $e');
    }
  }

  /// Obtém informações da impressora
  static Map<String, dynamic> getPrinterInfo() {
    if (_defaultPrinter == null) {
      return {
        'name': 'Nenhuma impressora configurada',
        'isAvailable': false,
        'isThermal': false,
      };
    }

    final name = _defaultPrinter!.name.toLowerCase();
    return {
      'name': _defaultPrinter!.name,
      'isAvailable': true,
      'isThermal': name.contains('thermal') || 
                   name.contains('mp') || 
                   name.contains('pos') || 
                   name.contains('58mm') || 
                   name.contains('80mm'),
      'url': _defaultPrinter!.url,
    };
  }
}
