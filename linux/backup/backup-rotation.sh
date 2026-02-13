#!/bin/bash
#
# Script: backup-rotation.sh
# Descrição: Backup automático com compressão tar.gz e rotação de 7 dias
# Autor: Rafael Passos Guimarães
# Data: 2025-02-08
# Versão: 2.1
#
# Uso: ./backup-rotation.sh <diretório_origem> <diretório_destino>
# Exemplo: ./backup-rotation.sh /var/www /backup/websites
#
# Dependências: tar, gzip
# Cron: 0 2 * * * /usr/local/bin/backup-rotation.sh /var/www /backup/websites
#

# ========== CONFIGURAÇÕES ==========
RETENTION_DAYS=7          # Backups mais antigos que isso serão removidos
LOG_FILE="/var/log/backup-rotation.log"
DATE_FORMAT=$(date +%Y-%m-%d_%H-%M-%S)

# ========== FUNÇÕES ==========

# Exibe uso do script
usage() {
    echo "Uso: $0 <origem> <destino>"
    echo ""
    echo "Argumentos:"
    echo "  origem   - Diretório a ser backupeado"
    echo "  destino  - Diretório onde backups serão salvos"
    echo ""
    echo "Exemplo:"
    echo "  $0 /var/www /backup/websites"
    echo ""
    echo "Opções:"
    echo "  -h, --help     Exibe esta mensagem"
    echo ""
    exit 1
}

# Registra mensagem no log
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Verifica se diretório existe
check_directory() {
    if [ ! -d "$1" ]; then
        log "ERRO: Diretório $1 não existe"
        exit 1
    fi
}

# Cria diretório se não existir
create_directory() {
    if [ ! -d "$1" ]; then
        mkdir -p "$1" 2>/dev/null
        if [ $? -ne 0 ]; then
            log "ERRO: Não foi possível criar diretório $1"
            exit 1
        fi
        log "Diretório $1 criado"
    fi
}

# Remove backups antigos
rotate_backups() {
    local dest_dir=$1
    log "Iniciando rotação de backups (retenção: ${RETENTION_DAYS} dias)"
    
    # Find e remove arquivos .tar.gz mais antigos que RETENTION_DAYS
    find "$dest_dir" -name "*.tar.gz" -type f -mtime +${RETENTION_DAYS} -print0 | \
    while IFS= read -r -d '' file; do
        log "Removendo backup antigo: $(basename "$file")"
        rm -f "$file"
    done
    
    log "Rotação de backups concluída"
}

# Realiza o backup
perform_backup() {
    local source=$1
    local dest=$2
    local backup_name=$(basename "$source")_${DATE_FORMAT}.tar.gz
    local backup_path="${dest}/${backup_name}"
    
    log "==================== INÍCIO DO BACKUP ===================="
    log "Origem: $source"
    log "Destino: $backup_path"
    
    # Calcula tamanho da origem
    local size=$(du -sh "$source" 2>/dev/null | cut -f1)
    log "Tamanho da origem: ${size}"
    
    # Executa backup com tar
    tar -czf "$backup_path" -C "$(dirname "$source")" "$(basename "$source")" 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        local backup_size=$(du -sh "$backup_path" | cut -f1)
        log "Backup criado com sucesso: ${backup_name}"
        log "Tamanho do backup: ${backup_size}"
        
        # Verifica integridade do arquivo
        if tar -tzf "$backup_path" >/dev/null 2>&1; then
            log "Integridade do backup verificada: OK"
        else
            log "AVISO: Falha na verificação de integridade do backup"
        fi
    else
        log "ERRO: Falha ao criar backup"
        exit 1
    fi
    
    log "==================== FIM DO BACKUP ===================="
}

# ========== SCRIPT PRINCIPAL ==========

# Verifica argumentos
if [ "$1" == "-h" ] || [ "$1" == "--help" ]; then
    usage
fi

if [ $# -ne 2 ]; then
    echo "ERRO: Número incorreto de argumentos"
    echo ""
    usage
fi

SOURCE_DIR="$1"
DEST_DIR="$2"

# Valida diretórios
check_directory "$SOURCE_DIR"
create_directory "$DEST_DIR"

# Verifica permissões de escrita
if [ ! -w "$DEST_DIR" ]; then
    log "ERRO: Sem permissão de escrita em $DEST_DIR"
    exit 1
fi

# Executa backup
perform_backup "$SOURCE_DIR" "$DEST_DIR"

# Rotaciona backups antigos
rotate_backups "$DEST_DIR"

log "Processo concluído com sucesso"
exit 0
