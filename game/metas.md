# Tutorial, missões, conquistas, Index e atualizações

> O que guia o jogador: tutorial, missões em ordem, conquistas, prêmios do Index e o histórico de atualizações.

**Números atuais (JSON gerado do jogo):**
- [TutorialConfig](data/TutorialConfig.json) (1 KB)
- [MissionConfig](data/MissionConfig.json) (5 KB)
- [AchievementConfig](data/AchievementConfig.json) (7 KB)
- [IndexConfig](data/IndexConfig.json) (1 KB)
- [PatchNotesConfig](data/PatchNotesConfig.json) (101 KB)

## Resumo

- **Tutorial** (`TutorialConfig`): passos FindEgg → OpenEgg → PlotButton → Pedestal → ClickPedestal → explicações (pedestal, evoluir, Cofre, talentos) → Skills → comprar a 1ª skill.
  Setas no chão, seta vermelha nos botões, HUD aparece aos poucos. Fim: 15 💎 + 250 moedas. A Torre libera com 3 brainrots.
- **Missões** (`MissionConfig`): depois do tutorial, uma por vez na ordem da lista; prêmio em 💎, moedas ou ovo; botão 📍 mostra o caminho. As do fim só entram depois do Inferno.
- **Conquistas** (`AchievementConfig`): metas (estrelas, time cheio, vencer cada evento, Index, titãs, peixes...) com prêmio em 💎.
- **Index** (`IndexConfig`): coleção por raridade; completar uma raridade dá 💎; guarda recordes de tamanho e mutação. Não zera no rebirth.
- **Notas de atualização** (`PatchNotesConfig.List`): folha no HUD com o histórico de versões do jogo (o que mudou em cada uma, em seções).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Tutorial

Ovos em [Campo de ovos](ovos.md), vitrine em [Cofre e vitrine](terreno.md).

Pedido do usuário em 10–11/11/2026; segunda parte (Coliseu, tralhas, skills) em 12/11/2026. O passo sai dos dados (`Shared/Brainrot/Tutorial.step`, igual no servidor e no cliente). Números da segunda parte em `Config/TutorialConfig`.

**Sem tralhas no Coliseu** (28/11/2026, pedido do usuário: a pausa do tutorial durante evento do Coliseu era estranha): saíram os passos `GoColiseu`, `CollectJunk` e `DeliverJunk` e a pausa. Dos talentos vai direto para as Skills. Quem tinha salvo um desses passos (`ReachedStep` ou o `Reached` antigo) vai para o `Skills` (`Tutorial` `REMOVED`). A Praça aparece no passo Skills; a barreira do Coliseu fica até o fim do tutorial (não prende quem já está lá dentro). Sumiram `TutorialConfig.ColiseuPath`/`JunkGoal` e as marcas `ColiseuPath`/`JunkCollected`/`JunkDelivered` (as velhas ficam nos saves sem uso). A aula das Skills passou para a skill **Moedas** (`Coins`, multiplica as moedas ganhas; era a Tralha valiosa).

| Passo | Quando | Texto (15% do topo desde 13/11/2026; era 20%) | Ajuda |
|---|---|---|---|
| `FindEgg` | sem ovo nenhum | "Siga as setas e pegue seu primeiro ovo!" | setas até o Ovo de Ninho mais perto no chão, com a borda amarela |
| (com o ovo) | ovo na cabeça | "Leve o ovo para fora do canal" + em vermelho "Cuidado com outros jogadores! Eles podem roubar seu ovo" | setas só até a saída da ponte (nunca até o terreno; fora do canal, nenhuma) |
| `OpenEgg` | ovo na mochila, nunca abriu | "Abra seu ovo no Inventário" | ícone Inventário (o único da direita nesse passo; era o Ovos até 22/12/2026) chacoalha a cada 2 s, com a bolinha do ovo novo; com a mochila aberta a seta mostra a aba Ovos e depois o "Abrir" |
| `PlotButton` | abriu o 1º ovo | "Vá para o seu terreno" | o ícone Terreno aparece, com a bolinha vermelha no canto de cima à esquerda, e chacoalha a cada 2 s até o 1º clique |
| `Pedestal` | clicou no Terreno ou entrou no próprio terreno andando (`data.Tutorial.PlotButton`, salvo pelo `Server/Services/TutorialService`) | "Libere seu primeiro pedestal" | setas e borda amarela no 1º lugar da vitrine (libera com o E) |
| `ClickPedestal` | liberou o lugar, nenhum brainrot exposto ainda | "Clique no pedestal" | setas, borda amarela e o cursor clicando (2 quadros de 0,5 s) no 1º lugar; acaba quando um brainrot é exposto |
| (janela aberta) | `ClickPedestal` com a janela do pedestal aberta | "Escolha seu brainrot para o pedestal" (o texto sobe para o topo, por cima da janela) | o cursor vai para o primeiro cartão de brainrot da janela |
| `Skills` | viu os talentos (`TalentsInfo`; até 28/11/2026 era depois de entregar as tralhas) | "Abra as Skills" + "Com diamantes você melhora seu personagem, seus brainrots e sua economia" | o ícone Skills aparece com cursor, bolinha e chacoalhada. Abrir já acaba o tutorial (não precisa comprar nada; remote `TutorialSkillsOpened` → `SkillsOpened`) |
| (fim) | abriu as Skills | tela **"FIM DO PRIMEIRO TUTORIAL!"** (`Client/UI/TutorialEndScreen`): fundo escuro, confete, cartão com "Tudo liberado! A ilha agora é toda sua." e as fichas "+15 💎" e "+250 💰" pulando; aparece só depois de fechar a janela de Skills (13/11/2026; o prêmio já entrou na hora); fecha no "Continuar", clicando fora ou em 8 s | prêmio `TutorialConfig.EndReward` (15 💎 + 250 moedas, uma vez só: `EndRewarded`), mandado pelo servidor com `TutorialComplete`; todo o resto do HUD aparece |

- **Passo que passou nunca volta** (11/11/2026): o `TutorialService` salva a cada 0,5 s o passo mais longe em `data.Tutorial.Reached`; `Tutorial.progress` usa o maior entre o de agora e o salvo (ex.: tirar todos dos pedestais não traz o "Clique no pedestal" de volta). Na segunda parte o passo anda só pelas marcas (`PedestalInfo`, `PedestalUpgrade`, `VaultInfo`, `TalentsInfo`) e pelas skills, mesmo sem brainrot no pedestal.
- O texto chacoalha de leve a cada 8 s.
- Setas pelas pontes (22/11/2026): destino do outro lado do canal = as setas fazem curva e passam pela ponte do caminho mais curto, nunca pela água (`JunkGuideController` `route`; vale para todo destino das setas).
- Setas: perto do destino a fileira acaba, mas a primeira seta na sua frente fica sempre (some só a 1,5 stud do destino).
- **Borda amarela** (`Client/UI/TutorialOutline`): o Highlight do Roblox (fino, aparece através das coisas) + uma casca amarela 3x mais grossa. No ovo é a malha espelhada (Scale X negativo deixa a malha do avesso: só aparece a borda); nos pedestais, um disco um pouco mais largo e mais fino.
- **Cursor**: desenhos do usuário em `assets/ui/tutorial/` (`Theme.TutorialCursor`), com a base dos dois quadros no mesmo lugar.
- O 1º lugar liberado da vitrine (o grátis) fica vazio: o jogador põe o brainrot dele. Os outros lugares continuam se enchendo sozinhos.
- Brainrot novo vai para um pedestal livre; sem pedestal livre, os 3 primeiros do jogador vão para o time (`EggService:Grant`; 13/11/2026, antes o time vinha primeiro). O 1º ovo cai no time porque ainda não há pedestal liberado.
- Logo depois de entregar o ovo, 2 s sem setas (os dados chegam e o passo muda sem as setas voltarem para os ovos).
- Código: `Server/Services/TutorialService` (marca o terreno, as explicações, a abertura das Skills e dá o prêmio do fim), `Client/TutorialController` (texto, contador, ícones, bolinhas, cursor), `Client/UI/TutorialEndScreen` (tela do fim), `Client/JunkGuideController` (setas e bordas), `Client/UI/HudIcon.shake`.
- **Espera a animação do ovo** (12/11/2026, pedido do usuário): enquanto a animação de abrir ovo está na tela (`HatchController:Begin/End/IsPlaying`, contando também a espera da resposta do servidor, porque os dados chegam antes), o `TutorialHud` segura o passo; o próximo (texto, ícone do Terreno, setas) só aparece quando ela acaba. Quem desenha o tutorial pega o passo pelo `TutorialHud.step()`.
- Bolinhas do tutorial nos ícones do HUD: a versão de borda preta (`Theme.HudIcons.NotifyHud`).
#### HUD aos poucos (12/11/2026, pedido do usuário)
- Cursor animado (12/11/2026, pedido do usuário) também no ícone do Inventário (passo OpenEgg, com a mochila fechada) e no do Terreno (PlotButton), além do pedestal e da janela do pedestal (`screenTarget` no `TutorialController`).
- **Abrir o 1º ovo fecha a mochila na hora** (12/11/2026, pedido do usuário): botão "Abrir" ou ovo na mão, só no passo OpenEgg (`TutorialHud.at("OpenEgg")`, `InventoryController:CloseForFirstEgg`).
- **Barreira do Coliseu** (12/11/2026, pedido do usuário): até o tutorial acabar, 4 paredes invisíveis em quadrado em volta do Coliseu (`GameConfig.TutorialBarrier`: centro `MapConfig.Octagon.Center`, `HalfSize` 55,2 + `Margin` 4, 250 de altura), criadas só no cliente (`Client/TutorialBarrierController`; seguram só você). Encostar mostra "Você precisa completar o tutorial antes de entrar aqui!" grande no centro da tela por 3 s. Somem quando o tutorial acaba (ou é pulado); até 28/11/2026 sumiam no passo "Vá ao Coliseu".
- **Brainrot visto em outro lugar** (12/11/2026, pedido do usuário): posto num pedestal ou numa máquina da academia, o brainrot novo conta como visto (some a bolinha do cartão e, sem outro novo, a da aba e a do Inventário). `InventoryController` `seePlacedSoon`.
- Fim do tutorial: ao abrir as Skills, a tela "FIM DO PRIMEIRO TUTORIAL!" com o prêmio (15 💎 + 250 moedas).
- **Torre só com 3 brainrots** (12/11/2026, pedido do usuário; `TutorialConfig.Tower`, `Tutorial.towerUnlocked`): o botão "Torre" só aparece depois do tutorial E com 3 brainrots. Antes disso, uma barreira invisível em volta da Torre (`GameConfig.TowerBarrier`, medida nas peças de `Map/Tower`; mesmo `Client/TutorialBarrierController` do Coliseu) mostra "Você precisa ter 3 brainrots para liberar a Torre!" e o teleporte da Torre recusa no servidor. Liberou: o botão aparece com a bolinha vermelha (borda preta), que some ao clicar nele ou chegar a 50 studs do meio da Torre (`data.Tutorial.TowerSeen`, `TutorialService:MarkTowerSeen`).
- ~~Pausa por evento do Coliseu~~ (13/11/2026): **tirada em 28/11/2026** junto com os passos do Coliseu (sem `TutorialHud.held`/`heldSecondsLeft`, sem `GameConfig.TutorialBarrier.EventMessage`).
- O texto do tutorial fica por cima da HUD (DisplayOrder 25; o dinheiro e os chips são 10) e embaixo das janelas (13/11/2026).
- Fim com as Skills abertas (13/11/2026): o resto da HUD só aparece quando a janela de Skills fecha (`TutorialHud.setSkillsOpen`, chamado pelo `SkillTreeController`); com ela aberta o texto do tutorial some.

#### Seta vermelha na HUD (13/11/2026)
- Pedido do usuário (imagem dele, `assets/ui/tutorial/SetaHud.png`, `Theme.TutorialArrow`, `rbxassetid://96241018119316`): nos passos que mandam clicar num ícone da HUD (Ovos no OpenEgg, Terreno no PlotButton, Praça no GoColiseu, Skills no Skills) uma seta vermelha fica ao lado do ícone indo e voltando, apontando para ele. Dentro dos menus também (13/11/2026, pedido do usuário): o "Abrir" do cartão de ovo mais em cima à esquerda na mochila (OpenEgg com a mochila aberta, aba Ovos) e o 1º cartão da janela do pedestal (ClickPedestal). A seta fica por cima das janelas (DisplayOrder 41). O alvo é procurado a cada 0,2 s (`ARROW.Every`); a posição, a cada quadro.
- Lado: ícone embaixo no meio = seta em cima apontando para baixo; metade esquerda da tela = seta à direita apontando para a esquerda; metade direita = o contrário. Some junto com o cursor (pausa do evento do Coliseu, janela já aberta, Praça já clicada).
- `TutorialController` (tela `TutorialHudArrow`, números em `ARROW`); conta em pixels de verdade da tela (desconta a faixa de cima quando a tela do ícone não ignora).

#### Explicações, aula das Skills e caixa dos textos (13/11/2026)
- Pedido do usuário: depois de pôr o brainrot no pedestal, explicar o que importa com setas, numa ordem boa, e forçar o uso das Skills.
- Passos novos (`Shared/Brainrot/Tutorial`): **PedestalInfo** (janela do pedestal reaberta sozinha; seta no "gera N 💎/min"), **PedestalUpgrade** (seta no Evoluir), **VaultInfo** (seta 3D em cima do Cofre), **Talents** (abrir o Inventário → o brainrot do pedestal aparece → seta na barra de talento ("a barra azul é o seu talento de agora") → "Continuar" → seta de cima no número do máximo ("só consegue subir até esse número"; `TalentMax`) → "Continuar" → "Feche o Inventário" com a seta no X; fechar acaba o passo). O ícone Inventário aparece neste passo (antes era no GoColiseu). O aviso do pedestal de 6 s (`NoticeSeconds`) saiu.
- **Skills → SkillBuy**: abrir as Skills dá os 💎 exatos do próximo nível da skill Moedas (`TutorialConfig.SkillLesson`; até 28/11/2026 a Tralha valiosa; uma vez só, `SkillGift`; `SkillLessonRank` = nível de antes). A janela fica presa (sem ✖, o ícone não fecha, reabre se fechar) na árvore da skill; o resto da tela escurece (4 faixas que seguram o clique, `LESSON_DIM`) com um buraco na skill e a seta nela. Comprou: prêmio do fim e "Skill comprada! Feche as Skills" com a seta no ✖ → tela do fim. Com a mochila aberta no passo Skills: "Feche o Inventário" antes.
- Os textos ficam numa caixa escura com borda (`CARD`); a linha de baixo vira 2 linhas com texto longo. Com uma janela aberta a caixa sobe para o topo e fica por cima dela; nos talentos ela vai para a parte de baixo da grade (`TALENTS_CARD`). O "Continuar" fica no canto de baixo à direita da caixa do texto, metade para fora, e balança uma vez a cada 3 s (a 1ª depois de 3 s; `CONTINUE_SHAKE`), pedido do usuário.
- Passo salvo pelo nome (`ReachedStep`): o número antigo (`Reached`) conta pela lista velha; quem já tinha acabado continua acabado.
- Abrindo ovo, o cursor e a seta somem.
- Testado no Play (13/11/2026, liberado pelo usuário para este pedido): pedestal, Evoluir, Cofre, talentos, aula das Skills e tela do fim. O teste achou e foi corrigido sem testar de novo: posição (faltava somar a faixa de cima), seta do Cofre fina e escondida atrás do texto, escurecido claro demais, seta pequena, "Continuar" em cima da linha de baixo.
- Aula das Skills (13/11/2026, pedido do usuário): sem a linha "Ganhou N 💎" (só "Compre a skill ..."); o balão da skill fica numa tela própria (`SkillTip`, DisplayOrder 42), por cima do escurecido.
- Evoluir do tutorial (13/11/2026, pedido do usuário): no passo **PedestalUpgrade** o primeiro Evoluir (nível 1 → 2) é de graça (`Tutorial.freeSlotUpgrade`, conferido no `ShowcaseService`; a janela mostra "Grátis!") e não tem "Continuar": evoluiu, o `TutorialService` vê o nível e acaba o passo.
- Cofre do tutorial (13/11/2026, pedido do usuário): o texto sobe quase até o alto; setas amarelas no chão até o tapete de coleta e borda amarela no Cofre (`JunkGuideController`, `myVault`); ao chegar no passo o personagem vai para dentro do terreno, 12 studs do Cofre, virado para ele, com a câmera atrás olhando para o Cofre (`TutorialController` `goToVault`, `VAULT_STAND`).
- 14/11/2026: passo FindEgg sempre tem Ovo de Ninho no campo, um por jogador nesse passo (ver [Campo de ovos](ovos.md)).
- **Avisos do servidor inteiro escondidos no tutorial** (14/11/2026, pedido do usuário): tralha rara/lendária caindo no Coliseu, rank do PvP, Torre/Chefão completos e ovo raro de outro jogador saem por `Net.announce` (servidor; "Notify" com o 4º argumento true) e o `Client/NotifyController` pula esses enquanto `TutorialHud.inTutorial()`. Os avisos que são só seus continuam. Aviso novo para todos = `Net.announce`, nunca `Net.fireAll("Notify", ...)`.

- 16/11/2026: passo Talents ganhou duas explicações depois do talento máximo: seta nos diamantes do brainrot (`DiamondRow` no detalhe da mochila) e o aviso de que eles acabam para sempre (fases 2 e 3 do `talentsPhase`; o ✖ agora é a fase 4).
- 21/11/2026: acabou o tutorial (Skills da aula fechadas), aparecem as Missões, com o painel aberto (desde 22/12/2026 à direita do ícone Missões, em cima do Index).
- 08/12/2026 (pedido do usuário): no tutorial nenhum cartão de evento (tela `EventCards` inteira desligada pelo `TutorialHud.allows("All")`, sem o som), nem a área verde da praça (`PlazaZoneController`, contorno do `EventZoneController`); o servidor não leva para o Vulcão/Hexágono/Caos quem tem o atributo `InTutorial`. Até comprar o 1º ovo, imune a tacada (`NoFirstEgg` → `Bat.isImmune`). Os dois atributos vêm do `TutorialService` (a cada 0,5 s).

### Missões

Criado em 21/11/2026 (pedido do usuário): missões que aparecem quando o Tutorial acaba e guiam pelas etapas principais do jogo, sem prender a tela como o tutorial. Lugar do painel = print do usuário (embaixo dos diamantes, acima do Index); o desenho ficou por conta do Claude.

#### Referências usadas
- Rastreador de missão dos jogos de mundo aberto: pequeno, num canto, uma missão por vez, o jogador escolhe se quer o caminho.
- Painéis de "quests" dos simuladores do Roblox: barra de progresso "2/3" e botão de pegar o prêmio que só aparece no fim.
- Regra de HUD: mostrar pouco, só chamar atenção quando tem algo para fazer, e deixar o jogador esconder.

#### Como fica na tela (`Client/Controllers/MissionController`)
- **Ícone "Missões"** (22/12/2026, pedido do usuário): na coluna da esquerda, em cima do Index, igual aos outros (`HudIcon`). Some na [Mina](mina.md).
- Painel escuro como os chips do HUD, 300x120 (tela de referência; era 104 até o texto ganhar duas linhas), à direita do ícone, com o meio na altura do meio dele (com tralha na mão desce para não cobrir a fileira do olho); abre e fecha deslizando de trás do ícone (`Clip`).
- Pergaminho do usuário no ícone (`Theme.HudIcons.Missions` = rbxassetid://87557353659402, `assets/ui/hud/Missoes.png`; id vazio = aparece 📜), "MISSÕES" em dourado e "3/22" = posição na lista.
- Linha da missão: emoji + texto em até duas linhas, com a maior letra que cabe (20 a 14, `setTask` mede pelo `TextService`; 21/11/2026, print do usuário: com `TextScaled` a letra ficava minúscula numa linha só), barra verde "2/3" e o prêmio do lado ("💎 250"; mouse em cima = balão com o prêmio inteiro, com o nome do ovo).
- Tamanhos das letras (21/11/2026, print do usuário): "MISSÕES" fixo em 24 (`TITLE_SIZE`), nunca menor que o texto da missão (máximo 20); prêmio na maior de 22 a 16 que cabe em 106 px (`REWARD_SIZES`, mesma medida do `fitSize`; "💎 1.500 + 🥚" fica em 20). Antes os dois usavam `TextScaled` e ficavam pequenos.
- **📍** (botão cinza; azul ligado): lugar do mapa = setas amarelas no chão até lá (as mesmas do tutorial, `JunkGuideController:SetMissionGoal`), desliga sozinho a 14 studs do destino; ícone do HUD = a seta vermelha do tutorial apontando para ele por 3,5 s e uma chacoalhada. Tutorial, tralha e ovo na mão têm preferência nas setas.
- **Feita**: texto riscado e apagado, ✅ no lugar do 📍, título "MISSÃO FEITA!" em verde, contorno pulsando dourado e o botão verde "Receber 💎 250" com um brilho passando. Recolhido: o pergaminho chacoalha, ganha a bolinha e sai um aviso.
- **Pegou o prêmio**: "+💎 250" sobe, a missão sai deslizando para a esquerda e a próxima entra pela direita com "NOVA MISSÃO!" no título por 2 s. Ovo de prêmio = aviso "foi para a mochila".
- **Aberto ou fechado** (22/12/2026, pedido do usuário): clique no ícone ou na aba "<" do painel. A primeira missão, depois do tutorial, aparece sempre com o painel aberto; depois fica como o jogador deixou, também ao entrar de novo (`data.MissionsClosed`, remote `SetMissionsClosed`). O que recolhe sozinho (pesca, Vulcão, Caos) não muda a escolha salva.
- **Vulcão e Caos** (06/12/2026, pedido do usuário): dentro do evento (vivo ou assistindo: `VolcanoAlive`/`VolcanoSpectate`/`LavaAlive`/`LavaSpectate` no jogador, `EVENT_ATTRIBUTES`) o painel recolhe sozinho; no fim abre de novo, se foi o evento que recolheu e ninguém mexeu na aba no meio (`Ui.eventFolded`).
- Todas feitas: "🎉 Todas as missões feitas!" por 5 s e o painel some para sempre.
- Some na luta e abrindo ovo (essas telas desligam todas as ScreenGui); aparece só com `TutorialHud.allows("All")` (depois de fechar as Skills da aula).

#### Lista (`Shared/Config/MissionConfig`)
| # | Missão | Conta | Prêmio | 📍 |
|---|---|---|---|---|
| 1 | 👥 Obtenha e equipe 3 brainrots | time | 250 💎 | campo de ovos; com 3 brainrots, Inventário |
| 2 | 🗼 Vença 3 andares da Torre | andar mais alto | 150 💎 | Torre |
| 3 | 🏛️ Exponha 3 brainrots nos pedestais | expostos | 200 💎 | 1º pedestal |
| 4 | 🥚 Abra 5 ovos | contador | 100 💎 + Ovo Pintado | campo de ovos |
| 5 | 🎉 Participe do evento em: 2:31 | contador | 200 💎 | porta do Coliseu ou caixa do Bombardiro |
| 6 | 🗼 Complete o Novato da Torre (era a 10ª até 21/11/2026) | dificuldades | 500 💎 | Torre |
| 7 | 🏋️ Ponha um brainrot para treinar na Academia | academia | 150 💎 | esteira |
| 8 | 🛒 Compre um item na Máquina de Vendas | contador | 150 💎 | máquina |
| 9 | 🗑️ Entregue 10 tralhas no terreno | contador | 150 💎 | Coliseu |
| 10 | ⬆️ Evolua um pedestal até o nível 3 | pedestal mais alto | 300 💎 | 1º pedestal |
| 11 | 📦 Abra uma caixa da Loja de Caixas | contador | 200 💎 | Loja |
| 12 | 🗡️ Equipe um artefato num brainrot | equipados | 200 💎 | Inventário |
| 13 | ⭐ Funda um brainrot até 1 estrela | estrelas | 400 💎 | Máquina de Fusão |
| 14 | 🏠 Evolua sua casa para o nível 2 | casa | 300 💎 | casa |
| 15 | 🌟 Chegue a 5 níveis de Skills | soma dos níveis | 300 💎 | ícone Skills |
| 16 | ⚔️ Lute 3 vezes no PvP | contador (Solo + Arena) | 400 💎 | ícone PvP |
| 17 | 📖 Descubra 15 brainrots no Index | espécies | 300 💎 + Ovo de Cristal | campo de ovos |
| 18 | 🗼 Complete o Fácil da Torre | dificuldades | 1.000 💎 | Torre |
| 19 | 🗼 Complete o Médio da Torre | dificuldades | 1.500 💎 + Ovo Trovão | Torre |
| 20 | 🗼 Complete o Difícil da Torre | dificuldades | 3.000 💎 | Torre |
| 21 | 👑 Vença o Super chefe da Torre (depois do Inferno) | Chefão | 1.500 💎 | Torre |
| 22 | ⛏️ Comece uma expedição na Mina (depois do Inferno) | contador | 1.500 💎 | ícone da Mina |
| 23 | 🕳️ Alcance o andar 50 no Abismo (depois do Inferno) | andar mais fundo já alcançado (`AbyssFloor` = `Abyss.Record` + 1: venceu o 49 = chegou no 50) | 3.000 💎 | Torre |

**Missões depois do Inferno** (16/12/2026, pedido do usuário): a 21, a 22 e a 23 (`AfterInferno = true` no `MissionConfig`) só entram na fila ao completar o Inferno da Torre pela 1ª vez (`TowerConfig.endgameOpen`, que também libera o [Chefão da Torre](pve.md), a [Mina](mina.md) e o [Abismo](pve.md)); antes disso o painel conta "N/20" (`MissionRules.total`) e some ao acabar a 20; no Inferno ele volta. Continuam depois do rebirth. O Super chefe manteve o Id antigo (quem já pegou o prêmio não repete); a da Mina tem Id novo (`MineExpedition`), vale para todos. Prêmios da Mina e do Abismo: escolha minha.

A missão "⛏️ Mande uma expedição na Mina" (era a 16ª) saiu em 14/12/2026 (pedido do usuário): voltou em 16/12/2026 como a 22ª.

Total: 15.750 💎 (9.750 até a 20ª) e 3 ovos. Números para o usuário ajustar.

#### Como funciona
- **Missão de evento** (21/11/2026, pedido do usuário; Id `ColiseuEvent` ficou o antigo): vale QUALQUER evento, do Coliseu ou da ilha. `Timer = "Event"` no `MissionConfig`: o texto vira "Participe do evento em: 2:31" (cronômetro dourado até o próximo começo da agenda global, `EventSchedule.nextSlot` do Coliseu e da ilha, o que vier primeiro) e "Participe do evento: AGORA!" em verde durante um (estado `Running` no Coliseu ou o Bombardiro `Flying`/`Landed`). 📍: evento do Coliseu = porta; Bombardiro = onde a caixa cai (`AirdropTo`, desde o anúncio); os outros da ilha acontecem nela inteira e ficam sem 📍. Conta `EventStats.Events`: no Coliseu quem ficou lá dentro (como antes); na ilha quem tem linha no resultado do evento (pegou moeda do Balão, achou ovo, perseguiu o Frigo, foi para a ilha do Vulcão); no Bombardiro quem tentou abrir uma caixa (`AirdropService`, `event.Joined`).
- Uma por vez: a primeira da lista sem prêmio pego (`MissionRules.current`). Missão nova no meio da lista = quem já passou daquele ponto vê ela como a próxima.
- Dois tipos de conta (`MissionRules.Tracks`): **estado** dos dados (time, expostos, casa, Torre...) e **contador** que começa do zero quando a missão aparece (ovos abertos, eventos, compras...). O contador usa `data.Statistics`/`EventStats`/`Arena` e guarda o ponto de partida em `data.Missions.BaseId`/`Base`.
- Ficou feita uma vez = continua feita (`data.Missions.Ready`), mesmo se o estado voltar (tirou um do time, Super chefe trocou de rodízio).
- Servidor `MissionService`: a cada mudança nos dados (sinais do `DataService`, juntando as do mesmo instante) põe o ponto de partida da missão nova e marca a feita. Remote `ClaimMission(id)` confere de novo, marca antes de pagar (dois cliques não pagam duas vezes), já põe o ponto de partida da próxima e paga (💎, moedas, ovo com tamanho sorteado pelo `EggService:StoreEventEgg`).
- Contadores novos em `data.Statistics` (21/11/2026): `ShopBuys` (só a Máquina de Vendas, `ShopService`), `CratesOpened` (`ShopService`), `Expeditions` (`MineService`).
- Rebirth não zera as missões (o campo não está no `CLEARED` do [Rebirth](terreno.md)).
- Mesmas contas no cliente e no servidor (`Shared/Missions/MissionRules`); conferidas no Lune com cenários (time, contador com base, Ready, PvP somando, todas feitas).

#### Missão nova
Uma linha no `MissionConfig.List` com `Id` (nunca trocar depois), `Icon`, `Text`, `Track`, `Goal`, `Reward` e `Guide`. Conta nova = uma entrada em `MissionRules.Tracks` (com os campos dos dados que ela lê). Destino novo do 📍 = uma entrada em `GUIDES` do `MissionController`.

#### Pendente
- Teste do usuário no Play (PC e celular).

- 21/11/2026: com prêmio esperando, o pergaminho balança duas vezes seguidas a cada 3 min (`REMIND_SECONDS`). O prêmio da missão das Skills liberava o ícone da Mina (velho desde 14/12/2026: a Mina abre no primeiro rebirth, `MineConfig.open`; `MissionConfig.MineUnlock`/`MissionRules.mineUnlocked` saíram).

### Conquistas

Sistema criado em 14/11/2026 (pedido do usuário), versão genérica: todo prêmio é em diamantes. (O ×10 que tinha entrado aqui foi engano: era para os 💎 do PvP.)

#### Lista (`Shared/Config/AchievementConfig`)
| Conquista | Como faz | Prêmio |
|---|---|---|
| ⭐ Primeira estrela | Brainrot com 1 estrela ([Estrelas e fusão](brainrots.md)) | 500 💎 |
| ⭐ Duas estrelas | Brainrot com 2 estrelas | 2.000 💎 |
| 🌟 Três estrelas | Brainrot com 3 estrelas | 6.000 💎 |
| 📖 Index completo | todas as espécies do Index (`IndexConfig.complete`, 15/11/2026) | 5.000 💎 |
| 🎣 Index de peixes | todos os peixes da `FishConfig.List` já pescados uma vez (`data.FishLog`, o rebirth não zera; 25/11/2026) | 10.000 💎 |
| 👥 Time completo | 3 brainrots no time | 500 💎 |
| 🥚 Dono do ovo | Vencer o Ovo Cósmico | 500 💎 |
| 👑 Rei da Colina | Vencer o Rei da Colina | 500 💎 |
| ⚔️ Campeão da Arena | Vencer uma luta da Arena | 500 💎 |
| 🎊 Quebra-piñata | Fazer 20K de dano na piñata (um marco) | 500 💎 |
| 🌳 Caçador de chefão | Ganhar os Ovos da Natureza do Patapim | 500 💎 |
| 🐫 Pega o Frigo | Pegar o Frigo Dourado | 500 💎 |
| 📦 Caixa do céu | Abrir a caixa do Bombardiro | 500 💎 |
| 🔷 Pé firme | Vencer o [Hexágono](eventos.md) (último que sobra, ou de pé quando o tempo acaba) | 500 💎 |
| 🌪️ Olho do furacão | Vencer o [Caos](eventos.md) (sobreviver até o fim; 17/12/2026) | 500 💎 |

A Invasão OVNI não tem vencedor, então não tem conquista. Ver [Eventos e prêmios](eventos.md).

#### Como funciona
- Dados: `data.Achievements` = id → 1 (feita, prêmio esperando) ou 2 (recebido). Campo novo no `ProfileTemplate` (o `Reconcile` cria nos saves antigos).
- Servidor `AchievementService`: `:Unlock(player, id)` e `:WinEvent(player, evento)`. Estrelas pelo sinal `EntryChanged` de Brainrots, time pelo `Changed` de Team, e os dois de novo ao entrar (quem já tinha estrelas ou time cheio ganha na hora). Eventos: o `EventService` marca `Winner`, `Winners` e `Achievers` do resultado (`Achievers` = marco da Piñata e Ovo da Natureza do Patapim); a caixa do Bombardiro marca no `AirdropService`.
- Prêmio: remote `ClaimAchievement(id)` (marca antes de pagar).
- Cliente `AchievementController`: ícone "Conquistas" (troféu do usuário desde 23/12/2026, antes pergaminho, `Theme.HudIcons.Achievements`, `assets/ui/hud/Achievements.png`) logo ACIMA do Inventário (14/11/2026, pedido do usuário: embaixo do Ovos passava por cima dos cartões de evento; moldura `AchievementsHud` com a mesma base e escala da coluna do Inventário); aparece no fim do tutorial (`TutorialHud.gate` "All"). Janela com uma linha por conquista: "Receber 💎 N" verde, "✅ Recebido", "🔒 💎 N". Feitas sem receber vêm primeiro.
- Aviso: entrada nova em Achievements depois de os dados chegarem → Toast "📜 Conquista: X!" e o ícone balança. Bolinha `NotifyHud` no ícone enquanto tiver prêmio esperando.
- Conquista nova = uma linha no `AchievementConfig` + quem marca (`AchievementService:Unlock`).

- 21/11/2026 (pedido do usuário): 3 conquistas SECRETAS (`Secret`, "???" e no fim da lista até fazer): ter todas as espécies do Index com 1/2/3 estrelas (`AllStars`) = 8K/15K/50K 💎 (`AllStars1..3`, `AchievementService` `checkAllStars`).
- 21/11/2026 (correção do usuário): não precisa ter ao mesmo tempo; conta a maior estrela que cada espécie já teve no rebirth (`data.StarRecord`, zera no rebirth).
- 21/11/2026: conquistas ficam depois do rebirth; o recorde de estrelas (`StarRecord`) ainda zera, então uma secreta ainda não feita conta só o rebirth atual.

- Mutações (21/11/2026, pedido do usuário): "Consiga um brainrot Dourado" 1.500 💎, "Consiga um brainrot Arco-íris" 5.000 💎 (ter um de qualquer jeito: `Mutation` na conquista, conferido no EntryChanged de Brainrots e ao entrar), "Funda um brainrot Dourado" 2.000 💎 e "Funda um brainrot Arco-íris" 7.500 💎 (`FuseMutation`: a fusão termina com a mutação no brainrot, sorteada na hora ou passada pelas cópias; `FusionService` chama `AchievementService:FusedMutation`). O texto da conquista não explica isso (pedido do usuário).
- 24/11/2026 (pedido do usuário): 7 conquistas **Titãs** (`TitanRarity`, ícone 🗿): todas as espécies de uma raridade já encontradas em tamanho Titã (acima de 350%, `SizeConfig.isTitan`), pelo recorde do Index (`data.IndexBest`, `IndexConfig.titanProgress`; não precisa ter todas ao mesmo tempo). Comum 1.000, Incomum 2.000, Raro 4.000, Épico 6.000, Lendário 8.000, Mítico 10.000, Prismático 15.000 💎 (`AchievementService` `checkTitans`). [Tamanho](brainrots.md)
- 25/11/2026 (pedido do usuário): **Index de peixes** (`FishIndex`, 🎣, 10.000 💎): pescar cada peixe da [Peixaria](pesca.md) pelo menos uma vez. Conta o `data.FishLog` (o mesmo "Pescados: N" da aba Peixes do Index) (quantos de cada já pescou na vida), conferido no `EntryChanged` de FishLog e ao entrar (`AchievementService` `checkFish`). Ícones 🪙 → 🏅 (Toque de ouro) e 🪅 → 🎊 (Quebra-piñata): os antigos não existem na fonte de emoji do Roblox (`tools/emoji_check.py`).
- 26/11/2026 (pedido do usuário): 7 conquistas **Peixe Titã** (`FishTitanRarity`, 🐋): pescar um peixe daquela raridade em tamanho Titã (recorde `data.FishBest`, `FishConfig.isTitan`; `AchievementService` `checkFishTitans`). Comum 1.000, Incomum 2.000, Raro 3.500, Épico 5.000, Lendário 8.000, Mítico 15.000, Prismático 20.000 💎 (Mítico e Prismático do usuário). [Peixaria](pesca.md)
- 06/12/2026 (pedido do usuário): conquista SECRETA **Topo do vulcão** (`VolcanoTop`, 🌋, 7.500 💎): chegar na borda ou dentro da cratera do vulcão (a nordeste, no mar). Zona em `AchievementConfig.VolcanoTop` (centro do `MapConfig.Volcano`, raio 30 na horizontal, `HumanoidRootPart` acima de Y 138; medido no chão de verdade: cratera 142, borda 146 no raio 25, encosta 140 no 30 e 128 no 40). `AchievementService` `watchVolcano` confere todo jogador a cada segundo.

### Notas de atualização

Pedido do usuário em 24/11/2026. Ligada a Brainrot Fighter, [Telas do jogo](fluxo.md) e Log.

#### No jogo
- Jornal pequeno (desenho do usuário, 22/12/2026; antes era uma folha) na ponta do alto da direita, depois do contador do pedestal e do [Treino](pve.md) (uns metade do tamanho dos ícones do HUD). Mouse em cima: "Notas de atualização". Só aparece depois do tutorial.
- Clicar abre a janela: à esquerda os patches ("Patch N" + dia, o mais novo em cima), à direita o escolhido com dia, horário e as mudanças por seção.
- Sem nenhuma nota: "Nenhuma nota de atualização ainda".

#### Como escrever uma nota
- A cada commit que o usuário pedir: entrada nova em `Shared/Config/PatchNotesConfig.List`, Version = a última + 1 (começa no 1).
- Date/Time = hora do commit (Brasília). Title opcional.
- Seções, nesta ordem (24/12/2026, pedido do usuário; da versão 30 em diante): Novidades (sempre a primeira; as de brainrot no topo dela, brainrot novo é novidade), Mudanças em brainrots (só os que já existiam: buffs, nerfs, reworks, alterações e visual; menos correção), Mudanças gerais, Visuais, Diversos (24/12/2026, pedido do usuário: ajuste pequeno, como o tempo dos gestos dos brainrots parados), Correções. Dentro das duas seções de mudanças: primeiro todos os (REWORK), depois os (BUFF), depois os (NERF), depois o resto (sem etiqueta); sub-tópico fica com a linha dele. Em "Mudanças em brainrots" (24/12/2026, pedido do usuário): um subtítulo por brainrot (linha `# Nome` no `PatchNotesConfig`) e essa ordem vale dentro de cada um, sem repetir o nome nas linhas; o que vale para muitos fica no último, "Vários brainrots". Visual que estava errado e foi consertado (ex.: folha que brilhava com a luz) é Correção, nunca Visuais (24/12/2026, corrigido pelo usuário). **Nunca anunciar mudança nas próprias notas de atualização** (24/12/2026, pedido do usuário), e a mesma coisa nunca aparece em duas seções. Também existe O que aconteceu (essas ganham cor; outras ficam douradas).
- Linhas no formato do usuário: "coisa: antes >> depois (NERF)" ou "(BUFF)"; NERF fica vermelho, BUFF verde. Só o que o jogador sente, sem nome de código. "(REWORK)" (roxo, 28/11/2026) = a coisa mudou de jeito (raridade, efeito), com sub-tópicos do que mudou.
- Só o que o jogador já alcança (24/11/2026); cada linha se entende sozinha, com o nome inteiro da coisa; valor por raridade = sub-tópico por raridade (linha com dois espaços na frente, mostrada com "-" recuado).
- Título de seção sempre com borda preta, em qualquer cor (23/12/2026, pedido do usuário; antes só o de Correções tinha).

#### Patches
- Patch 1 (24/11/2026): "Inferno, Hexágono e Pesca", tudo desde o commit de 21/11/2026.
- Patch 2 (24/11/2026): "Titãs, Index e Blitz", tudo desde o Patch 1.

- Patch 31 (24/12/2026): visuais novos de seis brainrots, Cappuccino, Tralalero e Morbura, tudo desde a versão 30.
- Patch 32 (24/12/2026): troca dos ovos sem travada, botão Largar e correções, tudo desde a versão 31.

#### Código
- `Client/Controllers/PatchNotesController` (folha + janela), `Shared/Config/PatchNotesConfig` (lista), `Theme.HudIcons.PatchNotes` (imagem `assets/ui/hud/PatchNotes.png`; vazio = 📄), `DevToggle.PatchSize`.
- Bolinha vermelha (05/12/2026, pedido do usuário): `NotifyDot` (versão `NotifyHud`) na folha enquanto `data.PatchSeen` < `PatchNotesConfig.latest()`. Abrir a janela no patch mais novo manda `PatchNotesSeen` (`SettingsService` grava o mais novo) e a bolinha some até o próximo patch; patches antigos nunca avisam.
