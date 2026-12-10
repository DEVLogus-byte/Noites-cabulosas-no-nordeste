# Noites Cabulosas (Demo) — Godot 4.3+

Autor: **Lucas Pyetro da Silva Nunes** (equipe de 1 pessoa — GDD de 1 página).

> Trabalho Final: veja `docs/REQUISITOS_TRABALHO_FINAL.md` (onde está cada requisito), `docs/USO_DE_IA.md` e `docs/ITCH_DESCRICAO.md`.

## Telas (cenas)
`title.tscn` (inicial) → `game.tscn` (jogo) · `credits.tscn` · `controls.tscn` · `settings.tscn` · `victory.tscn` · `defeat.tscn`.

Top-down 2D em estilo GBA (resolução 240x160, escala inteira), furtividade num casarão invadido pelos capangas do Lampião.
Tudo é desenhado/sonorizado por código: **não há assets externos**.

## Como abrir
1. Abra o Godot 4.3 ou mais novo → *Import* → selecione `project.godot`.
2. Aperte **F5**.

## Controles
| Ação | Teclado | Controle |
|---|---|---|
| Mover | WASD / Setas | D-pad / analógico |
| Correr (faz barulho!) | Shift ou X | B |
| Interagir / esconder-se / estrangular (segurar) | E, Z ou Espaço | A |
| Confirmar menus | Enter (ou clique) | Start / A |
| Corrida: faixa / pulo | W/S ou setas / E, Espaço | D-pad / A |
| Voltar ao título | Esc | |

## Como jogar
- **Fase 1 (casarão):** ache a chave e abra a porta trancada — o chão da sala cede e você cai.
- **Fase 2 (porão):** ache a chave, abra o portão e passe por ele. É uma armadilha: cutscene com o **Lampião** e dois capangas.
- **Cutscene da cela:** o Lampião mostra um casal (um rapaz e uma moça) e faz um "jogo": você escolhe quem poupar.
  Poupar um = o outro morre; não escolher ninguém = os dois morrem. As mortes acontecem fora da tela (só som e tela preta).
  A escolha aparece na tela de fim.
- **Fase 3 (a cela):** leia a carta embaixo do travesseiro, monte o gancho (cabo da cama de ferro, arame do balde, pano do cobertor),
  espere o guarda virar de costas e **segure E na grade** para pescar a chave do cinto dele (se ele virar, leva tiro).
  Abra a cela, pegue o guarda pelas costas (estrangulando) e fique com a **chave da saída**.
- **Fase 4 (a fuga):** capangas armados e você **sem armas**. Ache a chave do portão no quarto do Lampião e fuja.
- **Final (fases 5 e 6):**
  1. **O encontro:** no pátio, o Lampião tenta fugir deixando você como culpado. Ao te ver, percebe que o plano falhou e chama os capangas
     que sobraram (quantos você deixou vivos). Se você matou todos, ele só foge, dizendo que pode ter perdido os capangas, mas você não o mata.
  2. **A floresta (corrida):** você corre para a direita atrás dele. **W/S ou setas** trocam de faixa; **E/Espaço** pula.
     Desvie de troncos e cactos (pulando), de pedras (trocando de faixa) e dos **tiros que ele dá para trás**. Tropeçar te atrasa
     e aproxima os capangas. Ao alcançá-lo, ele tropeça e perde a arma.
  3. **A captura:** com capangas vivos, você pega a arma e faz o Lampião de **refém**, mas a **polícia chega** antes do disparo.
     Sem capangas vivos, ele diz que você será culpado e preso de qualquer jeito, e você o **mata**.
  4. **O epílogo:** a mansão ao fundo, a polícia em volta no escuro e um texto sobre o que aconteceu com você:
     - **Lampião vivo:** você sai **livre** e recebe uma carta de quem você poupou (se poupou alguém).
     - **Lampião morto + poupou alguém:** você é preso, mas só por alguns meses: o rapaz paga a **fiança** (e manda carta) ou a moça convence os
       pais dele a pagarem (e manda carta).
     - **Lampião morto + não poupou ninguém:** sem fiança e sem carta; você cumpre a **pena inteira**.
  5. Termina na cena **OBRIGADO POR JOGAR**.

### Furtividade, vida e alarme
- Capangas têm **cone de visão**, **audição** (correr chama atenção) e perseguem. Esconda-se embaixo de **mesas e camas** (E).
- **Vida:** barra com 3 segmentos. Cada tiro/facada que você leva tira 1 segmento. **Kit médico** devolve 1; **comidas típicas**
  (cuscuz, queijo coalho, tapioca, rapadura, paçoca, carne de sol) devolvem meio segmento.
- **Sem armas:** por enquanto o jogador não usa arma nenhuma; os capangas continuam atirando.
  (Para devolver o revólver, mude `WEAPONS_ENABLED` para `true` em `scripts/game.gd`.)
- **Estrangular leva tempo:** perto de um capanga que **não te viu**, **segure E por ~2,5 s**. Soltar antes cancela
  (ele fica desconfiado); se outro capanga te vir, a cena é descoberta e ele te persegue. O esperneio faz um barulhinho.
- **Corpo achado = alarme:** se um capanga vê um corpo, **todos os capangas da fase** entram em alerta, enxergam mais longe e te procuram.

### Saves
- **Autosave no início de cada fase** (um slot). No título, **CONTINUAR** volta ao início da fase salva, com a sua escolha da cutscene.
- **JOGAR** recomeça (e o autosave da fase 1 sobrescreve o anterior). **ESC** volta ao título durante o jogo.
- **CONTINUAR** abre o **seletor de fases**: libera todas as fases até a mais avançada que você já alcançou (ANDAR 1 a 5) e começa no último checkpoint.
- Perder leva à cena de **derrota** (tentar de novo continua do início da fase). Vencer leva à cena de **vitória**.
- Arquivo: `user://noites_cabulosas.save`. Na versão web, fica guardado no navegador (IndexedDB) daquele site.

## Sprites
Protagonista, capangas e Lampião são **AnimatedSprite2D com spritesheets em PNG** (`assets/sprites/`, células de 32x40; linhas = 4 direções x idle/walk/run). Os `SpriteFrames` ficam em `assets/sprites/*_frames.tres` (gerados por `tools/bake_frames.gd`) e a cena `scenes/personagens.tscn` mostra os `AnimatedSprite2D` na árvore de nós do editor (ver `docs/REQUISITOS_TRABALHO_FINAL.md`). As imagens são geradas por `tools/bake_sprites.gd` a partir de `scripts/art.gd`; para mudar o visual, edite o PNG ou o `art.gd` e rode a ferramenta de novo.

## Estrutura
- `scripts/level_data.gd` — **mapas, móveis, itens e rotas dos capangas das 4 fases** (edite aqui para criar fases).
- `scripts/level.gd` — lógica da fase (colisão, esconder, porta, chão que quebra, câmera, escuridão).
- `scripts/monster.gd` — IA e sprite dos capangas (patrulha, investigar, perseguir, procurar). Constantes no topo para balancear.
- `scripts/cutscene.gd` — cutscenes (emboscada, cela e a escolha); `scripts/cell_level.gd` — a fase da cela; `scripts/art.gd` — sprites (inclui o Lampião).
- `scripts/save_game.gd` — sistema de saves; `scripts/player.gd`, `tile_layer.gd`, `furniture.gd`, `overlay.gd`, `hud.gd`, `screens.gd`, `pixel_font.gd`, `game.gd`, `main.gd`.

## Ajustes rápidos
- Dificuldade: `VISION`, `HALF_FOV`, `NOISE_RADIUS`, `CHASE_SPEED` em `monster.gd`; `WALK`/`RUN` em `player.gd`.
- Raio da lanterna: `radius` em `level.gd` (`_update_darkness`).

## Exportar para HTML5 (Web)
O projeto já vem com o preset **Web** em `export_presets.cfg`, configurado para gerar `index.html`
(sem threads, então roda em qualquer hospedagem, inclusive itch.io, GitHub Pages e Netlify).

1. No Godot: *Projeto → Exportar…* → preset **Web** → **Exportar Projeto** (já aponta para `build/web/index.html`).
   - Na primeira vez, instale os *Export Templates* em *Editor → Gerenciar Modelos de Exportação*.
   - Ou por linha de comando: `godot --headless --export-release "Web" build/web/index.html`
2. Hospede a pasta `build/web/` inteira (`index.html`, `.js`, `.wasm`, `.pck`...).
3. Para testar localmente **não abra o index.html com duplo clique** (o navegador bloqueia o .wasm em `file://`).
   Rode na pasta `build/web/`: `python3 -m http.server 8000` e abra http://localhost:8000
