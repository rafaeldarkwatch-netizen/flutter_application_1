import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LoggerService {
  static String? _logDirectory;
  static DateTime? _currentLogFileDate;
  static File? _currentLogFile;
  static final int _maxLogFiles = 7; // Manter logs por 7 dias
  
  // Inicializar o serviço de logging
  static Future<void> initialize() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      _logDirectory = '${directory.path}/logs';
      
      // Criar diretório de logs se não existir
      final logDir = Directory(_logDirectory!);
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }
      
      // Limpar logs antigos
      await _cleanOldLogs();
      
      // Criar arquivo de log atual
      await _createCurrentLogFile();
      
      print('📝 LoggerService inicializado em: $_logDirectory');
    } catch (e) {
      print('❌ Erro ao inicializar LoggerService: $e');
    }
  }
  
  // Criar arquivo de log para o dia atual
  static Future<void> _createCurrentLogFile() async {
    if (_logDirectory == null) return;
    
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final fileName = 'hc_pdv_$dateStr.log';
    
    _currentLogFile = File('$_logDirectory/$fileName');
    _currentLogFileDate = DateTime(now.year, now.month, now.day);
    
    // Criar arquivo se não existir
    if (!await _currentLogFile!.exists()) {
      await _currentLogFile!.create();
      await _writeToLog('=== INÍCIO DO LOG - ${DateTime.now().toIso8601String()} ===\n');
    }
  }
  
  // Limpar logs antigos (manter apenas os últimos 7 dias)
  static Future<void> _cleanOldLogs() async {
    if (_logDirectory == null) return;
    
    try {
      final logDir = Directory(_logDirectory!);
      final files = await logDir.list().toList();
      
      // Ordenar por data de modificação (mais antigos primeiro)
      files.sort((a, b) {
        final aStat = a.statSync();
        final bStat = b.statSync();
        return aStat.modified.compareTo(bStat.modified);
      });
      
      // Remover arquivos mais antigos que o limite
      if (files.length > _maxLogFiles) {
        for (int i = 0; i < files.length - _maxLogFiles; i++) {
          await files[i].delete();
          print('🗑️ Log antigo removido: ${files[i].path}');
        }
      }
    } catch (e) {
      print('❌ Erro ao limpar logs antigos: $e');
    }
  }
  
  // Verificar se precisa criar novo arquivo de log (mudou o dia)
  static Future<void> _checkLogFileDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (_currentLogFileDate == null || _currentLogFileDate!.isBefore(today)) {
      await _createCurrentLogFile();
    }
  }
  
  // Escrever no arquivo de log
  static Future<void> _writeToLog(String message) async {
    if (_currentLogFile == null) return;
    
    try {
      await _currentLogFile!.writeAsString('$message\n', mode: FileMode.append);
    } catch (e) {
      print('❌ Erro ao escrever no log: $e');
    }
  }
  
  // Registrar erro
  static Future<void> logError(String error, {String? context, StackTrace? stackTrace}) async {
    await _checkLogFileDate();
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? '[$context] ' : '';
    final stackTraceStr = stackTrace != null ? '\nStack Trace:\n${stackTrace.toString()}' : '';
    
    final logMessage = '[$timestamp] 🚨 $contextStr$error$stackTraceStr';
    
    // Escrever no arquivo
    await _writeToLog(logMessage);
    
    // Também imprimir no console
    print(logMessage);
  }
  
  // Registrar informação
  static Future<void> logInfo(String message, {String? context}) async {
    await _checkLogFileDate();
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? '[$context] ' : '';
    
    final logMessage = '[$timestamp] ℹ️ $contextStr$message';
    
    // Escrever no arquivo
    await _writeToLog(logMessage);
    
    // Também imprimir no console
    print(logMessage);
  }
  
  // Registrar aviso
  static Future<void> logWarning(String message, {String? context}) async {
    await _checkLogFileDate();
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? '[$context] ' : '';
    
    final logMessage = '[$timestamp] ⚠️ $contextStr$message';
    
    // Escrever no arquivo
    await _writeToLog(logMessage);
    
    // Também imprimir no console
    print(logMessage);
  }
  
  // Registrar sucesso
  static Future<void> logSuccess(String message, {String? context}) async {
    await _checkLogFileDate();
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? '[$context] ' : '';
    
    final logMessage = '[$timestamp] ✅ $contextStr$message';
    
    // Escrever no arquivo
    await _writeToLog(logMessage);
    
    // Também imprimir no console
    print(logMessage);
  }
  
  // Registrar debug
  static Future<void> logDebug(String message, {String? context}) async {
    await _checkLogFileDate();
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? '[$context] ' : '';
    
    final logMessage = '[$timestamp] 🔍 $contextStr$message';
    
    // Escrever no arquivo
    await _writeToLog(logMessage);
    
    // Também imprimir no console
    print(logMessage);
  }
  
  // Obter caminho do diretório de logs
  static String? get logDirectory => _logDirectory;
  
  // Obter lista de arquivos de log
  static Future<List<File>> getLogFiles() async {
    if (_logDirectory == null) return [];
    
    try {
      final logDir = Directory(_logDirectory!);
      final files = await logDir.list().where((entity) => entity.path.endsWith('.log')).cast<File>().toList();
      
      // Ordenar por data (mais recentes primeiro)
      files.sort((a, b) {
        final aStat = a.statSync();
        final bStat = b.statSync();
        return bStat.modified.compareTo(aStat.modified);
      });
      
      return files;
    } catch (e) {
      print('❌ Erro ao obter arquivos de log: $e');
      return [];
    }
  }
  
  // Ler conteúdo de um arquivo de log
  static Future<String> readLogFile(File logFile) async {
    try {
      if (await logFile.exists()) {
        return await logFile.readAsString();
      }
      return 'Arquivo de log não encontrado: ${logFile.path}';
    } catch (e) {
      return 'Erro ao ler arquivo de log: $e';
    }
  }
  
  // Obter estatísticas dos logs
  static Future<Map<String, dynamic>> getLogStats() async {
    if (_logDirectory == null) return {};
    
    try {
      final logDir = Directory(_logDirectory!);
      final files = await logDir.list().toList();
      
      int totalSize = 0;
      int totalFiles = files.length;
      
      for (final file in files) {
        final stat = file.statSync();
        totalSize += stat.size;
      }
      
      DateTime? lastModified;
      if (files.isNotEmpty) {
        final lastFile = files.last;
        lastModified = lastFile.statSync().modified;
      }
      
      return {
        'totalFiles': totalFiles,
        'totalSize': totalSize,
        'directory': _logDirectory,
        'lastModified': lastModified,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
