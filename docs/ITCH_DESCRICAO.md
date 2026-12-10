# Noites Cabulosas (demo)

Terror/furtividade top-down em pixel art (estilo GBA), ambientado num casarão do sertão invadido pelos capangas do Lampião.

## Como jogar
- **Mover:** WASD ou setas | **Correr (faz barulho):** Shift ou X
- **Interagir / esconder-se:** E, Z ou Espaço (perto de mesas e camas)
- **Estrangular:** segure E por ~2,5 s perto de um capanga que não te viu
- **Menu / voltar:** Enter / Esc
- Ache a chave, fuja dos capangas (cones de visão e barulho!) e escape. Se um capanga achar um corpo, **todos** entram em alerta.
- Na fase final, **W/S** troca de faixa e **E/Espaço** pula na corrida pela floresta.
- Há **3 finais**, conforme o que você fez ao longo do jogo.
- Seu progresso é salvo no início de cada fase (CONTINUAR no título).

Jogue em tela cheia com som ligado. Feito em Godot 4.

---
## Configurações no itch.io (para a sua página)
- *Kind of project:* **HTML**. Envie o `noites_cabulosas_web.zip` e marque **"This file will be played in the browser"**.
- *Viewport dimensions:* **960 x 640** (a tela do jogo é 240x160, ampliada 4x). Marque *Fullscreen button*.
- *SharedArrayBuffer*: **não é necessário** (a exportação é sem threads).
- Se o navegador abrir sem som, clique uma vez na tela: os navegadores só liberam áudio depois de um clique.
- O primeiro carregamento baixa cerca de 8 MB (o motor do jogo); depende da internet. Os sons e a música são gerados por código em menos de 1 segundo.
