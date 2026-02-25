import os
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
        print("Diretorio de logs nao encontrado:")
        print("\nPossiveis locais no Windows:")
        for i, path in enumerate(possible_paths, 1):
            print(f"   {i}. {path}")
        return
    
    print(f"Diretorio de logs: {log_dir}")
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
        print(f"Erro ao listar arquivos: {e}")
        return
    
    if not log_files:
        print("Nenhum arquivo de log encontrado")
        return
    
    # Ordenar por data de modificação (mais recentes primeiro)
    log_files.sort(key=lambda x: x['modificado'], reverse=True)
    
    print(f"Encontrados {len(log_files)} arquivos de log:")
    print("-" * 50)
    
    for i, log_file in enumerate(log_files, 1):
        print(f"{i}. {log_file['nome']}")
        print(f"   Tamanho: {log_file['tamanho']:,} bytes")
        print(f"   Modificado: {log_file['modificado'].strftime('%d/%m/%Y %H:%M:%S')}")
        print()
    
    # Mostrar logs mais recentes
    print("=" * 50)
    print("ULTIMOS LOGS (ultimas 24 horas):")
    print("-" * 50)
    
    cutoff_time = datetime.now() - timedelta(hours=24)
    
    for log_file in log_files:
        if log_file['modificado'] > cutoff_time:
            print(f"\nArquivo: {log_file['nome']}")
            print("-" * 30)
            
            try:
                with open(log_file['caminho'], 'r', encoding='utf-8') as f:
                    lines = f.readlines()
                    
                    # Filtrar logs importantes
                    important_lines = []
                    for line in lines:
                        if any(keyword in line for keyword in ['ERRO', 'Erro', 'erro', 'SUPABASE', 'Supabase', 'IMPRESSAO', 'IMPRESSAO', 'impressao']):
                            important_lines.append(line.strip())
                    
                    # Mostrar logs importantes
                    if important_lines:
                        print(f"   {len(important_lines)} logs importantes encontrados")
                        print("   " + "-" * 20)
                        for line in important_lines[-20:]:  # Ultimos 20 logs
                            print(f"   {line}")
                    else:
                        print("   Nenhum log importante encontrado")
                        
            except Exception as e:
                print(f"   Erro ao ler arquivo: {e}")
    
    # Verificar logs específicos
    print("\n" + "=" * 50)
    print("VERIFICACAO ESPECIFICA:")
    print("-" * 50)
    
    error_count = 0
    supabase_count = 0
    impressao_count = 0
    
    for log_file in log_files:
        if log_file['modificado'] > cutoff_time:
            try:
                with open(log_file['caminho'], 'r', encoding='utf-8') as f:
                    content = f.read()
                    error_count += content.lower().count('erro')
                    supabase_count += content.lower().count('supabase')
                    impressao_count += content.lower().count('impress')
            except:
                pass
    
    print(f"Erros (24h): {error_count}")
    print(f"Supabase (24h): {supabase_count}")
    print(f"Impressao (24h): {impressao_count}")

if __name__ == "__main__":
    verificar_logs()
