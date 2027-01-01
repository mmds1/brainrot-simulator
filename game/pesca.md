# Pesca, Peixaria e mar

> Píer, barra de força, minigame, peixes, baús e brainrots no anzol, iscas, roleta da Peixaria e o Tralalero do mar.

**Números atuais (JSON gerado do jogo):**
- [FishingConfig](data/FishingConfig.json) (4 KB)
- [FishConfig](data/FishConfig.json) (8 KB)
- [FishWheelConfig](data/FishWheelConfig.json) (1 KB)
- [SeaMonsterConfig](data/SeaMonsterConfig.json) (1 KB)

## Resumo

**Píer de pesca** (praia atrás da Torre), 3 círculos verdes de pesca:

1. Na primeira vez, falar com o peixeiro **Anafaldo** (barraca do píer).
2. Ativar **iscas** (sem isca não pesca): Minhoca, Joaninha, Minhoca Dourada (+sorte), Grilo, Isca de peixe/Ímã aquático (brainrot/baú garantido)...
3. No círculo, clicar = **barra de força**; parar na área verde = "PERFEITO!" (+sorte).
4. Mordida em alguns segundos: a boia afunda e aparece "!" → clicar para fisgar.
5. **Minigame**: segurar para subir o quadrado e manter o peixe dentro; a barra enche dentro e esvazia fora. A dificuldade é a raridade do que mordeu.
6. Prêmio: **peixe** (`FishConfig`: 14 peixes, 2 por raridade, com peso em kg e tamanho), às vezes um **baú** ou um **brainrot** (ex.: Prr Prr Aquapim, que só sai pescando).

Varas especiais: premium (3 linhas) e de 10 linhas; auto-pesca. **Sorte de pesca** vem de rebirths, iscas, perfeito e itens.
Peixaria: vende os peixes (preço pelo tamanho × multiplicador de moedas), Index de peixes, **Roleta da Lapa** (giro a cada 12 h e a cada 30 min online, prêmios de iscas).
**Tralalero do mar**: nadar longe da terra chama um Tralalero gigante que persegue, morde e joga o jogador na praia.


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Píer de pesca

Ideia da pesca em Ideias futuras. Os peixes, o peixe pego e a loja: Peixaria. Como o mapa vai para o Git: Mapa - Studio e Git.

#### Píer do Blender (31/12/2026, pedido do usuário; no jogo, testado por ele)
Vale por cima do que está abaixo sobre tábuas, postes, cordas e lampiões. Mesmo formato, lugar e círculos de pesca.
- `assets/models/Pier/make_pier.py` (cena "Pier"; `build()`, `previews()`, `export()`) → `Pier.fbx` + `pier.json` → Import 3D → ids em `IMPORTED` do `tools/pier/new_pier` e rodar. O script mede tudo pelas bases `BaseStem`/`BaseCross`/`BaseNub` (invisíveis, não apagar: a pesca e o time em fila usam).
- Piso com o topo em y 3,5. As malhas não colidem: a colisão são as peças `PierModelo/Formas`. Corda = guarda-corpo de estaca a estaca, sem colisão, aberta nos lugares de pesca.
- Cores iguais às da prévia aprovada, sem escurecer nada (pedido do usuário).
- **5 postes** (`Lamps/Lamp`, modelo separado, da foto do usuário), brilho 1,8 e alcance 22. Luz só na tardinha e de noite, um poste depois do outro: [Dia e noite](fluxo.md).

#### O que é (23/11/2026, pedido do usuário)
- Píer de madeira na praia **atrás da Torre** (ponta norte da ilha), saindo da areia para o mar, em forma de T com uma ponta na frente.
- Visual da referência do usuário: tábuas marrons com frestas claras, postes grossos de madeira nas bordas, estacas na água, cordas que **seguram as tábuas**: sempre atravessando as tábuas, perto das pontas delas (haste e ponta da frente: duas cordas no comprido, 2,2 studs para dentro da beira; travessa: uma corda atravessada perto da haste); nunca contornando a beira nem em volta dos postes (correções do usuário, 23/11/2026). Lampiões **em cima dos postes**, a haste sai direto do topo do poste (sem base preta), lanterna escura com vidro aceso e `PointLight`.
- Texturas: tábuas `Fabric` + `TabuaCarvalho` (planks_oak do usuário; tábua comprida no eixo X da peça para o desenho correr no comprido), postes e estacas `CascaArvore` (casca das árvores). Tinta da peça = cor de antes ÷ média da textura, para o tom continuar o mesmo.
- **3 lugares de pesca**: círculo verde no chão (`AreaRing`, o mesmo efeito da Máquina de Vendas e do Cofre), nas duas pontas da travessa e na ponta da frente.
- **Time pequeno no píer** (23/11/2026, pedido do usuário): em cima do píer o time que segue fica no tamanho mínimo e em fila atrás do dono, como no Balão (`Client/Controllers/FollowController` `onPier`: dono em cima das bases `BaseStem`/`BaseCross`/`BaseNub` do `Deck`, 3 studs de folga; acha pela peça, então mover o píer no Studio já vale; manter esses nomes).
- **Área da Torre e do píer** (25/11/2026, pedido do usuário): no píer, na praia e grama em volta e na Torre com a pracinha, o time que segue fica no tamanho 0% (`GameConfig.SmallTeamZones`, caixas medidas no Studio; mover píer/Torre = medir de novo). Substitui a opacidade de 10% perto da Torre. Em cima do píer continua em fila.
- **Pesca** (23/11/2026, regras do usuário; animações e sons dele; peixe ainda não existe). Números em `Config/FishingConfig`.
  - **Vara na mão no píer inteiro**: em cima do píer (`Shared/Fishing/Pier`, a mesma conta do time pequeno) e sem tralha/ovo na mão, a melhor vara vai direto para a mão direita (por enquanto só há uma). Atributo `FishingRod` no Player, posto pelo `Server/Services/FishingService`; a vara é desenhada no cliente, soldada no `RightGripAttachment`, ponta para a frente da mão e molinete para cima.
  - **Dentro de um círculo** (etiqueta `FishingSpot`, raio `RingRadius`; atributo `FishingSpot`): clicar/tocar (fora de botão; texto "🎣 Clique para lançar a linha"/"🎣 Espere o peixe morder a isca..." com linha na água, pontinhos aparecendo um a um a cada 0,3 s como na tela de carregamento, 24/11/2026; desde 25/11/2026 só os pontos que já apareceram estão no texto (o ponto transparente mostrava o contorno antes, o usuário odiou) e a frase fica alinhada à esquerda a partir de onde começaria com os 3 pontos, para não andar; em cima dos ícones de baixo) → remote `FishingClick`. Sem linha na água: o servidor confere a água do Terrain `CastDistance` (22) studs na frente (senão "Vire para a água") e marca `FishingCastAt` + `FishingTarget`. Com linha na água: **puxa na hora** (tira os atributos).
  - **Barra de força** (23/11/2026, desenho do usuário de 50x16 pixels: moldura roxa/rosa, fundo escuro, área verde nas colunas 38–44; originais em `assets/ui/fishing/` (`barra_pesca_base_verde`/`base_amarela`/`enchendo`/`perfeito`; cópia em `Desktop\Roblox\modelos\texturas`); refeito em quadradinhos por `Client/UI/FishingCastBar`, sem subir imagem; conta igual no servidor e no cliente em `Shared/Fishing/CastBar`; números em `FishingConfig.Bar`).
    - 1º clique no círculo = a barra aparece em cima da cabeça (só quem pesca vê; desde 24/11/2026, pedido do usuário, os outros jogadores só veem o "PERFEITO!" de quem acertou, sem a barra: `FishingController` `updateBars`) e enche da esquerda para a direita em azul. 2º clique = para e lança. **Segurar o 1º clique e soltar** (depois de 0,25 s, `HoldRelease`) também para e lança; clique rápido espera o 2º.
    - Movimento: 60% em 0,7 s e os 40% finais em 0,2 s (era 0,3; o usuário pediu o final 50% mais rápido), acelerando aos poucos (curva exponencial, sem salto); quica e volta a ida ao contrário (rápida até uns 60%, depois devagar), quica na esquerda, repete.
    - **Na tela, não no mundo** (pedido do usuário: com a câmera longe a barra cobria o personagem): `ScreenGui` com a borda de baixo `Gap` (18) px acima do alto da cabeça e presa dentro da tela (`ScreenMargin`), contando o espaço do texto "PERFEITO!". Não fica centralizada: o meio da barra vai uma largura da barra para a direita da cabeça (`Shift` 1, pedido do usuário). Tamanho fixo (5 px de tela por pixel do desenho). De mais de `MaxDistance` (150) studs da câmera não aparece.
    - Ponta da barra **passando** pela área (bordas contam) = enchimento verde e área amarela, andando ou parada. **Parou** nela = perfeito: a barra treme e sobe o texto "PERFEITO!" verde em degradê, com contorno escuro, nascendo com tranco e balançando (`FishingConfig.PerfectFx`, fonte do jogo, Fredoka One); o texto aparece para todos, a tremida só para quem pesca; `FishingPerfect` na linha e `FishingService:CastBonus` = +20% de sorte de pesca e ×1,2 em todas as fontes de sorte (`FishingConfig.Perfect`; vale no sorteio do peixe, Peixaria).
    - O clique leva a hora do servidor em que foi dado (o servidor aceita até 0,6 s de atraso, `Bar.MaxLag`) e a própria tela para a barra na hora. Atributos `FishingChargeAt`/`FishingChargeStopAt`/`FishingChargePos`; depois de parar, a barra some em 0,3 s (`ResultHold`; era 1,2 s) e o "PERFEITO!" termina sozinho. Sair do círculo com a barra andando apaga a barra.
  - **Só lança virado para o mar** (23/11/2026, pedido do usuário: de costas a isca caía dentro do píer): meia volta (90° para cada lado, `CastHalfAngle`) em volta da direção "para fora" de cada círculo = do meio da travessa (`BaseCross`) até o círculo (ponta da frente = para a frente do píer; pontas da travessa = cada uma para o seu lado). `Shared/Fishing/Pier.canCast` (servidor recusa com "Vire para o mar"; no cliente o texto de ajuda vira "🎣 Vire para o mar para lançar" e o clique não sai). Atributo `CastFacing` (Vector3) num círculo troca a direção, se precisar. Puxar vale virado para qualquer lado.
  - Animação **"reel"** do usuário (lançar, 0,8 s, segura o último quadro); em `ReleaseAt` (0,4 s) a boia vermelha sai da ponta da vara e voa em arco até a água (`FlySeconds` 0,6); linha = `Beam` da ponta até a boia. Boia 2x maior desde 23/11/2026 (`BobberSize` 0,9). Caiu = som da isca na água (9125703162) 15% mais grave (`Sounds.Land`, `Pitch` 0,85; puxar usa o `Sounds.Splash` normal). Mordida = som de aviso 83279313411783 (`Sounds.Nibble`, volume 1) só na tela de quem pesca, junto com o "!".
  - Puxou (clique, saiu do círculo ou andou 4 studs, `MoveCancel`): boia e linha somem na hora com o **mesmo som da isca na água**, e a pose volta à normal.
  - **Respingo** (23/11/2026, efeito "RockSplash" que o usuário montou no Studio: peça com um ParticleEmitter, textura 6852225429): copiado para `FishingConfig.Splash` e desenhado por `Shared/Fishing/WaterSplash` (rajada de 15 partículas com `Emit`). Boia caindo na água = **40%** do tamanho (`LandScale`, 03/12/2026, pedido do usuário: era 20%); isca saindo da água = **20%** (`BaitScale`); a escala vale para tamanho, velocidade, gravidade e caixa; peixe pego saindo da água (futuro) = tamanho inteiro (`CatchScale`). A peça `Workspace.RockSplash` original ficou na place (fora do `Map`, não vai para o Git).
  - Som da isca: Volume 2,5, ouvido até 60 studs sem cair e até 250 (23/11/2026, pedido do usuário: estava baixo e só de muito perto; era 0,5 / 20 / 120).
  - **Mordida** (23/11/2026, pedido do usuário; `FishingConfig.Nibble`): 3–6 s depois de a boia cair (`WaitMin`/`WaitMax`), a boia afunda um pouco e volta (0,35 s) e treme nos 3 eixos, pouco e rápido, meio sem padrão (1,2 s); enquanto isso um **"!"** amarelo em degradê (estilo do "PERFEITO!", `FishingConfig.Exclaim`, `Client/UI/FishingExclaim`) fica balançando em cima da cabeça, para todos. Atributo `FishingNibbleAt`. Clicar nesse tempo (hora do clique, até 0,6 s de atraso) **fisga**; perdeu = o peixe vai embora e outro morde 3–6 s depois. Clique fora da mordida puxa a linha, como antes.
  - **Minigame** (23/11/2026, ícones do usuário `pesca_barra_vertical`/`pesca_quadrado`/`pesca_peixe`/`pesca_peixe_aceso` em `assets/ui/fishing/` e `Desktop\Roblox\modelos\texturas`, mais 3 referências `pesca_minigame_ref1..3`; desenhados em quadradinhos por `Client/UI/PixelSprite` a partir de `Client/UI/FishingSprites`, gerado das imagens; `Client/UI/FishingMinigame`, `FishingConfig.Minigame`): fisgou = `FishingBiteAt`, animação **"reel_in"** em loop, som de puxar em loop e a boia sacode; na tela de quem pescou aparece a barra em pé à direita da cabeça (sempre dentro da tela). Segurar o clique sobe o quadrado verde (40 px do desenho/s), soltar desce (80/s, 2x mais rápido). O peixe vai de um destino sorteado a outro (rapidez sorteada), balança para os lados e treme; com o meio dele dentro do quadrado vira o **peixe aceso** e o progresso sobe (barrinha verde ao lado, criada por nós no mesmo estilo). **Progresso como no Stardew Valley** (23/11/2026, regras do usuário): começa na metade (`StartShare`) e fica travada lá nos primeiros 0,5 s (`StartHold`, 24/11/2026, pedido do usuário; quadrado e peixe já se mexem); fora do quadrado a barra cheia zera em 4 s (`BaseSeconds`; era 3 até 24/11/2026); dentro sobe na mesma rapidez × (1 + `Gain` do tipo do peixe), sem tempo limite. **Dificuldade pela raridade do peixe** (desde 25/11/2026; antes eram 3 tipos sorteados à parte): tabela na Peixaria (`FishingConfig.Tiers`, atributo `FishingTier` = raridade; o peixe fica parado um tempo sorteado entre movimentos). Borda do peixe apagado no minigame pela cor do tipo (`Outline`): Comum preta (a do desenho), Raro azul, Muito raro vermelha; o aceso fica igual. Gain 0 = 4 s em cima do peixe de 0 a 100%. Cheio = pegou: remote `FishingCatch` (o servidor confere o tempo mínimo de encher da metade pelo tipo, `FishingConfig.rates`), sorteia o peixe (Peixaria, 25/11/2026), `FishingCaughtFish` + `FishingCaughtAt`, som de pescar (126105529228330), respingo inteiro e o peixe pulando até o pescador (o aviso "🐟 Pegou um peixe!" saiu: o cartão da Peixaria faz o papel dele). Zero = **o peixe fugiu**: remote `FishingEscape`, a linha volta (respingo pequeno e som da isca) e aviso "🐟 O peixe fugiu!" (`EscapeText`). O peixe que sai e a loja: Peixaria.
  - Animações: arquivos do usuário em `assets/animations/fishing.animation.json` (+ `fishing.geo.json`, o boneco), convertidas por `tools/bbmodel_to_luau.py` (`animations_code`) para `Config/PlayerAnimations/Fishing`. Aplicadas nas juntas do R15 pelo `Client/Controllers/FishingController` (como o [taco](eventos.md): `torso` → Waist, `head` → Neck, `leftArm`/`rightArm` → ombros; rotação (−x, −y, +z), posição (−x, y, z) × 0,12 stud por pixel; o "scale" do braço não vale no R15). Todo mundo vê a pesca de todo mundo (atributos).
  - **Resposta na hora** (07/12/2026, pedido do usuário: com ping de 400–500 ms a barra aparecia atrasada e "bugava", o botão da auto-pesca e o texto demoravam ao entrar no círculo). A tela de quem pesca não espera o servidor (`FishingController` `predict`): círculo e vara pela própria posição (`localSpot`, a mesma conta do `step` do servidor), barra andando desde o clique, lançamento (pose e boia) na hora do 2º clique e a linha saindo da água na hora ao puxar. O servidor usa a hora do clique para a barra (`FishingChargeAt`), a parada (`FishingChargeStopAt`) e o lançamento (`FishingCastAt`), até `Bar.MaxLag` (1 s, era 0,6) atrás, então as contas batem; recusou = a previsão some em até 2,5 s. Ver Servidor e cliente.

#### Onde fica no mapa
- `Map/FishingPier` (arquivo `map/FishingPier.rbxm`), editável no Studio como o resto do mapa.
  - `Deck`: bases claras (`BaseStem`, `BaseCross`, `BaseNub`, topo 2,95) e as tábuas (`Plank`, topo ~3,5).
  - `Posts`: `Post` (bordas, do fundo de areia −36,6 até ~6,6) e `Pile` (estacas embaixo do piso, até −36,6). Desde 23/11/2026 vão até o fundo (antes paravam em −14, pedido do usuário).
  - `Lamps`: 12 `Lamp`, cada um em cima de um `Post` (entrada, haste, cantos de fora da travessa e frente da ponta).
  - `Ropes`: `Rope` (cilindros finos de 0,35 em cima das tábuas, sem colisão) e `RopeBend` (bolinhas nas emendas da leve ondulação).
  - `Spots`: `FishingSpot1..3`, peças invisíveis sem colisão, etiquetas `AreaRing` + `FishingSpot`, atributos `RingColor` (verde) e `RingRadius` 9 (era 4,5; dobrado a pedido do usuário em 23/11/2026; peça 18,6 × 18,6). O código da pesca deve achar os lugares pela etiqueta `FishingSpot` (streaming ligado: nunca guardar a peça no Start).
- Eixo: começa na areia em (−46, −335) e aponta para (−0,4; −0,917), ~118 studs de comprido; travessa de 63 de largura.
- **Muro invisível da ilha** (`Map/Island/Boundary`): o lado norte e o noroeste foram encurtados e entraram 3 muros novos (atributo `PierPocket`) fazendo um "bolso" em volta do píer, com 12 studs de folga dos lados e 20 na frente. Quem cai na água nada até a praia. **Velho desde 04/12/2026**: paredes bem mais longe, sem o bolso (Tralalero do mar).
- **Mar fundo** (23/11/2026): o mar era só uma faixa de água de −12 a −4 com ar embaixo até o `SeaFloor` (−36); o fundo da faixa aparecia como uma 2ª camada de água. Agora o Terrain tem água de −36 até a superfície em todo o mapa (ar coberto embaixo da ilha também virou água, escondido). O `World/Landscape` gera assim.
- **Lançamento longo** (26/11/2026, pedido do usuário): perfeito ou barra parada em 75% ou mais (`FishingConfig.FarCastFrom`) = isca 50% mais longe (`FarCastMultiplier` 1,5: 22 → 33 studs); sem água lá, cai nos 22 de sempre (`FishingService` `cast`).
- **Imune a taco no píer** (26/11/2026, pedido do usuário): quem está em cima do píer (`Pier.on`) não leva tacada; só o Taco Supremo e o Taco Único acertam (`HitsOnPier` no `AirdropConfig`, conferido no `Server/Events/Bat`).
- **Sorte embaixo do minigame** (03/12/2026, pedido do usuário): embaixo das barras aparece "+X% sorte de pesca" em verde = a sorte de pesca desta pescada (rebirth, iscas e o bônus do lançamento perfeito, já multiplicado: `FishingService:CastBonus`), atributo `FishingLuck` posto na hora de fisgar (`FishingConfig.Minigame.Luck`). Vale com qualquer vara. Com a Vara premium: todas as linhas com a mesma sorte = o texto grande; sorte diferente = um "+75%🍀" embaixo de cada barra (`FishingLuck2`/`FishingLuck3`).
  - **3 linhas**: cada lançamento solta 3 iscas, a do meio reta e as outras duas a 20° dela para cada lado (`Angles` 0/−20/20); cada uma só se cair na água (`FishingService` `waterSpot`). Atributos `FishingTarget`, `FishingTarget2`, `FishingTarget3`; no cliente uma boia e uma linha por isca, todas saindo da ponta da vara (`FishingController` `state.lines`); som da isca na água só uma vez.
  - **Uma mordida só** para as 3 (o "!" e a mordida são os de sempre). Ao fisgar, **cada linha sorteia o seu prêmio** (peixe, baú ou brainrot, com as mesmas chances de sempre, `rollHook`; `FishingFish`, `FishingFish2`, `FishingFish3`), então os prêmios quase nunca são iguais.
  - **Minigame com 3 barras** lado a lado (na ordem das linhas no mar: esquerda, meio, direita; `LaneGap` 12 px), cada peixe na cor do que está naquela linha. Os 3 peixes andam **igual** e os 3 quadrados sobem e descem juntos (um clique controla todos; um progresso só). A dificuldade (rapidez e tempo parado do peixe) é a do prêmio **mais difícil** das 3 linhas (`FishingTier` = a raridade mais alta), para não facilitar. Encheu = pega os 3; zerou = os 3 fogem.
  - Pegou: cada prêmio sai da água da sua linha, um 0,2 s depois do outro (`CatchStagger`), e os cartões aparecem **juntos, lado a lado** (1 a 3, na ordem das linhas no mar) quando o último prêmio chega, com um "VOCÊ PESCOU!" só em cima; o grupo encolhe para caber (85% com 2, 72% com 3) e some inteiro (03/12/2026, pedido do usuário; antes um depois do outro; `FishCatchCard.showMany`, `FishingController` `newBatch`/`arrived`). Atributos `FishingCaughtFish`/`FishingCaughtSize` com o mesmo sufixo (2, 3). **Iscas por linha** (03/12/2026, pedido do usuário): cada linha gasta uma de cada isca que ainda sobra, então a linha 2 só tem as iscas de que você tem 2 ou mais, a 3 as de 3 ou mais (1 Minhoca = só uma linha com +70%); cada linha sorteia peixe, baú, brainrot e peso com a sorte dela (`FishingService` `baitLuck`/`consumeBaits`, `CastBonus(player, linha)`). Pegou ou escapou = sai uma de cada isca por linha.
  - **Vara preta e roxa**, 30% mais grossa: vara preta brilhante, cabo preto com listras roxas, ponteiras/anéis roxos, ponta roxa acesa (Neon), molinete de metal escuro com linha lilás (`FishingRodModel.build(true)`). A vara troca na mão na hora ao ganhar ou perder.
  - **Boia de espinhos** (03/12/2026, pedido do usuário): bola roxa com 8 espinhos rosa, um em cada diagonal da bola (pirâmides de 4 `CornerWedgePart`, como os ciprestes; base afundada na bola), soldados nela; a boia passou a andar pelo `CFrame` para eles irem junto (`FishingController` `addSpikes`; cores e medidas em `FishingConfig.Premium` `BobberColor`/`SpikeColor`/`SpikeLength`/`SpikeWidth`/`SpikeSink`).
  - Botão: ícone 🎣 "Auto-pesca" à direita do ícone Missões, com "ON" verde / "OFF" vermelho no canto; só dentro de um círculo de pesca (`FishingSpot`) e com `FishingAuto`. Mora dentro do ícone do Index (`IndexHud/IndexIcon`): segue ele em qualquer tela e some junto com a coluna (Mina, tutorial). Saiu do círculo ou perdeu a auto-pesca = desliga.
  - Painel de missões: o botão fica onde o painel aberto passa, então à vista ele recolhe o painel (`MissionController:MakeRoom`) e abre de novo quando o botão some, se o jogador não mexeu na aba nesse meio tempo.
  - Não dá para o servidor conferir: a auto-pesca usa os mesmos cliques de um jogador.

- **Minigame com 10 barras** (05/12/2026, pedido do usuário: pequeno e lagando): tamanho normal se couber (`Dev.LaneScales` 0,8/0,6/0,4), no meio da tela um pouco à direita (`Centered`, `Dev.LaneShiftX` 10% da tela); `PixelSprite.draw` agora pinta cada desenho numa imagem só (EditableImage guardado por desenho + ImageLabel `Pixelated`; sem EditableImage = quadradinhos, iguais juntos) e o peixe Prismático usa uma imagem de arco-íris para todas as barras, repintada uma vez por quadro (antes ~4 mil Frames nas 10 barras, refeitos a cada quadro porque o grupo segue a cabeça). **06/12/2026**: o quadrado ROSA no peixe Prismático era a opção "Allow Mesh / Image APIs" desligada (Experience Settings → Security); o usuário ligou e o peixe ficou só com a imagem (uma para todas as barras, o olho junto, sem quadradinhos de reserva).
- Na mina (05/12/2026): o texto de ajuda da pesca some e o clique não lança/puxa (`MineView.active()`).
- Texto do minigame (05/12/2026, pedido do usuário): "🖱️ Clique e segure para pescar!" (toque: "👆 Toque e segure..."), chacoalha ao aparecer e a cada 2 s (`HINT_SHAKE`).

### Peixaria

A pesca em si: Píer de pesca. Mapa no Git: Mapa - Studio e Git.

#### Os peixes (25/11/2026, pedido do usuário)
Números em `Shared/Config/FishConfig`. Dois por raridade; chance da raridade pelas regras do usuário, depois um dos dois com a mesma chance (o usuário não disse; `Weight` muda).

| Raridade | Chance | Peixes (preço base no peixeiro, antes do multiplicador de moedas; ÷5 em 28/11/2026) |
|---|---|---|
| Comum | 61,4% | Sardinha 400 · Lambari 1K |
| Incomum | 20% | Tilápia 5K · Bagre 10K |
| Raro | 10% | Truta-arco-íris 50K · Robalo 90K |
| Épico | 5% | Salmão 200K · Dourado 300K |
| Lendário | 3% | Atum-rabilho 1M · Celacanto 1,5M |
| Mítico | 0,5% | Marlim-azul 8M · Tubarão-martelo 13M |
| Prismático | 0,1% | Peixe-espada 100M · Tubarão-baleia 150M |

- Sorteio no `Server/Services/FishingService` (`rollFish`) quando o minigame acaba com o peixe pego. A sorte de pesca do lançamento (perfeito +20% e ×1,2, rebirth +30% cada desde 09/12/2026, era 15%) entra pela regra de sempre da Sorte (`EggOdds.fromWeights`).
- Guardado em `data.Fish` (id → quantos) e `data.FishLog` (quantos de cada já pescou na vida; o "NOVO!" do cartão). No rebirth os peixes não vendidos somem (valem moedas, e as moedas zeram); o `FishLog` fica.
- O peixe é sorteado **ao fisgar** e a raridade dele é a dificuldade do minigame (25/11/2026, pedido do usuário; `FishingConfig.Tiers`, atributo `FishingTier` = raridade). Os 3 tipos sorteados à parte (Comum/Raro/Muito raro) saíram.

| Raridade | Barra com o peixe dentro (esvaziar = 1) | Parado entre movimentos (máximo e mínimo pela metade em 26/11/2026) |
|---|---|---|
| Comum | 1,75x (usuário) | 0,75–1,5 s |
| Incomum | 1,6x | 0,65–1,3 s |
| Raro | 1,45x | 0,55–1,1 s |
| Épico | 1,32x | 0,45–0,9 s |
| Lendário | 1,2x | 0,35–0,75 s |
| Mítico | 1,1x | 0,25–0,6 s |
| Prismático | 1x, "1 por 1" (usuário) | 0,15–0,5 s |

- O peixe da barra anda até um destino sorteado, fica parado um tempo sorteado entre o mínimo e o máximo da raridade e anda de novo (`Client/UI/FishingMinigame`; anda no máximo `FishMoveMax` 1,6 s). Peixe da barra na cor da raridade (ícones do usuário de 25/11/2026, `assets/ui/fishing/peixe_<raridade>.png` → `FishingSprites.FishTiers`, mesmo desenho, só as cores mudam); o Prismático é branco e ganha o arco-íris andando na diagonal, o mesmo dos brainrots (`MutationConfig` `Look.Rainbow`: rapidez, saturação e espalhamento; o olho fica sem). Aceso (quadrado em cima) = a borda amarela/verde do usuário por cima do peixe (`FishLitBorder`, `peixe_aceso_borda.png`), igual em todas as raridades e sem arco-íris.

#### Sorte de pesca e iscas (25/11/2026, pedido do usuário)
- Tipo de sorte novo `Fishing` (`LuckConfig.Kinds.Fishing`), com o ícone do usuário (vara de pesca, `assets/ui/buffs/FishingLuck.png`) desenhado em quadradinhos (`FishingSprites.FishingLuck`, campo `Sprite` do tipo) no canto de buffs de baixo à esquerda.
- **Prismático = 12% com toda a sorte** (09/12/2026, pedido do usuário): escada nova, a MESMA para peixe e brainrot pescado (`FishConfig.RarityChance`, `Brainrot.RarityChance` aponta para ela): Comum 49, Incomum 22, Raro 13, Épico 8, Lendário 4,5, Mítico 2,5, Prismático 1 (peixe era 61,4/20/10/5/3/0,5/0,1; brainrot 42,22/25,33/15,2/10,13/5,07/1,6/0,45). Baús sem mudança (52/41/6/1). Peso da Sorte maior só na pesca (`FishConfig.LuckWeights`: peixe/brainrot Mítico 3,54 e Prismático 7,93, baú Prismático 8,22; no resto do jogo 2,5 e 3; `EggOdds.fromWeights(..., luckWeights)`). Toda a sorte = rebirth 10 (+300%) + Minhoca, Joaninha e Minhoca Dourada (+1450%) + perfeito = ×21,24 → Prismático 12% em peixe, brainrot e baú (Mítico 13,5%, Lendário 13,9%). Só rebirth 10: ≈ 8,7%. Por fisgada: 1% sem sorte, 8,7% com rebirth 10, 12% com tudo.
- Fontes: rebirth (+30% cada desde 09/12/2026; era +15%, quadrado "Rebirth N ♻️") e as iscas. O `FishingService:CastBonus` soma `LuckService:GetLuck(player, "Fishing")` (só o rebirth) + as iscas da boia (`BaitRules.luck`) (+ o perfeito: +20% e tudo ×1,2).
- Vale para escolher qual peixe e qual baú e, desde 26/11/2026, na chance de vir baú ou brainrot (ver "Baú no anzol").
- **Iscas refeitas** (09/12/2026, pedido do usuário; `ShopConfig.Baits`, `Server/Services/BaitService`, contas em `Shared/Fishing/BaitRules`):
  - **Sem isca ativa não pesca**: o clique não lança, aviso e texto de ajuda "🐛 Ative uma isca na mochila para pescar" (`FishingConfig.NoBaitText`); a auto-pesca fica parada.
  - Na mochila o botão do cartão é **Ativar** (verde) / **Desligar** (vermelho) (remote `SetBait`(id, ligar), `data.ActiveBaits` = id → true). A isca fica nos itens e continua ativa até desligar; sai **uma por boia a cada fisgada** (pegou ou fugiu; lançar ou puxar não gasta); acabou = desliga sozinha com aviso.
  - Cada isca ativa = um quadrado no canto de baixo à esquerda com o **emoji dela** (buff `Icon`), a sorte em cima e "x12" = quantas sobram (balão "Restam: 12"). A sorte das iscas é o tipo `FishingBait` (fora do `Fishing`, que ficou só com o rebirth, porque cada boia tem as próprias iscas).
  - Iscas (nenhuma loja vende; saem da **Caixa de iscas** da Roleta da Lapa e da expedição da mina, prêmio Itens; dos baús saíram em 09/12/2026; descrição no formato do usuário "Permite a pesca", linha em branco, efeito):
    - 🐛 **Minhoca** (Comum): +100% de sorte de pesca (era +70%).
    - 🐞 **Joaninha** (Raro): +350% (era +150%).
    - 🌟 **Minhoca Dourada** (Mítico desde 09/12/2026, era Lendário): +1000% (era +250%).
    - 🦗 **Grilo** (Raro, novo): +20% de sorte de pesca (12/12/2026, pedido do usuário; `Effect.Amount` 0,2) e sem espera: o "!" da mordida aparece assim que a boia cai e você clica para fisgar, como sempre (`Effect.Instant`; perdeu o "!" = morde de novo na hora). O peixe fugiu = morde de novo ("!") 1,5 s depois sem gastar nada (`FishingConfig.InstantRebiteSeconds`; a descrição não diz, pedido do usuário).
    - 🐟 **Isca de peixe** (Épico, novo): brainrot garantido na fisgada (`Guarantee = "Brainrot"`); mochila de brainrots sem lugar = não lança (não gasta a isca à toa).
    - 🧲 **Ímã aquático** (Épico, novo): baú garantido na fisgada (`Guarantee = "Crate"`), Lixeira também (09/12/2026, pedido do usuário; antes sem ela).
  - Todas juntam (Minhoca + Joaninha = +450%; Isca de peixe + Minhoca Dourada = brainrot garantido com +1000% na raridade), menos **Isca de peixe com Ímã aquático**: com uma ativa, a outra é recusada ("Desligue ... primeiro"; correção do usuário em 09/12/2026, antes elas não juntavam com nenhuma).
  - **Brilho da boia** pela sorte de pesca DELA (com rebirth e perfeito; atributo `FishingLuck<linha>` posto no lançamento): +100% ou mais = feixe azul subindo da água, +400% = amarelo, +1000% = arco-íris girando; altura do feixe 4,5 studs no azul/amarelo e 6,3 no arco-íris (09/12/2026, pedido do usuário; era 9 em todos, `Height` da faixa) (`FishingConfig.BaitGlow`, `BaitRules.glow`, `FishingController` `updateGlow`; dentro da boia, `FadeBeam`). Todo mundo vê.
  - **Fora da área verde por 15 s = todas as iscas ativas desligam** (12/12/2026, pedido do usuário; `FishingConfig.BaitOffOutsideSeconds`, `FishingService` `watchBaits` → `BaitService:DisableAll`): conta só depois de ter estado num círculo de pesca; sem aviso nenhum na tela desde 17/12/2026 (pedido do usuário); voltar antes zera a conta. Morrer ou ir para uma luta também conta como fora.
  - Saves antigos: as iscas usadas do jeito antigo (`data.FishingBaits`) voltam para os itens, já ativas, ao entrar.
- Os itens do próximo ovo (Tônico, Elixir, Shake de Proteína, Cogumelo Gigante) também empilham do mesmo jeito (`data.NextEggStacks`): vale um de cada por ovo aberto e sai um de cada. Saves antigos viram 1 de cada ao entrar. Tudo some no rebirth.

#### Baú no anzol (25/11/2026, pedido do usuário)
- Na mordida: **90% peixe, 5% baú, 5% brainrot** (09/12/2026, pedido do usuário; cada um sobe com a sorte de pesca até **12%**, teto fixo `FishConfig.HookChanceMax`; de 26/11 a 09/12/2026 84 / 8 / 8 com a soma até 50%; antes 83 / 12 / 5) (`FishConfig.CrateChance`, `FishConfig.Brainrot.Chance`; até 25/11/2026 era 88% peixe), sem sorte.
- **Sorte de pesca no anzol** (26/11/2026, pedido do usuário): baú e brainrot × (1 + sorte de pesca, já com o perfeito); a soma dos dois tem teto de **50%** (`FishConfig.MaxHookChance`; passou = os dois encolhem juntos), então peixe é sempre 50% ou mais (`FishConfig.hookChances`, usado no `FishingService` na fisgada). Ex.: +15% (1 rebirth) = 9,2% baú, 9,2% brainrot; +220% (Minhoca + Joaninha) = 25,6% + 25,6% → corta para 25% + 25%.
- Qual baú (`FishConfig.Crates`, com a sorte de pesca pela regra de sempre): **Lixeira 52%**, Baú de Madeira 41%, Baú Dourado 6%, Baú Premium 1% (07/12/2026, pedido do usuário; eram 50/40/8/2; 06/12/2026: a Lixeira entrou e a madeira caiu de 90%; são os itens da mochila, `ShopConfig.Chests` e `ShopConfig.TrashCan`; vão para `data.Items`). Uma raridade por baú (é a chave do sorteio).
- No minigame o baú aparece e se comporta como peixe: **Lixeira = peixe Comum, madeira = Raro** (09/12/2026, pedido do usuário, igual ao item; 06/12/2026 Incomum; antes Comum com o desenho do Raro). Item: Lixeira Comum (era Raro), Baú de Madeira Raro, dourado = Mítico, premium = Prismático (ícone, barra e tempo parado dessas raridades).
- Pegou: um baú 3D nas cores dele (`FishModel.buildCrate`; a Lixeira com `Shape = "Bin"` = balde de metal com tampa, alça e frisos) pula da água até o pescador; o cartão mostra a imagem do baú e "🎒 Foi para a mochila". O detalhe da Lixeira na mochila mostra "🎣 Chance na pesca".
- 12% confirmado pelo usuário (25/11/2026).

#### Brainrot no anzol (25/11/2026, pedido do usuário)
- 8% de cada mordida desde 26/11/2026 (saiu do peixe). **Passa do limite da mochila** (26/11/2026, pedido do usuário): vem brainrot mesmo com a mochila cheia (antes: cheia na mordida = peixe; encheu no minigame = virava peixe com aviso).
- **Raridade** com a sorte de pesca (`EggOdds.fromWeights`, como peixe e baú): Comum 42,22, Incomum 25,33, Raro 15,2, Épico 10,13, Lendário 5,07, Mítico 1,6, **Prismático 0,45%** (`FishConfig.Brainrot.RarityChance`; 07/12/2026, pedido do usuário: Mítico era 3,04 e Prismático 0,7, a sobra foi para o Comum; 06/12/2026, pedido do usuário: Prismático −30% e o resto subiu na mesma proporção; era 40/25/15/10/5/3/1, e 2% de Prismático até 26/11/2026). Espécie com a mesma chance dentro da raridade, sem o Patapim (`EggConfig.NeverInEggs`).
- **Mutação**: Dourado 4%, Arco-íris 1% (`MutationChance`) × as outras fontes de chance de mutação (hoje os rebirths, `RebirthConfig.mutationMultiplier`; sorteio `MutationConfig.rollWith`). A sorte de pesca não mexe.
- **Talento**: teto de cada atributo de 35 a 100 (`MinTalent`; 09/12/2026, pedido do usuário, era 45; sem sorte de talento, sem as faixas do ovo, sem Tônico/Elixir/Shake). O atual é o de sempre: de 0 à metade do teto. **Prismático: teto de 50 a 100 em cada atributo** (sorteado à parte em cada um; `MinTalentByRarity`; 09/12/2026, pedido do usuário, era 65).
- **Tamanho**: de 100% a 400% (`MinSize`), **Prismático também** desde 09/12/2026 (pedido do usuário; era 150%+, `MinSizeByRarity` vazio). 26/11/2026: mínimos baixados a pedido do usuário (eram 150% e 200%).
- **Peso para os piores** (28/11/2026, pedido do usuário; era tudo com a mesma chance): faixas com % em `FishConfig.Brainrot.TalentBands`/`SizeBands` (`Default` + `ByRarity.Secret`), dentro da faixa todo número por igual (`FishingService` `rollBand`).

| Teto do talento (cada atributo) | Comum–Mítico | Prismático |
|---|---|---|
| 35–59 (Prism. 50–79) | 40% | 55% |
| 60–79 | 37% | (na de cima) |
| 80–99 | 22% | 44% |
| 100 | 1% | 1% |

| Tamanho | Comum–Mítico | Prismático |
|---|---|---|
| 100–150% | 32% | 38% (100–200%) |
| 151–200% | 26% | (na de cima) |
| 201–250% | 20% | 28% |
| 251–300% | 13% | 20% |
| 301–350% (Golias) | 7% | 12% |
| 351–400% (Titã) | 2% | 2% |

Médias: teto 72,5 >> 67,2 >> 65,2 (09/12/2026) (Prism. 82,5 >> 80 >> 75,9); tamanho 250% >> 197% (Prism. 275% >> 231% >> 222%).
- **Aviso no servidor** (26/11/2026, pedido do usuário): pescou brainrot Prismático (`FishConfig.Brainrot.AnnounceRarities`) ou Baú Premium (`FishConfig.AnnounceCrates`) = `Net.announcePlayer` para todos, no canto de baixo à esquerda ([Telas do jogo](fluxo.md)): "🎣 <nome> pescou <brainrot/baú>!", nome em arco-íris (com a mutação junto, ex. "Prr Prr Aquapim Dourado").
- Tudo sorteado na mordida (`FishingService` `rollBrainrot`), criado ao pegar (`landBrainrot`: `BrainrotService:Create` + pedestal livre como o de ovo, senão mochila). Dificuldade do minigame = raridade do brainrot.
- Atributos `FishingFish`/`FishingCaughtFish` = `"Brainrot:<espécie>:<mutação>:<tamanho>"` (`FishConfig.brainrotCatchId`/`brainrotCatch`). Na tela: o modelo com a mutação pula da água em pé, girando (`FishCatchFx`; desde 26/11/2026 no tamanho de verdade, o mesmo do time que segue o dono: `SizeConfig.FollowerScale` × `modelScale` do tamanho, só encolhe no fim do voo, `FishConfig.Brainrot.ShrinkFrom`; antes `FlyStuds` 4,5 no maior lado); cartão com o 3D girando, nome e raridade, tamanho e mutação; "NOVO!" = espécie nova no Index; mutado também tem clarão e som de vitória (`FishCatchCard`).

#### Ícones 20x16 (pedido do usuário)
- `tools/paint_fish_icons.py`: forma por coluna, contorno de 1 pixel pixel-perfect, sem pixel solto. Gera `assets/ui/fish/original/<Id>.png`, a prévia `assets/ui/fish/preview.png` e `Client/UI/FishSprites` (desenhados em quadradinhos pelo `Client/UI/PixelSprite`, sem subir imagem).
- O usuário aprovou os peixes no tamanho de 16 de largura; a tela tem 20 só para dar espaço dos lados (bico do marlim e do peixe-espada, bigodes do bagre). Peixe pequeno continua pequeno: **nunca aumentar um peixe para encher os 20**.
- O tubarão-martelo é de lado, com o martelo em pé na frente e o olho na ponta de cima.

#### Peixe pego
- Todo mundo vê: o peixe 3D (`Client/UI/FishModel`, montado do MESMO desenho do ícone: cada pixel vira bloco, mais grosso no meio do corpo, nadadeiras finas, olho saindo dos lados) nasce na água crescendo e voa numa meia elipse até o peito do pescador, girando e balançando o rabo; chegando, brilhinhos e clarão na cor da raridade e o som das moedas (`Client/UI/FishCatchFx`, `FishConfig.Catch`).
- Só quem pescou: cartão no meio da tela (`Client/UI/FishCatchCard`): brilho e raios girando na cor da raridade, o ícone nascendo com tranco, "VOCÊ PESCOU!", nome e raridade, quanto vale no peixeiro e "NOVO!" no primeiro. Lendário para cima: mais raios, clarão na tela e o som de vitória. Some sozinho (2,4 s; raros 3,2 s) e não segura o clique.
- O aviso "🐟 Pegou um peixe!" saiu (o cartão faz o papel dele).
- Na hora (25/11/2026, pedido do usuário: o peixe saía atrasado): o servidor manda o que está no anzol já ao fisgar (atributo `FishingFish`), e a tela de quem pesca mostra respingo, som e o peixe pulando no instante em que o minigame enche, sem esperar a resposta (`FishingController` `LocalCatch`; a boia some na hora e não volta). Os outros jogadores veem quando o servidor confirma.
- Clicar/tocar na tela faz o cartão sumir na hora; enquanto o peixe voa, o cartão está na tela ou sumindo, o clique não lança outra isca (`FishCatchCard.expect/dismiss/isBusy`).

#### Roleta da Lapa e Caixa de iscas (09/12/2026, pedido do usuário)
- Painel à direita da janela da Peixaria (a janela dos peixes foi para a esquerda; as duas encolhem juntas se não couberem): `Client/UI/FishWheel`, números e fatias em `Shared/Config/FishWheelConfig`, servidor `Server/Services/FishWheelService` (remote `FishWheelSpin`, só perto do balcão).
- **Giros** (`data.FishWheel` = Spins, CycleAt, Online): +1 a cada 12 h (passou o ciclo = ganha e começa outro; ficou dias fora = só um ao voltar) e +1 a cada 30 min online (12/12/2026, pedido do usuário; era 25), **no máximo 5 por dia** pelo tempo online (12/12/2026, pedido do usuário; `FishWheelConfig.OnlineDailyMax`, dados `Day`/`Today`, o dia vira à meia-noite de Brasília, `FishWheelConfig.day`; o giro das 12 h não conta; chegou nos 5 = o tempo para e a tela mostra "Online hoje 5/5 · volta em ..."; antes sem fim, 10/12/2026, pedido do usuário; antes era um só de 30 min por ciclo, campo `Bonus`, apagado ao entrar; sair e voltar continua contando; aviso "+1 giro"). **No máximo 5 guardados** (`FishWheelConfig.MaxSpins`; 17/12/2026, pedido do usuário; era 3). Cheio (11/12/2026, pedido do usuário; antes o giro que chegava era perdido, com aviso laranja "Roleta cheia"): nenhum giro se perde; o tempo dos 25 min fica parado no máximo (25:00) até girar, o giro das 12 h que acabar espera lugar ("Giro grátis esperando: gire para receber") e o aviso "Seus giros estão cheios (3/3)!" sai só quando chega o 3º giro. O primeiro sai na primeira entrada. Botão "GIRAR (N/3)"; embaixo: quanto falta para o giro das 12 h e "+1 giro a cada 25 min online · M/25" (cheio = parado em 25:00).
- **Roda**: 8 fatias do mesmo tamanho, cada uma na cor da raridade do prêmio (Prismático trocando de cor), ícone e quantidade em cima, seta ▼ no alto; "tic" a cada fatia que passa. Clicar em GIRAR = já sai girando e, com a resposta do servidor, freia até a fatia sorteada (prêmio vai para os itens na hora; aviso e som no fim).
- **Prêmios e chances** (fixas: nenhuma Sorte vale na roleta, 09/12/2026, pedido do usuário; a lista embaixo da roda mostra as chances da mais provável à mais rara):

| Fatia | Raridade | Chance |
|---|---|---|
| 🐛 7 Minhocas (o menor; eram 10 até 12/12/2026) | Comum | 30% |
| 🐛 15 Minhocas (eram 25 até 12/12/2026) | Incomum | 22% |
| 🐞 8 Joaninhas | Raro | 14% |
| 🦗 15 Grilos | Raro | 13% |
| 📦 2 Caixas de iscas | Épico | 10% |
| 📦 4 Caixas de iscas | Lendário | 7% |
| 🌟 3 Minhocas Douradas | Mítico | 3% |
| 🌟 10 Minhocas Douradas (o melhor) | Prismático | 1% |

- **Caixa de iscas** (`ShopConfig.BaitBox`, Épica, 📦 por enquanto sem imagem): abre como os baús (`Effect.Type` "Chest", `Pool = "Baits"`, só iscas) e dá **5 iscas** sempre: pesos Comum 45 (Minhoca), Raro 30 (Joaninha/Grilo), Épico 18 (Isca de peixe/Ímã), Mítico 2,27 (Minhoca Dourada; era Lendário 7 até 09/12/2026). Sem sorte: Minhoca 47,2%, Joaninha/Grilo 15,7% cada, Isca de peixe/Ímã 9,4% cada, Minhoca Dourada 2,4%; com +180% de sorte de caixa: 21,6% / 20,2% / 16% / **6%** (pedido do usuário: Minhoca Dourada 6% com +180%). Sorte de caixa vale. Detalhe da mochila: "Chance de cada isca:" com uma linha por isca.
- **Texto flutuante**: com giro para usar, a placa "🐟 Peixaria" some e fica "GIRO GRÁTIS!" (ou "N GIROS GRÁTIS!") amarelo e grande com a seta ▼ subindo e descendo, igual à placa "EVENTO" do Coliseu (`Client/UI/EventSign` com `Text`; `FishWheelConfig.Sign`).
- **Falar com o Anafaldo primeiro**: até apertar o E nele (`data.FishShopMet`, marcado no `Triggered` do prompt), uma parede invisível atravessa o píer logo depois da passarela da barraca (`FishConfig.Shop.Barrier`, no `Client/Controllers/TutorialBarrierController`, mensagem "Fale com o Anafaldo na Peixaria primeiro!") e a pesca não lança (`FishingConfig.NotMetText`, servidor e cliente). Vale para todo mundo, também quem já pescava antes.

#### A Peixaria do Blender (31/12/2026, pedido do usuário; no jogo, testado por ele)
Vale por cima da barraca abaixo; os pontos `NpcPoint`, `PromptPoint` e `SignAnchor` continuam os mesmos. Montada junto com o píer por `tools/pier/new_pier` (Píer de pesca).
- Casinha azul com as vigas e o telhado da casa do terreno, toldo num pano só, sem nome escrito.
- Peixe de holograma 2D na frente da fachada (`Shop/Placa`: `SurfaceGui` dos dois lados, etiqueta `Bob`), afastado da parede para ver que flutua. Imagem por `assets/models/Pier/paint_sign.py`. Desde 01/01/2027 (pedido do usuário: brilhar como a placa da Torre) os riscos de luz são peças Neon fininhas soldadas na placa, por cima da imagem (`glow` do `tools/pier/new_pier`; só isso: `lune run tools/pier/new_pier placa`).
- A placa flutuante "🐟 Peixaria" saiu do `FishShopController`; em cima do telhado só aparece o "GIRO GRÁTIS!".

#### A barraca (Map/FishingPier/Shop)
- **A barraca é do usuário** (25/11/2026): ele refez e renomeou para `Shop`, com bem menos peças. O código acha tudo pelas etiquetas (`FishShopNpc`, `FishShopPrompt`) e pelo `SignAnchor` ao lado do `NpcPoint`, não pelo nome do Model. Nunca refazer a barraca por cima.
- Na areia ao lado da entrada do píer, no lugar marcado pelo usuário: chão de tábuas sobre estacas (a areia desce para o mar), casinha de tábuas azuis com cantos brancos, telhado de telha (`TelhaPixel`), toldo listrado vermelho e branco em cima do balcão, caixotes com gelo e peixe, barril, dois lampiões iguais aos do píer, degraus do lado da areia e uma passarela até a lateral do píer. Montada pelo MCP e, como sumiu do Studio antes do Ctrl+S (25/11/2026), gravada direto no `map/FishingPier.rbxm` por um script do Lune (`@lune/roblox`: abre o .rbxm, põe o Model, salva); o Rojo leva para o Studio. Editável no Studio como o resto do mapa.
- Peças que o código usa (manter os nomes e etiquetas): `NpcPoint` (etiqueta `FishShopNpc`; a frente dela = para onde o peixeiro olha, o topo = o chão), `PromptPoint` (etiqueta `FishShopPrompt`; o E), `SignAnchor` (placa flutuante "🐟 Peixaria").

#### O peixeiro
- **Anafaldo, o Peixeiro** (`FishConfig.Shop.NpcName`/`NpcTitle`; era Beppe até 25/11/2026, pedido do usuário), só no cliente (`Client/UI/FishVendor`): boneco de blocos nosso, negro, com um afro pequeno de blocos no lugar do gorro vermelho (camisa listrada, avental, bigode), plaquinha com o nome em cima da cabeça.
- Animação parada por código: respira, pisca, olha em volta, vira a cabeça para quem chega perto (`LookDistance`) e de vez em quando limpa o balcão.
- E no balcão ("Falar"): acena e escreve "Como posso ajudar?" num balão, letra por letra (`Shop.LetterSeconds` 0,02 s por letra, contada pelo tempo passado; era 0,03 até 10/12/2026); 0,75 s depois (`OpenDelay`; era 1,25 s até 09/12/2026) abre a janela.

#### A janela
- Visual da Máquina de Vendas (25/11/2026, pedido do usuário: a janela clara doía os olhos e as bordas eram finas): janela preta (era roxa escura até 23/12/2026), cartões com borda grossa escura, letra branca com contorno, botões "adesivo" (verde = vender, laranja = vender tudo, cinza = nada para vender).
- `Client/Controllers/FishShopController` (atalho `PlayerGui.FishShop:SetAttribute("Open", true)`): os 14 peixes em 7 colunas (uma por raridade), ícone, preço e quantos você tem (sem nenhum = apagado). Escolher um mostra embaixo "Vender 1" e "Vender todos"; "Vender tudo" (com confirmação) vende todos.
- Remote `SellFish(peixe?, quantos?)` no `Server/Services/FishShopService`: só perto do balcão (`SellDistance`), paga a soma dos preços com o multiplicador de moedas (28/11/2026, pedido do usuário; `FishConfig.price(peixe, tamanho, mult)`, o servidor usa `CurrencyService:GetMultiplier`). Toda tela (Peixaria, mochila, Index, cartão "VOCÊ PESCOU!") mostra o preço já multiplicado (`FishConfig.coinMultiplier(player)` = atributo `CoinMultiplier`) e se refaz quando ele muda.
- Andou para longe (`CloseDistance`) = fecha.
- As Configurações abrem POR CIMA da janela sem fechá-la (09/12/2026, pedido do usuário; `WindowManager` opção `StaysUnder`, Configurações com DisplayOrder 34 > 33 da Peixaria).
- Com a Roleta da Lapa girando a janela não fecha (09/12/2026, pedido do usuário): o ✖ só avisa "🎡 Espere a roleta parar!", andar para longe espera a roleta parar e abrir outro menu fecha o menu novo na hora (`WindowManager` opção `Locked`; luta e mina fecham mesmo assim pelo `closeAll`).

#### Mochila
- Aba Itens, seção "Peixes": cartão com o ícone, nome na cor da raridade, quantos e o preço; o detalhe mostra o total e onde vender.
- **Index: aba "Peixes"** (25/11/2026, pedido do usuário; ao lado de Brainrots e Ovos, `InventoryController` tab `IndexFish`, `Extra.buildIndexFishCards`/`refreshIndexFishCards`/`renderIndexFishDetail`): os 14 peixes na ordem da `FishConfig.List`; ainda não pescado = silhueta escura e "???"; cada cartão com "Pescados: N" (`data.FishLog`, quantos já pescou na vida; o rebirth não zera); contagem "Peixes N/14" no topo. Detalhe: desenho grande, nome, raridade, pescados, chance de pescar sem sorte (raridade × peso, `Extra.fishChance`) e o preço na Peixaria. Todos pescados = conquista **Index de peixes** (10.000 💎, [Conquistas](metas.md)).
- **Index: aba "Baús"** (02/12/2026, pedido do usuário; depois de Peixes, tab `IndexChests`, `Extra.buildIndexChestCards`/`refreshIndexChestCards`/`renderIndexChestDetail`): um cartão por baú da `ShopConfig.Chests` com a imagem e "Abertos: N" (`data.ChestLog` = id → quantos já abriu na vida, contado no `ShopService` ao abrir; o rebirth não zera; só conta de 02/12/2026 em diante); contagem "Baús abertos N" no topo. Detalhe: imagem, nome, raridade, abertos, quantos na mochila, o que cada baú dá (% do Cofre, 💎, itens), chance de cada raridade do item com a Sorte de caixa e a chance de vir no anzol sem sorte (`Extra.chestFishChance`).

#### Peso e tamanho (26/11/2026, pedido do usuário)
- Cada peixe tem `Kg` = peso médio de um adulto na vida real (Sardinha 0.1, Lambari 0.03, Tilápia 1, Bagre 3, Truta 1.5, Robalo 4, Salmão 5, Dourado 7, Atum-rabilho 250, Celacanto 80, Marlim-azul 200, Tubarão-martelo 250, Peixe-espada 90, Tubarão-baleia 15,000).
- Pescado = tamanho sorteado (`FishConfig.Size`, % do Kg, 50% a 1000% = até 10x), sempre em kg no jogo ("0.05 kg", "15,000 kg"; `kgText`).
- Faixas com os 9 nomes dos [tamanhos dos brainrots](brainrots.md) (`Size.Names`): Minúsculo até 70%, Pequeno 90, Médio 120, Grande 160, Muito grande 220, Enorme 300, Gigante 450, Golias 700, Titã até 1000. Chances (`Size.Bands`, 26/11/2026, queda mais suave a pedido do usuário): 10,5 / 17 / 25 / 18 / 13 / 8,5 / 5 / 2,5 / **0,5% Titã** (antes 15 / 22 / 28 / 17 / 10 / 4,5 / 2,2 / 0,8 / 0,5). Valor médio de um peixe ≈ 1,25x o preço base (antes ≈ 1,12x).
- **Sorte de pesca puxa o tamanho** (26/11/2026, pedido do usuário): a mesma sorte do lançamento (perfeito, rebirth, iscas) vale no sorteio do tamanho, pela regra de sempre da Sorte: chance da faixa × (1 + sorte × `Luck` da faixa), depois volta a 100%. `Luck`: Minúsculo/Pequeno/Médio 0, Grande 0,5, Muito grande 1, Enorme 1,5, Gigante 2, Golias 2,5, Titã 3 (`Size.Bands`, `FishConfig.rollSize(rng, sorte)`). Com +50%: Grande ×1,25, Golias ×2,25, Titã ×2,5 antes de voltar a 100%.
- Preço = `Price` × 1 a 5, linear no peso (100% = 1x, 1000% = 5x; `FishConfig.price`). A Peixaria vende do menor para o maior ("Vender 1" guarda os grandes) e mostra o total da espécie e o maior.
- Guardado: `data.Fish` (quantos) + `data.FishSizes` (id → lista de tamanhos; peixe de antes = 100%, `FishConfig.sizesOf`; zera no rebirth). Recorde: `data.FishBest` (maior tamanho de cada; o rebirth não zera) → "Recorde" no detalhe do Index, que também mostra o peso médio e o máximo.
- Cartão "VOCÊ PESCOU!": tamanho e peso + preço; peixe Titã ganha os raios e o som dos raros. Atributo `FishingCaughtSize`.
- **Aba Peixes** (26/11/2026, pedido do usuário): aba própria na mochila, do lado de Artefatos (ícone = peixe azul do usuário, `Theme.HudIcons.FishTab`, `assets/ui/hud/Peixes.png`; saiu da aba Itens). Um cartão por peixe + tamanho (tamanhos diferentes nunca empilham; mesmo tamanho = "xN"), maior primeiro, com tamanho · peso e quanto valem. O detalhe mostra só o tamanho e o peso DAQUELE peixe; o peso máximo possível só aparece no Index. Linha "Filtrar por" (a mesma dos Brainrots, com as opções trocadas pela aba): Preço (de um peixe), Tamanho (= peso em kg, mais pesado primeiro; 28/11/2026, era o % do tamanho) e Raridade + botão de ordem (`Extra.FishSortModes`, `Extra.sortFishCards`, `fishSortReversed`); o lápis do nome do time some nessa aba.
- **Peixe que pula da água no tamanho dele** (26/11/2026, pedido do usuário): escala = tamanho/100, de 0,5x a 10x, igual à da cabeça (`FishConfig.flyScale`, `Catch.SizeExponent` 1; 26/11/2026, era a raiz, 0,6x a 3,2x). Fica no tamanho cheio até 60% do voo (`Catch.ShrinkFrom`) e só então encolhe (antes usava o da cabeça, 1x a 2x, e encolhia desde o começo).
- **Peixe na cabeça**: clicar no cartão do peixe na mochila (ou "Segurar" no detalhe) segura AQUELE peixe (o tamanho do cartão; `HoldFish(id, tamanho)`) em cima da cabeça, braços para cima (`FishHoldService`, remote `HoldFish`, atributos `HeldFish`/`HeldFishSize`; desenho `Client/Controllers/FishHoldController`, modelo × `FishConfig.modelScale` = tamanho/100: 50% = 0,5x, 400% = 4x, Titã 1000% = 10x, `Size.ModelAtMax` 10; era até 2x, depois 6x, 26/11/2026 a pedido do usuário). Clicar de novo / "Guardar" tira; clicar na tela (fora de botão, sem janela aberta) com o peixe na cabeça também guarda (26/11/2026). Sai sozinho ao lançar a vara, pegar ovo/tralha, entrar na Arena, renascer ou vender o peixe daquele tamanho.
- Conquistas **Peixe Titã** por raridade ([Conquistas](metas.md)).

#### Prr Prr Aquapim na pesca (26/11/2026, pedido do usuário)
O Prismático novo (dono da [Habilidade Bolha](combate.md)) só sai pescando: brainrot no anzol que sai Prismático = 40% de ser ele (`FishConfig.Brainrot.Featured`; 26/11/2026, pedido do usuário, era 75%), 60% um dos outros Prismáticos. Fora dos ovos (`EggConfig.NeverInEggs`).
- **Comprimento pelo peso** (26/11/2026, pedido do usuário: peixe grande estava pequeno demais): o peixe 3D (cabeça e o que pula da água) tem no mínimo `FishConfig.LengthPerKg` (1,1) × Kg^(1/3) studs; o `Length` da lista vira o mínimo. Mudou: Atum 4,6 → 6,9, Celacanto 4,6 → 4,7, Marlim 5,6 → 6,4, Tubarão-martelo 5,6 → 6,9, Tubarão-baleia 7,5 → 27 studs; os outros ficam.
- **Mochila cheia** (26/11/2026, pedido do usuário): a pesca dá brainrot até `FishConfig.Brainrot.OverLimit` (5) acima do limite da mochila; depois, no lugar do brainrot vem peixe (na mordida e na hora de pegar, `FishingService` `fishingRoom`). Lançar com a mochila cheia mostra o aviso "Mochila de brainrots cheia! Não pescará mais brainrots" (`warnFull`, `FullText`; desde 26/11/2026 um aviso só, a pedido do usuário: não conta os 5 a mais que ainda vêm). `BrainrotService:Capacity`.
- 10/12/2026 (pedido do usuário, desenho dele): painel "Iscas" à direita da coluna da esquerda (Index/Skills/PvP), só dentro de um círculo de pesca do píer e com pelo menos uma isca (`Client/Controllers/BaitPanelController`, filho do `IndexHud/IndexIcon` como o botão da auto-pesca). Cada isca que você tem: emoji, "Nx" e Ativar/Desligar (remote `SetBait`, troca na hora e volta se o servidor recusar); mouse/toque no emoji = nome e efeito. Até 3 por linha, uma linha a mais a cada 3 (6 iscas = 2 linhas), nunca rola. Some no minigame de puxar (`FishingController:InMinigame`) e na mina. Enquanto você está no círculo as missões recolhem (`MissionController:MakeRoom(botão, chave)`, agora com chave: "AutoFish" e "Baits").
- 10/12/2026 (pedido do usuário): a janela (com a Roleta) abre crescendo do meio para fora: o `UIScale` fica na moldura `Pop` do tamanho do grupo, centrada (antes crescia da borda esquerda).

- Pular o giro (10/12/2026): clicar na roda girando ou no GIRAR para na fatia sorteada e mostra o prêmio 0,3 s depois (`FishWheel:Skip`, `Spin.SkipReveal`).

### Tralalero do mar

Pedido do usuário em 04/12/2026.

#### Paredes da ilha
- `Map/Island/Boundary`: 25 paredes invisíveis seguindo a linha que o usuário desenhou no print, bem longe da ilha, com as pedras do mar e o vulcão dentro (desde o mesmo dia a 120+ studs de qualquer terra: estava colada na praia do vulcão). Pontos em `MapConfig.Island.SeaWall`; `World/Relayout.island` refaz.
- Saíram o polígono de 16 lados (raio 371), a ponta sul do Coliseu e o "bolso" do Píer de pesca.

#### O Tralalero
- Na água (nadando, ou pulando sem parar com a água logo embaixo) a mais de 35 studs de qualquer terra (raios em 12 direções: chão acima da água ou peça sólida; ilha, pedras, vulcão, píer, barcos), nasce um Tralalero de 250% na água a 80 studs, vindo do lado do mar, metade dentro e metade fora da água. Até 04/12/2026 era "fora da linha antiga das paredes" e nascia só de pisar na água da praia atrás da Torre. A linha antiga (`SeaMonsterConfig.IslandZones`) ficou só para o arremesso achar onde cair.
- Nada até o jogador a 2,5x a velocidade dele (a maior entre a WalkSpeed e a velocidade de verdade). Pega a até `Throw.CatchRange` (14) studs além da frente dele, mesmo com o jogador fugindo, dá um bote até a boca encostar no jogador durante a preparação do golpe (`Throw.HitDelay`, no máximo `CatchRange × LungeSlack` studs) e toca a mordida do Glorbo na pancada (04/12/2026: antes só pegava com o jogador parado). Encostou = dá o golpe ("attack", todos veem pelo atributo `SeaMonsterThrowAt`, remote `SeaMonsterThrow`) e joga o jogador de volta na ilha: voo em arco com uma cambalhota até 25 studs para dentro da praia mais perto no caminho até o meio da ilha (`SeaMonsterConfig.Throw`; o voo é feito pelo cliente, dono do personagem). Caiu no chão = ele some.
- Aparece em 0,5 s; pés num chão sem água (terra, pedra, píer, barco) = some em 0,5 s. No ar não conta.
- Pisar = some NA HORA e cancela o ataque (05/12/2026, pedido do usuário): só pés no chão (encostar de lado não conta); a tela some com ele no mesmo quadro (`grounded`, sem esperar o servidor), o bote que ainda não arremessou é cancelado e o "SeaMonster"(false) sai mesmo na folga do `Cooldown`. Só no voo do arremesso não confere.
- Cliente vê o nado (`Client/Controllers/SeaMonsterController`, remote `SeaMonster`), servidor guarda (`SeaMonsterService`: atributos `SeaMonsterAt`/`SeaMonsterFrom`), todos veem. Números em `Shared/Config/SeaMonsterConfig`.

#### Água como teto (04/12/2026, pedido do usuário)
- Nadar para baixo não dá: `Client/Controllers/SwimSurfaceController` segura o corpo a no máximo `GameConfig.Swim.MaxDepth` (2,5) studs abaixo da superfície.
- A câmera nunca fica embaixo da água: o `WaterCameraController` sobe a câmera para cima da superfície se ela ainda estiver dentro (superfície pelas células do Terrain, `Client/UI/WaterSurface`).

#### Some depois da mordida (04/12/2026)
O servidor tira o Tralalero `Throw.VanishAfter` (1 s) depois da pancada, sempre (`SeaMonsterService`), pouse ou não. Folga de `Throw.Cooldown` (4 s, 05/12/2026, pedido do usuário) depois da mordida: o cliente nem confere onde o jogador está e o servidor recusa nascer outro (`lastThrow`, com 0,5 s de margem pela demora do aviso); passou a folga ainda em mar aberto (ex.: rebatido no ar de volta para a água) = nasce outro. Levou tacada no meio do voo (`FrozenUntil`) = o voo para e o ragdoll manda; caído de tacada não é pego até levantar. Antes, rebatido no ar, ele ficava parado "já jogou" para sempre.
- Time que segue no tamanho mínimo (0%) com o dono em cima da água, nadando ou pulando nela (`FollowController` `overWater`; 04/12/2026, pedido do usuário).
