# 🔧 Infrastructure Automation Scripts

> Coleção de scripts de automação desenvolvidos e refinados ao longo de 15+ anos atuando em infraestrutura de TI corporativa — backup, monitoramento, gestão de usuários, deploy e troubleshooting.

[![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://www.linux.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

---

## 📋 Sobre Este Repositório

Scripts de produção utilizados em ambientes corporativos reais (**WEG Equipamentos Elétricos**, **CIE Autometal**), sanitizados e generalizados para compartilhamento público.

**Contexto profissional:**  
Durante 15 anos de experiência em infraestrutura, desenvolvi dezenas de scripts para automatizar tarefas repetitivas, monitorar sistemas críticos e resolver problemas operacionais. Este repositório documenta essas soluções práticas.

---

## 🗂️ Estrutura do Repositório

```
infrastructure-automation-scripts/
│
├── linux/
│   ├── backup/                  # Backup e restore automatizados
│   ├── monitoring/              # Monitoramento de recursos
│   ├── user-management/         # Gestão de usuários em lote
│   ├── deployment/              # Automação de instalação e deploy
│   ├── logs/                    # Análise e processamento de logs
│   ├── inventory/               # Inventário de sistemas
│   └── network/                 # Diagnóstico e configuração de rede
│
├── windows/
│   ├── active-directory/        # Scripts PowerShell para AD
│   └── system/                  # Manutenção e monitoramento Windows
│
├── cross-platform/
│   └── inventory/               # Scripts Python multi-plataforma
│
└── docs/
    ├── BEST_PRACTICES.md        # Boas práticas de scripting
    └── SECURITY.md              # Considerações de segurança
```

---

## 🐧 Scripts Linux

### 📦 Backup e Restore

| Script | Descrição | Casos de Uso |
|--------|-----------|--------------|
| [`backup-rotation.sh`](linux/backup/backup-rotation.sh) | Backup com compressão e rotação automática de 7 dias | Backup diário de dados corporativos |
| [`mysql-backup.sh`](linux/backup/mysql-backup.sh) | Backup de bases MySQL com dump e compressão | Proteção de bancos de dados |

### 📊 Monitoramento

| Script | Descrição | Alertas |
|--------|-----------|---------|
| [`disk-space-monitor.sh`](linux/monitoring/disk-space-monitor.sh) | Monitora uso de disco e alerta quando > 80% | Email/log |
| [`service-health-check.sh`](linux/monitoring/service-health-check.sh) | Verifica status de serviços críticos | Restart automático |
| [`cpu-memory-monitor.py`](linux/monitoring/cpu-memory-monitor.py) | Coleta métricas de CPU/RAM com histórico | Arquivo CSV |

### 👥 Gestão de Usuários

| Script | Descrição | Uso Típico |
|--------|-----------|------------|
| [`bulk-user-creation.sh`](linux/user-management/bulk-user-creation.sh) | Criação em massa de usuários a partir de CSV | Onboarding de funcionários |
| [`inactive-users-report.sh`](linux/user-management/inactive-users-report.sh) | Relatório de usuários sem login há 90+ dias | Auditoria de segurança |

### 🚀 Deployment

| Script | Descrição | Ambiente |
|--------|-----------|----------|
| [`install-packages-bulk.sh`](linux/deployment/install-packages-bulk.sh) | Instalação de pacotes a partir de lista | Setup de novos servidores |
| [`update-all-servers.sh`](linux/deployment/update-all-servers.sh) | Atualização remota via SSH de múltiplos hosts | Manutenção de clusters |

### 📝 Logs

| Script | Descrição | Output |
|--------|-----------|--------|
| [`log-analyzer.py`](linux/logs/log-analyzer.py) | Análise de logs Apache/Nginx com estatísticas | Relatório HTML |
| [`error-extractor.sh`](linux/logs/error-extractor.sh) | Extrai erros críticos de syslog | Arquivo filtrado |

### 📋 Inventário

| Script | Descrição | Informações Coletadas |
|--------|-----------|----------------------|
| [`system-inventory.sh`](linux/inventory/system-inventory.sh) | Inventário completo de hardware/software | CPU, RAM, Disco, OS, Kernel |

### 🌐 Rede

| Script | Descrição | Função |
|--------|-----------|--------|
| [`port-scanner.py`](linux/network/port-scanner.py) | Scanner de portas abertas em range de IPs | Auditoria de segurança |
| [`network-diagnostics.sh`](linux/network/network-diagnostics.sh) | Diagnóstico completo de conectividade | Troubleshooting |

---

## 🪟 Scripts Windows (PowerShell)

### 🏢 Active Directory

| Script | Descrição | Uso |
|--------|-----------|-----|
| [`ad-users-report.ps1`](windows/active-directory/ad-users-report.ps1) | Relatório de usuários do AD com status | Auditoria mensal |

### 💻 Sistema

| Script | Descrição | Função |
|--------|-----------|--------|
| [`disk-cleanup.ps1`](windows/system/disk-cleanup.ps1) | Limpeza de arquivos temporários e cache | Liberação de espaço |

---

## 🐍 Scripts Cross-Platform (Python)

### 📊 Inventário

| Script | Descrição | Plataformas |
|--------|-----------|-------------|
| [`system-info-collector.py`](cross-platform/inventory/system-info-collector.py) | Coleta informações de sistema em JSON | Linux, Windows, macOS |

---

## 🚀 Como Usar

### Pré-requisitos

**Linux:**
- Bash 4.0+
- Python 3.8+ (para scripts .py)
- Permissões adequadas (alguns scripts requerem sudo)

**Windows:**
- PowerShell 5.1+
- Permissões de administrador (quando aplicável)

### Execução Básica

```bash
# Tornar executável (Linux)
chmod +x script.sh

# Executar
./script.sh

# Ver ajuda
./script.sh --help
```

### Exemplo: Backup com Rotação

```bash
cd linux/backup
chmod +x backup-rotation.sh

# Executar backup do diretório /var/www
./backup-rotation.sh /var/www /backup/destino

# Verificar logs
tail -f /var/log/backup-rotation.log
```

---

## ⚠️ Avisos Importantes

- 🔒 **Sempre teste em ambiente de desenvolvimento** antes de produção
- 💾 **Faça backup antes de executar** scripts que modificam dados
- 🔐 **Revise permissões e credenciais** antes de usar
- 📝 **Leia a documentação** de cada script (header + README)
- 🚨 **Scripts requerem adaptação** para seu ambiente específico

---

## 📚 Documentação

Cada script contém:
- **Header com descrição, autor, versão, data**
- **Variáveis configuráveis** claramente marcadas
- **Tratamento de erros** com códigos de saída apropriados
- **Logging** de operações críticas
- **Função `usage()`** com exemplos de uso

Exemplo de header padrão:

```bash
#!/bin/bash
#
# Script: backup-rotation.sh
# Descrição: Backup automático com rotação de 7 dias
# Autor: Rafael Passos Guimarães
# Data: 2025-02-08
# Versão: 2.1
#
# Uso: ./backup-rotation.sh <origem> <destino>
# Exemplo: ./backup-rotation.sh /var/www /backup
#
```

---

## 🎓 Casos de Uso Reais

### Cenário 1: Backup Diário Automatizado
**Problema:** Backups manuais inconsistentes, sem rotação  
**Solução:** `backup-rotation.sh` via cron  
**Resultado:** 100% de confiabilidade, economia de 2h/semana

### Cenário 2: Monitoramento Proativo de Disco
**Problema:** Servidores ficando sem espaço sem aviso  
**Solução:** `disk-space-monitor.sh` com alertas por email  
**Resultado:** Zero incidentes de disco cheio em 12 meses

### Cenário 3: Onboarding de 50+ Usuários
**Problema:** Criação manual de usuários demorava 1 semana  
**Solução:** `bulk-user-creation.sh` com CSV  
**Resultado:** Redução para 15 minutos

---

## 🔐 Segurança

- Scripts **não contém credenciais hardcoded**
- Use variáveis de ambiente ou arquivos de configuração separados
- Implemente rotação de logs para evitar crescimento excessivo
- Limite permissões de execução (`chmod 750` em vez de `777`)
- Valide todas as entradas do usuário antes de processar

Veja [SECURITY.md](docs/SECURITY.md) para práticas detalhadas.

---

## 🤝 Contribuindo

Sugestões e melhorias são bem-vindas! Se você:
- Encontrou um bug
- Tem uma otimização
- Quer adicionar um novo script

Abra uma issue ou pull request.

---

## 📄 Licença

MIT License — veja [LICENSE](LICENSE) para detalhes.

**TL;DR:** Use livremente, modifique, adapte. Atribuição apreciada mas não obrigatória.

---

## 👤 Autor

**Rafael Passos Guimarães**

Analista de Infraestrutura | 15+ anos em TI | Linux & Windows Server Specialist

- 💼 LinkedIn: [@rapassos](https://linkedin.com/in/rapassos)
- 🐙 GitHub: [@rapassos](https://github.com/rapassos)
- 📧 Email: rapassos@gmail.com

---

## 🌟 Agradecimentos

Scripts desenvolvidos e refinados ao longo de experiências em:
- **WEG Equipamentos Elétricos** (2005-2020) — 13 anos em infraestrutura de TI
- **CIE Autometal** (2023-presente) — Aplicação de automação em ambiente industrial

---

> 💡 **Filosofia:** "Automatize tarefas repetitivas para liberar tempo para resolver problemas complexos. Scripts bem documentados são conhecimento compartilhado que sobrevive à rotatividade de equipes."
