#!/bin/sh
# Reduz as peças do r_menu.py para o tamanho de uso (rodar depois de renderizar).
cd "$(dirname "$0")/../assets/ui" || exit 1
f() { ffmpeg -v error -y -i "$1.png" -vf "$2" "_$1.png" && mv "_$1.png" "$1.png"; }
for b in amarelo azul vermelho escuro verde; do f btn_$b scale=192:72; done
f painel scale=434:364; f cartao scale=186:90; f barra scale=102:20; f trilho scale=102:20
f estouro scale=368:-2; f balao scale=430:-2
f pose_chefe crop=230:640:255:165; f pose_cleber crop=330:640:205:150
