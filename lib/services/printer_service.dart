import 'dart:typed_data';
import 'dart:io';
import 'package:printing/printing.dart';
import 'logger_service.dart';

class PrinterService {
  static String? _selectedPrinter;
  static List<Printer> _availablePrinters = [];

  static String? get selectedPrinter => _selectedPrinter;

  static Future<List<Printer>> getAvailablePrinters() async {
    try {
      await LoggerService.logInfo('Buscando impressoras disponíveis no Windows', context: 'PrinterService');
      _availablePrinters = await Printing.listPrinters();
      
      await LoggerService.logSuccess('Encontradas ${_availablePrinters.length} impressoras', context: 'PrinterService');
      
      // Log detalhado de cada impressora
      for (int i = 0; i < _availablePrinters.length; i++) {
        final printer = _availablePrinters[i];
        await LoggerService.logDebug(
          'Impressora ${i + 1}: ${printer.name} | Padrão: ${printer.isDefault}',
          context: 'PrinterService'
        );
      }
      
      return _availablePrinters;
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro ao obter impressoras: $e', context: 'PrinterService', stackTrace: stackTrace);
      return [];
    }
  }

  static Future<void> selectPrinter(String? printerName) async {
    _selectedPrinter = printerName;
    print('🖨️ Impressora selecionada no programa: $printerName');
  }

  static Future<void> refreshPrinters() async {
    await getAvailablePrinters();
  }

  static List<Printer> get availablePrinters => _availablePrinters;

  // Método de impressão usando Windows PowerShell para controle direto
  static Future<bool> printDocument({
    required String documentName,
    required Uint8List data,
    Printer? printer,
  }) async {
    try {
      await LoggerService.logInfo('Iniciando impressão via PowerShell', context: 'PrinterService');
      await LoggerService.logDebug('Tamanho do documento: ${data.length} bytes', context: 'PrinterService');
      await LoggerService.logDebug('Impressora selecionada: ${_selectedPrinter ?? 'Nenhuma'}', context: 'PrinterService');
      
      // Buscar impressora padrão do sistema
      final printers = await getAvailablePrinters();
      if (printers.isEmpty) {
        await LoggerService.logError('Nenhuma impressora encontrada no sistema', context: 'PrinterService');
        return false;
      }
      
      // Tentar encontrar impressora específica
      Printer? targetPrinter = printer;
      if (targetPrinter == null) {
        if (_selectedPrinter != null) {
          try {
            targetPrinter = printers.firstWhere((p) => p.name == _selectedPrinter);
            await LoggerService.logInfo('Usando impressora selecionada: ${targetPrinter.name}', context: 'PrinterService');
          } catch (e) {
            await LoggerService.logWarning('Impressora selecionada não encontrada: $_selectedPrinter', context: 'PrinterService');
            targetPrinter = null;
          }
        }
        
        if (targetPrinter == null) {
          targetPrinter = printers.firstWhere((p) => p.isDefault, orElse: () => printers.first);
          await LoggerService.logInfo('Usando impressora padrão: ${targetPrinter.name}', context: 'PrinterService');
        }
      }
      
      await LoggerService.logDebug('Impressora alvo: ${targetPrinter.name}', context: 'PrinterService');
      
      // Usar PowerShell para impressão direta sem interface
      return await _printViaPowerShell(documentName, data, targetPrinter);
      
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro na impressão: $e', context: 'PrinterService', stackTrace: stackTrace);
      return false;
    }
  }

  // Método principal usando PowerShell para impressão silenciosa
  static Future<bool> _printViaPowerShell(String documentName, Uint8List data, Printer printer) async {
    try {
      await LoggerService.logInfo('Iniciando impressão via PowerShell', context: 'PrinterService');
      
      // Criar arquivo temporário
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}\\${documentName}.txt');
      await tempFile.writeAsString(String.fromCharCodes(data));
      
      await LoggerService.logDebug('Arquivo temporário criado: ${tempFile.path}', context: 'PrinterService');
      
      // Comando PowerShell para impressão silenciosa
      final printerName = printer.name;
      final powerShellScript = '''
Add-Type -AssemblyName System.Drawing
\$printer = Get-WmiObject -Class Win32_Printer | Where-Object {\$_.Name -eq "$printerName"}
if (\$printer) {
  \$content = Get-Content -Path "${tempFile.path}" -Raw
  \$content | Out-Printer -Name "$printerName"
  Write-Host "Print sent to $printerName"
} else {
  Write-Host "Printer not found"
  exit 1
}
''';
      
      // Executar comando PowerShell (silencioso)
      final result = await Process.run('powershell', [
        '-WindowStyle', 'Hidden',
        '-Command',
        powerShellScript,
      ]);
      
      await LoggerService.logDebug('Exit code: ${result.exitCode}', context: 'PrinterService');
      await LoggerService.logDebug('Stdout: ${result.stdout}', context: 'PrinterService');
      await LoggerService.logDebug('Stderr: ${result.stderr}', context: 'PrinterService');
      
      // Limpar arquivo temporário
      try {
        await tempFile.delete();
        await LoggerService.logDebug('Arquivo temporário removido', context: 'PrinterService');
      } catch (e) {
        await LoggerService.logWarning('Erro ao remover arquivo temporário: $e', context: 'PrinterService');
      }
      
      if (result.exitCode == 0) {
        await LoggerService.logSuccess('Impressão via PowerShell realizada com sucesso!', context: 'PrinterService');
        return true;
      } else {
        await LoggerService.logError('Impressão via PowerShell falhou, tentando método alternativo', context: 'PrinterService');
        return await _printAlternative(documentName, data);
      }
      
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro na impressão via PowerShell: $e', context: 'PrinterService', stackTrace: stackTrace);
      return await _printAlternative(documentName, data);
    }
  }

  // Método alternativo usando Windows Copy command para impressão direta
  static Future<bool> _printAlternative(String documentName, Uint8List data) async {
    try {
      await LoggerService.logInfo('Usando método alternativo (copy command)', context: 'PrinterService');
      
      // Buscar impressora padrão
      final printers = await getAvailablePrinters();
      if (printers.isEmpty) {
        await LoggerService.logError('Nenhuma impressora encontrada', context: 'PrinterService');
        return false;
      }
      
      final targetPrinter = printers.firstWhere((p) => p.isDefault, orElse: () => printers.first);
      final printerName = targetPrinter.name;
      
      // Criar arquivo temporário
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}\\${documentName}.txt');
      await tempFile.writeAsString(String.fromCharCodes(data));
      
      await LoggerService.logDebug('Arquivo temporário criado: ${tempFile.path}', context: 'PrinterService');
      
      // Usar comando copy para enviar diretamente para impressora
      final result = await Process.run('cmd', [
        '/c',
        'copy "${tempFile.path}" "\\\\$printerName"',
      ]);
      
      await LoggerService.logDebug('Exit code: ${result.exitCode}', context: 'PrinterService');
      await LoggerService.logDebug('Stdout: ${result.stdout}', context: 'PrinterService');
      await LoggerService.logDebug('Stderr: ${result.stderr}', context: 'PrinterService');
      
      // Limpar arquivo temporário
      try {
        await tempFile.delete();
        await LoggerService.logDebug('Arquivo temporário removido', context: 'PrinterService');
      } catch (e) {
        await LoggerService.logWarning('Erro ao remover arquivo temporário: $e', context: 'PrinterService');
      }
      
      if (result.exitCode == 0) {
        await LoggerService.logSuccess('Impressão alternativa realizada com sucesso', context: 'PrinterService');
        return true;
      } else {
        await LoggerService.logError('Impressão alternativa falhou', context: 'PrinterService');
        return false;
      }
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro na impressão alternativa: $e', context: 'PrinterService', stackTrace: stackTrace);
      return false;
    }
  }

  static Future<bool> testPrint(Printer? printer) async {
    try {
      await LoggerService.logInfo('Iniciando teste de impressão', context: 'PrinterService');
      
      // Criar um documento de teste simples
      final testDocument = 'Teste de Impressão\n\nImpressora: ${_selectedPrinter ?? 'Padrão'}\n\nHC Hamburgueria PDV\n${DateTime.now()}';
      
      await LoggerService.logDebug('Documento de teste criado', context: 'PrinterService');
      
      // Buscar impressora padrão do sistema
      final printers = await getAvailablePrinters();
      if (printers.isEmpty) {
        await LoggerService.logError('Nenhuma impressora encontrada para teste', context: 'PrinterService');
        return false;
      }
      
      final defaultPrinter = printers.firstWhere((p) => p.isDefault, orElse: () => printers.first);
      
      await LoggerService.logInfo('Testando com impressora: ${defaultPrinter.name}', context: 'PrinterService');
      
      // Enviar para impressão
      final result = await Printing.directPrintPdf(
        name: 'Teste de Impressão',
        onLayout: (format) {
          return Uint8List.fromList(testDocument.codeUnits);
        },
        printer: defaultPrinter,
      );
      
      await LoggerService.logSuccess('Teste de impressão realizado: $result', context: 'PrinterService');
      return result;
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro no teste de impressão: $e', context: 'PrinterService', stackTrace: stackTrace);
      return false;
    }
  }

  // Método para obter impressora padrão automaticamente
  static Future<void> selectDefaultPrinter() async {
    try {
      final printers = await getAvailablePrinters();
      final defaultPrinter = printers.firstWhere(
        (printer) => printer.isDefault ?? false,
        orElse: () => printers.first,
      );
      _selectedPrinter = defaultPrinter.name;
      print('🖨️ Impressora padrão selecionada: ${defaultPrinter.name}');
    } catch (e) {
      print('❌ Erro ao selecionar impressora padrão: $e');
    }
  }
}
