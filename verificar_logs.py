import os
import json
from datetime import datetime, timedelta

def verificar_logs():
    """Verifica os logs do sistema HC Hamburgueria PDV"""
    
    # Caminhos possíveis para logs no Windows
    possible_paths = [
        os.path.expanduser("~/AppData/logs"),
        os.path.expanduser("~\\AppData\\logs"),
        os.path.expanduser("~\\Documents\\logs"),
        os.path.join(os.path.expanduser("~"), "Documents", "logs"),
        os.path.join(os.path.expanduser("~"), "AppData", "logs"),
    ]
    
    log_dir = None
    for path in possible_paths:
        if os.path.exists(path):
            log_dir = path
            break
    
    if not log_dir:
        print("❌ Diretório de logs não encontrado:")
        print("\nPossíveis locais no Windows:")
        for i, path in enumerate(possible_paths, 1):
            print(f"   {i}. {path}")
        print("\nDicas:")
        print("   1. Execute: flutter pub get")
        print("   2. Execute: flutter run")
        print("   3. Verifique se o diretório foi criado")
        return
    
    print(f"📁 Diretório de logs: {log_dir}")
    print("=" * 50)
    
    # Listar arquivos de log
    log_files = []
    try:
        files = os.listdir(log_dir)
        for file in files:
            if file.endswith('.log'):
                file_path = os.path.join(log_dir, file)
                stat = os.stat(file_path)
                log_files.append({
                    'nome': file,
                    'caminho': file_path,
                    'tamanho': stat.st_size,
                    'modificado': datetime.fromtimestamp(stat.st_mtime),
                    'criado': datetime.fromtimestamp(stat.st_ctime)
                })
    except Exception as e:
        print(f"❌ Erro ao listar arquivos: {e}")
        return
    
    if not log_files:
        print("❌ Nenhum arquivo de log encontrado")
        return
    
    # Ordenar por data de modificação (mais recentes primeiro)
    log_files.sort(key=lambda x: x['modificado'], reverse=True)
    
    print(f"📋 Encontrados {len(log_files)} arquivos de log:")
    print("-" * 50)
    
    for i, log_file in enumerate(log_files, 1):
        print(f"{i}. {log_file['nome']}")
        print(f"   📅 Tamanho: {log_file['tamanho']:,} bytes")
        print(f"   🕐 Modificado: {log_file['modificado'].strftime('%d/%m/%Y %H:%M:%S')}")
        print(f"   📁 Criado: {log_file['criado'].strftime('%d/%m/%Y %H:%M:%S')}")
        print()
    
    # Mostrar logs mais recentes
    print("=" * 50)
    print("📄 ÚLTIMOS LOGS (últimas 24 horas):")
    print("-" * 50)
    
    cutoff_time = datetime.now() - timedelta(hours=24)
    
    for log_file in log_files:
        if log_file['modificado'] > cutoff_time:
            print(f"\n📂 Arquivo: {log_file['nome']}")
            print("-" * 30)
            
            try:
                with open(log_file['caminho'], 'r', encoding='utf-8') as f:
                    lines = f.readlines()
                    
                    # Filtrar logs das últimas 24 horas
                    recent_lines = []
                    for line in lines:
                        if any(emoji in line for emoji in ['🚨', '❌', '⚠️', '✅', '🔍']):
                            recent_lines.append(line.strip())
                    
                    # Mostrar apenas os últimos 10 logs de erro
                    if recent_lines:
                        print(f"   📊 {len(recent_lines)} erros/avisos encontrados")
                        print("   " + "-" * 20)
                        for line in recent_lines[-10:]:
                            print(f"   {line}")
                    else:
                        print("   ✅ Nenhum erro encontrado nas últimas 24 horas")
                        
            except Exception as e:
                print(f"   ❌ Erro ao ler arquivo: {e}")
    
    # Estatísticas dos logs
    print("\n" + "=" * 50)
    print("📊 ESTATÍSTICAS DOS LOGS:")
    print("-" * 50)
    
    total_size = sum(f['tamanho'] for f in log_files)
    total_files = len(log_files)
    
    print(f"📁 Total de arquivos: {total_files}")
    print(f"💾 Espaço total usado: {total_size:,} bytes ({total_size / 1024 / 1024:.2f} MB)")
    
    if log_files:
        oldest = min(log_files, key=lambda x: x['criado'])
        newest = max(log_files, key=lambda x: x['modificado'])
        
        print(f"📅 Arquivo mais antigo: {oldest['nome']} ({oldest['criado'].strftime('%d/%m/%Y')})")
        print(f"📅 Arquivo mais recente: {newest['nome']} ({newest['modificado'].strftime('%d/%m/%Y %H:%M')})")
    
    # Verificar logs específicos
    print("\n" + "=" * 50)
    print("🔍 VERIFICAÇÃO ESPECÍFICA:")
    print("-" * 50)
    
    error_count = 0
    warning_count = 0
    success_count = 0
    
    for log_file in log_files:
        if log_file['modificado'] > cutoff_time:
            try:
                with open(log_file['caminho'], 'r', encoding='utf-8') as f:
                    content = f.read()
                    error_count += content.count('🚨') + content.count('❌')
                    warning_count += content.count('⚠️')
                    success_count += content.count('✅')
            except:
                pass
    
    print(f"🚨 Erros (24h): {error_count}")
    print(f"⚠️ Avisos (24h): {warning_count}")
    print(f"✅ Sucessos (24h): {success_count}")
    
    print("\n" + "=" * 50)
    print("💡 DICAS:")
    print("-" * 50)
    print("1. Para ver logs em tempo real, mantenha o aplicativo aberto")
    print("2. Logs são mantidos por 7 dias automaticamente")
    print("3. Erros críticos são registrados com stack trace completo")
    print("4. Use os logs para identificar problemas de conexão e impressão")
    print("5. Para limpar logs antigos, exclua manualmente os arquivos .log")
    print("6. Execute 'python verificar_logs.py' para ver os logs mais recentes")

if __name__ == "__main__":
    verificar_logs()
