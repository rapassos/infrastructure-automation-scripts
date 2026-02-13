# 📊 Scripts de Monitoramento

Scripts para monitoramento proativo de recursos do sistema.

## disk-space-monitor.sh

Monitora uso de espaço em disco e alerta quando ultrapassa limite configurado.

### Uso

```bash
./disk-space-monitor.sh [limite_percentual]
```

### Exemplos

```bash
# Usar limite padrão (80%)
./disk-space-monitor.sh

# Limite customizado de 85%
./disk-space-monitor.sh 85
```

### Automação com Cron

```bash
# Verificar a cada 15 minutos
*/15 * * * * /usr/local/bin/disk-space-monitor.sh 80
```

---

## cpu-memory-monitor.py

Coleta métricas de CPU e memória com histórico em arquivo CSV.

### Dependências

```bash
pip install psutil --break-system-packages
```

### Uso

```bash
python3 cpu-memory-monitor.py [intervalo_segundos] [duração_minutos]
```

### Exemplos

```bash
# Padrões: 10s de intervalo, 60min de duração
python3 cpu-memory-monitor.py

# Customizado: coletar a cada 5s por 30min
python3 cpu-memory-monitor.py 5 30
```

### Saída

- **Console:** Exibição em tempo real
- **CSV:** `/var/log/monitoring/cpu-memory-YYYYMMDD.csv`

### Campos do CSV

- timestamp
- cpu_total (%)
- memory_percent (%)
- memory_used_gb
- memory_total_gb
- swap_percent (%)
- swap_used_gb
- load_1min

### Thresholds de Alerta

- **CPU:** 80%
- **Memória:** 85%

---

## Visualização de Dados

### Importar CSV no LibreOffice/Excel

1. Abrir LibreOffice Calc
2. File → Open → Selecionar CSV
3. Delimiter: vírgula
4. Criar gráfico a partir dos dados

### Análise com Python

```python
import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv('/var/log/monitoring/cpu-memory-20250212.csv')
df['timestamp'] = pd.to_datetime(df['timestamp'])

# Gráfico de CPU
plt.plot(df['timestamp'], df['cpu_total'])
plt.show()
```
