#!/bin/bash

# Função para limpar o ecrã e dar um ar profissional
clear
# 1. Registar o tempo de início (em segundos)
START_TIME=$(date +%s)

# 2. Criar uma variável para guardar o histórico da sessão
HISTORICO_SESSAO=""
while true; do
    echo "======================================"
    echo "       MENU PRINCIPAL DE GESTÃO       "
    echo "======================================"
    echo "1) Relatório de Tentativas de Login"
    echo "2) Relatório de Tentativas de Login por IP "
    echo "3) Relatório de Tentativas de Login por IP entre dois tempos "
    echo "4) Relatório de Tentativas de Login por IP entre dois tempos (Com a primeira e ultima tentativa)"
    echo "5) Backup Completo de Pasta com Password"
    echo "6) Backup Filtrado de Pasta com Password (TXT, JPG, DOCX, PDF)"
    echo "7) Sair"
    echo "======================================"
    
    read -p "Escolha uma opção [1-7]: " OPCAO
    # Adicionar a opção escolhida ao histórico
    HISTORICO_SESSAO="$HISTORICO_SESSAO $OPCAO"

    case $OPCAO in
        1)
            echo -e "\n--- Tentativas de Login ---"
            ./script1.sh 
            ;;
        2)
            echo -e "\n--- Tentativas de Login por IP ---"
            ./script2.sh
            ;;
        3)
            echo -e "\n --- Tentativas de Login por IP entre dois tempos ---"
            ./script3.sh
            ;;
        4) 
            echo -e "\n --- Tentativas de Login por IP entre dois tempos (Com a primeira e ultima tentativa) ---"
            ./script4.sh
            ;;
        5)
            echo -e "\n --- Backups com Password ---"
            ./script5.sh
            ;;
        6)
            echo -e "\n --- Backups com Password e Filtro ---"
            ./script6.sh
            ;;
        7)
            # --- Lógica de Saída ---
            
            # Calcular tempo decorrido
            END_TIME=$(date +%s)
            TEMPO_TOTAL=$(( END_TIME - START_TIME ))
            
            # Limpar o ecrã
            clear
            
            echo "==============================================="
            echo "            RESUMO DA SESSÃO"
            echo "==============================================="
            echo "Tempo total de execução: $TEMPO_TOTAL segundos"
            echo "Instruções utilizadas nesta sessão:$HISTORICO_SESSAO"
            echo "==============================================="
            
            exit 0
            ;;
        *)
            echo -e "\n[ERRO] Opção inválida! Tenta novamente."
            sleep 2
            clear
            ;;
    esac
done