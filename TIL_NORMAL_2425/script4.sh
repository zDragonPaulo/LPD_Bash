#!/bin/bash

read -p 'Mês (ex: Jan): ' mes
read -p 'Dia de início: ' d_ini
read -p 'Dia de fim: ' d_fim
read -p 'Hora de início (00:00:00): ' h_ini
read -p 'Hora de fim (00:00:00): ' h_fim

gerar_relatorio_utilizadores() {
    local m=$1 di=$2 df=$3 hi=$4 hf=$5

    awk -v m="$m" -v di="$di" -v df="$df" -v hi="$hi" -v hf="$hf" '
    # 1. Filtro de Tempo
    $1 == m && $2 >= di && $2 <= df {
        if ($2 == di && $3 < hi) next;
        if ($2 == df && $3 > hf) next;

        # 2. Identificar Utilizadores Inválidos
        if ($0 ~ /[Ii]nvalid user/) {
            # O nome vem logo a seguir a "user"
            match($0, /[Ii]nvalid user [^ ]+/)
            # Extraímos a parte encontrada e cortamos as palavras fixas
            temp = substr($0, RSTART, RLENGTH)
            split(temp, partes, " ")
            user = partes[3] 
            
            tentativas[user]++
            validade[user] = "NÃO (Inexistente)"
        } 
        
        # 3. Identificar Falhas de Password (Users Válidos)
        else if ($0 ~ /[Ff]ailed password for/) {
            # O nome vem logo a seguir a "for"
            # O padrão [^ ]+ significa "apanha todos os caracteres até ao próximo espaço"
            match($0, /[Ff]ailed password for [^ ]+/)
            temp = substr($0, RSTART, RLENGTH)
            split(temp, partes, " ")
            user = partes[4]

            # Só marcamos como Válido se ele ainda não tiver sido marcado como Inválido
            tentativas[user]++
            if (!(user in validade)) {
                validade[user] = "SIM (Válido)"
            }
        }
    }

    END {
        printf "%-20s | %-12s | %s\n", "Utilizador", "Tentativas", "Válido no Sistema?"
        print "------------------------------------------------------------------"
        for (u in tentativas) {
            if (u != "") {
                printf "%-20s | %-12d | %s\n", u, tentativas[u], validade[u]
            }
        }
    }' auth.log
}
read -p 'Introduza o nome para guardar o relatório (ex: relatorio): ' NOME_BASE
# Definimos os nomes finais
FICHEIRO_TXT="${NOME_BASE}.txt"
FICHEIRO_SIG="${NOME_BASE}.sig"

gerar_relatorio_utilizadores "$mes" "$d_ini" "$d_fim" "$h_ini" "$h_fim"> "$FICHEIRO_TXT"

if [ -f "$FICHEIRO_TXT" ]; then
    # O sha1sum gera o hash. O awk isola apenas a primeira coluna (o hash em si)
    sha1sum "$FICHEIRO_TXT" | awk '{print $1}' > "$FICHEIRO_SIG"
    echo "Sucesso!"
    echo "Ficheiro de texto: $FICHEIRO_TXT"
    echo "Ficheiro de assinatura: $FICHEIRO_SIG"
else
    echo "Erro: O ficheiro $FICHEIRO_TXT não foi criado. Verifique as permissões."
fi