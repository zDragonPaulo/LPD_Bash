#!/bin/bash

gerar_relatorio_ips(){
    awk '{ if ($0 ~ /[Ii]nvalid/ || $0 ~ /[Ff]ailed/) {
            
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
        END {
        printf "%-20s | %s\n", "Endereço IP", "Tentativas"
        print "-----------------------------------------------"
        for (ip in contagem) {
            printf "%-20s | %d\n", ip, contagem[ip]
        }
    }' auth.log
}
gerar_relatorio_ips