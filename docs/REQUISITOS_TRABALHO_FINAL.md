# Onde cada requisito do Trabalho Final está no projeto

Abra o projeto no Godot (`project.godot`) e use esta tabela para mostrar cada item na apresentação.

| Requisito | Onde está | Como mostrar |
|---|---|---|
| **Tela inicial** (1ª cena, peso 3) | `scenes/title.tscn` (script `scripts/scenes/title_scene.gd`) | É a *Main Scene* (Project Settings > Application > Run) |
| Botão para iniciar o jogo (cena 2) | botão **JOGAR** do título → `scenes/game.tscn` (`scripts/scenes/game_scene.gd`) | O jogo roda dentro da cena `game.tscn` |
| **Créditos** (cena 3, volta ao início) | `scenes/credits.tscn` | Botão **VOLTAR** (ou ESC) |
| **Mapa de comandos** (cena 4, volta ao início) | `scenes/controls.tscn` | Botão **VOLTAR** (ou ESC) |
| **Configurações** (cena 5) | `scenes/settings.tscn` | 3 sliders: GERAL, MÚSICA e EFEITOS |
| **Fim de jogo – vitória** (cena 6, volta ao início) | `scenes/victory.tscn` ("OBRIGADO POR JOGAR" + nome do final) | Terminar o epílogo |
| **Fim de jogo – derrota** (cena 7, volta ao início) | `scenes/defeat.tscn` | Ficar sem vida ou ser pego |
| **Áudio com canais** (Master / trilha / SFX-ambiente) | `default_bus_layout.tres` (painel *Audio* do Godot) + `scripts/game.gd` | Painel inferior *Audio*: buses **Master**, **Music**, **SFX** |
| Trilha sonora e/ou ambiente | `Game._music()` (trilha, bus Music) e `Game._drone()` (ambiente, bus SFX) | Mexer nos sliders das configurações |
| SFX (mín. 1) | `Game._setup_audio()` — `blip`, `alert`, `door`, `shot`, `hurt`, `alarm`, `laugh`... | `Game.sfx("nome")` |
| **Animação** (mín. 3) com `AnimationPlayer` / `AnimatedSprite2D` | **AnimatedSprite2D com spritesheets em imagem** (`assets/sprites/player.png`, `capanga.png`, `lampiao.png`): animações *idle*, *walk* e *run* em 4 direções (`scripts/char_sprite.gd`, usada em `player.gd`, `monster.gd` e `cutscene.gd`). Tochas = **AnimatedSprite2D** (`Art.make_flame()`, 4 quadros). **AnimationPlayer**: corrida na floresta (`runner.gd`, animação *run*) e título (*blink* e *glow*) | Abrir `assets/sprites/*.png`; na cena rodando (Remote), nó `Sprite` do jogador/capanga |
| **Colisão com camadas diferentes** | Project Settings > Layer Names > 2D Physics: 1 paredes, 2 jogador, 3 inimigos, 4 itens, 5 projéteis. Usadas em `level.gd` (`_build_physics`, itens, chave), `player.gd` (*hurtbox*), `monster.gd` (*body_area*), `bullet.gd` | Inspector de um nó `Area2D` > Collision > Layer/Mask |
| (Optativo) **Parallax** | **cena** `scenes/floresta_parallax.tscn` (`ParallaxBackground` com 5 `ParallaxLayer`: céu, colinas, árvores longe/perto, chão), instanciada por `scripts/runner.gd`; desenho em `scripts/forest_layer.gd` | Cena da corrida na floresta: camadas se movem em velocidades diferentes |
| (Optativo) **Shader** | `Level.DARK_SHADER` em `scripts/level.gd`: escuridão com lanterna em faixas e *dither* | Remote tab: `ColorRect` com `ShaderMaterial` |
| Forma de perder ou vencer | Derrota: vida zera, é pego ou os capangas te alcançam na corrida. Vitória: terminar o final (3 finais possíveis) | — |
| Explicação do jogo e como jogar | `README.md` e a cena de comandos | — |

## Mapa rápido do código
- `scripts/game.gd` (autoload `Game`): troca de cenas com fade, teclas, áudio, configurações.
- `scripts/level.gd`: uma fase (mapa, física, itens, alarme, estrangular). `cell_level.gd` = fase da cela.
- `scripts/monster.gd`: IA dos capangas. `scripts/player.gd`: jogador.
- `scripts/cutscene.gd`: cutscenes (emboscada, cela, encontro e captura). `scripts/runner.gd`: corrida na floresta. `scripts/epilogue.gd`: finais e cartas. `scripts/level_data.gd`: mapas das 4 fases.
- `scripts/save_game.gd`: autosave (guarda também a fase mais avançada, usada pelo seletor de fases).
- `scripts/char_sprite.gd`: monta o `SpriteFrames` a partir das spritesheets. `tools/bake_sprites.gd`: gera os PNGs a partir do desenho por código (`godot --headless --path . -s tools/bake_sprites.gd`).
- `scenes/level_select.tscn`: seletor de fases (botão CONTINUAR). `scripts/pixel_button.gd` / `pixel_slider.gd`: controles de UI.

## Lembretes de entrega (do enunciado)
- Jogo jogável no navegador via **Itch.io** (envie `noites_cabulosas_web.zip`, tipo *HTML*, marque "This file will be played in the browser").
- Projeto editável no **Google Drive ou GitHub público** (`noites_cabulosas_demo.zip`).
- **GDD** postado no blog; todos os membros postam os links do jogo e do projeto nos seus blogs.
- Sugestão do enunciado: explicar o jogo e documentar o uso de IA (veja `docs/USO_DE_IA.md`).

## Como mostrar o AnimatedSprite2D na apresentação
Os personagens do jogo são criados por código quando o jogo roda, então **não aparecem na árvore de nós com o jogo parado**. Duas formas de mostrar:

**A) Cena de demonstração (no editor, sem rodar)**
1. No painel *FileSystem*, abra `scenes/personagens.tscn` (duplo clique).
2. No painel *Scene* aparecem 9 nós **AnimatedSprite2D** (Protagonista, Capanga e Lampiao × Idle, Walk e Run).
3. Clique em um nó: no *Inspector* veja `Sprite Frames`, `Animation` (ex.: `0_walk_3`) e `Autoplay`.
4. Clique no recurso `Sprite Frames` (ou na aba **SpriteFrames** no painel de baixo) para ver a lista de animações e os quadros recortados da spritesheet.
5. **F6** roda só essa cena (as animações tocam).

**B) Jogo rodando (aba Remote)**
1. Aperte **F5**, inicie o jogo e, no painel *Scene*, troque para a aba **Remote**.
2. Navegue: `Game > Level > Player > Sprite` (AnimatedSprite2D do protagonista) ou `Monster > Sprite` (capangas). As tochas também são `AnimatedSprite2D`.
3. Selecione o nó e veja no *Inspector* a animação mudando (`0_idle_*`, `0_walk_*`, `0_run_*`).

**Arquivos das animações:** `assets/sprites/player.png`, `capanga.png`, `lampiao.png` (spritesheets) e `*_frames.tres` (SpriteFrames gerados por `tools/bake_frames.gd`).

## Como mostrar as camadas de colisão e o parallax no editor
**Camadas de colisão (2D Physics)**
1. Nomes: *Project > Project Settings > General > Layer Names > 2D Physics* (1 paredes, 2 jogador, 3 inimigos, 4 itens, 5 projéteis).
2. Cenas em `scenes/fisica/`: abra `hurtbox_jogador.tscn`, `corpo_inimigo.tscn`, `item.tscn`, `bala.tscn`, `paredes.tscn` ou `porta.tscn`, clique no nó raiz e veja no **Inspector > Collision > Layer / Mask** (grade de caixas; passe o mouse para ver o nome da camada).
   - Jogador: layer 2, mask 4 (itens) | Inimigo: layer 3, mask 2 (jogador) | Item: layer 4, mask 2 | Bala: layer 5, mask 1+2 (paredes e jogador; no tiro do jogador o código usa paredes+inimigos) | Paredes e porta: layer 1.
3. O jogo instancia essas cenas (`level.gd`, `player.gd`, `monster.gd`). Só as **formas retangulares das paredes** são geradas por código, a partir do mapa de cada fase (`Level._build_physics`).

**Parallax**
1. Abra `scenes/floresta_parallax.tscn`: `Parallax` (ParallaxBackground) com 5 `ParallaxLayer` (Ceu, Colinas, ArvoresLonge, ArvoresPerto, Chao).
2. Clique em uma camada: **Inspector > Motion > Scale / Mirroring** (velocidades 0, 0.08, 0.25, 0.55 e 1.0). A floresta aparece desenhada no viewport 2D (o script é `@tool`).
3. A corrida (`runner.gd`) instancia essa cena e só move o `scroll_offset`.

**Ainda é por código:** a escuridão (CanvasLayer + shader em `level.gd`), o HUD, os mapas das fases e os personagens em jogo (veja a aba *Remote* ao rodar).
