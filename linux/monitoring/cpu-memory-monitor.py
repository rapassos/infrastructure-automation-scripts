#!/usr/bin/env python3
"""
Script: cpu-memory-monitor.py
Descrição: Monitora CPU e memória com histórico em CSV
Autor: Rafael Passos Guimarães
Data: 2025-02-08
Versão: 1.2

Uso: python3 cpu-memory-monitor.py [intervalo_segundos] [duração_minutos]
Exemplo: python3 cpu-memory-monitor.py 5 60

Dependências: psutil
Instalação: pip install psutil --break-system-packages
"""

import psutil
import time
import csv
import sys
from datetime import datetime
import os

# ========== CONFIGURAÇÕES ==========
DEFAULT_INTERVAL = 10  # segundos entre coletas
DEFAULT_DURATION = 60  # minutos de monitoramento
OUTPUT_DIR = "/var/log/monitoring"
CSV_FILE = os.path.join(OUTPUT_DIR, f"cpu-memory-{datetime.now().strftime('%Y%m%d')}.csv")

# Thresholds para alertas
CPU_THRESHOLD = 80.0  # %
MEMORY_THRESHOLD = 85.0  # %

# ========== FUNÇÕES ==========

def create_output_dir():
    """Cria diretório de saída se não existir"""
    try:
        os.makedirs(OUTPUT_DIR, exist_ok=True)
    except PermissionError:
        print(f"ERRO: Sem permissão para criar {OUTPUT_DIR}")
        print(f"Usando diretório atual: {os.getcwd()}")
        global CSV_FILE
        CSV_FILE = f"cpu-memory-{datetime.now().strftime('%Y%m%d')}.csv"

def get_system_info():
    """Coleta informações do sistema"""
    cpu_percent = psutil.cpu_percent(interval=1)
    cpu_per_core = psutil.cpu_percent(interval=1, percpu=True)
    
    memory = psutil.virtual_memory()
    swap = psutil.swap_memory()
    
    return {
        'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
        'cpu_total': round(cpu_percent, 2),
        'cpu_cores': [round(x, 2) for x in cpu_per_core],
        'memory_total_gb': round(memory.total / (1024**3), 2),
        'memory_used_gb': round(memory.used / (1024**3), 2),
        'memory_percent': round(memory.percent, 2),
        'swap_used_gb': round(swap.used / (1024**3), 2),
        'swap_percent': round(swap.percent, 2),
        'load_avg': os.getloadavg() if hasattr(os, 'getloadavg') else (0, 0, 0)
    }

def check_thresholds(info):
    """Verifica se thresholds foram ultrapassados"""
    alerts = []
    
    if info['cpu_total'] >= CPU_THRESHOLD:
        alerts.append(f"⚠️  CPU: {info['cpu_total']}% (limite: {CPU_THRESHOLD}%)")
    
    if info['memory_percent'] >= MEMORY_THRESHOLD:
        alerts.append(f"⚠️  MEMÓRIA: {info['memory_percent']}% (limite: {MEMORY_THRESHOLD}%)")
    
    return alerts

def write_to_csv(info, file_exists):
    """Escreve dados no arquivo CSV"""
    fieldnames = [
        'timestamp', 'cpu_total', 'memory_percent', 
        'memory_used_gb', 'memory_total_gb',
        'swap_percent', 'swap_used_gb', 'load_1min'
    ]
    
    with open(CSV_FILE, 'a', newline='') as csvfile:
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
        
        if not file_exists:
            writer.writeheader()
        
        writer.writerow({
            'timestamp': info['timestamp'],
            'cpu_total': info['cpu_total'],
            'memory_percent': info['memory_percent'],
            'memory_used_gb': info['memory_used_gb'],
            'memory_total_gb': info['memory_total_gb'],
            'swap_percent': info['swap_percent'],
            'swap_used_gb': info['swap_used_gb'],
            'load_1min': round(info['load_avg'][0], 2)
        })

def display_info(info, iteration, total_iterations):
    """Exibe informações no terminal"""
    print(f"\n{'='*70}")
    print(f"Coleta {iteration}/{total_iterations} - {info['timestamp']}")
    print(f"{'='*70}")
    print(f"CPU Total: {info['cpu_total']}%")
    print(f"CPU por core: {info['cpu_cores']}")
    print(f"Memória: {info['memory_used_gb']}GB / {info['memory_total_gb']}GB ({info['memory_percent']}%)")
    print(f"Swap: {info['swap_used_gb']}GB ({info['swap_percent']}%)")
    print(f"Load Average (1/5/15 min): {info['load_avg']}")
    
    # Alertas
    alerts = check_thresholds(info)
    if alerts:
        print(f"\n{'='*70}")
        print("ALERTAS:")
        for alert in alerts:
            print(alert)
        print(f"{'='*70}")

def main():
    """Função principal"""
    # Parse argumentos
    interval = int(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_INTERVAL
    duration = int(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_DURATION
    
    print(f"Iniciando monitoramento...")
    print(f"Intervalo: {interval}s | Duração: {duration}min")
    print(f"Saída: {CSV_FILE}")
    print(f"Thresholds: CPU={CPU_THRESHOLD}% | Memória={MEMORY_THRESHOLD}%")
    print(f"\nPressione Ctrl+C para parar antes do tempo\n")
    
    create_output_dir()
    
    file_exists = os.path.exists(CSV_FILE)
    total_iterations = (duration * 60) // interval
    
    try:
        for i in range(1, total_iterations + 1):
            info = get_system_info()
            display_info(info, i, total_iterations)
            write_to_csv(info, file_exists and i > 1)
            
            if i < total_iterations:
                time.sleep(interval)
    
    except KeyboardInterrupt:
        print("\n\nMonitoramento interrompido pelo usuário")
    
    print(f"\n\nDados salvos em: {CSV_FILE}")
    print(f"Para visualizar: cat {CSV_FILE}")
    print(f"Para importar no Excel/LibreOffice: abra o arquivo CSV")

if __name__ == "__main__":
    try:
        import psutil
    except ImportError:
        print("ERRO: Módulo 'psutil' não encontrado")
        print("Instale com: pip install psutil --break-system-packages")
        sys.exit(1)
    
    main()
