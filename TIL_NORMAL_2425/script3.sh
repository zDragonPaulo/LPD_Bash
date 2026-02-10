#!/bin/bash

read -p 'Mês (ex: Jan): ' mes
read -p 'Dia de início: ' d_ini
read -p 'Dia de fim: ' d_fim
read -p 'Hora de início (00:00:00): ' h_ini
read -p 'Hora de fim (00:00:00): ' h_fim

gerar_relatorio_detalhado() {
    local m=$1 di=$2 df=$3 hi=$4 hf=$5

    awk -v m="$m" -v di="$di" -v df="$df" -v hi="$hi" -v hf="$hf" '
    # 1. Filtro de Tempo
    $1 == m && $2 >= di && $2 <= df {
        if ($2 == di && $3 < hi) next;
        if ($2 == df && $3 > hf) next;

        # 2. Filtrar falhas e capturar IP
        if ($0 ~ /[Ii]nvalid/ || $0 ~ /[Ff]ailed/) {
            if (match($0, /[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
                ip = substr($0, RSTART, RLENGTH)
                
                # Criar a string da data atual da linha
                data_atual = $1 " " $2 " " $3

                # 3. Lógica de Primeira e Última tentativa
                contagem[ip]++

                # Se for a primeira vez que vemos este IP, esta é a primeira data
                if (!(ip in primeira_vez)) {
                    primeira_vez[ip] = data_atual
                }
                # A última vez será sempre a data da linha atual (pois o log é cronológico)
                ultima_vez[ip] = data_atual
            }
        }
    }

    END {
        printf "%-18s | %-10s | %-20s | %-20s\n", "Endereço IP", "Tentativas", "Primeira Vez", "Última Vez"
        print "------------------------------------------------------------------------------------------"
        for (ip in contagem) {
            printf "%-18s | %-10d | %-20s | %-20s\n", ip, contagem[ip], primeira_vez[ip], ultima_vez[ip]
        }
    }' auth.log
}

read -p 'Introduza o nome para guardar o relatório (ex: relatorio): ' NOME_BASE
# Definimos os nomes finais
FICHEIRO_TXT="${NOME_BASE}.txt"
FICHEIRO_SIG="${NOME_BASE}.sig"

gerar_relatorio_detalhado "$mes" "$d_ini" "$d_fim" "$h_ini" "$h_fim"> "$FICHEIRO_TXT"

if [ -f "$FICHEIRO_TXT" ]; then
    # O sha1sum gera o hash. O awk isola apenas a primeira coluna (o hash em si)
    sha1sum "$FICHEIRO_TXT" | awk '{print $1}' > "$FICHEIRO_SIG"
    echo "Sucesso!"
    echo "Ficheiro de texto: $FICHEIRO_TXT"
    echo "Ficheiro de assinatura: $FICHEIRO_SIG"
else
    echo "Erro: O ficheiro $FICHEIRO_TXT não foi criado. Verifique as permissões."
fi