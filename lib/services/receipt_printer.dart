import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models.dart';
import 'logger_service.dart';

enum _CopyType { normal, cozinha, motoboy }

class ReceiptPrinter {
  static final _currency = NumberFormat.simpleCurrency(locale: 'pt_BR');

  // Margem assimétrica: direita maior para centralizar na ELGIN i8
  static final _format = PdfPageFormat.roll80.copyWith(
    marginLeft: 4 * PdfPageFormat.mm,
    marginRight: 10 * PdfPageFormat.mm,
    marginTop: 4 * PdfPageFormat.mm,
    marginBottom: 4 * PdfPageFormat.mm,
  );

  static pw.MemoryImage? _logoImage;
  static pw.Font? _fontRegular;
  static pw.Font? _fontBold;
  static pw.Font? _fontItalic;

  /// Carrega logo e fontes uma única vez
  static Future<void> _loadAssets() async {
    if (_fontRegular != null) return;
    try {
      _fontRegular = await PdfGoogleFonts.nunitoSansRegular();
      _fontBold = await PdfGoogleFonts.nunitoSansBold();
      _fontItalic = await PdfGoogleFonts.nunitoSansItalic();
    } catch (e) {
      await LoggerService.logWarning('Fonte Google nao carregada, usando padrao: $e', context: 'ReceiptPrinter');
    }
    try {
      final data = await rootBundle.load('assets/logo.png');
      _logoImage = pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      await LoggerService.logWarning('Logo nao encontrado: $e', context: 'ReceiptPrinter');
    }
  }

  /// Retorna o theme com a fonte bonita
  static pw.TextStyle _style({double fontSize = 9, bool bold = false, bool italic = false, PdfColor? color}) {
    pw.Font? font;
    if (bold && _fontBold != null) {
      font = _fontBold;
    } else if (italic && _fontItalic != null) {
      font = _fontItalic;
    } else if (_fontRegular != null) {
      font = _fontRegular;
    }

    return pw.TextStyle(
      font: font,
      fontBold: _fontBold,
      fontItalic: _fontItalic,
      fontSize: fontSize,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      fontStyle: italic ? pw.FontStyle.italic : pw.FontStyle.normal,
      color: color,
    );
  }

  /// Imprime o pedido. Para ENTREGA imprime 2 vias (Cozinha + Motoboy).
  static Future<bool> printOrder(OrderDraft order) async {
    try {
      await _loadAssets();
      final printer = await _findPrinter();
      if (printer == null) return false;

      if (order.type == OrderType.entrega) {
        await LoggerService.logInfo('Pedido ENTREGA: imprimindo 2 vias (Cozinha + Motoboy)', context: 'ReceiptPrinter');

        final r1 = await _printCopy(order, _CopyType.cozinha, printer);
        await Future.delayed(const Duration(milliseconds: 800));
        final r2 = await _printCopy(order, _CopyType.motoboy, printer);

        return r1 && r2;
      } else {
        return await _printCopy(order, _CopyType.normal, printer);
      }
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro ao imprimir comanda: $e', context: 'ReceiptPrinter', stackTrace: stackTrace);
      return false;
    }
  }

  /// Busca a impressora ELGIN i8 ou a padrão do sistema
  static Future<Printer?> _findPrinter() async {
    final printers = await Printing.listPrinters();
    if (printers.isEmpty) {
      await LoggerService.logError('Nenhuma impressora encontrada', context: 'ReceiptPrinter');
      return null;
    }

    try {
      return printers.firstWhere((p) => p.name.toUpperCase().contains('ELGIN'));
    } catch (_) {
      try {
        return printers.firstWhere((p) => p.isDefault);
      } catch (_) {
        return printers.first;
      }
    }
  }

  /// Imprime uma via do pedido
  static Future<bool> _printCopy(OrderDraft order, _CopyType copyType, Printer printer) async {
    final doc = pw.Document();
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt);
    final orderNumber = '#${order.orderId ?? '000'}';
    final orderTypeLabel = order.type == OrderType.entrega ? 'ENTREGA' : 'BALCAO';

    // Label da via
    String copyLabel;
    switch (copyType) {
      case _CopyType.cozinha:
        copyLabel = '*** VIA COZINHA ***';
        break;
      case _CopyType.motoboy:
        copyLabel = '*** VIA MOTOBOY ***';
        break;
      case _CopyType.normal:
        copyLabel = '';
        break;
    }

    // Construir widgets dos itens
    final itemWidgets = _buildItemWidgets(order, copyType);

    // Construir widgets dos totais (maior na via motoboy)
    final totalWidgets = _buildTotalWidgets(order, copyType);

    doc.addPage(
      pw.Page(
        pageFormat: _format,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              // --- LABEL DA VIA ---
              if (copyLabel.isNotEmpty) ...[
                pw.Center(child: pw.Text(copyLabel, style: _style(fontSize: 12, bold: true))),
                pw.SizedBox(height: 5),
              ],

              // --- LOGO + CABEÇALHO ---
              if (_logoImage != null) ...[
                pw.Center(child: pw.Image(_logoImage!, width: 80, height: 80)),
                pw.SizedBox(height: 2),
              ],
              pw.Center(child: pw.Text('HC HAMBURGUERIA', style: _style(fontSize: 13, bold: true))),
              pw.Center(child: pw.Text('Desde 2019', style: _style(fontSize: 7))),
              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text('Pedido $orderNumber', style: _style(fontSize: 11, bold: true))),
              pw.Center(child: pw.Text(formattedDate, style: _style(fontSize: 8))),
              pw.SizedBox(height: 6),

              // --- TIPO DE PEDIDO (Tarja) ---
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 1.5),
                  color: PdfColors.grey300,
                ),
                child: pw.Center(
                  child: pw.Text(orderTypeLabel, style: _style(fontSize: 13, bold: true)),
                ),
              ),
              pw.SizedBox(height: 5),

              // --- DADOS DO CLIENTE ---
              pw.Text('Cliente: ${order.customerName}', style: _style(fontSize: 9, bold: true)),

              // MOTOBOY: endereço grande e em destaque
              if (copyType == _CopyType.motoboy && order.address != null && order.address!.isNotEmpty) ...[
                pw.SizedBox(height: 5),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(6),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1),
                    color: PdfColors.grey200,
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('ENDERECO DE ENTREGA:', style: _style(fontSize: 8, bold: true)),
                      pw.SizedBox(height: 3),
                      pw.Text(order.address!, style: _style(fontSize: 12, bold: true)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text('WhatsApp Loja: (17) 99644-0292', style: _style(fontSize: 8)),
              ],

              // NORMAL: endereço normal
              if (copyType == _CopyType.normal && order.address != null && order.address!.isNotEmpty)
                pw.Text('End: ${order.address}', style: _style(fontSize: 9)),

              // COZINHA: sem endereço

              pw.SizedBox(height: 5),
              pw.Divider(borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 5),

              // --- ITENS DO PEDIDO (não mostra na via motoboy) ---
              if (copyType != _CopyType.motoboy) ...[
                ...itemWidgets,
                pw.Divider(borderStyle: pw.BorderStyle.dashed),
                pw.SizedBox(height: 3),
              ],

              // --- TOTAIS ---
              ...totalWidgets,

              // --- FORMA DE PAGAMENTO ---
              pw.SizedBox(height: 4),
              if (copyType == _CopyType.motoboy) ...[
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 6),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1.5),
                    color: PdfColors.grey300,
                  ),
                  child: pw.Center(
                    child: pw.Text('PGTO: ${order.paymentMethod.toUpperCase()}', style: _style(fontSize: 12, bold: true)),
                  ),
                ),
              ] else ...[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Pagamento:', style: _style(fontSize: 9)),
                    pw.Text(order.paymentMethod, style: _style(fontSize: 9, bold: true)),
                  ],
                ),
              ],

              pw.SizedBox(height: 8),
              pw.Divider(borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 8),

              // --- RODAPÉ ---
              if (copyType == _CopyType.motoboy) ...[
                pw.Center(child: pw.Text('Entregar no endereco acima', style: _style(fontSize: 10, bold: true))),
                pw.SizedBox(height: 3),
                pw.Center(child: pw.Text('Obrigado!', style: _style(fontSize: 9))),
              ] else if (copyType == _CopyType.cozinha) ...[
                pw.Center(child: pw.Text('VIA DA COZINHA', style: _style(fontSize: 9, bold: true))),
              ] else ...[
                pw.Center(child: pw.Text('Obrigado pela preferencia!', style: _style(fontSize: 9, bold: true))),
                pw.SizedBox(height: 3),
                pw.Center(child: pw.Text('Siga-nos: @hc_hamburgueria', style: _style(fontSize: 7))),
                pw.Center(child: pw.Text('WhatsApp: (17) 99644-0292', style: _style(fontSize: 7))),
              ],
              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text('HC Hamburgueria - Desde 2019', style: _style(fontSize: 6, color: PdfColors.grey600))),
            ],
          );
        },
      ),
    );

    final copyName = copyType == _CopyType.cozinha
        ? 'Cozinha'
        : copyType == _CopyType.motoboy
            ? 'Motoboy'
            : 'Comanda';

    await LoggerService.logInfo('Imprimindo via $copyName na: ${printer.name}', context: 'ReceiptPrinter');

    final result = await Printing.directPrintPdf(
      printer: printer,
      onLayout: (PdfPageFormat f) => doc.save(),
      name: '${copyName}_$orderNumber',
    );

    if (result) {
      await LoggerService.logSuccess('Via $copyName impressa!', context: 'ReceiptPrinter');
    } else {
      await LoggerService.logError('Falha ao imprimir via $copyName', context: 'ReceiptPrinter');
    }

    return result;
  }

  /// Constrói os widgets de itens do pedido
  static List<pw.Widget> _buildItemWidgets(OrderDraft order, _CopyType copyType) {
    final List<pw.Widget> widgets = [];

    for (final item in order.items) {
      final itemTotal = item.product.price * item.quantity;

      // Linha principal: quantidade + nome + preço
      widgets.add(
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(
                '${item.quantity}x ${item.product.name}',
                style: _style(fontSize: 10, bold: true),
              ),
            ),
            pw.Text(_currency.format(itemTotal), style: _style(fontSize: 10, bold: true)),
          ],
        ),
      );

      // Ponto da carne
      if (item.meatPoint != null && item.meatPoint!.isNotEmpty) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12, top: 2),
            child: pw.Text('> Ponto: ${item.meatPoint}', style: _style(fontSize: 8)),
          ),
        );
      }

      // Ingredientes removidos
      if (item.selectedIngredients.isNotEmpty) {
        for (final ing in item.selectedIngredients) {
          widgets.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, top: 1),
              child: pw.Text('- Sem ${ing.name}', style: _style(fontSize: 8)),
            ),
          );
        }
      }

      // Adicionais com preço
      if (item.selectedAddOns.isNotEmpty) {
        for (final addOn in item.selectedAddOns) {
          widgets.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, top: 1),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('+ ${addOn.name}', style: _style(fontSize: 8)),
                  pw.Text(_currency.format(addOn.price), style: _style(fontSize: 8)),
                ],
              ),
            ),
          );
        }
      }

      // Observação em itálico
      if (item.notes != null && item.notes!.isNotEmpty) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12, top: 2),
            child: pw.Text('Obs: ${item.notes}', style: _style(fontSize: 8, italic: true)),
          ),
        );
      }

      // Desconto 10%
      if (item.discountPercent > 0) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12, top: 2),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('*** DESCONTO ${item.discountPercent.toStringAsFixed(0)}% ***', style: _style(fontSize: 8, bold: true)),
                pw.Text('-${_currency.format(item.discountValue)}', style: _style(fontSize: 8, bold: true)),
              ],
            ),
          ),
        );
      }

      widgets.add(pw.SizedBox(height: 5));
    }

    return widgets;
  }

  /// Constrói os widgets de totais
  static List<pw.Widget> _buildTotalWidgets(OrderDraft order, _CopyType copyType) {
    final List<pw.Widget> widgets = [];
    final bool isMotoboy = copyType == _CopyType.motoboy;

    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Subtotal', style: _style(fontSize: 9)),
          pw.Text(_currency.format(order.subtotal), style: _style(fontSize: 9)),
        ],
      ),
    );

    if (order.deliveryCost > 0) {
      widgets.add(
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Taxa de Entrega', style: _style(fontSize: 9)),
            pw.Text(_currency.format(order.deliveryCost), style: _style(fontSize: 9)),
          ],
        ),
      );
    }

    widgets.add(pw.SizedBox(height: 4));

    // TOTAL maior no motoboy
    final totalFontSize = isMotoboy ? 16.0 : 13.0;
    widgets.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('TOTAL', style: _style(fontSize: totalFontSize, bold: true)),
          pw.Text(_currency.format(order.total), style: _style(fontSize: totalFontSize, bold: true)),
        ],
      ),
    );

    return widgets;
  }
}
