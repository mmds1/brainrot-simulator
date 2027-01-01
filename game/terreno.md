# Terreno, economia e progressão da conta

> Pedestais, Cofre, casa e academia, tralhas, árvore de skills, moedas offline, Depósito e Rebirth.

**Números atuais (JSON gerado do jogo):**
- [ShowcaseConfig](data/ShowcaseConfig.json) (2 KB)
- [HouseConfig](data/HouseConfig.json) (1 KB)
- [GymConfig](data/GymConfig.json) (2 KB)
- [SkillConfig](data/SkillConfig.json) (13 KB)
- [UpgradeConfig](data/UpgradeConfig.json) (1 KB)
- [JunkConfig](data/JunkConfig.json) (5 KB)
- [DepotConfig](data/DepotConfig.json) (1 KB)
- [RebirthConfig](data/RebirthConfig.json) (1 KB)

## Resumo

Cada jogador ganha um **terreno** ao entrar (8 por servidor), com o nome e a foto dele em cima.

- **Pedestais** (`ShowcaseConfig`): começam em 0; o 1º é grátis e os outros custam moedas (`SlotPrices`). Brainrot exposto gera moedas/s para o Cofre
  e transforma os diamantes guardados nele em 💎 (💎/min pelo nível do pedestal, que evolui em 7 níveis = 7 raridades, mais +1 💎/min por nível da casa e por rebirth).
  Botões "expor melhores" (💎, 💰 ou equilibrado).
- **Placa do terreno**: mostra o nome do dono e os likes; cada jogador pode apreciar o terreno de outro uma vez, para sempre.
- **Cofre**: junta as moedas dos pedestais até um limite; coleta encostando. O limite sobe pela skill infinita "Cofre" da árvore e pelos Super chefes vencidos
  (base × (1 + % das skills)). Muitos prêmios de evento pagam "% do Cofre".
- **Casa e academia** (`HouseConfig`, `GymConfig`): a casa tem níveis pagos em 💎; esteira (Velocidade), saco de pancada (Ataque) e colchonete (Vida) treinam o talento atual de um brainrot por minuto, mais pelo nível da casa.
- **Menu da Casa**: ícone "Casa" do HUD, abre de qualquer lugar. Abas Casa (evoluir, nome do terreno), Cofre (coletar, aumentar a capacidade), Academia (quem treina em cada máquina)
  e Pedestal (liberar, evoluir, trocar o brainrot, organizar por moedas, diamantes ou equilibrado).
- **Tralhas** (`JunkConfig`): caem no Coliseu em lotes; o jogador carrega até 4 (fica mais lento) e entra no próprio terreno para receber as moedas. Sem teleporte com tralha.
- **Árvore de skills** (`SkillConfig`): 3 árvores pagas com 💎 (economia, jogador, brainrots): multiplicador de moedas, valor das tralhas, velocidade, pulo, Vida, crítico, escudo, roubo de vida, Cofre...
- **Moedas offline**: ao voltar, o jogo paga o que os pedestais renderiam fora (botão Coletar).
- **Depósito**: guarda o que não coube na mochila (ex.: brainrot comprado no Correio com a mochila cheia).
- **Rebirth** (`RebirthConfig`, até 15): depois do Inferno. Mantém diamantes, artefatos, brainrots (voltam ao nível 1), ovos, itens, PvP, Index e conquistas;
  zera moedas, skills, casa, pedestais, Cofre e Torre. Por rebirth: +20% de Sorte, +1 💎/min por pedestal,
  +20% nas tralhas, +15% nos eventos, +15% de Sorte da mina,
  +20% de chance de mutação, +30% de sorte de pesca, expedição 5% mais curta.


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Cofre e vitrine

Mudou bastante em 05/11/2026, a pedido do usuário: a vitrine dá **diamantes**, e o Cofre guarda as **moedas das tralhas**.

#### Duas moedas
- **Moedas** 💰: pagam a fusão. Vêm das tralhas (pelo Cofre), da Torre, da Arena e dos eventos.
- **Diamantes** 💎: moeda nova, gerada pelos brainrots expostos na vitrine. Ficam em `data.Diamonds`, passam por `CurrencyService:AddDiamonds`/`TrySpendDiamonds` e aparecem no HUD, ao lado do Poder. Servem para comprar a Árvore de skills.

#### Vitrine (lugares do terreno)
- Os brainrots expostos ficam nos `Slots/SlotN/Spot` do terreno. O jogador começa com 0 lugares (09/11/2026, pedido do usuário; eram 3): o 1º cadeado diz **"Grátis!"** e libera sem pagar; depois o 2º custa 100 e o 3º 400, e do 4º em diante os preços de antes (1.2K, ×8). Sempre o próximo da fila fica à venda com cadeado e prompt (`ShowcaseConfig.StartingSlots`/`SlotPrices`).
- Preços (`ShowcaseConfig.SlotPrices`): grátis, 100, 500, 2K, 10K, 100K, 1M, 5M, 50M, 500M. **10 lugares desde 22/12/2026** (eram 12; os de 3B e 20B saíram e quem tinha pago recebe tudo de volta, com os níveis: migração 19).
- 22/12/2026 (pedido do usuário): uma coluna de 5 de cada lado, perto do muro, a cada 13 studs (eram 8). O brainrot olha para o caminho do meio (o "Spot" do mapa manda), assim os muito grandes não se atravessam. Ímpares à direita de quem entra, pares à esquerda.
- **Evoluir o lugar** (menu do lugar, botão "⬆ Evoluir", remote `UpgradeSlot`; paga moedas `SlotUpgradeCosts`: 3K, 15K, 100K, 1M, 100M, 1B desde 21/11/2026 (antes 3K, 15K, 50K, 250K, 1,5M, 10M; 3K, 9K, 24K, 100K, 300K, 1M desde 13/11/2026; os 3 últimos eram 60K, 150K, 360K; em 12/11/2026 tudo +200%, eram 1K, 3K, 8K, 20K, 50K, 120K); nível máximo 7 desde 10/11/2026, eram 10: a migração 9 devolveu as moedas dos níveis 8–10): cada nível dá **+1 💎/min** (nível 1 = 2/min) e põe mais um tapete embaixo, um pouco mais escuro (degradê), deixando o brainrot mais alto (`applySlotLevel`, tapetes `PadLayer`).
- **Raridade do lugar** (10/11/2026, pedido do usuário): cada nível é uma raridade (`ShowcaseConfig.SlotRarities`): 1 branco, 2 Incomum, 3 Raro, 4 Épico, 5 Lendário, 6 Mítico, 7 Prismático (arco-íris). O círculo do meio (`PadInner`) fica na cor e ganha o brilho de área do Cofre, com a parede de luz pela metade (`SlotGlowHeight` 1,2; `AreaRing` com `Height`, `KeepPad`, `Rainbow`; `ShowcaseService.paintInner`). Lugar trancado: cinza e sem brilho. O menu do lugar mostra a raridade colorida. O `AreaRingController` refaz o efeito quando a peça sobe ou um atributo muda.
- **Cada exposto gera diamantes**: **4 💎/min** no nível 1 do lugar (era 2 até 13/11/2026), +1 por nível (`ShowcaseConfig.diamondsPerMinute`). Cada diamante gerado sai do stat **Diamantes** do brainrot.
- **Cada exposto gera moedas** (07/11/2026, pedido do usuário): o stat **💰 moedas/s** do brainrot (`brainrot.Gold`, `Shared/Brainrot/Gold`), que **nunca acaba**. Vai para o Cofre com o multiplicador de moedas, até o limite dele. Mínimo por raridade (`BrainrotConfig.GoldMin`, pela metade desde 12/11/2026, com uma casa decimal, migração 10): Comum 0,5, Incomum 1,5, Raro 3, Épico 7,5, Lendário 15, Mítico 35, Prismático 125; o [Tamanho](brainrots.md) multiplica até 3x (`Gold.perSecond`, usado no Cofre, na plaquinha, na mochila, no menu do lugar e no "Expor moedas"); o máximo é 10x o mínimo (`GoldMaxMultiplier`), sorteado ao chocar com a mesma curva dos diamantes. Os antigos ganharam o seu na migração 8. Aparece na mochila (acima dos diamantes), na plaquinha e no menu do lugar.
  - Quando o stat zera, ele para de gerar.
  - O **máximo** (`DiamondMax`) nunca muda; com estrelas ele vale × (1 + `StarBonus`) (`Diamonds.max`, 13/11/2026) e a fusão de estrelas enche a barra de novo (ver [Estrelas e fusão](brainrots.md)). As moedas/s também crescem com as estrelas.
- O nível de cada lugar fica em `data.SlotLevels` ("3" → nível); sem entrada = nível 1.
- **Clicar no lugar** (`Client/ShowcaseSlotController`):
  - com o mouse em cima, o lugar fica branco (Highlight, só no seu terreno);
  - o clique abre um menu com os seus brainrots, os com mais diamantes primeiro;
  - escolher um põe ele naquele lugar, e quem estava lá volta para a mochila. Também dá para tirar quem está no lugar.
  - Remote: `ShowcaseBrainrot(id, true, lugar)`.
- Um ovo novo vai sozinho para um lugar livre. Dois botões "Expor melhores" (07/11/2026): **💎** troca só quem está exposto e já acabou os diamantes por quem ainda tem (os com mais primeiro) e enche os lugares livres; sem ninguém com diamantes para pôr, nada muda (12/11/2026; antes punha os que tinham mais) e **💰** os que geram mais moedas/s (remote `ShowcaseBest`, modo `"Diamonds"`/`"Gold"`). Terceiro botão **Expor balanceado ⏱️** (`"Balanced"`, 13/11/2026): mais moedas/s, primeiro entre quem ainda tem 💎; desde 22/11/2026 os pedestais que sobram ficam com os sem 💎 que mais dão moedas/s (antes os zerados saíam e o pedestal ficava vazio).
  - "Expor melhores de diamantes" (13/11/2026, pedido do usuário): depois de trocar e encher, os expostos trocam de lugar entre si: mais diamantes no pedestal de nível maior (gera mais 💎/min); empate = lugar de número menor (`ShowcaseService`, `ShowcaseBest`).
- A plaquinha do exposto mostra "Nv X · 💎 restante".
- O contador "🏠 expostos/liberados" fica no canto de cima à direita da tela (ver [Telas do jogo](fluxo.md)).

#### Stat de diamantes dos brainrots
O sorteio é feito ao chocar e está em `Shared/Brainrot/Diamonds`. O brainrot já vem cheio: o atual começa igual ao máximo.

| Raridade | Mínimo | Máximo (10×) |
|---|---|---|
| Comum | 10 | 100 |
| Incomum | 20 | 200 |
| Raro | 40 | 400 |
| Épico | 80 | 800 |
| Lendário | 150 | 1500 |
| Mítico | 200 | 2000 |
| Secreto | 350 | 3500 |

- A curva é `P(m ≥ x) = exp(−0,712 × (x − 1)^0,913)`, com m de 1 a 10 (`BrainrotConfig.DiamondCurve`).
- Testado com 200 mil sorteios: **91,9%** vêm com até 5× (um Secreto até 1750) e **0,51%** vêm com 10× (um Secreto com 3500).
- Os brainrots antigos ganharam o sorteio na **migração 6**.

#### Cofre
- O limite do Cofre é **2.500 moedas** no começo (era 1000 até 12/11/2026). Ele **não depende mais dos brainrots**: sobe com a melhoria "Cofre" (`UpgradeConfig`).
- **Melhoria do Cofre** (07/11/2026, pedido do usuário): paga com **diamantes**, níveis sem fim, cada nível dá **+250** na base do limite (+100 até 10/11/2026, +200 até 12/11/2026) (a base ainda ganha o `VaultBonus` e as % da árvore de skills). Preço do 1º nível: 10 💎; cada próximo = anterior × 1,10 + 5, arredondado para baixo (10, 16, 22, 29, 36, 44, 53...). No nível 56 chega em 10.000 💎 e não sobe mais. Total até lá: ~112K 💎. O painel mostra só a base que você já comprou ("+4.100 de base comprados") e "Próximo nível: +200 de base", porque o limite com os bônus não batia com a conta da base; o limite de verdade fica na placa do Cofre.
- A melhoria **Mochila** saiu (07/11/2026): o jogador carrega `JunkConfig.CarryCapacity` = 4 tralhas (3 até 09/11/2026), mais o bônus da árvore de skills.
- **As tralhas entregues no terreno viram moedas DENTRO do Cofre.** Cada uma vale um valor fixo: 10 moedas, ou 150 na rara (ver [Tralhas e Octógono](eventos.md)). O que não couber se perde, e aparece o aviso "Cofre cheio!".
- **Estágios**: o atributo `Stage` vai de 0 a 5 e sobe a cada 20% do limite. O `Client/VaultController` mostra os ossos `estagio1` a `estagio5`.
- **Tudo do Cofre no Menu da Casa** (24/12/2026, pedido do usuário): o "Melhorias" abre a 2ª aba dele, no lugar do painel de antes; coletar por ali vale de qualquer lugar.
- **Coleta pela tela do jogador** (22/12/2026, pedido do usuário; vale por cima do que as linhas de baixo dizem de `Touched`, laço do servidor e caixa retangular): o `Client/VaultController` percebe a entrada no tapete (`onPad`: círculo do tapete + `VaultReachMargin`, até `VaultCollectAbove` 20 studs acima, qualquer peça do personagem), toca na hora a porrada, o som, as moedas e some com o dinheiro, e só então pede `CollectVault`. O servidor só confere (dono, a até `VaultCollectDistance` 30 studs, recarga com `CollectGrace` 0,3 s de folga) e muda os números; recusou = o dinheiro volta a aparecer. O botão "Coletar" das Melhorias usa o mesmo `VaultController:Collect()`. O contador `Collects` serve só para os Cofres dos outros e o auto coletar. Conferir: `lune run tools/plots/vault_collect_check`.
- **Coletar** = encostar no `CollectPad`. Aplica o multiplicador de moedas, sobe o contador `Collects`, toca `withdraw_money` ou `withdraw_money2`, e as pilhas zeram 0.15 s depois.
- A placa mostra "moedas/limite" e "CHEIO!".
- **Peças**: "Base" (o pivô), "Hitbox", "CollectPad" e "DisplayAnchor/Display". O prompt "Melhorias" (só o Cofre) fica no `Vault/Base`.
- Montagem: `Plots.buildVault`, pelo botão "Cofres" do plugin (ver Modelos do Blockbench).
- **40% maior** (22/12/2026, pedido do usuário): modelo, caixa e tapete de coleta (`VAULT_SCALE` 1,4; tapete de 5 para 7). A animação e as pilhas usam a escala do Model.
- A Piñata paga 50% do limite do Cofre a cada 20 mil de dano do PRÓPRIO jogador (13/11/2026; era 75% pelo dano do servidor, e 15% até 12/11/2026).
- **Multiplicador de moedas nas tralhas** (06/11/2026): entra quando as tralhas são depositadas no Cofre (`JunkService`), então o Cofre já mostra o valor ganho (17 de base com +100% = 34); a coleta não multiplica de novo.
- **Limite do Cofre a mais para sempre** (06/11/2026): `VaultBonus` (prêmios do [Chefão da Torre](pve.md)) somado na **base** do Cofre, e o % da árvore de skills vale em cima dele: limite = (melhoria + VaultBonus) × (1 + soma das %). Regra do usuário: tudo que aumenta a base também ganha as porcentagens.

#### Cofre cheio e números (07/11/2026, pedido do usuário)
- Entregar tralha no terreno: das mais baratas para as mais caras, entram todas que cabem INTEIRAS no Cofre (`ShowcaseService:VaultFree`); se nenhuma cabe mas o Cofre não está 100% cheio, entra UMA, a de valor mais perto do que falta (o Cofre enche, o resto se perde); as que não cabem ficam na mão esperando espaço (coletar o Cofre libera, e a entrega continua sozinha enquanto você está no terreno). Aviso "Cofre cheio" uma vez por vez que enche. Antes o que não cabia se perdia.
- Todo valor que entra no Cofre aparece como "+N 💰" subindo em cima dele, para todos (`DepositVault` → remote `VaultGain` → `Client/VaultGainController`). As moedas dos brainrots entram somadas, uma vez por segundo. Desde 23/12/2026 (pedido do usuário) o número tem tamanho em studs (metade do que era, e encolhe de longe) e, com a placa à vista, nasce à direita do valor ("5K/130K"), na mesma linha, e sobe ao lado do texto (medido pelo `TextBounds`); de longe, sem a placa, sobe no meio. O "+N" da coleta em você ficou 40% menor e à direita do personagem (`CurrencyHudController` `bigFloat`).
- DEBUG: o chip da mochila no HUD mostra o valor das tralhas da mão (`🎒 3/3 · 💰90`; atributo `CarryValue`, com skills e multiplicador).

#### 07/11/2026 (2)
- **Tralhas não entram mais no Cofre**: entrar no próprio terreno paga todas na hora, no saldo (com skills e multiplicador; "CoinBurst" ♻️). Saiu a lógica de Cofre cheio/tralha esperando (`VaultFree`). O Cofre agora só junta as moedas/s dos brainrots expostos.
- A placa do Cofre (`Display`) só aparece a até 15 studs (`ShowcaseConfig.VaultDisplayDistance`) e é vista através das paredes (`AlwaysOnTop`).
- **Placa do valor** (07/11/2026): aparece com o PERSONAGEM a até 69 studs (`VaultDisplayDistance`; era 15, depois 45, 55 e, em 23/12/2026, +25%, tudo a pedido do usuário), medido no cliente (`Client/VaultController`). Antes era o `MaxDistance` do BillboardGui, que mede da câmera: com a câmera afastada a placa sumia.
- **Moeda em cima do Cofre** (23/12/2026, pedido do usuário): no lugar do emoji da placa, a moeda 3D da coleta gira em cima do "COFRE" e dá um pulo com uma volta a mais a cada 5,7 s, amassando ao cair (no mesmo dia: era a cada 1,9 s, mais baixa e sem o texto). Moeda e "COFRE" 30% maiores no mesmo dia (pedido do usuário; `VaultCoin.Diameter`, `VaultTitleHeight`; o valor e o "Encoste para coletar" ficaram iguais). Aparece e some junto com a placa (`Client/UI/VaultCoin`, `ShowcaseConfig.VaultCoin`); fica escondida no passo do Cofre do [Tutorial](metas.md), onde está a seta. Através de paredes só o texto e o valor aparecem, a moeda não.

#### Janela do pedestal (11/11/2026, pedido do usuário)
- Título "💎 Pedestal <raridade> · gera N 💎/min" (sem o número do lugar e sem o nível).
- Vazio: "Pedestal vazio: o brainrot daqui gera 💎 e o 💰 dele vai para o Cofre."
- Desempenho (04/12/2026): o 3D da grade só é montado e desenhado nos cartões perto da área à vista; fechada por 20 s, a grade inteira é apagada e volta ao abrir (`ShowcaseSlotController` `freeGrid`). Desempenho
- Evoluir: botão verde embaixo no meio, "⬆ Evoluir · +N 💎/min", com o preço em cima (vermelho se faltar moeda).

#### Plaquinha do brainrot no pedestal (11/11/2026, referência do usuário)
- Quatro linhas: o nome em branco, a raridade embaixo na cor dela ("Comum", "Épico"...), "💰 N/s" (dourado) e "💎 N" (azul) lado a lado, e "Nv N".
- Nome, raridade, moedas e diamantes com **degradê na letra** (mais claro em cima, cor cheia embaixo, contorno escuro): `Shared/Util/TextGradient.apply(label, cor?)` (UIGradient multiplica a cor da letra). Os ovos do [Campo de ovos](ovos.md) seguem igual: nome em branco, raridade embaixo na cor dela, preço.
- Diamantes de cada brainrot (12/11/2026, pedido do usuário): sem sorteio, base da raridade × tamanho (até 3x com 400%): Comum 20, Incomum 40, Raro 80, Épico 160, Lendário 300, Mítico 400, Prismático 700 (o dobro do mínimo de antes). Os que já existem ficam com o valor deles. **13/11/2026** (pedido do usuário): Comum 30, Incomum 60, Raro 150, Épico 300, Lendário 500, Mítico 800, Prismático 1.600; a migração 11 sobe o máximo e o que ainda tem dos salvos na mesma proporção da raridade.

#### Time que segue
- Dentro de qualquer terreno COM DONO, seu ou de outro jogador (em cima do `Floor`), o time que segue fica no tamanho 0%, para todos que olham (23/12/2026, pedido do usuário; `FollowController` `insideOwnedPlot`). Terreno vazio não muda nada. Antes: só no próprio (24/11/2026; de 13 a 24/11 o time sumia). Os expostos nos pedestais continuam no tamanho deles. Ver [Tamanho](brainrots.md).
- 13/11/2026 (pedido do usuário): pedestal nível 1 gera 4 💎/min (era 2), +1 por nível: nível 7 = 10 (`ShowcaseConfig.SlotBaseDiamonds`).
- 14/11/2026 (pedido do usuário): a área de coletar do Cofre vai 6 studs acima do tapete (`ShowcaseConfig.VaultCollectAbove`): o `ShowcaseService` cria a peça invisível `CollectReach` (tamanho do `CollectPad` + 6 de altura) no Start, sem mexer no mapa.
- 14/11/2026 (pedido do usuário: a skin de um amigo não coletava): mais 2 jeitos de coletar o Cofre, além do toque: (1) o servidor confere a cada 0,25 s se a raiz do personagem está em cima do `CollectPad` (folga `VaultReachMargin` 2 studs, até `VaultCollectAbove` + 5 acima), sem depender do `Touched`; (2) botão "Coletar · 💰 N" embaixo do menu de Melhorias (remote `CollectVault`, até `VaultCollectDistance` 30 studs do Cofre).
- 14/11/2026 (pedido do usuário: amigo com skin que voa ainda não coletava): a conferência por posição virou uma caixa retangular em cima do tapete (tamanho dele + `VaultReachMargin` dos lados, `VaultCollectAbove` = 20 studs de altura, era 6) e conta QUALQUER peça do personagem dentro dela, não só a raiz (`ShowcaseService` `standingOnPad`). A peça invisível `CollectReach` (Touched) subiu junto. O tapete do chão e o círculo de luz ficaram iguais.
- 14/11/2026 (pedido do usuário, no mesmo dia): sem o prompt "Coletar" no E; o "Melhorias" voltou para o E.
- 14/11/2026 (pedido do usuário): **moedas de quando estava fora**. Ao sair, o `OfflineService` guarda o Moedas/s de agora (com o multiplicador, atributo `GoldRate`) em `data.OfflineRate`; a hora fica em `data.LastOnlineAt` (salva na saída e a cada minuto, então servidor caído não paga o mesmo tempo duas vezes). Ao entrar: segundos fora × 15% × Moedas/s, até 20.000 × Moedas/s (`EconomyConfig.Offline`: `Share`, `MaxRateSeconds`; menos de 60 s fora não conta), direto no saldo. Popup "💤 ENQUANTO VOCÊ ESTAVA FORA" 4 s depois de entrar (`Client/OfflineEarningsController`, atributo `OfflineEarnings` no Player).
- 14/11/2026 (pedido do usuário, no mesmo dia): moedas de fora não entram mais sozinhas: ficam em `data.OfflinePending` { Coins, Seconds, Capped } e só o botão "Coletar" do popup paga (remote `ClaimOffline`, zera antes de pagar). Popup sem ✖ e fora do `WindowManager` (outra janela não fecha). Saiu sem coletar = fica salvo, o popup volta na próxima entrada e o ganho novo soma.
- 14/11/2026 (pedido do usuário): **diamantes de quando estava fora**, na MESMA taxa de online (`EconomyConfig.OfflineDiamondShare` 1). Na saída (e a cada minuto) o `OfflineService` guarda o 💎/s de cada exposto que ainda tem diamantes (`ShowcaseService:DiamondRates` → `data.OfflineDiamondRates`). Ao entrar, cada um que continua exposto dá segundos × taxa, no máximo o que ele ainda tem (tira na hora): o teto = a soma dos 💎 que sobram nos expostos. Vai para `OfflinePending.Diamonds`, pago no "Coletar" junto com as moedas; o popup mostra 💰 e 💎.
- **Janela do pedestal sem piscar** (14/11/2026): `ShowcaseSlotController` compara o que aparece sem os 💎 (`BrainrotLook`, chave `menu.Key`); só 💎 mudaram = troca os textos de 💎 dos cartões e da linha "Aqui agora"; mudou algo de verdade = redesenha reaproveitando os modelos 3D (`ViewCache`, prefixo `grid:`) e a rolagem.

#### Cor da moeda em cima do Cofre (25/12/2026)
- Pedido do usuário: amarelo mais vivo, um tiquinho laranja, centro um pouco mais vivo que a borda. `ShowcaseConfig.VaultCoin` `Color`/`CenterColor`. Ela estava esbranquiçada pelo reflexo: agora é fosca (`LisoFosco`).
- Centro = duas cópias finas da mesma malha encaixadas (`Client/UI/VaultCoin` `makeFaces`). As moedas que voam na coleta continuam com a cor de antes.

#### Moedas voando ao coletar (18/11/2026)
- Pedido do usuário, com vídeo de referência (notas de dinheiro → moedas).
- `Client/UI/VaultCoinFx`: 18 moedas (8 no gráfico Baixo) pulam do Cofre anguladas e girando, depois perseguem o centro do dono acelerando; ao encostar: clarão, anel, faíscas, o personagem pisca dourado e toca `SoundConfig.VaultCoinHit` (8%).
- Malha = `Low-Poly Gold Coin` do usuário (SpecialMesh, id 1564803099). Números em `ShowcaseConfig.VaultCoins`. Auto coletar não mostra.
- Ligado no `VaultController` (quando `Collects` sobe).
- 18/11/2026: som das moedas 5%. `VaultCoinFx.burst(personagem, escala?)` = só a explosão amarela (sem som), `BurstScale` 1,5: ao pegar o Frigo Dourado (EventFx `FrigoCaught`) e as moedas do Balão. Bolas de fogo do Vulcão: `ImpactVolume` 0,288 (-40%).
- 18/11/2026: quantas moedas = pilhas à vista na coleta: cheio (5) = 15, cada pilha a menos -3 (mínimo 1; `MaxCount`/`PerStage`). Som: cada moeda da coleta 5% mais aguda que a anterior (`PitchStep`; `SoundPool` aceita `Pitch` fixo e `PitchUp` sorteado).
- 18/11/2026: som 7%, `PitchStep` 4%; borda amarela (Highlight) também no Frigo e no Balão, 60% mais longa (`GlowLonger` 1,6).

#### Painel dos pedestais na mochila (28/11/2026, pedido do usuário)
> **Removido em 25/12/2026** (pedido do usuário), junto com a opção das Configurações. Cópia do código em `backups/painel-lateral-mochila-removido/` (fora do Git). O que vem abaixo é como era.

> Agora: evoluir, trocar e tirar = clicar no pedestal, no terreno; liberar = cadeado do próximo pedestal ou o botão da aba Pedestal do Menu da Casa (o remote `UnlockSlot` voltou para ela em 25/12/2026), que também evolui, troca e tira; expor melhores = botões do HUD dentro do terreno.

**Compacto desde 09/12/2026** (rework pedido pelo usuário, com desenho dele; vale por cima do que as linhas de baixo dizem dos cartões de 4 linhas, do "expandir ⌄", do Evoluir grande e dos três "Expor melhores" embaixo):
- Topo: "Pedestais", os três expor melhores **pequenininhos** do lado do título (💎 / 💰 / ⚖️, 26x26, mesmo balão de antes), 🏠 expostos/liberados e "Gerando X 💎/min · 💰 Y/s". O título não passa pela tradução automática (no inglês virava "Pedestal") e os botões seguem a largura de verdade dele (`placeTop` pelo `TextBounds`: antes da fonte baixar, a conta dava menos e o 💎 cobria o "s").
- Uma **linha de 40** por pedestal: seta na cor do tier (para baixo fechada, para cima aberta), "Pedestal Nv. N" na cor do tier, botão verde **⬆** (seta desenhada, branca com contorno) e o quadrinho de 30 com a cabeça 3D ("+" vazio, branco com contorno num fundo mais claro, `Client/UI/PickBox`). Borda escura fechada, na cor do tier aberta, azul escolhendo.
- **⬆**: mouse em cima = balão "Evoluir · 💰 preço" e "18 💎/min >> 19 💎/min" (o de agora com casa e rebirths, o próximo em verde); clicar evolui. Vermelho sem moedas; some no nível máximo. No dedo, o 1º toque mostra o balão e o 2º (em até 5 s) evolui. Evoluir pelo ⬆ segura a ordem da lista até fechar a mochila ou fechar uma linha aberta (`orderHeld`): a linha embaixo do mouse não troca de lugar no clique.
- Clicar na linha abre/fecha e abrir escolhe o brainrot na mochila (igual a antes). Aberta (120): a cabeça vai para o quadrinho de 72 (o mesmo 3D muda de quadrinho), nome na cor da raridade, 💰/s, 💎/min, 💎 restantes, "Nv · ★ · tamanho%" e o **Tirar** pequeno. Vazia: "Escolha um brainrot na mochila".
- **Quadrinho clicável** (09/12/2026, pedido do usuário): clicar na cabeça ou no "+" (pequeno ou o grande da linha aberta) abre a **grade flutuante** `Client/UI/PedestalPicker` do lado esquerdo do painel, na altura da linha (sem cobrir o ✖ da mochila): 3 colunas, 3x3 à vista e rola, cada cartão com a cabeça 3D, 💰/s e 💎 que restam (nome no balão), os com **mais 💎 primeiro** (empate: mais 💰/s). Fora: quem já está em algum pedestal e quem está na mina. Clicar num cartão expõe ali (`ShowcaseBrainrot`); fecha pelo ✖, clicando fora ou no mesmo quadrinho. Mouse no quadrinho = cresce um pouco e borda azul (`PickBox.clickable`).
- Trancado: 🔒 "Novo pedestal" + **Liberar 💰 preço**.
- Embaixo: a **mini academia** (10/12/2026, pedido do usuário; `Client/UI/GymPanel`, 210 de altura, ver Academia), no lugar do menu da coleta de tralhas (Entrega à domicílio, removida). O painel dos pedestais fica com a altura da mochila menos 222 (`onVisible` → `fitHeight`). A grade flutuante `PedestalPicker` serve aos dois (`openWith`).
- Mochila aberta esconde os botões de expor do HUD do terreno (saíam por baixo dela; o painel já tem os mesmos).
- `fitText` virou `Client/UI/FitText` (a mini academia usa também).

Antes (28/11 a 08/12/2026):
Do lado direito da mochila, em TODAS as abas (e na janela de Artefatos), dá para fazer tudo dos pedestais sem ir até eles (`Client/UI/PedestalPanel`):
- Topo: "Pedestais", expostos/liberados (🏠 9/11) e o que geram agora (💎/min e 💰/s).
- Lista: um cartão por pedestal liberado, os **melhores primeiro** (nível maior; empate = número menor). Com um cartão aberto a ordem fica congelada (04/12/2026, pedido do usuário): evoluir ou abrir outro direto não mexe na lista; reordena só ao fechar todos ou fechar a mochila (`frozenOrder`). Tier = raridade do pedestal (`ShowcaseConfig.slotRarity`) na borda, no quadrinho da cabeça 3D do brainrot e no texto; 💰/s, 💎 restantes e 💎/min do pedestal (com casa e rebirths). Vazio = "+" (desenhado com duas barras no meio).
- **Clicar em qualquer lugar do cartão** (menos nos botões dele) abre ou fecha. Abrir também escolhe o brainrot dele: a mochila vai para os Brainrots no modo de escolher e fica aberta (`Extra.pickStays` no `InventoryController`), e a borda fica azul; fechar cancela. Abrir rola a lista o mínimo para o cartão aberto aparecer inteiro (04/12/2026, pedido do usuário; `revealCard`; maior que a lista = topo dele no topo). Sem botão "Trocar". O botão do cartão fica por BAIXO de tudo (ZIndex 0): texto e 3D deixam o clique passar, Tirar/Evoluir pegam o deles.
- Fechado, 4 linhas: nome / 💰/s e 💎/min / 💎 restantes / tier e **"expandir ⌄"** no canto de baixo à direita (aberto: "fechar ⌃" no mesmo lugar, na linha da raridade, não desce; seta na cor do texto). O "expandir" (aberto vira "fechar ⌃") fica apagado e só acende (cor da letra, branco no escuro) com o mouse no cartão fora dos botões de dentro (28/11/2026, pedido do usuário). Aberto: nível com um pontinho por tier, nível/estrelas/tamanho do brainrot, barra dos 💎, **Tirar do pedestal** (vermelho) e o **Evoluir** (vermelho sem moedas). Sem a linha "Gera/Com um brainrot X 💎/min" (o 💎/min já está em cima) e em cima do Evoluir só o tier atual, que vira "Épico >> Lendário · +1 💎/min" com o mouse no botão (28/11/2026, pedido do usuário; sem balão). Trancado: "Novo pedestal" e **Liberar · 💰 preço**.
- No fim, o próximo pedestal trancado com o preço e **Liberar** (remote `UnlockSlot` → `ShowcaseService:UnlockNext`, as mesmas regras do cadeado).
- Embaixo, os três "Expor melhores", um embaixo do outro e finos (28/11/2026, pedido do usuário): "Por diamantes", "Por moedas", "Balanceado". Os botões do HUD do terreno saíram no mesmo dia e **voltaram em 04/12/2026** (pedido do usuário, pelo print dele): `Client/Controllers/PlotShowcaseButtonsController`, só dentro do SEU terreno (até `ShowcaseConfig.PlotButtonsAbove` acima do chão), embaixo do ícone PvP: título lilás "Expor melhores" + os mesmos três botões do painel (PixelUI, azul/laranja/verde-água); com o teleporte "Ovos" à vista, vão para a direita dele. Somem em luta e no tutorial.
- Texto nunca vira "...": `fitText` diminui a letra até caber.
- **Recolher**: abinha "<" vermelha na direita do painel; recolhido, a mochila volta para o meio da tela com a abinha "🏠 >" na direita dela, e só abre de novo por ela. Salvo como a opção "PedestalPanel" das Configurações (🏠 Pedestais na mochila: Fechado/Aberto). Conta nova começa com ele **fechado** até o jogador abrir pela primeira vez (21/12/2026, pedido do usuário: muita informação para player novo); depois vale a última escolha salva.
- Aberto, o grupo (botões Escuro/Tabela à esquerda, mochila, painel de 300 a 16 da mochila) fica no meio do espaço livre à esquerda da coluna de ícones da direita, que fica 100% livre (`Theme.Pixel.InventoryArea`, `Responsive.attachInFreeArea`/`setFreeAreaOpen`). A mochila fica do MESMO tamanho com o painel aberto ou fechado (pedido do usuário): o grupo cabe em 1280x720 e 1366x768 e encolhe menos de 1% em 1920x1080; só tela mais quadrada (tablet 4:3) encolhe. A abinha "<" fica fora da conta (meia altura, abaixo dos ícones da direita).
- Só depois do tutorial (`TutorialHud` "All"). Cartões feitos uma vez por pedestal; o 3D só é refeito quando muda o brainrot.
- **💰/s com o multiplicador de moedas** (02/12/2026, pedido do usuário): o painel (cartões e "Gerando") e a plaquinha em cima do brainrot no pedestal mostram Gold.perSecond × o multiplicador de moedas (atributo `CoinMultiplier`), o que o pedestal paga de verdade e igual à coluna Moedas/s do Tab. A plaquinha refaz o texto quando o multiplicador muda (`ShowcaseService` `plateMultiplier`, na volta do `diamondTick`).
- **Selo na plaquinha do pedestal** (02/12/2026, pedido do usuário): estrela e ícone da mutação (Dourado/Arco-íris) numa linha no topo, como em cima do time que segue. O servidor reserva a linha "Badge" (19 pixels da arte × 0,045 stud) com a etiqueta `PedestalBadge` e os atributos `Stars`/`Mutation`; `Client/Controllers/PedestalBadgeController` desenha (`StarIcons` + `PixelIcon`, pixel do `HeadStar.StudsPerPixel` × `ShowcaseConfig.BadgeScale`, 2 desde 24/12/2026: os textos tinham dobrado e o selo ficou minúsculo). Estrela mudou = a plaquinha é montada de novo.
- Rosto nos cartões do painel (05/12/2026, pedido do usuário: Lirilì e Tralalero sem rosto): o `Viewport` com `HeadBone` recebia "head" em vez da espécie e sempre caía nos 78% da altura; agora a espécie, foco no osso "head" de cada modelo (mínimo 26% da altura, `HEAD_MIN_VIEW`).

- 16/12/2026 (pedido do usuário): o "Melhorar" do menu do Cofre não compra mais: sem preço, abre a árvore de skills na skill infinita **Cofre** (ver Árvore de skills), onde a melhoria é comprada de qualquer lugar.

#### Um modelo por nível de pedestal (23/12/2026, pedido do usuário)
- Evoluir troca o modelo inteiro; os tapetes não empilham mais e o brainrot pisa no topo do modelo (`Top` de cada nível). `Config/PedestalConfig` (medidas e ids) e `Shared/House/PedestalModel` (monta: `Solid` invisível para colisão e clique, `Body`, `Light`); o `ShowcaseService` (`applyPedestal`) troca e gira o enfeite para o caminho.
- **Os que ainda não dá para liberar ficam com 70% de opacidade** (25/12/2026, pedido do usuário; `PedestalConfig.WaitingTransparency`, `PedestalModel.setWaiting`): sem cadeado, colisão nem clique, para todos. Liberou um, o seguinte fica inteiro e ganha o cadeado. Terreno sem dono: os 10 inteiros, sem cadeado.
- **Cadeado do próximo** (25/12/2026, pedido do usuário): desenho do usuário (`ShowcaseConfig.LockImage`, o mesmo da Torre) parado em cima do pedestal, com "Liberar pedestal" e o preço acima dele; sem emoji (`addLockSign`, `LOCK_SIZE` 2,8 studs).
- Trancado = painel de cima apagado (`LockedTint`). O círculo de luz do chão (`AreaRing`) sai: o painel é que mostra a cor.
- Nível 7: dois `Beam` ("WingGlass") atrás das asas vazadas, deslizando da gema para as pontas (`WingSpeed` 0,875 volta por segundo, `WingTile`). O `MapDistanceController` esconde eles junto com o corpo (atributo `HideWithPart`).
- Topo do 7 (pedido do usuário): só a borda arco-íris corre em volta do painel, quatro `Beam` "EdgeLight" (`EdgeSpeed` 0,5 volta por segundo, `EdgeTile`). O painel é furta-cor de cristal: peça "TopPrism" com `Texture` (a cor, andando na DIAGONAL na tela de cada um, `Client/Controllers/PedestalPrismController`, `PrismSpeed` 0,21, `PrismTile` 7,14) e `Beam` "TopFrame" por cima, parado (facetas, linha branca, estrelinhas). Até 23/12/2026 a cor era um `Beam`: só andava de lado e aparecia o corte da imagem (reclamação do usuário). Sem `PrismTexture`/`FrameTexture` fica o rosa parado.
- Este é o conjunto **base**. Depois vêm os cosméticos de pedestal, cada um com os seus 7 modelos (ainda nenhum feito).
- O nível 1 fica salvo no mapa, nos 80 lugares (pedido do usuário: aparecer no Studio sem Play): `lune run tools/plots/new_pedestals`. Os níveis 2 a 7 trocam no Play.
- Ligado em 23/12/2026 (falta o teste do usuário no Play). Se faltar algum id ou `Texture` em `PedestalConfig.Meshes`, o jogo volta sozinho para os tapetes empilhados. Modelos: Modelos do Blockbench.

- **Texto em cima do brainrot exposto** (23/12/2026, pedido do usuário): dobro do tamanho (10 x 6,2 studs, `NAMEPLATE_*` no `ShowcaseService`) e sempre acima do topo de verdade do modelo (`topOf`), com folga de 1,2 stud + 6% da altura. O selo (estrela e mutação) continua no pixel de todo ícone do mundo.
- 25/12/2026 (pedido do usuário): o preço em cima do cadeado do próximo pedestal usa a moeda do jogo COM borda, não o saco 💰. O `ShowcaseService` escreve só o número e põe o atributo `MoneyBeside` no texto; o `HudStyleController` desenha a imagem à esquerda (`MoneyIcon.beside`, "Bordered").

### Academia

Criada em 07/11/2026, a pedido do usuário, com os modelos dele do Blockbench (esteira, saco de pancada e colchonete de academia). Começou só com a esteira e virou a academia no mesmo dia.

#### Como funciona no jogo
- **Tela nova em 24/12/2026**: a 3ª aba do Menu da Casa (vale por cima do que as linhas de baixo dizem da janela). As máquinas no mundo continuam iguais.
- À direita da casa de cada terreno, lado a lado (22/12/2026; antes na frente dela), ficam três máquinas. Cada uma treina um stat:

| Máquina | Lugar (de quem entra) | O brainrot | Treina |
|---|---|---|---|
| 🏃 Esteira | esquerda | corre parado olhando para a casa; a lona anda | ⚡ Velocidade |
| 🥊 Saco de pancada | meio, flutuando | bate a cada 2 s (o golpe da espécie); o saco balança | ⚔️ Ataque |
| 🛏️ Colchonete | direita | pula a cada 2 s, olhando para a entrada | ❤️ Vida |

- **Tela** (refeita em 07/11/2026 pela referência do usuário): cabeçalho com ícone e nome, pílula dourada do nível e pílula do ganho por minuto; frase "Coloque seus Brainrots aqui para aumentar a <stat> deles a cada minuto!"; caixa **Treinando** (modelo 3D, "🔥 NO COLCHONETE:", nome, barra do talento, botão laranja "❌ TIRAR") e caixa **Melhorias** ("UPGRADE DE NÍVEL", próximo nível e "✨ MELHORAR · 💎"); grade **SEUS BRAINROTS (N/limite)** com cartões na cor da raridade e a barra do talento daquele stat.
- O dono clica na máquina (ou no brainrot nela) e abre o menu dela: quem está treinando (com "Tirar"), "⬆ Melhorar" e a lista dos brainrots, **os mais raros primeiro** (depois os que mais podem crescer naquele stat). Ícone no cartão: ⚔️ no time, 🏠 na vitrine, ou o ícone da outra máquina em que ele está.
- Quem treina ganha **talento ATUAL** do stat a cada minuto, até o teto dele (o teto nunca muda; ver [Talentos e stats](brainrots.md)). No teto, continua treinando e a placa avisa "talento no máximo!".
- **Nível = nível da CASA** (10/11/2026, pedido do usuário; antes cada máquina tinha o seu, pago na caixa Melhorias). Prompt "Melhorar casa" perto do fundo do terreno (peça invisível `HousePoint`, só o dono) abre a janela `Client/HouseController`; remote `HouseUpgrade`; dado `HouseLevel` (1 a 10 desde 14/11/2026); "Nv N" em cima da casa (`HouseLabel`, para todos). Em cima dele, "💰 N/s" (com o multiplicador) e "💎 N/s" (só pedestais com brainrot que ainda tem diamantes; skills e nível da casa contam), pelos atributos `GoldRate`/`DiamondRate` do jogador que o `ShowcaseService` atualiza a cada segundo (14/11/2026, pedido do usuário; `HouseConfig.RateStuds`). Cada nível sobe as 3 máquinas juntas. Config `Shared/Config/HouseConfig` (preço) + `GymConfig.Levels` (ganho). A migração 9 devolveu os diamantes gastos nas máquinas. A caixa Melhorias do menu da máquina agora só mostra o nível da casa e o próximo ganho.

| Casa | Custo (💎) | Talento por minuto | 💎/min a mais nos pedestais |
|---|---|---|---|
| 1 | grátis | +2 | +0 |
| 2 | 750 | +3 | +2 |
| 3 | 3.000 | +4 | +4 |
| 4 | 8.000 | +5 | +6 |
| 5 | 15.000 | +6 | +8 |
| 6 | 30.000 | +7 | +10 |
| 7 | 50.000 | +8 | +12 |
| 8 | 75.000 | +9 | +14 |
| 9 | 110.000 | +10 | +16 |
| 10 | 150.000 | +11 | +18 |

Preços de 14/11/2026 (pedido do usuário: até o nível 10, último 150K; `HouseConfig.Costs`, total 441.750 💎). Em 13/11/2026: 750, 3K, 8K, 15K, 40K (até o 6). Antes: 750 × 5 a cada nível, até o 5 (750, 3.750, 18.750, 93.750).

- Quem treina **sai do time, da vitrine e da outra máquina**. Ir para o time ou para a vitrine tira ele da máquina. "Expor melhores" e "Melhor time" não pegam quem está treinando.
- O minuto só conta com o dono no jogo e fica só na memória (sair no meio do minuto perde esse pedaço).
- A cada ganho, "+N talento" sobe em cima do brainrot (`GainFxController`).

#### Mini academia na mochila (10/12/2026, pedido do usuário)
> **Removida em 25/12/2026** (pedido do usuário), junto com a opção das Configurações. Cópia do código em `backups/painel-lateral-mochila-removido/` (fora do Git). O que vem abaixo é como era.

> Agora: só pela página Academia do Menu da Casa.

- Embaixo do painel dos pedestais, à direita da mochila, no lugar do menu da coleta de tralhas (Entrega à domicílio, removida): `Client/UI/GymPanel`, ligado e desligado junto com o painel dos pedestais (Cofre e vitrine).
- Topo: "Academia" e, à direita, "🏠 Nv. N · +G/min" (nível da casa e quanto de talento cada aparelho dá por minuto; balão: evoluir a casa treina mais rápido).
- Uma linha por aparelho (🏃 Esteira, 🥊 Saco de pancada, 🛏️ Colchonete): vazio = nome do aparelho e "⚡ Treina Velocidade" na cor do stat, quadrinho com "+"; com alguém = nome na cor da raridade, barra do talento do stat do aparelho ("⚡ 45/80", verde e "Máximo" no teto), botão **Tirar** e a cabeça 3D no quadrinho (mouse nele = os três talentos).
- Clicar em qualquer lugar da linha (ou no quadrinho) abre a mesma **grade flutuante** dos pedestais (`PedestalPicker.openWith`): título com o aparelho, só os que ainda podem crescer naquele stat (25/12/2026, pedido do usuário; vale também na grade do Menu da Casa), os mais raros primeiro, depois os que mais crescem; cada cartão com o talento do stat e onde ele está (No time, No pedestal, outro aparelho ou Livre). Fora: quem já está nesse aparelho e quem está na mina. Escolher = `GymSet` (sai do time, do pedestal e do outro aparelho). Clicar de novo na linha fecha; quadrinho com borda azul enquanto a grade é dele.
- A janela grande da academia (clicar nas máquinas ou no prompt da casa) continua igual.
- **Sua casa clicável** (16/12/2026, pedido do usuário: "passável a mão" = passar o MOUSE): `Client/Controllers/HouseClickController` põe um ClickDetector no Model `House` do SEU terreno: mouse = brilho branco, clique = esta janela (`GymPicker` `Open`). A casa é **sólida para todos**: a 1ª versão entendeu errado e deixava o dono atravessar (corrigido no mesmo dia).

#### Modelos novos do Blender (26/12/2026, pedido do usuário)
> Aprovados e postos nos 8 terrenos em 26/12/2026. Esperando o teste do usuário no Play.

- Três imagens dele: esteira vermelha e cinza com tela azul, saco vermelho e marinho com argola, colchonete turquesa com flor de lótus. "Nem tão absurdamente quadrado, nem tão redondo", com a pintura e a sombra da casa.
- **2ª versão (mesmo dia):** a 1ª ficou "redonda demais" (braços da esteira e saco) e com a textura "poluída, meio sujeira". Agora blocos quadrados com a quina fina da casa, tons quase iguais, sem manchas, e uma corrente de 4 elos em cima da argola. O colchonete ele achou perfeito: não mexer.
- `assets/models/Gym/make_gym.py` (cena "Gym") → `Academia.fbx`, `gym.json` (medidas) e `textures/`. Tamanhos em studs: esteira 5,6 x 8,4 x 8,1; saco 3,3 x 3,3 x 11,2 com a corrente (o letreiro "ACADEMIA" começa uns 12,8 acima do piso); colchonete 5,6 x 8,4 x 0,56.
- **3ª versão da esteira:** as linhas horizontais claras (barra da frente, topo do painel, quinas) chamavam atenção demais; agora ficam quase da cor do corpo.
- **Troca nos terrenos:** `lune run tools/plots/new_gym` (ids do Import 3D em `IMPORTED`; `teste` não grava). `Base` fica no lugar; mudam `Machine` (`Body`, `Belt`, `Screen`), `Hitbox` e `RunSpot`. O botão "Academia" do plugin ainda põe as antigas: não usar.
- **Lona:** uma peça simples com o `Texture` "Tile" (208 x 208, emenda no comprimento), que o `GymController` desliza a `GymConfig.BeltSpeed` com alguém treinando. Não precisa mais de folha de quadros.
- **Quem treina:** na esteira até 3,6 de largura (o vão dos braços) e 5,5 de comprimento; no colchonete até 5 x 8; no saco, 0,4 stud mais longe (`BagExtraReach`), porque ele é mais gordo. O saco balança pelo topo da corrente, 10,5 graus (era 14, com a corrente ia longe demais).
- Falta depois do OK: Import 3D, trocar nos 8 terrenos, a lona andando, o saco balançando e as distâncias de quem treina.

#### Coreografia
- **Esteira:** animação `run` pela `BaseAnimation` (o modelo não anda). A lona e o painel trocam para os quadros andando só com alguém correndo.
- **Saco:** o brainrot fica de frente para o saco, do lado da entrada, na distância do golpe dele (`Reach` do `BlockAnimConfig`, ou 3,6). A cada 2 s toca o 1º golpe da espécie; na hora da pancada (`Hit`), o saco balança para longe dele, pendurado pelo ponto de cima, e o balanço vai morrendo. O saco sempre sobe e desce devagar (flutuando, 0,5 stud acima do chão).
- **Colchonete:** pulo de 2,6 studs em 0,6 s a cada 2 s. No ar ele anda rápido, então o `BlockAnimController` troca sozinho para walk/run, e no chão volta ao idle (ideia do usuário).
- Tudo isso é feito em cada cliente (`Client/GymController`), em todos os terrenos; o servidor só deixa o brainrot parado no lugar.

#### Peças e código
- Modelos: `Config/BlockModels/Esteira`, `SacoPancada`, `Colchonete` (escala 0.25). Originais do usuário em `../models/<Modelo>/`; a esteira também em `assets/models/Esteira/original/`.
- Textura animada da esteira: a parada (`treadmill.png`) e os 4 quadros da caminhada (`treadmillWalk.png`) foram juntados numa folha só por `tools/prepare_treadmill.py`, e o `tools/animated_texture.py --idle --fps 20` montou o `sprite.png` com só as 3 faces que mudam. O 1º quadro do sprite é o parado.
  - Por que assim: parada e andando são pedaços da **mesma imagem**, que já está na tela desde o começo. Ligar e desligar só troca o deslocamento do `Texture`, sem trocar nem carregar imagem, então a lona nunca pisca nem fica em branco.
- Ids das texturas em `assets/models/textures.json` (Esteira, Esteira:sprite, SacoPancada, Colchonete).
- No mapa: `Map/Plots/PlotN/Treadmill`, `PunchingBag` e `Mattress` (atributo `GymMachine`), cada um com `Base` (guarda onde fica), `Machine` (o modelo), `Hitbox` (colide e recebe o clique) e `RunSpot` (onde o brainrot fica, virado para onde ele olha). Montadas por `Plots.buildGym`; o botão **"Academia"** do plugin refaz as 24 no mesmo lugar (dá para arrastar uma no Studio e apertar de novo). Lugar padrão em `GymConfig` (`Spot`, no espaço do piso).
- `Config/GymConfig`: as máquinas, os níveis, o minuto, o pulo, o balanço e o tamanho máximo do brainrot na esteira/colchonete (os grandes encolhem).
- `GymService` (servidor): dados `GymBrainrots` (máquina → id) e o `HouseLevel` (do `HouseService`), remote `GymSet`(máquina, id ou ""). Desenha o brainrot (`<Máquina>/Runner`, atributos `BrainrotId` e `Species`) com plaquinha "ícone atual/teto · +N em Xs" e liga o `SpriteRunning` da esteira.
- `Client/GymController`: destaque, clique, menu e animações. Atalho: `PlayerGui.GymPicker:SetAttribute("Open", "PunchingBag")`.
- `Client/SpriteTextureController`: com `Sprite.Idle`, mostra o quadro 1 parado e toca os outros só com `SpriteRunning = true` no Model de cima.

#### Janela nova (11/11/2026, referência do usuário)
- Mouse em qualquer máquina destaca as 3 juntas. Clicar numa máquina ou no prompt da casa abre a mesma janela, **sempre com as 3 máquinas** (só o clique no quadrado de uma, dentro da janela, deixa só ela) (a janela própria da casa, `HouseController`, foi apagada).
- Em cima: "🏠 Evolua sua casa para melhorar seus equipamentos" (pílula dourada na borda), "Nível N", o botão verde "evoluir" e o preço em 💎 embaixo (vermelho se faltar). Com o mouse no botão: "Nível 1 >> Nível 2" e, no título de cada máquina, "+2 ⚡/min >> +3 ⚡/min" com o novo em verde.
- "Melhore o talento dos seus brainrots!" e uma linha por máquina: ícone, "Treinando" + quadrado (o brainrot, com ✖ para tirar, ou "VAZIO") e, à direita, o nome com o ganho e uma caixa dourada com o nome e a barra do talento (ou "coloque um brainrot para aumentar seu/sua ...").
- Clicar no quadrado ou na caixa escolhe a máquina (borda azul): as outras duas linhas somem e o espaço vira a grade "SEUS BRAINROTS (n/150)", 5 por linha, rolando para baixo (cartão: modelo, nome, o stat da máquina em barra e os outros dois em texto). Clicou num brainrot: vai para a máquina e a janela volta às 3 linhas (clicar de novo na máquina escolhida também volta).
- "Treinando" fica acima do quadrado, sem encostar na borda dele. Convite: "seu ataque", "sua velocidade", "sua vida".
- A casa pode ser melhorada de até 80 studs (`HouseConfig.MaxDistance`), a mesma distância do clique nas máquinas.

#### Nome do terreno (12/11/2026, pedido do usuário)
Lápis ✏️ no canto de cima à esquerda da janela da casa/academia (`GymController.buildNameEditor`): caixa com até 24 letras (`HouseConfig.PlotNameMaxLength`), Salvar (ou Enter) e Cancelar. Remote `SetPlotName` → `HouseService`: guarda o texto em `data.PlotName` e mostra a versão filtrada pela Roblox (`TextService:FilterStringAsync`, obrigatório para texto de jogador; filtrada de novo a cada entrada). `PlotService:SetDisplayName` põe o atributo `PlotName` no terreno e troca a placa da entrada. Em cima do terreno aparece o nome no lugar de "Terreno de <nick>" (`PlotOwnerController`). Vazio = volta ao padrão.

#### Casa dá diamantes nos pedestais (13/11/2026, pedido do usuário)
- Cada nível da casa acima do 1 soma +1 💎/min (21/11/2026; era +2) em TODOS os pedestais (`HouseConfig.PedestalDiamondsPerLevel`, `pedestalBonus`; era +1 até 14/11/2026; nível 10 = +18), no `ShowcaseService` (`diamondTick`, antes do bônus da árvore de skills). A janela do pedestal mostra o total.
- Janela da casa (print do usuário): o preço foi para dentro do botão ("evoluir 3.7K 💎", vermelho sem diamantes) e embaixo dele "todos os pedestais +1💎/min"; com o mouse no evoluir, ">> +2💎/min" em verde.
- Grade "SEUS BRAINROTS" (13/11/2026, pedido do usuário): botões "poder" e "raridade" no canto direito do título (raridade é o padrão; o escolhido fica amarelo). Poder = `BrainrotStats.power`, maior primeiro; empate e raridade = como antes (raridade maior, depois quem tem mais espaço de talento no stat da máquina).
- 14/11/2026 (print do usuário): título "SEUS BRAINROTS (N/limite)" à esquerda, sem passar por baixo dos botões. A janela só redesenha o que mudou (`drawn.Rows`/`drawn.Grid`, chaves em JSON com o que cada brainrot mostra): os diamantes mudam toda hora com os pedestais e antes refaziam tudo, os modelos piscavam e a grade voltava para o topo. A rolagem só volta ao topo ao trocar de máquina ou de ordem.
- 14/11/2026: chaves do redesenho pelo `Client/UI/BrainrotLook` (campos em ordem, sem os 💎) e modelos dos cartões e das linhas reaproveitados pelo `Client/UI/ViewCache`: o talento de quem treina sobe a cada minuto e refazia os modelos (piscava). Testado no Play pelo MCP: a lista não se refaz com os 💎.
- Aviso (14/11/2026, pedido do usuário): quando o treino chega no teto do talento, o dono recebe um Toast "atingiu o talento máximo de <stat> na academia!" (`GymService`, Notify).
- 22/12/2026 (pedido do usuário): escolher um brainrot com muitos na mochila congelava o jogo, porque a grade montava todos os cartões no mesmo quadro. Agora só existem os que estão à vista e uma linha em volta (`Client/UI/LazyGrid`), na grade desta janela (e na flutuante da mochila, removida em 25/12/2026). E a janela redesenha no máximo uma vez por quadro. Falta o teste do usuário.

#### Letreiro com o halter (23/12/2026, pedido do usuário)
- Em cima do meio das três máquinas, em todos os terrenos: um halter 3D girando inclinado e, a cada 5,7 s, dando um pulo com uma volta a mais, com "ACADEMIA" embaixo. É o mesmo esquema da moeda do Cofre (Cofre e vitrine). Halter e texto 30% maiores e o conjunto uns 2 studs mais baixo desde 23/12/2026 (pedido do usuário; meio do texto a 13,6 do piso, era 16). Aparece com o seu personagem a até 121 studs (`Sign.Distance`; era 55, +120% a pedido do usuário no mesmo dia), com a câmera em qualquer zoom.
- Modelo: `tools/modelgen/halter.py` → `assets/models/Halter` e `Config/BlockModels/Halter`. Partiu do halter do usuário (dois halteres de 3 caixas): ficou um só, com pegada de aço riscada, **uma anilha vermelha de cada lado** (a 2ª, menor, saiu a pedido dele; a cor também é pedido dele, era ferro azulado) e a ponta de aço.
- Código: `Client/Controllers/GymSignController` (só no cliente); números em `GymConfig.Sign`. O pulo é o `VaultCoin.hop`, o mesmo da moeda.
- Textura subida em 23/12/2026 com o OK do usuário (id em `textures.json` "Halter"). Mudou a pintura = mostrar, subir `assets/models/Halter/atlas.png` de novo, trocar o id e rodar `python -I tools/modelgen/halter.py --luau`. Falta o teste no Play.

**Lugar das máquinas** (26/12/2026, pedido do usuário: estavam coladas no canto): espalhadas entre a casa e o muro, com uns 3 studs entre elas; X no piso em `PLACE` do `tools/plots/new_gym` (esteira -21,2, saco -29,2, colchonete -37,2).

**3ª versão da esteira e do saco** (26/12/2026, pedido do usuário: ao lado da casa a 2ª era "muito destoante", o metal "parecia pedra" e "tudo sem detalhe"; aprovada e nos 8 terrenos no mesmo dia, falta o teste no Play): cores da casa (vermelho da telha, ferro do lampião, vidro escuro, dourado da maçaneta) e um desenho por face (`DRAW` no `make_gym.py`). Metal = chapa lisa com brilho inclinado inteiro e parafuso, nunca lasquinha. Esteira ganhou tampa do motor, botões e tela com batimento; saco ganhou cinta com fivela e corrente de ferro (a etiqueta com luva de boxe saiu, pedido dele). Colchonete igual (os ids dele continuam). A versão de antes está em `backups/academia versao 2`. Para comparar com a casa, importar o `Cottage.fbx`: rodar o `build_shaded` regrava as texturas dela.

**4ª versão da esteira e do saco** (26/12/2026, pedido do usuário; nos 8 terrenos no mesmo dia, falta o teste no Play): pegador preto dos braços só pintado e rente, três gomos retos com linha de luz e vão escuro que dão a volta inteira (`grip_face`; em relevo ele odiou, e a costura inclinada era "terrível"), lona lisa sem NENHUMA linha atravessada (recusada duas vezes; só o grão no sentido da corrida), tampa, alças, argola e corrente do saco no metal da esteira, sem os pinos dourados, e saco sem cinta, fivela nem remendo dos lados. Medidas iguais às da 3ª, menos o fundo do saco (3,276, sem a fivela).

### Placa do terreno

O nome do terreno é escolhido na janela da casa (Academia).

Pedido do usuário em 22/12/2026. **Nos 8 terrenos** desde 22/12/2026 (modelo 140604692458581). Falta o teste do usuário no Play, com dois jogadores.

#### Como funciona
- Cada terreno tem uma **placa de madeira** fincada na grama, à direita da pilastra direita da entrada. Em cima fica o nome do terreno; embaixo, o joinha com o número de likes.
- Perto da placa de **outra pessoa** aparece o E "Apreciar terreno". Apertou = um like para o dono.
- O dono recebe na hora o aviso "👍 Fulano deu like no seu terreno!" no alto da tela, com som (pedido do usuário, 22/12/2026). Sai do `PlotLikeService`; tempo em `HouseConfig.Like.NoticeSeconds`.
- É **um like por pessoa em cada terreno, para sempre**: não dá para tirar, e quem já deu não vê mais o E ali, mesmo em outro dia ou outro servidor.
- No próprio terreno e em terreno livre o E não aparece. O rebirth não mexe nos likes.

#### Bastidor
- Dados: `PlotLikes` (total do dono) e `LikedPlots` (donos que o jogador já apreciou).
- `Client/Controllers/PlotLikeController` escreve o número e cria o prompt só na tela de quem ainda pode dar. O número sobe na hora do aperto; se o servidor recusar, volta.
- Números em `HouseConfig.Like` (o E aparece a 9 studs: quem passa pelo meio do portão não vê).
- Modelo `NameSign` do terreno: peças `OwnerSign` (nome) e `LikeSign` (número, etiqueta `PlotLikeSign`). Malha em Modelos do Blockbench; troca por `tools/plots/new_fence`.
- Conferir: `lune run tools/plots/like_check` e `lune run tools/plots/check`.

### Árvore de skills

Criada em 05/11/2026 e **refeita em 06/11/2026**, os dois a pedido do usuário.

#### Como funciona (desde 06/11/2026)
- O ícone **Skills** (espadas cruzadas, 09/11/2026) fica na esquerda da tela, embaixo do ícone Index. Ele abre a tela da árvore.
- O fundo é espaço sideral: preto, com estrelinhas que piscam e duas nebulosas bem fracas.
- Em cima, uma **aba por árvore**: 💰 Economia, 🏃 Jogador e ⚔️ Brainrots. A aba escolhida fica na cor da árvore.
- Cada árvore é uma **roda**: o símbolo no centro (com o número de níveis que você já comprou nela), um círculo de enfeite na cor da árvore e as skills em volta, cada uma ligada ao centro por uma linha.
- **Todas as skills ficam liberadas desde o começo**: não há mais pré-requisitos nem nós finais.
- Skills repetidas viraram **uma skill com níveis**. Embaixo dela aparece `3/10` (comprou 3 dos 10). Cada compra sobe um nível e o preço do próximo aparece no balão. Os valores dos níveis **somam**.
- Skill de **um nível só** tem um **cristalzinho** embaixo, que acende na cor da árvore quando compra.
- O **ícone fica apagado** (acinzentado) enquanto não comprou nenhum nível, e colorido depois. Os ícones são emoji, que não aceitam cor; o apagado é feito por um `CanvasGroup` (`GroupColor3` cinza). Preto e branco de verdade só com ícones em imagem.
- Os níveis são pagos com **💎 diamantes**, que a vitrine gera (ver Cofre e vitrine).
- Passar o mouse mostra o balão (nome, linha em branco, nível / o que faz agora / o próximo nível, linha em branco, preço) e deixa a skill **10% maior**; apertar o botão do mouse deixa **10% menor** e soltar volta. **Um clique** (soltar em cima da skill) compra um nível, e aí a skill **chacoalha**. A borda fica **verde** quando dá para comprar o próximo nível, **vermelha** quando faltam diamantes e na cor da árvore quando está no máximo (06/11/2026).

#### Skills
**Economia** (5):
- 💰 **Cofre maior**, 10 níveis: +40%, +60%, +80%, +100%, +120%, +150%, +200%, +230%, +250%, +350% (total +1580%). O limite = base da melhoria × (1 + soma das %).
- 🎒 Mochila maior, 6 níveis: +1, +1, +2, +2, +2, +3 tralhas (13/11/2026: +2 níveis, 5.000 e 15.000 💎).
- 🥫 Tralha valiosa, 5 níveis de +2 moedas por tralha comum.
- 💰 Moedas, 7 níveis: +50%, +50%, +100%, +100%, +150%, +150%, +200% (total +800%; 13/11/2026: +2 níveis de 15.000 e 40.000 💎).
- 💎 Caçador de raras, 2 níveis: +25 e +50 moedas por tralha rara.

**Jogador** (6):
- ❤️ Vida, 3 níveis: +20, +30, +50. O jogador tem 100 de Vida e o Patapim tira 40 por golpe.
- 🦘 Pulo alto (+25%), 👢 Botas velozes (+30% fora do Coliseu), 🥚 Teleporte: Ovos — um nível cada. (O teleporte da Torre ficou grátis em 09/11/2026, botão no centro de baixo.)
- 💪 Costas fortes, 4 níveis (06/11/2026): reduz a lentidão causada pelas tralhas em 15%, 15%, 20% e 20% (total 70%), custando 400, 1.000, 4.000 e 10.000 💎. A % vale sobre a lentidão total, já com o teto (`JunkService`).

**Brainrots** (7). Só combate:
- ⚔️ Garras afiadas (dano) 4 níveis: +10%, +10%, +15%, +10%; 🛡️ Couro grosso (Vida) 3 níveis: +8%, +12%, +10%; ⚡ Patas ligeiras (Velocidade) 4 níveis: +7%, +10%, +12%, +10%. O último nível de cada um é a antiga Lenda do Coliseu.
- 🐢 escudo de 10% da Vida, 🎯 +10% de crítico, 🦇 cura 6% do dano, 🧱 −8% de dano recebido — um nível cada.
- Na mochila, o stat do brainrot já mostra o total com as skills, e o balão diz "+X% de skills (Y)".
- Os efeitos de combate entram no motor como `ExtraEffects` do `UnitSpec` (`BattleService.TeamSpecs`), marcados `Silent`.

#### Código
- `Shared/Config/SkillConfig`: as árvores e as skills (`Id`, ícone, `Description` com `{v}`, `Unit` "Percent"/"Number", `Effect`, `Ranks` = um `{ custo, valor }` por nível). Para mudar números ou acrescentar skills, é só editar aqui; a roda se ajeita sozinha.
- `Shared/Skills/SkillRules`: `rank`, `nextCost`, `valueAt`, `describe`, `available` e `totals`.
- `Server/Services/SkillService`: remote `BuySkill(id)` (sobe um nível), o save `data.Skills` (id → nível) e os efeitos nos outros serviços (`CurrencyService`, `CharacterService`, `JunkService`, `ShowcaseService`, `BattleService.TeamSpecs`, `TeleportService`).
- **Migração 7** (`DataVersion` 7): os nós antigos (id → true) saíram e os diamantes gastos neles voltaram para o jogador.
- `Client/Controllers/SkillTreeController`: a tela. O painel não corta as bordas (`ClipsDescendants` desligado), senão o chacoalhar e o cristal girado não aparecem (ver Conceitos de Roblox). Atalho para testes: `PlayerGui.SkillTree:SetAttribute("Open", true)`.
- O bônus de stats dos Brainrots vale nas lutas do seu time (Torre e Arena). Ainda não vale no Poder mostrado nem na briga do Octógono.

#### Mudanças de 07/11/2026 (pedido do usuário)
- Nível com efeito diferente: o 3º campo do `Ranks` (`{ custo, valor, tipo }`) troca o tipo só daquele nível (não entra no "{v}"). `SkillRules.totals` soma nível a nível.
- Economia: **Mochila maior** 50/150/500/1000 (4 níveis). **Tralha valiosa** = +10 moedas por nível em TODAS as raridades (`JunkFlatCoins`). **Caçador de raras** = +20%, +30%, +50% no valor de todas as tralhas (`JunkValuePercent`; 3º nível 400 💎, preço meu). Valor = (base + moedas) × (1 + %) × multiplicador.
- Jogador: Pulo alto 400, Botas velozes 1000, Costas fortes pela metade (200/500/2000/5000), Teleporte Ovos 2000.
- Brainrots: **Garras afiadas** 6/6/8/10% (150/1500/5000/15000). **Couro grosso** 8/12/10% + nível 4 = 8% menos dano (150/1500/5000/10000); a skill "Armadura" saiu. **Patas ligeiras** 6/6/8/10% (mesmos preços) + nível 5 (25000 💎, preço meu) = arrancada de +20% de Velocidade até o fim do 1º turno (`BrainrotRush` → efeito `Initiative`, ícone `StatusConfig.SpdUp`). **Casca dura** 2% (500) + 8% (8000). Olho de águia 5000, Mordida vampira 4000. Nova **Treino puxado** (`BrainrotXp`): +15/15/20/50% de XP (250/1000/3000/10000; 13/11/2026, eram 100 e 800 nos 2 primeiros), vale na Aura da Torre.
- 12/11/2026 (pedido do usuário): "Tralha valiosa" dá +60 moedas por nível em cada tralha (era +10), nos 5 níveis (+300 no máximo).
- 12/11/2026 (pedido do usuário): **Botas velozes** = 3 níveis de +5% de velocidade (1K, 7K, 25K 💎), valendo também dentro do Coliseu (efeito novo `SpeedBonus`, `CharacterService:SetSpeedBonus`; o `OutsideSpeedBonus` saiu). **"Teleporte: Ovos" saiu**; no lugar, **Ovo leve** 🥚 (`EggSlowReduction`): 3 níveis (500, 2K, 6K 💎) que tiram 6% DA lentidão do ovo cada (com 75% de lentidão e os 3 níveis: 75% × 0,82 = 61,5%; `EggFieldConfig.carrySlow`). O botão de teleporte dos ovos nunca mais aparece (ninguém compra a skill).
- 18/11/2026 (pedido do usuário): **Inventário maior** 📦 na árvore Jogador (efeito `InventoryBonus`): 10 níveis de +10 lugares de brainrot (1K, 7K, 20K, 40K, 80K, 120K, 170K, 240K, 350K, 500K 💎; do 6 ao 10 desde 07/12/2026, pedido do usuário). O espaço = `data.InventoryCapacity` + a skill, sempre por `SkillRules.inventoryCapacity` (BrainrotService:HasSpace, mochila, academia).
#### Mais níveis (12/11/2026, pedido do usuário)
- **Cofre maior**: 20 níveis (eram 10). Novos: +380%, +410%, +440%, +470%, +500%, +530%, +560%, +590%, +620%, +700% por 450, 600, 750, 1.000, 1.300, 1.700, 2.200, 2.900, 3.700, 4.800 💎 (preço ×1,3 a cada nível). Total no máximo: +6.780%.
- **Caçador de raras** (% no valor das tralhas): 8 níveis (eram 3). Novos: +70%, +90%, +110%, +130%, +150%. Preços (refeitos no mesmo dia, o último em 10K): 60, 125, 260, 540, 1.100, 2.300, 4.800, 10.000 💎 (~×2,08 a cada nível). Total no máximo: +650%.
- **Tralha valiosa** (moedas fixas): cada nível dá 20 a mais que o anterior: 60, 80, 100, 120, 140, 160, 180 (7 níveis; eram 5 de 60). Preços 30, 60, 90, 150, 220, 300, 400 💎. Total no máximo: +840 moedas por tralha.
- **Moedas** (12/11/2026, pedido do usuário): preços 75, 250, 800, 2.000, 5.000 💎 (eram 50, 100, 150, 250, 650); ganhos iguais (+50%, +50%, +100%, +100%, +150%).
- **Pulo alto nível 2** (13/11/2026, pedido do usuário): 5K 💎, dá **pulo duplo** para sempre. É a mesma marca do pulo duplo do Ovo Cósmico (atributo `DoubleJump` no jogador, ligado pelo `EventService` a cada 0,25 s pela skill ou pelo evento dentro do Coliseu): os dois não somam. A descrição ganha a frase do nível (`RankText` no `SkillConfig`, usado pelo `SkillRules.describe`).
- **Pulo duplo de todo mundo** (06/12/2026, pedido do usuário): o `EventService` liga o `DoubleJump` para todos (menos nos pisos do [Hexágono](eventos.md) e na arena do [Caos](eventos.md), onde só o evento liga). O Pulo alto virou só altura: nível 1 **+15%**, nível 2 **+20%** (somam: 35%; mesmos preços 400/5K 💎; quem tinha o nível 2 fica com ele). É % de ALTURA: o `CharacterService` usa a raiz na força do pulo (`UseJumpPower` ligado; altura cresce com o quadrado da força). O total `DoubleJump` saiu do `SkillRules`. O 2º pulo só vale **0,18 s** depois de um pulo seu (`GameConfig.DoubleJump.MinDelay`, 06/12/2026; era 0,1, depois 0,4); caindo de um degrau sem pular continua 0,1 s.

- 13/11/2026 (pedido do usuário): **Tralha valiosa** com 10 níveis: +3 no fim, na mesma toada (+20 de valor e o preço subindo 20 a mais a cada nível): 520 💎 → +200, 660 💎 → +220, 820 💎 → +240.
- 13/11/2026 (pedido do usuário): Moedas nos níveis 5, 6 e 7 custa 4.000, 9.000 e 15.000 💎 (eram 5.000, 15.000 e 40.000).

#### Lembrete no ícone (13/11/2026)
- Pedido do usuário: depois do tutorial, 3 min sem comprar nenhuma skill → o ícone "Skills" chacoalha 3x em 2 s e para; repete a cada 15 s enquanto não clicar. Clicou e não comprou → volta em 1 min 30 s e depois a cada 15 s. Comprou → para (e conta os 3 min de novo a partir da compra).
- `Client/Controllers/SkillNudgeController`, números em `SkillConfig.Nudge`. Não chacoalha com a janela aberta nem com o ícone escondido. O tempo conta só com o jogo aberto (sessão).
- 14/11/2026 (pedido do usuário): o ícone Skills só chacoalha para quem tem até 2 skills diferentes compradas (`SkillConfig.Nudge.MaxSkillsOwned`, `SkillNudgeController`).
- **Caçador de raras** (14/11/2026, pedido do usuário): **10 níveis até +1000%** (eram 8, até +650%); níveis novos +170% e +180%. Preços: 60, 125, 260, 540, 1.100, 2.300 (iguais), 3.800, 6.000, 9.500 e **15.000** no 10º (o 7º era 4.800 e o 8º 10.000).

- 18/11/2026: Patas ligeiras nível 5 (`BrainrotRush`, Initiative `Silent`) só soma Velocidade; não sai mais na frente no tempo 0 (antes o time inteiro agia antes de qualquer inimigo). Só a Arrancada de passiva (`AtStart` sem `Silent`) sai na frente (`BattleEngine`).
- 21/11/2026 (pedido do usuário): Vida 500/2,5K/10K 💎 (eram 40/80/150) e Ovo leve 1K/8K/20K 💎 (eram 500/2K/6K).
- 04/12/2026 (pedido do usuário): **Cofre maior** com o preço dobrado do nível 2 em diante: 30, 100, 160, 220, 260, 300, 400, 440, 520, 700, 900, 1.200, 1.500, 2.000, 2.600, 3.400, 4.400, 5.800, 7.400, 9.600 💎 (o nível 1 fica 30). Total 41.930 💎 (era 20.980).

#### Entrega à domicílio (07/12/2026, removida em 10/12/2026)
- Era uma skill de um nível na Economia, 50.000 💎, que liberava o botão 🚚 da mochila. Apagada a pedido do usuário. Ver Entrega à domicílio.

#### Skill infinita do Cofre (16/12/2026, pedido do usuário)
- A melhoria do Cofre (base do limite, antes no menu do Cofre pelo E) virou a skill **💰 Cofre** na árvore 💰 Economia, ao lado do **Cofre maior** (que continua igual). Mesmos preços e valores do `UpgradeConfig` "Vault" (base 2.500 + 350 por nível; 10 💎 → ×1,1 + 5 até 10.000).
- Infinita: embaixo só o número do nível (sem "3/10"). Balão: nível, quanto já comprou de base, o próximo nível e o preço.
- Código: nó com `Upgrade = "Vault"` e `Ranks = {}` no `SkillConfig`; o nível continua em `data.Upgrades.Vault` e a compra é o remote `BuyUpgrade` (agora de qualquer lugar, sem precisar estar no terreno). O `SkillTreeController` trata esses nós à parte (`upgradeOf`, `costOf`).
- No menu do Cofre (Cofre e vitrine) o botão "Melhorar" ficou sem preço e só abre as Skills nessa skill (`SkillTreeController:Focus("VaultBase")`).
- 24/12/2026 (pedido do usuário): a moeda dentro da roda (skills e centro) é a sem borda (atributo `MoneyLoose` no texto, lido pelo `Client/UI/InlineMoney`). Nas abas e nos preços continua com borda.

### Depósito

Aba da mochila (20/11/2026, pedido do usuário). **Desde 04/12/2026 é o lugar do que não cabe na mochila** (ver "4ª versão" no fim; as seções do meio são história). Volta para Brainrot Fighter.

#### Como funciona
- No Rebirth, os ovos da aba Ovos (com os tamanhos) e **todos os brainrots** vão para o Depósito: `data.Depot`/`DepotSizes` (ovos, mesmo formato de `Eggs`/`EggSizes`) e `data.DepotBrainrots` (id → brainrot, sem artefatos). `DepotService:StoreEggs`/`StoreBrainrot`.
- **Itens também** (21/11/2026, pedido do usuário; antes sumiam no rebirth): os da aba Itens vão para `data.DepotItems` (id → quantos), cada unidade travada por quem deu o rebirth em `data.DepotItemTags` (`DepotService:StoreItems`/`TakeItem`/`PutItem`). Cartões na aba Depósito depois dos ovos (chave "I:" + id, ícone/imagem como na aba Itens, cadeado); no [Correio](lojas.md), Vender → Depósito com origem `DepotItem` (lote como os outros itens).
- **Nada sai do Depósito nem é usado nunca mais** (2ª versão do pedido, 20/11/2026): não abre, não vai para a mão, não luta, não expõe. Só dá para **vender no [Correio](lojas.md)** (aba Vender → Depósito). Tirou o anúncio = volta para o Depósito. Quem compra recebe normal.
- Aba "Depósito" na caixa de ícones da mochila, à direita de Artefatos, só depois do 1º rebirth (`Extra.refreshIconBar` no `InventoryController`). Ícone = baú com cadeado do usuário (`assets/ui/hud/Deposito.png` = `rbxassetid://117824978309075`, `Theme.HudIcons.Depot`).
- Cartões de brainrot e de ovo com o cadeado do jogo (`Theme.HudIcons.Lock`); detalhe com o "Dono original" e "Só dá para vender no Correio da praça".
- A versão antiga (Difícil da Torre devolvia os ovos para a aba Ovos) saiu.

#### Difícil da Torre
- Completar o **Difícil** (`DepotConfig.UnlockStage` 4) libera **comprar no Correio** e a [Doação de ovo](ovos.md): `data.TradeUnlocked` (para sempre; quem já fez rebirth ganha ao entrar), atributo `TradeUnlocked` no Player, aviso "📮 Compras liberadas no Correio da praça!". Vender no Correio vale desde o começo.
- Texto da recompensa na tela da Torre: `TowerConfig.Stages[4].Reward.Unlocks`.

#### 3ª versão (24/11/2026, pedido do usuário)
- O rebirth só manda para o Depósito os **itens normais e os de expedição**; caixas e baús ficam na mochila (`DepotConfig.KeptItemTypes`/`keepsItem`). Brainrots e ovos não vão mais.
- No Depósito, clicar num brainrot, ovo ou caixa/baú mostra **"📦 Enviar para a mochila"** (e "Enviar todos (N)" quando tem mais de um): remote `DepotWithdraw`(tipo, chave, tamanho, quantos) → `DepotService`. Brainrot só com espaço na mochila (`BrainrotService:HasSpace`), com id novo. O que volta sai sem a trava do dono (`LockedBy` dele sai). Itens normais e de expedição continuam com o cadeado: só vendem no [Correio](lojas.md).

#### 4ª versão (04/12/2026, pedido do usuário)
- O Rebirth não manda mais nada para o Depósito: **todos os itens ficam na mochila** (saíram `DepotService:StoreItems`/`StoreEggs`/`StoreBrainrot`, `DepotConfig.keepsItem`/`KeptItemTypes`).
- **Novo papel**: guardar o que não cabe. Comprar brainrot no [Correio](lojas.md) com a mochila de brainrots cheia não é mais recusado: vai para o Depósito (`MarketService` `addBrainrot` → `DepotService:PutBrainrot`, aviso "📦 Mochila cheia: o brainrot foi para o Depósito"; vale também para anúncio cancelado). No futuro: brainrots selvagens capturados.
- **Tudo** sai pelo "📦 Enviar para a mochila" (itens normais e de expedição também; brainrot só com espaço). Sem cadeado nos cartões; no Correio o cartão do Depósito tem 📦.
- **Esvaziar uma vez** ao entrar: `DepotService` `flush` (1 s depois do `ProfileLoaded`) manda ovos e itens todos e os brainrots até a mochila encher; marca `data.DepotFlushed` (nunca mais roda, mesmo se sobrou algo; o resto sai pelo botão). Aviso "📦 N coisas do Depósito foram para a mochila!".
- Aba Depósito só aparece **com algo dentro** (`DepotConfig.count`; antes, depois do 1º rebirth).
- 14/12/2026: as marcas de troca saíram de vez (ver [Correio](lojas.md); migração 16 apaga). Antes: a trava do rebirth (`LockedBy`) não vale mais: o Correio mostra e deixa comprar (`MarketRules.blocked` só olha `SoldBy`), o ovo abre (`EggService`), e o Depósito não põe trava nova. As marcas antigas continuam no save, sem efeito.
- 04/12/2026 (bug do usuário): Depósito mostrava itens que já tinham ido para a mochila ("Esse item não está no Depósito."). O esvaziamento ao entrar acontecia enquanto a cópia dos dados ainda chegava na tela, e o `PlayerDataController` jogava fora as mudanças que chegavam antes dela. Agora guarda e aplica por cima da cópia; e o `DepotWithdraw`, quando recusa por "não está", manda o Depósito de novo para a tela (`resync`).
- 04/12/2026: o esvaziamento ao entrar e o "Enviar todos" de itens tiravam unidade por unidade (4 mudanças por unidade, cada uma com a lista inteira de marcas: 169 shakes = dezenas de milhares de marcas num quadro). No save publicado do usuário os itens estavam na mochila, mas a tela seguia com o Depósito velho a sessão inteira. Agora o esvaziamento muda cada campo uma vez (`Set` de Items/ItemTags/DepotItems/DepotItemTags) e o "Enviar" de item faz tudo numa mudança por campo (sem marca saem primeiro, como o `takeUnit`).

### Rebirth

15/11/2026, pedido do usuário: **mecânica temporária**, ele vai tirar depois. Ligado a [Luta e Torre](pve.md), [Conquistas](metas.md), Cofre e vitrine.

- **Libera**: completar o Pesadelo da Torre (`data.TowerStages` = todas as dificuldades). Aparece no alto da tela o aviso "♻️ REBIRTH LIBERADO!" com o botão verde "Rebirth" (`Client/Controllers/RebirthController`; some na luta).
- **Janela**: o botão abre o `ConfirmDialog` (ganhou `Size`, `RichText`, `TextSize`) com o que ganha em verde e o que perde em vermelho, e "Rebirth N/10".
- **Ganha** (cada um, somando; `Config/RebirthConfig`):
  - +25% de Sorte de ovo para sempre (`LuckService:SetPermanent`, fonte `Rebirth`, refeita ao entrar);
  - +2 💎/min em todos os pedestais (`RebirthConfig.pedestalBonus`, no `ShowcaseService` e no título da janela do pedestal);
  - +15% nas recompensas dos eventos (`RebirthConfig.eventBonus`, somado no `Reward.bonus` junto com os +15% por dificuldade da Torre);
  - +15% de Sorte da mina (14/12/2026, pedido do usuário; era +25% desde 20/11/2026; `RebirthConfig.mineLuck`, parte "Rebirth" do `MineConfig.luck(brainrot, rebirths)`);
  - +20% na chance de mutação (20/11/2026; `RebirthConfig.mutationMultiplier`: multiplica a chance, Dourado do ovo 2% → 2,4% com 1 rebirth; `MutationConfig.rollEgg` e `FusionRules.goldenChance`, até 100%, também no texto da fusão); na fusão, a chance de a mutação PASSAR (já tem Dourado/Arco-íris entre base e cópias, ex.: 1 Dourado + 2 normais = 30%) sobe **+5%** por rebirth desde 26/11/2026 (era +10% desde 24/11; `MutationPassPerRebirth`, `mutationPassMultiplier`) e virar do nada na fusão sobe **+10%** (26/11/2026, pedido do usuário: metade; `FusionMutationPerRebirth`, `fusionMutationMultiplier`); ovos e pesca continuam +20%;
  - expedição da mina 10 min mais curta (20/11/2026; `MineConfig.expeditionDuration(rebirths)`, no `MineService` e no "⏱" da janela).
- **Perde**: os brainrots da mochila (vão para o Depósito pelo `BrainrotService:Remove`, então time, pedestais e academia soltam), os itens (vão para o Depósito desde 21/11/2026), todos os buffs ativos (de 20/11 a 04/12/2026; desde 04/12/2026 os buffs FICAM, pedido do usuário: Sorte com prazo, Sandálias, itens do próximo ovo `NextEggStacks` e iscas `FishingBaits`; só a Sorte do rebirth troca pela nova), bônus de talento do próximo ovo, conquistas, Index e os prêmios do Index (completar de novo). A Torre volta para o Novato (`TowerStages`/`TowerMaxFloor` 0), para o próximo rebirth pedir o Pesadelo de novo.
- **Zera tudo** (pedido do usuário): também moedas (voltam ao bônus inicial de 100), skills (`SkillService:Refresh`), casa, pedestais (liberados e níveis; o `ShowcaseService` reaplica os tapetes pelo `SlotLevels`), Cofre (moedas, melhoria). O `VaultBonus` fica desde 21/11/2026 e o Super chefe (`data.TowerBoss`, dificuldades vencidas no rodízio) NÃO zera desde 09/12/2026 (pedido do usuário).
- **PvP fica** (26/11/2026, pedido do usuário; antes o `ArenaService:Reset` zerava troféus, divisão e títulos no rebirth): rank, troféus e defesa continuam iguais depois do rebirth.
- **Fica**: diamantes (15/11/2026, pedido do usuário), artefatos (20/11/2026; os equipados voltam para a lista; seção azul "Você mantém:" na janela), configurações, nome do terreno e tutorial.
- **Brainrots e ovos guardados → Depósito** (20/11/2026, pedido do usuário): nunca mais usados, só vendidos no [Correio](lojas.md) (`DepotService:StoreBrainrot`/`StoreEggs`); o ovo da mão só sai da mão.
- **Volta para o terreno** (20/11/2026, pedido do usuário): no fim do rebirth o servidor leva o personagem ao próprio terreno (`TeleportService:SendToPlot`, sem as checagens do botão). Antes, quem fazia o rebirth na frente da Torre ficava preso lá: sem brainrots a barreira da Torre (3 brainrots) fecha.
- **Segunda volta ao rebirth 10** (16/12/2026, pedido do usuário; migração 18, `RebirthConfig.SecondRollback`): igual à primeira, com 50 mil 💎 por rebirth a mais, e tira o Inferno já passado (`TowerStages` volta a 6, recorde da Torre no andar 180), para ninguém fazer o 11 na hora. Uma vez por save. Quem não entrou desde a primeira recebe só os 💎 da primeira, sem somar as duas, e também perde o Inferno. Quem está no 10 ou menos não muda. Passar o Inferno de novo paga o prêmio dele de novo, como depois de todo rebirth. **Reiniciar os servidores antigos** ao publicar. Conferir: `lune run tools/battlesim/rebirth_rollback_check`.
- Máximo 15 (`RebirthConfig.Max`; era 10 até 14/12/2026, pedido do usuário: "talvez seja impossível por enquanto, depois não será"). Do 11º ao 15º o Inferno sobe ~8% por rebirth desde 16/12/2026 (66,9M no 10º → 100,3M no 15º; era ~3%): força +8% (Trio Infernal junto; o aumento próprio dele, +12% e depois +16%, saiu no mesmo dia), escudo de início do 10º em diante (comuns 5%, chefes 15%) e 3★ aos poucos nos andares 181–204 ([Luta e Torre](pve.md)). Ícone em cima do jogador: XI a XIII com desenho próprio (`Rebirth11`…`Rebirth13`, 14/12/2026); 14 e 15 = "I" + "x14" (sem desenho ainda). Dado `data.Rebirths`.
- Index zera junto (pedido do usuário): a conquista "Index completo" e os prêmios por raridade só voltam completando de novo.- Ícone em cima do jogador (20/11/2026, desenho do usuário): "I" dourado entre louros (`PixelIcon` "Rebirth"), por `Client/Controllers/RebirthBadgeController` pelo atributo `Rebirths` do Player (posto pelo `RebirthService`); com 2+ aparece "xN" ao lado.
- Ícone "I" em cima do jogador (20/11/2026, pedido do usuário): mesmo tamanho de pixel da estrela e da mutação dos brainrots (`HeadStar.StudsPerPixel`/`ScreenPerPixel`, regra para todo ícone pixelado flutuando no mundo) e um pouco mais alto (`LIFT` 3,7).
- Rebirth 2 (20/11/2026, desenho do usuário): ícone próprio "II" entre os louros (`PixelIcon` "Rebirth2", mesma paleta). O `RebirthBadgeController` usa `Rebirth{N}` quando existe; sem ícone do número, o "I" + "xN" do lado.
- Rebirth 3 a 8 (21/11 e 26/11/2026, desenhos do usuário): "III" e "IV" dourados, "V" a "VIII" azuis com louros rosados (PixelIcon "Rebirth3"…"Rebirth8"; azuis na paleta REBIRTH_BLUE). Rebirth 9 e 10 (30/11/2026, desenhos do usuário): "IX" azul e "X" rosa entre asas (máximo, RebirthConfig.Max); no X só a BORDA de fora tem o arco-íris dos brainrots andando (PixelIcon `Rainbow` nas letras R, A, I e J: o branco da borda e os quase brancos que estão nela); o branco de dentro das asas fica branco.
- 20/11/2026 (pedido do usuário): o aviso "REBIRTH LIBERADO!" aparece em todas as abas da Torre (antes só na aba Torre) e não atravessa mais a janela: a janela da Torre desce até o aviso caber em cima dela (sem passar de 8 px do fundo da tela) e o aviso encolhe até 60% se ainda faltar espaço (`RebirthController` `BOTTOM_MARGIN`/`MIN_FIT`). Janela de confirmação: "Brainrots e ovos vão para o Depósito: só dá para vender no Correio".

- 21/11/2026: +20% no valor das tralhas por rebirth (`RebirthConfig.JunkValuePerRebirth`) e o `VaultBonus` dos Super chefes fica.

- 21/11/2026: conquistas NÃO zeram no rebirth (só o Index).
- 24/11/2026 (pedido do usuário): o Index, os prêmios dele e os recordes (`IndexBest`) também NÃO zeram mais (saíram do `CLEARED` do `RebirthService`). Ao entrar, espécie que o jogador tem e faltava no Index volta para ele (`IndexService`).

#### Rebirth sem perder brainrots (24/11/2026, pedido do usuário)
- Brainrots, ovos e caixas/baús **ficam**. Os brainrots voltam para o **nível 1** (Aura 0) e saem do time, dos pedestais e da academia (continuam com os artefatos). Só os itens normais e os de expedição vão para o Depósito. Brainrots e ovos que já estavam no Depósito podem voltar para a mochila.
- **Inferno mais forte**: +15% nos 3 stats de todos os inimigos a cada rebirth do jogador (era +10% até 24/11/2026) (`ExtraStats.Base` 1 desde 24/11/2026, a Torre natural; era 1,2) (`PerRebirth` 0,15; `TowerConfig.extraStats`, `TowerRules.enemies(andar, rebirths)`). Chefes mutados (`BossMutations`, `TowerConfig.bossMutation`): mini chefes Dourados no 2º rebirth e Arco-íris no 4º; os 3 do chefe final Dourados no 6º e Arco-íris no 8º. A janela do rebirth avisa em laranja (`RebirthController` `infernoLines`).
- **Desde 04/12/2026** (vale por cima da linha de cima e da de baixo): o Inferno ganha +20% de Poder no 1º rebirth e +7,5% em cada um depois (era +20% em todos; +5,5% desde 08/12/2026), com 3★ entrando 1 ou 2 por rebirth e inimigos comuns Dourados do 2º e Arco-íris do 5º (todos no 9º); detalhes em [Luta e Torre](pve.md) ("Inferno subindo aos poucos pelos rebirths").
- Poder no Inferno (rebirths 0 / 2 / 4 / 6 / 8 / 10): andar 181 4,0M / 5,0M / 6,1M / 7,3M / 8,5M / 9,8M; mini 190 2,0M / 3,6M / 5,8M / 6,9M / 8,1M / 9,3M; mini 200 4,1M / 7,2M / 11,6M / 13,8M / 16,1M / 18,6M; chefe 210 14M / 18M / 22M / 36M / 56M / 64M.

#### 24/11/2026 (pedido do usuário)
- Sorte de ovo por rebirth: +25% >> +20%.
- 💎/min em cada pedestal por rebirth: +2 >> +1.
- Expedição da mina: 10 min >> 5% mais curta por rebirth (o passe futuro vai encurtar a expedição para 1 h 30, então em % o rebirth tira menos).
- Novo: +15% de sorte de pesca por rebirth (`RebirthConfig.FishingLuckPerRebirth`, `FishingService:CastBonus`); **+30% desde 09/12/2026** (pedido do usuário).
- Texto da janela: "+20% de chance de mutação de ovos".
- Peixe ou ovo na cabeça (26/11/2026, pedido do usuário): o ícone some enquanto o jogador mostra peixe (`HeldFish`), ovo da mochila (`HeldEgg`) ou ovo do campo (`CarriedEgg`), e volta quando larga.

#### Itens ficam (04/12/2026, pedido do usuário)
- **Todos os itens ficam na mochila** no rebirth; nada vai mais para o Depósito (o `DepotService:StoreItems` saiu). Janela: "Você mantém: Brainrots no nível 1 · Ovos e todos os itens".
- Doação de ovo no meio não segura mais o rebirth (o motivo era a marca do Depósito). Anúncio no [Correio](lojas.md) continua segurando (o brainrot anunciado escaparia da volta ao nível 1).
- Primeiro rebirth NÃO libera mais a [Mina](mina.md) (16/12/2026, pedido do usuário): ela abre ao completar o Inferno, como o [Chefão da Torre](pve.md) e o [Abismo](pve.md), e os três continuam abertos depois do rebirth (`TowerConfig.endgameOpen`).
- A trava `LockedBy` dos rebirths antigos não tem mais efeito (Correio e abrir ovo); apagada dos saves em 14/12/2026 (migração 16, [Correio](lojas.md)).
- 14/12/2026 (desenhos novos do usuário): ícones I a X refeitos (`PixelIcon` "Rebirth"…"Rebirth10"): I–IV dourados entre louros (`REBIRTH_GOLD`), V–IX azuis (`REBIRTH_BLUE`), X rosa entre asas escuras (`REBIRTH_PINK`, sem o arco-íris na borda); XI a XIII rosa entre as mesmas asas (`Rebirth11`…`Rebirth13`). Vale por cima das linhas de 20/11 a 30/11 sobre o desenho.
- 14/12/2026 (pedido do usuário): com rebirth E título do Abismo, o ícone do rebirth sobe um pouco e o título fica colado embaixo dele (acima do nome do Roblox): os dois presos no mesmo ponto `PAIR_LIFT` 3,9 (base do ícone com `SizeOffset` 0,5; topo do título com −0,5), nunca encavalam de perto ou de longe (`RebirthBadgeController`, `AbyssTitleController`).

- 23/12/2026 (pedido do usuário): nos rebirths 5, 10 e 15 ganha uma moldura nova para a foto do terreno ([Loja de Cosméticos](lojas.md)).
