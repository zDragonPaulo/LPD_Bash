#!/bin/bash

# Função para limpar o ecrã e dar um ar profissional
clear

while true; do
    echo "======================================"
    echo "       MENU PRINCIPAL DE GESTÃO       "
    echo "======================================"
    echo "1) Relatório de Utilizadores (Logs)"
    echo "2) Realizar Backup de Ficheiros"
    echo "3) Sair"
    echo "======================================"
    
    read -p "Escolha uma opção [1-3]: " OPCAO

    case $OPCAO in
        1)
            echo -e "\n--- A abrir Relatório de Logs ---"
            # Aqui chamas o teu script de logs
            ./script2.sh 
            ;;
        2)
            echo -e "\n--- A abrir Ferramenta de Backup ---"
            # Aqui chamas o teu script de backup
            ./backups.sh
            ;;
        3)
            echo "A sair... Até à próxima!"
            exit 0
            ;;
        *)
            echo -e "\n[ERRO] Opção inválida! Tenta novamente."
            sleep 2
            clear
            ;;
    esac
done