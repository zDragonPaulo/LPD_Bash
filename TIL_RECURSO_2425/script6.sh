#!/bin/bash

gerar_backup_seletivo() {
    read -p "Caminho da pasta de origem: " ORIGEM
    read -p "Caminho do destino: " DESTINO
    
    [ ! -d "$ORIGEM" ] && echo "Erro!" && exit 1
    mkdir -p "$DESTINO"

    # 1. Menu de Extensões
    echo "Selecione as extensões (separe por espaços): TXT DOCX PDF JPG"
    read -p "Extensões escolhidas: " SELECAO

    read -s -p "Defina a password para o backup: " PASS
    echo ""

    NOME_ZIP="${DESTINO}/backup_seletivo_$(date +%Y%m%d).zip"

    # 2. Construir o filtro para o comando find
    # Transformamos "TXT PDF" em "-name *.TXT -o -name *.PDF"
    FILTRO=""
    for ext in $SELECAO; do
        if [ -z "$FILTRO" ]; then
            FILTRO="-name *.$ext -o -name *.${ext,,}" # Apanha MAIÚSCULAS e minúsculas
        else
            FILTRO="$FILTRO -o -name *.$ext -o -name *.${ext,,}"
        fi
    done

    # 3. Executar o backup apenas com os ficheiros encontrados
    # Usamos o find para listar e o zip para empacotar
    find "$ORIGEM" -maxdepth 1 -type f \( $FILTRO \) -print0 | xargs -0 zip -P "$PASS" "$NOME_ZIP" > /dev/null

    # 4. Ajustar permissões (755)
    if [ -f "$NOME_ZIP" ]; then
        chmod 755 "$NOME_ZIP"
        echo "Backup seletivo concluído com sucesso!"
        ls -l "$NOME_ZIP"
    else
        echo "Nenhum ficheiro correspondente foi encontrado."
    fi
}

gerar_backup_seletivo