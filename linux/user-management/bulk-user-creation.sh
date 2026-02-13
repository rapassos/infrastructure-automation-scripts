#!/bin/bash
#
# Script: bulk-user-creation.sh
# Descrição: Cria usuários em lote a partir de arquivo CSV
# Autor: Rafael Passos Guimarães
# Data: 2025-02-08
# Versão: 1.4
#
# Uso: ./bulk-user-creation.sh <arquivo_csv>
# Formato CSV: username,fullname,email,groups
# Exemplo CSV:
#   jsilva,João Silva,joao@example.com,developers
#   mcarvalho,Maria Carvalho,maria@example.com,users,admins
#
# AVISO: Execute com sudo
#

# ========== CONFIGURAÇÕES ==========
LOG_FILE="/var/log/bulk-user-creation.log"
DEFAULT_SHELL="/bin/bash"
HOME_BASE="/home"
DEFAULT_GROUPS="users"  # Grupo padrão além do primário

# ========== FUNÇÕES ==========

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

usage() {
    echo "Uso: sudo $0 <arquivo_csv>"
    echo ""
    echo "Formato do CSV (sem cabeçalho):"
    echo "  username,nome_completo,email,grupos_adicionais"
    echo ""
    echo "Exemplo de CSV:"
    echo "  jsilva,João Silva,joao@example.com,developers"
    echo "  mcarvalho,Maria Carvalho,maria@example.com,users,admin"
    echo ""
    echo "Notas:"
    echo "  - Grupos devem existir previamente"
    echo "  - Script deve ser executado como root"
    echo "  - Senha inicial será gerada aleatoriamente"
    echo ""
    exit 1
}

# Gera senha aleatória
generate_password() {
    # Gera senha de 12 caracteres com letras, números e símbolos
    tr -dc 'A-Za-z0-9!@#$%' < /dev/urandom | head -c 12
}

# Verifica se usuário já existe
user_exists() {
    id "$1" &>/dev/null
    return $?
}

# Verifica se grupo existe
group_exists() {
    getent group "$1" &>/dev/null
    return $?
}

# Cria usuário
create_user() {
    local username=$1
    local fullname=$2
    local email=$3
    local groups=$4
    
    log "Processando usuário: $username"
    
    # Verifica se usuário já existe
    if user_exists "$username"; then
        log "AVISO: Usuário $username já existe - pulando"
        return 1
    fi
    
    # Gera senha
    local password=$(generate_password)
    
    # Cria usuário
    useradd -m -d "${HOME_BASE}/${username}" \
            -s "$DEFAULT_SHELL" \
            -c "$fullname" \
            "$username" 2>>"$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        log "ERRO: Falha ao criar usuário $username"
        return 1
    fi
    
    # Define senha
    echo "$username:$password" | chpasswd
    
    # Força mudança de senha no primeiro login
    chage -d 0 "$username"
    
    # Adiciona grupos adicionais
    if [ -n "$groups" ]; then
        IFS=',' read -ra GROUP_ARRAY <<< "$groups"
        for group in "${GROUP_ARRAY[@]}"; do
            group=$(echo "$group" | tr -d ' ')  # Remove espaços
            
            if group_exists "$group"; then
                usermod -aG "$group" "$username"
                log "  Adicionado ao grupo: $group"
            else
                log "  AVISO: Grupo $group não existe - ignorado"
            fi
        done
    fi
    
    # Salva credenciais (TEMPORÁRIO - deletar após enviar para usuários!)
    echo "$username:$password:$email" >> /tmp/new_users_credentials.txt
    
    log "✓ Usuário $username criado com sucesso"
    return 0
}

# ========== SCRIPT PRINCIPAL ==========

# Verifica se está sendo executado como root
if [ "$EUID" -ne 0 ]; then
    echo "ERRO: Este script deve ser executado como root"
    echo "Use: sudo $0 $@"
    exit 1
fi

# Verifica argumentos
if [ $# -ne 1 ]; then
    usage
fi

CSV_FILE="$1"

# Verifica se arquivo existe
if [ ! -f "$CSV_FILE" ]; then
    log "ERRO: Arquivo $CSV_FILE não encontrado"
    exit 1
fi

# Backup do arquivo de credenciais se já existir
if [ -f /tmp/new_users_credentials.txt ]; then
    mv /tmp/new_users_credentials.txt /tmp/new_users_credentials.txt.bak
    log "Backup de credenciais anterior criado"
fi

log "==================== CRIAÇÃO EM MASSA DE USUÁRIOS ===================="
log "Arquivo de entrada: $CSV_FILE"

# Conta total de linhas
total_lines=$(wc -l < "$CSV_FILE")
log "Total de usuários a processar: $total_lines"

# Contadores
created=0
skipped=0
failed=0

# Processa cada linha do CSV
while IFS=',' read -r username fullname email groups; do
    # Remove espaços em branco das variáveis
    username=$(echo "$username" | tr -d ' ')
    fullname=$(echo "$fullname" | sed 's/^ *//;s/ *$//')
    email=$(echo "$email" | tr -d ' ')
    
    # Pula linhas vazias
    if [ -z "$username" ]; then
        continue
    fi
    
    create_user "$username" "$fullname" "$email" "$groups"
    
    case $? in
        0) ((created++)) ;;
        1) ((skipped++)) ;;
        *) ((failed++)) ;;
    esac
    
done < "$CSV_FILE"

log "==================== RESUMO ===================="
log "Total processado: $total_lines"
log "Criados: $created"
log "Pulados (já existiam): $skipped"
log "Falhas: $failed"

if [ $created -gt 0 ]; then
    log ""
    log "IMPORTANTE: Credenciais salvas em /tmp/new_users_credentials.txt"
    log "            Envie as senhas aos usuários e DELETE este arquivo!"
    log "            Usuários serão forçados a mudar senha no primeiro login"
    log ""
    chmod 600 /tmp/new_users_credentials.txt
fi

log "Processo concluído"
exit 0
