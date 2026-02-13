#!/bin/bash
#
# Script: disk-space-monitor.sh
# Descrição: Monitora uso de espaço em disco e envia alerta quando ultrapassa limite
# Autor: Rafael Passos Guimarães
# Data: 2025-02-08
# Versão: 1.3
#
# Uso: ./disk-space-monitor.sh [limite_percentual]
# Exemplo: ./disk-space-monitor.sh 80
#
# Cron: */15 * * * * /usr/local/bin/disk-space-monitor.sh 85
#

# ========== CONFIGURAÇÕES ==========
THRESHOLD=${1:-80}           # Limite padrão: 80%
LOG_FILE="/var/log/disk-monitor.log"
ALERT_EMAIL="admin@example.com"    # CONFIGURAR com seu email
SEND_EMAIL=false             # Alterar para true se tiver mailx configurado

# ========== FUNÇÕES ==========

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Envia alerta por email (requer mailx ou sendmail)
send_alert() {
    local filesystem=$1
    local usage=$2
    local mount=$3
    
    if [ "$SEND_EMAIL" = true ]; then
        local subject="ALERTA: Espaço em disco crítico em $(hostname)"
        local body="Filesystem: ${filesystem}
Montado em: ${mount}
Uso atual: ${usage}%
Limite configurado: ${THRESHOLD}%

Por favor, verifique e libere espaço."
        
        echo "$body" | mail -s "$subject" "$ALERT_EMAIL" 2>/dev/null
        
        if [ $? -eq 0 ]; then
            log "Email de alerta enviado para $ALERT_EMAIL"
        else
            log "AVISO: Falha ao enviar email (verifique configuração do mailx)"
        fi
    fi
}

# Monitora todos os filesystems
monitor_disk_usage() {
    log "==================== MONITORAMENTO INICIADO ===================="
    log "Limite configurado: ${THRESHOLD}%"
    
    # Lista todos os filesystems (exceto tmpfs, devtmpfs)
    df -h | grep -vE '^Filesystem|tmpfs|cdrom|loop' | awk '{print $1, $5, $6}' | \
    while read filesystem usage mount; do
        # Remove o símbolo % do uso
        usage_num=${usage%?}
        
        log "Verificando ${filesystem} montado em ${mount}: ${usage}"
        
        if [ "$usage_num" -ge "$THRESHOLD" ]; then
            log "⚠️  ALERTA: ${filesystem} está com ${usage} de uso!"
            send_alert "$filesystem" "$usage_num" "$mount"
            
            # Lista os 10 maiores diretórios
            log "Top 10 maiores diretórios em ${mount}:"
            du -h "$mount" 2>/dev/null | sort -rh | head -10 | while read line; do
                log "  $line"
            done
        fi
    done
    
    log "==================== MONITORAMENTO CONCLUÍDO ===================="
}

# Exibe uso atual
show_current_usage() {
    echo ""
    echo "========== USO ATUAL DE DISCO =========="
    df -h | grep -vE 'tmpfs|devtmpfs|loop'
    echo ""
    echo "Limite configurado: ${THRESHOLD}%"
    echo ""
}

# ========== SCRIPT PRINCIPAL ==========

# Validação do threshold
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]] || [ "$THRESHOLD" -lt 1 ] || [ "$THRESHOLD" -gt 100 ]; then
    echo "ERRO: Limite deve ser um número entre 1 e 100"
    echo "Uso: $0 [limite_percentual]"
    exit 1
fi

# Cria log se não existir
touch "$LOG_FILE" 2>/dev/null

# Exibe uso atual (opcional, comentar para modo silencioso)
show_current_usage

# Executa monitoramento
monitor_disk_usage

exit 0
