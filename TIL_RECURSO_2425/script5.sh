#!/bin/bash

gerar_backup_com_pass() {
    # 1. Solicitar caminhos
    read -p "Caminho da pasta de origem: " ORIGEM
    read -p "Caminho do destino: " DESTINO
    
    if [ ! -d "$ORIGEM" ]; then
        echo "Erro: Origem não existe."
        exit 1
    fi
    mkdir -p "$DESTINO"

    # 2. Solicitar Password
    # O comando 'read -s' esconde o que o utilizador digita por segurança
    read -s -p "Defina a password para o backup: " PASS
    echo "" # Apenas para saltar linha depois da pass

    NOME_ZIP="${DESTINO}/backup_completo_$(date +%Y%m%d).zip"

    # 3. Criar Backup com compressão e password
    # -p: define a password | -r: recursivo
    zip -P "$PASS" -r "$NOME_ZIP" "$ORIGEM" > /dev/null

    # 4. Definir Permissões (Owner: rwx | Group: r-x | Others: r-x)
    # rwx r-x r-x = 755
    if [ -f "$NOME_ZIP" ]; then
        chmod 755 "$NOME_ZIP"
        echo "Backup criado em: $NOME_ZIP"
        ls -l "$NOME_ZIP"
    fi
}

gerar_backup_com_pass