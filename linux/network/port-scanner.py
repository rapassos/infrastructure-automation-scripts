#!/usr/bin/env python3
"""
Script: port-scanner.py
Descrição: Scanner de portas TCP para auditoria de rede
Autor: Rafael Passos Guimarães
Data: 2025-02-08
Versão: 1.3

Uso: python3 port-scanner.py <host> [porta_inicial] [porta_final]
Exemplo: python3 port-scanner.py 192.168.1.1 1 1024

AVISO: Use apenas em redes autorizadas para auditoria
"""

import socket
import sys
from datetime import datetime
import threading
from queue import Queue

# ========== CONFIGURAÇÕES ==========
TIMEOUT = 1.0  # Timeout de conexão em segundos
MAX_THREADS = 100  # Número de threads paralelas
COMMON_PORTS = {
    21: 'FTP',
    22: 'SSH',
    23: 'Telnet',
    25: 'SMTP',
    53: 'DNS',
    80: 'HTTP',
    110: 'POP3',
    143: 'IMAP',
    443: 'HTTPS',
    445: 'SMB',
    3306: 'MySQL',
    3389: 'RDP',
    5432: 'PostgreSQL',
    5900: 'VNC',
    8080: 'HTTP-Alt',
    8443: 'HTTPS-Alt'
}

# ========== CLASSES ==========

class PortScanner:
    def __init__(self, target, start_port, end_port):
        self.target = target
        self.start_port = start_port
        self.end_port = end_port
        self.open_ports = []
        self.queue = Queue()
        self.lock = threading.Lock()
        
    def scan_port(self, port):
        """Tenta conectar em uma porta específica"""
        try:
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.settimeout(TIMEOUT)
            result = sock.connect_ex((self.target, port))
            sock.close()
            
            if result == 0:
                with self.lock:
                    service = COMMON_PORTS.get(port, 'Unknown')
                    self.open_ports.append((port, service))
                    print(f"[+] Porta {port}/tcp aberta - {service}")
                    
        except socket.gaierror:
            print(f"Erro: Hostname não resolvido")
            sys.exit(1)
        except socket.error as e:
            pass  # Porta fechada ou filtrada
    
    def worker(self):
        """Thread worker que processa portas da queue"""
        while True:
            port = self.queue.get()
            if port is None:
                break
            self.scan_port(port)
            self.queue.task_done()
    
    def scan(self):
        """Executa o scan com threads"""
        print(f"\n{'='*70}")
        print(f"Scanner de Portas TCP")
        print(f"{'='*70}")
        print(f"Alvo: {self.target}")
        print(f"Range de portas: {self.start_port}-{self.end_port}")
        print(f"Iniciado em: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"{'='*70}\n")
        
        # Resolve hostname para IP
        try:
            target_ip = socket.gethostbyname(self.target)
            print(f"IP do alvo: {target_ip}\n")
        except socket.gaierror:
            print(f"ERRO: Não foi possível resolver hostname {self.target}")
            sys.exit(1)
        
        # Cria threads
        threads = []
        for _ in range(MAX_THREADS):
            t = threading.Thread(target=self.worker)
            t.daemon = True
            t.start()
            threads.append(t)
        
        # Adiciona portas à queue
        total_ports = self.end_port - self.start_port + 1
        for port in range(self.start_port, self.end_port + 1):
            self.queue.put(port)
        
        # Aguarda conclusão
        self.queue.join()
        
        # Para threads
        for _ in range(MAX_THREADS):
            self.queue.put(None)
        for t in threads:
            t.join()
        
        # Resultado
        print(f"\n{'='*70}")
        print(f"Scan concluído em: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"{'='*70}")
        print(f"\nTotal de portas escaneadas: {total_ports}")
        print(f"Portas abertas encontradas: {len(self.open_ports)}")
        
        if self.open_ports:
            print(f"\n{'='*70}")
            print("RESUMO - PORTAS ABERTAS")
            print(f"{'='*70}")
            self.open_ports.sort()
            for port, service in self.open_ports:
                print(f"  {port}/tcp\t{service}")
        else:
            print("\nNenhuma porta aberta encontrada no range especificado")
        
        print(f"\n{'='*70}\n")

# ========== FUNÇÕES ==========

def usage():
    """Exibe instruções de uso"""
    print(f"\nUso: {sys.argv[0]} <host> [porta_inicial] [porta_final]")
    print(f"\nArgumentos:")
    print(f"  host           - Hostname ou IP para escanear")
    print(f"  porta_inicial  - Porta inicial (padrão: 1)")
    print(f"  porta_final    - Porta final (padrão: 1024)")
    print(f"\nExemplos:")
    print(f"  {sys.argv[0]} 192.168.1.1")
    print(f"  {sys.argv[0]} example.com 1 1000")
    print(f"  {sys.argv[0]} localhost 8000 9000")
    print(f"\nAVISO: Use apenas em redes autorizadas!")
    print()
    sys.exit(1)

def main():
    """Função principal"""
    # Verifica argumentos
    if len(sys.argv) < 2:
        usage()
    
    target = sys.argv[1]
    start_port = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    end_port = int(sys.argv[3]) if len(sys.argv) > 3 else 1024
    
    # Valida range de portas
    if start_port < 1 or end_port > 65535 or start_port > end_port:
        print("ERRO: Range de portas inválido (deve ser entre 1-65535)")
        sys.exit(1)
    
    # Aviso legal
    print("\n" + "="*70)
    print("AVISO: Este scanner deve ser usado apenas em redes autorizadas")
    print("       Scanning não autorizado pode violar leis")
    print("="*70)
    
    try:
        input("\nPressione ENTER para continuar ou Ctrl+C para cancelar...")
    except KeyboardInterrupt:
        print("\n\nScan cancelado pelo usuário")
        sys.exit(0)
    
    # Executa scan
    scanner = PortScanner(target, start_port, end_port)
    
    try:
        scanner.scan()
    except KeyboardInterrupt:
        print("\n\nScan interrompido pelo usuário")
        sys.exit(0)

if __name__ == "__main__":
    main()
