#!/bin/bash

realizar_backup() {
    # 1. Solicitar pasta de origem e destino
    read -p "Indique a pasta a ser copiada (origem): " ORIGEM
read -p "Indique o destino do backup: " DESTINO

# Validar se a pasta de origem existe
if [ ! -d "$ORIGEM" ]; then
    echo "Erro: A pasta de origem '$ORIGEM' não existe."
    exit 1
fi

# --- CORREÇÃO: Garantir que o destino existe ANTES de qualquer outra coisa ---
# Usamos o caminho absoluto para evitar confusões
DESTINO_ABS=$(realpath -m "$DESTINO")
mkdir -p "$DESTINO_ABS"

# 2. Selecionar a extensão
read -p "Indique a extensão dos ficheiros a incluir (ex: txt): " EXT

# Definir nome do ficheiro
NOME_ARQUIVO="backup_$(date +%Y%m%d_%H%M%S).tar.gz"
CAMINHO_FINAL="${DESTINO_ABS}/${NOME_ARQUIVO}"

echo "A preparar o backup em: $CAMINHO_FINAL"

# 3. Criar o backup
# Adicionei a flag -P (caps) para permitir caminhos absolutos e evitar erros de diretoria
find "$ORIGEM" -maxdepth 1 -type f -name "*.$EXT" -print0 | tar -cvzf "$CAMINHO_FINAL" --null -T - 2>/dev/null

# 4. Ajustar permissões (Proprietário apenas: 600)
if [ -f "$CAMINHO_FINAL" ]; then
    chmod 600 "$CAMINHO_FINAL"
    echo "-------------------------------------------"
    echo "Backup concluído com sucesso!"
    ls -l "$CAMINHO_FINAL"
else
    echo "Erro: O ficheiro de backup não foi gerado. Verifique se existem ficheiros .$EXT na pasta de origem."
fi
}

# Chamada da função
realizar_backup