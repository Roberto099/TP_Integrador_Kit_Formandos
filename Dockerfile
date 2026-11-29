FROM python:3.13-slim

WORKDIR /app

# Copiar primeiro as dependências
COPY requirements.txt .

# Instalar as dependências
RUN pip install --no-cache-dir -r requirements.txt

# Copiar a aplicação
COPY app.py .

# Criar utilizador sem privilégios e preparar a pasta de dados
RUN useradd --create-home appuser \
    && mkdir -p /data \
    && chown -R appuser:appuser /app /data

# Executar como utilizador sem privilégios
USER appuser

EXPOSE 8000

CMD ["python", "-m", "uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
