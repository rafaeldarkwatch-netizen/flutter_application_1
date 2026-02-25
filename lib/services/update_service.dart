import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'logger_service.dart';

class UpdateService {
  // Configure aqui seu repositório GitHub
  static const String _owner = 'rafaeldarkwatch-netizen'; // Substitua pelo seu username do GitHub
  static const String _repo = 'flutter_application_1'; // Nome do repositório
  static const String _currentVersion = '1.0.0'; // Versão atual do app

  /// Verifica se há atualização disponível
  static Future<bool> checkForUpdate() async {
    try {
      await LoggerService.logInfo('Verificando atualizações...', context: 'UpdateService');
      
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$_owner/$_repo/releases/latest'),
        headers: {'Accept': 'application/vnd.github.v3+json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final release = jsonDecode(response.body);
        final latestVersion = release['tag_name'] as String;
        
        // Remove 'v' se existir (ex: 'v1.0.1' -> '1.0.1')
        final cleanVersion = latestVersion.startsWith('v') 
            ? latestVersion.substring(1) 
            : latestVersion;
        
        await LoggerService.logInfo('Versão atual: $_currentVersion, Latest: $cleanVersion', context: 'UpdateService');
        
        return await _isNewerVersion(cleanVersion, _currentVersion);
      } else {
        await LoggerService.logError('GitHub API error: ${response.statusCode}', context: 'UpdateService');
        return false;
      }
    } catch (e) {
      await LoggerService.logError('Erro ao verificar atualização: $e', context: 'UpdateService');
      return false;
    }
  }

  /// Baixa o instalador mais recente
  static Future<String?> downloadUpdate() async {
    try {
      await LoggerService.logInfo('Baixando atualização...', context: 'UpdateService');
      
      // Pega informações do release mais recente
      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$_owner/$_repo/releases/latest'),
        headers: {'Accept': 'application/vnd.github.v3+json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        await LoggerService.logError('Erro ao buscar release: ${response.statusCode}', context: 'UpdateService');
        return null;
      }

      final release = jsonDecode(response.body);
      final assets = release['assets'] as List;
      
      // Procura pelo arquivo do instalador
      String? downloadUrl;
      String? fileName;
      
      for (final asset in assets) {
        final name = asset['name'] as String;
        if (name.contains('Setup') && name.endsWith('.exe')) {
          downloadUrl = asset['browser_download_url'] as String;
          fileName = name;
          break;
        }
      }

      if (downloadUrl == null || fileName == null) {
        await LoggerService.logError('Instalador não encontrado no release', context: 'UpdateService');
        return null;
      }

      // Baixa o arquivo
      final downloadResponse = await http.get(Uri.parse(downloadUrl))
          .timeout(const Duration(minutes: 5));

      if (downloadResponse.statusCode != 200) {
        await LoggerService.logError('Erro no download: ${downloadResponse.statusCode}', context: 'UpdateService');
        return null;
      }

      // Salva na pasta de downloads
      final tempDir = await getDownloadsDirectory();
      if (tempDir == null) {
        await LoggerService.logError('Não foi possível acessar pasta de downloads', context: 'UpdateService');
        return null;
      }

      final filePath = '${tempDir.path}\\$fileName';
      final file = File(filePath);
      await file.writeAsBytes(downloadResponse.bodyBytes);

      await LoggerService.logSuccess('Download concluído: $filePath', context: 'UpdateService');
      return filePath;
    } catch (e) {
      await LoggerService.logError('Erro no download: $e', context: 'UpdateService');
      return null;
    }
  }

  /// Compara versões (ex: 1.0.1 > 1.0.0)
  static Future<bool> _isNewerVersion(String latest, String current) async {
    try {
      final latestParts = latest.split('.').map(int.parse).toList();
      final currentParts = current.split('.').map(int.parse).toList();
      
      // Garante que ambas as versões tenham 3 partes (major.minor.patch)
      while (latestParts.length < 3) latestParts.add(0);
      while (currentParts.length < 3) currentParts.add(0);
      
      for (int i = 0; i < 3; i++) {
        if (latestParts[i] > currentParts[i]) return true;
        if (latestParts[i] < currentParts[i]) return false;
      }
      return false;
    } catch (e) {
      await LoggerService.logError('Erro ao comparar versões: $e', context: 'UpdateService');
      return false;
    }
  }

  /// Mostra diálogo de atualização
  static Future<void> showUpdateDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // Usuário precisa clicar em um botão
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.system_update, color: Color(0xFFD32F2F)),
              SizedBox(width: 8),
              Text('Nova Versão Disponível'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Uma nova versão do HC Hamburgueria PDV está disponível.',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'Deseja baixar e instalar a atualização agora?',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 12),
              Text(
                'O aplicativo será fechado durante a instalação.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Agora não'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performUpdate(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
              ),
              child: const Text('Atualizar Agora'),
            ),
          ],
        );
      },
    );
  }

  /// Executa o processo de atualização
  static Future<void> _performUpdate(BuildContext context) async {
    // Mostra diálogo de progresso
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('Baixando atualização...'),
          ],
        ),
      ),
    );

    try {
      final installerPath = await downloadUpdate();
      
      // Fecha o diálogo de progresso
      Navigator.of(context).pop();
      
      if (installerPath != null) {
        // Pergunta se quer executar o instalador
        final shouldInstall = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Download Concluído'),
            content: Text('Instalador baixado:\n$installerPath\n\nExecutar agora?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Instalar'),
              ),
            ],
          ),
        );

        if (shouldInstall == true) {
          // Executa o instalador e fecha o app
          await Process.run(installerPath, []);
          exit(0);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Falha ao baixar a atualização'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Fecha o diálogo de progresso se ainda estiver aberto
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro na atualização: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
