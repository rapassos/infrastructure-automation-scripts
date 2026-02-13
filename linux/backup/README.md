# 📦 Scripts de Backup

Scripts para backup automatizado com rotação de arquivos antigos.

## backup-rotation.sh

Realiza backup com compressão tar.gz e remove backups mais antigos que o período de retenção configurado.

### Uso

```bash
./backup-rotation.sh <diretório_origem> <diretório_destino>
```

### Exemplos

```bash
# Backup do diretório web
./backup-rotation.sh /var/www /backup/websites

# Backup de configurações do sistema
./backup-rotation.sh /etc /backup/configs
```

### Configuração

- **Retenção padrão:** 7 dias
- **Log:** `/var/log/backup-rotation.log`
- **Compressão:** tar.gz

### Automação com Cron

```bash
# Backup diário às 2h da manhã
0 2 * * * /usr/local/bin/backup-rotation.sh /var/www /backup/websites
```

### Funcionalidades

- ✅ Compressão automática com tar.gz
- ✅ Rotação baseada em dias de retenção
- ✅ Verificação de integridade do backup
- ✅ Logging detalhado de operações
- ✅ Validação de permissões e espaço

### Saída Esperada

```
==================== INÍCIO DO BACKUP ====================
Origem: /var/www
Destino: /backup/websites/www_2025-02-12_02-00-00.tar.gz
Tamanho da origem: 2.3G
Backup criado com sucesso: www_2025-02-12_02-00-00.tar.gz
Tamanho do backup: 850M
Integridade do backup verificada: OK
==================== FIM DO BACKUP ====================
Iniciando rotação de backups (retenção: 7 dias)
Removendo backup antigo: www_2025-02-05_02-00-00.tar.gz
Rotação de backups concluída
```
