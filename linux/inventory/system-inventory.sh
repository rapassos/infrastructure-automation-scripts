#!/bin/bash
#
# Script: system-inventory.sh
# Descrição: Coleta informações completas de hardware e software do sistema
# Autor: Rafael Passos Guimarães
# Data: 2025-02-08
# Versão: 1.5
#
# Uso: ./system-inventory.sh [--output arquivo.txt]
# Exemplo: ./system-inventory.sh --output inventory_$(hostname).txt
#

# ========== CONFIGURAÇÕES ==========
OUTPUT_FILE="${2:-inventory_$(hostname)_$(date +%Y%m%d).txt}"

# ========== FUNÇÕES ==========

print_section() {
    echo ""
    echo "=========================================="
    echo "$1"
    echo "=========================================="
}

collect_basic_info() {
    print_section "INFORMAÇÕES BÁSICAS"
    echo "Hostname: $(hostname)"
    echo "FQDN: $(hostname -f 2>/dev/null || hostname)"
    echo "Data/Hora: $(date)"
    echo "Uptime: $(uptime -p 2>/dev/null || uptime)"
    echo "Usuários logados: $(who | wc -l)"
}

collect_os_info() {
    print_section "SISTEMA OPERACIONAL"
    
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "Distribuição: $NAME"
        echo "Versão: $VERSION"
        echo "ID: $ID"
    fi
    
    echo "Kernel: $(uname -r)"
    echo "Arquitetura: $(uname -m)"
}

collect_hardware_info() {
    print_section "HARDWARE"
    
    echo "=== CPU ==="
    if command -v lscpu &> /dev/null; then
        lscpu | grep -E "Model name|CPU\(s\)|Thread|Socket|Core"
    else
        cat /proc/cpuinfo | grep "model name" | head -1
        echo "CPU cores: $(nproc)"
    fi
    
    echo ""
    echo "=== MEMÓRIA ==="
    free -h | grep -E "Mem|Swap"
    
    echo ""
    echo "=== DISCO ==="
    df -h | grep -vE 'tmpfs|devtmpfs|loop'
    
    echo ""
    echo "=== DISPOSITIVOS DE BLOCO ==="
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT 2>/dev/null || echo "lsblk não disponível"
}

collect_network_info() {
    print_section "REDE"
    
    echo "=== INTERFACES ==="
    ip -br addr 2>/dev/null || ifconfig -a
    
    echo ""
    echo "=== GATEWAY ==="
    ip route | grep default 2>/dev/null || route -n | grep "^0.0.0.0"
    
    echo ""
    echo "=== DNS ==="
    cat /etc/resolv.conf | grep nameserver
    
    echo ""
    echo "=== PORTAS EM ESCUTA ==="
    ss -tuln 2>/dev/null | grep LISTEN | head -20 || netstat -tuln | grep LISTEN | head -20
}

collect_software_info() {
    print_section "SOFTWARE INSTALADO"
    
    if command -v dpkg &> /dev/null; then
        echo "Gerenciador de pacotes: APT/DPKG"
        echo "Total de pacotes: $(dpkg -l | grep ^ii | wc -l)"
    elif command -v rpm &> /dev/null; then
        echo "Gerenciador de pacotes: RPM/YUM/DNF"
        echo "Total de pacotes: $(rpm -qa | wc -l)"
    elif command -v pacman &> /dev/null; then
        echo "Gerenciador de pacotes: Pacman"
        echo "Total de pacotes: $(pacman -Q | wc -l)"
    fi
    
    echo ""
    echo "=== SERVIÇOS ATIVOS ==="
    if command -v systemctl &> /dev/null; then
        systemctl list-units --type=service --state=running --no-pager | head -20
    else
        service --status-all 2>/dev/null | grep "+" | head -20
    fi
}

collect_security_info() {
    print_section "SEGURANÇA"
    
    echo "=== FIREWALL ==="
    if command -v ufw &> /dev/null; then
        ufw status
    elif command -v firewall-cmd &> /dev/null; then
        firewall-cmd --state
    else
        iptables -L -n | head -20 2>/dev/null || echo "iptables não disponível"
    fi
    
    echo ""
    echo "=== ÚLTIMAS ATUALIZAÇÕES ==="
    if [ -f /var/log/dpkg.log ]; then
        grep "status installed" /var/log/dpkg.log | tail -5
    elif [ -f /var/log/yum.log ]; then
        tail -5 /var/log/yum.log
    fi
}

collect_users_info() {
    print_section "USUÁRIOS E GRUPOS"
    
    echo "Total de usuários: $(cat /etc/passwd | wc -l)"
    echo "Usuários humanos (UID >= 1000): $(awk -F: '$3 >= 1000 {print $1}' /etc/passwd | wc -l)"
    echo ""
    echo "=== USUÁRIOS COM LOGIN SHELL ==="
    awk -F: '$7 !~ /nologin|false/ {print $1, "-", $7}' /etc/passwd
}

# ========== SCRIPT PRINCIPAL ==========

echo "Coletando inventário do sistema..."
echo "Saída: $OUTPUT_FILE"

{
    print_section "INVENTÁRIO DE SISTEMA - $(hostname)"
    echo "Gerado em: $(date)"
    echo "Por: $(whoami)"
    
    collect_basic_info
    collect_os_info
    collect_hardware_info
    collect_network_info
    collect_software_info
    collect_security_info
    collect_users_info
    
    print_section "FIM DO INVENTÁRIO"
    
} > "$OUTPUT_FILE"

echo ""
echo "✓ Inventário completo salvo em: $OUTPUT_FILE"
echo ""
echo "Para visualizar: cat $OUTPUT_FILE"
echo "Para compartilhar: scp $OUTPUT_FILE user@server:/path"
echo ""

exit 0
