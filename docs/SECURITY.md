# Considerações de Segurança

## 🔒 Princípios Gerais

1. **NUNCA** faça hardcode de credenciais em scripts
2. **SEMPRE** valide inputs de usuário
3. **USE** variáveis de ambiente para dados sensíveis
4. **LIMITE** permissões de arquivos adequadamente
5. **TESTE** em ambiente de desenvolvimento primeiro

---

## 🛡️ Boas Práticas por Categoria

### Credenciais e Secrets

```bash
# ❌ ERRADO - Hardcoded
DB_PASSWORD="senha123"

# ✅ CORRETO - Variável de ambiente
DB_PASSWORD="${DB_PASSWORD}"

# ✅ CORRETO - Arquivo de config separado
source /etc/scripts/config.env
```

### Permissões de Arquivos

```bash
# Scripts
chmod 750 script.sh    # rwxr-x---

# Diretórios
chmod 755 /scripts     # rwxr-xr-x

# Logs
chmod 640 app.log      # rw-r-----

# Configs com credenciais
chmod 600 config.env   # rw-------
```

### Validação de Inputs

```bash
# Sempre valide argumentos
if [[ ! "$1" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    echo "Input inválido"
    exit 1
fi

# Evite command injection
username=$(echo "$input" | tr -cd '[:alnum:]')
```

---

## 📋 Checklist de Segurança

Antes de usar qualquer script em produção:

- [ ] Credenciais removidas ou externalizadas
- [ ] Inputs validados e sanitizados
- [ ] Permissões de arquivo adequadas
- [ ] Logging habilitado
- [ ] Tratamento de erros implementado
- [ ] Testado em ambiente seguro
- [ ] Documentação de uso revisada
- [ ] Princípio do menor privilégio aplicado

---

## ⚠️ Avisos Específicos

### Scripts de Backup

- Backups podem conter dados sensíveis
- Criptografe backups se contiverem informações críticas
- Não envie backups não criptografados pela rede
- Implemente rotação para evitar acúmulo excessivo

### Scripts de Rede

- Scanner de portas deve ser usado APENAS em redes autorizadas
- Scanning não autorizado pode violar leis locais
- Mantenha logs de uso para auditoria

### Scripts de Gestão de Usuários

- Senhas geradas devem ser transmitidas com segurança
- Delete arquivos temporários de credenciais após uso
- Force mudança de senha no primeiro login
- Revise grupos e permissões criados

---

## 🔐 Criptografia de Backups

Exemplo de backup criptografado com GPG:

```bash
tar czf - /data | gpg --encrypt --recipient admin@example.com > backup.tar.gz.gpg
```

Restauração:

```bash
gpg --decrypt backup.tar.gz.gpg | tar xzf -
```

---

## 📊 Auditoria e Logging

Todos os scripts incluem logging. Revise logs regularmente:

```bash
# Logs de backup
tail -f /var/log/backup-rotation.log

# Logs de monitoramento
tail -f /var/log/disk-monitor.log

# Logs de criação de usuários
tail -f /var/log/bulk-user-creation.log
```

---

## 🆘 Reportar Vulnerabilidades

Se encontrar uma vulnerabilidade de segurança nestes scripts:

1. **NÃO** abra issue pública
2. Envie email para: rapassos@gmail.com
3. Inclua descrição detalhada e steps to reproduce
4. Aguarde resposta antes de divulgar publicamente

---

## 📚 Referências

- [OWASP Cheat Sheet](https://cheatsheetseries.owasp.org/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)
- [Linux Security HOWTO](https://tldp.org/HOWTO/Security-HOWTO/)
