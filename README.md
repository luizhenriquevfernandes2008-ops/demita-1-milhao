# Demita 1 Milhão de Funcionários

Você é o chefe da Tchau S.A. e o conselho quer **1 milhão de demitidos até sexta**. Comece chutando um por um pela janela e termine com turbinas, canhões e foguetes fazendo o serviço.

![Chute](docs/chute.jpg)

## Baixar

Pegue o zip do seu sistema na [página de versões](../../releases/latest), extraia e abra. Não precisa instalar nada.

- **Windows:** `Demita 1 Milhao.exe`. O jogo não tem assinatura digital, então o Windows pode mostrar um aviso na primeira vez.
- **Linux:** `demita.x86_64`

## O que tem

- 59 upgrades, de sapato social a perna nuclear
- Uma pilha de demitidos que cresce na rua até a sua janela
- Um prédio que muda por fora e por dentro a cada nível
- Filial na Lua e no centro da galáxia
- Coop para até 4 pessoas
- Um easter egg que só aparece de vez em quando

| | |
|---|---|
| ![Menu](docs/menu.jpg) | ![Escritório](docs/escritorio.jpg) |
| ![Viagem](docs/viagem.jpg) | ![Lua](docs/lua.jpg) |

## Controles

| Tecla | Ação |
|---|---|
| WASD, Shift, Espaço | Andar, correr, pular |
| Clique | Chutar (pode segurar) |
| E | Comprar no totem |
| Botão direito | Soprador (depois de comprar) |
| Q | Reunião surpresa (depois de comprar) |
| Esc | Pausa |

## Jogar com amigos

Uma pessoa cria a sala em **Jogar com amigos** e manda o código; os outros digitam. Se não conectar pela internet, veja a ajuda no [LEIA-ME.txt](LEIA-ME.txt).

## Abrir o projeto

Feito em [Godot 4.8](https://godotengine.org). Abra o `project.godot` e aperte F5. Os modelos são gerados por scripts do Blender na pasta `art/`:

```bash
blender -b -P art/export.py
```

## Créditos

- Sons: gravações CC0 do BigSoundBank e do OpenGameArt ([lista](assets/sons/CREDITOS.txt))
- Fontes: Lilita One ([OFL](assets/fontes/LilitaOne-OFL.txt)) e Noto Sans ([licença](assets/fontes/LICENSE))
- Godot Engine ([MIT](https://godotengine.org/license))
