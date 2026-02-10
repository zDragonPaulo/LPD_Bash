#!/bin/bash

# Função para processar os logs
gerar_relatorio_ips() {
    local m=$1 di=$2 df=$3 hi=$4 hf=$5

    echo -e "\n--- Relatório de Tentativas Falhadas por IP ---"
    echo "Intervalo: $di de $m ($hi) até $df de $m ($hf)"
    echo "-----------------------------------------------"

    awk -v m="$m" -v di="$di" -v df="$df" -v hi="$hi" -v hf="$hf" '
    # 1. Filtro de Tempo (igual ao anterior)
    $1 == m && $2 >= di && $2 <= df {
        if ($2 == di && $3 < hi) next;
        if ($2 == df && $3 > hf) next;

        # 2. Filtrar apenas linhas de falha (Invalid ou Failed)
        if ($0 ~ /[Ii]nvalid/ || $0 ~ /[Ff]ailed/) {
            
            # 3. Extrair o IP usando Expressão Regular
            # Procura por um padrão de IP (ex: 192.168.1.1) na linha completa ($0)
            if (match($0, /[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
                ip = substr($0, RSTART, RLENGTH)
                # Pergunta: "Eu já tenho o nome '192.168.1.50' na minha lista?"
                # Resposta: "Não."
                # Ação: Escreve 192.168.1.50 na folha e mete o número 1 à frent
                contagem[ip]++
            }
        }
    }
    
    # 4. Bloco END: Executa depois de ler o ficheiro todo
    END {
        printf "%-20s | %s\n", "Endereço IP", "Tentativas"
        print "-----------------------------------------------"
        for (ip in contagem) {
            printf "%-20s | %d\n", ip, contagem[ip]
        }
    }' auth.log
}

# --- Início do Script (Input do utilizador) ---

read -p 'Mês (ex: Jan): ' mes
read -p 'Dia de início: ' d_ini
read -p 'Dia de fim: ' d_fim
read -p 'Hora de início (00:00:00): ' h_ini
read -p 'Hora de fim (00:00:00): ' h_fim


read -p 'Introduza o nome para guardar o relatório (ex: relatorio): ' NOME_BASE
# Definimos os nomes finais
FICHEIRO_TXT="${NOME_BASE}.txt"
FICHEIRO_SIG="${NOME_BASE}.sig"

# Chamada da função passando as variáveis
gerar_relatorio_ips "$mes" "$d_ini" "$d_fim" "$h_ini" "$h_fim" > "$FICHEIRO_TXT"

if [ -f "$FICHEIRO_TXT" ]; then
    # O sha1sum gera o hash. O awk isola apenas a primeira coluna (o hash em si)
    sha1sum "$FICHEIRO_TXT" | awk '{print $1}' > "$FICHEIRO_SIG"
    echo "Sucesso!"
    echo "Ficheiro de texto: $FICHEIRO_TXT"
    echo "Ficheiro de assinatura: $FICHEIRO_SIG"
else
    echo "Erro: O ficheiro $FICHEIRO_TXT não foi criado. Verifique as permissões."
fi