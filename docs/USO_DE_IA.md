# Uso de IA no projeto

Autor: Lucas Pyetro da Silva Nunes

O enunciado permite usar IA, desde que seja documentado e minimamente compreendido.

**Ferramenta:** Claude (Anthropic), em conversa de chat.

**Em que foi usada**
- Escrever o código GDScript do jogo (cenas, física, IA dos capangas, cutscenes, saves, áudio).
- Gerar a arte (sprites desenhados por código com `draw_rect`) e os sons (ondas geradas por código).
- Criar a documentação e os testes automáticos (rodados em modo *headless*).

**O que a equipe precisa saber explicar na apresentação** (ver `docs/REQUISITOS_TRABALHO_FINAL.md`)
- Como as 7 cenas se conectam (`Game.change_scene`) e o fluxo do jogo (`game_scene.gd`).
- Como funcionam os 3 canais de áudio e as configurações.
- Como as camadas de colisão são usadas (quem colide com quem).
- Como as animações são criadas (`AnimUtil`, `AnimatedSprite2D`).
- A IA dos capangas (estados: patrulha, investigar, perseguir, procurar).

**Decisões de conteúdo:** as mortes da cena do casal acontecem fora da tela (só som e tela preta).
