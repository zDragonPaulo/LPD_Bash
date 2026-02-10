#!/bin/bash

read -p 'Introduzir o mês: ' mes1
read -p 'Introduzir o dia de início: ' dia_inicio
read -p 'Introduzir o dia de fim: ' dia_fim
read -p 'Introduzir a hora de início (00:00:00): ' hora_inicio
read -p 'Introduzir a hora de fim (00:00:00): ' hora_fim

# Usamos o awk com variáveis passadas por -v
awk -v m="$mes1" -v di="$dia_inicio" -v df="$dia_fim" -v hi="$hora_inicio" -v hf="$hora_fim" '
$1 == m && $2 >= di && $2 <= df {
    # Se estiver no dia de início, verifica a hora inicial
    if ($2 == di && $3 < hi) next;
    # Se estiver no dia de fim, verifica a hora final
    if ($2 == df && $3 > hf) next;
    # ~ significa que contêm
    if ($6 ~ /[Ii]nvalid/ || $6 ~ /[Ff]ailed/) {
        print $0
        }
}' auth.log