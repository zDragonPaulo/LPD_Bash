#!/bin/bash
gerar_relatorio_tentativas_login() {
awk '{if ($6 ~ /[Ii]nvalid/ || $6 ~ /[Ff]ailed/) print $0}' auth.log
}

gerar_relatorio_tentativas_login