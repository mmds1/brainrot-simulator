# PvP (Ranqueado Solo, Arena Ranqueada e Duelo)

> Elo, ranks, robôs, prêmios e regras do PvP.

**Números atuais (JSON gerado do jogo):**
- [ArenaConfig](data/ArenaConfig.json) (8 KB)
- [DuelConfig](data/DuelConfig.json) (1 KB)

## Resumo

Ícone PvP no HUD abre o menu:

- **Ranqueado Solo**: luta por turnos 3x3 contra o time salvo de outro jogador (assíncrono) ou robôs; troféus, ranks de Bronze a Lenda, Top global, prêmios por divisão e vitórias do dia, loja do PvP.
- **Arena Ranqueada**: 4 times em tempo real (3 adversários), elo próprio, os 2 primeiros ganham; 60 s para montar a formação.
- **Duelo**: 1x1 contra outro jogador do servidor (convite), sem prêmio de rank.

Robôs (`ArenaConfig.Bots`): ficam mais fortes por rank (raridade, estrelas, mutação, tamanho, artefatos pelo papel, stats a mais pelos troféus) e se arrumam na formação (Tanks na frente).
Placar do PvP na praça alterna Solo/Arena.


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Duelo e Arena Ranqueada

16/11/2026, pedido do usuário. O ícone **PvP** agora abre um menu com dois cartões (`Client/Controllers/PvpMenuController`):

- **RANQUEADO** (troféu do usuário, `assets/ui/hud/Trofeu.png` → `Theme.HudIcons.Trophy`)
  - **Solo**: o PvP de sempre (`ArenaController` no modo Solo, elo `data.Arena`)
  - **Arena**: Arena Ranqueada de 4 times (`ArenaController` no modo Arena, elo `data.ArenaRanked`)
- **DUELO** (espadas das Skills): **Convidar** → lista de quem está no servidor (`DuelController`)

O prompt do Placar do PvP na praça também abre esse menu.

#### Arena Ranqueada (4 times)
- Você + 3 times: defesas salvas do pool da Arena (`ArenaRankedPool_v2_`, de qualquer servidor) ou robôs do seu elo (`makeBot`, a mesma curva do Solo). As 3 primeiras lutas são só contra robôs.
- Luta do evento [Arena (evento)](eventos.md) (`ArenaEngine`), desenhada pelo `ArenaBattleController` em cima da torre do PvP (`Client/UI/RankedArenaStage`: a torre `Map/BattleStage` escalada, os brainrots pisam no chão dela; a areia de antes saiu a pedido do usuário). Botão **2x** só nessa tela (`Ranked.speed`; o cliente avisa `RankedArenaDone` e o servidor solta o resultado antes). Sem a caixinha Auto na janela da Arena. Sem os tapetes vermelho e azul do Solo (`Rug*`). Câmera 25 studs mais perto que a do Coliseu (`Ranked.cameraCloser`). Mensagens pelo remote `ArenaBattle` com `Ranked = true`.
- 4 s para arrastar a formação (era 15; o evento do Coliseu continua com 15) (`RankedArenaFormation`), contagem, luta, tabela de dano e a janela da Arena volta com o resultado.
- Pontos (troféus) pela colocação (`ArenaConfig.Ranked.Places`, `ArenaRules.placeDelta`), d = média dos outros 3 − os seus:
  - 1º: 58,5 + 0,08·d (46 a 78) (25/11/2026: +30%, era 45, 35 a 60; 16/11/2026: ganho pela metade, era 90)
  - 2º: 5 + 0,08·d (3 a 9) (25/11/2026: era 4, 2 a 7)
  - 3º: perde LossBase do rank × 1,5 (metade a dobro disso; 25/11/2026: o pedido era +20%, ficou +25% para não ter número quebrado; era × 1,2; 16/11/2026: era × 2)
  - 4º: perde LossBase × 3 (25/11/2026: era × 2,4; antes × 4)
  - nunca cai do rank alcançado na temporada
- Botão **Sair** (16/11/2026): seu time caiu inteiro e a luta continua → botão vermelho embaixo no meio (`Ranked.showLeave`, remote `RankedArenaLeave`). O servidor confere a queda (`Result.Eliminated`) e manda o fim na hora: tabela de dano e troféus da colocação em que caiu.
- Zerar o elo da Arena: subir `ArenaConfig.Ranked.ResetVersion` (1 = 16/11/2026) e o `_vN` das `RankedStores`.
- Janela antes de entrar: no modo Arena o cartão do meio do time diz "CENTRO" (luta no centro); no Solo o 1º diz "FRENTE".
- Mesmos ranks e prêmios de rank que o Solo (1º e 2º contam como vitória). Nenhuma luta do PvP paga moedas (28/11/2026, pedido do usuário; eram segundos de renda que caíam ao longo do dia). Defesas atacadas na Arena não perdem nada.
- Boost de moedas do rank: vale o maior dos dois elos.

#### Placar da praça
`ArenaService` troca o Top 10 entre Solo e Arena a cada `ArenaConfig.Board.SwapSeconds` (8 s); o título (`Title`) muda junto. Top 100 da Arena em `ArenaRankedTop_v2_`.

#### Duelo 1x1
- `DuelService` + `Config/DuelConfig` (convite 20 s, formação 60 s).
- Convite → janela "DUELO!" na tela do outro (igual à doação de ovo) → os dois arrastam a formação no palco da luta (`BattleController:Prepare` com "✅ PRONTO!"/"Desistir") → com os dois prontos, `BattleEngine` Mode "Duel".
- Sem 2x, sem Pular, sem pausa. Sem troféus nem prêmios. Atributo `InDuel` bloqueia Torre e PvP; "EM COMBATE" no peito.

Ligado a [Luta e Torre](pve.md), [Telas do jogo](fluxo.md), [Arena (evento)](eventos.md).

- 16/11/2026: Arena Ranqueada sem cronômetro na preparação: botão "LUTAR! (Espaço)" ou Espaço (remote `RankedArenaReady`) e contagem de 3 s. `ArenaConfig.Ranked.PrepTime` 60 = só o limite para quem não aperta.

#### Arena amistosa (17/11/2026)
- Menu PvP → Duelo: "Solo" = convite do 1x1 de sempre; "Arena" = lobby da Arena amistosa (`DuelService` `Friendly`, remotes `FriendlyArena*`).
- Lobby = a preparação da Arena Ranqueada (palco de areia) com `Friendly = { Host, Empty }` na mensagem "Prep"; lugares vazios com "+Bot" flutuando (qualquer um do lobby), botão "Convidar" (lista do `DuelController` no modo "Arena", convite na janela do duelo com `Kind = "Arena"`).
- Quem aceita entra num lugar vazio; sem vazio, no lugar de um robô. Só o anfitrião aperta LUTAR. "Sair" sempre à vista; anfitrião saindo no lobby fecha para todos.
- Nível máximo como no duelo, sem troféus nem prêmios. Formação/LUTAR/Sair/2x usam os remotes da Arena Ranqueada, repassados por `ArenaService.Friendly`.

- Robôs com stats a mais: ~~19/11/2026 Ouro +10%, Platina +20%, Diamante para cima +30%~~. **26/11/2026** (pedido do usuário): abaixo da Platina nada; de Platina III (1500 🏆) +10% até Lenda III (6000 🏆) +30% em linha reta pelos troféus, Lenda inteira +30% (`ArenaConfig.Bots.StatBonus` `From`/`To`, `ArenaBots.statBonus`; Vida/Ataque/Velocidade; não vale na Arena amistosa do Duelo).
- 21/11/2026: janela do PvP: cartões do time com a FRENTE à direita (a luta vai da esquerda para a direita); "🥚 Abrir" do resultado só enquanto o ovo do prêmio está na mochila; letras maiores nos botões.
- ~~21/11/2026~~ (trocado em 26/11/2026, abaixo): robôs do PvP do rank Lenda para cima (Lenda III, II e I; Solo e Arena Ranqueada, não no Duelo): todo brainrot Mítico ou Prismático (sorteado por brainrot), 3★, tamanho 300–400% sorteado e talento perfeito (100%), por cima da reta de poder (`ArenaConfig.Bots.Elite`, `ArenaService` `makeBot`).
- **Robôs mais "reais"** (26/11/2026, pedido do usuário; Solo e Arena Ranqueada, não no Duelo): o time sai do `Shared/Arena/ArenaBots`. Bronze = a reta de sempre (`From`/`To`); da Prata para cima, perfil por rank (`ArenaConfig.Bots.Profiles`): cada brainrot sorteado como o de um jogador (raridade e estrelas por peso, tamanho, nível, teto do talento por stat e talento atual = teto × 80–100%) + mutações pelo time. Nível 200 da Platina para cima.
  - Diamante e Mestre (fixo pelo usuário): tamanho 280–400%, teto 75–100%, 80% 2★ e o resto 1★/3★, Míticos e Prismáticos com 8% de Lendário, 30% de chance de 1–2 Dourados. Mestre = mais Prismático e mais 3★ dentro da mesma regra.
  - Lenda (fixo): igual, mas só Míticos (20%) e Prismáticos (80%), sempre 1 Dourado (35% dois) e 50% de um Arco-íris.
  - Prata, Ouro e Platina: degraus de ~×1,6 de Poder entre o Bronze I (~150K) e o Diamante (~960K); Mestre ~1,1M, Lenda ~1,55M (antes: Diamante 1,25M, Lenda 1,95M com tudo 3★ e talento perfeito).
  - **26/11/2026 (pedido do usuário, vale por cima das 3 linhas acima):** mutação sorteada **por brainrot** (`Mutation` = pesos None/Golden/Rainbow, `ArenaBots` `rollMutation`; saiu o sorteio pelo time `Mutations`/`Counts`). Lenda: 30% 2★ / 70% 3★ e 10% sem mutação / 70% Dourado / 20% Arco-íris. Acima do Diamante (Mestre e Lenda): teto 80–100%, tamanho 300–400%. Escada dos outros (estrelas 1★/2★/3★ e sem/Dourado/Arco-íris por brainrot):

    | Rank | Estrelas | Mutação |
    |---|---|---|
    | Prata | 30/65/5 | 97/3/0 |
    | Ouro | 20/70/10 | 90/10/0 |
    | Platina | 10/75/15 | 75/22/3 |
    | Diamante | 5/70/25 | 55/38/7 |
    | Mestre | 0/55/45 | 30/58/12 |
    | Lenda | 0/30/70 | 10/70/20 |

    Poder (`arena_bots_check`): Ouro ~380K (era 358K), Platina ~675K (583K), Diamante ~1,09M (860K), Mestre ~1,53M (1,03M), Lenda ~2,28M (1,52M). Vale no PvP Solo e na Arena Ranqueada (mesmo `makeBot`).
  - Conferir: `lune run tools/battlesim/arena_bots_check [N]` (média de N times por divisão). Os stats a mais (`StatBonus`) continuam.
- **Robôs pensam na Arena** (26/11/2026, pedido do usuário; Arena Ranqueada e Arena amistosa do Duelo): etiquetas de papel por espécie em `Config/BattleTagConfig` (Tank, AoE, SingleTarget; o jogador não vê).
  - Formação: na preparação os robôs ficam em lugares sorteados; no LUTAR (ou fim do tempo) cada robô troca de lugar vendo a formação final dos outros (`Shared/Arena/BotFormation.arrange`, chamado no `Ranked.fight` e no fight do `DuelService`); a tela desliza os brainrots para o lugar novo. Meio = Tank de mais Vida, senão AoE de mais Vida, senão o de mais Vida. Lados = a ordem com melhor confronto (`Layout.opponent`): SingleTarget quer AoE (+3) ou Tank (+2) e foge de SingleTarget (−3); os outros fogem de SingleTarget (AoE −2, resto −1).
  - Artefatos: por pesos da etiqueta (`BattleTagConfig.Artifacts`: Tank = Vida/escudo/redução/espinhos/maçã; SingleTarget = Ataque/crítico/penetração/Jakalopita/Julgamento; AoE = Julgamento/Chamas de Goes/Jakalopita (valem em cada alvo da área)/Ataque, Bombardiro e Lirilì com peso a mais em Julgamento e Chamas; sem etiqueta = misto) + peso por espécie (`SpeciesArtifacts`, ex.: Cappuccino com Bambu), na raridade do brainrot sem repetir tipo (`ArenaBots.equipArtifacts`, no lugar do `ArtifactConfig.equipRandom`; vale também no Solo). Etiqueta **MultiHit** (28/11/2026: Bobrito, Chimpanzini, Lirilì, Tung, Espressona) = mais peso na Jakalopita; Lirilì e Bobrito com ela sempre no 1º lugar (`BattleTagConfig.FixedArtifacts`), o resto pelo sorteio; vale também na Torre ([Luta e Torre](pve.md)).
  - PvP Solo (26/11/2026, pedido do usuário): os stats a mais por troféus e os artefatos pelo papel já valiam (mesmo `makeBot`); agora a fila do robô também: Tanks na frente por Vida, depois os outros por Vida, o mais frágil atrás (`BotFormation.line` no `makeBot`; antes era a ordem do sorteio).
  - Conferir: `lune run tools/battlesim/bot_formation_check` (bônus por troféus, artefatos e lugares escolhidos na Arena e fila do Solo).
- **Sem repetir oponente** (25/11/2026, pedido do usuário): na Arena Ranqueada, quem esteve na luta anterior (ganhando ou perdendo) não cai na próxima (`data.ArenaRanked.Recent` = só os jogadores da última luta, gravado no `Ranked.fight`; filtro no `Ranked.opponents`). O PvP Solo já não repetia os últimos 10 (`Matchmaking.RecentSize`).

#### Poder na Arena (06/12/2026)
- Arena Ranqueada, evento Arena e Arena amistosa mostram o Poder das lutas em tempo real: `BrainrotStats.arenaPower`/`arenaPowerOf` (Velocidade pesa pouco, como os ataques/s). PvP Solo e Duelo (por turnos) continuam com o Poder de sempre. A tela do PvP escolhe pelo `View.mode` (`ArenaController` `powerOf`). Ver Simulador de lutas.

#### Desempate (16/12/2026, pedido do usuário)
- Times agindo no mesmo instante (até `CombatConfig.TieEpsilon`): sorteio de quem vai primeiro (`untie` no `ArenaEngine`). Alvos empatados: o menor `TieRoll`, número sorteado para cada brainrot no começo da luta. Nunca a ordem da lista nem a letra do time.
- Os times A e B ficam lado a lado: o lugar 1 do A luta com o 3 do B (luta espelhada = lugares invertidos).
- Conferir: `lune run tools/battlesim/arena_tie_check [lutas]`.
