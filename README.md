# Brainrot Fighter — Simulador de Lutas 3x3

Simulador das lutas do PvP do Brainrot Fighter (Roblox). Monte dois times de até 3 brainrots (Épico para cima), escolha
nível, estrelas, mutação, talento e artefatos, e veja quem ganha em centenas de lutas.

Site: https://mmds1.github.io/brainrot-simulator/

Roda inteiro no navegador: o motor de luta é o mesmo código Luau do jogo (`engine.luau`), executado pelo
[luau-web](https://github.com/xNasuni/luau-web) (licença MIT, em `vendor/luau-web/LICENSE`).

**API pública** (pessoas e IAs): ver [API.md](API.md) e [llms.txt](llms.txt). Dados em [data.json](data.json), lutas por
`api.html?q=<pedido JSON>` ou no terminal com [cli.luau](cli.luau) + [Lune](https://lune-org.github.io/docs).

Este repositório só tem o site gerado. Não editar à mão: ele é montado a partir do jogo.
