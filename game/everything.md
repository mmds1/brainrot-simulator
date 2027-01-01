# Fluxo do jogo (visão geral)

> O que é o jogo, o caminho do jogador do 1º minuto ao fim, moedas, agenda global e onde fica cada coisa no mapa.

**Números atuais (JSON gerado do jogo):**
- [GameConfig](data/GameConfig.json) (1 KB)
- [EconomyConfig](data/EconomyConfig.json) (1 KB)
- [RarityConfig](data/RarityConfig.json) (1 KB)
- [TeleportConfig](data/TeleportConfig.json) (1 KB)
- [SettingsConfig](data/SettingsConfig.json) (3 KB)

## O que é o jogo

**Brainrot Fighter** é um jogo de Roblox de colecionar e lutar com os personagens da trend "Italian brainrot" (Tralalero
Tralala, Tung Tung Tung Sahur, Brr Brr Patapim...), em modelos de blocos low poly. Servidores de até 8 jogadores, cada um com
o seu terreno numa ilha italiana absurda. O jogador:

1. **Pega ovos** no campo de ovos do centro e abre na mochila → ganha **brainrots** (raridade, tamanho, talento e às vezes mutação sorteados).
2. **Expõe os brainrots nos pedestais** do terreno → eles geram **moedas por segundo** (vão para o **Cofre**) e **diamantes por minuto**.
3. **Fica mais forte**: nível (Aura das lutas), talento (academia), estrelas (fusão de cópias iguais), tamanho, mutações, artefatos e a árvore de skills.
4. **Luta**: time de 3 brainrots que segue o jogador; Torre (7 dificuldades), Super chefe, Abismo, Masmorra, PvP.
5. **Joga os eventos** que acontecem para todo mundo a cada 3 minutos (Coliseu e ilha) e ganha 💎, moedas e ovos raros.
6. **Rebirth** depois de completar o Inferno da Torre: volta parte do progresso em troca de bônus permanentes.

## Moedas e recursos

| Recurso | Ganha com | Gasta em |
|---|---|---|
| 💰 Moedas | brainrots nos pedestais (para o Cofre, coleta encostando nele), tralhas do Coliseu, eventos (% do limite do Cofre), peixes vendidos, Mina | liberar pedestais, Máquina de Vendas, Ovo de Ninho, coisas da casa |
| 💎 Diamantes | pedestais (cada brainrot exposto gasta os diamantes guardados nele, a tantos 💎/min pelo nível do pedestal), eventos, missões, conquistas, Index, Torre, Abismo | ovos do campo, evoluir pedestal, casa/academia, árvore de skills, fusão, caixas, cosméticos, Correio |
| Aura | inimigos derrotados na Torre e no Super chefe | vira nível do brainrot sozinha (máx. 200) |
| Estilhaços e chaves | Masmorra (Guardiões) | loja do Portal; chave abre o baú da masmorra (2 chaves a cada 3 h, até 6) |
| Fragmentos de mapa | expedições da Mina | abrem a profundidade seguinte |
| Troféus / elo | PvP | ranks e prêmios do PvP |
| Peixes, itens, artefatos, ovos guardados | pesca, caixas, baús, eventos | vender, usar, equipar, Correio |

Moedas e 💎 ganhos passam pelo **multiplicador de moedas** (skills, rebirths, itens).

## Agenda global (igual em todos os servidores)

Ciclo de 12 min, uma coisa a cada 3 minutos:

- minuto 0 e 6: a **Máquina de Vendas**, a **Loja de Caixas** e o **campo de ovos** trocam (rodada de 6 min);
- minuto 3 min: **evento do Coliseu** (Ovo Cósmico, Piñata, Rei da Colina, Chefão Patapim, Invasão OVNI, Arena de 4 times);
- minuto 9 min: **evento da ilha** (Bombardiro, Frigo Dourado, Caça aos Ovos, Balão da Fortuna, Vulcão, Hexágono, Caos).

O evento de cada ciclo é sorteado pelos pesos (`EventConfig.Rotation` / `IslandRotation`) e nunca repete um dos 2 anteriores.
Toda 10ª troca do campo é a **Hora do Rush** (ovos grandes) e cada troca tem chance de **Modo Blitz**. Detalhes em [Eventos](eventos.md) e [Ovos](ovos.md).

## O caminho do jogador

1. **Entrada**: nasce na praça (fonte), com a câmera alta. Até o 1º ovo, setas levam ao Ovo de Ninho.
2. **Tutorial** ([Metas](metas.md)): pegar um ovo no campo, levar para fora do canal, abrir, ir ao terreno, liberar o 1º pedestal (grátis),
   expor o brainrot, explicações (pedestal, evoluir, Cofre, talentos) e a 1ª skill. Prêmio: 15 💎 + 250 moedas.
   O HUD aparece aos poucos durante o tutorial.
3. **Começo**: pedestais + Cofre, campo de ovos, tralhas no Coliseu (até 4 na mão, levar ao terreno), missões em ordem, eventos.
   O céu acompanha a troca dos ovos do centro: tardinha, noite e amanhecer antes de cada troca (`Dia e noite`).
4. **Time**: com 3 brainrots libera a **Torre**; o time de 3 segue o jogador e luta em tudo.
5. **Meio**: academia (talento), fusão (estrelas), caixas de artefatos, Super chefe (aumenta o limite do Cofre para sempre), PvP, Masmorra,
   pesca, Correio (comprar libera depois do Difícil da Torre).
6. **Fim de ciclo**: completar o **Inferno** (7ª dificuldade) libera a **Mina**, o **Super chefe** e o **Abismo** (ranking semanal) e o **Rebirth** (até 15).
   Cada rebirth: +20% de Sorte, +1 💎/min por pedestal, +15% nos eventos e mais; o Inferno fica mais forte. Ver [Terreno](terreno.md).

## Onde fica cada coisa (mapa)

A ilha é redonda, cercada de montanhas e mar:

- **Centro**: campo de ovos (50 lugares de ovo), cercado por um **canal** com 4 pontes. Passar da linha do canal com o ovo = comprou.
- **Em volta do canal**: campo limpo de grama e a rua de fora; os **8 terrenos** (um por jogador) num arco.
- **Sul**: a **praça** (spawn, fonte, Máquina de Vendas, Correio, placar do PvP, lojinhas: Loja de Caixas e Loja de Cosméticos), a **Máquina de Fusão**,
  a vila no morro e, na ponta sul, o **Coliseu** (eventos e tralhas).
- **Norte**: a **Torre** inclinada de mármore (Torre, Super chefe, Abismo); à direita dela o **Portal da Masmorra**; atrás, na praia, o **píer de pesca** com a Peixaria.
- **Fora da ilha**: palco das lutas (no céu), a **Mina** (só a câmera vai), a ilha flutuante do Vulcão, a arena do Caos no mar a leste, os pisos do Hexágono no alto.
- **Mar aberto**: nadar longe da terra chama o **Tralalero do mar**, que persegue e joga o jogador de volta na praia.

Teleportes rápidos pelo HUD: Terreno, Praça, Ovos, Torre.

## Regras gerais

- Jogador: 100 de Vida (mais skills), anda 1,4x a velocidade padrão, pulo duplo. Jogadores não colidem entre si.
- Tacos de beisebol aparecem em eventos e no campo de ovos: derrubam (ragdoll) e fazem largar ovo/tralha.
- Anti-AFK: depois de 18 min parado o jogo reconecta no mesmo servidor.
- O servidor decide tudo (moedas, sorteios, lutas); cada luta é calculada inteira no servidor e mostrada na tela.
- Uma janela por vez; clicar fora fecha. Tudo funciona em PC e celular.

## Raridades

`Common` Comum · `Uncommon` Incomum · `Rare` Raro · `Epic` Épico · `Legendary` Lendário · `Mythic` Mítico · `Secret` **Prismático** (arco-íris).
Todo sorteio por raridade tem uma chance pequenina das raridades acima da melhor. A **Sorte** aumenta as raras ([Ovos](ovos.md)).

## Tópicos

- [Brainrots](brainrots.md) · [Ovos e Sorte](ovos.md) · [Terreno e economia](terreno.md) · [Combate](combate.md) ·
  [Torre/Masmorra/Abismo](pve.md) · [PvP](pvp.md) · [Eventos](eventos.md) · [Lojas](lojas.md) · [Pesca](pesca.md) ·
  [Mina](mina.md) · [Tutorial, missões e conquistas](metas.md)

As telas e botões do jogo e as Configurações estão descritas nas notas abaixo.


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Telas do jogo

Todas as telas usam `Client/UI/Theme` (cores e fonte) e `Client/UI/Responsive`: a referência é 1280x720 e um UIScale ajusta para PC e celular. Ver Conceitos de Roblox.

#### Coluna da esquerda
- Ícone **Skills** (`HudIcon`, 09/11/2026; antes "🌟 Skills") embaixo do Index, abre a [Árvore de skills](terreno.md). Engrenagem de opções com o desenho novo do usuário (`assets/ui/hud/Opcoes.png`).
- Ícone **Index** na esquerda (`HudIcon`, 09/11/2026; antes "📖 Índice"): `InventoryController` (o botão "🥚 Ovos" saiu em 09/11/2026; os ovos ficam na aba da mochila). O ícone **Brainrots** (a aba Brainrots) fica na **direita** da tela, um pouco acima do meio (05/11/2026); desde 09/11/2026 é um ícone com texto (`Client/UI/HudIcon`, mesma animação do botão Praça), logo abaixo dos Artefatos.
  - **Prêmio por raridade completa** (13/11/2026, pedido do usuário; `Config/IndexConfig`, `Server/Services/IndexService`, remote `ClaimIndexReward`, dado `IndexClaimed`): botão pixel à direita do nome de cada raridade no Index com "N Diamantes" (cinza = falta descobrir; clicar avisa "Descubra todos os ...: 8/10"). Completou: fica verde com bolinha (versão marrom) e o ícone Index ganha a bolinha de borda preta; clicar paga uma vez só e vira "Recebido" em azul (`Theme.Pixel.Tints.Blue`). Comum 600, Incomum 1.000, Raro 1.500, Épico 2.000, Lendário 2.500, Mítico 3.000, Prismático 6.000. Tinta nova `Theme.Pixel.Tints.Gray`.
- **PvP** (ícone dos tacos cruzados do usuário, `Theme.HudIcons.PvP`, desde 10/11/2026; antes o botão "🏆 Arena"): `ArenaController` (a Arena Ranqueada; nos textos agora é "PvP", porque "Arena" é o evento do Coliseu). Perto dele, **🌟 Skills** abre a [Árvore de skills](terreno.md).
  - **Prêmios de elo** (13/11/2026, pedido do usuário): moedas das divisões II e I no triplo (`ArenaConfig.DivisionCoinSeconds`, 180 a 1.350 s de renda; eram 60 a 450) e diamantes ao chegar no rank: Prata 100, Ouro 250, Platina 500, Diamante 1.000 💎 (`Prize.Diamonds`, junto com o ovo). PvP zerado no mesmo dia: lojas `ArenaDefense_v2`, `ArenaInbox_v2`, `ArenaPool_v2_`, `ArenaTop_v2_` (troféus vão junto com o save).
  - **Ordem da defesa** (13/11/2026, pedido do usuário): os 3 cartões do time na janela do PvP são arrastáveis; soltar um em cima de outro troca os dois (`SetTeamOrder`, a mesma ordem do time e da Torre) e 1,5 s depois salva a defesa sem aviso (`ArenaSaveDefense`). O 1º tem a etiqueta "🛡️ FRENTE" (apanha primeiro: o tanque vai ali). Cópia do cartão segue o mouse/dedo, alvo com borda azul (`Drag` no `ArenaController`).
- **TELEPORTES** (`TeleportButtonsController` → `TeleportService`), em grade de 2 colunas:
  - "🏠 Terreno" leva para o meio do próprio terreno; só aparece depois do **primeiro ovo comprado** (`Shared/Brainrot/FirstEgg`, 09/11/2026), e a partir daí o jogador sempre nasce lá dentro (`TeleportService`). Sem nenhum botão, o "TELEPORTES" some;
  - "🥚 Ovos" só aparece depois de comprado na [Árvore de skills](terreno.md);
  - não funcionam durante uma luta nem **com tralha na mão**, e têm 3 s de espera (`TeleportConfig`).

#### Embaixo, no meio
- **🗑️ Largar**: só aparece com tralha na mão e apaga as tralhas (`JunkDropController`). Ver [Tralhas e Octógono](eventos.md).
- **Praça** (09/11/2026, pedido do usuário; `PlazaButtonController`): ícone da fonte com contorno grosso, leva para o ponto de spawn, virado para a fonte (`TeleportToPlaza`). Substituiu o "⛲ Plaza" da lista de teleportes. Mouse em cima = 110%, apertado = 70%, soltar volta. A área de clique fica parada e só o `Body` por dentro muda de tamanho. Some na luta, na arquibancada da Arena e com tralha na mão (dá lugar ao "Largar"); sobe quando o jogador tem ferramenta, para não cobrir a barra de itens do Roblox. Imagem: `assets/ui/hud/Praca.png`, feita de `original/fonte.png` por `tools/paint_hud_icon.py`; ids em `Theme.HudIcons`, pré-carregados. Desenho que já tem contorno e vem com franja clara (o do Inventário): `--border 0 --clean-edge 5`.
- **Ícone da Torre** (25/12/2026, desenho do usuário): torre de castelo com bandeira vermelha, contorno na grossura dos outros ícones; a inclinada de antes fica em `assets/ui/hud/original/25-12`. Fileira de baixo (Terreno, Praça, Coliseu, Torre): o vão é medido de beirada a beirada dos desenhos (`Art` no `PlazaButtonController`), 16 px em todos; no meio da tela fica sempre o ícone central (ou o par central, com número par), não o meio da fileira; imagem trocada = medir de novo.
- **Coliseu** (24/12/2026, pedido do usuário; `PlazaButtonController`): ícone à esquerda da Torre, só com evento do Coliseu: aparece com o cartão, 1 minuto antes, e some quando o evento acaba (`Shared/Events/ColiseuEvent`; evento da ilha não conta). Contorno prismático (arco-íris girando em volta, 25/12/2026, pedido do usuário; era verde) com brilho branco largo passando a cada 0,7 s e "EVENTO EM 50" verde em cima, contando os segundos que faltam (só "EVENTO" depois que começa; a **Praça** ganha o mesmo efeito em todo o preto do desenho (desenho recortado por cima do arco-íris, `tools/cut_black.py`) e a mesma contagem do anúncio até o começo dos eventos com área nela, `Shared/Events/PlazaZone`, 25/12/2026), com brilho verde claro largo na diagonal a cada 1,6 s (`Client/UI/EventIconFx`). Clicar leva para a porta norte do Coliseu (`TeleportToColiseu`, `TeleportConfig.ColiseuDistance`). Só depois do tutorial. Contorno verde e máscara do brilho: `tools/recolor_border.py`. O botão Largar sobe mais um pouco com o "EVENTO" à vista (`BottomBar.set`, 3º valor).
- **Casa** (24/12/2026, pedido do usuário; `HomeHudController`): ícone na coluna da direita, embaixo do Inventário; a Mina desceu um lugar. Abre e fecha o Menu da Casa. Sem bolinha de notificação.

#### No mundo: lugares da vitrine
- No seu terreno, passar o mouse num lugar deixa ele branco, e o clique abre o menu dos brainrots para expor ali (`ShowcaseSlotController`, ver [Cofre e vitrine](terreno.md)).

#### HUD (canto de cima à esquerda)
- Moedas, e embaixo os chips: **💎 diamantes** (a cada ganho sobe um "+N" que some em 0.75 s), ⚔️ Poder, 💰 multiplicador, 🍀 Sorte, 🎒 tralhas.
- **Canto de cima à esquerda** (22/12/2026, desenho do usuário; `CurrencyHudController`, medidas em `Theme.Hud.Money`): só ícone + número branco com contorno, sem fundo nem borda, em 3 colunas: moedas/diamantes/chaves, Poder/multiplicador/Sorte; embaixo o olho e, com tralha na mão, a fileira das tralhas à direita dele (desde 23/12/2026, pedido do usuário, com imagens no lugar dos emojis: sacos de lixo `Theme.HudIcons.Junk`, `assets/ui/hud/Tralhas.png`, e a mesma moeda e o mesmo diamante das colunas; 30% maior no mesmo dia e depois 20% menor, ícones e números juntos, pedidos do usuário; no celular os ícones do HUD são uns 20% menores e mais juntos, `HudIcon` SCALE 0,52 e `Gap` 10, `LeftShift` 5, para a coluna caber entre o olho e a borda de baixo). Ícones do usuário em `assets/ui/hud` (Moeda, Diamante, Chave, Poder, Multiplicador, Sorte, Olho), ids em `Theme.HudIcons` (vazio = emoji).
- **Borda dos ícones das colunas** (23/12/2026, pedido do usuário): Skills, Index, Conquistas e Mina com a grossura da do PvP (uns 26 px na imagem de 512; o Index leva 21 porque aparece 25% maior). Imagens de 544, caixa × `Theme.Hud.ThickIconScale`. Ícone novo da coluna segue essa grossura.
- **Balão de dica dos ícones** (23/12/2026, pedido do usuário): caixa cinza-escura de canto redondo igual à do olho, sem borda e sem setinha (`Theme.Tip`). Vale em todo balão do `HoverTip` (o jogo inteiro) e nos do multiplicador, da Sorte e dos buffs; a cor passada pinta só a letra.
- **Olho** (22/12/2026): abre um balão escuro só com três ícones, lado a lado (o 3º, a SUA aura, é de 24/12/2026, pedido do usuário: some para todos, a trilha fica, salvo em `data.AuraHidden`, remote `SetAuraHidden`; 🔥 até ter desenho, `Theme.HudIcons.AuraShown`/`AuraHidden`; o balão do olho diz "Ocultar visuais"); o texto só no balão flutuante do mouse/toque ("Ocultar seus brainrots para todos" e "Ocultar todos os brainrots de pedestal", 24/12/2026, pedido do usuário): crocodilo (o time some para todos) e casinha (pedestais e academia de TODOS os terrenos desde 23/12/2026, pedido do usuário; era só o seu; só na sua tela, não é salvo; os textos dos pedestais continuam e descem para perto do pedestal, 24/12/2026). Clicar troca o ícone pelo riscado (escondido) e vice-versa. Balão de 146 x 54, ícones de 42 (eram 60, balão 142 x 76; 30% menores a pedido do usuário; antes 354 x 109, com chavinhas e texto). Imagens `assets/ui/hud/Ocultar*.png`, ids em `Theme.HudIcons` (vazio = emoji); clicar fora fecha. Antes (16/11/2026) eram dois botões redondos.
- **Olho** do lado direito das moedas (16/11/2026, pedido do usuário; emoji 👁️/🙈 por enquanto): esconde o seu time que segue para todos os jogadores, você também. Remote `SetTeamHidden` (TeamService) → dado `TeamHidden` (fica salvo) + atributo `TeamHidden` no Player, que o `FollowController` respeita. O "+N" das moedas saiu um pouco mais para a direita, depois do olho. De 18 a 20/11/2026 escondia só na tela do dono; desde 20/11/2026 (pedido do usuário) volta a esconder para todos, inclusive para quem entra no servidor depois.

#### Canto de cima à direita
- **Alto da direita** (22/12/2026, desenho do usuário), da esquerda para a direita: contador do pedestal, [Treino](pve.md) (boneco) e [Notas de atualização](metas.md) (jornal); medidas em `Client/UI/DevToggle`.
- **Contador do pedestal, "3/5"** (ícone do Tralalero e da Ballerina nos pedestais, `Theme.HudIcons.Pedestals`, `assets/ui/hud/Pedestais.png`; número branco com contorno, sem fundo, **vermelho enquanto sobra pedestal liberado vazio**): quantos brainrots estão expostos na vitrine, gerando moedas, de quantos lugares liberados (`ShowcaseCountController`, 05/11/2026). Antes ficava dentro da mochila, junto com o contador do time, que saiu de vez.

#### Mochila (cartões)
- Os brainrots **do time ficam na seção "Equipados"**, no topo da lista, com título e cartões centralizados, e separada do resto por uma linha, na ordem do time (09/11/2026). A seção só aparece com alguém equipado; quando ela surge, a lista volta ao topo. O filtro vale para o resto. Eles levam o **selo do time**: um quadradinho laranja com borda branca e a ⚔️, no canto de cima à esquerda (`TeamBadge`). O 🏠 e o 🔒 ficam ao lado dele.
- Selo de estrela sem "mixel" (`Client/UI/StarBadge`): cada desenho tem o seu tamanho (`BrainrotConfig.StarIconSizes`), com o mesmo tamanho de pixel nos três e um número inteiro de pixels da tela por pixel do desenho.
- No alto ficam os dois botões **Expor melhores 💎 / 💰** (07/11/2026) e o **filtro**: "Filtrar por" escrito do lado e um botão que cicla Poder (padrão) → Nível → Estrela → A-Z (10/11/2026). Empates seguem o Poder.
- **Bolinha vermelha** (10/11/2026, `Client/UI/NotifyDot`): chegou brainrot, ovo, item ou artefato e a aba não estava aberta → bolinha na aba e outra no ícone Inventário (mochila do usuário desde 24/12/2026); some ao abrir a aba. Só na sessão. **Ovos** (22/12/2026, pedido do usuário): o ícone "Ovos" do HUD saiu (a Mina subiu para o lugar dele); ovo novo acende o Inventário e a aba Ovos até ela ser aberta, e a aba Ovos dá uma tremida leve, única, toda vez que a mochila abre com ovo não visto (`Notify.nudgeEggs`). **Duas bolinhas** (12/11/2026, pedido do usuário): a de borda marrom (`Notify`) dentro dos menus; a de borda preta (`NotifyHud`, `assets/ui/hud/NotificacaoHud.png`) nos ícones do HUD de contorno preto (Inventário, Index, Terreno).
- **Abas na direita** (10/11/2026, pedido do usuário): marcadores saindo da borda da janela (tela própria `InventoryTabs`): Brainrots, Ovos, Itens e Artefatos. A de Artefatos fecha a mochila e abre a janela dos artefatos no modo de ver (mesmo lugar e tamanho), com as abas do lado. As abas têm 196x44 (maior passa por cima do ícone Inventário) e só o nome, letra 22 com contorno; só UMA fica creme (escolhida, letra branca). A contagem fica no começo do cabeçalho da janela ("Brainrots 3/150", "Ovos 2", "Itens 0"; vermelho com a mochila cheia) e "Artefatos N" no título da janela dos artefatos. O ícone da direita da tela agora se chama **Inventário**; o ícone de Artefatos saiu.
- Os brainrots do time mostram o botão **"tirar"** o tempo todo, sem precisar clicar neles (07/11/2026); o "equipar" só aparece no escolhido. O "i" mostra também **💨 Esquiva** e **🌵 Espinhos**.
- O botão "Melhor time" saiu da mochila (05/11/2026). O remote `EquipBest` continua, porque a Torre usa.
- O cartão escolhido ganha o contorno azul e, embaixo, o botão **equipar**, que põe no time. Se o brainrot já está no time, o botão vira **tirar**. Remote `EquipBrainrot`.
- Quem tem estrela mostra o selo de 1, 2 ou 3 estrelas no canto de cima à direita (`StarBadge`, 16x15 px, imagens em `assets/ui/stars`). No detalhe (o modelo grande), o mesmo selo fica no canto de cima à esquerda, com 3 px de tela por pixel do desenho e balão no mouse: "+25% nos stats" e "Habilidade do brainrot 50% mais forte" (números pelas estrelas: `StarBonus` e `PassivePower.factor`; 13/11/2026).

#### Mochila (detalhe de um brainrot)
- Botão **"i"** no canto do modelo 3D: abre, à esquerda dele, uma janelinha com todos os stats (Vida, Dano, Velocidade, 🎯 Crítico, 🦇 Roubo de vida, 🧱 Redução de dano). Passar o mouse em cada um mostra o balão das fontes, por exemplo "10% base + 5% de skills". A habilidade do brainrot e a [Árvore de skills](terreno.md) contam juntas como "skills".
- A janela ficou mais alta (940x660). A ordem é: stats, diamantes, e depois a habilidade (✨). Os balões de dica flutuam numa tela própria (`InventoryTip`) e podem passar das bordas da janela.
- **💎 Diamantes atual/máximo** com uma barra azul-clara, e o aviso de quanto gera exposto (ou "sem diamantes").
- Os stats vêm com o balão da base e a barra azul de talento (ver [Talentos e stats](brainrots.md)).
- O modelo 3D giratório do detalhe é reaproveitado (`detailModel`, 09/11/2026): quando os dados do brainrot escolhido mudam, só os textos e botões são refeitos. Antes o modelo inteiro era remontado a cada mudança (medido: a cada 2,5 s com a mochila parada), e o giro voltava do começo.
- Segurar o clique (ou o dedo) no modelo do detalhe para o giro no lugar; arrastar para os lados roda; soltar volta a girar de onde parou (09/11/2026, pedido do usuário; `Viewport.spin(frame, graus, true)`). Vale no detalhe do brainrot, no Índice e nos ovos.
- Giro liso com muitos cartões (09/11/2026): o 3D dos cartões só fica ligado na parte à vista da lista (`cullCardViews`, a cada quadro com a mochila aberta), os cartões perdem os `Texture` das faces viradas para trás (`dropHiddenFaces`, em todo `Static`) e o `Viewport.spin` gira a câmera e a luz em vez das peças. Motivo: num teste com 82 cartões, o jogo ficava a 60 FPS, mas o giro só ficou liso com os cartões escondidos.
- Ações: levar no time, pôr na frente do time, expor no terreno, travar e vender. Subir estrela **não** fica mais aqui (ver [Estrelas e fusão](brainrots.md)).
- Atalhos para testes:
  - `PlayerGui.Inventory:SetAttribute("SelectBrainrot", id)`
  - `PlayerGui.Inventory:SetAttribute("OpenTab", "Eggs")`

#### No mundo
- `PlotOwnerController`: a foto redonda do avatar e "Terreno de <nick>" (ou o nome que o dono escolheu) em cima de cada terreno com dono. Nome 25% maior desde 12/11/2026.
- "SEU TERRENO" é a seta do `PlotController` (30 studs acima, 21x9; foto e nome do dono a 46, tudo 1,5x desde 28/11/2026). Os prompts com o atributo `OwnerOnly` somem nos terrenos dos outros.
- `JunkGuideController`: as setas no chão quando o jogador carrega tralha.
- `VaultController`: os estágios e as animações do Cofre (ver [Cofre e vitrine](terreno.md)).

#### Cartões dos eventos (no alto, no meio)
- 17/11/2026, desenho do usuário no print do celular: a coluna saiu do canto de baixo à direita e foi para o alto da tela, no meio. O cartão **desce de cima** (passa um pouco, volta e balança) e sai subindo. Os avisos (`Toast`) ficam logo abaixo dos cartões (`Toast.avoidFrom("EventCards", ...)`). A coluna encolhe se passar de 42% da altura da tela (`MAX_HEIGHT_SHARE`; o encolher pelo ícone "Ovos" saiu). O que as linhas de baixo dizem de "direita", "150 px do celular" e "FitEggs" ficou velho.
- 06/11/2026, pedido do usuário: no lugar da faixa no alto (`TopStack`) e das mensagens no meio da tela. `Client/UI/EventCard`.
- Um cartão por evento (410 de largura desde 14/11/2026, era 330: texto mais para o lado, menos alto), numa coluna que cresce para cima: Octógono (`EventController`, ordem 1) e Bombardiro (`AirdropController`, ordem 2).
- Entra de fora da tela pela direita: vem inclinado, passa um pouco do lugar e volta (Back = freada), balança até parar; o ícone dá um pulinho. Sai pela direita.
- Por dentro: linha pequena ("EVENTO DO OCTÓGONO · EM BREVE"), nome, objetivo, linha que pisca 3 s (`Flash`), barra de Vida do chefão, cronômetro + linha do tempo e um botão.
- Octógono: aparece no aviso (1 min antes); faltando 30 s balança de novo (`Nudge`); contagem 10…1 pula no cronômetro (`Pop`); "🔥 VALENDO!"; ovo, `EventHud` e a barra do Patapim ficam dentro; no fim os prêmios, com "🥚 Abrir agora". Embaixo, uma barra que desce de verde a vermelho: quando acaba, o cartão sai (8 s; quem ganhou 12 s, `WIN_HOLD`). Quem ganhou um ovo vê "🏆 VOCÊ GANHOU!" e só "Você recebeu um ovo cósmico".
- Avisos do evento (marco da Piñata, choque do ovo, ovo pulou, nocaute) viram a linha `Flash`. No meio da tela (`Toast`) só o que é com você: golpe do chefão, roubou/perdeu o ovo, o ovo pulou para você, tacada.
- Somem durante a luta (tela "Battle"). No celular ficam 150 px acima da borda (botão de pular).
- **Evento valendo = "AGORA"** (14/11/2026, desenho do usuário): `Live = true` no `Set` deixa o cartão verde-água (`LIVE_BG`; cores do print do usuário em 14/11/2026), a linha pequena verde clara, a barrinha e a linha do tempo verde forte (`LIVE_ACCENT`) e o texto branco com contorno; "AGORA" em arco sai do canto de cima à esquerda (letras de 38 px numa volta de círculo, `ARC_*`; pulam uma a uma e depois ondulam) e o contorno pulsa verde. Ao virar valendo com o cartão à vista: clarão branco e balanço; o tamanho não anima. Coluna (`FitEggs`) sem animação e, com os mesmos cartões na tela, só encolhe; cresce de volta só quando um cartão sai (a linha "🔥 VALENDO!" de 3 s fazia o cartão crescer sozinho depois; pedido do usuário). O espaço do arco (`LiveRoom`) do cartão de cima não entra na conta (o arco fica à esquerda, o "Ovos" à direita). O encolher por causa do ícone Ovos (`FitEggs`) agora vai devagar (`FIT_SPEED`, todo quadro) e ignora diferenças pequenas (`FIT_DEADBAND`): antes pulava a cada 0,2 s e o cartão parecia crescer e encolher ao entrar/sair. O cartão ganha 46 px de espaço em cima (`LIVE_ROOM`) para o arco não cobrir o de cima. Valendo: Coliseu e eventos da ilha no "VALENDO" (`EventController`); Bombardiro do "CHEGOU" até a caixa no chão (`AirdropController`).

#### Tamanho das janelas (23/12/2026)
- Pedido do usuário, com dois prints: em 1080p as janelas (Fusão, lojas, Correio...) ocupavam a tela inteira, cortavam as abas e tapavam o dinheiro do canto de cima; no monitor grande dele (1440p) estavam no tamanho certo. Causa: a escala para em 1,6, então só em tela grande a janela ficava com folga.
- `Responsive.attachWindow(janela, { Left, Right, Top, Bottom }?)`: a janela ocupa a mesma parte da tela do print dele em qualquer monitor (`WindowFit.Share` 0,845), cabe inteira com as abas e nunca fica por cima do dinheiro: desce até ficar embaixo dele ou vai um pouco para a direita, o que deixar a janela maior. Contas em `Client/UI/WindowFit`. **Janela nova usa sempre este**, nunca o `attach`.
- Usam: Fusão, Máquina de Vendas, Loja de Caixas, Cosméticos, Peixaria, Correio, Torre, PvP, Duelo, Skills, Masmorra, Casa/academia, pedestal, Conquistas, Configurações, notas de atualização, Mina, Tabela de brainrots e o ganho offline.
- Mochila e Artefatos: também não tapam o dinheiro (`Responsive.attachInventory`; o painel lateral dos pedestais saiu em 25/12/2026).
- **Mesma disposição em todo monitor** (27/12/2026, pedido do usuário): o dinheiro usa a escala das janelas (`Responsive.attachLikeWindows`), não a do HUD; antes ele empurrava a mochila para baixo em 1080p. Em 4K as janelas e o dinheiro também crescem (`WindowFit.MaxScale`).
- Largura do dinheiro: `Theme.Hud.Money.Width`. Conferir: `lune run tools/ui/window_check` (13 telas, do celular ao 4K).

#### HUD no celular (17/11/2026)
- Print do usuário no celular: ícones espalhados e "Conquistas" passando por cima do contador de pedestais. Causa: o `Responsive.attach` encolhia os ícones, mas a distância até a borda e até o meio da tela continuava em pixels do PC. Agora a posição usa `Responsive.attachAt` (os pixels da posição também encolhem).
- `Theme.Hud`: `LeftEdge` (Index, Skills, PvP, teleportes, dinheiro), `RightEdge` (Conquistas, Inventário, Mina), `InventoryBottom`/`HomeTop` (coluna da direita: Conquistas, Inventário, Casa, Mina).
- **Coluna da direita no meio da tela** (22/12/2026, pedido do usuário): `RightAnchorY` 0,5, 4 ícones com `HudIcon.Gap` (16) de folga, na mesma linha de Missões/Index/Skills/PvP. Celular: 50 acima do meio (botão de pular). Cartão de evento do PC à esquerda dela (`EventCard` `PC_MARGIN`), sem encolher por causa dos ícones.
- Botões de expor do terreno (`PlotShowcaseButtonsController`) à direita do ícone Skills, centrados na altura dele (antes acima do Index, atrás do HUD de moedas no celular).
- Chão branco no celular (17/11/2026; voltou ao reentrar): só o Terrain, as peças com as mesmas texturas estavam normais. `Client/Controllers/TerrainTextureController` baixa as texturas das variantes com `Override` (tenta de novo se falhar), confere se cada material do Terrain aponta para a variante e tem a cor do `TerrainColor`, troca a variante por nada e de volta depois de baixar (redesenha) e confere de novo a cada 20 s.
- Teleportes de baixo (Terreno, Praça, Torre) a 8 px da borda (era 28). Engrenagem no cantinho de baixo à direita também no celular (cabe embaixo do botão de pular).

#### Configurações (engrenagem no canto de baixo à direita)
- 06/11/2026, pedido do usuário. `Client/SettingsController`, opções e créditos em `Shared/Config/SettingsConfig`.
- Botão: engrenagem azul do usuário desde 24/12/2026 (`assets/ui/hud/Opcoes.png`, id em `SettingsConfig.GearImage`); antes, em pixel art (`assets/ui/settings/Gear.png`, ampliada 16x, enviada em 06/11/2026 com o OK do usuário: `SettingsConfig.GearImage` = rbxassetid://130844247198282; sem id aparece "⚙️"). Gira um pouco no mouse e ao clicar. Os cartões dos eventos ficam logo acima dela.
- Janela no meio da tela: título "Configurações" com a engrenagem grande saindo pelo canto, botão vermelho de fechar, seção **ÁUDIO** com barras de **Música** e **Sons** (arrastar muda na hora, soltar salva: remote `SetSetting` → `SettingsService`, campo `Settings` dos dados). No fim da lista, **📜 Créditos** abre a página dos créditos ("⬅ Voltar").
- Volume = `SoundGroup` "Music" e "Sounds" em `SoundService` (criados pelo `default.project.json`). **Todo som novo tem que ir num desses grupos** (`Sound.SoundGroup`), senão a barra não mexe nele. Hoje o jogo ainda não tem nenhum som.
- Some durante a luta. No celular fica acima do botão de pular. Atalho: `PlayerGui.Settings:SetAttribute("Open", true)`.

#### Balões e janelinhas
- Nunca saem da tela do jogo: `Client/UI/KeepOnScreen.fit` empurra para dentro (balões da mochila, janela de stats, balão dos ícones de status da luta).

#### Tela preta de entrada (09/11/2026)
- `src/first/LoadingScreen.client.luau` (roda em `ReplicatedFirst`, antes de todo o resto, por isso não usa `Shared` nem `Theme`; tempos no topo do arquivo).
- Tudo preto com "Carregando" no centro e pontinhos em ciclo a cada 0,3 s (`.`, `..`, `...`, `.`). Com tudo carregado aparece embaixo, no centro, "aperte qualquer tecla para continuar"; a partir daí tecla, clique, toque ou controle fecha, e 2,5 s depois ela fecha sozinha. Todo texto branco.
- **Só sai com tudo pronto** (30/12/2026, pedido do usuário; antes era tempo fixo, 7,5 s e 10 s): `LoadingGateController` espera Configurações salvas, primeira música baixada, personagem com a aparência, toda textura e malha a até 400 studs e tudo quieto por 1,5 s (fila de download, peças chegando, memória de textura); aí põe `LoadingReady`. Números em `GameConfig.Loading`.
- O chão (`MaterialVariant`) não tem aviso de pronto no Roblox: ele entra na conta pela fila de download e pela memória de textura paradas.
- Ninguém fica preso: 30 s sem nenhum avanço libera, e a espera por tudo quieto soma no máximo 45 s; textura que falha duas vezes não segura.
- A música só toca depois da tela e com as Configurações salvas valendo (`SettingsReady`). As texturas dos cartões da mochila baixam depois da tela.
- Cobre a tela inteira, com a barra do Roblox escondida (`TopbarEnabled`) enquanto ela estiver aberta. O 3D continua rodando atrás: é o tempo de as luzes acenderem sem o jogador ver.

#### Largar tralha (09/11/2026)
- Botão "Largar [CTRL]" embaixo no meio, só com tralha ou ovo na mão (`JunkDropController`); Ctrl (esquerdo ou direito) faz o mesmo, menos digitando no chat (13/11/2026; era Shift).
- Fica sempre em cima dos ícones Terreno/Praça/Torre e sobe junto com eles quando chega um taco (24/12/2026, bug do usuário: ficava atrás dos ícones). A altura vem do `Client/UI/BottomBar`: peça nova no centro de baixo usa `BottomBar.top()`, nunca um número fixo.

#### Câmera de boas-vindas (09/11/2026, print do usuário)
- `Client/IntroCameraController`: quem entra sem nunca ter comprado ovo (nenhum brainrot, nenhum ovo na mochila, `Statistics.EggsOpened` 0) começa com a câmera alta e longe, atrás do personagem, mostrando a praça e a fonte. Só no primeiro personagem da sessão; depois é a câmera de sempre.
- Depois do primeiro ovo o jogador nasce no terreno e a câmera fica no meio-termo: `GameConfig.PlotCamera` (28 studs, 22°), a cada vez que nasce lá (o servidor marca o personagem com `SpawnedAtPlot`).
- Números em `GameConfig.IntroCamera`, tirados da câmera do usuário no Play: desde 12/11/2026 `Distance` 33,2, `Pitch` 32,9°, `Yaw` −22 (girada 22° para a direita; era 53 / 31° / 0). O personagem nasce virado como o `SpawnLocation` (Mapa - Studio e Git), então a câmera sai dele.

#### Imagens pré-carregadas (09/11/2026)
- `Client/Controllers/ImagePreloadController` baixa as imagens ao iniciar o jogo, sem travar, para a janela não abrir bugada na 1ª vez (Conceitos de Roblox).
- **Imagens de tela** (hoje 15, ~4 MB): baixadas e mantidas num `ImageCache` de etiquetas 2x2 quase invisíveis, sempre na tela.
- **Texturas 3D dos cartões** (brainrots e ovos): só baixadas. Manter todas na tela gastaria centenas de MB no celular.
- A lista sai sozinha de `SCREEN_SOURCES` (`Theme.Pixel`, `ArtifactConfig.Images`, `StarIcons`, `StatusConfig`, `LuckConfig`, `SettingsConfig`). Imagem de tela em tabela nova: acrescentar lá.
- O Output mostra `[BF][C][ImagePreload]` com quantas ficaram prontas, o tempo e o que não carregou.
- As luzes do mapa ficam de fora: os 179 Neon, 50 `PointLight` e 13 `Fire` não têm arquivo para baixar. O único brilho com imagem é o raio do Ovo Trovão (`EggConfig.FxTextures.Bolts`), que entra na 2ª leva.

- Fica por cima do botão Inventário e das telas (`DisplayOrder` 38).
- Botões de fundo branco usam a letra padrão: branca com contorno escuro (09/11/2026, pedido do usuário; antes a letra era escura).

#### Avisos rápidos
- Visual dos avisos (22/12/2026, pedido do usuário): sem borda (nem cor por tipo), fundo 70% opaco com as pontas dos lados sumindo.
- `Client/UI/Toast`, ou `Net.fire("Notify", ...)` no servidor. Exemplos: "Mochila cheia!" e "As raízes te prenderam!".
- Ficam **abaixo** da coluna dos eventos (`TOP_OFFSET` 165, que escala junto) e **por cima de tudo** (`DisplayOrder` 200).

#### Avisos dos jogadores (23/12/2026)
- Pedido do usuário: o que os outros ganham saiu do alto da tela e foi para o canto de **baixo à esquerda**, em cima dos buffs, com o popup do "Andar derrotado" da masmorra (entra da esquerda para a direita). `Client/UI/PlayerFeed`; no servidor, `Net.announcePlayer(texto, exceto?)`.
- Até **3** ao mesmo tempo, um em cima do outro: o novo entra embaixo e empurra os outros; no 4º o mais antigo sai na hora, se já ficou 1,8 s (senão o novo espera: abrir vários ovos juntos não perde aviso). Cada um fica **10,8 s** (24/12/2026, pedido do usuário; era 5,4 s).
- O que vai para lá: Prismático e Baú Premium pescados, Torre (Pesadelo e Inferno), Super chefe, rank do PvP, Rebirth, **todo Prismático ou Arco-íris que sai de um ovo** (`EggConfig.Announce`, 23/12/2026, pedido do usuário; o Cósmico avisa também o Mítico; o jogado fora pelo filtro não avisa; ovo e Lixeira: todos veem juntos, assim que o nome do brainrot aparece na tela de quem abriu (24/12/2026, pedido do usuário; era só ao fechar), `EggService:AnnounceAfterHatch` + remote `HatchShown`), brainrot achado na Lixeira e caixa aberta do Bombardiro. Avisos do jogo (ovo mutado, Hora do Rush, blitz, tralha rara no Coliseu) continuam no alto.
- Aparece também na luta, na Arena e abrindo ovo (`KEEP_GUIS`); na luta sobe para cima da linha do tempo dos turnos. Quem está no tutorial não vê. Não segura clique.
- **Balão pequeno** (23/12/2026, print do usuário: "tá muito grande"): letra 14 (era 24), no máximo **2 linhas** (texto comprido alarga a caixa), fundo dos avisos do alto (`Toast`) esfumaçado **só na direita**. Fundo dos dois **preto** (`Theme.Colors.Black`).
- **Preto só em 4 lugares** (23/12/2026, pedido do usuário): `Theme.Colors.Black` nos avisos do alto (`Toast`) e do lado (`PlayerFeed`), na foto do terreno (`AvatarBorder`) e na linha do tempo da luta. Janela, mochila, cartão de evento e painel (iscas da pesca, missões, academia, mina) ficam no roxo escuro de sempre (`Panel`/`Background`): eu tinha pintado tudo de preto e ele mandou voltar. Os 3 avisos do lado cabem entre os buffs e o ícone PvP: em tela baixa a pilha encolhe (`measure`; letra nunca menor que 10 px) e no celular aparece um de cada vez, os outros esperam.

#### Contorno de foco
- O cartão escolhido (na mochila, no Índice, nos Ovos e na Máquina de Fusão) e o quadro que a lista da fusão está preenchendo ganham o contorno **azul** `Theme.Colors.Select`, no lugar da cor da raridade.

#### Buffs (06/11/2026)
- O chip "🍀 +X%" do alto saiu do `CurrencyHudController`.
- Dados: atributo `Buffs` (JSON) do `LuckService`; tipos em `LuckConfig.Kinds` (nome, `Image`/`Emoji`, descrição).
- Mochila (06/11/2026): saiu o botão "⬆️ Pôr na frente do time" (a formação é escolhida no palco antes da luta); a descrição da habilidade cresce com o texto (`AutomaticSize`), não corta mais.
- Mochila (06/11/2026, pedido do usuário): sem a moldura da cor da raridade nos cartões (a raridade só pinta o nome); moldura **azul** no escolhido e **branca** em quem está no time (`cardStroke`, atributo `InTeam`). Foto 25% maior (`Zoom`). Passar o mouse balança o cartão (70% do balanço da árvore de skills, `wiggleCard`). **Clicar no brainrot que já está selecionado** põe no time ou tira, sem limite de tempo (era clique duplo até 09/11/2026). Enquanto o clique está seguro, o cartão inteiro encolhe para 90% (`Client/UI/PressShrink`, igual às skills; também nos [Artefatos](combate.md)): tudo o que aparece nele fica no `Body` centralizado, porque a grade controla o tamanho do cartão. Ovos e itens vazios: só "Você não tem ovos" / "Você não tem itens".
- Mochila (06/11/2026): o **Índice** saiu das abas (abre só pelo botão "📖 Índice", sozinho; na mochila ficam Brainrots e Ovos). O balanço do cartão é o brainrot girando dentro da foto: a rotação de um GuiObject não aparece dentro de ScrollingFrame (que corta o que passa da borda), por isso o cartão parado não balançava.
- Árvore de skills (06/11/2026): a barra de baixo saiu; o nome, o que faz, o preço e o que falta aparecem num **balão que segue o mouse** (`skillTip`, nunca sai da tela). Comprar = dois cliques na skill.
- Mochila (06/11/2026): ao passar o mouse **só o texto** do cartão balança (nome e linha de baixo, `WIGGLE_LABELS`); o 3D fica parado (copiar e esconder o ViewportFrame fazia ele piscar). Cópias dos textos na tela `InventoryWiggle`, que seguem o cartão a cada quadro; rolar a lista acaba o balanço na hora (antes a cópia ficava parada na tela). Balanço 30% menor e 30% mais curto (`CARD_WIGGLE` 6.9°…, `CARD_WIGGLE_STEP` 0.042 s). As fotos PNG nos cartões foram abandonadas (a foto do Tung baniu a conta do usuário): cartões em 3D.

- Barra de talento (07/11/2026): o comprimento é o do teto (teto ÷ `BrainrotConfig.TalentMaxMax`): teto 50 = metade da barra; o número do teto fica logo depois dela.

#### Padrão dos botões e fonte (07/11/2026)
- Pedido do usuário, a partir do X e da pílula de nível da [Academia](terreno.md): **todo botão clicável** é "adesivo" — cor viva com degradê (claro em cima, escuro embaixo), contorno escuro grosso e letra branca com contorno. Letra sempre branca com contorno, até no dourado (o "Ovos" sem contorno ficou feio).
- `Components.button` já sai assim; botão feito à mão passa por `Components.styleButton(botão, cor?)`; o degradê sozinho é `Components.shade(objeto, escuro?)` (um UIGradient "Shade" por objeto).
- Paleta em `Theme.Buttons`: Red, Green, Blue, Gold, Orange, Purple, Teal, Gray. HUD: 📖 Índice azul, 🥚 Ovos dourado, 🎒 Inventário laranja, 🏆 Arena roxo, 🌟 Skills verde-azulado. Fechar = "✖" vermelho em todas as janelas.
- **Fonte:** tudo em Fredoka One (`Theme.Font`, já vem no Roblox). `Components.new` põe sozinho em todo texto, e o `Client/HudStyleController` troca qualquer texto das telas e do mundo (placas do mapa, SurfaceGui) que chegue com outra fonte. As telas do próprio Roblox (chat, lista de jogadores) não mudam.
- **Buraco das letras** (23/12/2026): contorno de 2,5 ou mais leva 4 cópias escuras da letra por trás da colorida (`Client/UI/StrokeFill`; botão, texto com marcação e texto que cresce sozinho: 4 contornos mais finos), porque o Roblox deixa o miolo do A, R, 6, 8 transparente quando o contorno é mais grosso que o buraco.
- **Ganho de dinheiro com a imagem do HUD** (23/12/2026, pedido do usuário): todo texto do jogo com 💰/💎 mostra a moeda e o diamante do HUD (`Client/UI/InlineMoney`, ligado pelo `HudStyleController`); o emoji vira espaços e a imagem fica por cima. Imagens soltas: `Client/UI/MoneyIcon`.
- **Folga entre a imagem e a letra** (23/12/2026, print do usuário: "+6💎/min" atravessando): uns 0,2 da altura da letra de cada lado (`InlineMoney` `GLUED_GAP`); não cabendo na caixa, a imagem encolhe em vez de encostar. As larguras são medidas no tamanho real da letra (medir em 100 e encolher errava 3% e jogava a imagem em cima do texto comprido). Medir texto com 💰/💎 por fora = `InlineMoney.widen(texto)` antes do `GetTextSize`.
- **Diamante sem borda** (23/12/2026, pedido e desenho do usuário, `assets/ui/hud/DiamanteSemBorda.png`): `Theme.HudIcons.DiamondsPlain`, em todo lugar fora do canto de cima do HUD (textos, mochila, Chuva de Diamantes, piñata, Mina, baú da Masmorra, Balão, 💎/s em cima da casa pelo `HouseConfig.RateImages`). Só o canto de cima à esquerda usa o com borda (`Diamonds`). Diamante novo numa tela = `MoneyIcon.image("💎")`.
- **Moeda sem borda** (23/12/2026, desenho do usuário, `assets/ui/hud/MoedaSemBorda.png`): `Theme.HudIcons.CoinsPlain`. **Regra do usuário: borda só nas HUDs em si** (janelas, mochila, canto de cima); tudo que voa, sobe ou fica no mundo é sem borda: baú da Masmorra inteiro, "+N" do Cofre e dos ganhos, moeda ao abrir caixa, Balão, 💰/s da casa e dos pedestais. No código: último argumento `loose` do `MoneyIcon` (`style.Loose` no `fill`); o `InlineMoney` põe sozinho em texto do mundo.
- **Exceções com borda** (23/12/2026, pedido do usuário; vale por cima das duas linhas de cima): baú da Masmorra (contador do alto, "Você ganhou" e resumo) e as linhas de 💰/s e 💎/s em cima da casa usam os dois COM borda. No código `MoneyIcon` com `"Bordered"` no lugar do `loose`; as peças que voam para o baú seguem sem.
- **Emoji em texto de contorno grosso** (23/12/2026): emoji não obedece à cor da letra, então cópia de texto usada como sombra ou contorno mostra ele dobrado. O `StrokeFill` deixa ele transparente nas cópias; cópia nova feita à mão tem que fazer igual. Essas cópias usam marcação, que não tem o teto de letra 100 do texto comum: de perto a placa "Loja de Caixas" ganhava uma sombra gigante (24/12/2026). Toda cópia escura leva o teto de 100. Em placa do mundo (`BillboardGui`) o Roblox ignora o `UITextSizeConstraint` (medido em 25/12/2026): lá a cópia fica com `TextSize` fixo de 100 quando a letra chega no teto (`holdLetter`).
- **Contorno e bordas** (07/11/2026, pedido do usuário): o `Client/HudStyleController` põe contorno de letra em todo texto das telas que não tem (menos texto escuro, como a letra marrom do botão dourado) e deixa **toda borda com grossura 4** (`Theme.StrokeThickness`, a da caixa de volume das Configurações).
- **Escala da tela (Responsive) nunca direto num botão** (07/11/2026): o `Components.button` já tem um UIScale (afundar ao clicar) e o Roblox usa um só por objeto; o Arena e o Skills ficavam com borda fina e longe um do outro. O botão vai dentro de uma caixa ("ArenaHolder", "SkillsHolder") e a caixa leva o `Responsive.attach` (que agora avisa no Output se o objeto já tiver UIScale).

#### Placar do Tab (12/11/2026, pedido do usuário)
Colunas: **Moedas/s** (o que os pedestais geram agora, com o tamanho e o multiplicador de moedas; `NumberValue` com uma casa, posto pelo `ShowcaseService` a cada tick), **Diamantes**, Vitórias e Troféus. Moedas e Poder saíram do placar (`LeaderstatsService`).

#### Botões de expor no terreno (12/11/2026, pedido do usuário; tirados em 28/11/2026, de volta em 04/12/2026; desde 25/12/2026 o único lugar, o painel da mochila saiu)
Dentro do seu terreno (em cima do `Floor`, a mesma conta da entrega das tralhas), aparecem na direita, logo embaixo do ícone Inventário, "Expor melhores 💰/s" (dourado) e "Expor mais 💎" (azul): `Client/PlotShowcaseButtonsController`, remote `ShowcaseBest` ("Gold"/"Diamonds"). Somem fora do terreno e com a mochila aberta (`InventoryController:IsOpen`). Os dois "Expor" da mochila saíram no mesmo dia.

Desde 13/11/2026 são três (+ "Expor balanceado ⚖️") e ficam na esquerda, logo acima do Index. 14/11/2026: mais finos (190x36, texto 18); balão do mouse em janelinha dourada com título e linhas, igual ao da Torre; o topo da coluna nunca passa da linha dos chips de moedas (`CurrencyHud.TopLeft.Chips`): a faixa de cima do Roblox não escala, então em tela pequena a coluna encolhe para caber entre os chips e o Index.

#### Filtro da mochila (12/11/2026, pedido do usuário)
No cabeçalho, logo depois da contagem: "Filtrar por" e um botão para cada modo, lado a lado (Poder, Nível, Estrela, Tamanho, A-Z; `SORT_MODES`). O escolhido fica claro (tinta "Cream", como a aba escolhida). Tamanho ordena pelo `brainrot.Size`, do maior para o menor. Antes era um botão só que ciclava os modos, depois dos dois "Expor" (que saíram da mochila).
- 13/11/2026 (pedido do usuário, print): a contagem fica sozinha na 1ª linha (com a pesquisa) e "Filtrar por" + os botões numa linha embaixo (`filterRow`, só na aba Brainrots; a lista desce `FILTER_ROW_HEIGHT`). Botões novos: **Diamantes** (os que o brainrot ainda tem, não o máximo) e **Raridade** (a melhor primeiro). Ordem: Poder, Nível, Estrela, Tamanho, Diamantes, Raridade, A-Z.
- 24/11/2026 (pedido do usuário): **Diam. Max** (embaixo de Diamantes; o máximo de diamantes por `Diamonds.max`, com estrelas, tamanho e mutação, maior primeiro) e **Mutação** (Arco-íris, depois Dourado, depois sem, pela `MutationConfig` `Order`; dentro de cada uma pela raridade, a melhor primeiro; empate = Poder). Ordem: Poder, Nível, Estrela, Tamanho, Diamantes, Diam. Max, Mutação, Raridade, A-Z.
- Mochila (12/11/2026, pedido do usuário): botão verde **"Equipar melhores"** na primeira linha da lista da aba Brainrots (remote `EquipBest`: troca o time inteiro pelos 3 de maior Poder, quem treina na academia fica de fora; some no modo de escolher brainrot). Cartão de quem treina na academia mostra o símbolo da máquina (🏃 esteira, 🥊 saco, 🛏️ colchonete; `GymConfig.Icon`) junto do 🏠 e do 🔒, à direita do selo ⚔️ do time.

#### Configurações: Acessibilidade (12/11/2026, pedido do usuário)
Seção "ACESSIBILIDADE" depois do áudio, com "👻 Opacidade dos brainrots" e três botões (100%, 10%, 0%; o do meio era 25% até o mesmo dia; o escolhido fica verde). Opção `BrainrotOpacity` em `SettingsConfig` (Kind "Choice", `Choices`; o `SettingsService` só aceita esses valores), salva em `Settings`. Vale só na sua tela, para os brainrots de jogador de todo mundo: os que seguem, os dos pedestais e da academia (atributo `BrainrotId`) e os da briga do Coliseu (`PlayerBrainrot`). Chefes, eventos, telas de luta e cartões não mudam. `Client/UI/BrainrotOpacity` (muda o `LocalTransparencyModifier` das peças e dos `Texture`) + `Client/BrainrotOpacityController` (acha os modelos pela etiqueta `BlockAnimated`). O fantasminha dos nocauteados e os ossos escondidos voltam para essa opacidade, não para 0.

#### Mochila: pesquisa e bolinha nos cartões (12/11/2026)
- **Pesquisa** (pedido do usuário): caixa "Pesquisar" no cabeçalho da aba Brainrots, logo depois do filtro "A-Z", ocupando o espaço até o X da janela (`UIFlexItem`; os botões do filtro ficaram mais finos: 68, Estrela/Tamanho 84, A-Z 56). Filtra a cada letra, sem Enter, pelo nome (sem diferença de maiúscula e acento), nas duas grades (Equipados e o resto). O X no fim (pixel art de quadradinhos, fica vermelho no mouse) limpa tudo. Sem resultado: "Nenhum brainrot com ...".
- **Bolinha no cartão** (`Client/UI/NewMarks`): ovo, item ou artefato que acabou de chegar ganha a bolinha vermelha no canto de cima à direita do cartão. Some ao clicar nele ou sair da aba (ou fechar a mochila / a janela de artefatos). Artefatos contam guardados + equipados, então equipar/tirar não vira "novo".- Bolinha também nos cartões de brainrot novo (12/11/2026, pedido do usuário). Ovos e brainrots contam um instante depois da última mudança (`NewMarks:TrackSoon`): o ovo chega em dois pedaços (contagem + tamanho) e no meio do caminho a marca podia se perder; agora todo ovo novo marca, mesmo de um tipo que você já tinha. O botão "Abrir" do cartão também conta como visto.- Botão "Desequipar todos" (12/11/2026, pedido do usuário): vermelho, ao lado do "Equipar melhores" no topo da aba Brainrots; só aparece com pelo menos 1 brainrot no time. Remote `UnequipAll` (`TeamService`): esvazia o time, igual a tirar um por um (ninguém vai sozinho para o pedestal).
#### Uma janela por vez (12/11/2026, pedido do usuário)
`Client/UI/WindowManager`: abrir uma janela fecha as outras (fica só a última). Registradas: mochila/Índice e artefatos (mesmo grupo, não fecham uma à outra), PvP, Torre, Skills, Fusão, Menu da Casa, Pedestal, Configurações e Máquina de Vendas. Janela nova = `WindowManager.register(nome, janela, grupo?)` logo depois de criar. **Clicar fora fecha** (16/12/2026, pedido do usuário): clique ou toque curto que não cai em nenhuma tela à vista (botão, peça Active, fundo, imagem ou texto que aparece) fecha todas as janelas registradas; ficam as travadas (`Locked`, roleta girando), as que abriram com o próprio clique (pedestal, casa) e as com `KeepOnOutsideClick`. Arrastar (câmera no dedo) ou segurar não fecha.
- 13/11/2026 (pedido do usuário): o chip da mochila ("🎒 3/4 · 💰135", só com tralha na mão) fica numa linha própria embaixo dos diamantes (`CurrencyHudController`), e o contador "Nocautes" da esquerda saiu do jogo (`EventController`).
- 13/11/2026 (pedido do usuário: o emoji sumia no fundo): "Expor melhores 💰/s" em âmbar (`Theme.Buttons.Amber`), "Expor mais 💎" em índigo (`Indigo`) e o lápis ✏️ da janela da casa em violeta (`Violet`).
- 13/11/2026 (pedido do usuário): ícones Inventário e Ovos subiram (o "Ovos" atravessava o cartão dos eventos): Inventário termina 64 px acima do meio da tela (era 40) e o Ovos começa 24 px acima (era 14 abaixo); `INVENTORY_ICON_BOTTOM`/`EGGS_ICON_TOP` no `InventoryController` e `EGGS_TOP` no `PlotShowcaseButtonsController`.

- Mochila (13/11/2026, pedido do usuário): clicar de novo no brainrot selecionado só PÕE no time; quem já está no time sai só pelos botões "tirar" e "Desequipar todos".
- 14/11/2026 (pedido do usuário): texto no torso de quem está num menu, para todos verem: "SKILLS" azul (árvore de skills) e "INVENTÁRIO" amarelo (mochila ou artefatos dela). `Client/MenuLabelController` (BillboardGui sem AlwaysOnTop, 1,6 stud para a frente do torso) + `WindowManager.onChange`/`openGroup` → remote `MenuOpen` → `MenuLabelService` (atributo `OpenMenu` no Player). Ícone "Conquistas" embaixo do Ovos: ver [Conquistas](metas.md).
- 14/11/2026 (pedido do usuário): botões de expor do terreno não somem mais num pulo: altura própria `ShowcaseConfig.PlotButtonsAbove` (40 studs acima do chão; antes usavam o `JunkConfig.DeliverAbove`, 12).
- 14/11/2026 (pedido do usuário): "PVP" vermelho no torso com a janela do PvP aberta (`MenuLabelController`, grupo "PvP" do `WindowManager`). "INVENTÁRIO" vale para a mochila em qualquer aba (Brainrots, Ovos, Itens, Artefatos) e a janela de artefatos: todas no grupo "Inventory". Selo de 1–3 estrelas em cima dos brainrots que seguem: `FollowController` `setStars` (BillboardGui com parte em studs + parte em pixels, some com a câmera a mais de 150 studs do PÉ do brainrot, igual para pequeno e grande, 16/11/2026; 1,3 × 1,3 mais longe da cabeça; `Stars` no JSON do atributo `Team`, `TeamService`).
- Time cheio (14/11/2026, pedido do usuário): equipar (botão do cartão, clique no selecionado ou "Levar no time" do detalhe) com 3 no time abre `Client/UI/TeamSwapDialog`: janela pixel "Time cheio" com os 3 do time (modelo girando, nome na cor da raridade, nível, selo de estrela); clicar num troca pelo novo no mesmo lugar da fila (`SwapTeamBrainrot` → `TeamService:Swap`, tira da vitrine como o Equip). Clicar fora ou no ✖ fecha sem trocar.

#### Barras de vida (28/11/2026)

Estilo LoL, pedido do usuário: `Client/UI/HpBar.set(fill, fração)` em toda barra de Vida. A Vida nova aparece na hora; o pedaço que saiu vira um Frame vermelho `HpTrail` (irmão do fill, com o UICorner dele; desde 28/11/2026, pedido do usuário, POR BAIXO do fill: começa na esquerda como ele e vai até a Vida velha, então só a ponta da direita aparece e a ponta redonda do fill fica por cima, com qualquer Vida; por baixo pela ordem de entrada, NUNCA subindo o ZIndex: em 24/12/2026 o fill subido tapava o texto da barra do Patapim no 1º golpe, porque ZIndex Global vale na tela inteira) que encolhe até a Vida nova em 0,3 s (Quad); golpe que tira 40%+ da Vida máxima de uma vez balança o fundo da barra (3 px, 0,22 s). Cura apaga o rastro. `HpBar.reset` numa luta nova na mesma barra (barra do chefe da Torre). Barra de tempo (prêmios do evento) não usa.

### Configurações

Ligado a Telas do jogo.

A engrenagem no canto de baixo à direita abre a janela (`Client/SettingsController`; opções em `Config/SettingsConfig`; o servidor salva em `data.Settings` pelo remote `SetSetting` → `SettingsService`). Atalho para testar: `PlayerGui.Settings:SetAttribute("Open", true)`.

Na luta fora da Arena (Torre, Super chefe, PvP Solo, Duelo: tela `Battle`) a engrenagem vai para o canto de CIMA à direita, abaixo da faixa do Roblox, e a tela fica por cima da luta (`DisplayOrder` 61; `Settings` no `KEEP_GUIS` do `BattleController`). Antes sumia. Na Arena (tela `ArenaBattle`, evento e PvP Arena) também sobe, mas só para quem está LUTANDO (atributo `Playing` da tela); quem só assiste ao evento fica com ela no canto de baixo (15/12/2026, pedido do usuário).

#### Abas (31/12/2026, pedido do usuário)
Três botões no alto da janela (`SettingsConfig.Tabs`; cada opção diz a dela em `Tab`):
- **Vídeo**: Gráficos, Saturação.
- **Áudio**: Música, Sons e, no fim, Créditos.
- **Acessibilidade**: Opacidade dos brainrots, câmera no pulo, Modo cinetose, vinhetas e, no fim, o Filtro de brainrots.

Reabrir a janela volta na última aba usada (até sair do jogo).

#### Câmera atravessa e o que está perto some (para todo mundo desde 31/12/2026, pedido do usuário; era só no Modo cinetose)
- A câmera atravessa peças e modelos (`CameraRig` `throughParts`). Só param ela: o Terrain, a água e o piso feito de peças (topo da altura dos pés para baixo, `floorOn`), para ela não ir para baixo do píer ou da arena de um evento.
- O que está a até 6 studs da câmera some e fica com borda branca (`NearCameraController`).
- **Chão nunca some** (`Config/NearCameraConfig`): peça deitada e fina da altura dos pés para baixo, em qualquer lugar, e as malhas da lista `Floors` (pracinha da Torre, píer, chão dos terrenos, ruas, praça). Malha nova que tem chão junto com outra coisa = pôr na lista.
- **A Torre some inteira** (`Groups`): a distância conta pelas formas invisíveis de colisão, não pela caixa das malhas. O Coliseu continua sem sumir (`KeepNearCamera`).

#### Áudio
Barras de 🎵 Música e 🔊 Sons (Kind "Volume"): mudam o Volume dos `SoundGroup` "Music" e "Sounds" do `SoundService`. Todo som novo do jogo tem que ir num desses grupos.

Barra em 0% não põe o grupo em 0 de verdade: fica em `SettingsConfig.MuteFloor` (0,0001, não dá para ouvir). Com 0 o Roblox pode nem tocar os sons, e ao subir a barra no meio da luta eles continuavam mudos até entrar de novo (02/12/2026).

Sons padrão do personagem do Roblox (passos, nadar, pular, cair, aterrissar, morrer; criados pelo `RbxCharacterSounds` na HumanoidRootPart, sem grupo) vão para o grupo "Sounds" pelo `Client/Controllers/CharacterSoundController`, em todos os personagens: a barra 🔊 Sons controla e desliga eles também (28/11/2026, pedido do usuário).

#### Acessibilidade (12/11/2026, pedido do usuário)
- **👻 Opacidade dos brainrots**: botões **100%**, **10%** e **0%** (o do meio era 25% no começo). O escolhido fica verde. Kind "Choice" com `Choices`; o servidor só aceita esses valores.
- Vale só na sua tela, para os brainrots de jogador de todo mundo: os que seguem, os dos pedestais, os da academia e os da briga do Coliseu. Chefes, bichos de evento, telas de luta e cartões não mudam.
- Como funciona: `Client/UI/BrainrotOpacity` muda o `LocalTransparencyModifier` das peças e dos `Texture`; o `Client/BrainrotOpacityController` acha os modelos (etiqueta `BlockAnimated` + atributo `BrainrotId` ou `PlayerBrainrot`). O fantasminha dos nocauteados e os ossos que as animações escondem voltam para essa opacidade, não para 100%. Ver Conceitos de Roblox.

#### Gráficos (16/11/2026, pedido do usuário)
- **🖥️ Gráficos**: botões **Normal** e **Baixo** (`Id = "Graphics"`, 1/0; `ChoiceLabels` dá o texto dos botões). Só na sua tela, muda na hora.
- No Baixo (`GraphicsConfig.Low`):
  - sem sombras, sem Bloom e SunRays (`Client/Controllers/GraphicsController`)
  - luzes, partículas, Fire, Smoke e Sparkles do mundo desligados, também os que aparecem depois
  - brilho de área (pedestais, Cofre, lojas) só o disco parado, sem parede de luz nem brilhinhos (`AreaRingController`)
  - enfeites dos ovos parados (`EggFxController`)
  - brainrots animam só até 30 studs a cada quadro e até 90 a 15 por segundo (`BlockAnimController`)
- **Sem névoa em nenhum gráfico** (22/12/2026, pedido do usuário; só o Alto ainda tinha): `Density` 0 no `World/LightingSetup`. Ver Dia e noite.
- **Ovos do centro sempre aparecem** em todo gráfico (22/12/2026, pedido do usuário), menos no Baixo dentro do Coliseu. Ver [Campo de ovos](ovos.md).
- Quem aplica escuta `Client/UI/GraphicsMode.changed`. Ver Desempenho.
- **🎨 Saturação** (`Id = "Saturation"`, Kind "Slider", 22/12/2026, pedido do usuário): barra de 70% a 120% (padrão 100%; até 120% desde 28/12/2026, pedido do usuário: 120% = o jogo como era antes de sair a saturação extra, `To = 1.2`; a migração 20 manteve a porcentagem de cada um). Muda a cor de tudo que é 3D (mapa, chão, brainrots, ovos, efeitos), também nas lutas; menus, textos e brainrots desenhados nos menus não mudam.
  - Como funciona: `WorldLight.setSaturation` multiplica a cor do `ColorCorrectionEffect` do jogo, por cima do dia e da noite (Dia e noite). O salvo é de 0 a 1; `From = 0.7` no `SettingsConfig` diz quanto vale a ponta esquerda (`SettingsConfig.amount`).
  - Placas e nomes que flutuam no mundo sem `AlwaysOnTop` são desenhados junto com o 3D e podem perder um pouco de cor também (falta ver no teste).

#### Câmera (21/12/2026, pedido do usuário)
- **🎥 Mexer a câmera ao pular** (`Id = "JumpCamera"`, Kind "Toggle" = caixinha de marcar, ligada por padrão). Desligada: a altura da câmera fica parada no pulo e no pulo duplo; girar, zoom e andar continuam iguais.
- Pisou mais alto = a câmera vai até a altura certa aos poucos, em 2 segundos (`LAND_SECONDS`); caiu abaixo de onde pulou = desce junto; subiu tanto que ia sair da tela = sobe só o bastante para você aparecer. Cair sem pular, tacada, nado e primeira pessoa = câmera de sempre.
- `Client/Controllers/JumpCameraController`: `Humanoid.CameraOffset` antes da câmera padrão, a cada quadro.
- **O tranco ao sair da água** (medido no Studio: zoom de 56 studs para 1 e de volta em 0,2 s): o ponto seguido, 10 studs abaixo do personagem, ficava dentro do chão e a câmera achava que estava tapada. `Client/UI/CameraRig` troca funções do PlayerModule do Roblox para procurar as paredes a partir do personagem.

- **🎯 Modo cinetose** (`Id = "MotionComfort"`, caixinha, desligada por padrão; pedido do usuário, para quem fica tonto com a câmera). `Client/UI/MotionComfort` (`isOn`, `changed`); **todo tremor novo confere `isOn()`**:
  - sem tremor de câmera (luta, Arena, Vulcão, abrir ovo; o zoom do momento épico do ovo CONTINUA, 23/12/2026, pedido do usuário), de tela (barra de vida, texto do resultado, Chupa-cabra, barra de pesca, ícones e textos que chacoalham) e dos brainrots apanhando (`BlockAnimController:Hurt`);
  - câmera sempre reta: nunca entorta para o lado (`MotionComfortController` `level`, depois de todos os efeitos) nem vira sozinha (modo "Follow" do Roblox, padrão no celular, vale como o clássico, no `CameraRig`; o Roblox não deixa script mudar `DevTouchCameraMode`); só o jogador gira;
  - o ponto seguido não anda com a inclinação do corpo (nadar deitado, cair no chão; `JumpCameraController` `uprightFix`);
  - dentro da água a câmera fica na altura de quando você entrou, até pisar em terra (`JumpCameraController`, `inWater`);
  - no pulo vale a opção "Mexer a câmera ao pular" (26/12/2026, pedido do usuário; antes ficava parada em todo pulo): marcada, a câmera sobe e desce junto; desmarcada, fica parada; a altura anda por uma mola sem tranco (`comfortStep`/`smooth`): cair na água freia de leve, pisou = 2 s;
  - perto da borda da tela (22/12/2026, pedido do usuário): cabeça ou pé a 10% da borda de cima/baixo = a câmera começa a ir até você devagar, como ao pisar (`reachOf`, `NEAR_PART`, `LAND_TIME`; chegou em você, para de novo, `chasing`). Sair um pouco da tela pode: segurar o corpo nela à força ficou brusco (reclamação no mesmo dia). Só bem longe, numa queda alta, ela vai mais depressa (`FAR_FROM`/`FAR_TO`);
  - mira "+" fixa no meio da tela, a 42,4% da altura (`Client/Controllers/MotionComfortController`), atrás das janelas.
- **🌀 Vinheta ao mover a câmera** (`Id = "VignetteOnMove"`, caixinha logo acima da Vinheta, desligada por padrão; 22/12/2026, pedido do usuário): enquanto a câmera GIRA (botão direito, dedo, controle), a borda cresce 30% em cima da barra (0 → 30%, 50 → 80%, 100 → 130%) em 0,1 s; parou, volta em 0,2 s (`Vignette` `MOVE_EXTRA`/`GROW_SECONDS`/`SHRINK_SECONDS`). Girou com o botão direito apertado ou com o dedo na tela = a borda só volta ao soltar, mesmo com a câmera parada (`held`; no celular o dedo do analógico e os que estão em botões não contam, `fingers`/`walkFinger`). Zoom, andar e câmeras por script (luta, mina, espectador) não contam. As fileiras do desenho só mudam de lugar a cada quadro; o degradê é refeito só quando a barra ou a tela muda.
- **🏃 Vinheta ao se mover** (`Id = "VignetteOnWalk"`, desligada por padrão; 22/12/2026, pedido do usuário): igual à de mover a câmera, enquanto o personagem anda, nada, pula ou cai (velocidade da raiz, `WALK_SPEED`/`FALL_SPEED`/`WALK_HOLD`). As duas juntas = vale a maior, não somam.
- **Força** das duas (`VignetteMoveStrength`/`VignetteWalkStrength`, 0 = Fraco por padrão): barra Fraco → Forte que só aparece embaixo da caixinha marcada (`ShowWith` e `Ends` no `SettingsConfig`). Fraco = 30%; Forte = 60% a mais que isso, 48% (`Vignette` `STRONG`).
- **⚫ Vinheta** (`Id = "Vignette"`, Kind "Slider", 0% por padrão, até 100%; pedido do usuário, como nos jogos de VR): borda SEMPRE preta em volta da tela; a barra muda o TAMANHO (o buraco oval do meio fecha, as laterais somem primeiro), nunca a opacidade; beirada suave. Só por cima do 3D: `Client/UI/Vignette` é uma tela com o DisplayOrder mais baixo (−50), então toda a HUD fica por cima (`KEEP_GUIS` das lutas; na animação de abrir ovo ela some e volta no fim, porque os ovos são 3D e tela sempre tapa o 3D, 24/12/2026; BillboardGui na frente da câmera não apareceu); nomes e placas que flutuam no mundo podem ficar embaixo dela (o usuário confirmou), só a HUD não. Não aparece em nenhum modo de combate, nem na formação antes da luta (26/12/2026, pedido do usuário; `BattleView.fighting`; quem só assiste à Arena do evento continua com ela), e volta quando a luta fecha. Vale com ou sem o Modo cinetose.
- **Zoom máximo** da câmera: 112 studs (`GameConfig.CameraMaxZoom`; era 400), a distância em que o usuário estava no Studio.

#### Créditos
No fim da aba Áudio, "📜 Créditos" (`SettingsConfig.Credits`). Falta o autor e a licença do modelo do Ovo de Ninho.

#### Opção nova
Uma entrada em `SettingsConfig.Options` (com o `Tab`; Kind "Volume", "Slider" (efeito no `applySlider`), "Choice" ou "Toggle", os dois últimos com `Section` e `Choices`), o efeito no `SettingsController` (`applyChoice`) e, se for valor de botões, `Choices`.

#### Filtro de brainrots (07/12/2026, pedido do usuário)
- Botão "🗑️ Filtro de brainrots" na seção FILTRO da aba Acessibilidade → página "Filtro" na mesma janela (`SettingsController` `buildFilterPage`/`rebuildFilter`): uma carta por espécie do Index (raridade mais alta primeiro); clicar marca/desmarca na hora (vermelha com 🗑️) e manda `SetBrainrotFilter(espécie, ligado)`.
- Mutados: uma linha por mutação ("✨ Dourados" e "🌈 Arco-íris"), cada uma com Guardar/Jogar fora → `SetBrainrotFilterMutated(mutação, ligado)`. Padrão Guardar: Dourado/Arco-íris de espécie filtrada ficam, cada um pela sua linha.
- Dados `BrainrotFilter` (espécie → true) e `BrainrotFilterMutations` (mutação → true = jogar fora); não zeram no rebirth. Handlers no `SettingsService`.
- 10/12/2026 (pedido do usuário): janela aberta = DisplayOrder 500, por cima de tudo (luta, cartas da masmorra, avisos); fechada volta a 34 (61 na luta).

### Portal

Portal do lado direito da Torre (09/12/2026, pedido do usuário): entrada da [Portal da Masmorra](pve.md) (peças `PromptPoint` e `SignAnchor` no Model). Volta para Brainrot Fighter.

#### Como é
- Moldura dark fantasy de tijolos escuros, arco de pedras retas que vão angulando aos poucos (o usuário não quis degraus nem curva cheia de detalhe), chave com caveira de olhos verdes, chifres (caveira e chifres nos tons da pedra), espinho de ferro e runas verdes.
- Dentro: espiral verde animada (16 quadros, 12 por segundo) + luz verde + brilhinhos quadrados.
- Pixel art igual ao chão: 1 pixel = 0,14 stud (16 px = 2,24 studs). Só a textura é pixelada; a forma é lisa.

#### Arquivos
- `assets/models/Portal/make_portal.py`: roda dentro do Blender (MCP do Blender, Modelos do Blockbench); monta a cena "Portal", pinta `atlas.png`, gera `Portal.fbx`, `portal.json` (caixa, colisão, abertura), `swirl.png` (8 x 2 quadros de 28x61), `square.png` (brilhinho) e as prévias.
- No mapa: `Map/Portal` (`map/Portal.rbxm`) com o pé em (47, 0, −292), frente para +Z como a porta da Torre. Peças: `Origin` (pé), `Collision/*` (caixas invisíveis), `Swirl` (peça fina no meio da moldura com `SurfaceGui` na frente e atrás, `PointLight`, 2 `ParticleEmitter`). A malha entra como `Part` + `SpecialMesh` (nunca MeshPart no mapa).
- `Client/Controllers/PortalController`: anima as `ImageLabel` com a etiqueta `PortalSwirl` (atributos `Frames`, `Columns`, `Fps`; troca o `ImageRectOffset`), para longe da câmera e aceita streaming.

Imagens subidas (09/12/2026, ids em `assets/models/textures.json`): `swirl.png` = rbxassetid://140120632062041 (as 2 `ImageLabel`), `square.png` = rbxassetid://88265630408443 (os 2 `ParticleEmitter`).

#### Malha
- Import 3D (09/12/2026) veio 100x maior e girado 180° em Y: MeshId rbxassetid://94637614643613, TextureId rbxassetid://94253938538077, MeshSize 1364,94 x 1470 x 561,48 (o modelo publicado pelo usuário é o asset 80726894040430). No mapa: `Part` "Mesh" + `SpecialMesh` com Scale 0,01, CFrame = pé × (−0,1044; 7,35; 0,0074) × 180° em Y, sem colisão (a colisão são as caixas).
- Malha nova (mudou o `make_portal.py`): exportar, Import 3D, trocar os dois ids e o MeshSize no `SpecialMesh`, apagar o importado (dois Models de mesmo nome no Workspace quebram o syncback).

### Dia e noite

A troca dos ovos está em [Campo de ovos](ovos.md).

Pedido do usuário em 22/12/2026: o dia vira noite antes de cada troca dos ovos do centro.

#### Como funciona
- Os ovos trocam a cada 6 minutos. Faltando **1 min 30 s** (23/12/2026, pedido do usuário; eram 3 min), vira **tardinha** em 10 s (22/12/2026, pedido do usuário: "logo antes de anoitecer fica muito bonita"): sol baixo, luz laranja, brilho do sol espalhado no céu. Fica assim até a noite.
- Faltando **1 min** (23/12/2026, pedido do usuário; era 1 min 30 s), começa a anoitecer: em 15 s o sol desce, o céu escurece aos poucos e aparecem a lua e as estrelas.
- Faltando **10 s**, amanhece: é o anoitecer ao contrário (23/12/2026, pedido do usuário: o céu mudava de repente), o sol sobe por onde desceu e o céu clareia aos poucos, e fica dia na hora em que os ovos trocam. Dá uns 35 s de noite, com a lua quase parada.
- A noite é **clara**, de luar bem azul (mais azul no mesmo dia, pedido do usuário, com a mesma claridade; 22/12/2026, o usuário achou a primeira "muito escura"): a claridade de uns 40% do anoitecer, com lua e estrelas. Nunca escurecer mais que isso sem ele pedir.
- Todos veem a mesma hora do dia. O Modo blitz não muda nada: só conta a troca de verdade.
- **Luzes do píer e da Peixaria** (31/12/2026, pedido do usuário): acendem já na tardinha e ficam até amanhecer. De dia ficam carregadas com o brilho quase em zero, e cada uma acende um pouco depois da outra (atributo `LampDelay`; `From`/`To` próprios na linha do `DayNightConfig.Lamps`), para não travar. [Píer de pesca](pesca.md)
- **Lamparinas das casas** (22/12/2026, pedido do usuário): as duas da frente acendem no meio do anoitecer e apagam no meio do amanhecer. De noite o vidro brilha laranja e clareia a parede e o chão; de dia ficam fracas.
- **Sons**: grilos 2 s antes de ficar noite (6 s, sumindo a partir dos 3 s) e um de dois galos 1 s antes de ficar dia, o mesmo para todos. Quem está numa luta (Torre, masmorra, PvP, Arena) não ouve.
- A mina e a masmorra têm a luz delas, igual a qualquer hora. As lutas da Torre são ao ar livre: lá também anoitece.

#### Bastidor
- **Espalhamento da luz no ar** (atmospheric scattering): já vem no Roblox, no objeto `Atmosphere` do `Lighting`, e pesa quase nada. `Haze` = quanto espalha, `Glare` = brilho em volta do sol, `Color` = cor perto do sol, `Decay` = cor longe dele. Funciona no céu mesmo com `Density` 0. A `Density` é a névoa em cima das coisas, tirada a pedido do usuário: não subir.
- Caminho da luz (`WorldLight` `STAGES`): dia 0 → tardinha `GoldenAt` 0,33 (17h27) → pôr do sol 0,5 → noite 1. Na tardinha o sol fica parado e nada é escrito no `Lighting`.
- **Brilho do sol mais fraco na tardinha** (22/12/2026, o usuário: "bonito, mas um pouco forte"): `Glare` 0,8 → 0,45, `Haze` 1,9 → 1,6 e raios do sol (`SunRays`) 0,1 → 0,03; o pôr do sol também desceu um pouco.
- **Texto flutuante por cima do sol** (22/12/2026, pedido do usuário): os efeitos do `Lighting` passam por cima de todo `BillboardGui` normal. `Client/UI/FrontText.attach(gui)` liga o `AlwaysOnTop` (desenhado depois dos efeitos) só enquanto o texto está à vista da câmera; atrás de casa ou morro ele some como sempre. Texto grande com `attach` (sempre por cima à vista): "OVOS NOVOS EM", "SEU TERRENO", foto e nome do dono, placas "EVENTO" e das lojas. **Todos os outros** (casa, pedestais, ovos, selos, nomes...) entram sozinhos (`FrontTextController`, 22/12/2026, o usuário: "não é pra tampar nada") e ficam por cima com o sol a menos de 50 graus deles. Efeito feito com `BillboardGui` (brilho, estrela da aura) = atributo `KeepInWorld`.
- Mudança quase reta do começo ao fim (`ease`), sem correr no meio. De noite o sol e o céu quase não iluminam: por isso a luz ambiente da noite é mais forte que a do pôr do sol. `DawnClock` (19,2) = hora em que a noite acaba. O céu do Roblox troca de cor só com o sol perto do horizonte: até 23/12/2026 o sol dava a volta por trás (12 horas em 10 s) e passava ali em cerca de 1 s. Agora volta pelo mesmo caminho (3 horas em 10 s) e ainda desacelera no meio (`DawnSlowMiddle`), no passo do anoitecer.
- `Config/DayNightConfig` (tempos e cores da tardinha, do pôr do sol e da noite), `Client/Controllers/DayNightController` (hora e sons), `Client/UI/WorldLight` (dono da luz do mundo na tela). Nada no servidor: cada tela calcula pela hora do servidor.
- A luz do dia continua no `Server/World/LightingSetup`; o `WorldLight` lê de lá.
- **Sem saturação extra** (28/12/2026, pedido do usuário): `Saturation` 0 em todas as luzes (era 0,2 de dia e 0,15 de noite); não pôr de volta.
- A opção Saturação das Configurações entra por cima da saturação do dia e da noite (`WorldLight.setSaturation`).
- Tela que precisa de outra luz usa `WorldLight.override(fonte, valores)` e `release(fonte)`. Guardar e devolver o `Lighting` à mão devolveria o dia no meio da noite.
- Sem trocar de skybox: o céu padrão do Roblox já tem lua e estrelas, que aparecem com o `ClockTime`. Trocar o skybox seria de uma vez, sem fade.
- Brilho macio em volta de lâmpada acesa (31/12/2026, pedido do usuário: "um pouquinho de bloom" no píer): `Halo` na linha dela em `DayNightConfig.Lamps` (tamanho, força, cor). É uma imagem, aparece em todos os gráficos; o Bloom do jogo só existe no Alto e só pega coisa muito clara.
- Lâmpada que acende de noite: peça Neon ou luz do mapa com a etiqueta `NightLamp` + uma linha com o nome dela em `DayNightConfig.Lamps` (valor de dia e de noite). `Client/Controllers/NightLampController` lê o `WorldLight.dark()`. No gráfico Baixo a luz na parede some e o brilho do vidro fica. Casa: `LanternGlow`, `LanternCore`, `LanternLight`, postas por `tools/plots/new_house`. Luz forte (2,2) deixava a casa toda laranja: 0,8 é o certo.
- Volumes em `SoundConfig`: `Rooster` 0,4 (era 0,5) e `Crickets` 0,5. O galo começa 1 s antes de ficar dia (`RoosterBefore`; 23/12/2026, pedido do usuário).



# Brainrots (personagens)

> Espécies, raridades, stats, nível, talento, tamanho, estrelas e fusão, mutações, moedas/s e diamantes de cada um.

**Números atuais (JSON gerado do jogo):**
- [SpeciesConfig](data/SpeciesConfig.json) (48 KB)
- [BrainrotConfig](data/BrainrotConfig.json) (1 KB)
- [SizeConfig](data/SizeConfig.json) (2 KB)
- [MutationConfig](data/MutationConfig.json) (1 KB)
- [FusionConfig](data/FusionConfig.json) (1 KB)
- [BattleTagConfig](data/BattleTagConfig.json) (3 KB)

## Resumo

Cada brainrot é uma **espécie** (`SpeciesConfig`: nome, raridade, stats base, habilidade) com dados próprios:

| Dado | O que é | Como sobe |
|---|---|---|
| Nível 1–200 | +2% dos stats base por nível | Aura das lutas da Torre/Super chefe (vira nível sozinha), itens, eventos |
| Estrelas 0–3 | +25% / +50% / +100% nos stats; a habilidade cresce +50% por estrela; moedas/s e diamantes máximos também | Máquina de Fusão: o brainrot + 2 cópias da mesma espécie com as mesmas estrelas |
| Talento (Vida, Ataque, Velocidade) | % a mais em cada stat; cada um tem o atual e o teto (sorteado ao nascer, 20–100, com peso para baixo) | academia do terreno, eventos (OVNI, Balão), fusão (cópia passa talento máximo) |
| Tamanho 0–400% | até +200% de stats e moedas/s; modelo maior; nomes de Minúsculo a Titã | sorteado no ovo (ovos do campo maiores na Hora do Rush), item Cogumelo Gigante |
| Mutação | Dourado (+25% stats, +200% moedas/s, +200% 💎 máx.) ou Arco-íris (+50% stats, +500% moedas/s, +500% 💎 máx.); uma por brainrot | ovos (chance pequena), ovos mutados do campo, fusão, sprays, pesca |
| Artefatos (2) | +% de stats ou efeitos de luta | caixas/baús da Loja de Caixas, eventos; ver [Combate](combate.md) |
| Moedas/s | renda no pedestal | raridade, estrelas, tamanho, mutação, multiplicadores |
| Diamantes guardados / máximo | o que o pedestal transforma em 💎 | nasce cheio; fusão enche; OVNI devolve |

**Stats**: Vida, Ataque, Velocidade = base × (1 + nível + talento + tamanho + estrelas + mutação), artefatos por cima.
**Poder** = número de força mostrado no jogo (por turnos e em tempo real há duas contas diferentes).
**Etiquetas de papel** (`BattleTagConfig`): Tank, AoE, SingleTarget, MultiHit, Ranged — decidem formação e artefatos dos robôs/inimigos.

As habilidades de cada espécie, com o texto e os números por estrela, estão no `data.json` do simulador (`../data.json`, campo `Species`).

Mochila: até o limite de brainrots, abas Brainrots/Ovos/Itens/Peixes/Artefatos, presets de time 1/2/3, filtros, "Equipar melhores",
lixeira. Index: coleção de espécies por raridade com prêmio em 💎 ao completar cada raridade e recordes (maior tamanho, mutação mais rara).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Talentos e stats

Todo brainrot tem 3 stats: **Vida** (`Hp`), **Ataque** (`Atk`) e **Velocidade** (`Spd`). Volta para Brainrot Fighter.

#### A conta
```
Base do stat = Base da espécie × (1 + bônus das estrelas)
Stat final   = Base × (1 + 2% × (nível − 1) + talento atual / 100) × (1 + % da árvore de skills)
```
Exemplo: base 300 com talento 40% → 300 + 120 = **420**.

- **Base da espécie** (`SpeciesConfig.Base`): os stats no nível 1, com a raridade já incluída, sempre em múltiplos de 5. O Tung Tung Sahur tem Vida 1600, Ataque 300 e Velocidade 150, e esse é o maior Ataque do jogo. As outras espécies seguem a mesma proporção. A Vida de todas subiu 8x em 08/11/2026, junto com o dano novo. O `RarityConfig.StatMultiplier` não é mais usado.
- **Nível**: cada nível acima do 1 soma **+2% da base** nos três stats (`BrainrotConfig.LevelStatBonus`; 05/11/2026). O balão mostra "+54% do nível" logo depois da base. O `Growth` da espécie ficou sem uso. O nível máximo é 200.
- **Estrelas**: no máximo 3★. 1★ dá +25%, 2★ dá +50% e 3★ dá +100% (a última vale +50% sozinha), em `BrainrotConfig.StarBonus` (pedido do usuário, 05/11/2026). Como conseguir está em Estrelas e fusão.

#### Nível e Aura (XP)
- A Aura (XP) **vira nível sozinha** (05/11/2026, pedido do usuário): `BrainrotService:AddAura` sobe quantos níveis der, de graça. Os botões "+1/+N" pagos com moedas foram tirados.
- Quem juntou Aura no tempo dos botões sobe o que faltava quando entra no jogo.

#### Talento = porcentagem por stat
Cada stat guarda dois números:
- `Talents`: o talento **atual**, em %. É o que entra na conta.
- `TalentMax`: o **teto** daquele stat, de 20 a 100 (`BrainrotConfig.TalentMaxMin/Max`). Sorteio em **faixas** (06/11/2026, `TalentBands`):
  - 20–39: 25%, todos com a mesma chance (1,25% cada);
  - 40–64: 50%, todos com a mesma chance (2% cada);
  - 65–100: 25%, cada ponto um pouco mais difícil (65 = 0,93%, 80 = 0,71%, 90 = 0,6%, **100 = 0,5%**; `Decay` 0.0178);
  - o pedido dizia "25% entre 20 e 65"; como as faixas somam 100%, ficou 20–39 (avisado ao usuário);
  - o Ovo Cósmico (`MinTalent` 60) continua igual de 60 a 100; a Sorte às vezes sorteia duas vezes e fica com o maior.

Ao chocar o ovo, primeiro sai o teto, e a Sorte ajuda (`LuckService`). Depois sai o atual, entre 0 e 50% do teto (`TalentStartShare = 0.5`). Ovos de prêmio têm um teto mínimo (`EggConfig.MinTalent`): 60 em geral e 70 no Ovo Mestre.

O atual vai subir até o teto **treinando**, uma mecânica que ainda não existe.

#### Onde está no código
- `Shared/Brainrot/BrainrotStats`:
  - `breakdown(brainrot)` devolve `{ Base, Talent, Bonus, Total }` de cada stat.
  - `get` e `power` dão os stats finais e o Poder.
  - `perfection(TalentMax)` dá a qualidade dos tetos, de 0 a 1.
- **Poder** = √(Vida × Ataque × Velocidade). Acerta quem vence em cerca de 91% das lutas.
- **Dano na luta** = Ataque × sorteio entre `CombatConfig.DamageMin` e `DamageMax` (0,8 a 1): 100 de Ataque causa de 80 a 100 de dano, antes de crítico e habilidades.
- **Dados antigos**: a migração 4 (`Migrations.luau`, `DataVersion = 4`) transformou o talento antigo (0–15) no teto e sorteou o atual. Na Torre, desde 26/11/2026 o talento dos inimigos vem de cada dificuldade (`TowerConfig.Stages[n].Talent`, ver [Luta e Torre](pve.md)); a escala antiga (`TalentBands` × `TalentToPercent`) saiu.

#### Na mochila (tela)
- Cada stat aparece como `❤️ Vida 462`, já com a [Árvore de skills](terreno.md). Ao passar o mouse (ou tocar, no celular), um **balão** mostra "base 300 + 40% de talento (120) + 10% de skills (42)" ("+0% de skills" se não tiver nenhuma).
- Embaixo fica uma **barra azul** de talento: ela enche até o atual, o número da direita é o teto e o balão mostra "41/71".

Ver também [Brainrots e ovos](ovos.md) e [Luta e Torre](pve.md).
- **"Teto dos talentos X%"** (mochila, fusão, ovo chocado) = média dos 3 tetos ÷ 100 (`BrainrotStats.perfection`, 06/11/2026): 50/50/50 = 50%. Antes contava a partir do mínimo 20 e dava 38%.
- **Curva de Aura (XP)** (06/11/2026, pedido do usuário): `floor(20 × nível^1.8598)` (`XpExponent`, era 1.5). O 1 → 2 continua 20; a Aura do 190 ao 200 (~3,61M) é igual à do 1 ao 100 (~3,61M). Do 1 ao 200: ~26,4M (era ~4,5M). Ex.: 10 → 11 = 1.448; 50 → 51 = 28.891; 100 → 101 = 104.864; 199 → 200 = 377.082.
- **Curva de Aura exponencial** (06/11/2026, substitui a de cima): `floor(20 + 7569,2 × (1,03216^(nível − 1) − 1))` (`XpBase`, `XpScale`, `XpGrowth`). O 1 → 2 = 20; do 190 ao 200 (~34,65M) = do 1 ao 160; o 199 → 200 (3.980.500) = 10x a Aura do andar 200 da Torre. Do 1 ao 200: ~126M. Ex.: 10 → 11 = 2.514; 50 → 51 = 28.145; 100 → 101 = 166.193.
- **Curva de Aura final de 06/11/2026** (substitui as de cima): `floor(XpBase + XpScale × (nível − 1)^XpExponent)` = 20 + 12,706 × (n−1)^2,3649. Calibrada pela Torre: andar 100 ≈ nível 60, andar 200 ≈ nível 110. Ex.: 10 → 11 = 2.314; 50 → 51 = 126.259; 100 → 101 = 666.109; 199 → 200 = 3.431.201.

#### Chance do teto do talento num ovo normal (sem Sorte e sem MinTalent; 12/11/2026)
Cada stat (Vida, Ataque, Velocidade) sorteia o teto separado (`BrainrotConfig.TalentBands`, `EggService.rollMaxOnce`). Desde 12/11/2026 (pedido do usuário) os 3 stats com 65+ num brainrot dão ~6%: 20–39 com 20,3%, 40–64 com 40,6%, 65–100 com 39,1% caindo aos poucos (65 ≈ 1,46%, 100 ≈ 0,78%). Antes eram 25/50/25% (os 3 com 65+ = 1,6%). O talento atual começa sorteado entre 0 e metade do teto.

| Teto | Chance |
|---|---|
| 20–29 | 10,2% |
| 30–39 | 10,2% |
| 40–49 | 16,2% |
| 50–59 | 16,2% |
| 60–64 | 8,1% |
| 65–69 | 7% |
| 70–79 | 12,3% |
| 80–89 | 10,3% |
| 90–99 | 8,6% |
| 100 | 0,78% |

Pelo menos: 50+ = 63,5%, 60+ = 47,2%, 65+ = 39,1%, 70+ = 32,1%, 80+ = 19,7%, 90+ = 9,4%, 95+ = 4,9%. Média ~58,6. Num brainrot (3 stats): os 3 com 65+ = 6%; algum com 90+ = 25,7%; os 3 com 100 = 1 em 2 milhões. O Ovo Cósmico (`MinTalent` 60) sorteia de 60 a 100 por igual; a Sorte de talento dá às vezes um 2º sorteio e fica com o maior.

### Tabela de stats

Stats de todos os brainrots (13/11/2026; Odin Lendário em 14/11/2026, stats × 1,308; Bobrito Lendário × 1,67 e Bombombini Mítico × 1,764 em 15/11/2026; Bobrito Vel 140, Ataque 145 e Vida 537 no mesmo dia; 17/11/2026: Glorbo Lendário × 1,384 e Giraffa Épica × 1,295 com metade do Ataque na Velocidade; 18/11/2026: Blueberrini Épico, Vida 150%, Ataque ~80% e Velocidade 50% da média dos Épicos), de `SpeciesConfig.Base`. Ver [Brainrots e ovos](ovos.md).

- **Mínimo:** nível 1, sem estrela, talento 0, tamanho 0, sem artefato (= o `Base`).
- **Máximo:** nível 200 (+398%), 3 estrelas (+100% na base), talento 100%, tamanho 400% (+200%), sem artefato = **mínimo × 15,96**.
- Mudar um stat = mudar o `Base` no `SpeciesConfig`; o máximo acompanha. Refazer esta tabela ao mudar.

##### Comum (9)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Pot Hotspot | 320 | 5.107 | 60 | 958 | 25 | 399 |
| Graipussi Medussi | 280 | 4.469 | 40 | 638 | 40 | 638 |
| Zibra Zubra Zibralini | 280 | 4.469 | 40 | 638 | 40 | 638 |
| Tracotucotulu Delapeladustuz | 280 | 4.469 | 40 | 638 | 40 | 638 |
| Brr Es Teh Patipum | 360 | 5.746 | 40 | 638 | 25 | 399 |
| Ta Ta Ta Sahur | 360 | 5.746 | 40 | 638 | 25 | 399 |
| Pakrahmatmamat | 280 | 4.469 | 50 | 798 | 25 | 399 |
| Bobrini Cococosini | 480 | 7.661 | 35 | 559 | 20 | 319 |
| Penguino Cocosino | 440 | 7.022 | 35 | 559 | 20 | 319 |

##### Incomum (8)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Espressona Signora | 400 | 6.384 | 70 | 1.117 | 35 | 559 |
| Gangster Footera | 400 | 6.384 | 70 | 1.117 | 35 | 559 |
| Orangutini Ananassini | 480 | 7.661 | 55 | 878 | 35 | 559 |
| Brri Brri Bicus Dicus Bombicus | 480 | 7.661 | 55 | 878 | 35 | 559 |
| Orcalero Orcala | 360 | 5.746 | 50 | 798 | 50 | 798 |
| Spioniro Golubiro | 360 | 5.746 | 50 | 798 | 50 | 798 |
| Garamararamararaman dan Madudungdung tak tuntung perkuntung | 440 | 7.022 | 55 | 878 | 35 | 559 |
| Ballerino Lololo | 700 | 11.172 | 80 | 1.277 | 10 | 160 |

##### Raro (5)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Rhino Toasterino | 520 | 8.299 | 95 | 1.516 | 45 | 718 |
| Bananita Dolphinita | 480 | 7.661 | 65 | 1.037 | 65 | 1.037 |
| Burbaloni Luliloli (Mítico desde 19/11/2026; números antigos, base nova 1700/80/100) | 800 | 12.768 | 55 | 878 | 30 | 479 |
| Cocofanto Elefanto | 800 | 12.768 | 55 | 878 | 30 | 479 |
| Il Cacto Hipopotamo | 760 | 12.130 | 55 | 878 | 30 | 479 |

##### Épico (4)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Trulimero Trulichina | 600 | 9.576 | 85 | 1.357 | 85 | 1.357 |
| La Vaca Saturno Saturnita | 1.000 | 15.960 | 75 | 1.197 | 40 | 638 |
| Blueberrini Octopussini | 1.190 | 18.992 | 55 | 878 | 38 | 606 |
| Giraffa Celeste | 777 | 12.401 | 45 | 718 | 104 | 1.660 |

##### Lendário (5)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Glorbo Fruttodrillo | 1.052 | 16.790 | 125 | 1.995 | 83 | 1.325 |
| Bobrito Bandito | 537 | 8.571 | 145 | 2.314 | 140 | 2.234 |
| Trippi Troppi | 840 | 13.406 | 115 | 1.835 | 115 | 1.835 |
| Odin Din Din Dun | 890 | 14.204 | 157 | 2.506 | 78 | 1.245 |
| Chimpanzini Bananini | 1.080 | 17.237 | 125 | 1.995 | 80 | 1.277 |

##### Mítico (5)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Bombombini Gusini | 1.060 | 16.918 | 140 | 2.234 | 160 | 2.554 |
| Boneca Ambalabu | 1.680 | 26.813 | 90 | 1.436 | 170 | 2.713 |
| Ballerina Cappuccina | 1.600 | 25.536 | 150 | 2.394 | 140 | 2.234 |
| Frigo Camelo | 1.920 | 30.643 | 135 | 2.155 | 75 | 1.197 |
| Lirilì Larilà | 1.600 | 25.536 | 130 | 2.075 | 105 | 1.676 |

##### Prismático (5)

| Brainrot | Vida mín | Vida máx | Ataque mín | Ataque máx | Velocidade mín | Velocidade máx |
|---|---:|---:|---:|---:|---:|---:|
| Tung Tung Tung Sahur | 2.200 | 35.112 | 280 | 4.469 | 150 | 2.394 |
| Morbura | 1.800 | 28.728 | 200 | 3.192 | 190 | 3.032 |
| Brr Brr Patapim | 2.840 | 45.326 | 160 | 2.554 | 120 | 1.915 |
| Morangofanto | 3.390 | 54.104 | 160 | 2.554 | 100 | 1.596 |
| Tralalero Tralala | 1.750 | 27.930 | 190 | 3.032 | 210 | 3.352 |
| Bombardiro Crocodilo | 1.600 | 25.536 | 185 | 2.953 | 170 | 2.713 |
| Cappuccino Assassino | 1.400 | 22.344 | 300 | 4.788 | 160 | 2.554 |

- 20/11/2026 (pedido do usuário): Tung 2.200 de Vida e 280 de Ataque (era 2.100/250); a última das 3 pancadas 3.5x sem estrelas (era 3x; 8.75x com 3★).

### Tamanho

Números todos juntos em Chances de tamanho. Ligado a Talentos e stats, [Campo de ovos](ovos.md), [Luta e Torre](pve.md) e [Cofre e vitrine](terreno.md).

Pedido do usuário em 12/11/2026. Cada brainrot tem um "stat" novo, o **tamanho**: de 0% a 400% a mais (`brainrot.Size`; sem o campo = 0; era até 200% na 1ª versão do mesmo dia). Não tem barra nem como melhorar.

#### De onde vem
- Dos ovos que nascem no campo do centro e dos ovos de evento. Cada ovo sorteia o tamanho (`SizeConfig.rollEgg`, `EggBands`). De 25 em 25%, cada faixa mais rara que a de baixo (12/11/2026, pedido do usuário: 175–200% com 5% e tudo refeito em volta; depois 175–200% = 2,5%, as de cima pela metade e 0,1% de 325% em diante; ver Chances de tamanho):
  | Faixa | Chance |
  |---|---|
  | 0% a 25% | 20,68% |
  | 25% a 50% | 18,23% |
  | 50% a 75% | 16,08% |
  | 75% a 100% | 12,87% |
  | 100% a 125% | 10,19% |
  | 125% a 150% | 8,58% |
  | 150% a 175% | 6,97% |
  | 175% a 200% | 2,5% |
  | 200% a 225% | 1,5% |
  | 225% a 250% | 0,95% |
  | 250% a 275% | 0,575% |
  | 275% a 300% | 0,35% |
  | 300% a 325% | 0,225% |
  | 325% a 350% | 0,1% |
  | 350% a 375% | 0,1% |
  | 375% a 400% | 0,1% |
- O número não aparece: o ovo fica maior no chão (2x com 200%, 3x com 400%; `EggVisualPerPercent`) e na cabeça de quem carrega (3x com 200%, 5x com 400%; `CarryVisualPerPercent`, porque 2x não parecia maior).
- Ovos de evento (12/11/2026): Ovo Cósmico, caixa do Bombardiro e Ovo da Natureza vêm com tamanho sorteado pelas mesmas faixas (`EggService:StoreEventEgg`). Os da Torre e do PvP, não.
- Balão do stat na mochila e no "i" mostra sempre "+X% de tamanho (N)", mesmo com 0% (12/11/2026).
- Guardado na mochila, o tamanho vai em `data.EggSizes[ovo]` (uma lista; o resto da contagem é de 0%). Na aba Ovos cada **tipo + tamanho** é um cartão ("83%", "83% · x2"); só ovos do mesmo tamanho se juntam. Abrir manda o tamanho escolhido (`OpenStoredEgg(ovo, tamanho)`). Os outros ovos (Torre, Cósmico...) não têm tamanho e mostram só "xN".
- A fusão mantém o tamanho da base.

#### O que muda
- **Força**: até +200% nos stats (Vida, Ataque, Velocidade), proporcional (200% de tamanho = +100%, 400% = +200%): `SizeConfig.statShare` (`BrainrotStats.breakdown`: `Size`/`SizeBonus`). A % é da **base** do stat (12/11/2026, pedido do usuário: base 1.000 com 400% = +2.000, não % do total com nível e talento). O balão dos stats na mochila e no "i" mostra "+X% de tamanho (N)".
- **Moedas/s do pedestal**: o mesmo +% (até 3x; `Gold.perSecond`). Por isso o `GoldMin` caiu pela metade (ver [Tabela de ovos e ouro](ovos.md)).
- **Nas lutas** (Torre, Chefão, PvP e o evento Arena): os stats são os mesmos de fora, com o tamanho inteiro (13/11/2026, pedido do usuário; de 12 a 13/11 valia a metade, `BattleShare`/`battleSize`/`forBattle`, apagados). Só o modelo muda: cresce um sexto do tamanho (`SizeConfig.BattleVisualShare`, `battleModelScale`: 400% = 1,67x; um quinto até 14/11/2026), também no visual dos chefes da Torre e na formação antes da luta. Fila da luta (`BattleController.layoutSide`): cada um ocupa `BattleHalfWidth` (0,75) stud a mais de cada lado por unidade de escala acima de 1, e a fila soma as larguras; o da frente fica sempre a `FRONT_X` (4,5) do centro, sem recuar pelo próprio tamanho (14/11/2026: a fila andou para a frente, o da ponta saía da tela) (espaços iguais; antes cada um multiplicava a própria distância por até +40%, e um grande no 2º lugar ia longe). Time que segue: de 300% para cima +20% de afastamento e de 350% para cima mais +20% (`FollowSpread`: 300% +170%, 350% +210%, 400% +230%). O do meio (atrás do dono) recua 1 stud a cada 100% do tamanho dele (`FollowBack`, `SizeConfig.followBack`; 400% = 4 studs; antes 2 a cada 50%). A defesa salva do PvP guarda o tamanho (`Z`).
- **Visual** (`SizeConfig.modelScale`, 1 + tamanho/100): até 5x no time que segue o jogador e no pedestal; na luta, pelo tamanho da luta (até 3x). Não muda no Coliseu, na academia nem nas telas.
- **Chefes da Torre**: 250% (mini chefe) e 400% (chefe), `TowerConfig.MiniBossSize`/`BossSize`. **Chefão** (15/11/2026, pedido do usuário): 300% no Fácil, 350% no Médio, 400% no Difícil e no Expert (`TowerBossConfig.Difficulties[n].Size`). Os dois só no visual, crescendo como um brainrot desse tamanho na luta (`battleModelScale`, sem o 3x forçado de antes, `SizeConfig.BossSize` apagado); a força continua a do `TowerConfig` / `TowerBossConfig`. O `TowerConfig.BossMinScale` saiu.

#### Nomes (a cada 66,7%)
Pequeno (0–66), Médio, Grande, Enorme, Golias, Titã (333–400). `SizeConfig.name` (1/6 do máximo cada).
- Mochila: no canto de cima à direita do cartão, embaixo do lugar da estrela; no detalhe, a linha "Tamanho: Golias (+150%) · +75% nos stats", entre a linha da raridade/teto dos talentos e a barra de Aura. Moedas/s: linha amarela própria "Moedas/s N" logo acima dos diamantes; o balão do mouse mostra "base X + Y% de tamanho (Z)" (12/11/2026).
- Pedestal: em cima do nome, em laranja com degradê.

"+50% de tamanho (todos)" e "Zerar tamanho (todos)" (botões rosa; `DevConfig.SizeAmount`). "Trocar os ovos do campo" sorteia o campo de novo na hora (`EggFieldService:Reroll`, só naquele servidor).

#### Time que segue (12/11/2026, pedido do usuário)
Com algum brainrot do time de 150% de tamanho para cima, os lugares da esquerda e da direita se afastam do meio: 150% → +60%, 200% → +80%, 250% → +130%, 300% → +150%, 350% → +170%, 400% → +190% (12/11/2026, mais afastados de 250% para cima; antes 250% → +110% e 300% → +130%) (refeito no mesmo dia; antes +40% acima de 150% e +65% acima de 300%). O de trás continua no meio. `SizeConfig.FollowSpread`/`followSpread`, usado no `FollowController` pelo maior do time.

O do meio recua pelo tamanho (1 stud a cada 100%) e, desde 16/12/2026 (pedido do usuário: o Tralalero de 400% atravessava o dono), pelo comprimento do corpo: a ponta da frente fica a pelo menos 3 studs do dono. O `FollowController` (`frontReach`) mede cada espécie + tamanho no modelo, contando só as peças na altura e na largura do dono. Exemplos em 400%: Tralalero recua 9,5 (era 4), Morangofanto 10,3, Lirilì 8,7. Espécie nova não precisa de número. `SizeConfig.FollowBack`/`followBack`.

#### Nomes e chances (conta de 12/11/2026)
| Nome | Tamanho | Chance de um ovo |
|---|---|---|
| Pequeno | 0–66% | 49,8% |
| Médio | 67–133% | 31,3% |
| Grande | 134–199% | 15% |
| Enorme | 200–266% | 2,8% |
| Golias | 267–333% | 0,8% |
| Titã | 334–400% | 0,26% |
- Ovos maiores (12/11/2026, pedido do usuário: +50% na conta, depois +100% sobre o original): no chão 200% = 3x e 400% = 5x (`EggVisualPerPercent` 0.01); na cabeça 200% = 5x e 400% = 9x (`CarryVisualPerPercent` 0.02).
- O ninho de gravetos do lugar cresce na mesma escala do ovo que nasceu ali: o servidor põe `NestSize` no lugar junto com o `Nest` (`EggFieldService` refill) e o `EggFieldController` monta o ninho com `EggHeight × eggScale(NestSize)`.
- Cartão da mochila (12/11/2026): embaixo do nome do tamanho (`SizeTag`), a porcentagem (`SizePercent`), na mesma cor laranja.
- 13/11/2026 (pedido do usuário): os ovos de prêmio de raridade garantida (Raro, Épico, Lendário, Mítico, do Mestre, Prismático) saem sempre de 125% para cima (`EggConfig` `MinSize`, `PRIZE_MIN_SIZE`; `SizeConfig.rollEgg(rng, mínimo)` sorteia só nas faixas de 125% para cima, com as mesmas chances entre elas: ~42% de 125–150%, ~31% de 150–175%, ~10% de 175–200%, ~15% de 200%+). Cósmico, Natureza e os do campo continuam com o sorteio inteiro.

- 13/11/2026 (pedido do usuário): todo Ovo da Natureza vem com 80% de tamanho ou mais (`EggConfig.NatureEgg.MinSize` 80). O `SizeConfig.rollEgg` corta a faixa onde o mínimo cai no meio (80–100% com 4/5 da chance da faixa 75–100%) em vez de pular para a próxima.
- 14/11/2026 (pedido do usuário): TODO ovo que não se compra (os de prêmio, de qualquer evento: Cósmico do Coliseu e da caixa do Bombardiro, Natureza, Torre, Chefão da Torre, PvP) vem com 80% de tamanho ou mais (`EggConfig.PrizeMinSizeFloor`, aplicado no `MinSize` de todo `EggConfig.Prizes`; os de 125% continuam com 125%). Ovos já guardados antes disso ficam com o tamanho que tinham.
- 14/11/2026 (pedido do usuário: "100% aleatório, acima de 80, sem nenhum peso"): ovos de evento/prêmio (`EggService:StoreEventEgg`) sorteiam o tamanho por `SizeConfig.rollEven`: qualquer inteiro do `MinSize` (80%; Torre/PvP 125%) até 400%, todos com a mesma chance, sem as faixas do `EggBands` (média ~240%). Ovos do campo continuam com as faixas.

- 15/11/2026 (pedido do usuário): dentro do centro do campo de ovos (`EggFieldConfig.LineApothem`), o time que segue usa `SizeConfig.battleModelScale` (1/6 do tamanho) e não afasta os lados (`FollowController`, modo "center").
- 16/12/2026 (pedido do usuário): todo Ovo Cósmico (Coliseu e Bombardiro) vem de 250% a 400%, qualquer tamanho com a mesma chance (`MinSize` 250 no `EggConfig`). Os já guardados ficam com o tamanho que tinham.

### Chances de tamanho

Os números do Tamanho num lugar só (12/11/2026; desde 21/11/2026: 80% dos ovos de 0 a 125%). Config: `Config/SizeConfig` (`EggBands`, `Names`, `FollowSpread`, `BattleShare`, `EggVisualPerPercent`, `CarryVisualPerPercent`) e `Config/EggFieldConfig` (`CarrySlowMin/Max`). Vale para os ovos do [Campo de ovos](ovos.md) e os ovos de evento ([Eventos e prêmios](eventos.md)).

#### Chance de cada faixa (de 25 em 25%)
Cada faixa é mais rara que a de baixo. Dentro da faixa, todo número inteiro tem a mesma chance.

| Faixa | Chance de cair nela | Chance de passar do fim dela |
|---|---|---|
| 0–25% | 26,73% | 73,27% |
| 25–50% | 19,78% | 53,49% |
| 50–75% | 14,64% | 38,85% |
| 75–100% | 10,83% | 28,02% |
| 100–125% | 8,02% | 20,00% |
| 125–150% | 8,04% | 11,96% |
| 150–175% | 5,95% | 6,01% |
| 175–200% | 2,01% | 4,00% |
| 200–225% | 1,44% | 2,56% |
| 225–250% | 0,86% | 1,70% |
| 250–275% | 0,52% | 1,18% |
| 275–300% | 0,31% | 0,87% |
| 300–325% | 0,17% | 0,70% |
| 325–350% | 0,23% | 0,47% |
| 350–375% | 0,23% | 0,24% |
| 375–400% | 0,24% | 0,00% |

Regra (21/11/2026, pedido do usuário): 80% de 0 a 125%, 4% de 200%+, 0,7% de 325%+, máximo 400%.
Tamanho médio de um ovo: ~73%.

#### Nome pelo tamanho
| Nome | Tamanho | Chance de um ovo |
|---|---|---|
| Minúsculo | 0–30% | 33,4% |
| Pequeno | 31–60% | 22,8% |
| Médio | 61–100% | 20,6% |
| Grande | 101–150% | 14,7% |
| Muito grande | 151–200% | 6,1% |
| Enorme | 201–250% | 1,5% |
| Gigante | 251–300% | 0,53% |
| Golias | 301–350% | 0,22% |
| Titã | 351–400% | 0,2% |

Faixas escolhidas pelo usuário em 12/11/2026 (`SizeConfig.Names` = `{ Name, UpTo }`; antes eram 6 nomes de 66,7% cada).

No cartão da mochila: o nome e, embaixo, a porcentagem, na mesma cor laranja.

#### O que o tamanho muda
| Tamanho | Stats e moedas/s | Na luta | Brainrot (time/pedestal) | Ovo no chão | Ovo na cabeça | Lentidão com o ovo |
|---|---|---|---|---|---|---|
| 0% | +0% | +0% | 1x | 1x | 1x | 25% |
| 100% | +50% | +25% | 2x | 2x | 2x | 37,5% |
| 150% | +75% | +37,5% | 2,5x | 2,5x | 2,5x | 43,75% |
| 200% | +100% | +50% | 3x | 3,2x | 3,2x | 50% |
| 300% | +150% | +75% | 4x | 5,2x | 5,2x | 62,5% |
| 350% | +175% | +87,5% | 4,5x | 6,7x | 6,7x | 68,75% |
| 400% | +200% | +100% | 5x | 9,2x | 9,2x | 75% |

Escala do ovo em faixas que vão somando (12/11/2026, pedido do usuário, `SizeConfig.EggScaleSteps`): +1% de escala por 1% de tamanho até 150%, 1,4% de 150 a 200%, 2% de 200 a 300%, 3% de 300 a 350% e 5% de 350 a 400%. Sem pulos (o pulo de 281% saiu).

- Na luta (Torre, Chefão, PvP, evento Arena) o tamanho vale a metade, nos stats e no modelo (`BattleShare` 0,5).
- A skill "Ovo leve" tira até 18% DA lentidão ([Árvore de skills](terreno.md)).
- Moedas/s: `Gold.perSecond` = Gold × (1 + tamanho/200). Ver [Tabela de ovos e ouro](ovos.md).

#### Time que segue: lados afastados
Pelo maior brainrot do time, a partir de: 150% → +60%, 200% → +80%, 250% → +130%, 300% → +150%, 350% → +170%, 400% → +190% (a distância dos lados até o meio; o de trás fica no meio).

#### Histórico do mesmo dia
1ª versão até 200% (60/30/8/2%); depois até 400% com 1,5% acima de 200%; depois 175–200% com 5%; depois tudo refeito de 25 em 25, com as faixas de cima subindo também (aprovado); depois 175–200% = 2,5%, as de cima pela metade e 0,1% de 325% em diante; por fim 85% dos ovos de 0 a 125% (esta tabela; o usuário escolheu entre 75% e 85%).
- Coliseu (12/11/2026, pedido do usuário): da porta do muro de fora para dentro (`MapConfig.Octagon.DoorApothem` 51, antes da rampa), o time que segue já fica pequeno (0,75, sem o Tamanho) e sem afastar os lados, igual na briga. Antes só encolhia ao entrar no octógono (apótema 30).

Ovo na cabeça (12/11/2026, pedido do usuário): o MESMO tamanho do ovo no chão (base 3,6 studs × a escala do chão); antes tinha base 2,4 e escala própria (até 11x), e o de 400% ficava bem maior na cabeça.

### Mutações

﻿# Mutações

#### Dados
- `brainrot.Mutation` = id em `Shared/Config/MutationConfig` (sem = normal). Sem migração (campo opcional).
- Por enquanto só **Dourado** (`Golden`).

#### Dourado
- **+25% nos atributos**: em cima de base + nível + talento + tamanho. O artefato vem depois e conta em cima disso (`BrainrotStats.breakdown`, campos `Mutation`/`MutationBonus`).
- **+200% de moedas/s** (3x) no pedestal: `Gold.perSecond`.
- **+200% de diamantes máximos** (3x; 23/11/2026): `MutationConfig` `DiamondBonus`, somado na hora por `Diamonds.max` (o `DiamondMax` salvo fica sem a mutação). Nasce cheio; fusão enche no máximo da mutação nova; migração 14 multiplicou os diamantes atuais dos que já tinham mutação (mochila e Depósito; anúncios do Correio não). Balão dos diamantes na mochila mostra a linha da mutação.
- Balões: linha "+25% Dourado (N)" nos atributos (mochila e janela do "i", `FullStats`), "+200% Dourado" nas moedas/s, linha amarela no detalhe, "✨ Dourado +25%" no balão da luta, "✨" no nome da luta/Arena e na coluna ⭐ da tabela.

#### Visual
- `MutationConfig.Look`: peça de cada cubo em Metal dourado com reflexo, textura tingida de amarelo e 50% transparente nos cubos sólidos (o metal aparece através). Cubos recortados com espessura (peça invisível, `Solid = false`, mais de 0,1 stud: bochechas do Tung) também viram metal; antes ficavam só com a textura tingida e saíam avermelhados. Planos finos continuam só textura.
- Modelo sempre por `BrainrotModel.forBrainrot(brainrot)`; a mutação viaja junto do `Stars` em toda entrada (Team JSON do `TeamService`, `UnitSpec` das lutas, roster da Arena/PvP/Torre).
- `Client/Controllers/MutationFxController` (etiqueta `Mutated`, só no Workspace e até 160 studs da câmera): passada de brilho na diagonal a cada `Fx.ShineEvery` (2 s desde 19/11/2026; também nos modelos de tela, ViewportFrame à vista: mochila, detalhe) e rajadas de brilhinhos dourados/brancos (sem brilhinhos no gráfico Baixo). O lugar de cada cubo na diagonal é medido uma vez, parado (`alongOf`, 21/11/2026): medido a cada quadro, a animação de correr tirava e punha os cubos na faixa e o Frigo Dourado do evento piscava branco. Tamanho do brilhinho = altura do modelo × `SparkleSize` (0,6 a 3,5 studs); o molde é refeito quando a escala do modelo muda (`emitterScale`, 24/11/2026: o time encolhe no terreno/centro/píer e o molde guardado do tamanho pequeno deixava os brilhinhos minúsculos no brainrot grande).
- Brainrot invisível na sua tela (casinha do olho, opacidade 0 das Configurações, longe demais) não brilha: sem brilhinhos nem passada (`BrainrotOpacity.baseFor` ≥ 1; 24/12/2026, pedido do usuário).
- Ícone (desenho do usuário, 16x16, em `Client/UI/PixelIcon` "Golden", sem upload; `PixelIcon.snapped` = cada pixel da arte em pixels INTEIROS da tela, senão saía torto) AO LADO da estrela, na altura do meio dela: à esquerda quando o selo está à direita (cartões da mochila), à direita quando está à esquerda (`StarBadge.apply(..., mutação)`); em cima da cabeça ao lado da estrela (`HeadStar.set(..., mutação)`). Original e versão 16x em `assets/ui/mutations/` (subir como imagem foi bloqueado pela permissão em 19/11/2026).

- "Tung Dourado (na frente)" — modelo só no seu cliente (`Client/UI/BrainrotPreview`).
- "Mochila: +1 Tung Dourado" — `DevService` `GiveGoldenTung`.

#### Ícone na tela (19/11/2026, testado no Play)
- 1,4x o pixel da estrela (`StarBadge` `ICON_SCALE`): com o mesmo pixel virava borrão (1 pixel da tela por pixel da arte).
- `PixelIcon.snapped`: o Offset do UDim2 é INTEIRO no Roblox (fração cortada: saíam pixels de 3 com passo de 4). Os pixels ficam numa tela interna `Canvas` com UIScale = 1 ÷ a escala de fora, então 1 de offset = 1 pixel da tela. Refaz quando o tamanho chega (sinal de AbsoluteSize + tentativas a cada 0,1 s; antes ficava sem pixels).
- Os pixels levam o atributo `KeepColors`: o modo escuro da mochila (`Client/UI/DarkMode`) não troca (o branco virava a cor do fundo).

#### Nome na plaquinha do pedestal (23/11/2026, pedido do usuário)
- Brainrot exposto com mutação: linha "Dourado" (na cor `MutationConfig.Golden.Color`) ou "Arco-íris" (animada como o Prismático, `RarityPaint` "Secret") entre o nome e a raridade (`ShowcaseService` `addNameplate`, `MUTATION_ROW`). A plaquinha cresce para cima, as linhas de baixo ficam no lugar.
- O pedestal remonta o brainrot quando a mutação muda (`Rendered.mutation`).

#### Dourado nos ovos (19/11/2026, pedido do usuário)
- Todo ovo tem 2% de sair Dourado: `MutationConfig.EggChance.Golden` + `MutationConfig.rollEgg`, sorteado no `EggService:Grant` e passado ao `BrainrotService:Create(..., mutação)`. A Sorte não mexe.
- Na animação de abrir ovo aparece "DOURADO!" no fim, com brilhinhos e anel dourados ([Brainrots e ovos](ovos.md)).
- Fusão de estrelas (19/11/2026, pedido do usuário): Dourados entre a base e as 2 cópias → chance de a base sair Dourada: 1 = 30%, 2 = 60% (era 70% até 24/11/2026), 3 = 100% (`FusionConfig.GoldenChance`, `FusionRules.goldenChance`, sorteio no `FusionService`). Base Dourada com cópias normais = 30% de continuar Dourada (pode perder). A máquina mostra "Chance de sair Dourado" na prévia e o resultado no aviso. Estrelas e fusão

#### Fusão e mina (20/11/2026, pedido do usuário)
- Toda fusão de estrelas sem Dourado: 2% de a base virar Dourada (`FusionConfig.GoldenBaseChance`).
- Com Dourado: 30%/60%/100% por quantidade + 20% por estrela de cada Dourado (`GoldenStarBonus`; estrelas de antes da fusão), até 100%. Um Dourado 2★ sozinho = 70%.
- **06/12/2026** (pedido do usuário, vale por cima das duas linhas de cima): 40% por brainrot com a mutação na fusão (base ou cópia), sem olhar estrelas: 1 = 40%, 2 = 80%, 3 = 100% (`GoldenChance` { 0.4, 0.8, 1 }, `GoldenStarBonus` 0). Fusão 3★ continua 70% (`MaxStarFusion.MutationPass`).
- Mina: Dourado dá +50% de Sorte da mina (`MineConfig.Expedition.Luck.Golden`) e +2 itens / +1 caixa (`Amount.GoldenItems`).

- Rebirth (20/11/2026): cada rebirth multiplica a chance de mutação por +20% (ovo e fusão; `RebirthConfig.mutationMultiplier`). Ver [Rebirth](terreno.md).

#### Arco-íris (20/11/2026, pedido do usuário)
- `MutationConfig.Mutations.Rainbow`: +50% nos atributos, +500% de moedas/s, +500% de diamantes máximos (23/11/2026); ícone = desenho do usuário (arco-íris saindo da nuvem, `PixelIcon` "Rainbow"), nos mesmos lugares do Dourado (`StarBadge`, `HeadStar`).
- **Uma mutação por brainrot**: Arco-íris e Dourado nunca juntos. Ordem `MutationConfig.ByRarity` (Rainbow, Golden): o sorteio tenta a mais rara primeiro e para na primeira que sai.
- Ovo: `EggChance.Rainbow` 0,3% (× rebirths).
- Fusão: `FusionRules.mutationChance(id, ...)` = a mesma conta do Dourado (30/60/100% pelo número de cópias com ela + 20% por estrela delas); sem nenhuma com ela, `FusionConfig.MutationBaseChance` (Arco-íris 0,3%, Dourado 2%). `FusionRules.rollMutation` sorteia; a base fica só com a que saiu (nenhuma = perde a que tinha). Resultado `result.Mutation = { Had, Got, Involved }`.
- **Dourado + Arco-íris na mesma fusão** (regra do usuário, 23/11/2026): pode misturar. Cada mutação tem a própria chance pela conta acima (ex.: 2 Dourados + 1 Arco-íris = Dourado 60%, Arco-íris 30%, mais as estrelas).
  - **Um dado só** (26/11/2026, pedido do usuário; antes eram dois dados e Arco-íris 55% + Dourado 55% dava 20% de sair sem nada): `FusionRules.mutationOdds` faz fatias, Arco-íris primeiro e o Dourado no que sobra até 100%; `rollMutation` cai nelas com um número só. Ex.: 55% + 55% = Arco-íris 55%, Dourado 45%, nada 0%. Somando menos de 100% sobra a fatia do nada. A tela da Fusão mostra as fatias.
- Visual: `Look.Rainbow` (`BrainrotModel.paintRainbow`): o corpo inteiro na mesma cor do arco-íris, mudando junto (`Spread` 0, pedido do usuário; saturação 35% menor e brilhinhos de cor sorteada, `SparkleRandomHue`); no mundo e nas telas a cor muda (`MutationFxController`, 20 vezes por segundo), passada de brilho branca por cima, brilhinhos coloridos.
- Abrir ovo: "ARCO-ÍRIS!" em arco-íris (`RarityPaint.rainbow`), momento épico em qualquer raridade.
- Mina: o Arco-íris ainda não tem bônus próprio na expedição (o Dourado tem `GoldenItems`/`Luck.Golden`).
- Textura opaca no Arco-íris (20/11/2026): com textura meio transparente, cubos sobrepostos (peito/barriga do Tung) mostravam duas texturas empilhadas = faixa de outra cor que andava com a animação. Cor só pela tinta (`TintSaturation` 0,49).
- Highlight do Arco-íris (20/11/2026): a cor viva vem de um `Highlight` por cima do modelo (`Look.Rainbow.HighlightFill` 0,59 (era 0,45; 25% menos), `HighlightSaturation` 0,85; só no mundo, até 20 ao mesmo tempo, `MutationFxController`), porque a tinta multiplica a textura e escurecia o Tung. Tinta leve (0,25), cor 50% mais rápida (`Speed` 0,525; depois 20% mais lenta, 0,42). Nas telas (mochila) só a tinta: Highlight não aparece em ViewportFrame. Abrindo ovo (pasta `HatchStage` na câmera), só o brainrot do ovo tem Highlight: os de fora passavam por cima do brilho transparente do fundo e viravam silhuetas.
- **Listras** (21/11/2026, pedido do usuário, "como um shader"): no lugar do corpo inteiro numa cor, listras do arco-íris na diagonal passando pelo corpo (`Look.Rainbow.Spread` 1 = uma volta do arco-íris do pé ao alto). Cada face (`Texture`) pega a cor do lugar dela (`BrainrotModel.alongOf`, medido uma vez parado, cache `alongOf` no `MutationFxController`): as listras ficam mais finas que os cubos. Highlight desligado (pinta o modelo inteiro de uma cor só e apagava as listras; `HighlightFill`/`HighlightSaturation` tirados do config, o código continua). Tinta mais forte: `TintSaturation` 0,6 (era 0,25). Limite: sem shader no Roblox, a menor listra é uma face de cubo; textura escura (Tung) fica mais apagada sem o Highlight.
- **Degradê no modelo inteiro** (21/11/2026, mais tarde, pedido do usuário: "o modelo inteiro como uma coisa só", sem faixas duras): cada face sólida ganha um `Texture` "RainbowStripe" por cima (55% transparente desde 21/11/2026, 30% mais fraco a pedido do usuário; era 35%; `Stripes.Transparency`) com o degradê do arco-íris de `tools/paint_rainbow_stripes.py` (`assets/ui/mutations/RainbowSum.png` e `RainbowDiff.png`, vai e volta pelas cores). `BrainrotModel.addStripes` calcula, pela posição da face no MODELO parado, o ladrilho (1/|a|, 1/|b|) e qual imagem (Sum = f(x+y), Diff = f(x−y)); `moveStripes` anda o `OffsetStudsU` pela fase (MutationFxController, 20 vezes por segundo; vale depois do `ScaleTo`). Resultado: o arco-íris passa de um cubo para o outro sem emenda, na diagonal `Stripes.Direction`. Sem os ids das imagens volta para a cor por face. Por baixo: textura com as cores do brainrot (`Tint` branco). Direções u/v de cada face em `FACE_AXES` (do `bbmodel_to_luau.py`; Bottom é palpite). O `BlockAnimController` não mexe nesses Texture. Peça só de textura (invisível, ex.: boca do Bombardiro; 26/11/2026, pedido do usuário) não ganha listra (cobriria os buracos): as texturas dela levam o atributo `RainbowFace` e são tingidas na cor do lugar (`BrainrotModel.tintFaces`), andando junto no `MutationFxController` (`entry.faces`); o desenho pega o arco-íris e os pixels transparentes continuam vazados. Mesma conta das listras (26/11/2026, bug do usuário: andava num ritmo diferente): `StripeStart` do centro da face pela `Stripes.Direction`/`Spread`, cores da imagem (`faceTint`, `STRIPE_COLORS`), força = 1 − `Stripes.Transparency`.
- Mina por mutação (20/11/2026): `MineConfig.Expedition.Amount.MutationItems` (Dourado +2, Arco-íris +4 itens; caixas metade), `Luck.Mutation` (+50% / +150%), `Return.Mutation` (+5% / +15% de voltar). Carrinhos com estrela e ícone da mutação em cima (`HeadStar`, `MineController.drawCart`).

- **Dourado 20% mais fraco** (25/12/2026, pedido do usuário; ficou 40% por algumas horas e ele voltou para 20%): metal + degradê cobriam 80% da pintura do brainrot, agora 64% (`TextureTransparency` 0,44, `Stripes.Transparency` 0,64, `FaceMaskTransparency` 0,56, `Tint` 255, 225, 107). A casca dos ovos (`EggLook`) não mudou; os enfeites dos ovos Dourados usam o `Look` e também ficaram mais fracos. Os mesmos números ficam no `tools/thumbs/render.py` (`GOLD_*`). Fotos dos brainrots
- **Degradê dourado** (18/12/2026, pedido do usuário: "a imagem do arco-íris, mas dourada", mantendo o brilho branco): `Look.Stripes` do Dourado = camada "MutationStripe" por cima do metal (`BrainrotModel.addStripeLayer`, mesma conta das listras do Arco-íris; imagens `assets/ui/mutations/GoldSum.png`/`GoldDiff.png` de `tools/paint_rainbow_stripes.py --mutation gold`, tons de ouro sem branco). Anda pela fase (`BrainrotModel.stripeSpeed`, 0,42 volta/s). A passada de brilho branco continua: a peça e a textura de baixo clareiam e a camada fica `ShineFade` (85%) mais transparente na faixa, então o branco aparece por cima do dourado. Faces só de textura (máscara dourada) ganham a cor do lugar no degradê (`MutationStripeFace`, `Stripes.Colors` = as da imagem). Sem os ids = só o metal de antes. Ovo Dourado: a imagem na película dele, girando (`EggLook.Texture`; até 30/12/2026 era uma 2ª película por cima da de metal).

#### Ovo Dourado / Arco-íris (21/11/2026, pedido do usuário)
- Ovos com mutação no campo (1% / 0,5% por troca): sempre dão brainrot com a mutação do ovo (`MutationConfig.rollMutatedEgg`; o Dourado ainda com 0,3% × rebirths de Arco-íris). Visual do ovo em `EggLook` de cada mutação (`EggModel.applyMutation`, película por cima da casca; `MutationFxController` com o atributo `MutationEgg`). Detalhes em [Campo de ovos](ovos.md).
- **Uma película só por ovo** (30/12/2026, o usuário viu o Dourado piscando): o ovo Dourado tinha duas películas transparentes (metal e degradê) com o mesmo centro. O Roblox desenha peça transparente da mais longe para a mais perto; com as duas à mesma distância a ordem pode trocar de um quadro para o outro (causa deduzida pelo código, falta o usuário confirmar no Play). Agora é uma película só, com o degradê, e o clarão sai do `ShineTint`/`ShineTransparency` (`EggLook`). No Cristal e no Diamante mutados a casca transparente some e a película fica no lugar dela, com o miolo por dentro (`EggFx` `mutateFx`), pelo mesmo motivo. Regra: nunca duas peças transparentes com o mesmo centro.

- **Enfeites do ovo mutado** (22/11/2026, pedido do usuário: o Ovo de Cristal Dourado/Arco-íris só tinha o ovo do meio mudado): `EggFx.attach` lê o atributo `Mutation` do ovo e passa os enfeites por `BrainrotModel.applyMutation` (metal dourado / degradê do arco-íris; Neon continua Neon, miolo de malha tingido). A pasta `EggFx` ganha a etiqueta `Mutated` com `PrimaryPart` = `Anchor`, então o `MutationFxController` dá a passada de brilho, brilhinhos e o arco-íris andando nela.
- **Ovo de Diamante mutado** (22/12/2026, pedido do usuário): a película dourada/arco-íris não gira sozinha; ela segue o miolo da gema, que só anda com a câmera e com o movimento do ovo (atributo `LayerTurn` do Model, posto pelo `EggFx` Diamond e lido pelo `MutationFxController`). Nos outros ovos ela continua girando.
- 22/11/2026 (pedido do usuário): parte vazada/transparente continua com a mesma transparência na mutação (antes o `applyMutation` enchia todo cubo recortado grosso, e o capacete da Giraffa Celeste virava um cubo de ouro). Cubo com menos de 80% das faces desenhado (ou vidro) leva `Glass = true` no `Config/BlockModels/<Id>` (`tools/bbmodel_to_luau.py` `HOLLOW_COVERAGE`; `glass=True` do modelgen também), vira o atributo `Glass` na peça e a mutação só tinge. Marcados: capacete da Giraffa, 4 cubos do Bombardiro, 1 do Patapim, 2 do Glorbo. Bochechas do Tung (90%) continuam metal.
- 25/11/2026 (bug do usuário: bloco rosa no Bombardiro Arco-íris): cubo recortado grosso só vira metal/opaco se tiver textura nas 6 faces (`closedBox` no `BrainrotModel.applyMutation`). Caixa aberta (cubos 17 e 29 do Bombardiro, 25 e 36 do Lirilì, só 3 faces) fica só tingida; antes as faces sem textura apareciam na cor da peça.
- **Folhas 2D com o efeito inteiro: plaquinhas** (23/12/2026, pedido do usuário: folhas da Morbura e boca do Bombardiro; vale por cima das linhas de máscara e de "só a tinta" acima): imagem por cima de imagem nunca respeita os buracos do desenho. Agora, só no brainrot com mutação, cada peça recortada vira peças finas no formato exato dos pixels (`BlockModel.solidify`, `Config/CutoutPlates` gerado por `python -I tools/cut_plates.py`), que recebem o mesmo metal, degradê e brilho do corpo. 27 espécies.
  - Rosto (olhos, sobrancelhas) fica como imagem: `KEEP_BONES`/`KEEP_CUBES`. Fundo da boca do Bombardiro leva a mutação como o resto (24/12/2026, pedido do usuário; era escuro). Nas laterais da boca o pedaço quase preto da folha virou buraco (`MOUTH_CUBES`): pintado ou escuro, parecia uma placa solta no canto; agora se vê o lado de dentro da boca.
  - **Sem espessura à vista** (24/12/2026, pedido do usuário: "volte a ser 2D"): as plaquinhas têm 0,002 stud (`PLATE_STUDS` no `BlockModel`; eram 0,02, e nos brainrots grandes dentes, pelos e folhas pareciam blocos). Nunca engrossar de novo.
  - Folha encostada no corpo acende na passada de brilho junto com o cubo de trás (atributo `PlateHost`), senão a silhueta dela aparecia.
  - **Faces quase coladas** (24/12/2026, pedido do usuário: boca do Bombardiro e do Tralalero, retalhos em volta do olho): o Roblox desenha a imagem de uma face um pouco à frente dela, então a face escondida a menos de uns 0,02 stud atrás de outra aparecia por cima, pintada duas vezes. `python -I tools/cube_insets.py` (rodar DEPOIS do `cut_plates.py` quando um modelo mudar; `--report` lista) gera `Config/CubeInsets`: a face de trás anda para dentro até sobrar 0,022 stud. Vale só no modelo com mutação (`BlockModel.build(id, true)`, atributo `SolidRig`, que o `BlockAnimController` lê). **Nariz do Glorbo** (24/12/2026, bug do usuário): o recuo abria uma fresta embaixo da peça apoiada na face; agora a de trás só recua até onde não abre fresta e a da frente cresce no resto. E a imagem da face coberta vazava na emenda como um pontilhado: ela sai de onde outra peça cobre (`Config/CoveredFaces`, gerado pelo mesmo script), e o pedaço à vista fica numa plaquinha.
  - **Peças do rosto guardadas dentro da cabeça** (01/01/2027, bug da Morbura Dourada; também Sharex e Tung): expressão, boca ou pálpebra que troca por peça = grupo em `Faces` no `BlockAnimConfig` (o `BlockAnimController` só deixa a da vez para fora e manda as outras para o fundo da cabeça) e linha em `FACES_AWAY` do `tools/cube_insets.py`. Conferir: `lune run tools/battlesim/face_check`. No mesmo dia, olhos do Penguino com mutação: o ajuste os punha atrás da pele, porque contava o fundo do bico, que fica encostado na cabeça (`buried`).
  - **Folha que forra uma face sem imagem vai para a frente** (24/12/2026, print do usuário: o miolo preto do pneu da Boneca Ambalabu ficou dourado): o `cube_insets.py` empurrava as 4 folhas pretas para trás do ouro. Agora elas ficam à vista, como antes.
  - **Boca guardada dentro do queixo estreita junto com ele** (31/12/2026, print do usuário: riscos laranja no queixo do Tung Dourado): o recuo estreitava só o queixo e a beirada das bocas de careta furava os lados. Regra no `solve` do `cube_insets.py`.
  - O modelo pintado fica guardado por espécie + mutação (`BrainrotModel.build`). Quem anda com as plaquinhas é o `BlockAnimController`.
  - **Modelo ou atlas mudou = rodar o `cut_plates.py` de novo.** E refazer as fotos (Fotos dos brainrots).

#### Sprays de mutação (24/11/2026, pedido do usuário)
- Dois itens, saem dos baús desde 25/11/2026 (os dois Prismáticos desde 28/11/2026, pedido do usuário; o Dourado era Mítico): **Spray Dourado** (Prismático, 🟡) e **Spray Arco-íris** (Prismático, 🌈). Usar = escolher um brainrot na mochila (modo de escolha, aviso "Escolha o brainrot para o ..."), confirmar com a chance e o servidor sorteia: 90% sem estrela, 70% com 1★, 50% com 2★, 30% com 3★. Deu certo = `brainrot.Mutation` vira a do spray (diamantes atuais ficam, o máximo cresce); falhou = nada muda. O spray é gasto nos dois casos.
- Recusa sem gastar: brainrot que já tem essa mutação ou uma mais rara (Arco-íris não vira Dourado), ou que está na mina. Spray Arco-íris num Dourado troca para Arco-íris.
- **Máscara branca nas peças só de textura** (26/11/2026, bug do usuário: boca do Bombardiro Arco-íris estranha): a tinta que multiplica só escurecia textura escura (boca verde-escura), diferente da listra do corpo, que MISTURA por cima. Agora a face ganha uma cópia `RainbowMask` com a máscara branca do atlas (mesmos furos; `tools/paint_mutation_mask.py` → `<atlas>_mask.png`), na cor do arco-íris e com a transparência da listra (`Stripes.Transparency`): cor = textura × 0,55 + arco-íris × 0,45, igual ao corpo. Ids em `Config/MutationMasks` (atlas → máscara); atlas sem máscara = tinta antiga. Bombardiro: máscara subida (`rbxassetid://135700007896643`); conferido no Studio: boca e hélice no arco-íris igual ao corpo. 13/12/2026: chegou a ficar 0,25 (`Stripes.MaskTransparency`) e a boca ficava mais forte que o corpo; voltou para a transparência da listra (bug do usuário).
- 08/12/2026: nome nas lutas (turnos, Arena) e na tabela de brainrots com o emoji da mutação (`MutationConfig.suffix`: ✨ Dourado, 🌈 Arco-íris); antes era ✨ em todas.
- 17/12/2026: máscaras dos outros 25 brainrots chegaram a ser feitas e subidas, mas o usuário pediu para voltar: as folhas/bocas 2D deles ficam como eram (só a tinta). Só o Bombardiro tem máscara.
- 17/12/2026 (bug do usuário, print do Bombardiro): a boca/dentes Dourados dele ficavam chapados e mais claros que o corpo porque ele era o ÚNICO com máscara no Dourado, e ela cobria 75% (`FaceMaskTransparency` 0,25). Agora 0,4 = 60% dourado + 40% textura, a mesma mistura do corpo; (só ele tem máscara).

#### Espécie que nunca é normal (25/12/2026, pedido do usuário)
- O Beegy é sempre Dourado ou Arco-íris (`MutationConfig.SpeciesDefault`), e o Dourado dele fica com a pintura dele, só com os brilhinhos (`OwnLook`). [Habilidade Que Vergonha](combate.md)

### Estrelas e fusão

A **Máquina de Fusão** fica na praça de fusão (`FusionArea/Machine/PromptPoint`). Ela tem o prompt "Fundir", e o botão de teleporte "⚗️ Fusão" leva até ela (ver [Telas do jogo](fluxo.md)). Volta para Brainrot Fighter.

#### O modelo (08/11/2026, foto de referência do usuário; no lugar da moka gigante)
- Três tanques de líquido rosa: a **base** atrás e as duas **cópias** dos lados, como na tela de fusão. Pedestal com o orbe dourado no meio, painel "FUSÃO" na frente e plataforma octogonal brilhante onde o jogador para.
- Interpretação nossa, sem copiar o visual do outro jogo: deck octogonal de borda listrada, orbe e painel são daqui.
- Peças simples (cilindro, bloco, cunha, bola), sem malha, salvas no mapa e editáveis à mão (Mapa - Studio e Git). O usuário ajustou à mão: tirou a plataforma (`Pad`), o painel (`Console`), o vidro e o orbe, deixou um cilindro de líquido por tanque e trouxe o deck 8 studs para a frente. Sub-Models atuais: `Deck`, `Pedestal`, `TankBase`, `TankCopyA`, `TankCopyB` (140 peças). **O que vale é o que está no Studio**: conferir antes de escrever código que dependa de uma peça.
- O código só usa o `PromptPoint`, filho direto do `Machine`, agora na frente do deck. Não renomear nem colocar dentro de um sub-Model.
- Bolhas: Neon opaco, etiqueta `Rise` (`Client/WorldFxController`). Metade fica para fora do líquido, senão o Neon cobre, e as pontas do caminho ficam escondidas dentro do prato e do colarinho. O orbe usa `Bob`.
- Prompt só com "Fundir", sem o nome da máquina em cima (08/11/2026, pedido do usuário).
- Texto flutuante "Fusão" (`Client/FusionLabelController`, `FusionConfig.Label`): `BillboardGui` sempre virado para a câmera, com letras brancas e borda escura mais grossa embaixo. Aparece com a câmera a até 80 studs do prompt (medido da câmera, pedido do usuário). Tem o tamanho cheio até 20 studs e encolhe até 50% no limite. A borda é o contorno das letras somado a uma cópia escura deslocada: sem o contorno das letras, aparece uma linha clara no meio da sombra (Conceitos de Roblox).
- Anel de luz roxo no chão embaixo do prompt, igual ao do Cofre (`FusionConfig.RingColor`/`RingRadius`). O `FusionService` acha o chão com um raio a partir do `PromptPoint`, cria uma peça invisível ali e marca com `AreaRing`. Ela não fica salva no mapa, então o anel acompanha o `PromptPoint` se ele for movido no Studio.
- A moka antiga está no histórico do Git (`map/FusionArea.rbxmx`, commit `c4e02bd`).

#### Regra atual (05/11/2026, pedido do usuário)
**Alvo + 2 cópias da mesma espécie e com as MESMAS estrelas → o alvo ganha +1 estrela.**
- O alvo **mantém os talentos dele** (atual e teto), o nível e a habilidade.
- **Nível** (13/11/2026, pedido do usuário; `FusionRules.inheritLevel`): o alvo ganha metade do nível de cada cópia (para baixo), até o 200. Ex.: alvo nível 1 + duas cópias nível 200 = 200. A prévia da máquina mostra "Nv X → Y" e os stats já com o nível novo.
- **Tamanho** (13/11/2026, pedido do usuário; `FusionRules.inheritSize`; regra de 23/11/2026, `FusionConfig.SizeInherit` `{ Base = 0.04, Share = 0.2 }`): cada cópia dá 4% do tamanho dela + 20% da diferença (06/12/2026, pedido do usuário; 15% de 28/11 a 06/12, antes 20%) quando é maior que a base (diferença com a base de antes da fusão), até 400%. Ex.: base 100%, duas cópias de 200% → +46% (8 + 15 de cada). Ganho máximo de +90% por fusão (`MaxGain`, 28/11/2026, pedido do usuário; **não aparece em nenhum texto, nem no patch note: o usuário explica**). A máquina explica numa linha das informações. O máximo de diamantes é refeito pelo tamanho novo e enche. Servidor e prévia usam o mesmo `FusionRules.fused` (estrela, nível, tamanho, diamantes); a prévia mostra "Grande 120% → Enorme 240%" na 1ª linha. Sem texto de explicação na máquina (pedido do usuário: só a prévia). Nível em `FusionConfig.LevelInherit` (0,5).
- As 2 cópias somem. Elas não podem estar no time nem travadas.
- No máximo **3★** (`BrainrotConfig.MaxStars`, 05/11/2026). A 1ª e a 2ª estrela valem +25% da base dos stats cada, e a última vale **+50%** (total de +100%; ver Talentos e stats). Quem tinha 4 ou 5 caiu para 3 na migração 5.
- **Cópias passam talento máximo** (13/11/2026, pedido do usuário; `FusionRules.inheritTalents`, `FusionConfig.TalentInherit`): cada cópia sorteia UM stat em que o teto dela é maior que o do alvo, sem repetir o stat da outra cópia; o teto do alvo nesse stat sobe 20% da diferença, arredondado para baixo, pelo menos 1 (14/11/2026, pedido do usuário; `TalentInherit.Share`/`Min`; antes sorteado entre metade da diferença e o teto da cópia). Ex.: alvo 50%, cópia 100% → 60%; alvo 50%, cópia 52% → 51%. Cópia que não é melhor em nenhum stat não passa nada. **Regra nova de 20/11/2026 (pedido do usuário), vale por cima:** cada cópia sorteia UM stat em que a base ainda não tem 100% (pode repetir o da outra cópia) e a base ganha 5% do talento máximo da cópia nesse stat (`TalentInherit.Base`) + 20% da diferença se a cópia for melhor (`Share`), arredondado, mínimo 1, até 100%. Ex.: base 50%, cópia 80% → 60%; base 90%, cópia 40% → 92%. Toda cópia passa algo enquanto a base não tiver 100% nos 3. O talento atual não muda. A máquina explica numa 5ª linha, a prévia diz "📈 Talento máximo vai subir" ou "continua igual" e o aviso depois de fundir mostra cada stat ("50% → 82%").
- **Moedas/s e diamantes também crescem** (13/11/2026, pedido do usuário): o máximo de diamantes (`Diamonds.max` = `DiamondMax` × (1 + `StarBonus`)) e as moedas/s (`Gold.perSecond`) ganham a mesma % das estrelas que os stats, calculado na hora (vale para quem já tinha estrela). Subir de estrela na fusão **enche os diamantes** até o máximo novo (`FusionService`). A prévia da máquina mostra 💰/s e 💎 antes → depois; na mochila o balão de Moedas/s e de Diamantes mostra "base + X% de estrelas + Y% de tamanho".
- Na mochila, o cartão de quem tem estrela mostra o selo de 1, 2 ou 3 estrelas no canto de cima à direita (pixel art do usuário, `BrainrotConfig.StarIcons`).
- Preço em **diamantes** (desde 06/11/2026; antes moedas): `FusionConfig.StarPrice[raridade do alvo] × (estrela que ele vai ganhar)`. 1ª estrela: Comum 50, Incomum 100, Raro 250, Épico 400, Lendário 800, Mítico 2000, Secreto 5000; a 2ª custa o dobro e a 3ª o triplo.
- Só funciona perto da máquina, a até 22 studs (`FusionConfig.MaxDistance`).
- **Fusão 3★** (06/12/2026, pedido do usuário): base 3★ + **1** cópia 3★ da mesma espécie (`FusionConfig.MaxStarFusion`, `FusionRules.need`/`isMaxFusion`). A base continua 3★; ganha 25% do talento MÁXIMO da cópia em cada atributo (até 100), 25% do tamanho dela (sem o teto de +90%) e metade do nível (`LevelInherit`). Mutação: a da cópia passa com 70% (`MutationPass`, × rebirths) se for mais rara que a da base; a da base nunca se perde; ninguém com mutação = a chance pequena de sempre (`FusionRules.mutationOdds`). Preço próprio em diamantes pela raridade da base (`MaxStarFusion.Price`): Comum 5K, Incomum 8K, Raro 12,5K, Épico 20K, Lendário 32K, Mítico 50K, Prismático 75K. Tela: um quadro de cópia só, base "ganha talento e tamanho", prévia com o talento novo de cada atributo, 6ª linha na explicação. Aba própria **Melhorar** na máquina (07/12/2026, pedido do usuário; entre Brainrots e Artefatos): só ela lista as bases 3★, a aba Brainrots não mostra mais 3★ (`FusionController` `drawn.Upgrade`; atalho `SelectTarget` num 3★ abre nela).

#### Na tela (`Client/Controllers/FusionController`)
1. Escolha o ALVO. Os que já dá para fundir vêm primeiro, marcados com "✅".
2. Escolha as 2 cópias na lista, **à mão**: nada é marcado sozinho (pedido do usuário, 05/11/2026). O alvo **continua na lista**, em primeiro, com a etiqueta roxa "base", e as cópias escolhidas ganham a etiqueta azul "cópia 1" e "cópia 2". Tocar no "base" da lista tira o alvo.
   - Os cartões mostram "Nv X · Y%" (a mesma % de talento da mochila) e o selo de estrelas.
3. Tocar num quadro cheio tira o brainrot dele. No quadro do ALVO, isso tira as cópias junto. Tocar numa cópia marcada na lista também desmarca.
4. A prévia mostra as estrelas e os stats de antes e depois. Depois é só apertar "⭐ FUNDIR". Depois de fundir, **tudo é desmarcado** e a escolha volta para o alvo.

Atalho para testes: `PlayerGui.Fusion:SetAttribute("SelectTarget", id)`.

#### Código
- `Shared/Brainrot/FusionRules`: as mesmas regras no servidor e no cliente (`canUseCopy`, `canUpgrade`, `starCandidates`, `starCopies`, `validStarChoice`, `price`).
- `FusionService`: um remote só, `FuseStars(alvo, cópias)`.
- `BrainrotConfig.MaxStars = 3`, `StarBonus = { 0.25, 0.5, 1 }` e `StarFuseCopies = 2`.

#### O que saiu (ainda no histórico do Git)
- Em 05/11/2026 saíram:
  - a herança de talentos (aba 🧬);
  - a troca de habilidade (aba ✨);
  - o botão "⭐ Subir estrela" da mochila;
  - o sorteio de mutação em toda fusão (ver Decisões do usuário).
- Antes, as estrelas pediam 1, 2, 3, 4 e 5 cópias quaisquer da espécie e a fusão era feita na mochila.
- **Aba Artefatos** (13/11/2026, pedido do usuário): a máquina tem duas abas em cima (🧬 Brainrots, a fusão de estrelas, e 🔮 Artefatos). Em Artefatos: grade dos artefatos guardados com "xN" (verde = dá para fundir); escolher um mostra as 3 que somem (apagadas as que faltam), a seta e o resultado, nome, o que faz e "💎 N · FUNDIR". 3 iguais (`FusionConfig.ArtifactCopies`) → 1 do mesmo artefato na raridade seguinte (`FusionRules.artifactNext`; Prismático é o máximo). Preço pela raridade das que somem = 80% da 1ª estrela de brainrot dessa raridade: Comum 40, Incomum 80, Raro 200, Épico 320, Lendário 1.280, Mítico 3.200 💎 desde 30/11/2026 (eram 640 e 1.600; `FusionConfig.ArtifactPrice`). Remote `FuseArtifacts` no `FusionService` (perto da máquina). Artefato equipado num brainrot não está guardado, então não entra. Tudo da aba Brainrots fica no Frame `BrainrotView`. Slots de artefato da aba (grade, as 3 e o resultado) chapados nas cores roxas da janela, sem a moldura marrom (`ArtifactSlot.windowStyle(slot, ArtifactSlot.Purple)`; 14/11/2026, pedido do usuário). Depois de fundir (14/11/2026, pedido do usuário): sobrou 3 ou mais do mesmo, a seleção continua nele para fundir de novo; menos de 3, passa para o artefato novo.
- 14/11/2026 (pedido do usuário, testado no Play pelo MCP): a lista da máquina não pisca nem volta para o topo. Causa: os 💎 de cada brainrot exposto mudam a cada poucos segundos (`DataEntryChanged` de Brainrots, só o campo `Diamonds`) e refaziam a janela inteira. Agora: mudou só o 💎 = só a prévia muda (`BrainrotLook.key`); redesenho reaproveita os modelos (`Client/UI/ViewCache`) e guarda a rolagem; os quadros da base e das cópias só refazem o modelo se trocar de brainrot.

#### Ordem da lista (14/11/2026)
- Na máquina, escolhendo o alvo: primeiro os que já dá para fundir, e entre eles o mais raro em cima (sem Prismático pronto, os Míticos prontos vêm primeiro); depois os outros, também do mais raro ao mais comum; dentro da raridade, A-Z (iguais lado a lado), tamanho do maior para o menor (05/12/2026), estrelas, nível (`FusionController` `eligible`).
- 23/11/2026 (pedido do usuário): escolhendo o alvo, a lista mostra **só os que já dá para fundir** (ele + 2 cópias livres da mesma espécie e estrelas, fora do time e destravadas, e sem as estrelas no máximo). Sem nenhum: aviso "Nenhum brainrot com 3 iguais".

- 16/11/2026 (pedido do usuário): tamanho herdado na fusão pela metade de novo: `FusionConfig.SizeInherit` 3,75% do tamanho de cada cópia (era 7,5%; duas cópias de 400% = +30%).
- Dourado na fusão (19/11/2026): ver Mutações (30/60/100% pelo número de Dourados entre base e cópias; a base pode perder).
- 20/11/2026 (pedido do usuário): o resumo da fusão (estrelas, stats, moedas/s, chances de mutação) fica num quadro que rola (`PreviewScroll`, 78 px de altura); antes a última linha ficava cortada embaixo do FUNDIR.
- (Velho desde 14/12/2026: marcas de troca saíram, a fusão não junta mais nada.) Fusão (21/11/2026): o fundido fica com o LockedBy/SoldBy da base e das cópias (`TradeTags.mergeBrainrots`), para o brainrot travado não voltar pelo Correio por outra conta. Ver [Correio](lojas.md).
- **Rolagem da lista** (07/12/2026, pedido do usuário): escolher a base guarda a altura da lista de bases (`drawn.TargetScroll`); voltar a escolher a base (depois de fundir ou tirando a base) volta nessa altura. Trocar de aba ou pesquisar volta ao topo.



# Ovos, campo de ovos e Sorte

> Todos os ovos e as chances, o campo de ovos do centro (Rush, Blitz, ovos mutados), Sorte e doação de ovo.

**Números atuais (JSON gerado do jogo):**
- [EggConfig](data/EggConfig.json) (34 KB)
- [EggFieldConfig](data/EggFieldConfig.json) (5 KB)
- [LuckConfig](data/LuckConfig.json) (2 KB)
- [GiftConfig](data/GiftConfig.json) (1 KB)

## Resumo

**Ovos** (`EggConfig.List`): cada um tem preço (o Ovo de Ninho em moedas, os outros em 💎) e pesos por espécie/raridade. Abrir um ovo
sorteia a espécie, o tamanho, os talentos e a chance de mutação (Dourado/Arco-íris, `MutationConfig.EggChance`). Ovos de prêmio
(Torre, eventos, Natureza, Cósmico, Páscoa) vão para a aba Ovos da mochila e abrem de lá (até vários de uma vez).

**Campo de ovos** (centro da ilha, cercado pelo canal):
- 50 lugares; a cada troca da agenda nascem 8 ovos nos lugares raros e 26 nos comuns, cada um com a raridade sorteada (ovos Lendário+ só em lugar raro, Ovo de Diamante só nos 5 lugares "divinos").
- Segurar E no ovo (precisa ter o dinheiro) → ele vai na cabeça; o jogador fica mais lento pelo tamanho do ovo; passou da linha do canal = paga e guarda na mochila.
- Dentro do campo todos têm um taco: tacada derruba quem carrega e o ovo cai (fica no chão um tempo e volta ao ninho). Ovo na água volta.
- **Hora do Rush**: toda 10ª troca, ovos com tamanho mínimo 150%.
- **Modo Blitz**: 4% por troca; na rodada blitz o campo é sorteado de novo a cada 20 s.
- **Ovos Dourados / Arco-íris**: dado por troca; o brainrot que sai já vem com a mutação. Visual em 3D (camadas, imagens, brilho, brilhinhos, com os números do jogo): `../models/mutations/MUTATIONS.md` e `../models/mutations/mutations.json`.

**Sorte** (`LuckConfig`): tipos Egg (raridade dos ovos), Talent (teto do talento), Crate (caixas e baús), Fishing (pesca), Mine, EggSize.
Fontes: itens da Máquina de Vendas, rebirths, skills. Cada raridade tem um peso (`LuckConfig.RarityWeights`): quanto mais rara, mais a Sorte multiplica.
Toda janela de ovo mostra as chances já com a Sorte do jogador.

**Doação de ovo**: com um ovo na mão, segurar E perto de outro jogador oferece o ovo; ele aceita numa janela (libera depois do Difícil da Torre).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Brainrots e ovos

#### Brainrots
- São 41 espécies da trend "Italian brainrot" (Tralalero, Tung Tung Sahur, Bombardiro e outras). **Nunca** usar os personagens criados por outros jogos do Roblox. O Magnini Strompini, exclusivo do passe, é nosso.
- As raridades (`RarityConfig.Order`) são: Comum, Incomum, Raro, Épico, Lendário, Mítico e **Prismático** (era "Secreto" até 06/11/2026; o id interno continua `Secret`). O Prismático fica em **arco-íris** nos textos e no que tem a cor da raridade (`Shared/Util/RarityPaint` põe a etiqueta `Rainbow`, o `Client/RainbowController` anima, todos na mesma cor ao mesmo tempo (pela hora do servidor), e pintar de novo quem já está girando não mexe na cor, senão pisca (25/12/2026); onde é RichText, cada letra sai de uma cor: `RarityConfig.richName`).
- Cada espécie tem uma habilidade passiva (`SpeciesConfig.*.Passive`, com `Effects` e `Fx`). Ela age na luta e na briga do Octógono (ver [Luta e Torre](pve.md)).
- Onde ficam os brainrots:
  - mochila: até 150;
  - time: até 3 (`TeamSize`), que seguem o jogador e lutam;
  - vitrine do terreno: rende moedas (ver [Cofre e vitrine](terreno.md)).
- O nível vai até 200. Stats e talentos estão em [Talentos e stats](brainrots.md), e as estrelas em [Estrelas e fusão](brainrots.md).
- Os modelos são montados por código (ver Modelos do Blockbench).
- **Boneca Ambalabu** (Lendário, Tanque; habilidade do usuário, 05/11/2026): "Pneu Atropelador".
  - No 1º ataque e depois a cada 3, vira um pneu e atropela todos os inimigos, com 100% do Ataque em cada um.
  - Quem fica de pé ganha **-30% de Velocidade por 2 turnos** (o ícone de Lento, ver [Buffs e debuffs](combate.md)).
  - Na luta, o pneu rola por cima da fila inimiga e volta. Na briga, gira no lugar e acerta quem está em volta.

#### Ovos (`Config/EggConfig`)
| Ovo da praça | Preço (05/11/2026) |
|---|---|
| Ovo de Ninho | 100 💰 moedas |
| Ovo Listrado (verde, Incomum desde 12/11/2026) | 10 💎 |
| Ovo Pintado (azul, Raro desde 12/11/2026) | 80 💎 (era 150 até 12/11/2026) |
| Ovo de Cristal | 250 💎 (era 500) |
| Ovo Trovão | 1.000 💎 (era 2.000) |
| Ovo Buraco Negro (era Estelar) | 3.000 💎 (era 10.000) |

**Desde 11/11/2026 os ovos não são mais comprados na praça**: ficam no chão do centro, ver Campo de ovos. Antes, comprar na praça **não abria**: o ovo vai para a aba 🥚 Ovos da mochila e abre quando o jogador quiser (prompt "Comprar", 05/11/2026). Só o primeiro ovo custa moedas; os outros custam **diamantes** (`EggConfig.Currency = "Diamonds"`; `EggService` cobra e devolve na moeda certa).

- **Formato** (05/11/2026, pedido do usuário): todos os ovos usam o formato do Ovo Cósmico do Octógono, com bolas empilhadas, cada vez menores, que deixam o ovo largo embaixo e fino em cima (`Shared/Brainrot/EggModel`). O Ovo Cósmico da mochila e da animação de abrir usa o próprio modelo do evento (`Model = "CosmicEgg"` no `EggConfig`). Os ovos da praça ficam salvos no mapa (`EggArea/Slots/SlotN/Egg`).
- **Ovo de Ninho de malha 3D** (06/11/2026, teste do usuário antes de mudar os outros): ovo liso e branco, feito do modelo que o usuário trouxe (`assets/models/NestEgg/ovo.obj`; a textura original era um rosto e foi tirada). `EggConfig` → `Mesh = { Id, Size, Color }`; o `EggModel` monta uma peça com `SpecialMesh`. A malha foi enviada pelo usuário com **Import 3D** no Studio (o envio por código está bloqueado). Para os outros ovos: o mesmo `Mesh` com a cor de cada um. Conferir a licença do modelo antes de publicar.
- **Todos os ovos com a malha do Ninho** (07/11/2026, pedido do usuário): cada um com uma textura própria em pixel art, pintada a partir do visual antigo (`tools/paint_egg_textures.py` → `assets/models/Eggs/<Id>.png`; `preview.png` mostra todos). Ninho: branco com pintinhas; Pintado: azul com manchas; Listrado: zigue-zague amarelo; Cristal: cristais; Trovão: raios; Estelar: estrelas; Natureza: folhas e terra; Cósmico: nebulosa; garantidos: cor da raridade com faixa creme; Prismático: arco-íris. O UV do `ovo.obj` é de esfera (a largura dá a volta, o topo da imagem é a ponta). `EggConfig.Textures` guarda os ids; o laço `useMesh` põe a malha em todos (praça e prêmios). Os 6 da praça foram trocados no mapa pelo MCP (mesmo lugar, etiquetas Bob/Spin). O ovo do evento no Octógono continua o modelo de bolas.
- **Ovos no estilo novo dos brainrots** (25/12/2026, pedido do usuário, aprovados): 13 ovos + o gelo do Cristal repintados por `tools/paint_egg_style.py`, mesma malha e UV (64x32, 8x; Natureza 160x128, 6x). A casca do Cristal ficou a ANTIGA (escolha dele), com os cristais novos em volta. O `paint_egg_textures.py` só vale para a casca do Cristal e a Páscoa. Antigas em `backups/ovos-antigos-25-12`. Ovo Trovão: raios que se encontram em cima e embaixo e se bifurcam (pedido dele, aprovado).
- **Ovo de Páscoa** (14/11/2026, referência do usuário): só modelo + textura, sem lógica, para um evento futuro. `EggConfig.Extra.EasterEgg` (fora da `List` e dos `Prizes`: não aparece no campo, na mochila nem no Index); textura `assets/models/Eggs/EasterEgg.png` por `python -I tools/paint_egg_textures.py EasterEgg` (com ids, pinta só esses e não mexe nas outras). Textura no ar: `rbxassetid://109788363915079` (`EggConfig.Textures.EasterEgg`).
- **Ovo da Natureza de folhas** (18/12/2026, pedido do usuário: "ovo peludo de folhas", low poly/bloco, nada de cartoon bonitinho): malha própria feita no Blender pelo MCP, `assets/models/NatureEggLeaves/make_nature_egg.py` (cena "NatureEgg"). Casca = o ovo de sempre com textura nova `shell.png` (160x104, escamas das MESMAS folhas soltas, fileiras desencontradas, sem cabinho, sem pixel solto, dá a volta sem emenda). Folhas 2D (`leaves.png`, 4 desenhos 16x16: larga e comprida, clara e escura, só cores da casca; o contorno escuro saiu a pedido do usuário) em cartões com recorte do alfa: as de cima (altura 22%+) apontam para cima e descolam 25–50°; uma fileira separada embaixo (6–22%) angulada 55–80° para um lado ou o outro, um pouco para baixo (o usuário recusou: folhas de lado no lugar das de cima, e a fileira toda pendurada para baixo); nenhuma passa do chão (encolhe). Galhinho de 3 blocos marrons dobrado com 4 folhas. `export_game()` junta tudo numa malha com um atlas (`atlas.png`, 160x128 ampliado 6x), folhas com as duas faces → `NatureEgg.fbx` → Import 3D; ids em `EggConfig.NatureMesh` (Size = a casca, 100 × 127,96 × 100; `Offset` porque o Import 3D centraliza a malha inteira com o galho). Ids: malha 108337966727534, textura 97302353934275 (o usuário subiu como modelo 74641678989807; MeshSize nativo 141,16 × 188 × 141,15, igual ao Blender × 100). Prévia `assets/models/NatureEggLeaves/preview.png`.
  - **Folhas com fundo preto** (21/12/2026, reclamação do usuário): o `SpecialMesh` não recorta o alfa da textura (peça opaca = o vazio do cartão sai preto). Agora cada folha é cortada na geometria no contorno do pixel (`leaf_runs`), o atlas não tem transparência (`bleed`) e a luz das folhas segue a direção para fora do ovo (`LEAF_NORMAL_OUT`). 9.344 triângulos. Malha nova usa `Offset` (−0,34; 28,21; −0,23), Size da casca igual. Regra: malha nova para o jogo nunca depende de alfa na textura. Prévia `preview_jogo.png`. Subido pelo Open Cloud (modelo 101928220182941): malha 91730129537193, textura 107528770622141 (as antigas acima não valem mais). **Falta**: teste do usuário.
- **Ovos de prêmio**: vêm da Torre, do Ovo Cósmico e do chefão Patapim (Ovo da Natureza). Ficam guardados na aba "🥚 Ovos" da mochila e abrem quando o jogador quiser (`OpenStoredEgg`).
- **Todas as raridades em todo ovo do campo** (15/11/2026, pedido do usuário): as raridades que faltam ACIMA da melhor do ovo ganham chance pequena (`EggConfig.TinyRarities`: a 1ª que falta 0,4%, a 2ª 0,15%, a 3ª 0,04%, a 4ª 0,01%), paga pela maior fatia do ovo; espécies de ovo da raridade com peso igual (`EggConfig.NeverInEggs` = Patapim e Prr Prr Aquapim fora; o Aquapim só sai pescando, 26/11/2026). As de baixo não entram. Ovos de prêmio sem mudança.
- **Sorte**: aumenta com os itens da [Máquina de Vendas](lojas.md) (os lanches que eram da barraquinha LANCHES) e melhora o sorteio do teto de talento.

#### Dados salvos
- Cada brainrot é um item de `Brainrots` com `Id`, `Species`, `Level`, `Aura` (XP), `Stars`, `Talents`, `TalentMax`, `Passive`, `Slot` (o lugar na vitrine), `Locked`, e desde 05/11/2026 `Diamonds` e `DiamondMax` (ver [Cofre e vitrine](terreno.md)).
- Só o servidor muda esses dados, pelo `BrainrotService` e com `DataService:SetEntry`.

#### Sorte nos ovos (regra do usuário, 15/11/2026; antes 10/11 e 06/11/2026)
`Shared/Brainrot/EggOdds` (o servidor sorteia com ela; a placa do ovo e a mochila mostram com a sua Sorte, desde 11/11/2026 pelo `Client/EggFieldController`):
- cada raridade tem um **peso de Sorte** fixo (`LuckConfig.RarityWeights`): Comum 0, Incomum 0,5, Raro 1, Épico 1,6, Lendário 2,5, Mítico 4, Prismático 6 (16/12/2026, pedido do usuário: com +500% um ovo de 40% de Prismático ganha 12 a 14 pontos; eram 1,5/2/2,5/3 nas quatro de cima). A [pesca](pesca.md) e a [Mina](mina.md) têm os próprios pesos (`LuckWeights` do `FishConfig` e do `MineConfig`) e não mudaram;
- a chance de cada raridade vira **chance × (1 + F × peso) ^ (Sorte ÷ F)** e depois tudo volta a somar 100% (16/12/2026, pedido do usuário, no lugar de 1 + Sorte × peso, que dava quase tudo nos primeiros +30%). F = `LuckConfig.FullLuck`, a Sorte máxima do jogo: 5,1 nos ovos (rebirth 15 + os 3 itens) e 1,8 nas caixas, baús e Lixeira. Buraco Negro: 18% >> 18,5% com +30%, 23,8% com +300%, 28,4% com +510%. A pesca e a [Mina](mina.md) seguem com 1 + Sorte × peso;
- todas as raridades do ovo mudam, com qualquer número de raridades; quem paga são as de baixo (o Comum mais, porque é o maior); nenhuma chega a zero;
- dentro da raridade as espécies ficam na mesma proporção;
- a mesma regra vale para a Sorte de caixa (`EggOdds.fromWeights`) e os ovos de prêmio (`prizeRarities`);
- tabela com +30%/+60%/+120% (os itens da [Máquina de Vendas](lojas.md)) em Tabela de ovos e ouro.
- **Chance abaixo de 1% aparece só como "?"** (15/11/2026, pedido do usuário): placa do ovo, mochila, Index (raridades e espécies) e caixas (`Shared/Util/Format.chance`, limite `LuckConfig.HiddenChanceBelow`; `EggOdds.percent` usa ela). O sorteio continua com a chance de verdade.
- Regra antiga (10/11/2026, `GainShares`/`TakeShares`/`MaxTake`, apagados): só a melhor e a penúltima subiam e só as 2 piores pagavam; num ovo com 7 raridades as do meio nem mudavam.
- **Ovos de prêmio da Torre também** (13/11/2026, pedido do usuário; antes a Sorte não mexia neles): as fatias 90/8/2% (`EggConfig.prizeRarityShares`) passam pela mesma regra (`EggOdds.prizeRarities`). Desde 15/11/2026 com as raridades pequenas de cima (`EggConfig.withTinyRarities`, a mesma das caixas): Ovo Raro ganha Mítico 0,4% e Prismático 0,15%, Ovo Épico Prismático 0,4% (paga a raridade do ovo). Cósmico, Natureza, Lendário, Mítico, Mestre e Prismático já tinham todas as de cima. Nunca raridade de baixo. O servidor sorteia assim (`EggService` `rollFromRarity`) e a mochila e o Índice mostram igual.

#### Mudanças de 06/11/2026 (pedido do usuário)
- **Boneca Ambalabu**: agora **Mítico** (era Lendário). Vida 210, Ataque 90, Velocidade 170. Pneu Atropelador no 1º ataque e depois a cada **4** (era 3): 100% do Ataque em todos e -30% de Velocidade por 2 turnos.
  - 15/11/2026 (usuário: dano atrasado): na tela, enquanto o pneu ainda tem alvos pela frente, nada pausa entre os golpes (cura, espinhos, queda); o dano de cada um sai quando o pneu passa por cima (`BattleController`, `rolling`). Vale também para a onda do Tralalero.
- **Cappuccino Assassino**: agora **Secreto** (era Mítico). Vida 100, Ataque 380, Velocidade 160. Golpe Ninja novo: +10% de crítico; esquiva do primeiro golpe que levaria na luta, e cada crítico que ele acerta recarrega a esquiva (sempre até 3 vezes por luta, com qualquer estrela: o +1 por estrela de 15/11/2026 saiu no mesmo dia; efeito `FirstDodge` com `Recharges`, no motor e na briga). Saiu a execução.
- Ovos: cada um passou a ter o peso da raridade nova dentro do ovo (Boneca = peso dos Míticos; Cappuccino = peso dos Secretos). Chances novas: Ovo Trovão Raro 31,1% · Épico 48,8% · Lendário 11,7% · Mítico 8% · Secreto 0,4%; Ovo Estelar Épico 41,8% · Lendário 31,4% · Mítico 25,1% · Secreto 1,8%; Ovo Cósmico Raro 36,5% · Épico 31,3% · Lendário 15,6% · Mítico 12,5% · Secreto 4,2%.
- Os andares da Torre que têm os dois como inimigos ficaram diferentes (Cappuccino bate bem mais forte).

#### Texto das habilidades pelos números (06/11/2026)
- A `Description` de cada habilidade no `SpeciesConfig` tem marcadores que viram os números dos efeitos (`Shared/Brainrot/PassiveText.describe`): `{1.Chance}` = `Effects[1].Chance`, `{1.Pattern.3.FinalMultiplier}`, `{1.Pattern#}` = tamanho do padrão. Dano (`Multiplier`, `FinalMultiplier`, `CounterPercent`, `BreakDamage`) aparece como "1.5x"; contagens (Turns, Every, Hits...) como número; o resto como "%". Mudar um número muda o texto sozinho (preparado para as habilidades crescerem com as estrelas).
- Usado na mochila (detalhe e Índice) e na aba do Chefão. Conferido no Studio: as 41 sem marcador sobrando.
- **Tralalero**: onda com 1.5x o dano (era 0.7x). **Tung**: a última das 3 pancadas causa 3x (era 2.5x).
- **Ritmo das habilidades em tempo real** (18/12/2026, pedido do usuário; começou pela onda do Tralalero, que mordia várias vezes enquanto surfava): na Arena, briga e Piñata a animação de habilidade longa anda 1,4 × ataques por segundo, entre 1,7x e 4,25x da original (onda de 1,7 s = de 1 s a 0,4 s), e o brainrot só ataca de novo quando ela acaba. Vale para onda (Tralalero, Orcalero), NUKE (Bombardiro), pneu (Boneca), Esmagão (Morangofanto), Pulo na Cabeça (Chimpanzini), pedrada (Indo Ali), gororoba (Pa Pa Pim) e combo do Tung (`CombatConfig.SkillPace`). Testadas e descartadas no mesmo dia: Esmagão com ritmo próprio e curva global 0,75x–3x (pesava demais nos rápidos). Piñata nível 200, talento 100 (3★): Tralalero/Tung 127% >> ~101%. Conferir `lune run tools/battlesim/skill_pace_check` e `tralalero_check`; refazer `pinata_factors` ao mudar.
- **Surfe Tralalá cai 50%** (18/12/2026, pedido do usuário; vale por cima das linhas de baixo): cada alvo a mais leva 50% a menos que o anterior (1,75x → 0,875x → 0,4375x; era 40%), `Falloff` 0.5.
- **Surfe Tralalá é o ataque do turno** (15/12/2026, pedido do usuário; vale por cima das linhas do Tralalero daqui): 30% de chance de o ataque ser a onda, **no lugar do golpe básico** (antes a onda saía e o golpe vinha logo depois), com 1,75x no 1º alvo (1,75x → 1,05x → 0,63x; era 1,5x). Vida 1.750 (era 1.560). Campo `Replace` no `ExtraAttack` (no lugar do `Before`, que saiu), na luta por turnos, Arena, briga e Piñata; `PinataBestConfig` refeito.
- **Surfe Tralalá com queda** (26/11/2026, pedido do usuário): o alvo de sempre leva 1.5x do Ataque e cada alvo a mais leva 40% a menos que o anterior (1.5x → 0.9x → 0.54x...), campo `Falloff` 0.4 no `ExtraAttack` (não cresce com estrela; o `Multiplier` cresce). Vale na luta por turnos, na Arena (os outros do mais perto ao mais longe; `BattleEngine` `falloffOrder`) e na briga do Coliseu (`BrawlSkills`). Conferir: `lune run tools/battlesim/tralalero_check`.

#### Esquiva, Espinhos e revide do Cappuccino (07/11/2026)
- Stats novos no "i" da mochila: **Esquiva** (chance de não levar o golpe) e **Espinhos** (fração do dano recebido que volta). Valor = base (`CombatConfig.BaseDodgeChance`/`BaseThornsPercent`, hoje 0) + passiva (`Dodge`/`Reflect`) + árvore de skills (tipos `BrainrotDodge`/`BrainrotThorns`, ainda sem skill). Base e árvore entram na luta como efeitos `Silent` (`BattleService`).
- **Cappuccino Assassino**: além do Golpe Ninja, toda esquiva (a garantida ou a de chance) dispara um revide (`DodgeRiposte`, `Multiplier = 3`): golpe de contra-ataque com dano de 3x o Ataque de quem errou (`BattleEngine`: `riposte`). **Desde 15/11/2026 (pedido do usuário, depois de um dia devolvendo o dano do golpe esquivado + 1,5x o próprio Ataque):** só esquiva e revida com o PRÓPRIO Ataque × `Multiplier` (3x no começo; **1,25x desde 15/11/2026**, cresce com as estrelas como todo dano: 1,875/2,5/3,125x; **0,3x desde 16/12/2026**, 0,45/0,6/0,75x com 1/2/3★; era 0,4x desde 14/12). Sai como dano pronto (`Flat`): sem variação/redução de novo, mas pode critar com o crítico do Cappuccino (`rollCrit`; base 10% + 10% da passiva), e esse crítico recarrega a esquiva como qualquer outro; não dá para esquivar; escudo absorve. Vale na Torre, Chefão, PvP e Arena. Na briga do Octógono não há Ataque: vale 3x um golpe normal dele. Em Super chefe (chefão do rodízio da Torre) o revide faz metade do dano (`SuperBossShare` 0,5, 18/11/2026).
- **Moedas/s** de cada brainrot: ver [Cofre e vitrine](terreno.md).

#### Blueberrini novo (18/11/2026, pedido do usuário)
- **Épico** desde 18/11/2026 (era Comum): Vida 1190, Ataque 55, Velocidade 38 (150% / ~80% / 50% da média dos 3 Épicos); crescimento 14,7/5,3/2,3. Os que já existem guardam as moedas/s e diamantes de Comum (sorteados ao nascer). Modelo trocado de novo no mesmo dia (25 cubos).
- Modelo e animações do usuário (Blockbench; originais em `../models/Blueberrini`), `Config/BlockModels/BlueberriniOctopussini` (escala 0.11, 1,7 de altura); saiu do `tools/modelgen` e do `BlockAnimGenerated`. `BlockAnimConfig`: golpe "attack" (Hit 0,25), idle sempre ligado (`IdleAlways`), revide com o "spell" (campo novo `Counter`, Hit 0,25 — conferir no jogo).
- Habilidade nova "Tentáculos" (efeito `FirstHitGuard`: `Percent` 0,5, `Multiplier` 1, `StunTurns` 2): começa com 50% de redução até levar o 1º golpe; o 1º golpe acaba a redução e, de pé, ele revida com 1x o Ataque e atordoa quem bateu por 2 turnos. Estrela: só o revide cresce (redução e turnos não). Motor: `rollDamage` + passo 6b do `strike`; briga: `BrawlSkills`. Ícone do escudo da Piñata (`StatusConfig.DamageReduction`) em cima dele desde o começo (evento `Status` com `Quiet`, sem texto) até o 1º golpe (`Expire`).
- Habilidade instantânea como o parry do Cappuccino (18/11/2026, pedido do usuário): `BlockAnimConfig.Parry = { Animation = "spell", Block = 0, Hit = 0.25 }` (o `Parry` agora vale também para revide SEM esquiva). Apanhou → "spell" na hora, no lugar; quem bateu congela até o revide (0,25 s) e leva o atordoamento. Ataque básico = "attack". Na Arena: `ArenaFreeze` 0,6 s (congela o relógio do próximo ataque de quem bateu, como o Cappuccino) e depois o atordoamento de 2 turnos em segundos.
- Atordoar por turnos já era assim: "2 turnos" = ele perde os 2 próximos turnos DELE, mesmo que venham seguidos. Nenhuma habilidade aumenta turnos com estrela (`PassivePower`).
- Cappuccino na Arena (18/11/2026): o parry não atordoa mais (sem os 2,5 s); quem levou fica congelado `ArenaFreeze` (0,85 s, o "parry", ÷ a velocidade da animação): o tempo vai no `Frozen` e o `endTurn` empurra o próximo ataque dele. Torre e briga: atordoa 1 turno como antes.

#### Enfeites dos ovos (07/11/2026, pedido do usuário)
- `Shared/Brainrot/EggFx`: peças 3D, partículas, luz e animação em volta do ovo, pelo campo `Fx` do `EggConfig`. Cada peça tem uma "pose" relativa ao centro do ovo, refeita a cada quadro pelo `Client/EggFxController` (segue o ovo quando gira, balança ou treme ao abrir). Só no cliente.
- Ninho: ninho de gravetos. Pintado: bolhas subindo. Listrado: estrelinhas amarelas. Cristal (5ª versão, 08/11/2026, pedido do usuário; referência: o trono de gelo dele no Blockbench, `Crystal Ice Throne`): **casca em duas camadas** (`EggConfig.CrystalEgg.Glass`: por fora 30% transparente, de vidro e refletindo 15%; por dentro um ovo opaco de 90% com a mesma textura, virado 40° e tingido mais fundo; `EggFx` `glassLayers`, serve para qualquer ovo), **chão de gelo** (4 placas finas de 2 px giradas, como o chão do trono, logo abaixo da ponta do ovo, sem encostar no pedestal), **7 cristais do chão** (escuros, em volta da ponta), **14 na casca** (claros: 7 no meio, 7 em cima mais em pé), **4 pedrinhas**, **vapor frio** escorrendo do chão e saindo da casca (partículas `smoke_main.dds`), brilhinhos e luz azul. Tabelas fixas no `EggFx` (`CRYSTALS`, `SLABS`, `FLOOR_CRYSTALS`, `CHUNKS`); a base de cada cristal afunda até os 4 cantos ficarem dentro da casca ou de uma placa, e nenhuma aresta sai duas vezes (`sinkDepth`; cristal que não cabe não é montado; quanto mais embaixo, mais deitado). Textura dos cristais no estilo do trono: ciano liso com uma geada de tons claros escorrendo de cima em listras de comprimentos diferentes, só com as cores da casca e sem pixel solto; 2–3 px de largura (o tamanho dos pixels da casca). Atlas único `CrystalIce.png` (`tools/paint_crystal_texture.py`, que também gera `Config/CrystalEggAtlas` com as áreas e `CrystalIce.json` para a prévia). Prévia 3D sem o Studio: `tools/crystal_egg_preview.html` (lê as tabelas do jogo e avisa os que não cabem). Casca: as facetas da 2ª versão com as arestas claras e o degradê, sem pixel solto. Sem id (texturas ainda não subidas), tudo fica na cor lisa. Trovão: raios de vez em quando, com clarão, e o "lightningEffect" do usuário (brilho azul + raios amarelos em flipbook, sempre ligados; recriado no `EggFx.lightningEffect` na escala do ovo, texturas da Toolbox a conferir licença). **Buraco Negro** (era o Ovo Estelar; id `StellarEgg`): ovo preto liso com disco de matéria girando (branco perto, roxo longe) e anel branco colado, como a referência do usuário. Natureza: folhas caindo e vagalumes. Cósmico: 2 planetas orbitando (um com anel, outro com lua) e estrelinhas piscando. Garantidos: losangos da cor da raridade (Prismático em arco-íris). Mestre: coroa de ouro.
- Ajustes (07/11/2026): Buraco Negro preto chapado (casca `Neon` preta, sem luz), contorno branco colado e o disco **de pé, sempre de frente para a câmera** (`faceCamera`). Trovão: 5 raios com relógio próprio (cada um a cada 0,6–2,2 s, vários ao mesmo tempo, ~4x mais que antes) e clarão de 0,3 (era 3). O **Ovo Cósmico do evento** agora é o mesmo ovo de malha (`EggModel` + peça "Root" embaixo, `EventConfig.Events.CosmicEgg.EggHeight` 3,2) com os planetas em volta (etiqueta `EggFx` + atributo `EggId`); o modelo de bolas (`Config/EventModels/CosmicEgg`) e o ovo de bolas do `EggModel` foram apagados.
- O controller também acerta a casca dos ovos da praça pelo `EggConfig` (textura e cor), porque o mapa salvo pode estar velho.
- Ovos da praça (salvos no mapa): o controller monta os enfeites numa pasta `Workspace.EggFx`, fora do Model (o `WorldFxController` gira o ovo). Na mochila, os cartões montam parados (`Static`); o detalhe e a tela de abrir animam. Partículas não aparecem em ViewportFrame (só as peças).

#### Vida × 8 (08/11/2026, pedido do usuário)
- `SpeciesConfig.Base.Hp` de todas as 41 espécies subiu 8x, junto com o dano novo ([Luta e Torre](pve.md)). Os valores de Vida citados acima nesta nota são de antes disso.

#### Chances dos ovos (12/11/2026, pedido do usuário)
- Ovo que dá Comum pode dar QUALQUER um dos 10 Comuns, todos com o mesmo peso (`EggConfig` `byRarity`).
- Ninho: Comum 83% · Incomum 15% · Raro 2%. Pintado: Comum 50% · Incomum 35% · Raro 15%. Listrado: Comum 20% · Incomum 42% · Raro 30% · Épico 8%. Dentro de cada raridade, peso igual.
- Mochila: botão "Deletar brainrot" (o último da lista do detalhe), com janela de confirmação (`Client/UI/ConfirmDialog`, remote `DeleteBrainrot`; travado não deleta).

#### Índice: aba Ovos
12/11/2026, pedido do usuário. O Índice (ícone "Index" da esquerda) tem abas na lateral direita, iguais às da mochila: **Brainrots** (a lista de espécies de sempre, tab `Index`) e **Ovos** (tab `IndexEggs`). A aba Ovos mostra todos os ovos do jogo (os 6 do campo, do Ninho ao Buraco Negro, e depois Cósmico, Natureza e os da Torre), com "Campo", "Evento" ou "Torre" no cartão. No detalhe: de onde vem (`EggConfig.<ovo>.Source`), o que tem de diferente (`Description`; só nos especiais: Trovão e Buraco Negro só nos lugares raros do campo, Cósmico com teto 60–100%, Natureza com o Patapim como único Prismático), e as chances de cada raridade e de cada espécie com a Sorte do jogador (espécie não descoberta aparece como "???"). Código em `InventoryController` (`renderIndexEggDetail`, `buildIndexEggCards`, `indexSideTabs`).
- Aba Brainrots do Índice separada por raridade (12/11/2026, pedido do usuário): uma seção por raridade, da Prismática à Comum, com o título na cor dela e "descobertas/total" (ex.: "Mítico 2/5"), uma linha e a grade (`indexSections`, `indexGrids`, `indexTitles` no `InventoryController`).
- Detalhe do brainrot no Índice: no fim, "Atributos base" com Vida, Ataque e Velocidade da espécie (`SpeciesConfig` `Base`; 16/12/2026, pedido do usuário); só nos descobertos.
#### Ovo na mão (12/11/2026, pedido do usuário)
Clicar no cartão do ovo na mochila (desde o mesmo dia; antes era um botão "Equipar") já pega o ovo: remote `HoldEgg` (`EggService`) cria uma ferramenta (Tool sem Handle, `HeldEggId`/`HeldEggSize`) na barra de baixo do Roblox, já na mão, e a mochila fecha. Na mão, o ovo aparece em cima da cabeça (atributo `HeldEgg`/`HeldEggSize` no Player → `EggFieldController.refreshHead`, o mesmo desenho do ovo do campo) e clicar na tela abre (`Client/HeldEggController` → `OpenStoredEgg` + `HatchController:Play`). No detalhe, com esse ovo na mão, aparece só o botão "Desequipar" (`ReleaseHeldEgg`). Desequipar (pelo botão, pela barra ou trocando de ferramenta, ex.: o taco do campo) apaga a ferramenta da barra na hora; o ovo continua na mochila até ser aberto. Não dá com ovo do campo na cabeça nem com tralha.
- **Odin Din Din Dun Lendário** (14/11/2026, pedido do usuário; era Épico): os 3 stats (base e crescimento) × 1,308, a mesma % em todos, para o Poder chegar no dos Lendários (Base 890/157/78, era 680/120/60); Suco de Ataque +10% por turno até +60% (era +8% até +48%, ainda 6 turnos). Nos ovos com pesos por nome (Cristal, Trovão, Buraco Negro; o Cósmico segue o Buraco Negro) Épico e Lendário ficaram com o mesmo total, divididos por igual. Torre: saiu do Médio (entrou o Trulimero) e virou o 2º mini chefe do Difícil. Odins já chocados: migração 13 (`DataVersion` 13) passa as moedas/s (× 23/12) e os 💎 (máximo e atuais, × 500/300) para a escala do Lendário, com a mesma sorte.

- **Bombombini Gusini** (15/11/2026, pedido do usuário): segunda habilidade: ao cair, explode em quem o derrubou com **2x** o Ataque (`DeathBlast`, direto, sem esquiva; cresce com as estrelas). Na tela sai junto com a queda. Conta depois da morte: se o time dele acabou, ele perde mesmo que a explosão derrube o último do outro time (`BattleEngine` `checkDown`, `emptiedFirst`). Só pelo golpe/espinhos de quem o derrubou (queimadura não explode). Na briga do Coliseu ainda não existe.

- 16/11/2026: abrir ovo/mochila (imitação 2D das partículas, ViewportParticles): Ovo de Fogo SEM as chamas (a imitação 2D não tem LightEmission: chapada e opaca; menos/maiores também ficou feio), brilho 70% menor, faíscas tiradas só lá; Ovo Trovão com 70% menos raios e 1,8x maiores. Atributos ViewportRate/ViewportSize no ParticleEmitter; a imitação agora tem Acceleration e Drag. Na praça nada mudou.

- 16/11/2026: Ovo de Fogo dentro de ViewportFrame (mochila e abrir ovo): chamas 3D low poly no lugar das partículas (EggFx ireTongues: 10 línguas de fogo = pirâmide de 4 CornerWedge, casca laranja meio transparente + miolo amarelo, tremendo e balançando por math.noise; 6 brasas subindo). Criadas só no 1º quadro em que o ovo está num ViewportFrame; no mundo nunca.

- 16/11/2026 (mais tarde, pedido do usuário): Ovo Trovão e Ovo de Fogo SEM enfeites só na tela de abrir ovo (`EggConfig` `HatchNoFx` → `EggModel.build(..., { NoFx })` no `HatchController`). No chão, na cabeça e na mochila os raios e o fogo continuam (por engano tinham sido tirados de todo lugar; devolvidos no mesmo dia). Cogumelo Gigante: '(máximo 400%)' na descrição.

#### Abrir ovo novo e "Abrir X ovos" (19/11/2026, pedido do usuário, vídeos de referência dele)
- `Client/Controllers/HatchController`: animação no MUNDO, na frente da câmera (pasta `HatchStage` dentro da Camera, posta por `BindToRenderStep` depois da câmera), sem tela escura nem ViewportFrame. HUD some, fundo desfocado (`DepthOfFieldEffect` "HatchFocus"), personagem escondido só para você.
- Brainrot novo escondido até o fim da animação (20/11/2026, pedido do usuário): `Client/UI/HatchReveal` (o `HatchController:Begin` guarda os ids que você tinha; ids novos e os do resultado não aparecem no time que segue (`FollowController`) nem na mochila (`InventoryController` `brainrots()`) até o `End`). Só na sua tela: os outros jogadores veem o time na hora. O Highlight do Arco-íris some dos brainrots de fora durante a animação (`MutationFxController`).
- Passos: ovos chegam voando de longe → 3 chacoalhadas (`SHAKE_ANGLES`) com o brilho atrás trocando de cor → incham e estouram (cacos da casca, anel, clarão) → brainrot gira e chega com brilho, raios e brilhinhos da cor da RARIDADE atrás → nome/raridade embaixo, "NOVO!", "DOURADO!" no fim → toque fecha e eles vão reto para trás, no meio da tela, encolhendo (preso na câmera; até 16/12/2026 voavam até o personagem e curvavam para o lado).
- Brilho = `EggConfig.FxTextures.FireGlow` num BillboardGui atrás (`GLOW_BACK`); brilhinhos = textura do próprio Roblox (`sparkles_main.dds`). Brainrots montados um por quadro durante as chacoalhadas.
- Vários: até `EggConfig.MultiOpen.Max` (15) numa grade de até 5 por linha, sem os enfeites dos ovos (mais leve); estouram em onda.
- Aba Ovos da mochila: botão "Abrir X ovos" com mais de `EggConfig.MultiOpen.ShowAbove` (5) ovos guardados (`InventoryController` `Extra.eggQueue`/`openManyEggs`, na ordem dos cartões) → remote `OpenStoredEggs` (`EggService` `openMany`: abre um por um e para no primeiro que falhar, ex.: mochila cheia) → `HatchController:PlayMany`.
- 19/11/2026 (mais tarde, pedido do usuário): cada chacoalhada só sai com um toque na tela (3 toques; o 3º abre), sem tempo; chacoalhada 1,3x mais forte (`SHAKE_POWER`), 2 idas e voltas em 0,25 s (`SHAKE_SWINGS`; eram 3) e para seco; o ovo balança num ponto um pouco abaixo do meio (`EGG_PIVOT`), não mais na base.
- 19/11/2026: brainrot que sai do ovo nasce girando rápido, dá 3 voltas freando em linha reta em 1,2 s (era 2 em 0,7), chega de frente na velocidade mínima e gira a 35°/s para sempre, também na saída (`SPIN_TURNS`, `SPIN_BRAKE`, `SPIN_SPEED`, `spinAt`).
- 19/11/2026: freada do giro suave no fim (velocidade em curva (1 - t/T)², sem tranco ao chegar nos 35°/s); chacoalhada de 0,55 s (era 0,25) e a última 20% mais fraca (`SHAKE_ANGLES` 14/28/40).
- 19/11/2026: chacoalhada de 0,35 s; força cheia na 1ª metade e some em curva na 2ª (para sem tranco).
- 19/11/2026: "Abrir X ovos" nunca passa do espaço livre da mochila (X = menor entre ovos, 15 e espaço livre; sem espaço o botão diz "Inventário cheio"; `Extra.eggRoom`).
- 23/12/2026 (pedido do usuário): a tela com todos os brainrots do "Abrir X ovos" fica 6 s a mais sozinha (4,5 → 10,5 s, `REVEAL_HOLD_MANY` no `HatchController`); clicar ainda sai antes.
- 25/12/2026 (pedido do usuário): botão com caixinha **"Abrir um por vez"** no alto da direita da tela de vários ovos (`HatchController` `buildPicker`). Desmarcado na 1ª vez, depois vale a última escolha (`Settings.HatchOneByOne`, opção `Hidden` do `SettingsConfig`). Marcado: o ovo embaixo do mouse ganha borda branca (cópia branca da casca atrás dele, `HOVER_BORDER`) e tinta branca leve; a marca só existe com o mouse em cima e some no clique (`updateMarks`); um clique abre só ele, com as 3 chacoalhadas saindo sozinhas, e dá para clicar em outros enquanto isso, e o momento épico vale por ovo. Desmarcar no meio = os que sobraram abrem juntos. O clique no botão e em volta dele (área invisível até o canto da tela) nunca abre ovo. Todos os ovos já foram abertos no servidor: sair no meio não perde nada. O aviso de Prismático/Arco-íris para todos sai só quando aquele ovo abre (`HatchShown` com o id; `EggConfig.Announce.MaxWait` 60 → 300 s).

- 20/11/2026 (pedido do usuário): **Tung** com +100 de Vida e +30 de Ataque base (2.200/280) e a última das 3 pancadas 3.5x sem estrelas (era 3x). [Tabela de stats](brainrots.md)
- 08/12/2026 (pedido do usuário): **Tung** com a última pancada 2.75x (era 3.5x; 6.88x com 3★) e passiva nova **Quebra-escudo** (efeito `ShieldBreak`, `Percent` 15%, cresce com as estrelas: 22,5/30/37,5%): todo golpe que acerta tira essa fração do MAIOR escudo que o alvo já teve (`ShieldPeak`, guardado no `hurt` do `BattleEngine`) antes do dano; vale na Torre, PvP e Arena, ainda não na briga do Coliseu. Conferir: `lune run tools/battlesim/tung_check`. [Luta e Torre](pve.md)
  - Na tela (08/12/2026, pedido do usuário): número "-N" azul do escudo em itálico (`Client/UI/SlantText`: a Fredoka não tem itálico, o texto é cortado em 8 faixas deslocadas) um pouco mais para a direita (`BattleFxConfig.ShieldBreak.Side`) e 12–16 estilhaços de vidro saindo do peito em círculo, somem em menos de 0,4 s (`Client/UI/GlassShards`, os 2 cacos 7x7 do usuário desenhados pelo `PixelSprite`, sem upload; números em `BattleFxConfig.ShieldBreak.Shards`). Desde 30/12/2026 (pedido do usuário) os cacos são presos ao mundo, em studs (`StudsPerPixel`): de longe ficam pequenos, na Arena e no poste da metralhadora também; na luta 3x3 iguais. Luta por turnos e Arena (evento `ShieldBroken` no golpe).
- 21/11/2026: planetas do Ovo Cósmico do evento tinham sumido desde o streaming (o Model chegava antes das peças e o `EggFxController` desistia). Agora o ovo é `Atomic` (`CosmicEgg.buildEgg`) e o controller espera o centro chegar.
- 21/11/2026 (pedido do usuário): `Client/UI/ViewportParticles` apagado (efeitos 2D horríveis do Trovão e do Fogo na mochila e nos popups). Telas 3D sem partícula; os ovos no mundo continuam com as deles. Zoom para trás do momento épico ao abrir ovo +50% (`EPIC_FOV` 1,33).

- 21/11/2026 (pedido do usuário, bronca): chamas de peças do Ovo de Fogo nas telas (`fireTongues`, CornerWedges + brasas) APAGADAS do código; depois corrigido: Trovão só perdeu os raios 2D em flipbook (`Bolts` do `lightningEffect`) em todo lugar; os raios de peças ficam. 24/11/2026: os `Bolts` VOLTARAM (o usuário só queria sem eles na tela de abrir ovo, que já não mostra os enfeites do Trovão por `HatchNoFx`).
- Time que segue no chão (28/11/2026, pedido do usuário): `FollowController` `groundAt` procura o chão até `AIR_FOLLOW_HEIGHT` (50) studs abaixo dos pés do dono; sem chão nessa distância, vai na altura do dono.

#### Tralalero e Cappuccino (24/12/2026, pedido do usuário)
- Tralalero: Ataque 210 >> 190. Poder 8.785 >> 8.356.
- Cappuccino: Ataque 380 >> 300, Vida 1.200 >> 1.400, revide 0,3x >> 0,5x do Ataque (1★ 0,75x, 2★ 1x, 3★ 1,25x). Poder 8.542 >> 8.198.
- Medido 1 contra 1 (nível 100, 200 lutas, sem artefatos): o Tralalero perde mais em quase tudo até 2★ (contra a Morbura 2★, 72% >> 50%) e quase não muda com 3★. O Cappuccino cai no 0★ (contra a Morbura 60% >> 41%) e com 2★ e 3★ fica quase igual. Falta medir em times de 3.

### Campo de ovos

Ovos em Brainrots e ovos, tacos em [Evento do Bombardiro](eventos.md), rodadas em [Máquina de Vendas](lojas.md).

Pedido do usuário em 11/11/2026: os ovos saíram da praça e ficam **no chão, no centro da ilha**, dentro do canal. A praça dos ovos não vende mais.

#### Lugares
- 50 lugares na terra do centro (eram 30 até 21/11/2026): peças invisíveis em `Map/EggField/Spot1..50`, salvas no mapa, com a etiqueta `EggFieldSpot`. **Para mudar um lugar, arraste a peça no Studio.**
- Cada lugar tem os atributos `Index`, `Rare` e `Divine`. Os 14 mais perto do meio são **raros** (17 até 16/12/2026) e, deles, os 5 mais perto são **divinos** (o uso vem depois; eram 10 e 3 com 30 lugares, a mesma proporção). Os lugares ficam a 14 studs ou mais um do outro, só na terra.
- **Centro maior** (21/11/2026, pedido do usuário; Mapa - Studio e Git): a terra do centro com o raio 50% maior (apótema 63 → 94,5) e o canal 50% mais largo (até 123); pontes mais compridas, pista igual. Os 30 lugares foram junto (× 1,5) e entraram mais 20. Continuaram 20 ovos por troca até 22/11/2026 (agora 34: 8 raros + 26 comuns).
- Em cada rodada da Máquina de Vendas (minutos 0 e 6 da agenda global desde 12/11/2026; era 0 e 10), o campo é refeito: desde 22/11/2026 sempre **8 dos 17 lugares raros e 26 dos 33 comuns** ganham um ovo (FilledRare/FilledCommon, cada grupo sorteado à parte; antes 20 de 50 quaisquer). Cada servidor tem os seus ovos (18/11/2026, pedido do usuário; antes todos iguais): `Random.new(Seed + rodada + serverSalt)`, com `serverSalt` sorteado quando o servidor abre. Admin Abuse, Super Admin Abuse e Hora do Rush valem em todos (mudam as regras do sorteio).

#### Hora do Rush (17/11/2026)
- Toda 10ª troca do campo = a da hora cheia (1:00, 2:00...). As rodadas de 6 min já contam do horário Unix, então a múltipla de 10 sempre começa no :00 (no Brasil também; fuso de meia hora veria no :30).
- Ovos que rolarem menos que 150% viram 150% (ficam de 150% a 400%). A raridade não muda.
- Na troca de antes, o cronômetro do centro mostra "HORA DO RUSH EM" (laranja) e sai um aviso para todos; na troca do rush, outro aviso.
- Admin Abuse e Super Admin Abuse têm prioridade no título; o mínimo de 150% vale por cima deles também.
- `EggFieldConfig.RushHour` + `EggFieldConfig.isRushRotation(rodada)`; servidor em `EggFieldService` (`layout`/`refill`), cliente no `updateResetTimer` do `EggFieldController`.

#### Modo blitz (24/11/2026)
- Em cada troca de verdade do campo, 4% de chance de a **próxima** ser Modo blitz. O sorteio é de cada servidor, não é global.
- Sorteou: aviso para o servidor e o cronômetro do centro mostra "MODO BLITZ EM" (azul) até ela; junto com outros modos (Admin Abuse, Super Admin Abuse, Hora do Rush) o título junta todos: "ADMIN ABUSE + BLITZ EM", "RUSH + BLITZ EM" (cor do primeiro).
- Na rodada blitz, os ovos do centro trocam a cada **20 s** durante **2 min 40 s** (`SwapSeconds`, `Duration` 160; 25/11/2026, era 3 min; 24/11/2026, antes 25 s até a próxima troca de verdade). O cronômetro mostra "BLITZ! OVOS NOVOS EM" e conta até a próxima trocadinha; a última conta até o fim do blitz com "MODO BLITZ FINALIZANDO EM" (`EndingTitle`). No fim, o campo troca mais uma vez e fica até a próxima troca de verdade.
- Blitz sorteado DURANTE outro blitz (26/11/2026, bug achado pelo usuário: o novo apagava o atual na hora): os dois valem; o atual continua até o fim e o próximo vem na troca seguinte. Servidor guarda as rodadas marcadas numa lista (`blitz.rotations`); atributos `EggFieldBlitzRotation` (a mais nova) e `EggFieldBlitzPrevious` (a de antes), o cliente olha os dois.
- Com a Hora do Rush, todas as trocadinhas têm o mínimo de 150%. Ovos Dourado/Arco-íris rolam em cada trocadinha.
- `EggFieldConfig.BlitzMode` (Chance, SwapSeconds, títulos), `ShopRules.fieldBlitzStep(agora)` (trocadinha e hora da próxima, igual no servidor e no cliente), `EggFieldService` (`newRotation`, `MarkBlitz`, `blitz.step` no sorteio), atributo `EggFieldBlitzRotation` no Workspace, cliente no `updateResetTimer`.
- Ovo caído só volta para o ninho do mesmo sorteio (`Origin.Round` = `fieldRound`, sobe a cada troca).
- **Limite de quedas** (24/11/2026, pedido do usuário): o mesmo ovo cai no chão até `EggFieldConfig.MaxDrops` (5) vezes, somando tacadas, Largar, água e morte de qualquer jogador; na 6ª volta **na hora** para o ninho de onde saiu (sem voar), ou, se o sorteio mudou ou o ninho está ocupado, cai no centro do campo. A conta fica no `Origin.Drops` (viaja com o ovo entre cabeça e chão) e zera ao voltar. Tacada que devolve direto ao ninho (perto dele) não conta.

#### Raridade dos ovos
| Raridade | Chance | Ovo |
|---|---|---|
| Comum | 33% | Ovo de Ninho |
| Incomum | 30% | Ovo Listrado (verde; desde 12/11/2026) |
| Raro | 20% | Ovo Pintado (azul; desde 12/11/2026) |
| Épico | 10% | Ovo de Cristal |
| Lendário | 5,6% | Ovo Trovão |
| Mítico | 18% (lugar raro, desde 16/12/2026) | Ovo de Fogo |
| Prismático | 9% (lugar raro, desde 16/12/2026) | Ovo Buraco Negro |
| (acima do Prismático) | 5% (só lugar divino, 16/12/2026) | Ovo de Diamante |
| Prismático | 0,4% | (ainda não tem: sorteia de novo) |

Se um lugar comum tirar Lendário ou mais, o sorteio é refeito. Os lugares raros aceitam qualquer ovo.

O nome do ovo aparece em cima dele em branco, com o nome da raridade embaixo na cor dela e o preço (desde 11/11/2026, pedido do usuário; antes o nome era na cor da raridade e a raridade não aparecia). As chances não aparecem no campo (já estão na mochila; tirado a pedido em 11/11/2026). **O ninho de gravetos é do lugar, não do ovo**: só os lugares que ganharam ovo na rodada têm ninho (atributo `Nest` no lugar, posto pelo servidor). O ninho fica lá quando alguém pega o ovo e some quando o ovo é comprado (passou da linha).

#### Pegar e levar
- Cada ovo tem um **tamanho** sorteado (ver [Tamanho](brainrots.md)): o ovo aparece maior, sem número, e o brainrot que sair dele herda o tamanho.
- Ovos de Incomum para cima têm o **brilho no chão** na cor da raridade, igual às tralhas raras (`Client/UI/GroundHalo`, 12/11/2026).
- **Segurar E por 1,5 s** pega o ovo. Nessa hora o jogo só confere se você tem o dinheiro.
- O ovo vai na cabeça, igual a uma tralha (braços para cima), e você fica **55% mais lento** (era 20% até 12/11/2026). Com ovo na cabeça não dá para pegar outro, pegar tralha, ter o taco na mão nem se teleportar.
- **Água do canal**: o ovo cai onde você estava **0,75 s antes** de cair na água.
- **Tacada**: o ovo cai no chão onde você estava. Chão achado por raio de 600 studs para baixo (`groundAt`, 23/11/2026: com 40, tacada no alto de um pulo deixava o ovo flutuando).
- Morrer, nascer de novo ou sair do jogo também derruba o ovo (no último lugar seguro).
- Ovo derrubado fica **10 s** no chão (qualquer um pode pegar), **pisca nos 3 s finais** (igual às tralhas) e volta para o ninho de onde saiu. Se a rodada já trocou ou o ninho estiver ocupado, some.
- **Passou da linha amarela** (a borda de fora da mureta de fora do canal, octógono de apótema `Moat.Outer + CurbWidth` = 124,6; era 83,6 até 21/11/2026) com o ovo: o preço é cobrado e o ovo vai para a mochila (aba Ovos). Se faltar dinheiro nessa hora, o ovo cai de volta no campo.

- **Linhas vermelhas de entrega** (12/11/2026, pedido do usuário; `Client/EggDeliveryLineController`, `EggFieldConfig.DeliveryLine`): só quem está com o ovo na cabeça vê uma linha vermelha brilhante, piscando de leve, no finalzinho de cada uma das 4 pontes, bem em cima da linha de entrega. Passou dela, ganhou o ovo. Peças só no cliente. Em cima da linha flutua a placa "Saída / Zona segura", na língua do jogador: desde 31/12/2026 (pedido do usuário) um holograma 2D no estilo da placa da Torre, com o texto e as setas em verde, logo acima dos dois postes e da largura de um ao outro (`Client/UI/HoloSign`, `DeliveryLine.Banner`; era de pedra); vidro sólido, sem transparência nem linhas finas desde 01/01/2027 (de longe ficava serrilhada e dava para ver através). Contorno em Neon desde 01/01/2027, para brilhar como a da Torre.

#### Taco do centro
- Dentro da linha, quem está sem ovo recebe o **"Taco do centro"** já na mão (era "Taco do campo" até 12/11/2026, pedido do usuário). É a mesma força do taco do OVNI (cópia do `AirdropConfig.EventBat`, com outro nome para os eventos do Coliseu não tirarem ele). Saiu da linha, perde o taco 3 s depois (`BatGraceSeconds`). **Qualquer botão de teleporte tira o taco na hora** (`TeleportService` → `EggFieldService:RemoveBat`, 12/11/2026). Os 3 s só contam de quando o taco estava na mão: quem sai levando o ovo não ganha o taco do lado de fora (era um defeito: entregar o ovo dava o taco por 3 s fora da linha).
- Depois de levantar de uma tacada do taco do campo, fica **1 s sem levar outra** (`Bat.GetUpShield`, 12/11/2026, pedido do usuário): atributo `KnockShieldUntil` no personagem (`Server/Events/Knock`; o escudo começa no fim do `FrozenUntil`, caído ainda pode levar), escudo na cabeça e corpo azul pelo `Client/FrozenController` (status `KnockShield`).

#### Código
- `Config/EggFieldConfig`: números, chances e o taco.
- `Server/Services/EggFieldService`: sorteio, prompt, carregar, água, tacada (`Bat.onHit`) e entrega. Os ovos do chão são peças invisíveis em `Workspace.FieldEggs` (atributos `EggId`, `Rarity`, `Spot`, `Divine`). Quem carrega tem o atributo `CarriedEgg` no Player.
- `Client/EggFieldController`: desenha o ninho, o ovo, as placas e o ovo na cabeça de todos, e esconde o prompt de quem já carrega algo.
- Tutorial: ver [Tutorial](metas.md).
- Avisos: pegar não tem aviso; entregar mostra só "🥚 <ovo> guardado na mochila! −<preço>".
- Teleporte "Ovos": vai para a grama do lado da ponte sul (`EggFieldConfig.TeleportPoint`).
- Bot de teste do campo: `TestBotConfig.Bots`, "Bot do campo", parado na terra com o taco na mão (só no Studio).
- Pedestais da praça antiga (`Map/EggArea`): continuam no mapa, sem prompt.

#### 12/11/2026 (pedido do usuário)
- Botão **Largar [CTRL]** também com ovo na cabeça (`Client/JunkDropController` → remote `DropFieldEgg`): o ovo cai onde você está e vale a regra do ovo caído.
- Setas com ovo na cabeça: até a saída de ponte mais perto de **você** (antes, a mais perto do seu terreno).
- Cronômetro "OVOS NOVOS EM m:ss" flutuando 34 studs acima do centro (`EggFieldConfig.ResetTimer`, `Client/EggFieldController`), conta até a próxima rodada da Máquina de Vendas (agora a cada 6 min).
- Chances de cada ovo: Tabela de ovos e ouro.
- Ovo na cabeça (12/11/2026): fica com o que é da casca (`EggModel.build(..., { Static, Carried })` → `EggFx` `CARRIED`): o Ovo de Cristal mantém o vidro em duas camadas e os cristais fincados; chão, partículas e luz ficam só no chão.
- Ovo na cabeça fosco (12/11/2026, `EggFieldConfig.CarryMaterial` = Fabric; `matte` no `EggFieldController`: peças lisas viram foscas e `Reflectance` 0, cor e textura iguais): a casca lisa refletia o sol forte (Lighting Brightness 3,2) e as lâmpadas das pontes (PointLight, alcance 16, a 9,7 de altura), e o reflexo passava do limite do Bloom (Threshold 1,5). Escurecer foi tentado e recusado pelo usuário ("não é questão de escurecer"). Desde 13/11/2026 (pedido do usuário, "muito bloom em alguns lugares e ovos", print do Ovo de Cristal no chão brilhando inteiro) vale também no chão do campo e nos ovos da praça (`EggModel.matte`, o mesmo de antes, agora no `Shared/Brainrot/EggModel`; os enfeites perdem só o espelho), e o Bloom ficou mais fraco: Intensity 0,6→0,4, Threshold 1,5→1,8 (`Server/World/LightingSetup`; Neon e luzes brilham um pouco menos).
- Lentidão com o ovo pelo tamanho (12/11/2026, pedido do usuário): 35% (0%) → 70% (300%) → 85% (400%), em linha reta entre esses pontos (`EggFieldConfig.CarrySlowPoints`, `carrySlow`; 22/11/2026, era de 25% a 75%; antes 55% para todos). A skill "Ovo leve" tira até 18% DELA ([Árvore de skills](terreno.md)); comprar com o ovo na cabeça já vale.
- Tacada com o ovo na cabeça (12/11/2026, pedido do usuário; `EggFieldConfig.KnockToss`, `knockDrop` no `EggFieldService`): o ovo voa num arco girando (como a tralha largada) e cai 15 studs na direção do lugar de onde saiu. Se esse lugar está a até 15 studs (e vazio), o ovo volta para ele, no ninho. Se o ponto cair na água ou fora da linha, cai onde a pessoa estava. O cliente anima pelos atributos `DropFrom`/`DroppedAt` da peça (`tossEggs` no `EggFieldController`); o brilho do chão só aparece quando ele pousa.
- **João-bobo** (18/12/2026, pedido do usuário; `EggFieldConfig.Wobble` = 1 s, 24°): ovo que cai (Largar ou tacada) pousa tortinho, passa um pouco para o outro lado e fica reto, girando em volta da base (`wobbleEggs` no `EggFieldController`; ângulo × (1 − t) × cos(1,5π·t)). Na tacada inclina para o lado em que voava; no Largar o lado sai da posição. O servidor põe `DroppedAt` também no Largar (`placeLoose`). Brilho e feixe ficam fora do modelo até ele parar. A 6ª queda que volta ao ninho não balança.
- Pegar o ovo: segurar E por **0,5 s** (`HoldDuration`; era 1,5 s até 12/11/2026).
- A tacada do taco do campo tira **40 de Vida** do jogador (`Bat.PlayerDamage`, 12/11/2026, pedido do usuário; `Server/Events/Bat`). Ferido = barra vermelha em cima da cabeça para todo mundo (`Client/HealthBarController`; Vida cheia não mostra; a barra padrão do Roblox fica desligada). Morreu = larga o ovo (já era assim) e nasce de novo.
- Tacada do campo (12/11/2026, pedido do usuário): caído 2 s (era 1,5) e empurrão 20% mais fraco (força 0,8: subida 48, distância 28,8, giro 3,2; era 60/45/4).
- Ovo na cabeça (12/11/2026, pedido do usuário): igual ao do chão em TODOS os ovos, com os enfeites inteiros e animados (base de gelo do Cristal, disco do Buraco Negro, raios do Trovão...). Antes ia só o que era da casca (modo `Carried` do `EggFx`, apagado). O ninho do Ovo de Ninho não vai (é do lugar do campo). Fosco (`matte`) só na casca; os enfeites mantêm o material.
- Bots de teste parados (Plaza e "Bot do campo", 12/11/2026, pedido do usuário) valem como jogador: o taco do campo tira 40 de Vida deles (atributo `TakesBatDamage`), a Vida volta 1%/s (`TestBotConfig.RegenPerSecond`, igual ao jogador), a barra vermelha aparece, e morto espera `Players.RespawnTime` (o mesmo dos jogadores) e nasce de novo no lugar dele (`TestBotService`).
- Chances (12/11/2026, pedido do usuário): Ovo Trovão (Lendário) e Buraco Negro (Mítico) com o DOBRO da chance nos lugares raros: 11,25% e 2% (eram ~5,6% e 1%); pesos `RarityChance` Legendary 12,06 e Mythic 2,15 (o código divide pelo total, então os lugares comuns não mudam). Por rodada (~6,7 lugares raros com ovo): ~0,75 Trovão e ~0,13 Buraco Negro (um a cada ~7,5 rodadas, uns 45 min).
- Chances (14/11/2026, pedido do usuário): nos lugares raros **18% de Trovão e 8% de Buraco Negro**; pesos Legendary 22,62 e Mythic 10,05 (o Secret sorteia de novo, então o total é 93 + 22,62 + 10,05). Lugares comuns iguais. Por rodada: ~1,2 Trovão (pelo menos um em ~73% das rodadas, um a cada ~5 min) e ~0,53 Buraco Negro (pelo menos um em ~42%, um a cada ~11 min). Rodada sem nenhum dos dois: ~13%. Conferido no Studio em 14/11/2026: o sorteio refeito com a mesma semente deu o campo do chão igualzinho. Dobrar (36%/16%) foi feito e desfeito no mesmo dia, a pedido do usuário.
- Chances (15/11/2026, pedido do usuário): nos lugares raros Buraco Negro +50% (8% → 12%) e Trovão +30% (18% → 23,4%): `RarityChance` Mythic 17,28 e Legendary 33,69.
- Chances (15/11/2026, mais tarde, pedido do usuário): **Ovo de Fogo** = Mítico (12% no lugar raro, ~0,8 por rodada) e **Buraco Negro** = Prismático (6% no lugar raro, ~0,4 por rodada). Os dois e o Trovão só nascem em lugar raro. `RarityChance` Legendary 37,14 · Mythic 19,04 · Secret 9,52 (total 158,70; Comum a Épico = 58,6% no lugar raro: Ninho 20,8%, Listrado 18,9%, Pintado 12,6%, Cristal 6,3%). Lugares comuns iguais.
- Chances (21/11/2026, pedido do usuário): Ninho só **16%** no lugar raro. Comum a Épico com a mesma proporção (lugares comuns iguais), Lendário+ × 1,7237: `RarityChance` Legendary 64,02 · Mythic 32,82 · Secret 16,41 (total 206,25). Lugar raro: Ninho 16%, Listrado 14,5%, Pintado 9,7%, Cristal 4,8%, Trovão 31%, Fogo 15,9%, Buraco Negro 8% (~0,53 por rodada).
- Chances (16/12/2026, pedido do usuário): **Ovo de Diamante** novo no campo (40.000 💎, Mítico 60% / Prismático 40%) e no lugar raro **Fogo 18%, Buraco Negro 9%, Diamante 5%**; os 32% saíram dos outros na mesma proporção (Comum a Épico 93 e Trovão 64,02 iguais, então os lugares comuns não mudam): `RarityChance` Mythic 41,564 · Secret 20,782 · Diamond 11,546 (total 230,91). Lugar raro: Ninho 14,3%, Listrado 13%, Pintado 8,7%, Cristal 4,3%, Trovão 27,7%, Fogo 18%, Buraco Negro 9%, Diamante 5%. Por troca (8 lugares raros): ~1,44 Fogo, ~0,72 Buraco Negro, ~0,4 Diamante (uns 4 por hora). O Diamante não é uma raridade: é o tipo `Diamond` do `RarityChance`/`EggByRarity` e usa a raridade do `EggFieldConfig.KindRarity` (Prismático: lugar raro, cor do nome, Correio; `EggFieldConfig.realRarity`). Desde 21/12/2026 nasce Dourado/Arco-íris como os outros; entra no Super Admin Abuse com o peso dele.
- Ovo de Diamante só nos 5 lugares divinos (16/12/2026, pedido do usuário; atributo `Divine`, hoje Spot1, 2, 36, 42 e 45, todos raros): `EggFieldConfig.DivineOnly`, `rollEgg(..., divine)` sorteia de novo fora deles. No divino 5%; nos outros raros o Diamante sai da conta (Fogo ~18,9%, Buraco Negro ~9,5%). Por troca: ~0,12 Diamante (5 divinos entre 17 raros, 8 cheios ≈ 2,35 divinos com ovo).
- Diamante em média **0,4 por troca** (16/12/2026, pedido do usuário; era ~0,12): `RarityChance.Diamond` 11,546 → 44,93 = 17% no lugar divino (0,4 ÷ 2,35). Lugar divino: Ninho 12,5%, Listrado 11,4%, Pintado 7,6%, Cristal 3,8%, Trovão 24,2%, Fogo 15,7%, Buraco Negro 7,9%, Diamante 17%. Os outros lugares não mudam (uns 4 Diamantes por hora).
- Admin Abuse marca a PRÓXIMA troca: apertar várias vezes antes dela = uma rodada gigante só.
- Taco do centro (12/11/2026, pedido do usuário): fica na mão mais 3 s depois de sair da linha (`BatGraceSeconds`) e, com `BatOnlyHitsInside` (ligado), só quem está dentro da linha apanha dele (`Bat` `CanHit`, posto pelo `EggFieldService` no Start).
- O brilho do Ovo Buraco Negro (Neon: casca preta, contorno branco, disco roxo) o usuário GOSTA (13/11/2026, já com o Bloom 0,4/1,8): não tirar ao mexer em Bloom ou deixar coisas foscas.
- 14/11/2026 (pedido do usuário): Ovo de Ninho do tutorial. Enquanto alguém está no passo FindEgg sem ovo na cabeça, o campo mantém um Ovo de Ninho no chão para cada um (`EggFieldService` `keepTutorialNests`, a cada tick): pegaram, nasce outro num lugar vazio; sem lugar vazio, no lugar de um ovo que não é de Ninho. Some na troca de rodada como os outros.
- 14/11/2026 (pedido do usuário): esse Ovo de Ninho do tutorial sai sempre com 50% de tamanho (`EggFieldConfig.TutorialNestSize`; antes sorteava).
- 14/11/2026 (pedido do usuário): ovo do campo na cabeça (ainda não pago, `CarriedEgg`) tem borda vermelha igual à amarela do tutorial (`TutorialOutline.attach(model, cor, "Shell")`: Highlight + casca de malha do avesso DENTRO do Model, que anda junto pelo `PivotTo`), com `DepthMode` Occluded (não aparece através das paredes). Vale para todo mundo, você também; o ovo da mochila na mão (`HeldEgg`) não tem.
- Preços (15/11/2026, pedido do usuário): Trovão 900 💎, Ovo de Fogo 2.500 💎, Buraco Negro 8.000 💎.

#### Ovo Dourado e ovo Arco-íris (21/11/2026, pedido do usuário)
- Em cada troca do campo: dado de **15% de Dourado** (desde 24/11/2026; era 1%, 1,5%, 3%, 5%, 7%, 10%) e **3,5% de Arco-íris** (desde 24/11/2026; era 0,5%, 1%, 1,5%, 2%) POR TROCA (não por lugar), em `EggFieldConfig.MutatedEggs.Chance`. Acertou: nasce um ovo com mutação, o TIPO sorteado com o mesmo peso entre os 8 ovos do campo (Ninho = Buraco Negro = Diamante; 21/11/2026, pedido do usuário; o Diamante entrou em 21/12/2026: todo ovo do campo tem a mesma chance, não importa a chance normal de nascer), os raros (Trovão, Fogo, Buraco Negro) só em lugar raro, o Diamante só nos divinos (tamanho dele de 60% a 400%, `mutatedSize`; conferir `lune run tools/battlesim/mutated_eggs_check`) e os outros em qualquer lugar; fica no lugar do ovo que estava lá, com o tamanho dele (lugar vazio = tamanho sorteado), e o dado rola de novo (`pickMutated`), então dá para sair dois na mesma troca (15% × 15% ≈ 2,25% para dois Dourados). O Arco-íris rola primeiro. Sorteio no `layout` (`rollMutations` no `EggFieldService`), pela mesma semente da rodada.
- O ovo é uma cópia do normal com id próprio `<ovo>_Golden` / `<ovo>_Rainbow` (`EggConfig.Mutated`, `EggConfig.mutatedId/baseId/mutationOf`; nome "Ovo Trovão Dourado"). Por isso guarda, abre, segura na mão, doa, vai para o Depósito e vende no Correio como qualquer ovo. Mesmas espécies e chances do ovo normal.
- Abrir: o brainrot sai sempre com a mutação do ovo; o Dourado ainda tem a chance normal de Arco-íris de todo ovo (0,3% × rebirths), `MutationConfig.rollMutatedEgg` no `EggService:Grant`. O Arco-íris sai sempre Arco-íris.
- Visual: `MutationConfig` `EggLook` → `EggModel.applyMutation` (textura da casca tingida + película da mesma malha 3% maior e meio transparente, "MutationLayer": o MESMO degradê dos brainrots como textura da película (Dourado `Look.Stripes.Sum`, 28% transparente; Arco-íris `Look.Rainbow.Stripes.Sum`, 55%) girando em volta do ovo a 0,42 volta/s, então as cores andam; 21/11/2026, pedido do usuário). Etiqueta `Mutated` + atributo `MutationEgg`: o `MutationFxController` pisca a película (clarão que vai e volta) e solta os brilhinhos iguais aos dos brainrots com mutação. Vale no chão, na cabeça, na mochila e na tela de abrir ovo.
- No chão: feixe de luz para cima como o das tralhas raras, um pouco maior (`MutatedEggs.Beam`: raio 0,7 e altura 24; tralha 0,45 e 15; desde 24/11/2026 +30% de altura para cima a cada 50% de tamanho acima de 100%, proporcional: 200% = 1,6x, 400% = 2,8x, `GrowFrom/GrowStep/GrowPerStep`), amarelo no Dourado e em arco-íris no Arco-íris (`RarityPaint.rainbow` em cada `Beam`). Nome do ovo na cor da mutação.
- Aviso para o servidor inteiro quando sai (21/11/2026, pedido do usuário: "apenas um toast"; o popup próprio `MutatedEggAlertController` e o remote foram apagados): `Net.announce` "✨ Ovo Trovão Dourado apareceu no campo!" (🌈 e letras em arco-íris no Arco-íris), 6 s, escondido no tutorial.
- O Ovo de Ninho do tutorial nunca toma o lugar de um ovo com mutação.
- Mochila: ovos com mutação primeiro (Arco-íris antes), linha "✨ Brainrot sempre Dourado" no detalhe.
- Correio: mínimo = mínimo do ovo normal × 2 (Dourado) ou × 3 (Arco-íris), `MarketConfig.MutatedEggMinMultiplier` ([Correio](lojas.md)). O Ninho Dourado/Arco-íris pode ser vendido (só o Ninho normal não).

- 21/11/2026: passar da linha com o ovo e pagar toca também o som de pegar conquista (`SoundConfig.AchievementClaim`, pelo `UiSound`, direto na tela).

- **Lugares raros mais no meio** (22/11/2026, pedido do usuário: um Ovo de Fogo nascia quase na beirada): depois do centro 1,5x os 17 raros iam até 40 studs do meio (campo até ~68). Agora: Spot1 no centro, anel de 6 a 13 studs e anel de 10 a 26 studs (menor distância entre lugares 13; antes ~15). Os comuns não mudaram (42–68). Divinos continuam no centro e no anel de 13.
- **Menos lugares raros** (16/12/2026, pedido do usuário: estavam muito para fora): Spot9, Spot10 e Spot11 viraram comuns (`Rare` falso, mexido no Studio). Agora 14 raros (até ~33 studs do meio) e 36 comuns; continuam 8 raros + 26 comuns com ovo por troca.
- 22/11/2026 (pedido do usuário): ovo Dourado 7% e Arco-íris 2% por troca (`EggFieldConfig.MutatedEggs.Chance`; eram 5% e 1,5%).
- 23/11/2026 (pedido do usuário): ovo Dourado **10%** por troca (Arco-íris segue 2%).
- 24/11/2026 (pedido do usuário): ovo Dourado **15%** e Arco-íris **3,5%** por troca.
- **Visíveis da ilha toda** (22/12/2026, pedido do usuário): ovos e ninhos não somem por distância no Médio nem no Baixo; no Baixo, dentro do Coliseu, somem na distância normal. Desempenho
- **Troca sem travada** (24/12/2026, pedido do usuário): o campo novo aparece aos poucos, em menos de 1 s, os ovos mais perto primeiro. Desempenho

### Tabela de ovos e ouro

Feita em 12/11/2026, a pedido do usuário. Números tirados de `Config/BrainrotConfig` (`GoldMin`, `GoldMaxMultiplier`, `DiamondCurve`) e `Config/EggConfig`. Mudou a config = refazer a conta (ver "Como refazer").

#### Moedas por segundo (💰/s) de cada raridade
O brainrot nasce com mínimo × m, com m de 1 a 4 (12/11/2026, pedido do usuário; era 10): a curva dos diamantes de 1x a 10x
(`GoldCurveTop`) comprimida para 1x–4x (`GoldMaxMultiplier`), então o 4x continua tão raro quanto o 10x era. Número inteiro.
Chance de vir com 1,5x ou mais: 35,7%; 2x ou mais: 14,4%; 3x ou mais: 2,6%; 4x: 0,5%. Ver [Cofre e vitrine](terreno.md).
Mínimos de 12/11/2026 (pedido do usuário): os de antes +50% e arredondados para cima (eram 0,5 / 1,5 / 3 / 7,5 / 15 / 35 / 125).
23/11/2026 (pedido do usuário): tudo dobrado (eram 1 / 3 / 5 / 12 / 23 / 53 / 188); os já chocados dobraram pela migração 15 (`Gold.upgrade`, marca `GoldVersion` no brainrot; os anunciados no [Correio](lojas.md) dobram ao voltar ou ao chegar no comprador).
O [Tamanho](brainrots.md) multiplica o que ele gera no pedestal: × (1 + tamanho/200), até 3x com 400% (`Gold.perSecond`).

| Raridade | Mínimo | Máximo (sem tamanho) | Máximo com 400% | Metade vem com até | Média (sem tamanho) |
|---|---|---|---|---|---|
| Comum | 2 | 8 | 24 | 2 | 3 |
| Incomum | 6 | 24 | 72 | 8 | 9 |
| Raro | 10 | 40 | 120 | 14 | 15 |
| Épico | 24 | 96 | 288 | 32 | 36 |
| Lendário | 46 | 184 | 552 | 60 | 69 |
| Mítico | 106 | 424 | 1.272 | 140 | 159 |
| Prismático | 376 | 1.504 | 4.512 | 498 | 564 |

#### Chance de raridade de cada ovo (sem Sorte)
Com Sorte de ovo as chances mudam (`Shared/Brainrot/EggOdds`; a mochila mostra já com a Sorte).

| Ovo | Preço | Comum | Incomum | Raro | Épico | Lendário | Mítico | Prismático |
|---|---|---|---|---|---|---|---|---|
| Ovo de Ninho | 100 💰 | 82,41% | 15% | 2% | 0,4% | 0,15% | 0,04% | — |
| Ovo Listrado (verde) | 10 💎 | 47,41% | 35% | 15% | 2% | 0,4% | 0,15% | 0,04% |
| Ovo Pintado (azul) | 80 💎 | 20% | 41,41% | 30% | 8% | 0,4% | 0,15% | 0,04% |
| Ovo de Cristal | 250 💎 | | 22% | 39,45% | 28% | 10% | 0,4% | 0,15% |
| Ovo Trovão | 900 💎 | | | 12% | 34,2% | 40% | 11,8% | 2% |
| Ovo de Fogo | 2.500 💎 | | | | 32,5% | 28,3% | 32,2% | 7% |
| Ovo Buraco Negro | 8.000 💎 | | | | | 42% | 40% | 18% |
| Ovo de Diamante | 40.000 💎 | | | | | | 60% | 40% |
| Ovo Cósmico (Coliseu e Bombardiro) | prêmio | | | | | 80% | 12% | 8% |
| Ovo da Natureza (Patapim) | prêmio | | | | 47% | 23,5% | 23,5% | 6% (Patapim 3%, Morangofanto 3%) |
| Ovo Raro (Torre) | prêmio | | | 89,45% | 8% | 2% | 0,4% | 0,15% |
| Ovo Épico (Torre) | prêmio | | | | 89,6% | 8% | 2% | 0,4% |
| Ovo Lendário (Torre/PvP) | prêmio | | | | | 90% | 8% | 2% |
| Ovo Mítico e do Mestre | prêmio | | | | | | 90% | 10% |
| Ovo Prismático | prêmio | | | | | | | 100% |

27/12/2026 (pedido do usuário): o Sharex entrou em todo ovo com Prismático, menos no da Natureza. A mesma fatia, agora dividida por 7 (Trovão 0,29% cada, Fogo 1%, Buraco Negro 2,57%, Diamante 5,71%, Cósmico 1,14%). [Habilidade Print](combate.md)

25/12/2026 (pedido do usuário): o Beegy entrou em todo ovo com Prismático, menos no da Natureza. A mesma fatia, agora dividida por 6 (Trovão 0,33% cada, Fogo 1,17%, Buraco Negro 3%, Diamante 6,67%, Cósmico 1,33%). [Habilidade Que Vergonha](combate.md)

23/12/2026 (pedido do usuário): a Morbura entrou em todo ovo com Prismático, menos no da Natureza. A fatia de Prismático é a mesma, dividida por 5 em vez de 4 (Buraco Negro 4,5% → 3,6% cada, Diamante 10% → 8%). [Habilidade Garras de Rainha](combate.md)

16/12/2026 (pedido do usuário): Prismático do Trovão 4% → 2%, do Fogo 10% → 7% e do Buraco Negro 40% → 18% (o que saiu foi para o Mítico; no Buraco Negro Mítico 40% e Lendário 42%); Cósmico sem Épico e com 8% de Prismático (era 1%), tamanho de 250% a 400% com a mesma chance; Natureza sem Raro.

Também em 15/11/2026 (pedido do usuário): Cristal com Lendário 10% (era 2%; pagaram Incomum 25→22% e Raro 44,5→40%) e Trovão com Raro só 12% (era 27,1%; Lendário 11,7→22% e Épico 47,4→52,2%), para o Trovão (4x o preço) ser bem melhor.

Mais tarde em 15/11/2026 (pedido do usuário): Trovão com Lendário 40% (era 22%); os 18% saíram do Épico (52,2% → 34,2%). Raro, Mítico e Prismático iguais. Pesos: Épico 1140 cada (3), Lendário 1000 cada (4).

Raridades pequenas de 15/11/2026 (pedido do usuário, `EggConfig.TinyRarities`): pagas pela maior fatia de cada ovo (Ninho e Listrado: Comum; Pintado: Incomum; Cristal: Raro). O Ovo de Ninho é o único sem Prismático (`NoTinyRarities`, 16/11/2026).

#### Com Sorte de ovo (conta e pesos de 16/12/2026)
Itens: Biscoito +30%, Prato de Massa +60%, Banquete +120%. Rebirth 15 = +300%. Máximo do jogo +510% = os três + rebirth 15.

| Ovo | Sorte | Comum | Incomum | Raro | Épico | Lendário | Mítico | Prismático |
|---|---|---|---|---|---|---|---|---|
| Ovo de Ninho | sem | 82,41% | 15,00% | 2,00% | 0,40% | 0,15% | 0,04% | — |
| Ovo de Ninho | +30% | 81,21% | 15,93% | 2,19% | 0,45% | 0,17% | 0,05% | — |
| Ovo de Ninho | +60% | 79,95% | 16,89% | 2,40% | 0,50% | 0,20% | 0,06% | — |
| Ovo de Ninho | +120% | 77,23% | 18,94% | 2,87% | 0,63% | 0,26% | 0,08% | — |
| Ovo de Ninho | +300% | 67,43% | 25,86% | 4,74% | 1,20% | 0,57% | 0,20% | — |
| Ovo de Ninho | +510% | 53,36% | 34,48% | 7,90% | 2,37% | 1,34% | 0,55% | — |
| Ovo Listrado | sem | 47,41% | 35,00% | 15,00% | 2,00% | 0,40% | 0,15% | 0,04% |
| Ovo Listrado | +30% | 45,25% | 35,99% | 15,92% | 2,17% | 0,45% | 0,17% | 0,05% |
| Ovo Listrado | +60% | 43,10% | 36,93% | 16,87% | 2,36% | 0,49% | 0,20% | 0,05% |
| Ovo Listrado | +120% | 38,85% | 38,64% | 18,81% | 2,76% | 0,61% | 0,25% | 0,07% |
| Ovo Listrado | +300% | 27,08% | 42,13% | 24,82% | 4,20% | 1,07% | 0,52% | 0,17% |
| Ovo Listrado | +510% | 16,27% | 42,63% | 31,39% | 6,29% | 1,89% | 1,10% | 0,43% |
| Ovo Pintado | sem | 20,00% | 41,41% | 30,00% | 8,00% | 0,40% | 0,15% | 0,04% |
| Ovo Pintado | +30% | 18,55% | 41,39% | 30,96% | 8,45% | 0,43% | 0,17% | 0,05% |
| Ovo Pintado | +60% | 17,19% | 41,30% | 31,89% | 8,92% | 0,47% | 0,18% | 0,05% |
| Ovo Pintado | +120% | 14,67% | 40,93% | 33,68% | 9,88% | 0,54% | 0,23% | 0,07% |
| Ovo Pintado | +300% | 8,82% | 38,49% | 38,34% | 12,99% | 0,82% | 0,40% | 0,13% |
| Ovo Pintado | +510% | 4,62% | 33,93% | 42,24% | 16,91% | 1,27% | 0,74% | 0,29% |
| Ovo de Cristal | sem | — | 22,00% | 39,45% | 28,00% | 10,00% | 0,40% | 0,15% |
| Ovo de Cristal | +30% | — | 21,20% | 39,24% | 28,53% | 10,44% | 0,43% | 0,16% |
| Ovo de Cristal | +60% | — | 20,42% | 39,02% | 29,05% | 10,88% | 0,46% | 0,18% |
| Ovo de Cristal | +120% | — | 18,90% | 38,49% | 30,06% | 11,81% | 0,52% | 0,22% |
| Ovo de Cristal | +300% | — | 14,76% | 36,40% | 32,82% | 14,88% | 0,77% | 0,36% |
| Ovo de Cristal | +510% | — | 10,76% | 33,15% | 35,33% | 18,94% | 1,18% | 0,65% |
| Ovo Trovão | sem | — | — | 12,00% | 34,21% | 40,01% | 11,78% | 2,00% |
| Ovo Trovão | +30% | — | — | 11,55% | 33,72% | 40,39% | 12,21% | 2,12% |
| Ovo Trovão | +60% | — | — | 11,11% | 33,23% | 40,76% | 12,65% | 2,25% |
| Ovo Trovão | +120% | — | — | 10,27% | 32,21% | 41,45% | 13,55% | 2,52% |
| Ovo Trovão | +300% | — | — | 8,01% | 28,98% | 43,05% | 16,45% | 3,51% |
| Ovo Trovão | +510% | — | — | 5,85% | 25,03% | 43,94% | 20,14% | 5,05% |
| Ovo de Fogo | sem | — | — | — | 32,54% | 28,26% | 32,20% | 7,00% |
| Ovo de Fogo | +30% | — | — | — | 31,64% | 28,14% | 32,91% | 7,32% |
| Ovo de Fogo | +60% | — | — | — | 30,74% | 28,00% | 33,61% | 7,65% |
| Ovo de Fogo | +120% | — | — | — | 28,97% | 27,68% | 35,00% | 8,34% |
| Ovo de Fogo | +300% | — | — | — | 23,93% | 26,39% | 39,01% | 10,67% |
| Ovo de Fogo | +510% | — | — | — | 18,67% | 24,33% | 43,15% | 13,85% |
| Ovo Buraco Negro | sem | — | — | — | — | 42,00% | 40,00% | 18,00% |
| Ovo Buraco Negro | +30% | — | — | — | — | 41,19% | 40,27% | 18,54% |
| Ovo Buraco Negro | +60% | — | — | — | — | 40,39% | 40,52% | 19,09% |
| Ovo Buraco Negro | +120% | — | — | — | — | 38,79% | 40,99% | 20,22% |
| Ovo Buraco Negro | +300% | — | — | — | — | 34,08% | 42,10% | 23,83% |
| Ovo Buraco Negro | +510% | — | — | — | — | 28,84% | 42,75% | 28,41% |
| Ovo de Diamante | sem | — | — | — | — | — | 60,00% | 40,00% |
| Ovo de Diamante | +30% | — | — | — | — | — | 59,45% | 40,55% |
| Ovo de Diamante | +60% | — | — | — | — | — | 58,89% | 41,11% |
| Ovo de Diamante | +120% | — | — | — | — | — | 57,78% | 42,22% |
| Ovo de Diamante | +300% | — | — | — | — | — | 54,39% | 45,61% |
| Ovo de Diamante | +510% | — | — | — | — | — | 50,39% | 49,61% |
| Ovo Cósmico | sem | — | — | — | — | 80,00% | 12,00% | 8,00% |
| Ovo Cósmico | +30% | — | — | — | — | 79,43% | 12,23% | 8,34% |
| Ovo Cósmico | +60% | — | — | — | — | 78,85% | 12,46% | 8,70% |
| Ovo Cósmico | +120% | — | — | — | — | 77,63% | 12,92% | 9,44% |
| Ovo Cósmico | +300% | — | — | — | — | 73,65% | 14,33% | 12,02% |
| Ovo Cósmico | +510% | — | — | — | — | 68,34% | 15,95% | 15,71% |
| Ovo da Natureza | sem | — | — | — | 47,00% | 23,50% | 23,50% | 6,00% |
| Ovo da Natureza | +30% | — | — | — | 45,98% | 23,54% | 24,17% | 6,31% |
| Ovo da Natureza | +60% | — | — | — | 44,95% | 23,58% | 24,84% | 6,64% |
| Ovo da Natureza | +120% | — | — | — | 42,89% | 23,60% | 26,18% | 7,33% |
| Ovo da Natureza | +300% | — | — | — | 36,72% | 23,32% | 30,25% | 9,71% |
| Ovo da Natureza | +510% | — | — | — | 29,77% | 22,34% | 34,78% | 13,11% |
| Ovo Raro | sem | — | — | 89,45% | 8,00% | 2,00% | 0,40% | 0,15% |
| Ovo Raro | +30% | — | — | 89,15% | 8,17% | 2,09% | 0,43% | 0,16% |
| Ovo Raro | +60% | — | — | 88,84% | 8,33% | 2,19% | 0,46% | 0,18% |
| Ovo Raro | +120% | — | — | 88,19% | 8,68% | 2,39% | 0,53% | 0,22% |
| Ovo Raro | +300% | — | — | 85,95% | 9,76% | 3,10% | 0,80% | 0,38% |
| Ovo Raro | +510% | — | — | 82,71% | 11,11% | 4,17% | 1,30% | 0,72% |
| Ovo Épico | sem | — | — | — | 89,60% | 8,00% | 2,00% | 0,40% |
| Ovo Épico | +30% | — | — | — | 89,31% | 8,17% | 2,10% | 0,43% |
| Ovo Épico | +60% | — | — | — | 89,01% | 8,34% | 2,20% | 0,46% |
| Ovo Épico | +120% | — | — | — | 88,38% | 8,68% | 2,41% | 0,53% |
| Ovo Épico | +300% | — | — | — | 86,25% | 9,78% | 3,17% | 0,80% |
| Ovo Épico | +510% | — | — | — | 83,22% | 11,15% | 4,34% | 1,28% |
| Ovo Lendário | sem | — | — | — | — | 90,00% | 8,00% | 2,00% |
| Ovo Lendário | +30% | — | — | — | — | 89,72% | 8,19% | 2,09% |
| Ovo Lendário | +60% | — | — | — | — | 89,43% | 8,37% | 2,19% |
| Ovo Lendário | +120% | — | — | — | — | 88,84% | 8,76% | 2,40% |
| Ovo Lendário | +300% | — | — | — | — | 86,84% | 10,01% | 3,15% |
| Ovo Lendário | +510% | — | — | — | — | 84,08% | 11,63% | 4,29% |
| Ovo Mítico | sem | — | — | — | — | — | 90,00% | 10,00% |
| Ovo Mítico | +30% | — | — | — | — | — | 89,79% | 10,21% |
| Ovo Mítico | +60% | — | — | — | — | — | 89,58% | 10,42% |
| Ovo Mítico | +120% | — | — | — | — | — | 89,14% | 10,86% |
| Ovo Mítico | +300% | — | — | — | — | — | 87,74% | 12,26% |
| Ovo Mítico | +510% | — | — | — | — | — | 85,91% | 14,09% |

Em 12/11/2026 o Listrado (verde) e o Pintado (azul) trocaram de degrau (pedido do usuário: a cor do ovo bater com a raridade, verde = Incomum, azul = Raro); os preços e as chances ficaram nos degraus. O ovo de 10 💎 ganhou os 2% de Épico em 12/11/2026 (saíram do Comum, que era 50%). Em 13/11/2026 o Prismático subiu para 4% no Trovão (era 0,4%) e 10% no Buraco Negro (era 1,8%) e o Mítico subiu metade disso (9,8% e 29,2%); pagaram as duas mais baixas do ovo, 75% a pior e 25% a segunda (como era a Sorte até 15/11/2026). O Ovo Cósmico passou a ter Mítico 6% e Prismático 1% no mesmo dia (`COSMIC_SHARES` no `EggConfig`; Épico e Lendário dividem o resto na proporção do Buraco Negro; dentro da raridade, os pesos do Buraco Negro).

#### Qual ovo nasce em cada lugar do Campo de ovos
Cada um dos 20 lugares com ovo sorteia a raridade (`EggFieldConfig.RarityChance`, pesos). Nos lugares comuns: Comum 35,5% (Ninho), Incomum 32,3% (Listrado), Raro 21,5% (Pintado), Épico 10,8% (Cristal). Nos lugares raros (desde 21/11/2026): Comum 16% (Ninho), Incomum 14,5% (Listrado), Raro 9,7% (Pintado), Épico 4,8% (Cristal), Lendário 31% (Trovão), Mítico 15,9% (Fogo), Prismático 8% (Buraco Negro). Antes (15/11): 20,8/18,9/12,6/6,3/23,4/12/6%. Desde 16/12/2026: Ninho 14,3%, Listrado 13%, Pintado 8,7%, Cristal 4,3%, Trovão 27,7%, Fogo 18%, Buraco Negro 9%, **Ovo de Diamante 5%** (tipo `Diamond` do `RarityChance`, conta como Prismático pelo `KindRarity`); lugares comuns iguais.

#### Como refazer
As porcentagens dos ovos com lista de pesos (Cristal, Trovão, Buraco Negro) = soma dos pesos de cada raridade ÷ soma de todos. Com Sorte: chance × (1 + 5,1 × `LuckConfig.RarityWeights`) ^ (Sorte ÷ 5,1), depois dividir pela soma (pesos de 16/12/2026: 0 / 0,5 / 1 / 1,6 / 2,5 / 4 / 6). A média e a "metade" do ouro saem de sortear a curva muitas vezes (conta em Python: `r = 1 + (-ln u / 0,712)^(1/0,913)`, no máximo 10; m = 1 + (r − 1) × 3/9).

- 15/11/2026: Bobrito agora Lendário e Bombombini Mítico. Totais por raridade de cada ovo iguais; Cristal: Raro 800 cada (5), Épico Vaca/Glorbo/Trulimero, Lendário 3 de 333; Trovão: Raro 400 (3), Épico com a Vaca, Lendário 4 de ~550, Mítico 4 de ~245; Buraco Negro: Lendário 4 de ~706, Mítico 5 de 584. Listrado/Pintado: Épico só a Vaca.
- 15/11/2026 (pedido do usuário): Ovo de Fogo novo com as chances que eram do Buraco Negro; o Buraco Negro virou o ovo Prismático do campo: sem Épico, Lendário 25% (4 de 625), Mítico 35% (5 de 700), Prismático 40% (4 de 1000, sem o Patapim). Ovo Cósmico agora segue os pesos do Fogo (mesmos números). Coluna com Sorte do Buraco Negro novo: refazer.
- 17/11/2026: Glorbo virou Lendário e Giraffa Celeste Épica. Totais por raridade de cada ovo iguais; Pintado: Raro 4, Épico Vaca/Giraffa; Cristal: Raro 1000 cada (4), Épico Vaca/Giraffa/Trulimero, Lendário 4 de 250; Trovão: Raro 600 (2), Épico Vaca/Giraffa/Trulimero, Lendário 5 de 800; Fogo: Épico Giraffa/Trulimero, Lendário 5 de ~565; Buraco Negro: Lendário 5.

### Doação de ovo

Criado em 14/11/2026 (pedido do usuário). Ligado a Campo de ovos (ovo na mão) e Conceitos de Roblox (ProximityPrompt, DataStore).

#### Como funciona no jogo
- Com um ovo da mochila **na mão**, cada outro jogador a até `GiftConfig.Distance` (10 studs) mostra "Doar ovo": segurar **E por 0,5 s**.
- Quem recebe vê a janela **🎁 PRESENTE!** com o ovo (nome e tamanho), uma barra de 20 s e **Aceitar** / **Recusar**.
- Aceitou: "Recebendo..." até o servidor terminar; o ovo cai na aba Ovos com o MESMO tamanho.

#### Troca segura (não duplica)
Servidor `GiftService`; tela `Client/GiftController`; números em `Config/GiftConfig`.
1. Até aceitar, nada muda em quem doa.
2. Aceitou: confere os dois no servidor e que quem doa ainda tem aquele ovo (tipo + tamanho).
3. Cria a tarefa (GUID) em `data.GiftsOut` de quem doa e tira o ovo dele, na mesma hora.
4. `DataService:SaveConfirmed` salva e espera o `OnAfterSave` do ProfileStore mostrar a tarefa gravada (= o save sem o ovo).
5. Com os dois ainda aqui, marca a tarefa `Delivered` e confirma o save de novo.
6. Só então entrega ao outro e apaga a tarefa.
- Falhou antes do 6 com quem doa aqui (o outro saiu, o save não confirmou): o ovo volta para quem doa.
- Ao entrar com tarefa no save: sem `Delivered` = nunca foi entregue → volta; com `Delivered` = apagada sem devolver (servidor caiu no fim: no pior caso o ovo some, nunca duplica).
- Pode levar alguns segundos (o Roblox limita gravações seguidas da mesma chave).
- 20/11/2026 (pedido do usuário): só entre quem já completou o Difícil da Torre (`TradeUnlocked`); senão a doação falha com aviso. Ver [Depósito](terreno.md); o mesmo Difícil libera comprar no [Correio](lojas.md).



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



# Combate (lutas, habilidades, artefatos, status)

> Como a luta por turnos e a luta em tempo real funcionam, crítico, esquiva, escudo, status, cargas, artefatos e as habilidades especiais.

**Números atuais (JSON gerado do jogo):**
- [CombatConfig](data/CombatConfig.json) (2 KB)
- [StatusConfig](data/StatusConfig.json) (2 KB)
- [ArtifactConfig](data/ArtifactConfig.json) (39 KB)

## Resumo

Há dois motores de luta, os dois calculados inteiros no servidor (mesma semente = mesma luta):

- **Por turnos** (Torre, Super chefe, Abismo, Masmorra, Treino, PvP Solo, Duelo): fila de 3 contra 3; age quem tem mais Velocidade; o golpe vai no primeiro da fila inimiga (salvo habilidades).
- **Em tempo real** (Arena Ranqueada, evento Arena, Caos, briga do Coliseu, Piñata): os brainrots andam, miram e batem pelo tempo (ataques por segundo pela Velocidade).

Contas básicas:
- Dano = Ataque × sorteio entre 80% e 100%, antes de crítico, habilidades e redução.
- Crítico: 10% de chance base (+ habilidade, artefatos e skills), dano × 1,75; chance acima de 100% dá +0,5x por 100%.
- Redução de dano até 90%; escudo segura o golpe inteiro; espinhos devolvem dano; roubo de vida cura.
- Debuffs duram pelo menos 1 turno; atordoado/congelado/na bolha perde o turno (sem efeitos de começo de turno; queimadura e veneno continuam).
- "Turno global" = turno de qualquer brainrot (veneno, queimadura, Gravidade contam assim).
- Habilidades crescem +50% por estrela. Muitas carregam batendo ou apanhando (bolinhas embaixo da barra de vida).
- Luta acaba em 200 turnos no máximo.

**Status** (`StatusConfig`): ícones em cima dos brainrots (queimadura, veneno, atordoamento, lentidão, buffs de stat...), com descrição.
**Artefatos** (`ArtifactConfig`): 2 por brainrot, cada tipo em 7 raridades: Maçã Dourada (Vida), Peitoral, Carapaça (escudo), Flecha, Bambu (esquiva),
Tridente, Botas, Olho (Aura), Cacto (espinhos), Julgamento de Eyros (1º turno), Chamas de Goes (penetração), Fragrância de Luana (corta cura), Jakalopita... 3 iguais fundem na raridade seguinte.

Habilidades especiais com nota própria abaixo: Bolha (Prr Prr Aquapim), Pedrada (Indo Ali), Esmagão/Thump (Morangofanto).
A lista completa de habilidades com números está no `../data.json` do simulador; para testar lutas use a API do simulador (`../API.md`).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Buffs e debuffs

Faz parte de [Luta e Torre](pve.md).

#### Como funciona (05/11/2026)
- Status são efeitos com duração em cima de um brainrot na luta:
  - **debuffs** (ruins): Lento, Fraco, Queimando, Atordoado;
  - **buffs** (bons): Fúria.
- Cada status aparece como um **ícone em cima do brainrot**, logo acima da barra de Vida. Passando o mouse (ou tocando, no celular), surge um **balão flutuando** com a descrição, por exemplo "Lento: -30% de velocidade · 2 turnos".
- A cor do contorno do balão mostra o tipo: vermelho para debuff, verde para buff.

#### Onde está
- `Shared/Config/StatusConfig` lista os status. Cada um tem:
  - um ícone: imagem (`Image`) ou emoji (`Emoji`, quando ainda não tem imagem);
  - o tipo (Buff/Debuff), o nome e o texto do balão (`Describe(porcentagem, turnos)`).
- `Client/UI/StatusIcons` desenha a fileira de ícones e o balão.
  - A fileira é um BillboardGui no PlayerGui, apontando para o brainrot pelo `Adornee`, porque só assim ele recebe o mouse (ver Conceitos de Roblox).
  - O balão fica numa tela própria (`StatusTip`), por cima de tudo, perto do mouse.
- O `BattleController` controla os status pelos eventos do roteiro: `Status` (ganhou), `Expire` (acabou), `Burn`, `Skip`, `Buff`, `Debuff`. A cada `Turn`, ele desconta 1 turno de quem agiu antes.
- O motor (`Server/Combat/BattleEngine`) guarda os enfraquecimentos em `unit.Debuffs` e conta os turnos no fim do turno de quem sofre.
  - Desde 05/11/2026 o próximo turno é marcado **antes** de descontar, então "lento por 2 turnos" atrasa de verdade os 2 próximos turnos.

#### Ícones
- Os ícones são pixel art do usuário. O original fica em `assets/ui/status/original/` e a versão ampliada 16x em `assets/ui/status/` (pelo `tools/upscale_png.py`). A imagem sobe pro Roblox pelo `upload_image` do MCP (ver Assistente MCP do Studio).
- **Lento** (`SpdDown`): seta vermelha para baixo, `rbxassetid://79714595443344`.
- Os outros (Fraco, Queimando, Atordoado, Fúria) ainda usam emoji. Para trocar, basta mandar o desenho: ele é ampliado e o id entra em `Image`.

#### Status novo
1. Adicionar uma entrada em `StatusConfig.List` e a posição dela em `Order`.
2. Fazer o motor mandar `{ T = "Status", Target, Status = "<id>", Pct, Turns }`.
3. Uma passiva que enfraquece pode usar `Debuff = { Stat, Percent, Turns }` dentro de um passo do `AttackPattern` (como o pneu da Boneca, ver [Brainrots e ovos](ovos.md)).

#### Limite atual
- Na **briga do Octógono** os efeitos valem (o servidor aplica a lentidão), mas os ícones ainda não aparecem em cima dos brainrots. Para isso, os status teriam que ir junto no estado da briga.

#### Nada dura para sempre (12/11/2026, pedido do usuário)
Todo enfraquecimento dura pelo menos 1 turno (`CombatConfig.MinDebuffTurns`): o motor (`debuffTurns` no `BattleEngine`) e a briga (`BrawlSkills.addDebuff`) trocam `Turns` ausente ou 0 por esse mínimo. Os dois que eram "até o fim da luta" ganharam duração: Brr Es Teh Patipum (−20% de Velocidade, agora 2 turnos) e La Vaca Saturno Saturnita (inimigos começam 25% mais lentos, agora por 3 turnos; o evento `Debuff` do início manda `Turns` e o ícone mostra os turnos).
- **Remover um buff de tempo** (24/12/2026, pedido do usuário): clicar no quadrado abre a pergunta "Remover este buff?" (`ConfirmDialog`); confirmou = some na hora e o remote `RemoveBuff` tira no servidor (`LuckService:RemoveBoost`, sinal `Removed`, que desliga as Sandálias do Vento). No dedo, o 1º toque mostra o balão e o 2º pergunta. Os sem prazo (rebirth, iscas, itens do próximo ovo) não saem por aqui. Desde 25/12/2026 (pedido do usuário) o tempo da pergunta corre ao vivo e a janela fecha sozinha quando o buff acaba (`ConfirmDialog` opção `Live`: função do texto, nil = fecha).
- Os buffs do canto de baixo à esquerda (`LuckService`) pausam quando o jogador sai e voltam ao entrar (14/11/2026; ver [Máquina de Vendas](lojas.md)).

#### Chip de Sorte no HUD (15/11/2026, pedido do usuário)
- `Client/CurrencyHudController`: "🍀 +X%" (Sorte de ovo, atributo `Luck`) ao lado do multiplicador de moedas. Mouse/toque abre um balão igual ao do multiplicador: Sorte de ovo, de caixa e de talento (só as que têm valor, a de ovo sempre) e cada buff do atributo `Buffs` (nome, tipo, força e "⏱ m:ss" correndo a cada 0,25 s nos que têm prazo). Os quadrados do canto de baixo (`BuffHudController`) continuam.

### Artefatos

Criados em 08/11/2026, a pedido do usuário. Itens que o jogador coloca nos brainrots, um por brainrot.

#### Como funciona no jogo
- Botão **🍎 Artefatos** em cima do Inventário, na direita da tela: como a mochila, lista à esquerda e o artefato escolhido com a descrição à direita. Nesse modo não equipa.
- O quadrado no detalhe do brainrot, na mochila, abre o modo de equipar: o brainrot em 3D com o slot à esquerda, todos os stats do botão "i" à direita e os artefatos embaixo. Só a parte de baixo rola.
- Mouse num artefato: o ícone aparece transparente no slot e os stats mostram `100 >> 120`, em verde se sobe e em vermelho se desce. Mouse no slot cheio mostra como fica sem o artefato.
- Efeito não vira linha de stat (pedido do usuário): as descrições do equipado e do novo aparecem uma embaixo da outra e o jogador compara.
- Clique equipa e clique no slot tira. No celular o 1º toque mostra a prévia e o 2º confirma.
- Na grade, o artefato encolhe enquanto o clique está seguro (`Client/UI/PressShrink`, 09/11/2026, o mesmo dos cartões da mochila). O que aparece no quadrado fica no `Body` (`ArtifactSlot.body`).
- Trocar devolve o antigo para a mochila. Vender ou fundir o brainrot também devolve (`BrainrotService:Remove`).

#### Maçã Dourada (o único artefato por enquanto)
Cura uma parte da Vida máxima a cada 4 ataques causados ou recebidos (era 3 até 14/11/2026). A maçã é a mesma em todas as raridades; só o risco do fundo muda de cor.

| Raridade | Cura |
|---|---|
| Comum | 2% |
| Incomum | 3% |
| Raro | 4% |
| Épico | 5% |
| Lendário | 6,5% |
| Mítico | 8% (o valor do pedido) |
| Prismático | 10% |

- Só o Mítico foi definido pelo usuário. Os outros valores são uma escala minha, em `ArtifactConfig`.
- Conta golpe que acertou, dado ou levado. Esquiva não conta. Golpe em área conta uma vez para quem bateu e uma vez para cada alvo.
- Vale em todo lugar: Torre, Chefão, Arena (defesa salva também) e briga do [Coliseu](eventos.md).
- Na luta, a cura aparece na hora da pancada que completou a contagem, junto com os espinhos (`showReflectsNow` no `BattleController`), e não depois do golpe terminar.

#### Pixel art
- Visual da tela: Interface em pixel art. O slot só existe em 80 de lado (`ArtifactSlot.Size`); outro tamanho vira mixel.
- `python -I tools/paint_artifacts.py` monta as camadas numa grade de 20x20: `Slot.png` (moldura limpa, a versão sem risco que ele pediu), `Scribble.png` (3 riscos diagonais, brancos, tingidos pela raridade) e `Apple.png` (a maçã dele com a borda preta).
- Nada é repintado por raridade (pedido do usuário). No Prismático, o arco-íris do risco e da borda vem da engine (desde 13/11/2026 o ícone do objeto não é mais tingido, pedido do usuário): `RarityPaint` no `ImageColor3`, a mesma animação dos nomes dos brainrots.
- Imagens enviadas com o OK do usuário; os ids ficam em `ArtifactConfig.Images`.
- `ArtifactConfig.ShowEmptyScribble = false` tira o risco do slot vazio (ele ainda não decidiu).

#### Código
- `Config/ArtifactConfig`: lista, cores, ids das imagens. `Stats = { Spd = 0.2 }` soma +% no total; `Effects` é no formato das passivas.
- Efeito `HealEveryHits` em `BattleEngine` e `BrawlSkills`. `BattleService:SpecFromBrainrot` passa `ArtifactEffects`.
- Tela: `Client/ArtifactController`. Stats em `Client/UI/FullStats` e balão em `Client/UI/HoverTip` (saíram de dentro do `InventoryController`).
- Atalho de teste: `PlayerGui.Artifacts:SetAttribute("OpenFor", id)`.

#### Falta

#### Equipar pela tela de artefatos (09/11/2026, pedido do usuário)
- No lugar do aviso, botão **Equipar**: abre a mochila com "Selecione o brainrot para equipar", só com a lista (`ArtifactController:SetBrainrotPicker`, `setPickMode` no [InventoryController](fluxo.md)). Clicou, equipa e volta para a tela de artefatos. **Desde 27/11/2026** (pedido do usuário: com os dois lugares cheios ele tirava o do 1º sozinho): clicou, vai para a tela do brainrot (`ArtifactController:Open`, o modo do slot); com lugar vazio equipa nele antes, com os dois cheios não tira nada e avisa "Escolha qual trocar e clique no artefato". O botão some quando todas as cópias já estão em brainrots.
- A lista aberta pelo botão mostra também o que está equipado (equipar tira da pilha `data.Artifacts`), escrito "Equipado" dentro da célula; o `xN` conta as livres e as equipadas. A escolha pelo slot do brainrot continua só com as livres. **Mudou em 16/11/2026** (pedido do usuário: não dava para saber quantas estavam equipadas): na aba Artefatos as guardadas ficam numa pilha e cada brainrot que usa o artefato tem um cartão próprio "Equipado" (x2 só quando os dois lugares do MESMO brainrot têm o artefato; chave `id@brainrot` no `ArtifactController`). Escolher um equipado mostra embaixo do Equipar o brainrot em 3D, o tamanho, "Nv · nome · perfeição%" e "Desequipar 1x"/"Desequipar 2x" (tiram só desse brainrot). A escolha pelo slot do brainrot também separa assim (16/11/2026): clicar num cartão "Equipado" arranca daquele brainrot (`request(artefato, dono)`); clicar na pilha usa uma guardada.
- Mouse numa célula deixa a borda clara (`hoveredId`).
- 13/11/2026: artefatos agora saem das caixas da [Loja de Caixas](lojas.md) (roleta por raridade, depois um artefato sorteado dela).
- **Artefatos de stat** (13/11/2026, pedido do usuário; pixel arts 16x16 dele em `assets/ui/artifacts/original/`, pelo `tools/paint_artifacts.py` como a maçã): Carapaça de Dziga (Vida; era "Coração Vigoroso"), Flecha Certeira (crítico), Bambu (esquiva; era "Adaga Esquiva" até 13/11/2026), Tridente Feroz (Ataque), Sapatos do Fred (era Botas Ligeiras) (Velocidade), de Comum a Prismático. Vida/crítico/Ataque/Velocidade: 4, 7, 9, 12, 15, 17, 20%; esquiva: 3, 5, 7, 9, 11, 13, 15% (desde 13/11/2026, pedido do usuário; era 2 a 10%). Vida/Ataque/Velocidade em `Stats`; crítico e esquiva em efeito `Crit`/`Dodge` com `Silent`. Saem também das caixas da [Loja de Caixas](lojas.md) (sorteio entre todos os artefatos da raridade).
- 13/11/2026 (pedido do usuário): **Peitoral de Gripp** (`Chestplate`) ficou com a Vida (4–20%); a **Carapaça de Dziga** (id `Heart`) agora dá escudo no começo da luta (efeito `Shield`, % da Vida máxima: 2, 4, 5, 7, 8, 10% até o Mítico e 12% no Prismático). **Olho de Ha'gna** (`Eye`): +6, 10, 14, 18, 22, 26, 30% da Aura que o brainrot ganhou na luta, no fim dela (`XpBonus`, `ArtifactConfig.xpBonus`, aplicado no `TowerService` `grantKillAura`, Torre e Chefão). Sprites do usuário pelo `tools/paint_artifacts.py`.
- **Aba Artefatos** (13/11/2026, pedido do usuário): a máquina tem duas abas em cima (🧬 Brainrots, a fusão de estrelas, e 🔮 Artefatos). Em Artefatos: grade dos artefatos guardados com "xN" (verde = dá para fundir); escolher um mostra as 3 que somem (apagadas as que faltam), a seta e o resultado, nome, o que faz e "💎 N · FUNDIR". 3 iguais (`FusionConfig.ArtifactCopies`) → 1 do mesmo artefato na raridade seguinte (`FusionRules.artifactNext`; Prismático é o máximo). Preço pela raridade das que somem = 80% da 1ª estrela de brainrot dessa raridade: Comum 40, Incomum 80, Raro 200, Épico 320, Lendário 1.280, Mítico 3.200 💎 desde 30/11/2026 (eram 640 e 1.600; `FusionConfig.ArtifactPrice`). Remote `FuseArtifacts` no `FusionService` (perto da máquina). Artefato equipado num brainrot não está guardado, então não entra. Tudo da aba Brainrots fica no Frame `BrainrotView`.
- **Borda do ícone na cor da raridade** (13/11/2026, pedido do usuário; era preta): `tools/paint_artifacts.py` gera `<Nome>Border.png` (só a borda, branca, no lugar exato da borda preta) e o `ArtifactSlot` põe a camada `Border` por cima do ícone, tingida com a cor do risco (`ScribbleColors`); no Prismático, branca com o arco-íris. As 8 bordas ficam numa folha só, `BorderSheet.png` (4x2 células de 160; `ArtifactConfig.BorderSheet` + `BorderCell` de cada artefato; o slot usa `ImageRectOffset`): subidas separadas, 7 das 8 travaram na análise do Roblox e não carregavam.
- **Lâmina de Dante** (13/11/2026, pedido do usuário; foice 16x16 do usuário em `assets/ui/artifacts/original/Scythe.png`, id `Scythe`): roubo de vida (efeito `Lifesteal`, `Silent`) 2, 4, 5, 7, 8, 10% e 12% no Prismático (`LIFESTEAL_STEPS`). Borda na célula 8 da `BorderSheet` (agora 4x3). Enviadas em 13/11/2026: Scythe 85893180211905, BorderSheet nova 95553060656561 (a antiga era 134143138952419).

#### Organizar por (13/11/2026, pedido do usuário)
- Na aba Artefatos, na linha do título: "Organizar por:" + **Raridade** (grupos da mesma raridade, da maior para a menor, A-Z dentro de cada um; é o padrão) e **A-Z** (pelo nome: o mesmo artefato fica junto, com as raridades dele lado a lado, da maior para a menor). `ArtifactController` (`SORT_MODES`, `sortedIds`); vale também na escolha pelo slot do brainrot.

#### Jakalopita (13/11/2026, pedido do usuário)
- Cristal roxo (pixel art 16x16 do usuário em `assets/ui/artifacts/original/Crystal.png`, camadas pelo `tools/paint_artifacts.py`: `Crystal.png` e a célula 9 da `BorderSheet.png`). Subidas com o OK do usuário em 13/11/2026: ícone `rbxassetid://79282823538369`, folha de bordas `rbxassetid://126351895507810`.
- Efeito `MaxHpHit` (`Percent`): todo golpe que acerta tira mais essa % da Vida MÁXIMA do alvo, à parte. Comum 0,5%, Incomum 0,75%, Raro 1%, Épico 1,25%, Lendário 1,75%, Mítico 2,25%, Prismático 3% (15/11/2026, pedido do usuário: Prismático 4% → 3% e o meio refeito; era 1,5/2/3/4).
- Vale em todo golpe (o Tung de 3 pancadas faz 3 números roxos), não conta para roubo de vida nem espinhos. Motor da luta (`BattleEngine` `strike`, campo `MaxHpHit` no evento; Torre, Chefão, PvP e evento Arena) e briga do Coliseu (`BrawlSkills` `strike`, aviso `BrawlSkill` "MaxHpHit" no alvo; o número branco desconta o que já saiu em roxo).
- Ignora redução de dano (DamageReduction, Guarda), mas não escudo (Chamas de Goes ainda furam): o extra vai pelo `hurt`/`damage`, fora do cálculo do golpe. Escrito na nota do artefato desde 08/12/2026 (pedido do usuário).
- Número roxo `ArtifactConfig.MaxHpHitColor` (196, 96, 255) em todas as telas (`BattleController`, `ArenaBattleController`, `BrawlController`).
- Na briga do Coliseu os brainrots só batem na Piñata e no Chefão Patapim (o PvP lá está desligado): nesses dois a Jakalopita NÃO vale (decisão do usuário, 13/11/2026; os dois usam o `bagAttack`/`hitBag`, que não passa pelo `strike`).
- Texto com vírgula e até 2 casas (`percentText`: "0,5%", "0,75%").
- 14/11/2026 (pedido do usuário): **Julgamento de Eyros** (id `Judgment`, só Épico 100% / Lendário 150% / Mítico 200% / Prismático 300%): o PRIMEIRO golpe que o brainrot acerta na luta dá um dano extra à parte = % × o Ataque dele (efeito `FirstStrike`; não mexe no golpe). Motor da luta (Torre, Chefão, Arena: campo `FirstStrike` no evento) e briga (`BrawlSkills`, aviso "FirstStrike"); número amarelo `ArtifactConfig.FirstStrikeColor`. Ícone: pixel art do usuário em `assets/ui/artifacts/original/Judgment.png` → `paint_artifacts.py` (célula 10 da `BorderSheet`). Ícone `rbxassetid://106642617706351`, `BorderSheet` nova `rbxassetid://104589689347536`.
- **Vinho de Pedro** (14/11/2026, pedido do usuário; id `Wine`): redução de dano 3% (Comum), 4,5%, 6%, 7,5%, 9%, 10,5% e 12% (Prismático) (`REDUCTION_STEPS`; efeito `DamageReduction` Silent, entra no "i" e nas caixas sozinho). Ícone = pixel art 16x16 do usuário (`assets/ui/artifacts/original/Wine.png` → `Wine.png`/`WineBorder.png` e a célula 11 da `BorderSheet.png` pelo `tools/paint_artifacts.py`). Subidos com OK do usuário: `Wine` = rbxassetid://136574126135459, `BorderSheet` = rbxassetid://132770647789649.

#### Dois artefatos e Cacto (14/11/2026, pedido do usuário)
- Cada brainrot usa **dois** artefatos: campos `Artifact` (1º lugar, o de sempre: saves antigos valem) e `Artifact2` (`ArtifactConfig.SlotFields`). Somar sempre por `ArtifactConfig.effectsOf/statBonusOf/xpBonusOf/equipped(brainrot)`. Remote `EquipArtifact(brainrot, artefato, lugar)`. O mesmo artefato pode ir nos dois lugares (com 2 cópias). Vender/fundir devolve os dois.
- Mochila: os dois lugares na direita do 3D, um embaixo do outro; o "i" fica embaixo, à esquerda do 2º. Janela de artefatos: dois lugares; clicar num escolhe (contorno), clicar no escolhido tira. Pela aba Artefatos, "Equipar" vai no 1º lugar vazio.
- **Cacto** (`Cactus`): espinhos (`Reflect`) 6/10/14/18/22/26/30%. **Pré-mitigação** (18/11/2026, pedido do usuário): todo espinho conta sobre o golpe SEM a redução de dano de quem tem os espinhos (`BattleEngine` `rollDamage` devolve `unreduced`; briga: `BrawlSkills` `strike`), ainda no máximo a Vida de antes do golpe. Ícone `assets/ui/artifacts/Cactus.png` (pixel art do usuário, 100732426473437) e folha de bordas 4x4 nova (81886088491597), subidos com o OK do usuário.
- Torre: da dificuldade Fácil em diante, inimigos com +25% de Poder (`TowerConfig.PowerBonusFrom`/`PowerBonus`).
- Aba Artefatos: artefato que está em algum brainrot ganha o botão vermelho **Desequipar** (tira de um brainrot que usa; 14/11/2026). Janela pelo slot: equipou num lugar, o outro já fica escolhido (vazio ou não, desde 14/11/2026).
- **Roubo de vida em todo dano** (14/11/2026, pedido do usuário): golpe, Jakalopita, Julgamento, espinhos, escudo que explode e queimadura curam quem tem roubo de vida (`BattleEngine` `stealLife`; briga: dentro do `damage` do `BrawlSkills`).
- **Julgamento em área** (14/11/2026): no 1º golpe em área sai em TODOS os alvos, com 33% da força (`ArtifactConfig.FirstStrikeAreaShare`, `options.Wave` no strike; luta e briga). Texto da Jakalopita diz "em ataques e habilidades".
- Balanço (14/11/2026, pedido do usuário): Maçã Dourada 1,5/2/3/3,5/4,5/5,5/7% (Prismático 7%, era 10%); Tridente 3/5/7/9/12/14/16% de Ataque (era 4–20%).
- Janela pelo slot: botão vermelho **Desequipar tudo** no canto de cima à direita do 3D (só com algum artefato equipado; tira os dois e volta ao 1º lugar; 14/11/2026).
- **Julgamento no 1º turno inteiro** (14/11/2026, pedido do usuário; vale por cima do "1º golpe"): todo dano que o brainrot causa no 1º turno dele ganha o extra (`FirstTurnActive`, marcado no `takeTurn` do `BattleEngine`); ataque básico num alvo = inteiro, habilidade ou área = 33% (`FirstStrikeAreaShare`). Briga: janela de um `TurnSeconds` a partir do 1º golpe (`FirstStrikeAt`).

- 15/11/2026 (pedido do usuário): Cacto Prismático foi a **50%** e voltou a **30%** no mesmo dia (`THORNS_STEPS`).

- 15/11/2026 (pedido do usuário): cartão da aba Artefatos mostra a tabela do mesmo artefato em todas as raridades (`renderTiers`, `ArtifactConfig` campo `ValueText`), a escolhida em destaque. Ex.: Cacto Comum 6% … Prismático 30%. **Tirada em 16/11/2026** (pedido do usuário: irrelevante); o `ValueText` ficou sem uso na tela.

#### Chamas de Goes (15/11/2026, pedido do usuário)
- Id `Torch`, efeito `Pierce` com `ShieldPierce` e `ReductionPierce` (o mesmo número): 10/18/27/36/45/55/65% (`PIERCE_STEPS`; Comum e Prismático do usuário, o meio é meu).
- **18/11/2026 (nerf, pedido do usuário)**: redução 15/19/23/27/31/35/40% (`PIERCE_STEPS`) e escudo só 2/3 disso, arredondado para o % inteiro: 10/13/15/18/21/23/27% (`PIERCE_SHIELD_SCALE`, campo `FieldScale` do artefato; a descrição mostra os dois números).
- **Penetração de escudo**: escudo segura o golpe inteiro; do que passa do escudo (antes se perdia), essa % chega na Vida. Ex.: 1001 de dano em 1 de escudo com 50% = 500 na Vida. Vale no golpe, Jakalopita e Julgamento (`hurt(..., pierce)` no `BattleEngine`; briga: `damage` do `BrawlSkills`, todo dano de quem tem).
- **Penetração de redução**: tira essa % da redução do alvo depois do teto de 90% (50% de redução com 10% = 45%). `pierceOf` no motor e na briga.
- Teto de 100% (pedido do usuário): duas Prismáticas (130%) = 100%, o excesso não faz nada; com 100% o dano passa inteiro por qualquer redução e escudo (`pierceOf` com `math.min(1, ...)`).
- Janela do "i": linhas "Penetração de escudo/redução" só quando tem (`FullStats.rows(brainrot, true)`); a janela de artefatos não mostra (lugar fixo de 8 linhas).
- Ícone: pixel art do usuário `assets/ui/artifacts/original/Torch.png` → `Torch.png`/`TorchBorder.png` + `BorderSheet.png` (célula 13), subidos com o OK do usuário: ícone 119822677756433, folha de bordas 101563479881128.

- 15/11/2026 (pedido do usuário): Jakalopita com **50% de eficácia contra o Chefão do rodízio** (não os da Torre). Adendo em itálico numa linha à parte na descrição: campo `Note` do artefato + `ArtifactConfig.fullDescription` (RichText), na aba Artefatos e na Fusão; nos textos curtos (linha da janela pelo slot, roleta da caixa, balão da mochila) fica só a descrição.

- **Arrancar de outro brainrot** (15/11/2026, pedido do usuário): na escolha pelo slot do brainrot, a grade mostra também os artefatos equipados ("Equipado" em cima). Sem cópia guardada, clicar arranca de quem está usando (outro brainrot primeiro, senão o outro lugar deste) e põe aqui; quem perdeu fica vazio. Remote `EquipArtifact(brainrot, artefato, lugar, deQuem?, deQualLugar?)`.

#### Balanço por raridade (15/11/2026, pedido do usuário)
Regra: o mesmo ganho por raridade de Comum até Mítico, e do Mítico para o Prismático o dobro. Números de meio em meio (Jakalopita e Maçã de 0,25 em 0,25, liberado pelo usuário). Vale por cima dos números antigos desta nota.

| Artefato | Comum | Incomum | Raro | Épico | Lendário | Mítico | Prismático |
|---|---|---|---|---|---|---|---|
| Lâmina de Dante (roubo de vida; 25/11/2026, era 2/4/6/8/10/12/16) | 2 | 4,5 | 7 | 9,5 | 12 | 14,5 | **19** |
| Peitoral (Vida) | 6 | 8 | 10 | 12 | 14 | 16 | 20 |
| Flecha (crítico; 20/11/2026) | 10 | 12,5 | 15 | 17,5 | 20 | 22,5 | 28 |
| Sapatos (Velocidade; 20/11/2026) | 9 | 11 | 13 | 15 | 17 | 19 | 24 |
| Tridente (Ataque; 20/11/2026) | 8 | 10 | 12 | 14 | 16 | 18 | 22 |
| Bambu (esquiva; 20/11/2026) | 4 | 6 | 8 | 10 | 12 | 14 | 18 |
| Carapaça (escudo) | 1,5 | 3 | 4,5 | 6 | 7,5 | 9 | 12 |
| Vinho de Pedro (redução; 20/11/2026) | 8 | 9,5 | 11 | 12,5 | 14 | 15,5 | 18 |
| Cacto (espinhos; 20/11/2026) | 8 | 10,25 | 12,5 | 14,75 | 17 | 19,25 | 24 |
| Olho de Ha'gna (Aura) | 20 | 26 | 32 | 38 | 44 | 50 | 60 |
| Chamas de Goes (redução) | 15 | 19 | 23 | 27 | 31 | 35 | 40 |
| Chamas de Goes (escudo, 2/3) | 10 | 13 | 15 | 18 | 21 | 23 | 27 |
| Maçã Dourada (cura a cada 4) | 1,75 | 2,5 | 3,25 | 4 | 4,75 | 5,5 | 7 |
| Jakalopita (% Vida máx.) | 1,25 | 1,5 | 1,75 | 2 | 2,25 | 2,5 | 3 |
| Julgamento de Eyros (Épico+ desde 20/11/2026) | — | — | — | 80 | 120 | 160 | 225 |

- 16/11/2026: mouse num brainrot na luta 1x1 (e na preparação) mostra os artefatos no balão de stats (UnitSpec.Artifacts → unit.Artifacts, ArtifactConfig.richList). Na tela da Torre, mouse no nome de um mini chefe/chefe mostra os artefatos dele (TowerRules.enemies(andar)[1]; HoverTip com Rich).

- 16/11/2026: na tela pelo brainrot, stats em lista que rola (do topo, ao lado do título) com a linha "Aumento de Aura" (Olho + skill `BrainrotXp`); descrição do equipado em caixa que rola.

- 16/11/2026 (pedido do usuário): quando a Maçã Dourada cura, o ícone dela salta no peito do brainrot e some em 0,5 s (`Client/UI/ArtifactPop`, contorno escuro; Torre/PvP, Arena e briga), no lugar do texto "Maçã Dourada". Outro artefato com popup = pôr a Base em `BASES`.

- 16/11/2026: Chamas de Goes 15% (Comum) a 40% (Prismático), de 4 em 4. Penetração de escudo nova: a fração do golpe vai direto na Vida e o resto no escudo (40% = 40% Vida, 60% escudo; vale para Jakalopita e Julgamento). Redução: 10% com 40% de penetração = 6%.

- 16/11/2026: pelo slot do brainrot, os artefatos dele mesmo não aparecem na grade; mouse num "Equipado" mostra em quem está (`Client/UI/OwnerPreview`).

- 16/11/2026: Jakalopita na Piñata = Percent × `ArtifactConfig.MaxHpHitPinataMultiplier` (5) do dano de cada golpe, à parte (2% → +10%), número roxo e pedaço no gráfico (`Pinata` `onHit`; barra com Ataque básico/Habilidade/Jakalopita). Chamas de Goes no gráfico: conta no máximo o escudo que sobrava (1 de escudo = 1 de dano das Chamas), `BattleEngine` `pierceHurt`.

- **Artefato em cima de tudo** (17/11/2026, pedido do usuário): o +% de stat do artefato vale sobre base + nível + talento + tamanho (`BrainrotStats.breakdown`), e como as skills da árvore multiplicam o total depois, sobre elas também. Antes: só base + nível + talento.

- Espinhos x redução (19/11/2026, pedido do usuário): o dano dos espinhos (Cacto, passivas, árvore) passa pela redução de dano de QUEM BATEU (só a de chance 100%, com o teto de 90%), no `BattleEngine` e no `BrawlSkills`.

- 20/11/2026 (pedido do usuário): **Julgamento de Eyros** em todas as raridades, 50% (Comum) a 200% (Prismático), e **Cacto** 8% a 24%, pela regra da tabela. A conta exata não fecha de meio em meio: Julgamento com passo 21,5 e salto 42,5; Cacto de 0,25 em 0,25, passo 2,25 e salto 4,75. Julgamento Comum/Incomum/Raro são artefatos novos: entram nas caixas dessas raridades (dividem a chance com os outros da mesma raridade). Motivo: simulação do PvP com builds perfeitas (Cacto duplo no Patapim e Julgamento duplo no Tralalero decidiam as lutas).

- 20/11/2026 (pedido do usuário): Bambu Prismático 18%, Tridente 24%, Sapatos 24% e Flecha 28%, pela regra da tabela. Passo escolhido para o Comum ficar perto do antigo: Bambu 2, Tridente 3, Sapatos 2,5, Flecha 3. Flecha e Sapatos saíram do `STAT_STEPS` (agora só o Peitoral usa), com `CRIT_STEPS` e `SPEED_STEPS`.
- 20/11/2026 (pedido do usuário, o Comum tinha ficado baixo demais): Tridente Comum 8% e Prismático 22%, passo 2 (8/10/12/14/16/18/22).
- 20/11/2026 (pedido do usuário): Julgamento de Eyros sem Comum (o de 50% saiu); de Incomum para cima igual.
- 20/11/2026 (pedido do usuário): Comum mais alto com o Prismático igual: Vinho 8% (passo 1,5), Sapatos 9% (passo 2, salto 5), Flecha 10% (passo 2,5, salto 5,5).
- 20/11/2026 (pedido do usuário): Julgamento de Eyros de novo só de Épico para cima: 80/120/160/225%. Incomum e Raro saíram das caixas.

- 20/11/2026 (pedido do usuário): Vinho de Pedro Prismático 18%, pela regra da tabela, passo 2 (Comum 4%; com passo 2,5 o Comum ficava em 0,5%, fraco demais).
- 20/11/2026 (pedido do usuário): Jakalopita faz **60% menos dano em Super chefes** (`ArtifactConfig.MaxHpHitBossShare` 0,4; era 0,5). Nota da descrição: "Tem 40% de eficácia contra super chefões."
- 08/12/2026: Jakalopita na Piñata: multiplicador 5 >> 10 >> **7** (cada 1% da Jakalopita = +7% do dano do golpe; Prismático 3% = +21%).
- Balanço (11/12/2026, pedido do usuário): Maçã Dourada a cada 5 golpes, cura 2,75/4/5,25/6,5/7,75/9/11% (Prismático 11%). Golpe em área que passa um por um (onda do Tralalero, pneu da Boneca, `CombatConfig.SequentialAreaFx`) conta um golpe por alvo para quem bate.

- 12/12/2026: Jakalopita Prismática 3% → 4%, outras × 4/3 (1,65/2/2,35/2,65/3/3,35%).

#### Fragrância de Luana (14/12/2026, pedido do usuário)
- Efeito `HealCut`: todo golpe (ataque ou habilidade, e o raio dos estilhaços) corta as curas que o alvo recebe por 2 turnos DELE (Arena: 2 × tempo do turno; briga: 2 × `TurnSeconds`). Do MESMO brainrot somam (duas Prismáticas = 100%); de brainrots diferentes não: fica a maior já posta e todo golpe renova os 2 turnos.
- 22/26/30/34/38/42% → 50% no Prismático (passo 4, o dobro no salto). Ícone de status "Cura reduzida" com a % escrita em cima (`StatusConfig` `ShowPercent`); desenho do usuário `assets/ui/status/HealCut.png` subido (120489144402842); degradê roxo `Client/UI/HealCutFx` (`BattleFxConfig.HealCut`, `tools/paint_healcut_stripes.py`).
- Robôs do PvP e inimigos da Torre/Abismo: fora dos pesos; chance própria `BattleTagConfig.perfumeChance` = AoE 12% (o teto), outros 6%, Tank nunca (menos a Boneca Ambalabu, 12%, `PerfumeSpecies`, 15/12/2026); no máximo uma, no último lugar.
- Ícone: `assets/ui/artifacts/Perfume.png` (pixel art do usuário), subido (108200365422906).
- Conferir: `lune run tools/battlesim/healcut_check`.
- 16/12/2026 (pedido do usuário): **espinhos em área**: quem bate com habilidade em área (Tralalero, Orcalero, Lirilì, NUKE, pneu da Boneca...) leva só 33% dos espinhos 🌵 de cada alvo (`CombatConfig.ThornsAreaShare`, golpe com `options.Wave`), de qualquer fonte (Cacto, cartas, passiva). Golpe num alvo só: igual.

### Habilidade Bolha

· Brainrot Fighter. Dono: **Prr Prr Aquapim** (Prismático, modelo do usuário, 26/11/2026; só sai pescando, ver [Peixaria](pesca.md)).

#### Cargas (3ª versão, 29/11/2026, pedido do usuário: igual à [Mordida Suculenta](pve.md) do Glorbo)
- **Começa o combate com 4 cargas** (`StartCharges` 4). Cada golpe que ele leva e acerta dá **uma carga**, até 4 (`Need`).
- Com 4 cargas, **o próximo ataque dele é a bolha** (no lugar do golpe) e gasta todas. Sem inimigo para prender, ataca
  normal e as cargas ficam. Como começa cheia, o 1º ataque continua sendo a bolha.
- Tela: 4 bolinhas embaixo da barra de vida (`Client/UI/ChargePips`, as mesmas do Glorbo): acendem na pancada (`Charge`
  no golpe) e apagam quando a bolha sai (`ChargeSpent` no evento `Bubble`). Turnos e Arena.
- Motor: `chargeEffect` (HitCharge ou Bubble com `Need`) + `chargeHit` (mesmo contador `HitCharges`), `chargedBubble` no
  `playTurn`; `startBattle` acende as `StartCharges`. Saíram `FirstAttack`, `EveryHitsTaken`, `queueBubbles` e
  `flushBubbles` (antes a bolha saía no fim do turno em que levou o 4º golpe; agora espera o ataque dele).
- O resto abaixo (dano de criar, bolha em bolha, estouro, Arena) continua igual. Conferir: `lune run tools/battlesim/bubble_check`.

#### Regra (2ª versão, 26/11/2026, texto do usuário; o "quando" foi trocado pelas cargas em 29/11/2026)
- No **1º ataque** dele e **a cada 4 golpes que ele levar**, prende o **primeiro brainrot inimigo** numa bolha de sabão.
  Na Arena: o alvo dele, depois os de perto.
- **Bolha em quem já está numa bolha** (26/11/2026, pedido do usuário; antes ia no próximo sem bolha): o dano da bolha
  nova estoura a antiga, que tira mais o `PopBonus` DELA × o dano da bolha nova em dano verdadeiro (`Pop`/`PopTrue` no
  evento `Bubble`), e ele fica preso na nova. Na Arena a antiga estoura na hora com o `PopBonus` × todo o dano levado
  nela (o da bolha nova conta), e a nova dura 5 s a partir dali.
- **Criar a bolha causa dano** (26/11/2026, pedido do usuário): `Multiplier` 1 = 100% do Ataque dele (cresce +50% por
  estrela pelo `PassivePower`), pela conta normal (crítico e redução valem, não esquiva). Morreu desse dano = sem bolha
  (`Trapped = false` no evento `Bubble`, que leva `Dmg`/`Crit`/`Hp`). Na Arena esse dano não entra no que a bolha soma.
- **No 1º ataque ele só lança a bolha, sem bater** (26/11/2026, pedido do usuário; antes batia e depois prendia):
  `playTurn` chama `castBubble` no lugar do `act`; sem inimigo livre para prender, ataca normal.
- A bolha fecha no **fim do turno** (golpes múltiplos do mesmo ataque, como o Tung, não estouram ela na hora).
- Preso fica **atordoado**: quando chega a vez dele, perde a vez ("💧 Na bolha") até alguém acertar um golpe nele. Também
  não esquiva (o golpe sempre acerta a bolha). Na Arena ele também não anda.
- O **primeiro golpe** que acertar estoura a bolha; quem levou toma mais **40% do dano desse golpe em dano verdadeiro** (era 20% até 26/11/2026; subiu junto com a bolha em bolha, que é nerf)
  (sem redução nem escudo; número rosa à parte; conta como "Dano verdadeiro" na tabela de dano). O golpe em si é normal.
  Cresce +50% por estrela como as outras habilidades (`PopBonus`); a contagem de 4 não cresce.
- Queimadura, espinhos e explosões não estouram (não são golpe). Morreu na bolha = estoura junto da queda.
- 1ª versão (mesmo dia, trocada): chance por golpe de prender quem levou o golpe, +20% no próprio golpe.

#### Na Arena (evento e Arena Ranqueada; 26/11/2026, pedido do usuário)
- A bolha **atordoa por 5 s** (`ArenaSeconds`) e **nenhum golpe estoura**: ela só estoura no fim do tempo.
- No estouro, quem estava nela leva mais **40% de TODO o dano que levou dentro da bolha** (golpes, Jakalopita,
  Julgamento, espinhos, queimadura, explosões; o que bateu no escudo também conta), em dano verdadeiro. 0 de dano = só o "POP!".
- Continua sem esquivar e sem andar. O turno dele vai para a hora do estouro e ele age logo depois.
- Cuidado (teste do simulador 1 contra 2): com 2 inimigos batendo, os 4 golpes chegam rápido e a bolha nova cai no mesmo
  inimigo logo que a outra estoura; ele quase não sai da bolha.
- Código: `flushBubbles` põe `Until`/`Taken`/`ResumeAt` na bolha e `Next` = `Until`; `hurt` soma o `Taken`; `strike` não
  estoura bolha com `Until`; `playTurn` estoura na hora (evento `BubblePop`: `Dmg` + `True`, `Total` = dano levado), que o
  `BattleDamage` conta como "Dano verdadeiro" de quem fez a bolha. Tela: `ArenaBattleController` `BubblePop`.
  Texto da Arena no `ArenaDescription` (`{1.ArenaSeconds}`, contagem no `PassiveText`).

#### Código
- Efeito: `{ Type = "Bubble", FirstAttack = true, EveryHitsTaken = 4, PopBonus = 0.4, Fx = ? }` em `Passive.Effects`
  (tipo em `SpeciesConfig.Effect`). `PopBonus` cresce com as estrelas (`PassivePower` ALWAYS). Texto da habilidade:
  `{1.EveryHitsTaken}` e `{1.PopBonus}` no `Description`.
- Motor `Server/Combat/BattleEngine`: `queueBubbles` (no `playTurn` depois do 1º `act` e no `strike` a cada golpe levado)
  guarda o pedido (`state.bubblePending`), `flushBubbles` fecha no `takeTurn` no inimigo do `bubbleFoe` (eventos `Bubble` +
  `Status` "Bubble"), `playTurn` manda `BubbleHold`, o `strike` estoura (`Pop` no evento) e tira o extra (`PopTrue`,
  `hurt` com penetração total). `ArenaEngine`: preso não anda (`think`/`turn`). Tempos em `CombatConfig.EventTime`.
- Tela: `Client/UI/BubbleTrap` (bolha com película `ForceField` colorida, reflexo branco virado para a câmera, balanço;
  estouro com gotinhas). Números em `BattleFxConfig.Bubble`. `BattleController`: sobe o `home`; o estouro sai no `setBars`
  do alvo (marca `popPending` no `strikeEvent`), com "POP!" e o quique de volta (`Ui.popBubble`). `ArenaBattleController`:
  `BubbleTrap.lift` no pivô de cada quadro, estouro no `strikeHit`. Ícone de status `StatusConfig.Bubble` (💧).
- Teste sem o Studio: `lune run tools/battlesim/bubble_check` (imprime os eventos e confere o extra de 40% e a bolha em bolha nas duas lutas).
- Prr Prr Aquapim: `Cast` no `BlockAnimConfig` = "ability" ao lançar, a bolha sai em 0,5 s (luta por turnos com pausa, Arena com `task.delay`). Nado = walk/run (cópias do "swim" em `assets/models/PrrPrrAquapim`), `HorizontalSpeed`; golpe "attack" em 0,3 s.
- Som de lançar (27/11/2026, pedido do usuário): `BattleFxConfig.Bubble.CastSound` (som 87546087923285, `Pitch` 0,6 = 40% mais grave, volume 0,36), tocado junto da animação "ability" no `BattleController` e no `ArenaBattleController`; aquecido no `SoundPreloadController`.
- Som do estouro (27/11/2026, pedido do usuário): `BattleFxConfig.Bubble.PopSound` (som 97444321740640, volume 0,56), tocado no `BubbleTrap.pop` (todo estouro com animação, nas duas lutas); aquecido junto.

#### Falta
- Briga do Coliseu (`BrawlSkills`/`BrawlController`): a Bolha ainda não existe lá.
- Teste do usuário na Torre e no PvP.
- 11/12/2026: peças da bolha levam o atributo `NoMutationFx` (o brilho da mutação Dourada pintava a bolha); quem bate no preso anda até um lugar no chão, na altura do próprio lugar (`BattleController`, antes subia junto com a bolha).

#### Estouro sem a redução do alvo (11/12/2026)
Pedido do usuário: o extra do estouro (por turnos) é PopBonus × o dano que o golpe daria se o alvo NÃO tivesse redução de dano (`unreduced`, o mesmo número dos espinhos), em dano verdadeiro. Com a bolha a 100% contra quem tem redução, o estouro tira mais que o golpe que estourou (50% de redução = 2x). Vale também para bolha em bolha (o dano da bolha nova sem a redução). Na Arena (mesmo dia, pedido do usuário) cada golpe que entra na bolha soma o dano dele SEM a redução de quem está preso (`hurt(unidade, dano, penetração, pure)`); no fim estoura com PopBonus × essa soma, como por turnos. Conferido no `bubble_check` (caso "estouro com redução").

### Habilidade Garras de Rainha

· Brainrot Fighter. Dona: **Morbura** (Prismático, personagem do usuário). Modelo, rostos e animações em Modelos do Blockbench.

#### Stats
- **Nerf de 24/12/2026 (pedido do usuário):** Vida 2.200 >> 2.000, Ataque 224 >> 200, Velocidade 188 >> 190 (200 por pouco tempo no mesmo dia: ganhava 62% do Tung com 3★) e cada golpe 50% >> 40% do Ataque.
- Poder 9.625 >> 8.718 (Tung 9.612). Na Arena 14.421 >> 13.000 (Tung 15.941).
- **Nerf de 25/12/2026 (pedido do usuário):** Vida base 2.000 >> 1.800.
- Antes os stats saíam do Tung com o mesmo Poder; agora são do usuário, não refazer pelo Tung.

#### Regra
- **Todo ataque dela são 2 golpes** no mesmo alvo, cada um com 40% do Ataque (60/80/100% com 1/2/3 estrelas).
- O 2º sai **0,12 s** depois do 1º em toda luta (`CombatConfig.TwinStrike.Gap`).
- Os dois contam como ataque básico inteiro: crítico e esquiva próprios, veneno, Jakalopita e o Julgamento de Eyros CHEIO em cada um (não é dano em área nem habilidade).
- O alvo caiu no 1º golpe: o 2º se perde. Quem revida ataque básico (Patapim, veneno do Pa Pa Pim) responde uma vez por ataque, não duas (escolha minha).
- Veneno com os números do Pa Pa Pim Pa Pa Pum: 1,5% da Vida máxima por turno, até 5 acúmulos; não cresce com estrelas; metade no Super chefe.
- Vale nos turnos, na Arena, na Piñata e no treino ("Atacar" também dá os dois).

#### Código
- Efeito `TwinStrike` (`HitShare`) no `SpeciesConfig`; `BattleEngine` (`actInner` e `basicAttack`), `ArenaEngine` `stamp`, `BrawlSkills` (`attackTurn`, `bagAttack`). Eventos `Attack` + `Blow` com `Twin = true`.
- Tela: `BattleController` (`Ui.twinNext`, `Ui.twinAt`: nada espera entre os dois) e `ArenaBattleController` (o 2º não começa outra animação).
- Conferir: `lune run tools/battlesim/morbura_check`.

#### Garrada em pixel art
- Desenho nosso (o usuário mandou duas imagens só para explicar a ideia): `python -I tools/paint_morbura_claws.py` → `assets/fx/MorburaClaws.png` (9 quadros). Três cortes de cada mão nascem pequenos, se cruzam no 1º dano e somem para baixo.
- **Ritmo** (23/12/2026, pedido do usuário): entra devagar (3 quadros quase parados), estoura inteira de um quadro para o outro no 1º dano, fica grande **um quadro só**, já afina no seguinte e o rastro fino some freando. A 1ª versão crescia por igual; a 2ª ficava grossa tempo demais.
- **Saída** (23/12/2026, pedido do usuário: os quadros finais duravam muito e pareciam parados): 5 quadros, o último só risquinhos, com as duas pontas de cada corte andando e a curva girando para dentro, como no corte da Execução. Folha em duas fileiras (`Columns` 5, `SpriteBurst`). A versão de antes está em `assets/models/Morbura/guardadas/garrada_1` (rbxassetid://86737002874573).
- `BattleFxConfig.Claws`: começa 0,1 s antes do 1º dano, no centro do alvo, uma por ataque. Se o 1º golpe for esquivado e o 2º acertar, aparece no 2º.
- Subida em 23/12/2026 com o OK dele: rbxassetid://95572932176042. Textura do modelo (`atlas.png`): rbxassetid://134922241494789.

#### Golpe com o antebraço que entorta (26/12/2026, pedido do usuário; aprovado por ele no vídeo, falta ver no jogo)
- Antes a cabeça ia tão para a frente quanto as mãos (2,8 a 3,1 studs contra 2,6 a 3,2). Agora, no dano, as garras chegam a 5 (3,7 na 1ª versão: o usuário pediu mais exagero, a mão mais para a frente) e a cabeça fica em 1,8 (2,4 no máximo, depois).
- Ela para mais longe do alvo: `Reach` 3,8 >> 5,6 no `BlockAnimConfig`.
- Descida: por uns 3 quadros o antebraço fica para trás, entortado como uma vara rápida demais; no dano endireita de uma vez e a mão estica para a frente, e volta ao tamanho em 0,1 s.
- O antebraço são 3 gomos (`Fore`, `Middle`, `Hand`, soltos embaixo do cotovelo). Só o golpe mexe neles. Números em `GOMOS` e conta em `whip` (`tools/modelgen/morbura_anims.py`).
- Cortados pelo `Model.slice_y` do `core.py`: cada gomo mostra um pedaço da mesma área do atlas, então não precisa subir textura nova. O `cube_insets.py` não afina gomos do mesmo antebraço (daria degraus no Dourado e no Arco-íris).
- **Uma garra de cada vez** (26/12/2026, pedido do usuário): a azul bate no 1º dano (0,32 s) e a vermelha no 2º, 0,12 s depois (`GAP` do gerador = `CombatConfig.TwinStrike.Gap`: mudou um, mudar o outro). O tronco gira de um lado para o outro; a achatada grande é só na 2ª. O golpe ficou 0,08 s mais comprido (1,04 s).
- **O corpo inteiro acompanha** (26/12/2026, pedido do usuário: estava "duro, meio morta"): o quadril puxa, o tronco gira e tomba para o lado da garra, a cabeça chega um instante depois, o peso troca de perna, o pé da frente pisa na 2ª, e cabelo, saia e orelhas chicoteiam atrasados.
- A garrada em pixel art ainda mostra os cortes das duas mãos juntos, no 1º dano.

#### Pose depois do golpe (25/12/2026, pedido do usuário)
- Animação `ready`: curvada, pernas abertas, uma garra de cada lado do corpo, brava e ofegante, no jeito do Drifter do Deadlock. O `attack` agora termina nela, sem passar pelo parado.
- Segura 1,5 s e volta para o `idle` em 0,45 s, com um passinho. Dura o mesmo em 2x.
- Voltar de costas para o lugar não tira a pose; ir para a frente ou outra animação tira, e depois vem o parado normal. Só outro golpe traz ela de volta. O tremor de levar dano não tira (os espinhos tirariam em todo golpe).
- Código: `BlockAnimConfig` `Ready` + `BlockAnimController` (vale para qualquer espécie que tiver a animação). Gerador `tools/modelgen/morbura_anims.py` (`READY`, `ready`). Conferir: `lune run tools/battlesim/ready_check`.

#### Duas poses paradas (25/12/2026, pedido do usuário; aprovadas no vídeo)
- `idle` (a garra no ombro) e `idle_model` (meio modelo: quadril jogado, garra vermelha na cintura, braço azul largado). As duas valem igual.
- A cada 8 s parada: 40% de trocar de pose (`idle_to_model`/`model_to_idle`, 1,1 s, dois passinhos) ou um gesto. Parou de andar, acabou um gesto, outra animação ou a pose de combate: 50% de ficar em cada uma.
- Gestos e pose de combate têm uma versão para cada pose (`..._model`), que sai dela e volta para ela: nada pula.
- Os três gestos da pose de modelo são animações próprias (o usuário recusou os do idle só com outro começo: torciam o braço). O peso fica na perna esquerda, a mão da cintura não sai do quadril, a mão que age sobe por fora, e na mandona ela bate a perna solta. Braço que sobe até a cabeça = `loose_arm` (sentido do braço e do antebraço), nunca só o lugar da mão: o cotovelo dava a volta.
- Fim da troca e dos gestos: o `BlockAnimController` mistura a rotação de verdade (`blendTurns`), nunca os três ângulos somados: a mesma pose pode vir escrita de dois jeitos e o braço dava a volta por dentro do corpo (25/12/2026). O `ready_check` mede o giro de cada osso por quadro.
- Código: `BlockAnimConfig` `SecondIdle` (`Chance`, `Other`) + `BlockAnimController` (`bases`); serve para qualquer espécie. O gerador tira os quadros que caem na reta entre os vizinhos (`thin`). Conferir: `lune run tools/battlesim/ready_check`.

#### Som
- 23/12/2026 (pedido do usuário): os mesmos sons de corte da espada do Cappuccino. O de bater toca uma vez por ataque e o de acertar em cada um dos 2 golpes (`BattleFxConfig` `AttackSounds.Morbura` e `HitSounds.Morbura`, no lugar do soco).

#### Artefatos (24/12/2026, pedido do usuário)
- Inimiga ou robô (Torre, Abismo, Masmorra, PvP): **Jakalopita sempre**, no 1º lugar (`BattleTagConfig.FixedArtifacts`). O 2º sai pelo papel de dano num alvo só, com mais peso no Julgamento, depois Sapatos e Maçã Dourada (`SpeciesArtifacts`).
- Medido (`lune run tools/battlesim/morbura_modes`): Jakalopita + Julgamento é a melhor dupla na média dos modos (55%). Só a Arena de 4 times pede Jakalopita + Maçã Dourada (46%).

#### Força medida (24/12/2026, 1 contra 1, nível 100, 200 lutas; antes >> depois do nerf)
| Contra | 0★ | 1★ | 2★ | 3★ |
|---|---|---|---|---|
| Tung | 83% >> 40% | 71% >> 7% | 1% >> 0% | 43% >> 0% |
| Patapim | 100% | 100% | 100% | 100% |
| Tralalero | 100% >> 97% | 94% >> 62% | 64% >> 28% | 37% >> 12% |
| Pa Pa Pim | 97% >> 67% | 100% >> 75% | 100% >> 72% | 100% |
| Morangofanto | 100% | 100% | 100% | 98% >> 88% |
| Cappuccino | 79% >> 40% | 68% >> 49% | 72% >> 46% | 56% >> 40% |

O veneno não entra na conta do Poder. Falta medir em times de 3.

#### Onde sai (23/12/2026, pedido do usuário)
- Em todo ovo que dá Prismático, com a mesma chance do Tung, Tralalero, Cappuccino e Bombardiro, **menos no Ovo da Natureza** (exclusivo do Patapim e do Morangofanto). O Ovo de Ninho não dá Prismático.
- A fatia de Prismático de cada ovo não mudou: agora é dividida por 5 em vez de 4 (Trovão 0,4%, Fogo 1,4%, Cósmico 1,6%, Buraco Negro 3,6%, Diamante 8% cada).
- Também nos ovos de prêmio por raridade (Prismático, Mítico...) e nos brainrots pescados, como os outros quatro.
- Inimigos da Torre, Abismo, Masmorra, Super chefe e robôs também podem sortear ela.

#### Falta
- Fotos dela para as telas (sem foto, aparece em 3D).
- Teste do usuário nos ovos, na Torre e na Arena.

### Habilidade Que Vergonha

· [Brainrots e ovos](ovos.md). Dono: **Beegy** (Prismático; estátua dourada nariguda, adolescente sem tato social). Vida 3.400, Ataque 120, Velocidade 140 (do usuário). Nome da habilidade é nosso.

#### Regra
- Cada ataque ou habilidade que acerta ele dá uma carga (no máximo uma por turno do oponente, como as outras cargas). Com **3 cargas** ele se encolhe na hora.
- Encolhido por **4 turnos globais** (eram 5 até 26/12/2026, nerf do usuário): imune a dano e sem atacar. No fim levanta e **cura 20% da Vida máxima** (30/40/50% com 1/2/3 estrelas).
- Golpe nele encolhido = **zero de dano**: não ativa Cacto, Maçã Dourada, roubo de vida nem a carga dele; não pega atordoamento, lentidão, veneno, corta-cura. Queimadura passa sem tirar Vida; veneno espera.
- Atordoado quando encolhe: o atordoamento sai. Dentro da bolha do Aquapim: só encolhe depois que ela estoura.
- **Arena**: 5 segundos (`ArenaSeconds`), porque lá 5 turnos seriam 12,5 s. Escolha nossa.
- Piñata: ele não apanha lá, então a habilidade não aparece.
- Código: efeito `Cower` em `BattleEngine` (`cowering`, `cowerFlush`, `cowerLeave`), eventos `Cower`/`CowerHold`/`CowerOut`, `Immune` no golpe. Conferir: `lune run tools/battlesim/beegy_check`.

#### Tela
- `Client/UI/CowerFx`, números em `BattleFxConfig.Cower`: "cower" (mão no rosto, outra na virilha) → "cower_idle" (tremendo) → "cower_out" (espia, levanta e disfarça). "Modo cinetose": quase não treme.
- Golpe nele: número **0** com o dobro do tamanho, passada de brilho **branca** como a dos Dourados e um dos dois sons do usuário (125897531345782, 94800871244284), no lugar do som normal.
- Ícone de escudo "Imune a dano" com os turnos que faltam.

#### De onde sai (25/12/2026, pedido do usuário)
- É **Prismático** (nasceu como Mítico e mudou no mesmo dia). Sai em todo ovo com Prismático e na pesca, com a mesma chance dos outros, menos no Ovo da Natureza, que tem lista própria.
- A fatia de Prismático de cada ovo não mudou: agora divide por 6. [Tabela de ovos e ouro](ovos.md)

#### Sempre Dourado (25/12/2026, pedido do usuário)
- Todo Beegy que sai de ovo ou da pesca é **Dourado**, a não ser que venha **Arco-íris** (chance normal). Vale também na fusão (nunca perde), nos robôs do PvP e nos que já estavam em saves.
- O Dourado dele não muda a pintura: nada de imagem dourada passando nem metal, só os brilhinhos. O brilho branco ao apanhar encolhido continua. O Arco-íris é o normal de todos.
- No filtro de brainrots ele conta como normal: marcou o Beegy, o Dourado sai.
- Inimigos da Torre, Abismo e Masmorra seguem a mutação de cada andar (sem ela, só não têm os brilhinhos).
- Código: `MutationConfig.SpeciesDefault`/`OwnLook`. Conferir: `lune run tools/battlesim/default_mutation_check`.

#### Força (simulador, 200 lutas por turnos e 100 na Arena, times de Míticos e Prismáticos)
- Por turnos: 60% de vitórias sem estrela e 64% com 3 (os outros Prismáticos: 44–87% e 50–69%). Arena: 31% e 39%, a menor entre os Prismáticos (36–80% e 41–67%).

#### Situação

### Habilidade Print

· [Brainrots e ovos](ovos.md). Dono: **Sharex** (Prismático; detetive robô com cabeça de câmera). Vida 1.700 (a do Tung menos 500), Ataque 100, Velocidade 320 (do usuário). Nome da habilidade é nosso.

#### Regra
- Cada ataque dele dá uma carga (bolinhas, [Luta e Torre](pve.md)). Com **2 cargas**, o próximo ataque ou habilidade que for causar dano em **outro** brainrot do time dele é anulado e as cargas zeram. Nunca protege ele mesmo.
- Vale o **ataque inteiro** naquele aliado: as 3 pancadas do Tung, a rajada do Bobrito. Golpe em área: só o primeiro atingido é protegido. Escolha nossa.
- Golpe anulado não faz nada: sem dano, atordoamento, veneno, bolha, espinhos nem carga de quem levou.
- Contam: ataque, habilidade, revide, bolha do Aquapim, explosão de quem cai e de escudo. Não contam: espinhos, veneno, queimadura e raio dos estilhaços.
- Esquiva vem antes: golpe esquivado não gasta a foto. Atordoado, congelado ou na bolha ele não fotografa (as cargas esperam).
- A foto também **cura 15% da Vida máxima do protegido** (22,5/30/37,5% com 1/2/3 estrelas; pedido do usuário no mesmo dia, para ter algo que cresce). Uma cura por foto, na hora dela (`BattleEngine.photoHeal`, `Photo` no evento `Heal`). A Fragrância de Luana corta a cura. A conta é pela Vida do ALIADO, nunca a do Sharex: por isso o 15% não tem balão com número (`PassiveText.segments`; o balão mostrava a do Sharex, bug achado pelo usuário em 27/12/2026).
- **Arena**: igual; quem bateu atrasa 0,5 s o próximo ataque e o Sharex 1,1 s (`CombatConfig.Snapshot`). **Piñata**: ninguém apanha lá, então só bate.
- Código: efeito `Snapshot`, `BattleEngine.snapshot`, `Nulled`/`PhotoBy` no evento, carga `Shot` no `ChargeRules`. Conferir: `lune run tools/battlesim/sharex_check`.

#### Tela
- `Client/UI/SnapFx`, números em `BattleFxConfig.Snapshot`. Quem bateu trava na pancada (como no Cappuccino), ele toca "photo", a foto sai em 0,31 s: clarão na lente, obturador, clarão leve na tela (não no "Modo cinetose"), balão **PRINT!** pequeno em cima dele e **Dano anulado** no alvo. Solta 0,4 s depois.
- Som: o arquivo tem 0,49 s de quase silêncio antes do clique; `StartAt` 0,48 pula (28/12/2026, bug do usuário: saía muito depois do clarão). Som novo: medir a onda com `AudioPlayer:GetWaveformAsync` no Studio antes de usar.
- Balão: o do THUMP (`ThumpFx.balloon`) em azul, `tools/paint_print.py` → `assets/fx/Print.png`. No jogo desde 27/12/2026 (105921740610248).

#### Medido (27/12/2026, times de 3 Prismáticos iguais em nível, sem artefatos)
- Com a cura: vence 71% por turnos e 58% na Arena; todos com 3 estrelas, 55% e 54%. Sem a cura era 59% e 34% (outros por turnos: Cappuccino 62%, Tung 69%, Morbura 74%, Beegy 24%). Anula uns 31% dos golpes inimigos por turnos.

#### De onde sai (27/12/2026, pedido do usuário)
- Todo ovo com Prismático e a pesca, com a mesma chance dos outros, menos no Ovo da Natureza. [Tabela de ovos e ouro](ovos.md)

#### Falta

### Habilidade Pedrada

· [Brainrots e ovos](ovos.md). Dono: **Indo Ali** (Mítico; gato azul de chapéu de cogumelo com estilingue, modelo nosso). Vida 1.100, Ataque 120, Velocidade 170 (do usuário); crescimento por nível 10 / 11,5 / 3 (nosso).

#### Regra
- Todo ataque é uma pedra do estilingue, atirada do lugar dele, sempre no **último inimigo vivo da fila**.
- **+10% de dano por brainrot entre ele e o alvo** (15/20/25% com 1/2/3 estrelas): contam os aliados na frente dele e os inimigos na frente do alvo. No 3x3, no máximo 4 = +40%.
- Alvo na boca do Glorbo: atira nele, e só os aliados na frente contam.
- **Arena** (16/12/2026, pedido do usuário; Ranqueada, amistosa e evento): nunca anda, nem no começo. Luta no lugar da formação e atira no inimigo parado com **menos Vida atual** (em número, não em %; quem está andando não apanha; empate = o mais longe). Até a versão 27 era no mais longe.
  - **+20% de dano** (30/40/50% com 1/2/3 estrelas) em quem está longe = fora do alcance de um golpe comum (`AttackRange` 11,25). Efeito `FarPercent`; soma com o bônus do caminho.
  - Quem tem ele como alvo vai até ele: 4 vagas em volta de cada lugar da formação (`Layout.guardPoints`, `ArenaBattleConfig.GuardSpots`), só usadas para bater nele.
- Arena, bônus do caminho: conta quem está no caminho reto da pedra (`ArenaBattleConfig.ShotLane` 4 studs para cada lado).
- Piñata: só ataque comum (não tem ninguém no meio).
- Código: efeito `BackShot` em `BattleEngine` (`rear`, `betweenOf`, `backShotOf`) e `ArenaEngine` (`shooter`, `weakest`, `farFrom`, `startPoint`, `crowded`); `Between` no evento do golpe.

#### Lugar e artefatos (16/12/2026, pedido do usuário)
- Etiqueta **Ranged** no `BattleTagConfig` (junto com SingleTarget): é sempre o último da fila nos inimigos da Torre, Abismo e Masmorra (até atrás da Girafa) e nos robôs do PvP Solo. Na Arena, que não tem fila, nunca fica no meio. No time do jogador, "Equipar melhores" põe ele atrás; arrastar à mão continua livre.
- Inimigo ou robô com ele só leva artefato de dano: Tridente, Flecha, Chamas de Goes, Jakalopita, Julgamento ou Sapatos (nunca Lâmina de Dante nem Fragrância de Luana).
- Conferir: `lune run tools/battlesim/ranged_check`.

#### Tela
- `Client/UI/SlingStone`, números em `BattleFxConfig.Slingshot`: a pedra sai em 0,5 s da animação (`Release`) e o dano sai na chegada. Esquivou: passa direto.
- **Mira pela quantidade no caminho** (16/12/2026, pedido do usuário): 5°, 20°, 30°, 38° e 45° com 0, 1, 2, 3 e 4+ brainrots no meio (`Aims`); uma animação para cada (`attack`, `attack1` ... `attack4`, escolhida pelo `Between` em `SlingStone.animation`). A pedra sai na mesma direção (arco = tangente da mira; com alguém no meio, pelo menos `ArcClear`). Na Piñata, a mira mais perto da altura do burro (`animationFor`).
- **O movimento**: levanta a forquilha na altura do rosto, arqueia as costas para trás e puxa o couro até a bochecha; solta, a pedra vai no couro até a forquilha e só aí voa; a mão direita abre para trás.
- **A pedra sai do ponto exato**: `BlockAnimController:BoneAt` calcula onde a pedra está na forquilha naquele segundo; ela nasce do tamanho da do couro e cresce até `Size`.
- O erro de antes (estilingue para baixo): a animação era gravada como diferença do idle, mas golpe na luta toca **sozinho** (sem idle por baixo). Golpe novo = pose inteira, e `Alone = true` no `BlockAnimConfig` para a academia tocar sozinho também.
- Sons (do usuário, 16/12/2026): lançada = 82398084015744, 20% mais grave; acertou = 9113660941 + o normal de levar golpe (`Slingshot.ShotSound`/`ImpactSound`).

#### Modelo
- `tools/modelgen/indo.py` + `indo_anims.py` (modelo retocado em 24/12/2026). Chapéu = duas caixas; pirâmide foi recusada pelo usuário.

#### Falta
- Testar no jogo (pedra, sons, animações) e fazer as fotos dos cartões.

#### De onde sai (16/12/2026, pedido do usuário)
- Todos os lugares normais de um Mítico: ovos do campo, Ovo Cósmico, ovos de prêmio e pesca, com a mesma chance dos outros Míticos. **Menos o Ovo da Natureza** (`NATURE_EXCLUDED` no `EggConfig`).
- A chance total de Mítico de cada ovo não mudou: só dividiu por mais um.
- Textura subida com OK do usuário: rbxassetid://127879194166668.
- Conferir: `lune run tools/battlesim/indoali_check`.

### Habilidade Thump

No jogo a habilidade se chama **Esmagão** (16/12/2026, pedido do usuário; era Thump). No código e no balão continua THUMP.

· Brainrot Fighter. Dono: **Morangofanto** (Prismático, Tank; elefante de morango feito por nós em `tools/modelgen/species/extra.py`, com as fotos do usuário de referência). Ver [Brainrots e ovos](ovos.md).

#### Stats
- A partir do Prr Prr Aquapim: mesmo Ataque (160), Vida 3.390 desde 17/12/2026 (pedido do usuário; era 3.540) e Velocidade 100.
- O usuário pediu "200 a menos de Velocidade", mas o Aquapim tem 120 no nível 1: ficou **20 a menos**. A confirmar.

#### Regra
- Cada turno do oponente em que ele apanha dá uma carga (no máximo uma por turno, igual ao Glorbo). Com **3 cargas** (17/12/2026, pedido do usuário; eram 2), o próximo ataque é o esmagão, no lugar do golpe, no primeiro inimigo.
- Dano = **13% da Vida máxima dele** (19,5/26/32,5% com 1/2/3 estrelas; 16/12/2026, era 10%), com crítico e redução como um golpe comum. Atordoa 1 turno.
- **Quebra o escudo inteiro antes** (16/12/2026, pedido do usuário; `BreakShield` no passo): o escudo vai a 0, de qualquer tamanho, e o dano vai todo na Vida. Escudo que explode ao quebrar explode nele. Na tela é o "-N" e os estilhaços do Quebra-escudo do Tung.
- O alvo enterrado não esquiva até o atordoamento acabar (`BuriedStun` no motor).
- `SpeciesConfig`: `HitCharge` com `Step = { OwnHpDamage, StunTurns, Bury, BreakShield, Fx = "Thump" }`. O `Status` do atordoamento vai com `Buried`.
- Na Arena a Vida é 2x, então o esmagão também tira 2x.
- Coliseu: lá os brainrots não apanham (Piñata, Patapim), então ele só bate normal.

#### Tela (`Client/UI/ThumpFx`, números em `BattleFxConfig.Thump`)
- Agacha, sobe alto, abre as pernas para os lados virado para a câmera, para um instante no ar e cai de barriga.
- No começo da animação: 1 segundo do apito 9113041590, a partir do 0,3 s do arquivo (`Thump.JumpSound`, 16/12/2026, pedido do usuário).
- Pancada: onda de choque, câmera tremendo, som em 2 camadas, balão **THUMP** que nasce perto do centro do esmagado, um pouco acima e para o lado (`Balloon.Above`/`Aside`), quica, sobe 3 studs (`Balloon.Rise`) e some em 1,2 s (o mesmo tempo no 2x).
- O alvo afunda 40% do modelo, com pedras do chão em volta, e o idle para (`BlockAnimController:Paralyze`). Acabou o atordoamento: pula para fora e o idle volta. Alvo imune a atordoamento sai em 0,4 s.
- Esquivou: pula para o lado e só volta quando ele sai do lugar; sem balão.
- Bolha ou mordida do Glorbo num enterrado: tira ele do chão.
- Imagem do balão: `python -I tools/paint_thump.py` → `assets/fx/Thump.png`, subida em 16/12/2026 com OK do usuário (rbxassetid://111754569783984; textura do modelo rbxassetid://116712013445764). Sem id em `Balloon.Image`, o balão é desenhado por código.

#### Conferir
- `lune run tools/battlesim/thump_check` (cargas, dano, escudo, atordoamento e esquiva, turnos e Arena).

#### De onde sai
- Só do **Ovo da Natureza** (16/12/2026, pedido do usuário): 3%, a mesma do Brr Brr Patapim (`EggConfig` `NATURE_SECRETS`). Ver [Eventos e prêmios](eventos.md).

#### Falta
- Fotos dos cartões (`tools/thumbs`): refazer mexe em todas as folhas; por enquanto ele aparece em 3D.

#### Artefato fixo (16/12/2026, pedido do usuário)
- Morangofanto é Tank e, como inimigo ou robô, tem sempre um Peitoral de Gripp (`BattleTagConfig.FixedArtifacts`), na raridade do sorteio; o outro lugar sai pelo papel de Tank. Como Super chefe usa os artefatos da habilidade do rodízio. Conferir: `lune run tools/battlesim/ranged_check`.



# Torre, Super chefe, Abismo, Masmorra e Treino

> Todo o conteúdo contra o computador: as 7 dificuldades da Torre, o Super chefe que troca a cada 3 dias, o Abismo semanal, o Portal da Masmorra e o Treino.

**Números atuais (JSON gerado do jogo):**
- [TowerConfig](data/TowerConfig.json) (14 KB)
- [TowerBossConfig](data/TowerBossConfig.json) (2 KB)
- [AbyssConfig](data/AbyssConfig.json) (3 KB)
- [DungeonConfig](data/DungeonConfig.json) (25 KB)
- [TrainingConfig](data/TrainingConfig.json) (1 KB)

## Resumo

Tudo começa na **Torre** (norte da ilha), liberada com 3 brainrots. A janela da Torre tem abas: Torre, Super chefe, Abismo.

- **Torre** (`TowerConfig.Stages`): 7 dificuldades de 30 andares (Novato, Fácil, Médio, Difícil, Muito difícil, Pesadelo e o Inferno, que só aparece depois do Pesadelo).
  Inimigo com nível = andar; mini chefe no 10 e no 20, chefe no 30; cura entre andares. Cada inimigo derrotado dá Aura ao time.
  1ª vez completa: 💎, ovo de prêmio e +25% nos prêmios de evento. Completar o Inferno (7ª) libera Rebirth, Mina, Super chefe e Abismo;
  o Inferno fica mais forte a cada rebirth (mais 3★, mutações, stats).
- **Super chefe** (`TowerBossConfig`): troca a cada 3 dias (habilidade + espécie Prismática), 4 dificuldades; vencer aumenta o limite do Cofre para sempre.
- **Abismo** (`AbyssConfig`): torre sem fim; chefe a cada 10 andares (1.500 💎 na 1ª vez da semana), trio a cada 50;
  ranking semanal global (segunda 00:00 de Brasília) com prêmios por porcentagem e o título "Governador do submundo".
- **Portal da Masmorra** (`DungeonConfig`): 3 dificuldades, salas 3x3, Guardião a cada 5 salas; entre as salas escolhe **cartas** (vantagens até o fim da descida,
  raridades Comum/Raro/Lendário/Prismático); Guardião enche o baú (💎/💰, abrir gasta 1 chave) e dá estilhaços para a loja do Portal. Inimigos sobem de raridade e ganham bênçãos com as salas. Dá para salvar e continuar.
- **Treino**: luta sem fim contra o Coco de treino (não ataca), com Vida/stats ajustáveis; botão de usar a habilidade; também simula a Piñata.

Chance de vencer, inimigos e resultados: simulador (`../API.md`, modos Tower, Dungeon e Super).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Luta e Torre

Abismo (05/12/2026): a terceira aba da janela da Torre, torre sem fim com ranking semanal. Ver Abismo.

#### Luta por turnos
- O `Server/Combat/BattleEngine` calcula a luta inteira no servidor a partir de uma semente: a mesma semente sempre dá a mesma luta. Ele devolve um **roteiro**, e o cliente (`BattleController`) só assiste, num palco local em Y=1000.
- O time tem até 3. O da frente apanha primeiro, e o botão "Melhor time" põe o Tanque na frente (`BrainrotStats.bestOrder`).
- Dano = Ataque × sorteio de 0,8 a 1 (`CombatConfig.DamageMin`/`DamageMax`). **Crítico base de 10%** para todos (`CombatConfig.BaseCritChance`, e na briga `BrawlConfig.CritChance`; 05/11/2026), roubo de vida base 0%. **Dano do crítico 1,75x** desde 11/12/2026 (pedido do usuário; era 1,5x do design da etapa 8; `BaseCritMultiplier` e `BrawlConfig.CritMultiplier`). **Crítico acima de 100%** vira dano crítico pela metade (11/12/2026, pedido do usuário): cada 1% a mais = +0,5% no multiplicador (120% = sempre crita, 1,75x → 1,85x; `CombatConfig.CritOverflowDamage`/`critOverflow`, no `BattleEngine.rollCrit` e no `BrawlSkills`; balão do "i" mostra quanto). As passivas são `Effects` em `SpeciesConfig`, com 15 tipos base e outros como TimeStop, Execute, Trap, Chain, Fury... Os efeitos visuais estão em `BattleFxConfig` e `Client/UI/BattleFx`.
- Stats: ver [Talentos e stats](brainrots.md). Os status com duração (Lento, Fraco...) e os ícones estão em [Buffs e debuffs](combate.md).
- **Mais de 2 times** (08/11/2026, evento [Arena (evento)](eventos.md)): o motor ganhou ganchos no estado da luta. Sem os ganchos, vale a luta de 2 lados de sempre, então a Torre e a Arena Ranqueada não mudam.
  - `targetOf`: quem ele golpeia agora (na Torre, o 1º vivo da fila inimiga).
  - `areaOf`: quem o golpe em área pega.
  - `startFoes`: quem o enfraquecimento do começo pega.
  - `onDeath`: aviso de quando alguém cai.
  - `stamp`: a hora de cada evento.
  - `BattleEngine.Core` expõe `makeUnit`, `startBattle` e `takeTurn` para o `Server/Combat/ArenaEngine`, que põe posição, vagas e tempo em segundos.

#### Torre (infinita, de sobrevivência) — até 12/11/2026 (ver "Torre por dificuldades" no fim)
- `TowerService` e `TowerController`: o prompt da Torre (de pedra, do Blender, desde 31/12/2026; ver Modelos do Blockbench) abre a tela.
- A Vida passa de um andar para o outro, com um pouco de cura (`HealPerFloor`, `HealPerBoss`). Cada vitória dá **Aura (XP) a cada brainrot do time**, e não mais moedas (05/11/2026; Aura = `Coins` do andar × `TowerConfig.AuraPerCoin`). Chefes dão ovo, mas só na 1ª vez (vai para a aba Ovos, ver [Brainrots e ovos](ovos.md)).
- Remotes: `TowerStart`, `TowerContinue` (pago, volta do `TowerResumeFloor`), `TowerNext` e `TowerLeave`. Do andar 61 em diante, os andares são gerados por `TowerConfig`.
- **Duelos** ficaram para depois (código em `backups/duelos-adiados/`). A **Arena Ranqueada** está no design da etapa 9, parte B.
- **Robôs do PvP** (13/11/2026, pedido do usuário; `ArenaConfig.Bots`, `ArenaService` `makeBot`): saem do elo de quem luta, não mais de um andar da Torre. Da divisão 1 (Bronze III) à 21 (Lenda I) tudo vai em linha reta: raridade média do time de 4/3 (2 Comuns + 1 Incomum) a 7 (3 Prismáticos), nível 10 → 200 (o usuário não disse o do Lenda; ficou o máximo), talento 30 → 85, estrelas 0 → 3. Espécies sorteadas na raridade, sem repetir. Valem nas 3 lutas de aquecimento e quando não há oponente de verdade.
  - **14/11/2026 (pedido do usuário: PvP fácil demais):** quem anda em linha reta agora é o **PODER** esperado do time, não cada número. Bronze III = nível 10, sem estrela, 40% de tamanho (2 Comuns + 1 Incomum, talento 30); Lenda I = 3 Prismáticos, 3★, 330% de tamanho, nível 200, talento 85, sem artefato (até 15/11/2026). Os números andam juntos por um "quanto do caminho" e o `ArenaService` (`botDrive`, guardado por divisão) acha por busca binária o ponto em que o poder bate a reta. Raridade e estrelas são médias do time (parte em cima, parte embaixo, sorteadas à parte), senão o poder subia em degraus (as estrelas travavam Ouro II–Platina II no mesmo robô).
  - **15/11/2026 (pedido do usuário):** da Platina III para cima todo robô tem nível 200 (`Bots.MaxLevelFromRank`, por cima da reta). Artefatos (`Bots.Artifacts`): Platina = 1 por brainrot, Diamante para cima = 2, sorteados na raridade do próprio brainrot, tipos diferentes, sem o Olho (só dá Aura).
  - Poder do time: Bronze III ~4,7K → Lenda I ~1,38M, +68K por divisão. Em linha reta o começo é íngreme (Bronze I ≈ nível 115, 1,7★, 200%). `ArenaConfig.Bots.Curve = "Geometric"` troca para a mesma porcentagem por divisão (×1,34; Bronze I ≈ nível 24, Diamante III ≈ 115).
- **PvP sem fôlego** (14/11/2026, pedido do usuário): sem espera entre as lutas do PvP (o `BattleService:Present` não marca `readyAt` no modo "Arena", o `ArenaService` não confere, a tela não mostra "⏳ Fôlego"). A Torre continua com a dela. Só não dá para começar outra enquanto a luta passa na tela (`IsBusy`).

#### Modo Chefão (06/11/2026)
A tela da Torre ganhou a aba "👑 Chefão": ver Chefão da Torre.

#### Formação antes da luta e stats no mouse (06/11/2026)
- Antes de lutar, o palco abre com os dois times parados (`BattleController:Prepare`): arraste seus brainrots (mouse ou toque) para trocar a ordem; solta perto de um lugar e quem estava lá troca com ele. "⚔️ LUTAR!" salva a ordem (`SetTeamOrder`) e começa; "Voltar" fecha e volta para a tela da Torre.
- Na Torre infinita isso acontece **só no começo da subida** (Começar/Continuar); os andares seguintes vêm direto. No Chefão da Torre, antes de cada luta.
- Passar o mouse num brainrot (na preparação e durante a luta) mostra o balão com **Vida atual/máxima, Ataque e Velocidade** (`statTip`). As peças não recebem raio (CanQuery desligado), então quem está embaixo do mouse é achado pela distância na tela (`visualAt`).
- Se o servidor recusar a luta depois da preparação, `CancelPrepare` fecha o palco.
- Arrastar (06/11/2026): o ponto do mouse é calculado no plano em pé onde os brainrots estão (`dragPlanePoint`), com a distância de onde ele foi pego (`dragOffset`). Pelo chão do palco ele pulava para o lado (perspectiva).

#### Pular e cura (06/11/2026)
- **Pular** vai direto para o fim: o resultado já vem pronto do servidor, então quem caiu sai e quem sobrou fica no lugar com a Vida do fim (`FinalHp`) por 1 s (`applyFinal`, `SKIP_HOLD`). Antes, o palco ficava vazio de 2 a 10 s: o anti-pressa do servidor (duração × `RetryCooldownFactor`) recusava o próximo andar. Agora fechar a tela da luta (`BattleClosed`) libera a próxima em `CombatConfig.SkipRetry` (0,3 s), e os sobreviventes ficam no palco até o próximo andar chegar.
- **Inimigo morto fica de pé** (14/11/2026, pedido do usuário): pulando (ou com o Auto), os inimigos caem no palco igual e os que terminaram mortos ficam de pé no lugar deles com a barra zerada; a fila deles não anda. Somem só quando o palco é limpo para a próxima luta (`applyFinal`, `clearVisuals` no `runQueue`). Do seu time, quem caiu continua saindo do palco.
- **Inimigo morto tomba na luta pulada** (23/12/2026, pedido do usuário; vale por cima da linha de cima): com o Auto ou o Pular, ele pousa no palco com a barra zerada e aí cai de lado e some, a mesma queda da luta normal (`Ui.toppleCorpse` no `BattleController`). Não aumenta a espera entre os andares. Desde 24/12/2026 (pedido do usuário) tomba uns 0,4 s mais cedo: com o Auto ele desce direto (0,1 s, sem o quique) e cai de lado assim que encosta no chão.
- **Pular com Espaço** (13/11/2026): botão "⏭ Pular [ESPAÇO]"; Espaço faz o mesmo (fora do chat). Na Torre e no Chefão o botão nunca some: fica cinza e sem clique quando não dá (depois de clicar, entre andares, na faixa do fim; `setSkipEnabled`).
- **Cura entre os andares**: 10% da Vida máxima de cada brainrot de pé (`HealPerFloor` e `HealPerBoss` = 0.1; antes 15% e 50% no chefe).
- A tela da Torre não tem mais a fileira do time nem o "⚔️ Melhor time": a formação é escolhida no palco, antes da luta. A aba da Torre ficou mais baixa (470) e a do Chefão continua com 610.
- Balão de stats (06/11/2026): Ataque e Velocidade já com os debuffs/buffs que ele está sofrendo (`effectiveStat` pelos mesmos ícones do `StatusConfig`): **vermelho** = mais fraco que o normal, **verde** = mais forte. A Vida mostra o escudo junto ("+🛡️").
- **Frigo Camelo, Câmara Fria** (06/11/2026): começa com escudo de 12% da Vida máxima de CADA aliado (`TeamShield` com `OwnMaxHp`) e a cada 3 ataques dá mais 8% para o time todo, somando ao escudo que ainda tiver (efeito novo `TeamShieldEvery`, no motor e na briga). A cura saiu. Desde 17/11/2026 pela Vida máxima DO FRIGO; 12/12/2026 (pedido do usuário): escudo inicial 10% (era 8%) e o das cargas 2% (era 10%).

#### Barras e linha do tempo (06/11/2026)
- Barras de Vida de todos na mesma altura (`BAR_HEIGHT` 7,2 studs acima da base; ícones de status logo acima): o chefe grande não empurra mais a barra para baixo dos textos do alto.
  - **18/11/2026 (pedido do usuário)**: a altura agora depende do tamanho: com 0% a barra fica 1 stud acima da cabeça do modelo (altura dele na luta) e sobe em linha reta até 10,7 studs (`SizeConfig.BarMaxHeight`) com 300% ou mais (`SizeConfig.battleBarHeight`). Ícones de status logo acima. Pulando/voando, nunca passa dos 10,7 acima do lugar dele.
- **Linha do tempo** embaixo no meio: uma linha reta com as cabeças (Viewport com `Head = true`) de quem ataca nos próximos turnos, até 5; quem ataca várias vezes seguidas aparece várias vezes. Borda azul = seu time, vermelha = inimigo; o da vez é maior, com "AGORA". A ordem é uma **previsão no cliente** com a velocidade de agora (relógio de cada um: `next`/`lastAt`, iniciativa, lentidão pelos ícones), e não o futuro do roteiro: quando alguém fica lento, o próximo turno dele é recalculado e a cabeça **anda para trás** na linha, ao vivo (cabeças com posição animada, `refreshTimeline`). Pedido do usuário para dar o "feedback" da mudança.
- **Lentidão recalcula o próximo turno** (06/11/2026, regra nova no motor): quando um debuff de Velocidade pega, o próximo turno do alvo é recalculado inteiro a partir do último dele com a velocidade nova (`applyDebuff`, campo `LastAt`). Assim quem ia jogar logo depois pode passar para trás de outro. Antes o próximo turno já marcado não mudava.
- Retrato do **Lirilì** na linha do tempo (14/11/2026, pedido do usuário): o relógio dele fica bem acima da cabeça e o enquadramento de 78% da altura mostrava só o relógio. Espécies em `BattleFxConfig.TimelineHeadBone` (Lirilì e Glorbo) miram no osso "head" do modelo (`Viewport` `HeadBone`, `Viewport.headBox`, a mesma conta da tabela de dano).
- Linha do tempo (ajustes de 06/11/2026): fica **embaixo à esquerda** (longe dos botões), sem a linha reta. Cada cabeça é UM turno ("chave#turno", `turnsStarted`): quando alguém começa um turno, a cabeça do turno que passou sai pela esquerda encolhendo e a do próximo cresce e anda até o "AGORA", inclusive quando o mesmo brainrot joga duas vezes seguidas.
- **Pausar** (06/11/2026): botão "⏸ Pausar" / "▶ Continuar" embaixo à direita. A luta para entre um acontecimento e outro (a animação que já estava rodando termina); o balão de stats e os ícones continuam funcionando. Pular tira a pausa; cada luta começa sem pausa.
- Barras de Vida, nomes e números da luta desenhados **por cima dos modelos** (`AlwaysOnTop`, 06/11/2026). "AGORA" fixo em cima da bola grande da linha do tempo (não é recriado com as cabeças).
- **Aura da Torre** (06/11/2026): andar n = 50 + 20 × n × (n − 1) / 2 (`TowerConfig.auraFor`, `AuraFirst`/`AuraStep`): 1º = 50, depois +20, +40, +60… Andar 10 = 950, 100 = 99.050, 200 = 398.050. Saiu o `AuraPerCoin`. Com a curva de XP nova, um brainrot do zero chega a ~nível 92 no andar 100 e ~152 no andar 200.
- **Inimigos da Torre** (06/11/2026, pedido do usuário; `TowerRules.enemies`, `TowerConfig.EnemyCount/StarFloors/EndlessFrom`): andares 1–3 com 1 inimigo, 4–5 com 2, do 6 em diante sempre 3; **nível = número do andar** (até 200); estrelas: 1★ a partir do 50, 2★ do 100, 3★ do 150 (até 13/11/2026; agora por dificuldade, ver "Rampa até o chefe"). Espécies da tabela/gerador, completando com as dos andares de baixo. No andar de chefe, só o 1º é o chefe (stats × BossMultipliers). Depois do andar 200, os stats crescem × `Endless.StatGrowth` por andar.
- **Curva de XP** (refeita no mesmo dia): `floor(20 + 12,706 × (nível − 1)^2,3649)`; sem cair, andar 100 ≈ nível 60 e andar 200 ≈ nível 110 (andar 10 ≈ 9, 50 ≈ 33, 300 ≈ 157, 400 = 200).

#### Escudo, espinhos e arrancada (07/11/2026, pedido do usuário)
- **Escudo novo**: com qualquer escudo, o golpe inteiro bate só nele (tira até o escudo todo; o que sobra se perde); a Vida só cai no golpe seguinte (`hurt` no `BattleEngine`, `damage` no `BrawlSkills`).
- **Número sem o excesso do escudo** (16/12/2026, pedido do usuário): 70K num escudo de 1K mostra 1K. O evento leva `Over` (`BattleEngine.over`: quanto de `Dmg`/`MaxHpHit`/`FirstStrike` passou do escudo) e a tela mostra `HurtText.amount(evento, campo?)` (luta por turnos e Arena). `Dmg` continua o golpe inteiro: roubo de vida, espinhos e estilhaços não mudaram. `lune run tools/battlesim/shield_over_check`.
- **Espinhos**: devolvem X% do dano recebido em quem bateu, SEMPRE (não é chance), no mínimo 1 de dano. Na tela, o dano de volta aparece na mesma hora da pancada (`showReflectsNow` no `strikeEvent` mostra os eventos "Reflect" que vêm logo depois e os marca `Shown`, sem pausa extra). É dano direto, não golpe: não ativa os espinhos de quem levou de volta (sem laço). Efeito único para todos: espinhos brancos saindo do corpo de quem devolveu, em todas as direções, em menos de 0,5 s (`Client/UI/ThornBurst`; na briga, `emit` com fx "ThornBurst").
- **Arrancada** (`Initiative`): vale a mais forte (passiva ou árvore); o evento manda `Pct`/`Turns`, o cliente mostra o ícone `SpdUp` e a linha do tempo usa o bônus; some no `Expire` do fim do 1º turno.

- **Bônus do dono na Torre** (07/11/2026): a subida da Torre montava o time sem a árvore de skills nem o `DevCombat`. Agora todo time do jogador passa por `BattleService:ApplyOwnerBonuses` (TeamSpecs, Arena, Chefão e andares da Torre).

#### Chefes solo e checkpoints (07/11/2026, pedido do usuário)
- **Chefe de andar luta sozinho**, maior (`BossMinScale` 2), com os **stats de 3 brainrots somados**: desde 10/11/2026 (pedido do usuário) Vida, Ataque e Velocidade × 3 (`TowerConfig.BossMultipliers`, iguais para Defensivo e Ofensivo). Antes era Vida × Ataque 9x com a Velocidade igual (a Vaca Saturno ficava com 72 de Velocidade). A base é ele como inimigo comum do andar (talento da faixa, não mais `Boss.Talent`).
- **Checkpoints grátis**: "🚩 COMEÇAR DO ANDAR N (checkpoint)" = o andar depois do último chefe vencido (`TowerRules.checkpoint(TowerMaxFloor)`); não há mais continuar pago (`continuePrice` saiu).

#### Tempo dos avisos e do revide (07/11/2026)
- "Fulano derrotou o chefe" sai quando a luta acaba de passar na tela de quem lutou: o cliente manda `BattleShown` no fim dos eventos e o servidor roda o que estava em `BattleService:AfterShown` (garantia: duração da luta + folga, ou o `BattleClosed`). Antes era um `task.delay` da duração calculada e saía cedo.
- Revide de quem esquiva (contra-ataque e o do Cappuccino): na tela, o golpe sai junto com a esquiva (o `strikeEvent` do golpe esquivado já toca os eventos "Counter" seguintes e os marca `Shown`; sem o pulinho para trás).
- Revide na esquiva: o golpe sai **parado** (`Stationary`), sem andar até o alvo: só a animação de ataque e o dano.
- **Explosão do Tung** (07/11/2026, sprite sheet do usuário `assets/fx/Explosion.png`, 8 quadros de 70 px): no golpe final da habilidade, `Client/UI/SpriteBurst` toca a explosão em 400 ms (50 ms por quadro, pixels nítidos, `AlwaysOnTop` por cima dos brainrots; começa `LeadFrames` = 2 quadros antes da pancada para o clarão cair nela; na briga começa direto no clarão) no alvo (luta) ou em volta do Tung (briga). Config `BattleFxConfig.Explosion` (`Image` = id depois de subir).

#### Coreografia das habilidades (07/11/2026, pedido do usuário)
- **Chefe vencido**: Vida cheia em todos do time, até em quem tinha caído (`TowerConfig.HealPerBoss` 1, `ReviveOnBoss`).
- **Golpe extra (ex.: Bobrito)**: `comboContinues` também vale para o "Extra" dele: bate de novo de onde está e só depois volta (o `lunge` aceita `hold`).
- **Rajada do Bobrito** (04/12/2026, pedido do usuário): a animação de ataque toca em toda bala; quem cai no meio da rajada não trava os tiros (sem a espera da queda) e a fila só anda depois da última bala (`Ui.burstGoesOn`/`Ui.flushBurst` no `BattleController`). A bala vai em velocidade constante até a frente do corpo do alvo e o dano (barra, piscada, "hurt") sai na chegada, sem os 0,12 s dos outros golpes. Depois da última bala a luta espera `BattleFxConfig.Burst.EndHold` (0,45 s) antes do próximo agir (05/12/2026).
- **Revide**: quem errou o golpe fica parado lá na frente (melee: não chama o `meleeRecover`; lunge com `hold`) até levar o revide, que agora roda em sequência (não em paralelo); depois volta.
- **Espinhos valem para todo golpe**, até contra-ataque e revide (no motor e na briga); continuam sem laço (o dano devolvido é direto) e sem esquiva.
- **Bombardiro no golpe normal** (09/11/2026): voa até o alvo em 0,2 s, para a 5 studs do centro dele (`Reach`; o nariz vai 3,6 à frente), dá o bote do "interact" e o dano sai no auge (0,2 s). O Bombardeio não usa isso: sobe, cruza por cima dos inimigos e solta a TNT (`Fx "Bombs"`, fora do corpo a corpo no `strikeEvent`). Todo brainrot novo precisa de `Attacks` em `BlockAnimConfig`; sem isso, ele anda 3,4 studs e bate de longe.
- **Explosão**: imagem pré-carregada no começo (`SpriteBurst.preload`; a 1ª vez aparecia vazia) e também na bomba do Bombardiro (`BombSize` 14, começa no clarão).
- **Espinhos com teto** (07/11/2026): devolvem no máximo a Vida que quem tem os espinhos tinha antes do golpe (100 de Vida e 400% levando 1000 devolve 100). Motor e briga.
- **Pular a luta**: quem venceu fica parado só 0,25 s (`SKIP_HOLD`; era 1 s).
- **Espera geral para respostas**: quem errou o golpe congela na pose da pancada (`BlockAnimController:Freeze`) e no lugar até o último revide acertar; depois solta e volta.
- **Revide (de novo, 07/11/2026)**: o motor manda o revide logo depois da esquiva (conferido rodando o `BattleEngine` no Studio). O atacante era solto na hora da pancada do revide, com a animação de quem revidou ainda no meio; agora fica parado até essa animação terminar (`REACTION_HOLD` 0,25 s no mínimo).
- **Explosão na 1ª vez**: além do `PreloadAsync`, uma imagem quase invisível fica sempre na tela (`SpriteCache`) para a textura já estar carregada.
- **Tung na briga** (07/11/2026): as 3 pancadas no ritmo das animações de verdade (`Shared/Brainrot/ComboTiming`: a pancada n acerta no começo da animação n + Hit; Tung: 0, 0,6 s e 1,4 s depois da 1ª; antes 0,3 s e uma cortava a outra). O cliente toca as 3 animações inteiras em sequência a partir da 1ª e solta os efeitos na hora em que cada animação acerta. Conferido no Play (Piñata).
- **Explosão no chão, embaixo do meio do alvo** (pedido do usuário, 07/11/2026; antes era o meio do corpo): na luta, o fundo da caixa do modelo do alvo no meio dela; na briga o servidor manda `at` no `BrawlSkill` = posição do brainrot inimigo (no chão) ou o chão embaixo do burro da piñata (`ctx.bagGround()` = `bag.Position`). O anel e o "TUNG!" também saem daí.
- **Números de dano na piñata**: `ctx.fx("PinataHit", { Amount, Key, At })` → `BrawlController.damageNumber` (na frente de tudo; cada brainrot tem o seu lugar fixo em volta do burro, 8 lugares).
- **Conta do dano** (nova em 08/11/2026, pedido do usuário): dano = Ataque × sorteio (0,8–1) × crítico (1,5 em 10% dos golpes, ou o da passiva) × multiplicador da habilidade × redução do alvo. 100 de Ataque = 80 a 100 por golpe, 120 a 150 no crítico. A Vida de todas as espécies subiu 8x para compensar (Tung: 300 de Ataque, 1600 de Vida). O `DamageScale` (0,106) saiu. Dano médio 8,5x maior contra Vida 8x maior: as lutas ficam cerca de 6% mais curtas. A Piñata usa o mesmo sorteio (`GoalDamage` foi de 85000 para 76500, mesmo ritmo de marcos). A explosão do escudo do Músculo de Frappé (0,5x o Ataque) nunca passou pela escala antiga, então agora vale o que o texto diz: meio golpe, em vez de quase 5 golpes. A briga do Octógono não usa Ataque nem a Vida das espécies: não mudou.
- **Tremor de quem apanha** (07/11/2026): `shake` treme em volta da posição ATUAL (antes era a de origem, e quem levava o revide lá na frente voltava para a base num pulo).

- **Torre só com 3 brainrots** (ver [Tutorial](metas.md)) (12/11/2026, pedido do usuário; `TutorialConfig.Tower`, `Tutorial.towerUnlocked`): o botão "Torre" só aparece depois do tutorial E com 3 brainrots. Antes disso, uma barreira invisível em volta da Torre (`GameConfig.TowerBarrier`, medida nas peças de `Map/Tower`; mesmo `Client/TutorialBarrierController` do Coliseu) mostra "Você precisa ter 3 brainrots para liberar a Torre!" e o teleporte da Torre recusa no servidor. Liberou: o botão aparece com a bolinha vermelha (borda preta), que some ao clicar nele ou chegar a 50 studs do meio da Torre (`data.Tutorial.TowerSeen`, `TutorialService:MarkTowerSeen`).

#### Cargas das habilidades (30/11/2026, pedido do usuário)
Todo brainrot cuja habilidade carrega batendo ou apanhando mostra **bolinhas embaixo da barra de vida** (as da Mordida
Suculenta do Glorbo, `Client/UI/ChargePips`), na luta por turnos (Torre, Chefão, PvP Solo, Duelo) e na Arena. O texto da
habilidade fala em cargas do mesmo jeito: "Começa o combate com N cargas." (só quem começa cheio) / "Ao atacar, recebe
uma carga." / "Com N cargas, o seu próximo ataque será ...". Só a tela e o texto mudaram: as habilidades saem nos mesmos
ataques de antes.

| Brainrot | Habilidade | Ganha carga | Começa | Cheio com |
|---|---|---|---|---|
| Ta Ta Ta Sahur | Apito | atacando | 4 | 4 |
| Orcalero Orcala | Onda | atacando | 2 | 2 |
| Burbaloni | Casca de Coco | atacando ou apanhando | 0 | 2 (a próxima entra no coco) |
| Bobrito Bandito | Rajada | atacando | 0 | 2 |
| Glorbo | Mordida Suculenta | apanhando | 0 | 3 |
| Trulimero | Nadadeiras (cura) | atacando | 0 | 2 |
| Prr Prr Aquapim | Bolha | apanhando | 4 | 4 |
| Morangofanto | Esmagão | apanhando | 0 | 3 |
| Lirilì Larilà | Za Warudo | atacando | 4 | 4 |
| Boneca Ambalabu | Pneu | atacando | 3 | 3 |
| Chimpanzini | Pulo na Cabeça | atacando | 0 | 2 |
| Ballerina | Pirueta | levando dano | 0 | 1 |
| Frigo Camelo | escudo a cada 3 | atacando | 0 | 2 |
| Tung Tung Tung Sahur | 3 pancadas | atacando | 0 | 2 |
| Bombardiro | NUKE | atacando | 3 | 3 |

Ficaram de fora (não carregam): Garamararam (alterna cura e golpe forte), Spioniro (só o 1º golpe), Blueberrini (só o 1º
golpe levado), Cappuccino (esquiva que volta no crítico), Odin (Ataque sobe por turno), Pot Hotspot (marcas de Vida).

- Regras: `Shared/Brainrot/ChargeRules` (`info(efeitos)` → Kind `Hit`/`Hurt`/`Shell`/`Dealt`/`Period`, `Need`, `Start`;
  `periodCount`). "A cada N ataques" com a habilidade no 1º = começa cheio com N − 1; habilidade no N-ésimo = começa
  vazio com N − 1. Só a habilidade da espécie (efeito com `Name` = artefato e `Silent` = árvore ficam de fora).
- Motor (`BattleEngine`): `chargeInfo`/`chargeCount`/`syncCharge`. Evento `Charges` no começo e quando muda sem golpe; no
  golpe vão `Charge` (de quem levou) e `AttackerCharge` (de quem bateu; 0 = gastou, com `ChargeSpent` junto), para
  acender/apagar na pancada. Habilidade de "a cada N" saindo = `Charges` 0 já no começo dela. `act` virou
  `actInner` + cargas de quem bateu no 1º golpe.
- **Apanhando: uma carga por turno do oponente** (30/11/2026, pedido do usuário): Glorbo, Aquapim e o lado "levou" do
  Burbaloni ganham carga com ataque básico OU habilidade (NUKE, Za Warudo, napalm, rajada e a bolha do Aquapim, que não é
  golpe e agora conta), mas no máximo uma por turno de quem bate: rajada do Bobrito, pancadas do Tung e golpes do Za
  Warudo dão uma só. Motor: `chargeHit(state, unit)` com `ChargeTurn` e `shellCount(..., taken)` com `ShellTakenTurn`
  (`state.turns`, que conta cada turno também na Arena); bolha em `castBubble`. Ballerina já era uma carga só.
- Texto: `{charges}` e `{chargesStart}` no `PassiveText`.
- Conferir: `lune run tools/battlesim/charges_check` (todas sobem de uma em uma e só zeram cheias, turnos e Arena).

#### Torre por dificuldades (13/11/2026, pedido do usuário; substitui a Torre infinita)
- Sete dificuldades de 30 andares (`TowerConfig.Stages`): **Novato** 1–30, **Fácil** 31–60, **Médio** 61–90, **Difícil** 91–120, **Muito difícil** 121–150, **Pesadelo** 151–180 e **Inferno** 181–210 (24/11/2026, só aparece depois do Pesadelo; ver abaixo). Cada uma é uma subida: começa no 1º andar dela (`TowerStart`(dificuldade)) e sobe sozinho com a Vida que sobrou (+15% por andar desde 02/12/2026, `HealPerFloor`). Caiu: recomeça do 1º andar dela. Sem checkpoint e sem "continuar" (o remote `TowerContinue` saiu).
- **Mini chefes** nos andares 10 e 20 de cada dificuldade e o **chefe** no 30 (`TowerConfig.bossOf`): lutam sozinhos, mini chefe com stats × 2 (`MiniBossMultipliers`) e chefe × 3 (`BossMultipliers`); aparecem com 250% e 400% de tamanho (`MiniBossSize`/`BossSize`, só o visual, como um brainrot desse tamanho na luta). **Sem multiplicador escondido, com tamanho de verdade** (20/11/2026, pedido do usuário): saíram `StatScale`, a rampa até o chefe (`RampFrom`/`RampTop`/`MiniBossRampOver`), o +25% de Poder (`PowerBonus`) e o `FloorStatBonus`. O Poder de cada andar ficou guardado em `Config/TowerPower` (a força de antes; balancear = mudar esses números). Inimigos comuns chegam nele só com **raridade** (escada `EnemyRarities` por dificuldade: Novato/Fácil Comum→Raro, Médio Incomum→Lendário, Difícil Raro→Mítico, Muito difícil Épico→Prismático, Pesadelo Lendário→Prismático; sobe um inimigo por vez, o da frente primeiro) e **tamanho** 0–400% (vale nos stats como num brainrot de jogador; o menor que chega no Poder, igual no andar). Mini chefe 250% e chefe 400% com tamanho de verdade e os stats multiplicados até o Poder do andar (único multiplicador). Fica tudo a ±1% da força de antes, menos o fim do Pesadelo (172–179: 3 Prismáticos mais fortes, 3★, 400% e ainda 2–18% de Poder abaixo). Conferir: `lune run tools/battlesim/tower_check`. **Mini chefe vencido cura 40% da Vida máxima** de quem está de pé (`MiniBossHeal`).
- **Poder necessário** (tela da Torre; era "recomendado"): Poder do chefe do andar 30 da dificuldade × `TowerConfig.RecommendedPower` (1 = só o Poder do chefe desde 14/11/2026; era 1,5 e antes 3x).
- **Raridades por dificuldade** (13/11/2026, pedido do usuário: tinha Brr Brr Patapim no Novato): `Stages[n].EnemyRarities` e `BossRarity`. Novato e Fácil: inimigos Comum/Incomum, chefes Raros; Médio: Incomum/Raro, chefes Épicos; Difícil: Raro/Épico, chefes Lendários; Muito difícil: Épico/Lendário, chefes Míticos; Pesadelo: Lendário/Mítico, chefes Prismáticos. Andares comuns sorteados (sempre iguais por andar, `generate`): a chance da raridade de cima vai de 0 no 1º andar a `HigherRarityShare` (70%) antes do chefe. A tabela fixa `Floors` (1–60) e o `Endless` saíram.
- Chefes (desde 24/11/2026; ver "Chefes ×3 / ×4"): Novato = Orangutini, Ballerino e **Cocofanto** (antes Cocofanto, Giraffa e Dom Bobrito; Burbaloni até 19/11/2026, quando virou Mítico); Fácil = Il Cacto, Bananita e **Rhino**; Médio = Trulimero, Giraffa e **Vaca Saturno** (Glorbo até 24/11/2026); Difícil = Trippi Troppi, Odin e **Chimpanzini** (14/11/2026: o Odin virou Lendário e trocou de dificuldade); Muito difícil = Frigo, Lirilì e **Ballerina** (13/11/2026: o Lirilì virou Mítico e saiu do Difícil; a Boneca saiu da Torre); Pesadelo = Bombardiro, Patapim e **Tung** (antes de 13/11 o Novato era Bobrini, Ballerino e Orangutini, o da foto do usuário).
- **Chefe vencido = dificuldade completa** (`data.TowerStages`): libera a próxima e, na 1ª vez, paga a recompensa dela (`Stages[n].Reward`): **+15% em tudo o que os eventos pagam** (13/11/2026; era 25%) (`TowerConfig.EventBonusPerStage`; `Server/Events/Reward.bonus` no `Reward.pay`, no `byTopLevel` e nas partes do Cofre do Arena, Frigo Dourado, Rei da Colina, Patapim e Piñata), diamantes (100, 300, 800, 2K, 5K, 12K) e um ovo de prêmio (Raro, Épico, Lendário, Mítico, do Mestre, do Mestre: o Pesadelo deu o Prismático até 27/11/2026, pedido do usuário); o Pesadelo ainda dá o título "Conquistador da Torre".
- **Aura por inimigo derrotado** (vale na Torre e no Chefão; PvP e Arena não): quando um inimigo de nível X cai, cada brainrot do time que lutou ganha `killAuraShare(X)` do XP para ir do nível X ao X+1 (`BrainrotStats.xpCurve`, sem o teto do 200): 35,28% no nível 1, 23,52% no 50, 15,68% no 100, 9,8% no 150 e 1,96% no 200 (13/11/2026: tudo 30% menor, depois mais 20% e mais 30%; era 90/60/40/25/5%), em linha reta entre eles. Mini chefe vale 3x, chefe 6x (`MiniBossAura`/`BossAura`). **Nível alto dá menos** (24/11/2026, pedido do usuário; `TowerConfig.HighLevelAura`, `highLevelAuraShare`): inimigo do nível 60 em diante dá 25% a menos; do 40 ao 60 o corte cresce em linha reta (0% → 25%), para nenhum nível antes do 60 dar mais que o 60. **Mais um terço a menos do nível 50 em diante** (26/11/2026, pedido do usuário; `TowerConfig.LevelAuraCut`, em cima do corte de cima; rampa do 29 ao 50, para nenhum nível dar mais Aura que um acima dele) (27/11/2026, pedido do usuário: inimigo de nível maior dá SEMPRE mais Aura; pontos novos 175 = 8,11% e 200 = 6,72% (era só o 200 com 1,96%, e a Aura caía do 150 em diante); inimigos comuns para subir um nível: 100 → 15, 150 → 24, 175 → 29, 200 → 35; conferido nível a nível do 1 ao 200). Ex.: nível 50 25,2K → 22,1K, 60 36,5K → 27,4K, 100 88,8K → 66,6K, 150 146K → 109K, 200 57,8K → 43,4K. Brainrot com 15 a 39 níveis a menos que o inimigo que caiu ganha só 30%, com 40 ou mais a menos 8% (`TowerConfig.AuraLevelGap`, `TowerRules.auraGapShare`, 13/11/2026; eram 50% e 10% até 24/11/2026); o "+N" em cima do inimigo e o total são os do brainrot que mais ganhou. Vale mesmo se o time perder depois (`TowerService` `grantKillAura`, com o "Treino puxado"). Na luta, "+N ✨ Aura" sobe de quem caiu (`BattleController` `auraPopup`, contexto `KillAura`). A Aura fixa por andar (`auraFor`) saiu.
- Tela (`TowerController`, desenho do usuário): abas "🗼 Torre" e "👑 Chefão", "Recorde: andar N". Grade 3 × 2 com o nome da dificuldade em cima (verde, vermelho, magenta; **Pesadelo** com a letra em degradê de preto e vermelho correndo, como o arco-íris do Prismático), o quadro com a foto 3D do chefe e "NV. 1-30" embaixo. Bloqueada: fundo cinza, a silhueta do chefe e o **cadeado do usuário** (`Theme.HudIcons.Lock`) por cima. Mouse em cima: balão com a recompensa da 1ª vez (`HoverTip` aceita texto por função; a tela do balão subiu para DisplayOrder 37). Clicar escolhe; à direita o texto da dificuldade (mini chefes, chefe, Aura, cura, Poder) e o botão "⚔️ SUBIR: NOVATO" ("Monte seu time primeiro" sem time). Completa: ✅ no canto.
- Luta: título "⚔️ MINI CHEFE · ANDAR N" / "👑 CHEFE · ANDAR N"; vencer o chefe mostra a faixa "DIFICULDADE COMPLETA!" com a recompensa e volta para a tela (não chama o `TowerNext`).
- Ajustes da tela (13/11/2026, pedido do usuário): o balão do mouse (`HoverTip`) cresce em altura com várias linhas (antes o fundo ficava com uma linha só); o "PESADELO" tem o degradê correndo de cima para baixo, 2x mais rápido; o chefe atrás do cadeado é a foto normal escurecida pela cor da imagem (`ImageColor3`), porque o modo Silhouette pintava peças invisíveis e virava um quadrado preto.
- Lado direito refeito pelo desenho do usuário (13/11/2026, mais limpo): título da dificuldade na cor dela; "⚔️ Mini chefes" e "👑 Chefe" centrados, cada um com "Andar N" em vermelho e o nome embaixo (`bossList`); as regras (Aura, cura de 40%, recomeça, Poder) juntas embaixo, em letra menor (`notesLabel`). O resultado da última subida aparece no lugar das regras até escolher uma dificuldade. Cadeado refeito em 13/11/2026 com a transparência (o PNG antigo tinha fundo preto, o quadrado preto atrás do cadeado).
- Balão da recompensa (13/11/2026): título "Recompensa por completar pela 1ª vez:" centrado e as recompensas em tópicos embaixo ("+15% de recompensas nos eventos"...), seguindo o mouse (`HoverTip.attachMouse`, vira para o outro lado se não couber). "PESADELO": o degradê é refeito a cada quadro (antes, nas pontas do Offset, a letra ficava toda preta).
- "PESADELO" (13/11/2026): degradê na diagonal (45°), metade da velocidade. Ovos de prêmio da Torre (Raro, Épico, Lendário, Mítico, do Mestre, Prismático): 90% da raridade deles, 8% da seguinte e 2% da outra; Mítico/Mestre 90% + 10% Prismático; Prismático só Prismático (\`EggConfig.prizeRarityShares\`, usado no \`EggService\` e na mochila). Saiu o "garantido" do nome.

#### Habilidades mudadas em 13/11/2026 (pedido do usuário)
- **Orcalero (Onda):** `ExtraAttack` com `Every = 3`: garantida no 1º ataque e a cada 3 (1º, 4º, 7º...), 0.5x em todos (era 1x). `Every` vale no motor e na briga (`extraFires`).
- **Habilidades crescem com as estrelas** (`Shared/Brainrot/PassivePower`, `CombatConfig.PassiveStarBonus`): +50% por estrela, somando (1★ 1,5x, 2★ 2x, 3★ 2,5x). Crescem chances (até 100%), dano (Multiplier, FinalMultiplier, CounterPercent, BreakDamage, NextAttackBonus, Vulnerable), cura do padrão e o Percent de redução de dano (até 90%), espinhos, roubo de vida, escudos, curas, queimadura e Revive. Bloqueio por chance (Bombicus): só a chance cresce. Lentidão/enfraquecimento, SpeedBonus e fúria só crescem se a habilidade não tiver mais nada que cresça (La Vaca, Odin, Tracotucotulu). Ta Ta Ta Sahur não tem número que cresça (texto refeito: "No 1º ataque e depois a cada 5..."). A mochila só escreve "(+X% pelas estrelas)" quando os números crescem (`growsWithStars`). Só a passiva da espécie; árvore e artefatos não. Vale no motor (Torre, Chefão, Arena), na briga e no texto/"i" da mochila.
- **Pot Hotspot (Sem Sinal):** efeito novo `LowHpRush` com melhoria própria por estrela (`StarThresholds`): marcas de Vida 0★ 50%, 1★ 33/66%, 2★ 25/50/75%, 3★ 20/40/60/80%, cada uma 1 vez por luta (um golpe que passa duas dá um turno só; na briga a marca volta depois de curar; `PassivePower.crossThresholds`): a Vida cai abaixo de uma marca → o próximo turno é dele (`pickNext` pega quem tem `Rush`; se foi no próprio turno, joga de novo). Na Arena e na briga o tempo do ataque recomeça do zero (ataca na hora). Evento `Rush` ("📶 TURNO EXTRA!"). A esquiva com revide saiu.
- **Ballerina Cappuccina (Pirueta):** efeito novo `HurtCharge` (Multiplier 2): levou dano (golpe, espinhos, escudo estourado, queimadura) → o próximo ataque principal dá 2x, e o crítico multiplica por cima (2x × crítico). Evento `Charge` ("💢 PRÓXIMO 2x!"). A esquiva saiu. Visual (13/11/2026, modelo do usuário): a xícara cheia só aparece com a carga (toca o "parry"); o motor manda `Discharge` quando ela é gasta. Ver Modelos do Blockbench.
- **Bombicus (Escudo Romano):** o "i" da mochila não soma mais o bloqueio por chance na "Redução de dano" (só redução que vale sempre).
- **Tralalero (Surfe):** chance 35% (era 30%).
- **Chimpanzini (Pulo na Cabeça):** a cada 3º ataque, 3 pulos no mesmo alvo com 0.75x cada (`AttackPattern`, como o Tung). A casca de banana (Trap 20%) saiu.
- **Turno de habilidade** (15/11/2026, pedido do usuário): habilidade de "1º ataque e a cada N" é o ATAQUE daquele turno, no lugar do golpe normal (antes batia e depois soltava). Vale para o Za Warudo (Lirilì: 1º, 6º, 11º), a onda do Orcalero (`ExtraAttack` com `Every`: 1º, 4º, 7º) e a NUKE do Bombardiro (1º, 5º, 9º; saiu do `firstTurnSkills`). Motor: bloco no começo do `act` (`timeStop`/`everyExtra`/`nukeAgain`), briga: `zaWarudo`/`everyExtra` no `BrawlSkills.attack`/`bagAttack`. O `AttackPattern` (Tung, Boneca, Glorbo...) já era assim. Carga da Pirueta e bônus guardado ficam para o próximo golpe normal.
- **Bombardiro (NUKE):** efeito novo `OpeningStrike` (3x em TODOS os inimigos da luta no começo e de novo a cada 4 ataques do Bombardiro, `Every` 4 desde 13/11/2026; na Arena, de todos os times). O bombardeio por turno saiu. Na tela, todos levam o dano JUNTOS na explosão (13/11/2026, pedido do usuário): `bombBlastContinues` no `BattleController` não espera entre os alvos nem nos eventos do meio (morte, espinhos); na Arena já era assim.
- **Glorbo: cargas** (28/11/2026, pedido do usuário; vale por cima do "a cada 3 ataques" da linha de baixo): efeito `HitCharge` `{ Need = 3, Step = { Multiplier = 0.75, StunTurns = 1, Grab = true } }`. Todo golpe que ele leva e acerta (básico, habilidade, área, contra-ataque; esquivado não) dá uma carga, até 3 (`chargeHit` no `strike`). Com 3, o próximo ataque dele é o `Step` no lugar do básico e gasta as 3 (`chargedStep` no `act`). Evento `Charges` (`Charges` 0, `Max`) só no `startBattle` (pílulas vazias); o resto vai NO PRÓPRIO GOLPE para a tela acender/apagar na hora da pancada (28/11/2026, pedido do usuário: em evento separado aparecia depois da animação inteira): `Charge` = cargas de quem levou depois do golpe, `ChargeSpent` = o Attack da mordida (apaga as de quem bateu, acertando ou esquivado); tela da Torre pelo `setBars` do alvo (`Ui.applyCharges`, também na esquiva), Arena no `strikeHit` → pílulas logo ABAIXO da barra de vida (`Client/UI/ChargePips`: cheia azul, vazia branca, contorno escuro; desenho do usuário; desde 28/11/2026, pedido do usuário: em cima do nome batiam nos ícones de buff/debuff; ficam dentro da plaquinha, na sobra embaixo da Frame `Bar`, então andam com ela e os ícones de status não mudam) no `BattleController` e no `ArenaBattleController`. Quase sozinho (28/11/2026, pedido do usuário): aliados vivos contados NA HORA DA MORDIDA; com até `SoloFinish` (1), depois dos aliados ele solta (evento `LetGo`: volta a olhar para a frente no lugar dele, o alvo fica onde estava), dá um ataque básico (`strike` simples com `Basic`; anda até o alvo e bate como sempre) e só no `Release` o alvo volta andando (`grab` no `BattleEngine`; tela: `Grab.waitAllies` espera também o golpe dele pelo `letGo`, `comboContinues` para no `Release`). Briga do Coliseu: mesmas cargas no `BrawlSkills`, sem as pílulas. Conferir com `lune run tools/battlesim/glorbo_check`.
- **Glorbo (Mordida Suculenta, 13/11/2026, pedido do usuário; era roubo de vida de 25%):** (velho desde 28/11/2026) a cada 3 ataques (`AttackPattern` com `Repeat`, passo 3 = `{ Multiplier = 0.75, StunTurns = 1, Grab = true }`) morde com 0,75x o dano (cresce com as estrelas), atordoa 1 turno e, se acertou e o alvo ficou de pé, agarra: eventos `Grab` → o **ataque normal do turno** de cada aliado vivo no alvo (`act` inteiro: conta para o padrão de ataques e solta as habilidades, ex.: o 3º golpe do Tung; `state.grabbed` faz o `targetOf` mirar nele enquanto estiver de pé; se ele cair, o resto do ataque vai para o próximo inimigo; mordida dentro de mordida só atordoa; 13/11/2026, pedido do usuário: antes era uma pancada simples) → `Release` (`BattleEngine` `grab`). Só na luta por turnos (Torre, Chefão, PvP); na Arena (tempo real) e na briga do Coliseu fica só o golpe e o atordoamento (`ArenaDescription`). Na tela (`BattleController`, refeita em 13/11/2026 a pedido do usuário): a mordida anda até o alvo e fica lá (`comboContinues` vê o `Grab`) → "💫" → "🐊 AGARRADO!" e o Glorbo volta andando para o PRÓPRIO lugar arrastando o alvo na boca (a cada quadro; `GRAB_DRAG_SPEED`), virando para a câmera e um pouco para o lado dos inimigos (`GRAB_HOLD_DIR_X`); o alvo fica na boca (`GRAB_MOUTH` × escala + largura extra dele; o `home` do alvo aponta para a boca e o de verdade fica em `grabHome`) → os aliados se viram para ele (`grabScene.turned`) → cada aliado faz o ataque dele lá (anda até a boca, habilidades) → no `Release` o Glorbo espera todos voltarem para o lugar e acabarem onda/pneu/Za Warudo (até `GRAB_WAIT_LIMIT`), os aliados e o Glorbo se viram de volta, o alvo sai da boca e volta ANDANDO sozinho para o lugar dele (`GRAB_WALK_SPEED`) e só então vem o próximo turno. `Grab`/`Release` marcam o próprio tempo na tela (`event.Shown`); `CombatConfig.EventTime.Grab/Release` (1,4/1,8) é só a conta da duração no servidor. A bomba do Bombardiro não conta o alvo na boca para achar o meio dos inimigos. Como mini chefe da Torre (sozinho) só puxa e solta.
- **Patapim (Raízes Fundas):** -10% de dano recebido no 0★ (15/20/25% com 1/2/3★; era 20/30/40/50% até 16/12/2026, pedido do usuário), quem bate nele com ataque básico fica 25% mais lento por 1 turno (efeito `RetaliateDebuff`, novo no `BattleEngine` e no `BrawlSkills`: só golpe com `Basic`, ou seja, sem passo de habilidade; 14/11/2026, pedido do usuário; antes a lentidão era dele atacando). A cura por turno saiu; o prender quem bate nele (Trap 25%) saiu em 14/11/2026, pedido do usuário.
- **Briga do Coliseu (Patapim, Piñata):** as habilidades de início (escudo, escudo do time, Arrancada, NUKE) valem ao chegar e de novo a cada `BrawlConfig.Skills.RestartSeconds` (10 s); o escudo não acumula (volta a pelo menos o valor). O relógio é por brainrot e não recomeça ao tirar e pôr no time (`BrawlSkills` `lastStart`, 18/11/2026): entrar antes dos 10 s só continua a contagem. Trocar de time lá dentro solta a dos brainrots que entraram (se o relógio de cada um deixar), mesmo sem ter saído do Coliseu; a bolha de chegada continua só para quem ficou fora. NUKE na Piñata/Patapim = golpe 3x no alvo (`hitBag`).
- Na Arena, perder o turno = 2,5 s parado (`TurnSeconds`; era 6, depois 4).
- **Golpe final do Tung** (13/11/2026, pedido do usuário): sem a explosão em sprite (e sem as lascas); na pancada sai uma **onda de choque** no chão (`BattleFx.shockwave`, `BattleFxConfig.Shockwave`): clarão branco, 2 anéis (laranja e branco), parede de poeira de 18 placas correndo para fora e pedrinhas em arco. Na luta por turnos (alcance 11, com o tremor da câmera de antes), na Arena e na briga do Coliseu (alcance 9).
- **Za Warudo do Lirilì** (13/11/2026, pedido do usuário): no 1º ataque e depois a cada 5 (1º, 6º, 11º...; era a cada 4; `First`, `timeStopFires`; os golpes da habilidade não contam) para o tempo e dá 4 golpes de 0.5x (0,5 s depois do grito, um a cada 0,2 s desde 14/12/2026, era 0,25) em TODOS os inimigos (`AllTargets`; na Arena, todos os times; na briga, todo brainrot inimigo no Coliseu). Cada golpe acerta todos juntos (`All` + `FxFirst` no motor); na tela cada faca voa para o próprio alvo (`knifeTargets` no `BattleFx`).
- **"EM COMBATE" no peito** (13/11/2026, pedido do usuário): quem está lutando na Torre ou no Chefão mostra o texto vermelho no meio do peito para todos. Atributo `InCombat` no Player, posto pelo `BattleService:Present` e tirado 3 s depois do `BattleClosed` (entre andares não pisca) ou no prazo da luta; desenho no `Client/CombatTagController`; números em `GameConfig.CombatTag`.
- **Za Warudo do Lirilì no ritmo novo** (13/11/2026, pedido do usuário): o tempo para; 0,5 s depois todos os alvos levam um golpe a cada 0,25 s, 4 golpes, e acaba (1,5 s no total). Cada golpe mostra o dano NA HORA, com uma faca entrando no alvo (`BattleFx.frozenHit`; antes o dano ficava guardado até o tempo voltar). Torre/Chefão/PvP: `CombatConfig.EventTime.TimeStop` 0,5, `TimeStopHit` 0,25, `TimeResume` 0. Arena: `ArenaBattleConfig.TimeStop` 0,5/0,25/0,25. Briga do Coliseu (Patapim, Piñata): `CombatConfig.TimeStopHits` (golpes com `task.delay`), tela cinza 1,5 s. **25/11/2026:** depois de 0,25 s em 24/11, o 1º golpe voltou a 0,5 s (`EventTime.TimeStop`, `TimeStopHits.Delay`, `ArenaBattleConfig.TimeStop.Intro`).
- **Sem ataque básico no Za Warudo** (15/11/2026, pedido do usuário): só o "za_warudo" toca até a habilidade acabar. Luta por turnos: golpe esquivado com o tempo parado só mostra "ESQUIVOU!" (antes andava e tocava o "attack"; o revide vem como golpe próprio). Arena: golpes com `StopAt` não ganham windup. Briga: `timeStopUntil` no `BrawlController` pula o `playAttack`.

#### Rampa até o chefe e estrelas por dificuldade (13/11/2026, pedido do usuário)
- Problema: no Muito difícil o andar 149 tinha ~142K de Poder e a Ballerina ~620K (4,4x; com 200K o usuário subia fácil até ela). Parte era estrela: o andar 150 era o único com 3★ (regra global 50/100/150).
- **Estrelas por dificuldade** (`Stages[n].Stars = { Base, Top, From }`, `TowerRules.starsFor(andar, índice, quantos)`): Base nos andares comuns e nos mini chefes, Top no chefe. Com `From` (15), do andar 15 da dificuldade em diante uma parte dos inimigos comuns ganha Top, de trás para a frente da fila, até todos no andar 29. Novato 0/0, Fácil 0→1, Médio 1/1, Difícil 1→2, Muito difícil 2→3, Pesadelo 3/3. Saiu o `StarFloors`.
- **Rampa** (`TowerConfig.RampFrom` 17, `RampTop` 0,6, `MiniBossRampOver` 1,25; `TowerRules.rampFactor`): do andar 17 ao 29 da dificuldade, o Poder do andar sobe em curva geométrica do Poder do andar 16 até 60% do Poder do chefe; o mini chefe do andar 20 fica com pelo menos 125% da rampa ali. Multiplica os 3 stats por (Poder desejado ÷ Poder do andar)^(2/3) (Poder = √(V×A×Vel)). Só aumenta, nunca enfraquece. O chefe e o "Poder necessário" não mudaram.
- Conta estimada (média por raridade nos andares comuns): Muito difícil 16: 110K → 17: 133K → 21: 176K → 25: 256K → 29: 372K → chefe 620K (1,7x em vez de 4,4x). Difícil 16: 42K → 29: 133K → chefe 222K. Pesadelo 16: 322K → 29: 844K → chefe 1,4M.

- Números flutuantes de dano (13/11/2026, pedido do usuário): lugar e ângulo sorteados (até 10° para cada lado, cada número pelo menos 6° diferente do anterior, 3,5 studs de faixa de lado desde 14/11/2026 (era 15° e 2,4; 20° e 5 ficou demais); deriva de lado ao subir) na luta, na Arena e no Coliseu, por `Theme.DamagePopup` + `Theme.popupScatter`/`popupDrift`. Na luta da Torre/Chefão/PvP (`BattleController`) saem mais baixo (0,8 stud acima da cabeça, sobem 1,6; eram 2,2 e 2,4) e duram 30% a mais (1,24 s).
- Balão de stats da luta (mouse em cima do brainrot, 13/11/2026): mostra o tamanho ("📏 Gigante 250%") ao lado do nome. O servidor manda `Size` em cada unidade (`SpecFromBrainrot`, inimigos da Torre pelo `TowerRules`, Chefão = `Size` da dificuldade no `TowerBossConfig`); robôs da Arena sem tamanho não mostram.
- 14/11/2026 (pedido do usuário; refeito no mesmo dia: "não queria que aumentasse o último andar, só que escalasse menos abrupto"): `TowerConfig.Stages[n].StatScale` multiplica Vida/Ataque/Velocidade dos inimigos no 1º andar da dificuldade e cai em linha reta até 1 no chefe (`TowerRules` rawEnemies), e `Stages[n].RampFrom = 2` faz a rampa até o chefe começar no 2º andar: o Poder sobe em curva do 1º andar até o 29 sem descer no meio. Médio 1,55: 1º andar ~30K (era ~15,6K), sobe devagar (o fim antigo era só um pouco acima); Difícil 1,4: 1º andar ~50K (era ~30,2K). Andar 29, mini chefe do 20 e chefe iguais a antes. Contas pela média das espécies (o sorteio real muda um pouco).
- 14/11/2026 (pedido do usuário: "o chão do Muito difícil e do Pesadelo também"): mesma regra nas duas. Regra geral: o 1º andar de cada dificuldade fica um pouco acima do andar 29 da anterior. Muito difícil `StatScale` 1,5: 1º andar ~140K (era ~76K), andar 15 ~228K (era ~90K, descia no meio); Pesadelo 1,37: 1º andar ~400K (era ~250K), andar 15 ~580K (era ~346K). Andar 29 (~372K / ~844K) e chefes (~620K / ~1,4M) iguais.
- 14/11/2026 (pedido do usuário: "estão muito fortes, depois eu rebalanceio"): as habilidades de início de luta dos brainrots saem no **1º turno de cada um** (`BattleEngine` `firstTurnSkills`, chamado no começo do turno): escudo (Ballerino Lololo), escudo do time (Frigo Camelo), Arrancada (Tracotucotulu; não age mais primeiro, ganha a velocidade a partir do próximo turno) e NUKE do Bombardiro (depois continua a cada 4 ataques). Gravidade da Vaca Saturno continua no início. O que vem da árvore de skills (`Silent`: escudo, arrancada) continua no início. Vale na Torre, Chefão e Arena (mesmo motor); a briga do Coliseu não mudou (lá não há começo de luta). Linha do tempo do `BattleController` não prevê mais a Arrancada no começo.
- 14/11/2026 (pedido do usuário): recompensa da 1ª vez de cada dificuldade ganhou moedas fixas, sem o multiplicador (`Reward.Coins`; `TowerService` `payStage`, balão do `TowerController`): Novato 60K, Fácil 150K, Médio 500K, Difícil 2M, Muito difícil 15M, Pesadelo 50M. Quem já tinha completado não recebe de novo.
- 14/11/2026 (pedido do usuário): brainrots de jogador perto da Torre (área do desenho dele, da Torre até a estátua do avião na rua: `GameConfig.TowerFade`, caixa de 94 × 96 studs no chão) ficam com 10% de opacidade na tela de todos. `Client/UI/BrainrotOpacity.refreshZones` (chamado 4x/s pelo `BrainrotOpacityController`) junta com a opacidade das Configurações (vale a mais transparente); o fantasminha do `FollowController` usa `baseFor`.
- 25/11/2026 (pedido do usuário): a opacidade de 10% perto da Torre SAIU. Agora, na área da Torre + píer de pesca (desenho do usuário; `GameConfig.SmallTeamZones`, duas caixas no chão), o time que segue fica no tamanho 0% para todos (`FollowController` `inSmallTeamZone` → `zeroSize`). Ver [Píer de pesca](pesca.md).
- 14/11/2026 (pedido do usuário): número de dano não pisca mais em cima da barra de Vida de outro (os dois são BillboardGui por cima de tudo e o Roblox ordena pela distância): o número sai `Theme.DamagePopup.TowardCamera` (4) studs mais perto da câmera, com o tamanho compensado (`Theme.popupDepth`), na luta e na Arena. Arena: barra de Vida sempre da cor do time (sem verde → amarelo → vermelho).
- **Números de dano sempre na frente** (14/11/2026, pedido do usuário: piscavam junto com outros textos flutuantes): `Client/UI/PopupLayer.lift(billboard)` move o texto do BillboardGui para uma tela 2D própria (`DamagePopups`, DisplayOrder 61) que segue o lugar dele a cada quadro (onde o Adornee estava no `lift` + StudsOffset: desde 11/12/2026, pedido do usuário, o número fica preso no mundo e não segue o brainrot que anda; tamanho em studs pela distância); o mais novo por cima. Usado na luta (Torre/Chefão/PvP), na Arena e na briga do Coliseu (esta com `MaxDistance` 220, senão via pelas paredes de longe). Número flutuante novo que tem que ficar na frente = chamar `lift`. **Lugar reservado** (12/12/2026, pedido do usuário: números nasciam um em cima do outro e se atravessavam): `lift(billboard, top?, { Rise, Seconds })` reserva por `HOLD` 0,5 s o retângulo NA TELA onde o texto nasceu e como ele sobe (Rise/Seconds, tween Quad Out); a reserva ANDA (12/12/2026, pedido do usuário: o número de baixo ficava uma subida inteira longe do de cima): texto novo que, em algum dos `SAMPLES` momentos dos 0,5 s seguintes, bateria num de reserva viva (cada um na altura daquela hora) nasce mais acima ou abaixo (o lugar livre mais perto, passos de 1/4 da altura do texto até 1,25 altura para cima/baixo e meia/uma largura para os lados (`SIDES`, `entry.side`) desde 12/12/2026 (eram 6 alturas só na vertical: números espalhados), sem lugar = onde cobre menos; os números sobem em ritmo constante, `motion.Linear` + tween Linear, para um não alcançar o outro, o menor desvio, para cima primeiro; de lado não muda), desvio guardado em studs (`entry.lift`, para cima da câmera). Largura pelo texto (letra ≈ 0,58 da altura, emoji 1,1, ícone de crítico, giro). Sem `motion` = só o lugar de nascer. A escadinha por brainrot (`Stack`) saiu. O texto sobe pelo `StudsOffset`, nunca movendo a peça (o `lift` guarda o lugar dela). **Prioridade** (12/12/2026, pedido do usuário): `motion.Priority` = `PopupLayer.Priority` Attack 4 > Skill 3 > Item 2 > Other 1 (sem = Other); de cima para baixo nos números do mesmo golpe. Textos do mesmo quadro esperam o RenderStepped (invisíveis até lá) e acham lugar do mais importante para o menos; bateu numa reserva de prioridade maior = procura para baixo primeiro, senão para cima. Número principal do golpe: `Basic` no evento do motor (ataque básico, também nos golpes do padrão que não é especial) = Attack, senão (golpe a mais, revide, habilidade) = Skill (`Ui.hitPriority` na luta por turnos). Item = Jakalopita (`MaxHpHit`), Julgamento de Eyros (`FirstStrike`), espinhos, cura da maçã; Skill = estouro da bolha, quebra-escudo, dano da bolha; o resto (queimadura, veneno, cartas, status) = Other.
- Morte súbita (14/11/2026, pedido do usuário: no lugar de "Acabou o tempo: venceu quem tinha mais Vida"): nas lutas de 2 times (Torre, Chefão, PvP) a partir do turno 30 (somando os dois lados) o dano de todos sobe +300%, e mais +300% a cada 5 turnos (`CombatConfig.SuddenDeath`; `state.damageBonus` no `BattleEngine.run`, evento `Overtime`). A tela mostra "🔥 MORTE SÚBITA! DANO +300%" no texto grande do "LUTA!" (1,2 s, `EventTime.Overtime`) e o contador vira "Turno N · 🔥" (sem o "/60"). `MaxTurns` virou só segurança (200). Teste no Studio: dois Bobrito de 60K de Vida acabaram em nocaute no turno 58.
- Palco das lutas = topo de torre de castelo (14/11/2026, fotos de referência do usuário): `Map/BattleStage`, salvo no mapa e editável no Studio, flutuando sobre o mar a oeste da ilha (centro do chão em (-430, 80, 0); peça invisível `Origin` = PrimaryPart). Chão de pedregulho (raio 32,5), parapeito de 40 pedaços com ameias (merlões de 7 com tampa, seteiras de 3,5), mísulas de dois degraus embaixo, corpo de tijolo de pedra (Pavement → TijoloTufo) com 2 frisos, base, seteiras e porta; tapetes azul (+X, seu time) e vermelho, estandartes nos merlões de trás e 4 braseiros com fogo. No Play o `WorldService` passa o Model para o `ReplicatedStorage` (some do mundo) e o `BattleController.buildStage` põe uma cópia com o `Origin` no `STAGE_ORIGIN` (sem colisão); sem ele, o palco simples antigo. Mexer = editar as peças no Studio (manter o nome `BattleStage` e o `Origin` no centro do chão, em cima). Verificador de z-fighting: 0 faces visíveis no mesmo plano.

#### Tabela de dano e resultado que bate na tela (14/11/2026)
- Fim de uma dificuldade da Torre (completou ou o time caiu) e do Chefão: janela **DANO CAUSADO** (`Client/UI/DamageReport`) com a cabeça 3D de cada brainrot balançando (`Client/UI/BrainrotHead`: o modelo inteiro com o foco e o zoom na cabeça = peças do osso `head` e dos filhos, nunca mais perto que 26% da altura; sem esse osso, foco na parte de cima. Até 14/11/2026 mostrava só a cabeça, mas em alguns ela é pouca coisa, ex.: o lápis do Pakrahmatmamat), estrelas, nome na cor da raridade, dano contando, barra do tamanho em relação ao maior, % do total e selo MVP no 1º.
- Dano contado no servidor pelo roteiro (`Shared/Brainrot/BattleDamage`: golpes, Jakalopita, Eyros, espinhos, escudo que explode e queimadura; a queimadura agora guarda quem queimou, `By`). `TowerService` soma em `run.Damage` e manda `context.DamageReport`.
- Luta pulada: o VITÓRIA!/DERROTA... nasce pequeno, bate na tela e volta ao tamanho (`Client/UI/ResultPunch`); no meio da subida da Torre aparece um VITÓRIA! sozinho antes do próximo andar.
- Abas da tabela (14/11/2026, pedido do usuário): **Dano causado**, **Dano recebido** e **Vida curada**, em cima da janela. `BattleDamage.tally` conta as três (recebido = o dano que os inimigos deram nele, escudo incluído; curada = Vida que voltou de verdade, para quem curou: `Source` do `Heal` ou o próprio). Selo do 1º: MVP, TANQUE, CURADOR. A cura entre andares da Torre (`HealPerFloor`/`MiniBossHeal`) não conta: não é de nenhum brainrot.
- Dano recebido para na Vida + escudo que ele tinha (14/11/2026, pedido do usuário: o golpe final não conta o que passou da Vida). O `tally` segue a Vida/escudo de cada um pelo roteiro (`Units` + `Hp`/`Shield` dos eventos). O dano causado também para nisso (pedido do usuário, mesmo dia).
- PvP e Arena (evento) também mostram a tabela (14/11/2026, pedido do usuário), só do próprio time e de UMA luta: o cliente monta com `BattleDamage.report(roteiro, lado)` (lado pelo `Units[chave].Side`, que a Arena de 4 times também tem). PvP: no `ArenaController` quando a luta acaba de passar; Arena: no `ArenaBattleController` na fase `End`, só para quem lutou, com a colocação.
- Caixinha **Auto** em cima do Pular (14/11/2026, pedido do usuário): ligada, toda luta pula sozinha (na subida da Torre, todos os andares) até a tela da luta fechar; desliga sozinha no `exit`. Estado em `Ui.auto` (`BattleController`); a caixinha fica na coluna `SkipColumn`, fora do botão, para clicar mesmo com o Pular cinza.
- Troca de andar com a luta pulada 40% mais rápida (14/11/2026, pedido do usuário): era ~1,7 s (VITÓRIA! segurava 0,8 s e o 1º pedido do próximo andar era recusado pelo fôlego, +0,5 s); agora o VITÓRIA! não segura, o `climbNext` espera `CombatConfig.AutoSkipGap` (0,65 s) uma vez e pede, ~1 s no total. `ResultPunch` HOLD 0,3. Com o Auto, sem o \"LUTA!\" do começo.
- Troca de andar com a luta pulada (14/11/2026, de novo, pedido do usuário): o VITÓRIA! volta ao tempo inteiro (HOLD 0,55); o próximo andar é pedido 0,35 s depois de fechar a luta (`AutoSkipGap`, com o VITÓRIA! ainda na tela) e começa no instante em que ele some (`Ui.punchUntil`).
- Sair da subida (botão Sair) também mostra a tabela (14/11/2026, pedido do usuário): `TowerLeave` devolve `{ Report, Stage, Floor }` com a subida até ali; o `TowerController` mostra com "você saiu no andar N". Só a Torre tem Sair (Chefão, PvP e Arena não).
- **Aura (XP) 15% menor** (14/11/2026, pedido do usuário): `TowerConfig.AuraGain` 0,85 no `TowerRules.killAura`, a única fonte de XP do jogo (Torre e Chefão); vale nos números da tela também.

- **Barra do dano causado em pedaços** (14/11/2026, pedido do usuário): cada linha da aba Dano causado mostra cores por fonte (`BattleDamage.Sources`: ataque básico, habilidade, Jakalopita, Julgamento de Eyros, espinhos; `DealtBy` no `tally`, `DamageSources` na linha). Mouse num pedaço = balão com a fonte, o grupo (Ataque/Habilidade/Item/Stats) e o número exato. Cores em `DamageReport` `SOURCE_COLORS` (Jakalopita roxo e Julgamento amarelo, como na luta). Golpe que passa da Vida: o que sobra sai primeiro do Julgamento, depois da Jakalopita, depois do golpe.
- **Barra da Vida curada em pedaços** (25/11/2026, pedido do usuário): a aba Vida curada também mostra cores por fonte (`BattleDamage.HealSources`: Habilidade, Roubo de vida (da habilidade), Roubo de vida da árvore de skills, Maçã Dourada, Lâmina de Dante; `HealedBy` no `tally`, `HealSources` na linha; somado na subida pelo `TowerService`). Fonte = campo `From` do evento `Heal` do `BattleEngine` (nil = habilidade; `heal(..., from)`). Cores em `DamageReport` `TABS[3].Colors`. A cura de andar e de mini chefe continua fora.
- **Chamas de Goes na barra** (15/11/2026, pedido do usuário): pedaço vermelho "Chamas de Goes" (Item) = dano a mais da penetração. O motor marca `Pierced` em cada golpe: o que a redução de dano tiraria sem a penetração + o que passou do escudo para a Vida (sem ela o escudo seguraria o golpe inteiro), também no extra da Jakalopita e do Julgamento. Sai de dentro do golpe; no golpe que passa da Vida, corta depois da Jakalopita e antes do golpe. Vale em Torre, Chefão, PvP e Arena (evento); a briga do Coliseu não tem tabela.
- **Foto e inimigos na tabela** (20/11/2026, pedido do usuário): mouse na foto (ou toque, preso até o próximo) = balão `Client/UI/FighterTip` com o brainrot em 3D, tamanho, nível, estrelas e os 2 artefatos (linhas com `Artifacts`/`Size`/`BossName`; Piñata e Torre mandam do servidor, PvP/Duelo/Arena saem do `Units` do roteiro, o `ArenaEngine` agora guarda `Artifacts` lá). Em toda luta menos a Piñata, botão ">" na borda direita abre ao lado a janela **INIMIGOS** com as mesmas abas (`DamageReport` opção `Enemies`, linhas de `BattleDamage.enemies`; rola se tiver mais linhas que o seu time). Arena: moldura na cor de cada time em volta da foto (`SideColors`). Torre: só o último andar lutado (`run.LastFight` → `context.EnemyReport` e `TowerLeave` `Enemies`), com "Último andar (N): vitória/derrota".
- **Clicar fora fecha a tabela** (25/11/2026, pedido do usuário): o fundo escuro do `DamageReport` é um botão; clique fora do `holder` (as janelas, com a dos inimigos aberta também) = mesmo que o ✖. Clique dentro das janelas não fecha.
- **Números flutuantes com teto** (14/11/2026, pedido do usuário): na luta (Torre, Chefão, PvP) e na Arena os números saem no máximo a `Theme.DamagePopup.Battle.MaxBase` / `ArenaMaxBase` (6 studs) do chão; brainrot grande não leva mais os números para fora da tela. Cura do roubo de vida (evento Heal com `Lifesteal`) aparece junto com a pancada (`showReflectsNow`).

- **15/11/2026 (pedido do usuário):** inimigos da Torre com artefatos: Difícil = 1 por brainrot, Muito difícil e Pesadelo = 2 (`TowerConfig.EnemyArtifacts`; sorteados pelo andar em `TowerRules`, iguais no servidor e na tela, na raridade da espécie, por `ArtifactConfig.equipRandom`). Contam nos stats e nos efeitos de luta (`TowerService` `enemySpecs`).
- **15/11/2026 (Za Warudo):** com o tempo parado, nada espera no meio de um golpe (espinhos, Jakalopita, cura, queda): só o fim de cada golpe espera 0,25 s → 4 golpes em 1 s. O revide (parry do Cappuccino) continua com o tempo dele (`BattleController`, `frozenOwner`).
- **15/11/2026 (PvP):** todos voltam em **Ouro III** (`ResetVersion` 3, `ResetTrophies` 800, lojas `_v5`). O piso de rank e a maior divisão premiada saem dos 800 troféus: sem prêmios de Prata/Ouro de graça. Só quem já lutou no PvP (`Fights` > 0); novato começa no Bronze (pedido do usuário).

#### Aura na hora (15/11/2026, pedido do usuário)
- Torre e Chefão: o inimigo que cai dá a Aura NA HORA (`TowerService` `newKillTracker` → `BattleEngine` `options.OnKill`). Quem sobe de nível fica com os stats novos no resto da luta (Vida máxima e a atual sobem o mesmo tanto). Olho de Ha'gna agora vale em cada inimigo. A Aura de verdade é salva no fim (`tracker.finish`), a mesma soma. Cura entre andares usa a Vida máxima nova (`tracker.maxHp`).
- Roteiro: eventos `KillAura` (U, Aura) e `LevelUp` (U, Level, MaxHp, Hp, Atk, Spd). Tela: "+N Aura" em cima de quem caiu e "NÍVEL N!" em cima de quem subiu (`auraPopup`), 2 s, sobe devagar e reto, maior que os números (`BattleFxConfig.RisePopup`) e por cima de todos (`PopupLayer.lift(billboard, true)`). O nome muda para o nível novo e o balão de stats também.
- Números de dano sem "-" em toda luta (Torre/PvP, Arena, Coliseu, Piñata). Espinhos brancos com 🌵 do lado (`ArtifactConfig.ThornsColor`) em todas; na briga do Coliseu o servidor avisa "Thorns" com o valor (`BrawlSkills`), como a Jakalopita.
- Crítico (16/11/2026, pedido do usuário): sem o texto "CRÍTICO!"; o número sai 75% maior (40% até 11/12/2026) e fica 0,4 s a mais na tela (`CritIcon.Scale`/`ExtraTime`), laranja e com o ícone do usuário à esquerda (`Client/UI/CritIcon`, `assets/ui/battle/Crit.png` = `rbxassetid://126736882118661`). Torre/PvP, Arena e briga do Coliseu (o servidor avisa "Crit" no alvo com a Vida perdida, `BrawlSkills`). Números da Piñata e do Patapim agora brancos (eram amarelos).
- 16/11/2026 (pedido do usuário): o "+N Aura" sai no instante em que a Vida do inimigo zera (`Ui.killAuraNow`, chamado pelo `setBars`; o evento `KillAura` fica `Shown`), não mais depois da queda; no pé do bicho (`RisePopup.FeetAbove`) e azul claro (`COLORS.Aura`).
- Texto das habilidades (16/11/2026, pedido do usuário: "🌳 RAÍZES!" e outros enormes): todos do tamanho do "🍎 Maçã Dourada" de cada tela (`BattleFxConfig.SkillText` Battle/Arena/Brawl; `BattleFx.bigText` lê `skillTextHeight`/`skillTextPixels` do visual; `skillText` da briga sem tamanho = esse). Só o 3º TUNG do Tung continua grande; os dois primeiros e o "ZA WARUDO!" ficaram do tamanho normal.

- 16/11/2026: mouse num brainrot na luta 1x1 (e na preparação) mostra os artefatos no balão de stats (UnitSpec.Artifacts → unit.Artifacts, ArtifactConfig.richList). Na tela da Torre, mouse no nome de um mini chefe/chefe mostra os artefatos dele (TowerRules.enemies(andar)[1]; HoverTip com Rich).

- 16/11/2026 (mais tarde): artefatos saíram do balão de stats; agora uma caixa embaixo de cada lugar no palco (2 ArtifactSlot, 'vazio' sem artefato; Ui.makeArtifactBox/updateArtifactBoxes, escala da tela × 0,8) e botão amarelo 'Esconder artefatos'. Fim do andar sem 'Aura por brainrot'; '+N Aura' 40% mais rápido (RisePopup.Aura 0,6) e aparece também com a luta pulada (no corpo de quem ficou com 0, pplyFinal). Texto da Fúria sem fim reescrito.

- 16/11/2026: balão da recompensa das dificuldades: clicar/tocar prende à esquerda do quadro (`HoverTip.attachMouse(..., "Left")`). Todo `HoverTip` clicado/tocado fica preso até clicar em outro lugar.

- **Dano verdadeiro** (17/11/2026, pedido do usuário): `options.True` no `strike` do `BattleEngine` atravessa 100% da redução de dano e do escudo; número rosa choque (`CombatConfig.TrueDamageColor`). Revide do Cappuccino usou até 11/12/2026; desde então é dano normal, 0,75x o Ataque (`DodgeRiposte` aceita `True` para voltar). O antigo `Flat` (sem variação nem redução) saiu: toda habilidade passa pela conta normal.

- **Lentidão não soma** (17/11/2026, pedido do usuário): fontes diferentes de lentidão valem só a mais forte (`debuffFactor` no `BattleEngine` e no `BrawlSkills`); as outras seguem contando o tempo e voltam quando a mais forte acaba. Enfraquecimento de Ataque continua multiplicando.

- Ícones de lentidão (17/11/2026): evento `Slows` (`emitSlows`) com a lista inteira; um ícone 🐌 por fonte, só a que vale acesa (`StatusIcons` `Inactive`). Na briga, `BrawlSkills.statusOf` faz o mesmo. **Velocidade a mais soma** (`unit.Rushes`: cada Arrancada com o próprio tempo; antes valia só a maior).

- Texto das habilidades (17/11/2026, pedido do usuário): `PassiveText.segments` + `Client/UI/PassiveLabel` (palavra por palavra: números brancos, dano verdadeiro rosa, escudo azul, cura verde; balão com o dano em números no multiplicador, × o Ataque com skills). Torre usa `PassiveLabel.rich`. Descrições dizem `{X} do seu ataque` (era `o dano`).

- Stats a mais (19/11/2026, pedido do usuário): andares comuns do Difícil +10%, Muito difícil +20%, Pesadelo +30% de Vida/Ataque/Velocidade (`TowerConfig.FloorStatBonus`, aplicado no `TowerRules.enemies`); mini chefes e chefe não.

- 21/11/2026: cada dificuldade completa (`data.TowerStages`) dá +20% no valor das tralhas (`TowerConfig.JunkValuePerStage`, `JunkService`).

#### Inferno (24/11/2026, pedido do usuário)
- 7ª dificuldade (`Stages[7]`, `HiddenUntilUnlocked`): escondida até completar o Pesadelo. Aí a tela da Torre troca para a grade grande (`TowerController` `LAYOUTS.Wide`: janela 650 de altura nas duas abas, quadros de 150, 3ª linha com o Inferno no meio); antes, a grade 3 × 2 de sempre. Quadro laranja (`CardColors`), "NV. 200" (`CardLabel`), nome em degradê de fogo correndo (`Fire`).
- Inimigos: nível fixo 200 (`Level`), 3★, todos Prismáticos (`EnemyRarities = { "Secret" }`); os únicos Míticos são `FrontSpecies` Frigo Camelo e Burbaloni: no máximo um por andar, em `FrontChance` (35%) dos andares, sempre na frente (`TowerRules` `frontPlanSpecies`). Talento sobe de 50% a 100% (`Talent`; pesa pouco, só na base). Tamanho pelo `TowerPower` (gerado com 250% → 400%).
- Chefes com artefatos fixos (`Artifacts`, todos Prismáticos): Burbaloni no 190 (2 Cactos), Bombardiro no 200 (Chamas de Goes + Julgamento de Eyros). Chefe do 210 = **time** (`Boss.Team`, `TowerRules` `bossPlan`: mesmo multiplicador nos três até o Poder do andar): Patapim na frente (Cacto + Carapaça de Dziga), Tung no meio (Sapatos do Fred + Tridente), Tralalero atrás (Sapatos do Fred + Julgamento de Eyros). Quadro mostra os três; balão do nome lista os artefatos de cada um.
- **Escudo dos chefes** (26/11/2026, pedido do usuário): os mini chefes (190, 200) e os três do Trio Infernal (210) começam a luta com escudo de **5% da Vida máxima** de cada um (`Stages[7].BossShield` 0,05; campo novo da dificuldade, nil = sem). `TowerRules.enemies` devolve `ExtraEffects` = efeito `Shield` silencioso, e o `TowerService.enemySpecs` (e `tower_run`/`tower_team`) passa para o motor. O Poder mostrado não conta o escudo. **Do 10º rebirth em diante** (16/12/2026, pedido do usuário): todos os inimigos comuns 5%, mini chefes e Trio Infernal 15% (`LateShield`, `TowerConfig.startShield`); soma com a Carapaça e com o Frigo; a janela do rebirth avisa.
- Poder (`Config/TowerPower` 181–210): comuns 1,0M–1,8M (menos com Mítico na frente), chefes 1,6M / 2M / 3M. Teto real dos comuns ≈ 1,8M (nível 200, 400%, 3★, artefatos Prismáticos).

#### Inferno subindo aos poucos pelos rebirths (04/12/2026, pedido do usuário)
- **16/12/2026 (pedido do usuário, vale por cima):** andar comum com lista em `ThreeStarsFrom` (205–209) usa SEMPRE os três brainrots da lista (`TowerRules` `commonPlan`). Antes a espécie vinha do sorteio, os nomes não batiam e no 9º rebirth só 4 dos 15 ficavam 3★ (o certo é 14). Recalibrado: `FinalBonus` 0,2 → 0 e `BossStats` 0,45 → 0,5. `ExtraStats` igual (+20% de Poder no 1º rebirth, +5,5% em cada um, sem teto até o 15º). Os andares 181–204 continuam sorteados: espécie nova muda quem aparece neles. O `Random` do Lune não é o do jogo: inimigos por andar no simulador só são os do jogo com o gerador de verdade (conferir no Studio).
- **Do 11º ao 15º (16/12/2026, pedido do usuário, vale por cima):** subia só ~3% cada, porque 3★ e mutações acabavam no 10º. Agora cada um soma +8% de Poder (`ExtraStats.Late`, era +5,5%) e 10/20/30/40/50% dos inimigos dos andares 181–204 ficam 3★ (`CommonThreeStars`, `TowerConfig.commonThreeStars`, número fixo por inimigo; eram 2★ para sempre). Até o 10º nada mudou. Simulado com trios perfeitos (`inferno_teams`): melhor trio passa ~75% no 10º e ~23% no 15º; com todos 3★ e +10% nenhum dos 455 passava.
- **Trio Infernal sem aumento próprio (16/12/2026, pedido do usuário; vale por cima das linhas de baixo):** saiu o +16% (`BossLate`/`bossExtraStats` apagados); do 11º em diante segue o `ExtraStats.Late` (+8%) como os comuns. Poder: 9,18M no 10º, 9,61M, 10,04M, 10,48M, 10,91M e 11,34M no 15º. Time perfeito de baixo (400 subidas): 17% no 10º, 10%, 4%, 1%, 1% e 1% no 15º.
- **Trio Infernal 2x (16/12/2026, pedido do usuário; vale por cima dos números das linhas de baixo):** multiplicador de chefe 1,25x >> 2x de Vida e Ataque (`BossStats` 0,5 >> 0,8) e 1,1x >> 1,3x de Velocidade (`BossSpeed`, campo novo), em todos os rebirths. Poder: 1,91M no 0, 9,18M no 10º, 19,27M no 15º. Time perfeito Cappuccino + Tralalero + Bombardiro (300 subidas): 100% até o 3º, 83% no 5º, 45% no 9º, 17% no 10º, 3% no 11º, 0% do 12º em diante. Rebirth 0: Patapim + Tung + Cappuccino 2★ 300% talento 80 com artefatos 36% >> 7%, 3★ 97%.
- **Trio Infernal +16% (16/12/2026, mais tarde, pedido do usuário; vale por cima da linha de baixo):** `BossLate.PerRebirth` 0,12 >> 0,16: 5,28M no 10º, 6,12M, 7,10M, 8,23M, 9,55M e 11,08M no 15º. Com os escudos, Cappuccino (Julgamento + Flecha) + Tralalero (Jakalopita + Sapatos) + Bombardiro (Peitoral + Flecha) perfeitos passam 88% no 9º, 73% no 10º, 61% no 11º, 51% no 12º, 28% no 13º, 13% no 14º e 2% no 15º (400 subidas; antes 85% no 10º e 30% no 15º).
- **Trio Infernal do 11º ao 15º (16/12/2026, pedido do usuário):** +12% de Poder sobre o rebirth anterior, com juros (`BossLate`, `TowerConfig.bossExtraStats`, no lugar do `Late`): 5,28M no 10º → 9,30M no 15º. Os mini chefes seguem o +8%. Com isso o 15º ficou quase impossível (melhor trio perfeito ~5% em 20 tentativas; vale por cima dos 23% da linha de cima).
- **Sorteio de verdade no simulador (16/12/2026):** o `Random` do Roblox é o PCG32 do Luau (conferido no Studio). `tools/battlesim/game_random.luau` faz os inimigos dos andares saírem iguais aos do jogo em `inferno_rebirths`, `inferno_teams` e `tower_team`.
- Reclamação: salto grande de um rebirth para o outro (3★ sorteadas na reta final de 50% a 100%, chefes 3★ e mutações em blocos). Agora cada rebirth muda um pouco.
- **3★** (`ThreeStarsFrom` = andar → espécie → rebirth em que fica 3★; fora da lista no máximo 2★; `TowerConfig.starsByRebirth`). Andares 181–204 2★ até o 10º. Rebirth 1 = o pedido do usuário: Patapim do 205, Bombardiro do 207, Tung do 208 e o 209 inteiro (Boneca e Bombombini Míticos já no rebirth 0). Depois +1 ou +2 por rebirth: 2º Ballerina 206; 3º Aquapim 205 + mini chefe Burbaloni (190); 4º Aquapim 207 + Tralalero do Trio; 5º Aquapim 206; 6º Cappuccino 208 + Tung do Trio; 7º Tralalero 205 + mini chefe Bombardiro (200); 8º Cappuccino 207 + Patapim do Trio; 9º Patapim 206; **10º Patapim 208 = reta final toda 3★**. Trio Infernal começa 2★ (`BossStars` 3 → 2).
- **Mutações dos comuns** (`CommonMutations`, `TowerConfig.commonMutation`; cada inimigo tem um número fixo 0–1, então quem mutou continua mutado e só melhora): 2º 20% Dourados, 3º 40%, 4º 60%, 5º 70% + 10% Arco-íris, 6º 60/30, 7º 50/50, 8º 25/75, **9º todos Arco-íris**.
- **Chefes**: mini chefes Dourados no 2º e Arco-íris no **5º** (era 4º); Trio Dourado no 2º (Tralalero), 3º (Tung), 4º (Patapim) e Arco-íris no 5º, 7º, 9º (era 4/5/6 e 7/8/9). No 9º todos os chefes 3★ e Arco-íris.
- **Multiplicador** (pedido do usuário, 04/12/2026): Poder +20% do de rebirth 0 no 1º rebirth (`ExtraStats.First` 0,2) e +7,5% em cada um depois, para sempre (`PerRebirth` 0,075; era +20% em todos). **08/12/2026** (pedido do usuário, Inferno rebirth 10 quase impossível: o melhor trio passava ~23%): +5,5% (`PerRebirth` 0,055); mini chefe Burbaloni do 190 com Cacto + Lâmina de Dante. As 3★ e mutações vêm por cima. (Uma tabela calibrada `ByRebirth` para ~+12% por rebirth existiu no mesmo dia e saiu.) Ver rebirth a rebirth: `lune run tools/battlesim/inferno_rebirths` (`raw=1` = sem o multiplicador).
- Comparação com antes das mudanças (Poder somado; andares 205–210 | Inferno inteiro): rebirth 1 8,31M → 6,90M | 25,8M → 24,4M; 3º 11,1M → 9,1M | 35,1M → 32,4M; 5º 14,8M → 13,0M | 45,7M → 45,1M; 7º 18,6M → 18,7M | 55,7M → 59,7M; 9º 22,9M → 24,7M | 66,2M → 74,8M; 10º 24,5M → 26,2M | 70,9M → 78,3M; 15º 32,7M → 31,4M | 94,5M → 94,0M. Do 3º ao 7º cada rebirth sobe ~20% (3★ + mutações + 7,5%); do 11º em diante ~4%. Ainda não testado em luta (`tower_team`), só pelo Poder.
- Janela do rebirth (`RebirthController` `infernoLines`): "+X% mais fortes" pelo Poder do Inferno inteiro, "+N inimigos 3★", "% Dourados e % Arco-íris" e as mutações dos chefes.

#### Rebalanceio do Pesadelo e do Inferno (26/11/2026, pedido do usuário; vale por cima dos números de baixo)
- Reclamação: Inferno impossível sem tudo 3★ e Arco-íris. Meta do usuário: rebirth 0, **Patapim 2★ 300% teto 80 com 2 Cactos Prismáticos na frente + Tung 2★ 300% teto 80 + Cappuccino 2★ 300% teto 80** passa ~60%; Pesadelo nunca mais difícil que o Inferno. Regras de raridade/estrelas/artefatos/mutação por rebirth ficaram.
- Conta do teste (`lune run tools/battlesim/tower_team`): nível 200, talento atual = teto (80), só o Patapim com artefatos, **árvore de combate inteira** (sem ela o desgaste mata cedo em qualquer versão: Pesadelo e Inferno 0%).
- Inferno: `ExtraStats.Base` 1 → **0,75**, sem o +25% da reta final (`FinalBonus` 0, campo novo da dificuldade), 3★ da reta final 50% no 25º → 100% no 29º (era 100% em todos; Pesadelo 50 → 80), Trio Infernal com **36%** da Vida/Ataque (`BossStats`, campo novo; `MiniBossStats` também existe).
- Pesadelo: só o chefe, **38%** (`BossStats`); andares iguais.
- Poder necessário (chefe): Muito difícil 593K | Pesadelo 2,09M → **794K** | Inferno 4,14M → **969K**.
- Chance de passar (antes → depois; Muito difícil | Pesadelo | Inferno):
  - time do usuário: 100 | 21 → 100 | 0 → **62%**
  - mesmo time nível 180: 100 | 1 → 98 | 0 → 17
  - com artefatos no Tung e no Cappuccino: 100 | 99 → 100 | 0 → 85
  - 3★: 100 | 100 | 0 → 100
  - 1★ com artefatos: 100 | 0 → 82 | 0 → 1
  - 200%, talento 50, nível 170: 100 | 0 → 39 | 0 → 0
  - Tralalero + Bombardiro + Cappuccino com artefatos: 100 | 8 → 27 | 0 → 17
  - sem a árvore: 98 | 0 | 0 (mesmo com 3★)
- **Rebirth sem juros** (26/11/2026, pedido do usuário): cada rebirth soma +20% do Poder do rebirth 0 (`ExtraStats.PerRebirth` 0,2; `TowerConfig.extraStats` = Base × (1 + 0,2 × rebirths)^(2/3), porque o Poder é √(Vida × Ataque × Velocidade)); antes +15% nos stats = ~30% de Poder por rebirth, composto. Chefe do 210: 969K, 1,16M, 1,36M, 1,55M, 1,74M, 1,94M; as mutações somam por cima (mini chefes Dourados no 2 e Arco-íris no 4). **Trio Infernal um por vez** (26/11/2026, pedido do usuário: os 3 juntos davam pulo): Dourado no 5 (Tralalero), 6 (Tung), 7 (Patapim), Arco-íris no 8, 9, 10 na mesma ordem (`BossMutations.Boss` com `Member`; `TowerConfig.bossMutation(..., membro)`; quadro da Torre e aviso do rebirth por membro). Chefe do 210 por rebirth: 969K, 1,16M, 1,36M, 1,55M, 1,74M, 2,19M, 2,76M, 3,25M, 3,88M, 4,67M, 5,34M (antes 4,42M no 6 e 7,46M no 8).
- **Inferno mais forte** (26/11/2026, pedido do usuário: fácil demais com as skills no máximo; demorava para ficar difícil): `ExtraStats.Base` 0,75 → **0,8** (~+10% de Poder no rebirth 0) e o Trio Infernal muta um rebirth antes: Dourado no **4** (Tralalero), 5 (Tung), 6 (Patapim), Arco-íris no 7, 8, 9. Chefe do 210 por rebirth: 1,07M, 1,28M, 1,49M, 1,71M, 2,17M, 2,76M, 3,28M, 3,95M, 4,78M, 5,49M.
- Chance com a árvore: rebirth 1 com o time do usuário 1% (com artefatos no Tung/Cappuccino 61%); rebirth 2 com artefatos 3%, 3★ sem artefatos 42%; rebirth 4 3★ 1%, 3★ Dourado com artefatos 88%; com o trio um por vez: rebirth 5 3★ Dourado com artefatos 63%, rebirth 7 23%; rebirth 8 3★ Arco-íris com artefatos 61%; rebirth 10 3★ Arco-íris 400% teto 100 com artefatos 56%.
- Poder andar a andar lado a lado: `lune run tools/battlesim/tower_ladder` (avisa onde uma dificuldade fica abaixo da de antes; os comuns variam pelo sorteio de raridade/espécie, ex.: Pesadelo 26 e 29 acima do Inferno).

#### Torre refeita pelas regras do usuário (24/11/2026, última; vale por cima de TODAS as seções de baixo sobre inimigos, Poder, calibragem e chefes)
- Reclamação: "as dificuldades estão horríveis"; o usuário mandou descartar o sistema de Poder-alvo/calibragem e fazer do jeito dele. Saíram `EndPower`, `StartShare`, `FloorStartShare`, `MinSize`, `EnemyRarities`, `BossRarity`, `Stars` (antigo), `FrontSpecies`, `Talent` da dificuldade, `MiniBossOver`/`BossOver`, `MiniBossSize`/`BossSize`, `EnemyArtifacts` e o `tower_run calibrate`.
- **Nível** = número do andar em todos (chefes também); Inferno 200 (`Level`). Talento por dificuldade desde 26/11/2026 (`Talent = { From, To }` em %, atual = teto, igual nos 3 stats; From no 1º andar, To no 29º e no chefe): Novato 10→20, Fácil 20→30, Médio 30→40, Difícil 40→55, Muito difícil 55→70, Pesadelo 70→85, Inferno 85→100. Antes era a tabela antiga `TalentBands` (feita para a Torre de 60 andares), que deixava do andar 50 ao 210 todos com 30%. Efeito no Poder: Médio +2%, Difícil +6%, Muito difícil +9%, Pesadelo +11%, Inferno +14% (os outros bônus somam junto com o talento). Chefes do 30 com o Poder de antes: `BossStats` Pesadelo 0,38 → 0,34, Inferno 0,36 → 0,315.
- **Inferno acima do Pesadelo** (26/11/2026, pedido do usuário): reta final do Inferno com `FinalBonus` 0,2 (era 0; Poder médio ~1,12M contra ~1,09M do Pesadelo). Mini chefes com `Stats` próprio (campo novo do `BossMember`, × Vida e Ataque): Burbaloni 1,3, Bombardiro 1,2 → ~56–57K de dano no time de teste contra ~41K dos mini chefes do Pesadelo (`tower_team fight=<andar>`). O Poder do Burbaloni (~366K) engana: espinhos dobrados e Casca de Coco não entram no Poder; com × 2,7 (Poder 759K) ele virava parede.
- **Andar comum**: cada inimigo sorteia raridade (`Rarities`), estrelas (`StarWeights`) e tamanho (`Sizes` em linha reta ± `SizeJitter` 15% da faixa) pela posição do andar na dificuldade (pesos `From` no 1º andar, `To` no 29º), semente do andar (`TowerRules` `commonPlan`).
- **Reta final**: andares 25–29 com Vida e Ataque × 1,25 (`TowerConfig.FinalStretch`), Velocidade não.
- **Mini chefe** (10 e 20): 400%, Vida e Ataque × 2,5, Velocidade × 1,1 (`MiniBossScaling`). **Chefe** (30): **500%** (tamanho só de NPC: `SizeConfig.NpcMax`, nome "Colossal", +250% nos stats), × 3,5, Velocidade × 1,2 (`BossScaling`). Chefe do Inferno = os 3 Prismáticos de antes com os números do mini chefe (`Boss.AsMiniBoss`). Estrelas dos chefes: `BossStars` (palpite: 0, 0, 1, 2, 3, 3, 3).
- **Artefatos** (`ArtifactCount`/`ArtifactRarities`, também nos chefes sem artefatos fixos): Difícil 1 Épico; Muito difícil 2 Míticos; Pesadelo 2, cada um Mítico ou Prismático (50%); desde 28/11/2026 o TIPO sai pelo papel da espécie, com os mesmos pesos dos robôs do PvP (`BattleTagConfig.artifactWeights`, ver [Duelo e Arena Ranqueada](pvp.md); sem tipo do papel na raridade = qualquer um útil; etiqueta MultiHit = mais chance de Jakalopita; fixos (100%, `BattleTagConfig.FixedArtifacts`): Jakalopita no Lirilì e no Bobrito, Cacto no Burbaloni e Peitoral no Frigo desde 15/12/2026; chefes com artefatos fixos não mudam); Inferno 2 Prismáticos, tipo sorteado pela chance da etiqueta da espécie (`BattleTagConfig`), sem dupla pronta desde 15/12/2026 (pedido do usuário): a tabela de melhores duplas ignorava as etiquetas (Bombardiro com Cacto, Tung com Vinho) e o Abismo e a Masmorra copiavam. Fragrância de Luana pela chance própria em todos (nunca no lugar de um fixo). Conferir e ver a chance de cada artefato: `lune run tools/battlesim/role_artifacts_check`. As duplas antigas ficaram só nas ferramentas (`tools/battlesim/best_artifacts.luau`).
- Por dificuldade (raridade e estrelas: 1º andar → 29º):
  - Novato: Comuns, 25%, 0★.
  - Fácil: Comum 75→25% / Incomum 25→75%, 50–75%, 0★.
  - Médio: Incomum 65→25 / Raro 30→55 / Épico 5→20, 75–125%, 1★ 15→45%.
  - Difícil: Raro 50→15 / Épico 35→45 / Lendário 15→40, 125–225%, 0★ 50→15 / 1★ 45→70 / 2★ 5→15.
  - Muito difícil: Épico 45→10 / Lendário 40 / Mítico 15→50, 225–300%, 2★ 95→75 / 3★ 5→25.
  - Pesadelo: Lendário 30→10 / Mítico 30→20 / Prismático 40→70, 300–350%, 2★ 60→20 / 3★ 40→80 (média 37/63); a Giraffa Celeste (única Épica) entra num andar sorteado entre 25 e 29 (`Guest`).
  - Inferno: Mítico 40→25 / Prismático 60→75, 350–400%, 3★.
- Conferir: `lune run tools/battlesim/tower_check [n]` (andar por andar com raridade, estrelas, tamanho e artefatos). Simulador da subida `tower_run check` (times de referência, sem a árvore de skills): com 3 Prismáticos 3★ 400% talento 30% e 2 artefatos sorteados, Muito difícil passa 15%, Pesadelo e Inferno 0% (24/11/2026).
- **Cura entre andares** (24/11/2026, pedido do usuário): 25% da Vida máxima por andar vencido (`HealPerFloor`, era 10%) e 50% no mini chefe (`MiniBossHeal`, era 40%). Teste depois (5 subidas por time; Patapim na frente + 2 de Tung/Tralalero/Bombardiro/Cappuccino, todas as ordens; Prismáticos 90% de talento, melhores duplas, nível do último andar):
  - 2★ 400%: Muito difícil 5/5 (com Cappuccino pior, 0–3/5), Pesadelo 0/5 (para no 155–162), Inferno 0/5 (181–182).
  - 2★ 100%: Muito difícil até 2/5, Pesadelo e Inferno 0/5.
  - 3★ 400%: Muito difícil 5/5 com todos, Pesadelo até 4/5 (Patapim + Bombardiro + Tralalero; os outros param no 170 ou no chefe 180), Inferno 0/5 (182–183).
- **Cura por andar de volta a 10%** (26/11/2026, pedido do usuário): `HealPerFloor` 0,25 → 0,1; mini chefe continua 50%. Os testes de cima foram com 25%.
- **Cura por andar 15%** (02/12/2026, pedido do usuário): `HealPerFloor` 0,1 → 0,15; mini chefe continua 50%.
- **3★ só na reta final e no chefe** (24/11/2026, pedido do usuário: nenhuma dificuldade com mais 3★ que o Inferno): andares 1–24 do Muito difícil, Pesadelo e Inferno todos 2★; reta final 25–29 por `FinalStarWeights` (Muito difícil 3★ 10→25%, Pesadelo 50→80%, Inferno 100%); mini chefes 2★ (`MiniBossStars`), chefe do 30 3★ (`BossStars`; Muito difícil 2★). Teste (mesmo jeito, 60 subidas por linha):
  - Muito difícil com Prismáticos 1★ 80% 400%: 15/60; quase todas as derrotas no chefe do 150 (melhor: Patapim + Tung + Cappuccino 4/5).
  - Pesadelo 2★ 90% 400%: 0/60 (param no 163–179). 3★: 24/60, todas as derrotas no chefe do 180.
  - Inferno 2★ 90% 400%: 0/60 (182–185). 3★: 0/60 (quase todas no 186–187; duas no 206).
- Chefe do Muito difícil (Ballerina, 150) **2★** (24/11/2026, pedido do usuário: 3★ era forte demais; Poder 912K contra 491K do andar 149, Pirueta 6,9x = golpe de ~49K). Pesadelo e Inferno continuam com o chefe 3★.

#### Andares comuns tirando Vida (24/11/2026, fim da noite; velho, ver "Torre refeita pelas regras do usuário")
- Reclamação do usuário: as dificuldades novas estavam fáceis demais, toda a dificuldade só nos mini chefes e chefes (dava para subir sem perder Vida), e do Muito difícil para cima era para ter só Míticos e Prismáticos.
- Escada do Muito difícil, Pesadelo e Inferno = **Mítico → Prismático** (`EnemyRarities`).
- No simulador: Mítico 2★ com Poder 212K matava no 2º andar 3 Prismáticos 1★ com 354K de Poder, porque estrelas e habilidades pesam muito mais do que o Poder mostra. Por isso os comuns ficaram **0★** e os chefes 1★/2★: Muito difícil `Stars` 0/1, Pesadelo 0/2, Inferno 0/2.
- Recalibrado com o chefe ainda em +20%/+40%: Muito difícil `EndPower` **199K** (passa 60%), Pesadelo **352K** (55–73%), Inferno **384K** (60–63%). As derrotas agora ficam espalhadas pelos andares comuns (cada andar tira 5–50% de Vida; a cura de 10% não segura tudo), e não só no chefe.
- Poder (1º | mini 10 | 19º | mini 20 | 29º | chefe): Muito difícil 115K | 148K | 144K | 172K | 199K | 279K; Pesadelo 153K | 220K | 254K | 305K | 352K | 493K; Inferno 208K | 239K | 277K | 332K | 384K | 538K.
- `tower_run` aceita ajustes de teste na linha de comando: `MiniBossOver=0.1`, `S5.StartShare=0.75`, `S6.StarsBase=0`, `S6.StarsTop=2`.
#### Torre calibrada no simulador (24/11/2026, à noite; vale por cima das seções de baixo)
- Pedido do usuário: Muito difícil = precisa de pelo menos **3 Prismáticos 1★** para passar no limite; Pesadelo = **Prismáticos 2★**; Inferno = **Prismáticos 3★** com pouca folga. Nível do inimigo = andar; ninguém minúsculo nas dificuldades de cima.
- **Fórmula**: Poder-alvo de cada andar comum = `EndPower` da dificuldade no 29º andar, `StartShare` (padrão `FloorStartShare` 0,4; Novato 0,035) dele no 1º, crescendo na mesma proporção a cada andar (`TowerRules.targetPower`). Os comuns chegam com raridade (escada) + tamanho como no sistema antigo, nunca abaixo do `MinSize` (Novato 0, Fácil 25, Médio 50, Difícil 75, Muito difícil+ 100%). Mini chefe = andar de antes +20%, chefe = +40%.
- **Simulador da subida**: `lune run tools/battlesim/tower_run check` (chance de passar), `calibrate 5 6 7` (acha o `EndPower`), `debug 7 2` (andar por andar). Motor de verdade, Vida passando entre andares, cura 10% (40% depois de mini chefe), 40 trios sorteados da raridade, nível = último andar, talento 30%, tamanho 100%, 2 artefatos; sem árvore de skills e sem subir de nível na subida.
- Resultado: Muito difícil `EndPower` 241K (passa 63%, todas as derrotas no chefe do 150), Pesadelo 392K (73%), Inferno 418K (65%). Novato–Difícil ficaram 21K / 56K / 91K / 148K (escada; os times de palpite Raro 0★, Épico 1★, Lendário 1★ e Mítico 1★ não passam neles).
- Para dar certo: Pesadelo com inimigos **2★** (3★ só no chefe; antes 3★ desde o andar 1 contra um time 2★); Inferno com escada **Lendário → Mítico → Prismático**, 2★ (3★ no chefe), talento das faixas (saíram o FrontSpecies Frigo/Burbaloni e o talento 50%+: nem Míticos 2★ no nível 200 deixavam 3 Prismáticos 3★ passar).
- Poder (1º | mini 10 | 19º | mini 20 | 29º | chefe): Novato 1K | 3K | 6K | 8K | 21K | 29K; Fácil 22K | 35K | 40K | 48K | 56K | 78K; Médio 36K | 57K | 66K | 79K | 91K | 127K; Difícil 59K | 92K | 107K | 128K | 148K | 207K; Muito difícil 96K | 151K | 174K | 209K | 241K | 338K; Pesadelo 193K | 245K | 283K | 339K | 392K | 549K; Inferno 266K | 304K | 301K | 362K | 418K | 586K. Poder não diz quem ganha (habilidades e desgaste contam): 3 Prismáticos 1★ nível 150 têm ~358K e mal passam o chefe de 338K.
#### Chefes +20% / +40% e tamanho 100–250% (24/11/2026, depois; vale por cima da seção de baixo)
- Chefes calculados sozinhos: mini chefe = Poder do andar de antes **+20%** (`TowerConfig.MiniBossOver`), chefe = andar de antes **+40%** (`BossOver`). A Vida e o Ataque dele são multiplicados pelo que falta (`TowerRules` `bossPlan`/`planPower`); saiu o `BossStats` por dificuldade. Mudou espécie ou escada, o chefe acompanha.
- Comuns começam cada dificuldade em **100%** de tamanho (`CommonMinSize`; em 0% ficavam minúsculos, reclamação do usuário) e vão até **250%** (`CommonMaxSize`).
- Fácil mais difícil: escada Incomum/Raro/Épico (era Comum/Incomum/Raro) e 1★ em todos (era 0★ até o andar 15).
- Poder (1º | mini 10 | 19º | mini 20 | 29º | chefe): Novato 1K | 8K | 12K | 14K | 21K | 29K; Fácil 13K | 24K | 36K | 43K | 56K | 78K; Médio 20K | 39K | 59K | 70K | 124K | 173K; Difícil 35K | 76K | 143K | 172K | 264K | 369K; Muito difícil 84K | 220K | 296K | 355K | 676K | **946K**; Pesadelo 296K | 526K | 686K | 823K | 1,13M | 1,58M; Inferno 1,07M | 1,09M | 1,06M | 1,28M | 1,42M | **1,99M**. Com o +40% os chefes finais passaram das metas de antes (750K / 1,5M).
#### Torre natural (24/11/2026, pedido do usuário; vale por cima das duas seções de baixo e do Poder pelo `TowerPower`)
- O usuário escolheu entre três jeitos ("escada de metas", "uma fórmula só" e **"natural + chefe fixo"**). Meta: último andar do Muito difícil ~750K e do Inferno ~1,5M no rebirth 0. Artefatos ficaram como estavam (1 no Difícil, 2 do Muito difícil em diante).
- **Comuns**: nada escondido e sem Poder-alvo. Nível = andar (Inferno 200), tamanho sobe em linha reta de 0% no 1º andar da dificuldade até `CommonMaxSize` (300%) no 29º, raridade sobe pela escada `EnemyRarities` no mesmo ritmo (um inimigo por vez, o da frente primeiro). Estrelas, talento e artefatos como antes. Saíram o `Config/TowerPower` e o secreto `StageStatGrowth`.
- **Chefes**: lutam sozinhos e grandões (250% / 400%) com Vida e Ataque × o número fixo da dificuldade, `Stages[n].BossStats = { Mini = { andar 10, andar 20 }, Boss = andar 30 }`. Os números foram medidos para cada chefe ficar ~1,1× o andar comum ao lado. Velocidade nunca ganha multiplicador.
- Inferno: talento 50→60% (era 50→100%), `ExtraStats` Base 1 (era 1,2; os +10% por rebirth ficam), chefe final em time sem multiplicador (`Boss = 1`).
- Poder agora (1º | mini 10 | 19º | mini 20 | 29º | chefe): Novato 1K | 7K | 12K | 14K | 24K | 26K; Fácil 5K | 11K | 21K | 25K | 45K | 49K; Médio 15K | 33K | 58K | 65K | 135K | 148K; Difícil 28K | 61K | 143K | 160K | 284K | 311K; Muito difícil 70K | 193K | 295K | 336K | 722K | **792K**; Pesadelo 251K | 452K | 683K | 814K | 1,20M | 1,32M; Inferno 938K | 990K | 1,06M | 1,28M | 1,50M | **1,68M**. Antes: chefes 42K / 105K / 159K / 501K / 903K / 3,44M / 8,94M.
- Mudou espécie, escada, estrelas ou talento = rodar `lune run tools/battlesim/tower_check` (lista por andar + resumo) e acertar o `BossStats`.

#### Chefes ×3,5 / ×5 e o secreto de +10% (24/11/2026, pedido do usuário; velho, ver "Torre natural")
- Mini chefe = o brainrot normal que ele é (nível do andar, estrelas, talento, 250%, artefatos) com **Vida e Ataque × 3,5** (`TowerConfig.MiniBossStats`); chefe do andar 30 (400%) **× 5** (`BossStats`); chefe em time (andar 210 do Inferno, 3 brainrots) **× 2,5 cada** (`BossTeamStats`). **Velocidade sem multiplicador de chefe** (dá turnos a mais; no mesmo dia foi × 3/× 4 em tudo e depois × 1,4/× 1,8). `TowerRules` `bossPlan`; o `Config/TowerPower` não vale mais nos andares de chefe.
- Multiplicador **secreto** (não aparece em texto nenhum) de +10% por dificuldade, composto, em **Vida, Ataque e Velocidade de todos os inimigos**, comuns também (`StageStatGrowth` 0,1, `TowerRules` `stageGrowth`; Novato ×1, Fácil ×1,1, Médio ×1,21, Difícil ×1,33, Muito difícil ×1,46, Pesadelo ×1,61, Inferno ×1,77). Nos comuns vai por cima do Poder do `TowerPower` (Poder × 1,1^1,5 ≈ 1,15 por dificuldade).
- 24/11/2026, depois (pedido do usuário: Muito difícil difícil demais): secreto **+7%** por dificuldade (era +10%) e só em **Vida e Ataque** (a Velocidade não ganha mais nada, nem nos chefes). Muito difícil sem 3★ (`Stars` Base 2/Top 2; era Top 3 do andar 15 e no chefe): 3★ só do Pesadelo em diante. Poder agora: 119 = 235K, 121 = 286K (eram 295K e 387K), chefe do 150 = 903K (era 1,88M). O `ExtraStats` do Inferno ainda vale na Velocidade.
- Raridades certas: Novato = mini chefes Incomuns **Orangutini** e **Ballerino** (os da foto antiga do usuário) e chefe **Cocofanto** (Raro); Fácil = 3 Raros; Médio = 3 Épicos (**Giraffa** no lugar do Glorbo); Difícil = 3 Lendários. Saíram da Torre o **Bobrito** (Lendário, era chefe do Novato) e o **Glorbo** (Lendário no Médio). Só há 4 Raros, por isso os mini chefes do Novato são Incomuns.
- Poder antes >> depois (andar comum de antes entre colchetes): 10 4,9K >> 13,9K [3,1K]; 20 10,5K >> 12,5K [5,1K]; 30 41K >> 43K [25K]; 40 11,5K >> 27K [7,5K]; 50 17,6K >> 38K [15K]; 60 53K >> 114K [37K]; 70 73K >> 106K [56K]; 80 104K >> 104K [62K]; 90 85K >> 184K [68K]; 100 141K >> 242K [142K]; 110 149K >> 277K [204K]; 120 277K >> 628K [295K]; 130 369K >> 631K [519K]; 140 417K >> 707K [749K]; 150 775K >> 1,88M [1,08M]; 160 1,04M >> 2,16M [1,92M]; 170 1,09M >> 2,16M [2,58M]; 180 1,9M >> 5,0M [2,83M]; 190 1,6M >> 1,56M [2,6M]; 200 2,0M >> 3,1M [3,1M]; 210 3,0M >> 10,7M (time de 3) [4,2M].
- Andares comuns mais fortes que o mini chefe que vem DEPOIS deles na mesma dificuldade: 138–139 > Lirilì (140); 163–169 > Patapim (170, mesmo Poder do Bombardiro do 160); 181–189 > Burbaloni (190, Mítico); 182, 184, 187, 188, 193–196 e 198 > Bombardiro (200). Nenhum passa o chefe do 30.

#### Soco de sangue do revide (24/11/2026, pedido do usuário)
- O efeito "Blood-Punch-01" que o usuário montou no Studio (duas folhas de quadros 4x4: vermelho bem escuro por baixo e amarelo por cima, cores do usuário de 24/11/2026) virou código: `Client/UI/BloodPunch` com os valores em `BattleFxConfig.BloodPunch` (só as espécies de `Species`, hoje o Cappuccino). Toca uma vez no meio de quem leva o revide, virado para a câmera, do tamanho do alvo: luta por turnos (`BattleController`, evento `Counter`), Arena (`ArenaBattleController` `strikeHit`) e briga do Coliseu (`BrawlSkills` riposte → efeito `BloodPunch` → `BrawlController`).

#### Sons das habilidades (27/11/2026, pedido do usuário)
- Arena (evento, Ranqueada, Duelo amistoso): todos os sons de luta × `BattleFxConfig.ArenaVolume` 0,65 (-35%, 27/11/2026) por `UiSound.setScale` do `onPrep` ao `clearSession`; o clique dos botões passa `raw` e fica igual.
- Volume das habilidades de luta ≈ o da mordida do Glorbo (0,45). Golpe básico e som de levar golpe (futuro) mais baixos: 0,2 para começar.
- Golpe básico: `BattleFxConfig.AttackSounds` (som de quem BATE, um sorteado da lista `Ids` por golpe pelo `UiSound`, acertando ou não; evento `Attack`, luta por turnos depois do `meleeWindup` e Arena no `strikeHit`). Cappuccino: 4 sons da espada (88452555672150, 115938057980190, 99180154348841, 135315310485417), 0,24 (era 0,2, +20%). Tralalero: teve o som da mordida do Glorbo de 27/11 a 28/11/2026, voltou ao Default (pedido do usuário). Todas as outras espécies (e inimigos): `AttackSounds.Default` (101467914599270, 106465952871873, 121616358851209), até o usuário pedir outros; espécie com som próprio = uma linha no `AttackSounds`. Também no golpe sem animação (`lunge`).
- Reviver (Sete Vidas do Trippi Troppi, 27/11/2026): `BattleFxConfig.ReviveSound` (112485797063762, `Pitch` 1,3 = 30% mais rápido e agudo, 0,45) no "✨ VOLTOU!" do evento `Revive`, na luta por turnos e na Arena.
- Onda do Tralalero e do Orcalero (27/11/2026, Fx "Wave"): `BattleFxConfig.WaveSound.Layers` = 9120610956 (0,3825) + 9126142717 (0,268, 30% mais baixo; as duas -15% em 27/11/2026, eram 0,45 e 0,315), juntos do começo da onda até ela acabar, e então fade out de 0,4 s (`UiSound.layers` → função que para; `SoundPool.stop` com marca `Token` para não devolver som de outro toque). Torre/Chefão/Duelo (`startWave`) e Arena (`BrawlFx.wave(..., true)`); briga do Coliseu sem som. Atingidos tocam também o som de levar golpe (soco).
- Pneu da Boneca Ambalabu e Arrancada do Tracotucotulu Delapeladustuz (27/11/2026): `BattleFxConfig.RushSounds` = UM dos dois sorteado ao começar (92064318020143, que corta em 1,25 s com 0,4 s de fade out pelo item da lista, ou 131556057993846), 0,315 (era 0,45). Pneu: `startTire` (Torre/Chefão/Duelo) e `tireSpin` (Arena); Arrancada: evento `Initiative` com `Passive` (a das skills vem sem e não toca). Briga do Coliseu sem som. Atropelados tocam o som de levar golpe normal. Item da lista `Ids` aceita `Duration`/`FadeOutLast` próprios (`UiSound`).
- Explosão (27/11/2026): `Client/UI/ExplosionSound` com `BattleFxConfig.ExplosionSounds` (78626595631946, 18245316227, 72888024559971 e, desde 27/11/2026, 139771888058836 15% mais baixo (`VolumeScale` 0,85); um sorteado, 0,34 >> 0,3 (27/11/2026, -12%), no máximo 1,5 s com 0,4 s de fade out). Bombas do Bombardiro (`dropBomb`; Arena e briga pelo `BrawlFx.bombs`, briga em 3D), Napalm do Bombombini (Torre; Arena no `strikeHit`) e explosão ao cair do Bombombini (`DeathBlast`, um som só para as duas explosões). Esses golpes não tocam o som de levar golpe. Bolas de fogo do Vulcão já tinham som próprio.
- Levar golpe (27/11/2026: de TODO golpe que acerta, básico ou de habilidade como a onda do Tralalero, revide, Za Warudo): `Client/UI/HitSound.play(event, espécie)` na hora da balançada "hurt" (`strikeEvent` no `BattleController`, `strikeHit` no `ArenaBattleController`). Golpe com som próprio toca só o dele: revide com `CounterSounds`, mordida `PassiveHitSounds` (agora também na Arena). Golpe que estoura a bolha toca os dois (o de levar golpe e o do estouro). Queimadura e espinhos não tocam (não são golpe). `BattleFxConfig.HitSounds` (pela espécie de quem BATE; só quando acerta, sem esquiva); Cappuccino = espada, 2 sons (128993939721018, 104212131439216), 0,126 (era 0,105, +20%), mesmo tom sorteado. `Default` = soco, 4 sons (83603409008455, 139691026616274, 9117969878, 73017895912404), volume 0,15 >> 0,105 (27/11/2026, -30%), o 83603409008455 e o 109316755832781 (27/11/2026) sempre 30% mais baixos (`VolumeScale` 0,7 no item da lista) e tom sorteado de 25% mais grave a 10% mais agudo (`PitchMin` 0,75 / `PitchMax` 1,1, no `UiSound`; regra de todo som de levar golpe: linha sem PitchMin/PitchMax usa os do Default, no `HitSound`).
- Golpe às vezes sem som (28/11/2026, reclamação do usuário; não era carregamento: os sons já são aquecidos ao entrar). Medido no Studio (`AudioPlayer` → `AudioAnalyzer`, pico do RMS): socos 0,57–0,75, mas o 73017895912404 só 0,28 e curto (0,4 s), e a espada 128993939721018 0,17 (a outra 0,38). O fade out de 0,5 s pegava o som curto inteiro, então ele já começava sumindo. Agora `VolumeScale` 1,85 e 2,15 neles e `FadeMaxShare` 0,5 nos `HitSounds` (o fade pega no máximo a 2ª metade do som, `SoundPool.run`). Desde 25/12/2026 a espada 104212131439216 (Cappuccino e Morbura) começa em 0,12 s (`StartAt`).
- Bater em metal (02/12/2026, pedido do usuário): `BattleFxConfig.ShieldHitSounds` (83740975910780, 9113133597, 9119072674 com `VolumeScale` 0,7), um sorteado, tom do soco, volume 0,105 >> 0,13125 >> 0,144375 (02/12/2026, +25% e +10%). Golpe que acerta escudo (`Absorbed` > 0 no evento) = som de metal + o de levar golpe; no Frigo Camelo (`MetalSpecies`) sempre só o de metal, com ou sem escudo (revide e mordida continuam com o som deles). `HitSound.play(event, espécie de quem bate, espécie de quem leva)`.
- Bater no coco (02/12/2026, pedido do usuário): `BattleFxConfig.CocoHitSounds` (9120888980, 9120888847, 9120888730), um sorteado, volume e tom do soco. Golpe no Burbaloni DENTRO do coco (Casca de Coco, `CocoShell.isInside` na hora do golpe) = só o som do coco, no lugar do de levar golpe; escudo ainda soma o de metal; revide e mordida ficam com o som deles. Fora do coco = soco normal.
- Glorbo: `BattleFxConfig.PassiveHitSounds` (golpe com a passiva). Cappuccino: revide `BattleFxConfig.CounterSounds` (som 105543594509038, volume 0,23 desde 27/11/2026 (era 0,45, depois 0,34 e 0,255), evento `Counter`, luta por turnos e Arena; a briga do Coliseu não tem som). Bolha do Prr Prr Aquapim: lançar e estourar, ver [Habilidade Bolha](combate.md).

#### Bolha (26/11/2026, pedido do usuário)
Habilidade nova sem brainrot ainda: no 1º ataque e a cada 4 golpes levados prende o primeiro inimigo numa bolha (atordoado até levar um golpe; o golpe que estoura tira mais 20% dele em dano verdadeiro). Detalhes em [Habilidade Bolha](combate.md).

- 26/11/2026: completar uma dificuldade não escolhe mais a próxima sozinho na tela da Torre (fica a mesma; `TowerController`).
- 27/11/2026 (pedido do usuário: Pesadelo difícil demais, o muro era o andar 179): reta final do Pesadelo (andares 175–179) +25% >> +15% de Vida e Ataque (`Stages[6].FinalBonus`); o Inferno segue com +20%. Simulado (`tower_team stage=6 level=180 stars=2 arts=1 skills=1`): talento 70/tamanho 250% passa 61% >> 97%; talento 60/tamanho 200% 24% >> 78%. Ovo da 1ª vez do Pesadelo: Prismático >> do Mestre.
- 02/12/2026 (pedido do usuário: o sorteio deu três 3★ no 176 e no 179, 1,35M e 1,23M de Poder, acima até do andar mais forte do Inferno, 1,07M): reta final do Pesadelo com quantos 3★ FIXOS por andar (`Stages[6].FinalThreeStars` = 0, 0, 2, 2, 1; campo novo, vale no lugar do `FinalStarWeights`; quem ganha a estrela é sorteado num `Random` à parte, o resto do andar fica igual). Poder 175–179: 795K, 879K, 818K, 882K, 970K (era 795K, 1,35M, 739K, 881K, 1,23M). Chefe Tung (792K, `BossStats` 0,34) não mudou.
- 02/12/2026 (pedido do usuário): Pesadelo sem o `BossStats` 0,34 no Tung do 180 (fica só o × 3,5 do `BossScaling`; Poder 792K >> 2,33M, acima do Trio Infernal, 1,07M) e artefatos dos inimigos só Míticos (`ArtifactRarities`; eram Míticos e Prismáticos). O Poder dos andares quase não mudou (o Poder só conta os artefatos de stat: Peitoral, Tridente e Sapatos). Multiplicadores que sobram fora do × 2,5/× 3,5: Inferno `ExtraStats` 0,8 em tudo, Trio `BossStats` 0,45 (era 0,315), Burbaloni 1,3 e Bombardiro 1,2.
- 02/12/2026 (pedido do usuário): Trio Infernal do 210 com `BossStats` 0,45 (era 0,315) na Vida e no Ataque: Poder 1,07M >> 1,53M (rebirth 0).
- 02/12/2026 (pedido do usuário): Tung do 180 com `BossStats` 0,45 também (igual ao Trio): Poder 2,33M >> 1,05M (com o 0,34 de antes era 792K).

- 27/11/2026 (pedido do usuário): turnos seguidos do mesmo brainrot (muita Velocidade) na luta por turnos: se o próximo turno dele começa com outro golpe corpo a corpo, ele fica na frente do inimigo (`comboContinues(key, true)` no `meleeRecover`, espera a animação acabar pelo `readyAt`) e bate de novo de lá; se o alvo de antes caiu, anda direto até o novo (`engagedOn` no `meleeWindup`), sem voltar ao lugar. Habilidade de área (onda, pneu, bombas, pulo, Napalm) no turno seguinte = volta ao lugar como antes. Arena não muda (lá todos andam livres).
- Cura (27/11/2026, pedido do usuário): `BattleFxConfig.HealSound` (132889570462667, 0,105 = altura do som de levar golpe) no evento `Heal` (Maçã Dourada, Giraffa Celeste e outras curas de habilidade; roubo de vida `Lifesteal` não toca), luta por turnos e Arena. Vários curados juntos = um som só (`UiSound.playOnce`, 0,1 s).
- 28/11/2026 (pedido do usuário): fila dos inimigos da Torre igual à dos robôs do PvP Solo: Tanks na frente (por Vida), os outros por Vida, o mais frágil atrás (`TowerRules.enemies` → `BotFormation.line` com `get`; vale para comuns, mini chefes e o time do chefe do Inferno; antes era a ordem do sorteio).

#### Prismático só com 1★ até o Pesadelo e escada em 65% (02/12/2026, pedido do usuário; vale por cima dos números de cima)
- Reclamação: Pesadelo pedia time todo Prismático e o Inferno era impossível no rebirth 0.
- **Pesadelo**: 20% de 1★ nos comuns, também na reta final (`StarWeights` 1★ 20 / 2★ 80; os 3★ fixos do `FinalThreeStars` saem só de quem tirou 2★).
- **Prismático nunca com mais de 1★ do Novato ao Pesadelo** (`TowerConfig.StarCap` { Rarity = "Secret", Stars = 1, UpToStage = 6 }): comum que tirou 2★/3★ sorteia a raridade de novo entre as outras da dificuldade (Random à parte, o resto do andar fica igual); mini chefes e chefe Prismáticos ficam com 1★ (Bombardiro, Patapim, Tung). Antes do Pesadelo não tem Prismático, então só ele muda.
- Pesadelo com os chefes ajustados para ficar tudo em ~65% do Poder de antes: `BossStats` 0,45 → 0,59, `MiniBossStats` 0,85 (novo).
- **Novato ao Muito difícil** baixaram junto (mesma escada, mesmo formato): `ExtraStats = { Base = 0.75, PerRebirth = 0 }` = Vida, Ataque e Velocidade × 0,75 = 65% do Poder. A janela do rebirth só lista dificuldade com `PerRebirth` > 0.
- **Inferno no rebirth 0**: Prismático no máximo 2★, chefes também (`NoRebirthMaxStars` { Secret = 2 }, no `TowerRules.enemies`). Do 1º rebirth em diante igual a antes (a janela do 1º rebirth avisa "Prismáticos do Inferno com 3★").
- Poder (rebirth 0), antes → depois:

| | 1º andar | média 6–24 | reta final | mini chefes | chefe |
|---|---|---|---|---|---|
| Novato | 1K → 1K | 4K → 2K | 6K → 4K | 15K/13K → 10K/9K | 39K → 25K |
| Fácil | 6K → 4K | 9K → 6K | 15K → 10K | 24K/33K → 15K/21K | 64K → 41K |
| Médio | 18K → 12K | 25K → 16K | 44K → 29K | 78K/77K → 51K/50K | 126K → 82K |
| Difícil | 97K → 63K | 76K → 49K | 149K → 97K | 204K/216K → 132K/140K | 405K → 263K |
| Muito difícil | 213K → 138K | 243K → 158K | 406K → 264K | 328K/399K → 213K/259K | 701K → 456K |
| Pesadelo | 463K → 352K | 588K → 382K | 843K → 550K | 624K/622K → 403K/403K | 1,05M → 680K |
| Inferno (rebirth 0) | 572K | 640K | 1,09M → 832K | 397K/656K | 1,50M → 971K |

- Pesadelo agora: comuns 52% Lendário, 41% Mítico, 6% Prismático (todos 1★), 1% Épico (Giraffa); 1★ 17%, 2★ 77%, 3★ 6%.

#### Auto segue para a próxima dificuldade (02/12/2026, pedido do usuário)
- Com o Auto ligado, venceu o chefe do 30 = a tela da luta mostra "DIFICULDADE COMPLETA!" (com o prêmio da 1ª vez), avisa "Auto: indo para o <próxima>" e pede o `TowerStart` da próxima sozinha (`BattleController` `Ui.nextAutoStage` + `climbNext(nextStage)`), sem formação, com o time inteiro e a Vida cheia. Continua até perder, sair ou desligar o Auto; a última (Inferno) acaba como sempre.
- A tabela de dano e o resultado que aparecem no fim são só da dificuldade em que a subida acabou (as do meio não abrem); a tela da Torre volta com essa dificuldade escolhida (`TowerController` `onBattleFinished`).
- **Casca de Coco conta habilidades** (04/12/2026, pedido do usuário): ataque ou habilidade levada conta UMA vez para sair do coco (3 pancadas do Tung = 1, golpes do Za Warudo = 1; só o 1º dano da habilidade). Turnos, PvP e Arena já faziam assim (uma por turno do oponente); a briga do Coliseu contava cada pancada e agora conta por ação (`BrawlSkills` `StrikeOptions.Action` = hora do começo da ação, levada pela fila de golpes e pelo Za Warudo; vale também para as cargas apanhando, fora do coco e do Glorbo). Texto: "até levar {1.Turns} ataques ou habilidades".
- **Sons do Za Warudo** (04/12/2026, pedido do usuário): grito = 119688469417636 30% mais rápido (`BattleFxConfig.TimeStop.StartSound`, Pitch 1,3), tempo voltando depois do último golpe = 77041878337625 (`ResumeSound`); volume 0,27 (entre a explosão e o revide do Cappuccino), 0,75 s de fade out. `Client/UI/TimeStopSound`: um começando corta o outro na hora, sem fade (luta pulada = corta). Torre, Chefão, Duelo, Arena (× `ArenaVolume`) e briga do Coliseu (só quem está nele, o 2º no último golpe).
- **Som do revide do Blueberrini** (04/12/2026, pedido do usuário): Tentáculos toca 127438224839678 e 124864876262909 juntos (`BattleFxConfig.CounterSounds.BlueberriniOctopussini.Layers`, 0,23 cada, o volume do revide do Cappuccino; `Client/UI/HitSound` toca cada camada). Torre, Chefão, Duelo e Arena.
- Aviso no servidor de dificuldade completa (05/12/2026, pedido do usuário): só Pesadelo e Inferno (`TowerConfig.AnnounceFromStage` 6); o do Super chefe continua.

- 07/12/2026: tabela de dano em grupos (`BattleDamage.Groups`): Habilidade separada por tipo no balão; Veneno junto do dano verdadeiro.
- 07/12/2026: acúmulo de veneno (bater ou apanhar) aparece na hora da pancada, não quando quem bateu volta ao lugar (`BattleController` `showReflectsNow` → `Ui.statusHandler`, evento `Shown`). Arena já era na hora.
- 08/12/2026 (pedido do usuário): **Casca de Coco** (Burbaloni) sem espinhos; ao entrar no coco ganha `Shield` (2%, cresce com estrelas pelo `PassivePower`) da Vida máxima como escudo e só sai quando o escudo quebra, no fim do turno em que quebrou (`BattleEngine` `takeTurn`; briga: `BrawlSkills` `shellBlocks`). Todos os vivos no coco = saem todos (senão travava). Mini chefe do 190 do Inferno ("Casca de Lava") com dois Cactos Prismáticos de novo. Cargas cheias = 2 (`Every` − 1, as bolinhas): encheu atacando = entra no coco no fim do mesmo ataque, já de volta no lugar (`shellFlush` no `takeTurn`); encheu apanhando = o golpe que enche acerta normal (bolinha acende nele) e ele entra no coco LOGO DEPOIS (`ShellPending` → `shellFlush`), no turno do outro (evento `Shell` com `By` = quem bateu); a tela congela quem bateu na pancada, fecha o coco (`EventTime.Shell`) e só então ele volta (`BattleController` `Ui.shellStop`). Numa rajada (Bobrito) entra no meio dela e as balas seguintes já pegam o coco. Arena em tempo real: o coco entra na hora, sem parar quem bate. Escudo do coco quebrou num golpe: sai do coco NA HORA, no meio do turno do outro (`ShellOut` com `By`, quem bateu congela; numa rajada as balas seguintes já vêm sem a redução); antes esperava o fim do turno.
- 10/12/2026 (pedido do usuário): todo brainrot cai 0,1 s depois do golpe que zera a Vida (`setBars` → `Ui.die`; Arena igual), sem esperar o evento de morte; reviver nesse meio = não cai. Toda perda de Vida/escudo pisca branco (veneno, queimadura, espinhos...); a balançada só nos golpes diretos. Som do Tung batendo em escudo −25%.

- 10/12/2026: a bolinha grande ("AGORA") passa para o próximo já na pancada de quem está jogando (`Ui.timelineDone` no impacto do `strike`; rajada do Bobrito só na última bala).

- 10/12/2026: a queda 0,1 s depois da Vida zerar só acontece se o roteiro tem o "Death" dele antes de um "Revive" (`Ui.dropsNext`); antes o Trippi Troppi e a Segunda chance sumiam vivos (golpes em alvo invisível).

- 10/12/2026: linha do tempo pelos "Turn" do roteiro (não mais pela conta de velocidade): quem joga várias vezes seguidas aparece várias vezes; anda só depois do último golpe do turno. Fotos redondas em 40 faixas com ClipsDescendants (`BrainrotImage`, o CanvasGroup caía para Frame comum e vazava).
- 11/12/2026 (pedido do usuário): **queimadura não é dano verdadeiro**: a queimadura das passivas e a Brasa viva da masmorra passam pela redução de dano que vale sempre de quem queima (DamageReduction de chance 100% + Guarda, teto de 90%; a mesma conta dos espinhos, `steadyKept` no `BattleEngine` e no `BrawlSkills`) e batem no escudo como um golpe (`hurt`; já era assim). Vale na luta por turnos, na Arena e na briga do Coliseu.
- Impactos por cima dos números (12/12/2026): `OverPopups` (BluntHit, SkillHit, Bite, ExecuteSlash) → `SpriteBurst` numa tela 2D `SpriteBursts` (DisplayOrder 62, acima da `DamagePopups` 61). Lugar do impacto: `BattleFx` `impactSpot` (Jitter para os lados, `JitterHeight` × altura para cima/baixo).
- Impacto das habilidades (12/12/2026): `BattleFx.skillHit` (animação do usuário `assets/fx/SkillHit`, `BattleFxConfig.SkillHit`) em todo dano que não é ataque básico (`event.Basic` falso), no lugar do `bluntHit`; `ExcludeFx` (Bombs, Napalm) e mordidas não tocam. Também no dano da bolha.
- Dano sofrido (12/12/2026, pedido do usuário): `Client/UI/HurtText.style(texto, cor, seu)` no `popup` da luta por turnos (lado "L"), da Arena (`visual.own`) e da briga (dono da chave): cor de dano comum (branco, reduzido, crítico, espinhos, queimadura/explosão) vira 154,16,16; cor própria (Jakalopita, Julgamento, verdadeiro, veneno) ganha "-".
- Impacto dos golpes com mais de uma animação (12/12/2026): `BluntHit.Variants` (mesmo Frames/FrameSize ou os próprios), sorteio igual entre a principal e as subidas.
- Impacto dos golpes (12/12/2026): `BattleFx.bluntHit` (animação do usuário `assets/fx/BluntHit`), menos quem corta ou morde (`BattleFxConfig.BluntHit.Exclude`); variação de lugar, fixo no mundo, 50% espelhado.
- Mordida (12/12/2026): `BattleFx.bites`/`bite` (animação do usuário `assets/fx/Bite`), 0,1 s antes da pancada; quem morde em `BattleFxConfig.Bite.Species`.

- Efeito de cura (12/12/2026, pedido do usuário): toda cura na luta por turnos e na Arena toca `Client/UI/HealFx` (2–3 cruzes, cruz grande só com cura de 18%+ da Vida máxima, brilho verde 0,45 s, 5–10 brilhos que sobem do pé). Desenhos do usuário em `assets/fx/heal` → `python -I tools/paint_heal_fx.py` → `Client/UI/HealSprites` (sem upload); números em `BattleFxConfig.HealFx` (mesmo pixel nos três: `PixelStuds`).

- 12/12/2026: toda explosão (bombas do Bombardiro, Napalm, Mártir/DeathBlast, meteoros do Caos, bolas do Vulcão, briga) solta a bolha de onda de choque do Za Warudo, sem o cinza (`BattleFx.shockSphere`, `BattleFxConfig.ShockSphere`).

- 12/12/2026: números de dano seguem o brainrot que anda de verdade, só de lado (`PopupLayer` `place`: quanto o Root andou na direção da direita da câmera); o lugar de nascer fora do centro fica; animação não move o número.
- 13/12/2026 (pedido do usuário: lutas com muito veneno e fogo ficavam paradas mostrando um tick de cada vez): queimadura, queimadura em acúmulos e veneno seguidos no roteiro saem todos juntos na tela, com uma espera só no fim (a maior do pacote; roubo de vida, carga e fim de status no meio não quebram, queda quebra). Regra em `Shared/Brainrot/DotBatch`, usada pelo `BattleController` e pela conta da duração no `BattleEngine`.
- 13/12/2026 (pedido do usuário: o Bombardiro queimava os 3 e cada um queimava no próprio turno): na luta por turnos a queimadura bate em TODO queimado a cada turno que passa, de qualquer um, todos juntos (mesmo número de ticks, só mais cedo; Arena igual a antes). Curas somadas pelo `Ui.healTotal` (roubo de vida das 3 queimaduras) = um número, um brilho verde e um efeito só (`Merged`).
- **Plaquinha da luta** (14/12/2026, desenho do usuário): 3 linhas, nome em cima, embaixo estrelas brancas + "Nv N" + ícone da mutação (`PixelIcon.snapped` à direita do texto), barra de Vida no mesmo lugar do mundo de antes (`PLATE_LIFT`; alto da plaquinha `PLATE_TOP` para os ícones de status). Balão dos stats continua com "Nome ★★ 🌈 · Nv N" (`plateTitle`). Coco do treino e Espantalho só com o nome.
- **Abertura da luta** (15/12/2026, pedido do usuário): tudo que já vale no começo entra junto com os brainrots, antes do "LUTA!" (cargas, escudo, 🛡️ redução, 🌵 espinhos, Fúria berserk, Arrancada, lentidão, linha do tempo). Lista em `CombatConfig.Opening`; `BattleController` `Ui.showOpening` (estado na hora) e `Ui.announceOpening` (textos e efeitos 0,5 s depois, com o time no chão); na Arena, `onFight` mostra durante a contagem e os textos saem no "LUTEM!". Evento novo do começo da luta = entrar na lista (conferir `lune run tools/battlesim/opening_check`). Golpe de abertura (Napalm do Bombombini) continua depois do "LUTA!".

#### Turno perdido (15/12/2026, pedido do usuário)

Quem perde a vez (atordoado, congelado ou preso na bolha) não ativa efeito de começo do turno: cura por turno (Regeneração), cura do aliado (Giraffa), Fúria, Arrancada; o bônus de "1º turno" (Julgamento de Eyros) fica para o primeiro turno que começar. Queimadura e veneno continuam batendo, e a duração dos debuffs continua descontando. Vale na Torre/PvP/Masmorra, na Arena (o que bateria preso se perde) e no Coliseu.

Código: `BattleEngine` `losesTurn`/`startOfTurn` (efeito novo de começo de turno entra no `startOfTurn`), `BrawlSkills.tick`. Conferir: `lune run tools/battlesim/lost_turn_check`.

#### Turno global (16/12/2026, pedido do usuário)
- "Turno global" = turno de qualquer um na luta. Veneno, queimadura e a Brasa viva já batiam a cada turno global; os textos e os balões dos ícones agora dizem isso (`StatusConfig` recebe `global`; só a luta por turnos manda, `Ui.globalStatus` no `BattleController`; a Arena, onde turno é tempo, fica com "turno").
- Enfraquecimento com `Global = true` no efeito `Debuff` conta turnos globais (`EndTurn` no debuff, `tickGlobalDebuffs` no começo de cada turno; `Global` no evento `Slows`). Gravidade da Vaca Saturno = 3 turnos globais. Arena não muda (vai pela hora). Conferir: `lune run tools/battlesim/gravity_check`.

- **2x salvo por modo** (17/12/2026, pedido do usuário): `Client/UI/BattleSpeed` (`get`/`set`/`modeOf`) + `data.BattleSpeed` (modo → true) pelo remote `SetBattleSpeed` (`SettingsService`). Modos em `CombatConfig.SpeedModes`: Tower, Abyss (separado da Torre), TowerBoss, Arena (PvP Solo), Dungeon, Training e Ranked (Arena Ranqueada, `ArenaBattleController`). Duelo e Arena amistosa continuam sempre 1x. Modo novo com 2x = entrar na lista.

#### Tela da luta nova (31/12/2026, desenho do usuário; no código, falta o teste no Play)
- `Client/UI/BattleHud`: botões coloridos com ícone (peças do Menu da Casa), linha do tempo numa caixa azul-marinho com a aba "AGORA", moldura amarela no da vez, setinhas e até 6 ícones, mochila da masmorra com o número de cartas e quadradinho atrás de cada artefato. Texto de botão = `BattleHud.write`, nunca `.Text`.
- 2x ligado fica verde com o certo; desligado, roxo. "Pular" perdeu o "[ESPAÇO]" do texto (a tecla continua).
- Barra do inimigo sempre vermelha (o pedaço perdido dela fica claro, atributo `TrailColor` do `HpBar`) e Vida "atual/máxima".
- Masmorra sem a faixa nem as bordas pretas.
- Ícones de pausa, continuar, 2x e pular: `tools/paint_battle_icons.py` → `assets/ui/battle`, ainda sem subir (até lá aparece o emoji). Olho e porta são os do HUD.
- A Arena Ranqueada ainda usa os botões antigos.

### Chefão da Torre

Habilidades mais fracas nele: o spec do chefe tem `SuperBoss = true` (`TowerService:FightBoss`), e efeito com `SuperBossShare` faz só essa fração do dano. Hoje: revide do Cappuccino (`DodgeRiposte`) com 0,5 = metade (só quando quem LEVA o revide é o Super chefe; o Cappuccino sendo o chefe revida inteiro, e o balão dele na tela da Torre esconde essa linha por `PassiveText.asSuperBoss`, 21/11/2026). Jakalopita: `MaxHpHitShare` 40% (60% menos, desde 20/11/2026; era 50%). Volta para Brainrot Fighter; a subida infinita está em Luta e Torre.

#### Espécie sorteada e itens (18/11/2026, pedido do usuário)
- **Treino** (18/11/2026, pedido do usuário): dificuldade já vencida neste rodízio continua com o ✅ e o botão vira "🏋️ Treinar" (cinza). A luta acontece igual, mas o servidor não paga nada: sem Cofre, sem ovo e sem Aura (`TowerService:FightBoss` `practice` = sem `OnKill`; `context.Practice`). Aviso "já está ganho" ao começar e no resultado.
- Bônus de stats voltou para 35/70/125/250% (ficou 25/50/100/200% por um momento no mesmo dia). 26/11/2026 (pedido do usuário): Médio 70% >> 100% e Difícil 125% >> 175% (35/100/175/250%). 11/12/2026 (pedido do usuário): Expert 250% >> 225% (35/100/175/225%).
- `TowerBossConfig.Bosses` virou a lista de HABILIDADES (Caçador de Escudos, Fúria sem fim): o rodízio anda uma por vez, então a habilidade sempre muda.
- Nome = nome da espécie + `Title` ("Tung Tung Tung Sahur Caçador de Escudos"). `TowerBossRules.current` já devolve o chefe montado (Id = `habilidade:espécie`).
- Itens (`Artifacts` da habilidade, raridade = `Difficulty.ArtifactRarity`: Fácil Épico, Médio Lendário, Difícil Mítico, Expert Prismático; `TowerBossRules.artifacts`, `ArtifactEffects` no spec do `TowerService:FightBoss`): Caçador de Escudos = Julgamento de Eyros + Chamas de Goes (26/11/2026; era Carapaça de Dziga + Julgamento; o que as Chamas passam do escudo para a Vida conta como golpe em quem TEM escudo, ×0,25: o Caçador decide pelo escudo de antes do golpe no `rollDamage`); Fúria sem fim = Chamas de Goes + Lâmina de Dante. A tela mostra os nomes embaixo da habilidade.

#### Como funciona
- **16/12/2026 (pedido do usuário): só abre depois de completar o Inferno da Torre pela 1ª vez** (`TowerConfig.endgameOpen(dados)` = `TowerStages` ≥ `EndgameStage` (7) ou 1+ rebirth, que zera a Torre mas só dá quem completou o Inferno). Trancado: cadeado no lugar do emoji da aba, letra apagada e balão "Complete a última dificuldade da Torre para liberar" (`TowerController` `addTabLock`); o servidor recusa com o mesmo texto (`TowerService:FightBoss`). O mesmo vale para o Abismo e a [Mina](mina.md).
- A tela da Torre tem duas abas no alto: **🗼 Torre infinita** (a subida de sempre) e **👑 Chefão**.
- A cada **3 dias** entra um chefe da lista (rodízio). Cada chefe é um brainrot **3★**, com a habilidade da espécie e **mais uma habilidade só dele**.
- **4 dificuldades**: Fácil (nível 50), Médio (100), Difícil (150) e Expert (200).
- **Prêmio**: o limite do Cofre sobe **para sempre**: Fácil +1000, Médio +2000, Difícil +4000, Expert +10000 (20/11/2026, pedido do usuário: metade; desde 17/11 era 2000/4000/8000/20000). Quem já ganhou o bônus antigo continua com ele (fica salvo em `VaultBonus`). E um **ovo garantido** na mochila (13/11/2026, pedido do usuário; `Difficulties[i].Egg`): Fácil Ovo Épico, Médio Ovo Lendário, Difícil Ovo Mítico, Expert Ovo Prismático.
  - Vencer uma dificuldade conta as mais fáceis como vencidas e paga o prêmio delas também. Ex.: vencer o Difícil direto dá +7000 e os ovos Épico, Lendário e Mítico.
  - O prêmio vale uma vez por dificuldade **em cada rodízio**; no rodízio seguinte dá para ganhar de novo.
- A luta usa o time com a árvore de skills (escudo, crítico etc. da [Árvore de skills](terreno.md) valem), ao contrário da subida.

#### Chefe de teste: Tralalero Caçador de Escudos
- Tralalero Tralala 3★, talento 50% em tudo, **Vida, Ataque e Velocidade ×3** (luta sozinho contra 3; até 10/11/2026 era só a Vida).
- Habilidade extra **"Caçador de Escudos"**: +225% de dano em quem está sem escudo (×3,25 desde 21/11/2026, pedido do usuário; era +150% ×2,5, e +300% até 06/11/2026) e só 25% do dano em quem tem escudo (desde 17/11/2026; 14/11 era 15%, antes 20%). Obriga a levar escudo no time.
- Poder dele: ~1,6M no Fácil (nível 50) até ~3,6M no Expert.

#### Onde está no código
- Números: `Shared/Config/TowerBossConfig` (`RotationDays`, `Epoch` = 06/11/2026 00:00 UTC, `Difficulties`, `Bosses` com `Skill.Effects`, `StatMultiplier`, `Talent`, `Tip`).
- Contas iguais no servidor e no cliente: `Shared/Brainrot/TowerBossRules` (`current`, `stats`, `cleared`, `rewardFor`).
- Servidor: `TowerService:FightBoss` (remote `TowerBossFight`(1–4)); dados `TowerBoss = { Period, Cleared }` e `VaultBonus` (somado ao limite do Cofre em `ShowcaseService`, depois do % da árvore).
- Motor da luta: efeito novo `ShieldHunter` (`NoShieldMultiplier`, `ShieldMultiplier`) no `BattleEngine`; o golpe mostra o nome da habilidade quando acerta alguém sem escudo.
- Tela: aba "👑 Chefão" no `TowerController` (modelo girando, habilidades, dica, 4 cartões com "⚔️ LUTAR" ou "✅ Vencido", tempo até trocar de chefe). Luta com título "👑 CHEFÃO · FÁCIL" e a faixa de vitória mostra o prêmio. Atalho: `PlayerGui.Tower:SetAttribute("Open", "Boss")`.

#### Falta
- Mais chefes, com as mecânicas que o usuário vai passar.
- O painel de Melhorias ainda mostra o limite do Cofre sem o `VaultBonus` (a placa do Cofre já mostra certo).

#### Patapim da Fúria Sem Fim e botão "Mudar chefão" (15/11/2026, pedido do usuário)
- Chefe novo na lista `TowerBossConfig.Bosses` (2º): `EndlessFuryPatapim`, Brr Brr Patapim com as mesmas regras do Tralalero (3★, talento 50%, stats × 3). Habilidade **Fúria sem fim**: +10% de Ataque (= de dano) a cada turno de QUALQUER um na luta (dele, do seu time, tanto faz), sem teto (`AttackStacking` PerTurn 0.1, Max 1e9, `EveryTurn = true`: o `BattleEngine` sobe no começo de todo turno; 15/11/2026, era +20% só nos turnos dele), mais a habilidade da espécie. Com 2 chefes o rodízio alterna; o de 15/11 a 18/11/2026 (rodízio 3) já é o Patapim.

- 15/11/2026 (pedido do usuário):
  - **Stats a mais por dificuldade** (18/11/2026: Fácil +25%, Médio +50%, Difícil +100%, Expert +200%; antes): Fácil +30%, Médio +60%, Difícil +90%, Expert +120% (15/11/2026, pedido do usuário; eram 15/30/45/60%) em Vida e Ataque (na Velocidade só 40% dele desde 21/11/2026, `SpeedBonusShare`; de 18 a 21/11 nada) (`TowerBossConfig.Difficulties[n].StatBonus`, somado no `TowerBossRules.stats` por cima do × 3). Continua com 3 estrelas, nível 50/100/150/200, a habilidade da espécie e a habilidade do rodízio.
  - **Fúria sem fim** também dá **5% menos dano recebido a cada turno** (de qualquer um), até o teto universal de 90% (`GuardPerTurn` 0.05, `GuardMax` 0.9 no `AttackStacking`; campo `Guard` da unidade no `BattleEngine`, aplicado no `rollDamage`). Teto universal de redução de dano: `CombatConfig.MaxDamageReduction` 0.9, para tudo somado (passiva, árvore, artefato, Fúria), no `BattleEngine.rollDamage` e no `BrawlSkills`. Na tela: evento `Buff` com `Stat = "Def"` → ícone `StatusConfig.DefUp` e "🛡️ DEFESA +N%".

- **Jakalopita contra o chefão** (15/11/2026, pedido do usuário): 50% de eficácia (`ArtifactConfig.MaxHpHitBossShare`, `MaxHpHitShare` no spec do chefe pelo `TowerService`). Só o chefão do rodízio; os chefes da Torre levam inteiro. **20/11/2026**: 40% (60% menos), pedido do usuário.

- 20/11/2026 (pedido do usuário): na aba Super, a habilidade e o poder do chefe mostram só o nome com ℹ️; a explicação aparece no balão (`HoverTip`, mouse em cima ou toque). Artefatos numa linha própria embaixo.

- 21/11/2026 (pedido do usuário): na aba do Super chefe a habilidade do rodízio fica sempre escrita (nome + explicação); a habilidade própria do brainrot só aparece no balão com o mouse (ou toque) em cima do modelo do chefe. Sem os "ℹ️".
- 21/11/2026: balão da habilidade em cima do Super chefe (aba Chefão da Torre) com os números das estrelas dele (`PassivePower.passive(espécie, boss.Stars)`, título com "3★"); antes mostrava a de 0★.

### Abismo

Fica na janela da Torre, ao lado de Luta e Torre e do Chefão da Torre.

Pedido do usuário em 05/12/2026: uma aba nova na Torre, uma torre sem fim que fica cada vez mais difícil, com ranking semanal global.

#### Regras do usuário
- **16/12/2026 (pedido do usuário): só abre depois de completar o Inferno da Torre pela 1ª vez** (`TowerConfig.endgameOpen(dados)` = `TowerStages` ≥ `EndgameStage` (7) ou 1+ rebirth, que zera a Torre mas só dá quem completou o Inferno). Trancado: cadeado no lugar do emoji da aba, letra apagada e balão "Complete a última dificuldade da Torre para liberar" (`TowerController` `addTabLock`); o servidor recusa com o mesmo texto (`AbyssService:StartRun`). O mesmo vale para o Chefão da Torre e a [Mina](mina.md).
- Andar 1: 1 Comum e 2 Incomuns, nível 30, teto de talento 30%.
- Cada andar mais forte que o de antes, **sem multiplicador**: só nível, talento, raridade, estrelas, mutação e tamanho dos brainrots.
- Chefe a cada 10 andares: um brainrot só, enorme, uns 15–30% mais forte que o andar de antes, achado do jeito natural (raridade, estrelas, mutação, talento e tamanho no mesmo nível do andar).
- A cada 50 andares: um **trio** de chefes.
- Do 200 em diante: só Míticos e Prismáticos (mais Prismáticos), todos 3★, 80% Arco-íris e 20% Dourado, talento 70%, nível 200. Os andares só são sorteados, todos com a mesma força. Só o tamanho dos comuns sobe até o 241 e os chefes crescem 20% a cada chefe.
- **Tamanhos** (05/12/2026, pedido do usuário): comuns com 350% no 200 e 400% no 241 (ponto novo do `Waypoints` no 241; o tamanho dos pontos até o 200 subiu junto: 0, 40, 85, 130, 175, 220, 265, 310, 350; do 200 em diante sem o ± 20). Chefes (sozinho e cada um do trio): de 50% no andar 10 subindo em linha reta até **500%** no 150 (`AbyssConfig.BossSize` From/Start/To/Size; pedido do usuário: com 500% desde o 10 os chefes do 10 e 20 passavam da janela; testei começar em 0, 50 e 100%: todos ficam na janela, 50 deixa o talento mais perto do andar), 500% até o 200; do 210 em diante +20% a cada chefe (`SizeGrowFrom` 210, `SizePerBoss`, `AbyssRules.bossSize`): 210 = 520%, 250 = 600%, 400 = 900%. (O usuário passou o começo para o 170 e voltou no mesmo dia: o que faltava era o ×3 abaixo.)
- **Chefe sozinho = ×3** (05/12/2026, regra do usuário que tinha ficado de fora: "como ele é solo, ele ia ser 3x mais forte na vida e no ataque e a speed dele ia ser igual e a partir do 200 ia começar a aumentar até 50% no máximo"): parecido com os brainrots do andar de antes, Vida e Ataque × 3 (`AbyssConfig.BossStats`, `AbyssRules.bossStats`, aplicado no `statsOf`), Velocidade igual até o 200 e depois +2,5% por chefe até +50% (`BossSpeed`: 210 = +2,5%, 300 = +25%, 410 em diante = +50%). O trio não tem ×3; Velocidade pelo `TrioSpeed`. O `solveBoss` conta com o ×3 (Poder × 3).
- **Começo escolhido** (05/12/2026, pedido do usuário; era um andar depois do último chefe vencido): clicar em qualquer andar do poço de 1 até o que parou o seu melhor da semana (`WeekBest + 1`) escolhe onde a descida começa (`AbyssConfig.startRange`, o servidor confere; andar mais fundo = aviso "Chegue até o andar N"); o andar de começo (o que você vai continuar) fica SEMPRE no topo do poço (pedido do usuário): clicar faz o andar subir até lá (0,35 s, `slideToStart`) e abrir a aba desce até ele (`playDescent`; se o poço ainda não tem tamanho ao abrir, desce assim que tiver, `pendingDescent`). Ao abrir, o padrão é onde a última descida parou (`data.Abyss.LastFloor`: venceu = o próximo, perdeu/saiu = aquele). Começar num chefe: o andar dele fica grande com "▶ 👑 N" e o modelo dentro do cartão (sem passar por cima do andar de cima).
- **De 10 em 10** (09/12/2026, pedido do usuário): o começo só pode ser 1, 11, 21, 31... (`AbyssConfig.StartStep`, `snapStart`/`isStart`; nunca direto num chefe). O último é o `WeekBest + 1` arredondado para baixo e o padrão é o `LastFloor` arredondado (`startRange`); o servidor recusa outro andar. Rodapé do poço maior: botão "⚔️ DESCER: ANDAR N" + Auto numa linha (folga de 16 entre eles, sem se encostar com o mouse) e, embaixo, as setas ◀ ▶ (`PixelUI.arrow` girada) que andam 10 andares (cinza no limite); clicar num andar ainda escolhe, valendo o começo da dezena dele.
- **Check verde em todo andar já passado na semana** (09/12/2026, pedido do usuário; antes só nos chefes vencidos).
- Recorde marcado. Ranking semanal **global** na aba: os 20% de cima de quem jogou na semana ganham 100K 💎; os 5% de cima ganham 250K 💎 e o título **Governador do submundo** embaixo do nome. O ranking fecha e zera toda semana. (05/12/2026, pedido do usuário: era Top 1000 e Top 100, virou Top 20% e Top 5%.)

#### Como funciona
- Números em `Shared/Config/AbyssConfig`; inimigos de cada andar em `Shared/Brainrot/AbyssRules` (igual no servidor e no cliente).
- Até o 199, os andares comuns seguem pontos de mistura (`Waypoints`, a cada 25 andares, em linha reta entre eles): pesos de raridade, estrelas, chance de Dourado/Arco-íris e tamanho. Nível e talento sobem em linha reta (30 → 200 e 30% → 70%).
- Cada andar comum sorteia 24 times naturais (`Candidates`). A curva é a mediana deles, alisada por 4 andares para cada lado e subindo pelo menos 0,4% por andar. Fica o time mais perto da curva e o tamanho dos três sobe ou desce junto até o Poder bater, sempre acima do andar comum de antes.
- Chefe: tamanho fixo em 500%; o `solveBoss` procura a raridade, as estrelas, a mutação e o talento (0 a 100, de 1 em 1, conta ao contrário pelo `talentFor`) que dão o Poder do andar de antes × um número sorteado entre 1,15 e 1,3 (aceita 3% de erro, `Jump.Near`). Prefere o mais perto do jeito do andar: raridade (a melhor do andar; trio uma abaixo) pesa mais, depois estrelas, mutação e talento. Por isso o talento dos chefes pula (10 = 11%, 60 = 97%).
- Do 200 em diante: andares comuns = sorteio do último ponto. Chefes = Prismático, 3★, Arco-íris, talento 100, espécie sorteada. `SizeConfig.NpcMax` subiu para 100000 e o modelo na luta para de crescer em 500% (`SizeConfig.BattleVisualMax`).
- Antes do ×3 (mesmo dia) o chefe sozinho só crescia no tamanho e ficava fraco do 170 em diante (Tung do 170 tinha 63% da Vida do andar de antes).
- **Velocidade só do trio** (05/12/2026, pedido do usuário: "controle melhor"): +10% a cada trio do 200 em diante, teto +50%: 200 = +10%, 250 = +20%, 300 = +30%, 350 = +40%, 400 em diante = +50% (`AbyssConfig.TrioSpeed`, `AbyssRules.bossSpeed`; o `solveBoss` do 200 conta com ela: Poder × √(1 + bônus)). A aba mostra "⚡ +X% de Velocidade" no próximo trio.
- **Artefatos** (05/12/2026, pedido do usuário: "no 200 todos já terem artefatos prismáticos ... no andar um todos tenham um único artefato comum"): todo inimigo tem artefato (`AbyssConfig.Artifacts`). Raridade de Comum no andar 1 até Prismático no 200, em linha reta pela ordem (a fração = chance da seguinte; ~33 andares por raridade); 2º artefato com chance de 0% no andar 1 até 100% no 100. Tipo pelo papel da espécie como na Torre e no PvP (`TowerRules.pickArtifacts`, pesos do `BattleTagConfig`, fixos primeiro); também com os dois Prismáticos (sem dupla pronta desde 15/12/2026). O % de Vida/Ataque/Velocidade deles entra no Poder (a curva e o `solveBoss` contam: base × √Π(1 + %)). `abyss_check` mostra os artefatos entre colchetes. Conta no Studio: chefes do 10 ao 200 ficaram entre +16% e +29%; números atuais na tabela de baixo.
- A curva leva uns 0,3 s para montar: `AbyssRules.prepare` monta aos poucos (um pedaço por quadro) no começo do servidor e 5 s depois de entrar no jogo.
- Conferir: `lune run tools/battlesim/abyss_check [último] [primeiro]` (inimigos e Poder de cada andar, saltos dos chefes, Velocidade a mais, andares que não subiram). **Atenção**: o Lune usa um `Random` de mentira (`tools/battlesim/loader.luau`), então os sorteios (espécies, times) saem diferentes do jogo; as regras valem igual, mas os números exatos só no Studio (`loadstring` do `AbyssRules` no `execute_luau`, com um `require` falso).

##### Chefes no jogo (05/12/2026, medido no Studio; chefe sozinho ×3 de Vida e Ataque, tamanho 50% no 10 → 500% no 150)
| Andar | Chefe | Tamanho | Salto de Poder |
|---|---|---|---|
| 10 / 20 / 30 | Raro 0★, talento 10 / 28 / 45 | 50 / 82 / 114% | +28% / +26% / +28% |
| 40 / 50 (trio) | Épico 0★ / Raros 0★ | 146 / 179% | +21% / +29% |
| 60 / 70 / 80 / 90 | Épico 1★ / Épico 1★ / Lendário 0★ / Mítico 0★ | 211–307% | +17% a +23% |
| 100 (trio) | Lendários 2★ | 339% | +27% |
| 110 a 140 | Prismático 0★ a 2★ | 371–468% | +17% a +28% |
| 150 (trio) | Míticos 2★ Arco-íris | 500% | +24% |
| 160 a 190 | Prismático 3★ (Dourado no 180/190) | 500% | +19% a +23% |
| 200 (trio, +10% vel.) | Prismáticos 3★ Dourado | 500% | +25% |
| 210 a 260 (sozinho) | Prismático 3★ Arco-íris, talento 100, espécie sorteada | 520–620% | +20% a +98% |
| 250 / 300 / 400 / 500 / 600 (trio) | Prismáticos 3★ Arco-íris | 600 / 700 / 900 / 1100 / 1300% | +60% / +98% / +124% / +130% / +131% |

Do 10 ao 200 todos os chefes ficam entre +17% e +29%.

Limites que ficaram (avisado ao usuário, 05/12/2026):
- **Chefes depois do 200** (05/12/2026, pedido do usuário: "ignore realmente o poder em si, alguns brainrots prismáticos são mais fortes que outros mesmo com poder menor ... a partir do 200 vai aumentando fixo 20% do tamanho por boss"): máximo natural (Prismático 3★ Arco-íris, talento 100, espécie sorteada, ×3 no sozinho, Velocidade a mais) no tamanho 500% + 20% por chefe (`AbyssRules.bossSize`, `solveLateBoss`): 210 = 520%, 250 = 600%, 300 = 700%, 400 = 900%, 500 = 1100%. Sem olhar o Poder (passou por versões no mesmo dia: ajustar 15–30% pelo tamanho, crescer o que precisasse para passar o chefe de antes; o usuário não quis nenhuma).
- **No máximo 1 Mítico por time** do 200 em diante (`AbyssConfig.LateMaxMythic`, no `rollTeam`; o 2º Mítico sorteado vira Prismático). Studio, 201 ao 600: nenhum andar com 2.

#### Servidor (`Server/Services/AbyssService`)
- Remotes: `AbyssStart` (andar? de 1 a `WeekBest + 1`, de 10 em 10 desde 09/12/2026; sem andar = `data.Abyss.LastFloor`), `AbyssNext`, `AbyssLeave` (tabela de dano), `AbyssBoard(hora?)` (ranking; hora igual à da lista do cliente = só a posição dele).
- Usa as peças da Torre (`TowerService.Kit`): Aura por inimigo na hora, tabela de dano, "fôlego" entre lutas, perto da entrada da Torre. Contexto da luta = o da Torre (`Mode = "Tower"`, `Abyss = true`): o `BattleController` pede `AbyssNext` sozinho, mostra "🕳️ ABISMO · ANDAR N", "👑 CHEFE DO ABISMO" ou "👑 TRIO DE CHEFES" e o "💚 Time curado".
- **Diamantes por chefe** (05/12/2026, pedido do usuário: "a cada 10 andares você ganha 1500 diamantes"): chefe ou trio vencido = +1.500 💎 (`AbyssConfig.BossDiamonds`), só quando o andar passa do recorde da semana (`WeekBest`): cada chefe paga uma vez por semana, e o rebirth não paga de novo (ele mantém o `WeekBest`; pedido do usuário de novo em 05/12/2026: rebirth nunca deixa pegar as recompensas de novo). Aviso "💎 +1,5K" junto do "✅ Andar N!" (`context.BossDiamonds`); a aba mostra "+1,5K 💎" ao lado do andar do próximo chefe enquanto ele ainda paga.
- Vitória cura 15% da Vida de quem está de pé; depois de chefe ou trio, 50%. Andar vencido conta na missão de vitórias da Torre (`Statistics.TowerWins`).
- Uma subida por vez: começar o Abismo encerra a da Torre e vice-versa (`TowerService:Cancel`, `TowerService.StartHooks`). Rebirth e Correio esperam a subida acabar.
- Dados `data.Abyss`: `Record` (para sempre), `Week`/`WeekBest`/`WeekBestAt` (semana), `LastFloor` (onde a última descida da semana parou; era `Checkpoint` até 05/12/2026), `Pending` (semana → andar, esperando o prêmio), `TitleUntil`.
- **Ranking**: OrderedDataStore `AbyssTop_v1_<semana>`, valor = andar × 10.000.000 + segundos que faltavam para a semana acabar (empate = quem chegou antes). Grava no máximo a cada 20 s (e no fim da subida e ao sair). Cada servidor relê o Top 1000 a cada 150 s (10 páginas de 100); quem está online entra com o valor mais novo. Nomes pelo `UserService` de 200 em 200.
- **Semana**: segunda 00:00 de Brasília (`AbyssConfig.Week.Epoch`, 7 dias). Virou: o recorde da semana vai para `Pending`, o `WeekBest` e o `LastFloor` voltam a zero. A subida que começou na semana anterior acaba no próximo andar.
- **Prêmios por porcentagem** (05/12/2026): cada jogador soma 1 no total da semana (DataStore `AbyssCount_v1`, chave = semana; uma vez, ao gravar no ranking pela 1ª vez, marca `data.Abyss.CountedWeek`). Última posição premiada = total × 5% / 20%, para cima, no mínimo 1 (`AbyssConfig.lastRank`/`rewardFor(posição, total)`). A aba mostra "N jogando" e pinta de roxo quem está nos 5%.
- **Prêmios**: 5 min depois de fechar (`RewardDelay`), o primeiro servidor que chega lê o ranking até a última posição premiada (esperando a cota do `GetSortedAsync`; 100 por página) e grava a pontuação mínima de cada prêmio em `AbyssCutoff_v1` (UpdateAsync: fica o primeiro, todos usam o mesmo). Cada um recebe pela pontuação dele (`Pending` = semana → pontuação; número menor que 10.000.000 = andar, do formato antigo), então vale também para quem ficou fora do Top 1000 da aba. Quem está online recebe na hora; quem não está, ao entrar (até 8 semanas). Trava contra pagar duas vezes (a semana sai do `Pending` antes do pagamento). Aviso na tela com a posição (ou "no Top X%" fora do Top 1000).
- **Título**: Top 5% ganha `TitleUntil` = a semana seguinte inteira. Atributo `AbyssTitle` no Player → `Client/Controllers/AbyssTitleController` (texto roxo 👑 logo acima da cabeça, embaixo do nome do Roblox; some com peixe ou ovo na cabeça).

#### Tela (`Client/UI/AbyssPage`)
- Terceira aba da janela da Torre (`TowerController`): "🗼 Torre", "👑 Super chefe", "🕳️ Abismo". Atalho: `PlayerGui.Tower:SetAttribute("Open", "Abyss")`.
- Esquerda (refeita em 05/12/2026, pedido do usuário: as 3 caixinhas, o "próximo chefe" e as regras eram feios e sem nexo; "uma torre que vá descendo"): o **poço do Abismo**, andares empilhados descendo até o escuro (`buildShaft`/`refreshShaft`). Em cima o último chefe vencido ("👑 20 ✔", ou "Entrada"); os 9 andares até o chefe (o de começo roxo com "▶" e a foto do jogador; os já alcançados na semana mais claros; 💀/🚪 onde a última descida acabou); o andar do chefe grande, com o chefe (trio = três) em pé passando por cima do andar de cima, "👑 30", "+1,5K 💎" enquanto paga, nome, raridade/estrelas/mutação, tamanho (+ ⚡ do trio), Poder dele e o seu; embaixo 2 andares sumindo na neblina. Abrir a aba = o poço desce até o lugar (0,9 s). Altura das partes pela altura da janela (`measure`). **Rola sem fim** (05/12/2026, pedido do usuário): `ScrollingFrame` da entrada (andar 0) para baixo, chefes vencidos baixos como os outros andares, chefes do começo para baixo grandes; só os andares a até 30 do que está à vista existem (`NEAR_FLOORS`, `syncCards`; longe = o cartão e o modelo do chefe somem), a lista cresce 100 andares quando chega perto do fim. Posições por conta (`yOf`/`floorAt`); quanto rolou vem do `Anchor` (vale com UIScale). Cartões com folga de 3 da parede e entre si; o seu andar mais alto e com o contorno no espaço dos vizinhos. Sem recorde, regras ou texto de resultado (recorde novo vira aviso). Embaixo "⚔️ DESCER: ANDAR N" + Auto.
- Direita: ranking da semana (contagem até fechar, prêmios, "Você: #N"), lista de até 1000 linhas desenhada só no pedaço à vista (26 linhas reaproveitadas), a sua em azul, Top 5% com o número roxo ("Você: #N · andar · Top 5%").

- "Abismo: +10 andares" (`AbyssSkip`, `DevConfig.AbyssSkipFloors`): recorde, semana e recomeço no último chefe.
- "Abismo: zerar" (`AbyssReset`): tudo do jogador e a linha dele no ranking.
- "Abismo: título liga/desliga" (`AbyssTitle`): ver o título embaixo do nome.

#### Escolhas minhas (mudar se o usuário quiser)
- Semana começa segunda 00:00 de Brasília; título dura a semana seguinte.
- Toda semana só o andar 1 (junto com o ranking). No rebirth o padrão volta ao andar 1 (os brainrots voltam ao nível 1), mas o recorde e o melhor da semana ficam: dá para escolher qualquer andar até lá e os chefes já vencidos não pagam de novo.
- O Abismo dá Aura como a Torre (inimigo derrotado); diamantes só nos chefes (1.500, uma vez por semana cada) e no ranking.
- Pontos de mistura entre o andar 1 e o 200 (Waypoints).
- 14/12/2026 (pedido do usuário): com rebirth E título do Abismo, o ícone do rebirth sobe um pouco e o título fica colado embaixo dele (acima do nome do Roblox): os dois presos no mesmo ponto `PAIR_LIFT` 3,9 (base do ícone com `SizeOffset` 0,5; topo do título com −0,5), nunca encavalam de perto ou de longe (`RebirthBadgeController`, `AbyssTitleController`).

### Portal da Masmorra

Modo de lutas 3x3 por salas, com cartas de vantagem depois de cada Guardião (09/12/2026, pedido do usuário). Prêmios desde 10/12/2026 (baú, chaves, estilhaços e loja; ver Prêmios). Volta para Brainrot Fighter; luta por turnos em Luta e Torre.

#### Como funciona
- Entrada pelo portal do Blender à direita da Torre ([Portal](fluxo.md), `Map/Portal`, prompt no `PromptPoint`, Panel "Dungeon") → janela só com as 3 dificuldades lado a lado (Fácil, Médio, Difícil; Poder recomendado e recorde). Clicar numa abre a tela da luta na sala da masmorra, sem inimigos, e o time é montado ali (09/12/2026, pedido do usuário):
  - seu time à esquerda no palco (`BattleController:Prepare` com `Mode = "Dungeon"`, `Enemies = {}`; `Team` com buraco = lugar vazio); arrastar troca os lugares, clicar num brainrot escolhe o lugar dele (`OnOrderChanged(ordem, lugar)`);
  - à direita, onde ficariam os inimigos, o painel `DungeonPrep`: abas Assassino/Lutador/Tanque (quem está em cada; clicar escolhe o lugar, serve para lugar vazio), "Seu poder · recomendado", pesquisa, "Por função"/"Por poder" e a grade dos brainrots no jeito da grade de escolher o brainrot do pedestal (estrela, tamanho, nome na cor da raridade, "Nv · %"); clicar num põe no lugar escolhido (`BattleController:SetPrepareTeam` refaz o time no palco);
  - marcas no palco: o nome da função embaixo de cada brainrot e, no do lugar escolhido, o círculo de luz no chão na cor da função (etiqueta `AreaRing` com `RingFollow`) e a seta vermelha do tutorial indo e voltando em cima (`startMarks`/`stopMarks`, `BattleController:PrepareUnits`);
  - "⚔️ ENTRAR" = `DungeonStart`; sem ninguém ou com brainrot fora de casa o aviso fica no painel e a tela continua; "Voltar" volta para a janela.
- Formação com nome por lugar: Tanque na frente, Lutador no meio, Assassino atrás. Função pelas etiquetas do `BattleTagConfig` (Tank; AoE ou sem etiqueta; SingleTarget/MultiHit).
- Salas uma atrás da outra no mesmo palco (`Map/DungeonStage`, sala escura fora da ilha; no Play vai para o ReplicatedStorage). Venceu: cura 15% da Vida máxima. Quem cai fica caído até a masmorra acabar.
- Sem Auto e sem Pular; 2x e Pausar podem.
- Guardião a cada 5 salas. Venceu: "Escolha sua vantagem" com 3 cartas (Comum, Raro, Lendário, Prismático; ver "Raridade das cartas"). Último golpe nele: 1 s de câmera lenta com ele tombando; no fim dela o prêmio voa para o baú (ver Prêmios).

#### Prêmios (10/12/2026, pedido do usuário)
Ideia escolhida pelo usuário: "saque que você leva para casa". Números em `DungeonConfig.Chest/Keys/Shards/Shop/ChestFx`, contas em `DungeonRules` (`chestLoot`, `chestCap`, `chestAdd`, `shardsFor`, `chestKept`, `keys`, `spendKey`).
- **Baú da masmorra**: cada Guardião vencido põe 💎 e 💰 no baú, FIXOS e exponenciais pela profundidade (N-ésimo Guardião = base da dificuldade × 1,25^(N−1) desde 10/12/2026, era 1,5; base Fácil 30 💎/55K, Médio 60/165K, Difícil 150/1,1M; 💎 do Difícil 150 desde 11/12/2026, era 120; moedas −45% em 11/12/2026, eram 100K/300K/1M). Não olha o Cofre. Moedas × o multiplicador de moedas do jogador na hora em que o Guardião enche (11/12/2026, pedido do usuário; antes fixas): o baú mostra já multiplicado, o teto (2B no Difícil) vale em cima disso e abrir paga sem multiplicar de novo.
  - **Teto por baú** (10/12/2026, pedido do usuário: time forte demais no Fácil não pode render mais que o Difícil): Fácil 2.500 💎 e 25M, Médio 5.000 💎 e 50M, Difícil sem limite (`DungeonConfig.Chest.Cap`, `DungeonRules.chestCap`/`chestAdd`). Chegou no teto = aquele prêmio para de crescer e o baú mostra "MÁX" do lado; o voo só leva o que entrou de verdade (`context.ChestAdded`). Abriu, o baú volta a zero e pode encher de novo (cada abertura gasta uma chave). Fácil bate os 2.500 💎 no 10º Guardião (sala 50) e os 25M no 12º (sala 60); Médio os 5.000 💎 na sala 50 e os 50M na 55. Estilhaços têm teto próprio (ver Estilhaços).
  - Fim da câmera lenta do Guardião: o baú (imagem do usuário) aparece no alto da tela, embaixo da faixa preta, com as chaves do lado; 💎 (na tela) e moedas 3D (a malha das moedas do Cofre) saem do corpo e voam para ele; a cada uma que entra o baú cresce, brilha e solta brilhinhos, e o valor embaixo dele sobe.
  - Depois o baú vai para o meio da tela, ANTES das cartas: "🔑 ABRIR" (gasta 1 chave e paga tudo; o baú esvazia e o botão vira "SAIR", não é obrigado a sair; botão vermelho sem chave, com o tempo das próximas) e "CONTINUAR ▶" (cartas e segue; o baú continua enchendo). Abrir: o baú treme na hora (antes da resposta do servidor), pula, brilha e o prêmio sai voando.
  - Caiu ou saiu no meio (10/12/2026, pedido do usuário; era metade do baú): o baú não aberto fica para trás. Antes da tabela de dano aparece "Você ganhou" (`DungeonChest.summary`) com os 💎/💰 dos baús abertos na descida (só se abriu algum) e os estilhaços (`run.Earned`, `context.Earned`/`DungeonLeave` `Earned`), e OK.
- **Chaves**: +2 a cada 3 h, contando fora do jogo, até 6 (conta nova cheia; `data.DungeonKeys` = { Count, At }: o relógio para quando está cheio e começa ao gastar). Chip com a imagem da chave e "4/6" ao lado dos 💎 no canto de cima à esquerda (balão com o tempo das próximas). Na masmorra só aparecem do lado do baú, do Guardião morto até escolher.
  - **Chaves da descida** (14/12/2026, pedido do usuário): ao entrar a descida guarda as chaves que você tem (`run.Keys`, atributo `DungeonRunKeys` → `DungeonChest.keysNow`); abrir o baú gasta delas (e da conta). Salvar e sair guarda as que sobraram: as que chegarem enquanto está fora só valem numa descida nova (salvou com 0 = continua com 0). "Sem chaves nesta masmorra!".
- **Estilhaços** (moeda verde da masmorra, `data.DungeonShards`): todo Guardião dá na hora, sem chave (base Fácil 2, Médio 5, Difícil 10 desde 10/12/2026 (era 4/8/16), × 1,25 por Guardião). Teto por descida (10/12/2026, pedido do usuário): Fácil 150, Médio 300, Difícil 1.000, os três na sala 80 (16/12/2026; de 14 a 16/12 o Difícil chegava na 100) (`DungeonConfig.Shards.Cap`, `DungeonRules.shardsAdd` com `run.Earned.Shards`); o Guardião que chega no teto dá só o que falta e, depois da sala 80, todo Guardião dá um número fixo, sem teto: Fácil 8, Médio 20, Difícil 50 (`Shards.After`, 16/12/2026, pedido do usuário). Na tela: estilhaços (imagem do usuário) explodem do corpo e voam para um contador que aparece no canto de cima à direita e some 1 s depois do último.
- **Loja do portal**: painel à direita da janela do portal (como a roleta da Peixaria), 6 itens à mostra sem rolar (Caixa de iscas 150 desde 10/12/2026 (era 90, antes 60), Bala Rara 400, Cogumelo Gigante 900, Pó Mutante 1.200, Spray Dourado 3.000, Spray Arco-íris 7.000 estilhaços desde 11/12/2026 (eram 2.000/5.000); os outros desde 10/12/2026, eram 200/500/600), saldo no alto, botão vermelho sem estilhaços, compra mostrada na hora. Sem estoque nem limite; vai para a aba Itens. Só perto do portal.
- Imagens do usuário (WebP com transparência, convertidas pelo canvas do navegador): `assets/ui/dungeon/Bau.png`, `Chave.png`, `Estilhaco.png` (ids em `DungeonConfig`).
- Ficam de fora do rebirth (campos novos fora da lista do `RebirthService`).

#### Poder dos inimigos
- Poder recomendado da dificuldade = 3 × o Poder médio de Lendários 1★ nível 100 / Míticos 1★ 150 / Prismáticos 1★ 200, com talento 100 e tamanho 321% (o dos inimigos na sala 10) = o Poder do **Guardião da sala 10**.
- Linha reta: Guardião da sala N = recomendado × N ÷ 10 (sala 20 = 2x, sala 30 = 3x).
- Salas comuns: 85% da linha na sala delas, no mínimo 30% do recomendado (`DungeonConfig.Rooms`). Vida e Ataque acertam o Poder; Velocidade +1% por sala.
- Inimigos 100% aleatórios: qualquer espécie no Fácil e no Médio, só Épico para cima no Difícil (`Enemies.MinRarity`). A raridade não muda a força.
- Talento e tamanho (09/12/2026, pedido do usuário): todos os inimigos com talento 100 nos 3 stats e tamanho 250% na sala 1 subindo em linha reta até 400% na sala 20 (e 400% dali em diante; Guardião também; `DungeonConfig.EnemyTalent`/`EnemySize`, `DungeonConfig.enemySize`). Deixam os inimigos mais fortes: o Poder recomendado já conta com talento 100 e o tamanho da sala 10 (321%), então o Guardião da 10 continua com o recomendado e a linha toda sobe junto. Recomendado: Fácil 71K → 183K, Médio 155K → 330K, Difícil 363K → 683K. Guardião da 10 no Fácil: Vida 32,5K → 61K, Ataque 1,5K → 2,7K, Velocidade 117 → 220.
- Nível dos inimigos (09/12/2026, pedido do usuário): o da dificuldade na sala 1 (Fácil 100, Médio 150, Difícil 200) e +5 por sala (`DungeonConfig.EnemyLevelPerRoom`; era 3), até 200 (Fácil 145 na sala 10, 200 na 21; Médio 195 na 10, 200 na 11; Difícil já começa no 200). O Poder segue a linha.
- Bênçãos dos inimigos: uma sorteada a cada 5 salas (a mesma pode sair de novo e soma), por cima da linha (~5% a mais de Poder na sala 10).
- Conferir: `lune run tools/battlesim/dungeon_check 30` (mostra tamanho e Velocidade média por sala) (o Random do Lune é de mentira: espécies e bênçãos saem diferentes do jogo).

#### Cartas
`DungeonConfig.Cards`: cura por sala, Vida/Ataque/Velocidade/roubo de vida/crítico/espinhos/escudo do time, estilhaços (parte do golpe nos outros inimigos), explosão ao cair (pela Vida máxima), regeneração, sorte de vantagens, cura agora, e as de posição (Tanque, Lutador, Assassino; mais fortes que as do time e só aparecem com o dono do lugar de pé). Somam sem fim, menos as que têm `Cap`. Renascer (carta **Rara** desde 11/12/2026, `ReviveRarity`; era Lendária) traz o caído mais forte com **25%** da Vida máxima (`RevivePercent`; era 50%); sem caído, a "Chupa-cabra" (chamada "Segunda chance" até 11/12/2026, pedido do usuário; também Rara desde 11/12/2026; só a Ressurreição dos inimigos é Lendária) (cargas para o time: o próximo que cair levanta com 25%), **até 2 guardadas** (`SecondChanceMax`; com 2 ela não aparece mais até gastar uma).
- Texto da carta (09/12/2026, desenho do usuário): raridade, emoji, nome, quem recebe ("🗡️ Só para o Assassino", "Para o time todo") e, quando tem números, o que melhora numa caixinha logo em cima deles ("Velocidade" / "+0% >>> +8%"). O `Text` de cada carta é curto e sem dizer quem; sem números (Fonte sagrada, Renascer com nome) o texto vai no meio da carta (`DungeonBattle` `buildCard`, `DungeonRules.describe` com `Note`).
##### Raridade das cartas (11/12/2026, pedido do usuário)
`DungeonConfig.CardRarities`, sorteio em `DungeonRules` `rollRarity`. Sem sorte: Comum 74%, Raro 20%, Lendário 5%, **Prismático 1%**. Sorte de vantagens (carta 🍀) multiplica DE VERDADE a Lendária e a Prismática (`Exact`, chance × (1 + sorte): +100% = o dobro, +200% = o triplo; sorteadas da mais rara primeiro) e puxa bem a Rara (`LuckFactor` 1,5 contra o Comum: +100% de sorte = 20% → 35%, +200% = 43%, +400% = 46%). Conferido no Lune com um gerador de verdade (o `Random` do loader é ruim para chance).
- **Prismático**: cartas próprias, só dessa raridade (nenhuma carta antiga tem valor Prismático). Carta em arco-íris (borda, nome da raridade, brilho e 16 raios; `Paint = "Secret"` → `RarityPaint`). Sem Prismática disponível (todas pegas), o sorteio tenta outra raridade.
- **Escolha dupla** ✌️ (`DoublePick`, `Kind = "Picks"`, `Cap` 1, única): daqui em diante pega 2 cartas em toda escolha de vantagem, já valendo na escolha em que foi pega (`DungeonConfig.pickCount`). Servidor: `DungeonPick` deixa a mesma oferta aberta (`run.OfferTaken`) e devolve `Remaining`; tela: a carta pega some, as outras ficam e o subtítulo diz "Escolha mais uma!" (`context.Picks`). Simulador: escolhe 2 também.

- Cartas como objeto 3D, como no Balatro (09/12/2026, pedido do usuário, pelo vídeo dele): cada carta é uma peça fininha na frente da câmera com a carta na face (SurfaceGui AlwaysOnTop, sem luz), no lugar da moldura da fileira. Mouse por cima: inclina em perspectiva de verdade, o lado do mouse afunda para longe (até 20°), o "juice" do Balatro ao entrar (treme girando bem rápido, até 7°, e pulsa o tamanho até 10%, sumindo em 0,4 s: giro × sen(40,8·t), tamanho × sen(50,8·t), × (o que falta)³) e fica 8% maior parada em cima (chega mais perto da câmera). Mouse e clique por raio contra o plano da carta; fundo escuro = placa preta no mundo atrás delas (`DungeonBattle` `hoverJuice`, números em `HOVER`).

##### Espantalho (11/12/2026, pedido do usuário)
Carta só Lendária, uma vez por masmorra (`Cards` "Scarecrow", `Kind = "Dummy"`, `Cap` 1). Depois de pegar, TODA luta tem um boneco de treino novo na frente do Tanque, Velocidade 0. Vida e escudo por dificuldade (`DungeonConfig.Scarecrow.Stats`): Fácil 2.500 + 1.000, Médio 5.000 + 2.500, Difícil 10.000 + 5.000.
- Motor: `BattleEngine` `options.Dummy` → unidade "A0", a primeira da fila do lado A (o alvo de quem bate na frente; área também pega nele). Nunca é a vez dele (`pickNext`), não conta para vencer/perder (`sideAlive`, `hpShare`, `aliveCount`, `emptiedFirst`) e não ganha nada: sem cartas, sem árvore de skills, sem passiva, sem escudo/cura dos aliados (TeamShield, TeamShieldEvery, TeamHeal, TurnHealAlly), não age na mordida do Glorbo, não revive. Veneno e queimadura pegam nele. Fora da tabela de dano (`BattleDamage` pula `Dummy`) e da linha do tempo.
- Tela (`BattleController` `layoutSide`): a folga dele (`Ui.dummyGap`, `Spacing` 4,5 studs até o Tanque) se divide meio a meio (`EnemyShare` 0,5): os inimigos recuam para a direita e o seu time para a esquerda (só um lado andando cortava ele na parede). A folga é medida uma vez por luta: o boneco caído não mexe na fila. Escala 2 (dobro do modelo) e `Yaw` −35° (mais de frente para a câmera, braços abertos). Só com ele na luta a câmera recua para caber todo mundo (`Ui.placeCamera`, `CAMERA_EDGE`).
- Modelo do usuário (Blockbench) em `assets/models/Scarecrow` → `Config/BlockModels/Scarecrow` (`--scale 0.12`); atlas subido (`rbxassetid://102477271845148`, também em `assets/models/textures.json`).

#### Música (11/12/2026, pedido do usuário)
- Escolheu a dificuldade (abre a sala para montar o time) = a música de fundo pausa na hora e toca uma das 4 da masmorra, sorteada; quando acaba, troca para outra delas (nunca a mesma seguida) (`MusicConfig.Dungeon`). Saiu (Voltar na montagem, caiu, saiu ou levou o baú) = a da masmorra some em 1 s e a de fundo volta de onde parou com fade in de 1 s, as duas juntas. `MusicController:StartDungeon/StopDungeon`, chamados pelo `DungeonController`.

#### Arquivos
- `Config/DungeonConfig`, `Shared/Dungeon/DungeonRules` (contas iguais no servidor e na tela).
- `Server/Services/DungeonService` (remotes `DungeonStart/Next/Pick/Leave`, `DungeonSaveFormation`, `DungeonOpenChest`, `DungeonShopBuy`; dados `data.Dungeon` = formação (11/12/2026, corrigido no mesmo dia a pedido do usuário: a masmorra guarda só a FORMAÇÃO, não os brainrots; ao abrir, o time é o de fora, quem também estava na formação salva volta ao mesmo lugar e o resto vai para os lugares vazios, primeiro onde a função bate; time de fora vazio = a melhor de cada função; `DungeonController` `loadFormation`), última dificuldade, sala mais funda por dificuldade; `data.DungeonKeys`, `data.DungeonShards`).
- `BattleEngine`: efeitos `Splash`, `DeathBurst`, `Revive` com `Pool` (Segunda chance), regeneração silenciosa (`Regen` na tabela de dano).
- `Client/Controllers/DungeonController` (janela das dificuldades e o painel de montar o time na sala), `Client/UI/DungeonBattle` (luz, título, cartas, câmera lenta do Guardião), `Client/UI/DungeonChest` (baú, voo do prêmio, estilhaços, pergunta), `Client/UI/DungeonShop` (loja), chip das chaves no `CurrencyHudController`, modo "Dungeon" no `BattleController`.
- Escudo de tacada perto do portal (menu "Tower" do `MenuLabelService`).

#### Mapa
- Sala nova no Blender (09/12/2026, referências do usuário: arco redondo de pedras em cunha, corredor com tochas de ferro e chão de paralelepípedos, salão com estátua encapuzada e sarcófago): `assets/models/DungeonRoom/make_dungeon.py` (rodar no Blender pelo MCP: `build_room()`, `room_preview(caminho)` = prévia pela câmera da luta, `flicker_video(caminho)`, `export_room(caminho)`). Porta no meio (o usuário pediu "só uma porta", sem rosto: duas folhas de metal verde abauladas, painéis afundados, faixas de ferro com rebites, argolas, moldura de ferro cinza (o marrom avermelhado ficou estranho), contornos de dentro em verde escuro (nunca preto, pedido do usuário); pintada por mapa de altura com luz de cima à esquerda, `paint_door`), arco com bisel em degradê e caveiras nas pedras dos ombros (`relief_stone`), portal verde (cópia da malha do `Map/Portal`) à esquerda da tela atrás do seu time, nicho da estátua e sarcófago à direita, 4 tochas. 5 malhas (Floor, Walls, Door, Pillars, Props), cada uma com o seu atlas de pixel art (pedra azulada, ladrilhos que se repetem, sem pixel solto; `LIGHT` 1,28 = mais clara, pedido do usuário). `room.json` = caixa de cada malha e pontos das tochas, do portal e dos olhos. Montada no `Map/DungeonStage` (09/12/2026, depois do Import 3D do `DungeonRoom.fbx`; a sala de peças simples saiu): `Origin` + 5 `Part` com `SpecialMesh` (Floor, Walls, Door, Pillars, Props; Scale 0,030283 = o Import 3D encolheu tudo para caber em 2048; CFrame = Origin × centro do `room.json` × 180° em Y), `PortalMesh`/`PortalSwirl` = cópias da malha e da espiral do `Map/Portal` 10% maiores e viradas para a câmera (a espiral anima pela etiqueta `PortalSwirl` das ImageLabels; luz verde com alcance 22), `Torch1..4` = peça invisível com `Fire` e `PointLight` (alcance 16, brilho 2,4, etiqueta `TorchFlicker`). Malha nova = exportar, Import 3D, trocar MeshId/TextureId nas 5 peças e apagar o importado.
- Tochas que tremem (09/12/2026, pedido do usuário): luz com a etiqueta `TorchFlicker` → `Client/Controllers/TorchFlickerController` (alcance e brilho sobem e descem por ruído, cada luz no seu ritmo, só no Workspace; `GraphicsConfig.TorchFlicker`).
- `Map/DungeonStage`: `Origin` = centro do chão; paredes e pilares no tijolo do Tufo (Pavement), pilares mais escuros, vigas de pedra, entulho no Pedregulho (Cobblestone, só no entulho), portal roxo no fundo (ForceField por cima do miolo escuro), tochas com fogo.
- Entrada: `Map/Portal` ([Portal](fluxo.md)) ganhou `PromptPoint` (na frente, +Z) e `SignAnchor` (placa "MASMORRA DO PORTAL"). O portal simples que tinha sido feito do outro lado do caminho foi apagado (o usuário escolheu o do Blender).
- Moldura preta na tela da luta e da montagem (09/12/2026, desenho do usuário): faixa preta em cima com o título e a sala dentro, bordas finas nos lados e embaixo, sem "SEU TIME"/inimigo nos cantos (`BattleController` `Ui.setFrame`, `Ui.frameBand`).
- 09/12/2026 (pedido do usuário): a queda em câmera lenta do Guardião começa 0,1 s depois do golpe que zera a Vida (`setBars` → `Ui.bossFinishing`; o evento de morte só espera ela acabar). Sala vencida = aviso "Andar derrotado"/"Guardião derrotado" encostado na borda esquerda (`DungeonBattle.clearedPopup`), no lugar do Toast do meio.
- 10/12/2026 (pedido do usuário): montagem com círculo verde maior em volta dos pés (anel + miolo clarinho, pulsa, brilhinhos subindo da borda; sem o AreaRing, que tinha linhas opacas) e seta verde de contorno preto em pixel art (`PixelSprite`) acima do nome; cartas dos lados afundam ao longo do raio da câmera (não andam na tela); aviso de sala logo abaixo da faixa preta.
- 10/12/2026 (pedido do usuário, como o portal do Nether): as faíscas que subiam do portal (o da Torre e o da sala) saíram; no lugar, brilhinhos verdes nascem até 4,5 studs na frente da abertura, dos dois lados, e são sugados para dentro, sumindo ao chegar (`PortalController` `SUCK`, feito no cliente).
- 10/12/2026 (pedido do usuário): carta lendária do Tanque "Antídoto" 🧪 = imune a veneno (efeito `PoisonImmune`, conferido no `addPoison` do `BattleEngine`; `Flag` = carta sem número, sai uma vez).
- 10/12/2026 (pedido do usuário): Estilhaços valem para TODO dano que não é debuff (golpe, contra-ataque, área, habilidade, espinhos, escudo que estoura, bolha; veneno e queimadura não), `BattleEngine` `splashFrom`; na tela saem junto da pancada (`Ui.splashNow`).
- 10/12/2026 (pedido do usuário): Guardião sobe +50% do recomendado a cada 10 salas depois da 10 (`Rooms.GuardianGrowth`; sala 20 = 1,5x, 30 = 2x). Inimigos com 2 artefatos pelo papel da espécie (`EnemyArtifacts`, `DungeonRules.artifactRarities`/`TowerRules.pickArtifacts`; também com dois Prismáticos desde 15/12/2026, sem dupla pronta): começam na `ArtifactRarity` da dificuldade (Fácil Raro, Médio Lendário, Difícil Mítico) e a cada 10 salas um dos dois sobe uma raridade (Difícil: sala 10 um Prismático, sala 20 os dois). Estrelas e mutações aos poucos (`EnemyGrowth`, chance 0→100% por faixa de salas): comuns 2★ nas salas 11–25, 3★ 26–40, Dourado 31–50, Arco-íris 51–70; Guardião 3★ da 15, Dourado da 25, Arco-íris da 45. O Poder continua o da linha: Vida/Ataque/Velocidade pela espécie sem os extras; estrela fortalece a habilidade e artefato dá os efeitos. Conferir `lune run tools/battlesim/dungeon_check 50`.

- 10/12/2026: depois da carta, 2 s e a janela "Inimigos agora receberam:" com a bênção nova da sala seguinte (`DungeonRules.newBlessing`, `context.EnemyBlessing`, `DungeonBattle.enemyBlessing`; fecha em 2,3 s ou no clique).

- 10/12/2026: montagem do time da masmorra sem balão de stats; mouse em cima = contorno azul clarinho (`Ui.setPrepHover`, Highlight).

- 10/12/2026: Execução abaixo de 35% da Vida máxima (`ExecuteThreshold`; era 25%).

- 10/12/2026: golpe final no Guardião: som `BossFinish.Sound` (118315466257318) no lugar da explosão e a cena começa no mesmo instante em que a Vida zera.

- 10/12/2026: seta verde apoiada no alto da barra de Vida/nome (pé da seta 0,3 stud acima dela), não mais no alto do modelo.

- 10/12/2026: cartas: passar o mouse toca o clique dos menus, pegar toca `CardSounds.Pick` (9126073001). Fonte sagrada: Comum 30%, Raro 75%, sem Lendária.

- 10/12/2026: Guardião +40% a cada 10 salas depois da 10 (era 50%). Cartas: Força do grupo/Pele de pedra/Olho de águia/Espinheiro 5/10/20%, Regeneração 2/4/8% "Cura no início do seu turno", Sombra veloz 10/20/40%, Execução 40/80/160%. Raios girando atrás das cartas Raras e Lendárias.

- 10/12/2026: ⚡ Estilhaços com raio na hora da pancada (`Client/UI/LightningBolt`) e 3 sons sorteados (`BattleFxConfig.SplashSounds`, o 3º × 2).

- 10/12/2026 (pedido do usuário: "o poder não é para ser inventado"): **sem Poder-alvo**. Inimigos com os stats do próprio brainrot (espécie, nível, estrelas, talento 100, tamanho, mutação, artefatos; `BrainrotStats.get`) × as bênçãos; a linha de Poder (`targetPower`, `GuardianGrowth`, `CommonShare`, `MinShare`, `SpeedGrowth`, `Boss.Stats`) saiu. O recomendado só aparece na tela (`Rooms.ReferenceRoom` 10). Guardião (a cada 5): Vida e Ataque × 3, tamanho 500% (`Boss.StatMultiplier`/`Size`); depois da sala 50, +10% nos stats base a cada 5 salas, somados (55 = +10%, 60 = +20%), antes do × 3 (`Boss.Late`, `DungeonConfig.bossLateBonus`). Agora o Poder varia muito de sala para sala (um Comum ou um Prismático sorteado). Cura por sala da carta Fôlego 7/14/25% (era 5/10/20%).
- 10/12/2026 (pedido do usuário): seta verde da montagem numa tela própria por cima da luta (`DungeonSelectedArrow`, DisplayOrder 62): atravessa a faixa preta de cima e fica no meio X da barra de Vida (posição pela câmera, `WorldToScreenPoint`).

- 10/12/2026 (pedido do usuário: o raio não aparecia): raio dos Estilhaços desenhado na TELA por cima de tudo (`Client/UI/LightningBolt`: zigue-zague de Frames girados pela câmera, miolo branco + casca amarela, clarão no alvo, 3 formas em 0,18 s e some em 0,22 s; o de peças Neon era fino, curto e ficava atrás dos modelos). Som dos Estilhaços 30% mais baixo (`SplashSounds.Volume` 0,084).

- 10/12/2026 (pedido do usuário): carta ⚡ "Estilhaços" virou **Raio em cadeia** (nome só; id `Splash`). O raio do dano de espinhos sai junto com os espinhos, na pancada (`showReflectsNow` → `Ui.splashHandler`), não no fim do turno.
- 10/12/2026 (pedido do usuário): carta do Tanque 🏰 Bastião (escudo no começo da luta) 6/12/24% (era 10/20/40%).
- 10/12/2026 (pedido do usuário): na Masmorra o do meio e o de trás ficam 1,5 stud mais longe (`DUNGEON_EXTRA_SPACING`, `Ui.wideLine` ligado pela moldura).
- 10/12/2026 (pedido do usuário: os raios não apareciam): raios das cartas Raras/Lendárias agora ATRÁS da carta e saindo pelas bordas, com brilho redondo, como no peixe pescado (`DungeonBattle` `raysBehind`, quadro de 520 px na mesma face 3D, `ZIndexBehavior` Sibling). Antes ficavam dentro da carta com ZIndex 0 e o fundo dela cobria.
- 10/12/2026 (pedido do usuário): matar e morrer junto (explosão do Bombombini no último do seu time) = derrota na Masmorra (`DungeonService`: sem ninguém vivo no fim, `Winner` vira "B" no resultado e no evento End). Antes o motor dava a vitória e a masmorra seguia sem ninguém de pé (travava).
- 10/12/2026 (pedido do usuário): inimigos na mesma fila do jogador: Tanque na frente, Lutador no meio, Assassino atrás (função pelas etiquetas, `DungeonRules.roleOf`; empate = mais Vida na frente), no fim do `DungeonRules.enemies`.
- 10/12/2026 (pedido do usuário): bênção 💨 Agilidade (esquiva dos inimigos) com teto de 12% (`Cap`, 2 vezes); chegou nele, sai do sorteio das bênçãos seguintes (`DungeonRules.blessingOfTier` sorteia passo a passo só entre as que não bateram o teto).
- 10/12/2026 (pedido do usuário: tela travava ~1 min no fim da luta, sem inimigos de pé): vigia no `BattleController` (vale em toda luta por turnos): cada evento do roteiro roda numa thread e, passando de `HANDLER_WATCHDOG` (10 s sem pausa), a luta segue sem ele (aviso no Output "passou de 10s na tela"). Queda do Guardião em `pcall` e a espera dela com teto de 5 s.
- 10/12/2026 (pedido do usuário): **todas as cartas × 2** (Comum/Raro/Lendário): Fôlego 14/28/50%, Força do grupo/Pele de pedra/Pés ligeiros/Olho de águia/Espinheiro/Escudo inicial 10/20/40%, Vampirismo 6/12/24%, Raio em cadeia 12/24/50%, Mártir explosivo 30/60/120%, Regeneração 4/8/16%, Sorte de vantagens 50/100/200%, Muralha/Ouriço 24/50/100%, Casco duro 12/24/44%, Bastião 12/24/48%, Fúria/Couro de batalha 20/40/80%, Golpe largo 30/60/120%, Sede de sangue 16/32/60%, Lâmina afiada 24/50/100%, Golpe mortal 20/40/70%, Sombra veloz 20/40/80%. Fora: Execução (igual, 40/80/160%), Fonte sagrada (igual, 30/75%) e Passo fantasma × 1,5 arredondado (11/23/38%; era 7/15/25%). Crítico sem teto (Olho de águia era 60%, Golpe mortal 90%). Carta com `Cap` que chegou nele não sai mais no sorteio (`DungeonRules` `available`): Passo fantasma some aos 60%, Regeneração aos 20%, Fôlego aos 100%. Renascer 50% igual.
- 10/12/2026 (pedido do usuário): o Cappuccino Assassino nunca é Guardião (`Boss.Exclude`); continua saindo nas salas comuns. A trava do fim da luta NÃO era na queda do Guardião (o usuário confirmou); causa ainda desconhecida, o vigia de 10 s fica.
- 10/12/2026 (pedido do usuário): Guardião com Velocidade × 1,1 no 1º e +0,04 a cada Guardião seguinte (1,14, 1,18...; `Boss.StatMultiplier.Spd` + `StatPerGuardian.Spd`), junto do Ataque 1,5 +0,25 e da Vida × 3.
- 10/12/2026 (pedido do usuário): carta Mártir explosivo −30% arredondado de 5 em 5 (Comum 30 → 20%, Raro 60 → 40%, Lendário 120 → 85% da Vida máxima). Inimigos podem ganhar a bênção "Mártir explosivo" (`DungeonConfig.Blessings` `DeathBurst`), sempre metade do Comum (10%), somando quando sai de novo.
- 10/12/2026 (pedido do usuário): Guardião +10% nos stats a cada 5 salas desde a 40 (era 50). Baú ×1,25 por Guardião (era 1,5) e teto no Difícil 20.000 💎 / 2B 💰 (nenhum baú passa disso). Bênçãos dos inimigos com raridade pela sala em que chegam (`DungeonConfig.BlessingRarities`): da 40 em diante 30% Comum / 70% Rara, da 60 em diante 30% Rara / 70% Lendária; Rara vale +50% e Lendária +150% (`BlessingRarityBonus`; Flat = não cresce). Lendária nova "Ressurreição" (`Rarity`, `Once`): sai uma vez na masmorra e todo inimigo revive uma vez por luta com 50% da Vida; o motor aceita vários `Revive` (cada um com os seus usos, `ReviveUses`), então o Trippi Troppi levanta duas vezes. A queda em câmera lenta do Guardião só começa quando ele não vai reviver (`Ui.dropsNext` no `setBars`; antes o revive do Trippi Troppi disparava a cena e o fim da luta). Janela "Inimigos agora receberam" com a raridade da bênção. Loja: estilhaços em número inteiro.
- 10/12/2026 (pedido do usuário): estilhaços sempre em número inteiro (1.000, 12.345) em todo lugar (contador que aparece no Guardião, "Você ganhou", saldo, preços e aviso da loja), abreviado só do milhão em diante (`Format.untilMillion`); número comprido encolhe a letra para caber.
- 10/12/2026 (pedido do usuário): bênçãos dos inimigos Raras desde a sala 30 (era 40) e Lendárias desde a 50 (era 60); `BlessingRarities` From 30/50. A bênção nova chega na sala seguinte ao degrau (31, 51).
- 10/12/2026 (pedido do usuário): Guardião Arco-íris só da sala 55 (`EnemyGrowth.BossRainbow`; a 50 vem no máximo Dourado). Inimigos comuns da sala 30 em diante +7% de Vida e Ataque e +3% de Velocidade a cada 5 salas, somando (30 = +7%, 35 = +14%...; `DungeonConfig.EnemyLate`, `enemyLateBonus`); o Guardião continua só com o `Boss.Late`. Lendária das cartas: 80% de ser Renascer/Segunda chance (`ReviveChance`).
- 10/12/2026 (pedido do usuário): cartas Comum 75 / Raro 20 / Lendário 5 (era 70/25/5). `ReviveChance` (80%) só com alguém caído (Renascer); sem ninguém caído a Segunda chance é uma lendária qualquer no sorteio (`available`).
- 10/12/2026 (pedido do usuário): Guardiões em dupla da sala 65 e em trio da 85 (`Boss.Groups`, `DungeonConfig.bossCount`), cada um com os mesmos multiplicadores do Guardião sozinho; a câmera lenta só no último a cair (o `BattleController` acha a última morte de Guardião no roteiro). Girafa Celeste nunca é Guardião sozinho (`Boss.SoloExclude`), em dupla/trio pode.
- 10/12/2026 (pedido do usuário): carta Fôlego (cura por sala) não aparece mais com a cura por sala (base 15% + cartas) em 90% ou mais (`HideFrom`).
- 10/12/2026 (pedido do usuário): Girafa Celeste sempre no fim da fila dos inimigos (`Boss.BackLine`, `rank` no fim do `DungeonRules.enemies`), em sala comum e em dupla/trio de Guardiões.
- 10/12/2026 (pedido do usuário): Ataque do Guardião +0,1 por Guardião (era +0,25): sala 30 × 2 (era × 2,75), sala 50 × 2,4 (era × 3,75).
- 10/12/2026 (pedido do usuário): mochilas na tela da luta, abaixo do aviso "Guardião derrotado": a sua à esquerda (borda preta) e a dos inimigos à direita (borda vermelha), `Client/UI/DungeonBags`. Clicar abre o menu com as duas colunas (SEU TIME / INIMIGOS): "Cartas" = cada carta/bênção com a soma, "Total" = o que cada posição ganha somado (Time todo + a da posição; "+60% Ataque") e, nos inimigos, o que cada um recebe. O servidor manda pronto no contexto (`Bags`, `DungeonRules.cardBag`/`blessingBag`). Imagens `assets/ui/dungeon/Mochila.png` e `MochilaInimigo.png` (borda vermelha pintada por canvas no navegador), ids em `DungeonConfig.Bags` (vazio = 🎒 num quadrado com a borda da cor).
- 10/12/2026: imagens das mochilas subidas (`DungeonConfig.Bags`: 71257761658982 sua, 78132471802292 inimigos). Caixa de iscas 150 estilhaços (era 90). Bala Rara sobe 25 níveis (era 40), na loja do portal e na Máquina de Vendas.
- 10/12/2026 (pedido do usuário): carta Lendária só do Tanque "Inabalável" 🗿 (`TankHitCap`, efeito `HitCap` Percent 0,25): nenhum golpe tira mais que 25% da Vida máxima dele, nem crítico nem dano verdadeiro (teto no `BattleEngine.rollDamage`, vale para golpe, contra-ataque e golpe de habilidade; explosão de bolha, Mártir e espalhar não passam por ali). Sai uma vez só (`Cap`). Testado no motor: golpes de 5.598 viraram 2.500 numa Vida de 10.000.
- 10/12/2026 (pedido do usuário): tetos somados (chegou = não sai mais, o que passa é cortado): bênção Regeneração dos inimigos 40%, bênção Mártir explosivo dos inimigos 60% da Vida máxima, carta Regeneração do jogador 60% (era 20%). A janela "Inimigos agora receberam" mostra só o que entrou de verdade (`newBlessing`).
- 10/12/2026 (pedido do usuário): teto da carta Regeneração do jogador 35% (era 60%). Cartas novas: **Fúria berserk** 😡 (Lendária, Lutador, uma vez: ia cair = fica de pé com 1 de Vida e não cai, rouba o próximo turno e dá 3 golpes seguidos, depois cai; se o outro time acabar nesse meio tempo ele fica de pé; tela "😡 FÚRIA!"), **Assassino das sombras** 🌑 (Rara, Assassino, uma vez: 100% de esquiva até acabar o 3º turno dele) e **Mais opções** 🃏 (Rara, +1 carta na escolha, no máximo 2 = 5 cartas; a tela encolhe para caber). Conferido no motor.
- 10/12/2026 (pedido do usuário): Fúria berserk por usar = ícone 🪓 na barra (status `Berserk` no `StatusConfig`, some ao ativar); durante os golpes a Vida não desce de 1 mas a cura funciona (roubo de vida etc.); no fim cai do mesmo jeito.
- 10/12/2026 (pedido do usuário): Fúria berserk: se curou durante os golpes fica de pé com essa Vida; sem cura (1 de Vida) cai.
- 10/12/2026 (pedido do usuário): saiu a mochila dos inimigos (direita); fica só a sua, à esquerda, e o menu dela continua com as duas colunas.
- 10/12/2026 (pedido do usuário): Fonte sagrada só Comum, cura 60% da Vida máxima de quem está de pé (era Comum 30%, Rara 75%).
- 10/12/2026 (pedido do usuário): aba Total da mochila: seção "🌐 Geral" com as cartas do time todo; cada posição mostra só as cartas dela.
- 10/12/2026: corrigido o Raio em cadeia sumir da 2ª luta em diante (e no Za Warudo do Lirilì): o `BattleController` escondia no começo da luta toda tela que já existia, inclusive a dos raios; telas de efeito da luta entram no `KEEP_GUIS`.

- Raio em cadeia (10/12/2026): ignora redução de dano; Chamas de Goes (ShieldPierce) passam a parte delas pelo escudo e a Jakalopita (MaxHpHit) tira o % da Vida máxima de cada inimigo atingido (`splashFrom`).

- Raridade dos inimigos (10/12/2026): Fácil Comum–Raro, Médio Incomum–Épico, Difícil Épico–Prismático; `MaxRarity` sobe +1 na sala 25, 35, 45... (`RarityRise`); Guardiões seguem a mesma faixa.
- A faixa anda inteira (10/12/2026): cada raridade nova de cima tira a de baixo; para no Prismático (`TopRarityOrder`). Fácil 55+ e Médio 45+ = Lendário–Prismático.
- Fim da subida (10/12/2026): chão nunca passa do Épico (`KeepTopRarities` 4): Fácil 55+ e Médio 45+ = Épico–Prismático, igual ao Difícil.
- Difícil (10/12/2026): Guardião Prismático só da sala 15 (`BossRarityFrom = { Secret = 15 }`); nas salas 5 e 10 é Épico a Mítico.
- Texto no peito (10/12/2026): "MASMORRA / Andar X" roxo para todos verem (`DungeonService` põe `DungeonRoom` no Player a cada 0,25 s; `MenuLabelController`, `DungeonConfig.RoomLabel`).
- Raios (10/12/2026): Raio em cadeia 12/25/40% teto 100%; Golpe largo 25/50/100%; no Lutador os dois somam até 100% (`DungeonConfig.EffectCaps`); os dois juntos em 100% = Golpe largo não sai mais, o Raio continua saindo para os outros.
- Fúria berserk (10/12/2026, versão final): "Ao ser abatido, se recusará a morrer e atacará 4x seguidas; se a luta terminar nesse período, sobrevive". Cura não salva mais.
- Fúria berserk (10/12/2026): Vida travada em 1 durante os golpes (`heal` ignora quem tem `Undying`); fogo do Ovo de Fogo no corpo (`Client/UI/BerserkFire`, mesmas 3 partículas, some quando ele cai).
- Mãos pesadas 👊 (10/12/2026, Tanque, Comum 4% / Rara 8% / Lendária 16%, soma sem teto): ataque básico ("Attack") tira mais % da Vida máxima de quem bate; passa pela redução de dano, sem crítico (`OwnHpHit`, `heavyHands` + `rollDamage(..., flat)`). Na tabela de dano aparece separada, em "Vantagens" (`Heavy` no evento, 17/12/2026; antes ia dentro do ataque básico).
- Aura (10/12/2026): cada inimigo derrotado dá Aura na hora, igual à Torre (`TowerRules.killAura`, Guardião = chefe); nível subido na luta vale no resto da masmorra.
- Assassino das sombras (10/12/2026): esquiva também de contra-ataque/revide (antes o revide do Cappuccino passava); esquiva de revide não gera revide de volta.
- Assassino das sombras (17/12/2026, pedido do usuário): 100% de esquiva nos 5 primeiros turnos GLOBAIS (de qualquer um; era até o 3º turno dele, e brainrot lento como a Vaca Saturno esquivava de tudo por muito tempo).
- Lâmina perfurante 🔪 (11/12/2026, Assassino, só Rara, uma vez): `Pierce` ReductionPierce 0,5. Golpe fantasma 👻 (só Lendária, uma vez): `Pierce` ShieldPierce 1. Somam com as Chamas de Goes até 100%; na tabela de dano o extra entra no pedaço "Chamas de Goes".
- Golpe certeiro 💥 (11/12/2026, time todo, Rara +40% / Lendária +80%, soma sem teto): dano do crítico 1,75x + Bonus (`CritDamage` no `rollCrit`; Lendária = 2,55x). O texto continua "+80%" (pedido do usuário).
- Congelamento 🧊 (11/12/2026, Tanque, só Lendária, uma vez): quem bate com ataque básico tem 25% de ficar atordoado 3 turnos dentro de um bloco de gelo (`Trap` + `Extra.Ice` → evento Status `Ice`; `Client/UI/IceBlock` some no fim do atordoamento, na queda ou no revive).
- Brasa viva 🔥 (11/12/2026, Lutador, só Rara, soma sem teto): todo golpe que acerta (ataque e habilidade) põe N acúmulos (N = cartas pegas); no começo do turno do queimado, acúmulos × 8% do Ataque do Lutador (`Scorch`, evento `Scorch`, status com "xN"); tela: número 🔥 laranja + labareda de 0,5 s × velocidade (`ScorchFx`); tabela de dano em "Vantagens". Uma queimadura por atacante desde 11/12/2026 (cada uma com os acúmulos e o Ataque de quem queimou e um ícone próprio; `Scorch` é uma lista, status "Scorch:<quem>" na tela).
- Bênção **Brasa viva** 🔥 dos inimigos (11/12/2026, pedido do usuário): `Once` (uma vez por masmorra, só Rara desde 11/12/2026 = da sala 31 em diante (`Rarity`), `Flat` = sempre 1 acúmulo por golpe, 8% do Ataque de quem queimou), mesmo `Scorch` do motor da carta.
- 11/12/2026 (pedido do usuário): Mártir explosivo dos inimigos = Comum 7%, Rara 15%, Lendária 25% (`Values` na bênção; teto 60% somado continua).
- 11/12/2026 (pedido do usuário; time Prismático 3★ Arco-íris não passava da 65): Guardiões em **dupla da sala 75** e **trio da 95** (eram 65 e 85); Velocidade do Guardião **+0,03** por Guardião (era +0,04); depois da 40 o Guardião ganha **+7,5%** a cada 5 salas (`Boss.Late.Percent`; era +10%). Inimigos comuns: **+4% de Vida e Ataque a cada 5 salas da 35** (era +7% da 30) e **+1,5% de Velocidade a cada 5 salas da 65** (era +3% da 30); `EnemyLate.Stats` com `From`/`Percent` por stat. Simulador (Brr Brr Patapim, Tralalero, Pa Pa Pim, 5.000 lutas no Difícil): sala média 43 → 46, mais funda 63 → 71.
- 11/12/2026 (pedido do usuário): bênção **Ressurreição** dos inimigos revive com **20%** da Vida máxima (era 50%) e nunca antes da sala 50 (`MinRoom` 50, conferido no `rollTiers`; continua Lendária e uma vez por masmorra). Em 3.000 masmorras até a 150 saiu em 60%, a mais cedo na 51.
- 11/12/2026 (pedido do usuário): comuns **+2% de Vida e Ataque** a cada 5 salas da 35 (era +4%) e **+1,25% de Velocidade** da 65 (era +1,5%). Guardiões em dupla e trio: tudo igual ao Guardião sozinho e, no fim, Vida e Ataque **× 0,7** e Velocidade **× 0,9** (mesmo dia; `Boss.Groups` `StatScale` por stat, `DungeonConfig.bossGroupScale(sala, stat)`). Simulador (mesmo time, 3 × 5.000 lutas no Difícil): sala média 46,8 (era 46,2), mais funda 80; das 319 quedas, 1 em dupla/trio, 58 no Guardião sozinho, o resto em sala comum (141 entre a 40 e a 49).
- 11/12/2026 (pedido do usuário): raridade dos inimigos começa a subir na sala 35 no Fácil e na 30 no Médio (eram 25; `Difficulties[n].RarityRiseFrom`, senão `RarityRise.From`), depois +1 a cada 10 salas igual.
- 11/12/2026 (pedido do usuário): mochila da luta mostra a descrição inteira da carta/bênção (cartão cresce com o texto, sem "..."); tela do fim com "Caiu na sala N" (ou "Saiu na sala N") em cima do "Você ganhou" (`DungeonChest.summary(ganhos, título)`).
- 11/12/2026 (pedido do usuário): Congelamento com 40% de chance (era 25%).
- 11/12/2026 (pedido do usuário): Lâmina afiada (Assassino) apagada; Fúria (Lutador) com os números dela (24/50/100% de Ataque); carta nova Golpe sorrateiro (Assassino, sempre Rara, soma): age antes de todos no 1º turno e todo golpe desse turno causa +40% por cópia (efeito `Ambush` do `BattleEngine`: `Next` −0,01 no começo e `ambushOf` no `rollDamage` com `FirstTurnActive`).
- Tela final (11/12/2026, pedido do usuário): gráfico de dano com as cartas dos inimigos da última sala num painel à esquerda (`DamageReport` `LeftCards`, linhas do `DungeonRules.blessingBag`).
- 01/01/2027 (pedido do usuário): tabela de dano: abrir os inimigos só move a janela o que faltar para caber, contando as cartas da esquerda; não cabendo tudo, o conjunto encolhe em vez de cortar (`DamageReport` `arrange`).
- 11/12/2026 (pedido do usuário, depois): bênção **Ressurreição** = só o **primeiro** inimigo que cair em cada luta levanta, com **50%** da Vida máxima (`Extra` com `Pool` "EnemyRevive", `PoolUses` 1: carga do time no motor, como a Chupa-cabra). Antes todos levantavam uma vez com 20%. Texto: "O primeiro inimigo que cair revive com 50% da Vida".

#### Ajustes de 12/12/2026 (pedido do usuário)
- Pele grossa (bênção dos inimigos): sem Comum; Rara 10%, Lendária 18%. Bênção com `Values` sem a raridade do degrau não é sorteada nele.
- Ouriço (carta do Tanque): espinhos 16/32/64%. Casco duro: redução 8/18/30%.
- Mártir explosivo (carta e bênção): dano verdadeiro (atravessa redução e escudo, número rosa). Bênção dos inimigos Comum 4%, Rara 8%, Lendária 16% (18/12/2026, pedido do usuário; era 5/10/18%), teto 20% somado.
- Inabalável (Tanque): nenhum golpe tira mais que 20% da Vida máxima (era 25%).
- Escolha dupla: só vale da próxima escolha em diante (pegar ela fecha a escolha atual).
- Inabalável vale para todo dano (explosões, espalhado, bolha, espinhos, queimadura, veneno), não só golpe (`capHit`).
- Guardião: Late de Velocidade +2% a cada 5 salas depois da 40 (Vida/Ataque 7,5%); dupla/trio com Velocidade × 0,7 (era 0,9).
- Corte da Execução: animação do usuário no centro de quem leva o golpe de Execução (`BattleFx.executeSlash`, `BattleFxConfig.ExecuteSlash`, 100 ms por quadro no 1x). GIF → folha: `python -I tools/gif_to_sheet.py <gif> <png> --scale 4`.

- 12/12/2026: Mártir explosivo explode em TODA queda, também quando revive (antes só na queda final).
- 13/12/2026 (pedido do usuário): congelado (Congelamento) não esquiva nem devolve espinhos (`BattleEngine` `inIce`); bloco de gelo do tamanho do modelo inteiro e sem a cor da mutação (`NoMutationFx`). Bênção Mártir explosivo dos inimigos só nos comuns, Guardião não explode (`NoBoss` no `DungeonRules` `blessingBonuses`).

- 12/12/2026: masmorra salva ao sair do jogo no meio (`data.Dungeon.Saved`; remotes `DungeonResume`/`DungeonDiscard`; janela "Voltar/Desistir" ao entrar com a dificuldade e o andar). Saiu na escolha de cartas = luta o Guardião de novo e as cartas são as mesmas (`ForcedOffer`); estilhaços e baú desse Guardião não pagam duas vezes (`ShardsPaid`/`ChestPaid`).

- 12/12/2026: correção: a tela derrubava o brainrot com Fúria berserk no golpe que zerava a Vida (combo do Tung) antes de mostrar a Fúria (`Ui.dropsNext` agora para no "LastStand").
- 13/12/2026 (pedido do usuário): Guardião: Late **+1,5%** em Vida, Ataque e Velocidade a cada 5 salas depois da 40 (era 7,5% e Velocidade 2%). Difícil sala 65: Vida 3,23x, Ataque 2,90x, Velocidade 1,57x; Poder 9,7x >> 7,5x o recomendado. Carta pega atualiza na hora a mochila e os stats do time no palco.

#### Salvar e continuar (13/12/2026, pedido do usuário)
- Sair no meio da luta abre a janela **Finalizar** (acaba a descida, `DungeonLeave`) / **Salvar e sair** (remote `DungeonSaveExit`: `persist` e tira da memória). Clicar fora fecha e a luta segue (`BattleController` `Ui.playingDungeon`/`Ui.saveExit` → `context.SaveExit`).
- 13/12/2026 (pedido do usuário): o servidor já sabe o fim da luta antes de ela passar, mas a sala só conta quando ela ACABA na tela (`BattleShown` → `BattleService:AfterShown`). Até lá `run.PreFight` = foto de antes da luta (com as cartas da escolha se voltou nela, e os estilhaços do Guardião já pagos), que é o que o `persist` salva: Salvar e sair ou fechar o jogo no meio = a mesma sala de novo. Escolher carta ou abrir o baú também já conta.
- 23/12/2026 (bug do usuário: Salvar e sair no meio da luta voltava uma sala à frente): ao sair, a tela mandava `BattleShown`/`BattleClosed` antes do `DungeonSaveExit`, e a sala contava. Agora sair no meio não manda `BattleShown`, e o `BattleClosed(cut)` diz que a luta foi cortada: a foto `PreFight` fica e é ela que é salva. O "Andar X" no peito também só muda quando a luta acaba na tela.
- Descida salva (`data.Dungeon.Saved`) = botão **▶ Continuar** no cartão da dificuldade dela no portal (linha "💾 Salva na sala N" no lugar do poder). Começar outra dificuldade pergunta antes (a salva acaba no `StartRun`).
- Pergunta ao entrar no jogo: só depois da tela preta sair (`LoadingClosed`) e sem luta passando; "Agora não" guarda a descida. Bug do usuário: reiniciou o servidor e não perguntou (abria por baixo da tela preta).
- 16/12/2026 (pedido do usuário): fechou a pergunta ("Agora não" ou clique fora) = ela **não aparece mais para essa descida**, que continua salva no botão Continuar do portal (remote `DungeonQuiet`, `Saved.Quiet`, vai junto se continuar e salvar de novo; descida nova pergunta de novo). `DungeonDiscard` saiu (ninguém usava).
- 16/12/2026 (pedido do usuário): **todo update do jogo acaba com as descidas salvas**. A salva guarda `GameVersion` = `game.PlaceVersion` (número que o Roblox sobe a cada publicação); ao entrar numa versão mais nova, o `dropOldSave` do `DungeonService` apaga. Save sem esse número (de antes da regra) também acaba. No Studio com a place local o número é sempre 0, então nada se perde entre um Play e outro.

- Artefatos travados na descida (13/12/2026, pedido do usuário): ao entrar, o `DungeonService` tira uma foto dos artefatos do time (`run.Artifacts`, `artifactSnapshot`), guardada no `data.Dungeon.Saved`; as lutas usam a foto (`dungeonSpec`), então trocar artefato lá fora (salvou e saiu, caiu a net) não muda a descida. Save antigo sem foto tira na hora de continuar.

- 14/12/2026 (pedido do usuário): carta nova **Escudo de sangue** 🛡️ (Lendária, só Lutador): 5% do dano de ataque básico e habilidade dele vira escudo (roubo de vida que dá escudo; espinhos, queimadura, veneno, raio em cadeia não contam), soma sem teto. Efeito `ShieldSteal` no `BattleEngine.stealLife`; o "+escudo" aparece junto com a pancada (`showReflectsNow`). Conferir `lune run tools/battlesim/shield_steal_check`.
- 14/12/2026 (pedido do usuário): carta nova **Idade da pedra** 🗿 (Lendária, só Lutador, uma por masmorra): o Lutador perde a habilidade (nem usa nem carrega, sem as bolinhas de carga) e ganha +40% de Vida, Ataque e Velocidade por cima do total das cartas, também das pegas depois (ex.: 1000 de Ataque, +20% = 1200, Idade da pedra = 1680, outra +20% = 1400 × 1,4 = 1960). Kind `StoneAge`: o `DungeonRules.unitBonuses` multiplica o total por (1 + 0,4) e devolve `noSkill` → spec `NoPassive` (o `BattleEngine.makeUnit` não põe a habilidade da espécie). Conferir `lune run tools/battlesim/stone_age_check`. Mais tarde no mesmo dia (pedido do usuário): +70% (era 40%) e sem teto, sai de novo; cada cópia depois da 1ª soma +30% no mesmo bônus (1 = +70%, 2 = +100%, 3 = +130%; campo `Again` da carta, `DungeonRules.cardValue` no DungeonService, no `describe` e no simulador); a carta mostra "Perde a habilidade" (`Note`) e "+70% >>> +100%" como as outras.
- 14/12/2026 (pedido do usuário): carta nova **Máquina de encolhimento** 🔬 (Lendária, só Assassino, uma por masmorra): cada golpe final dele (qualquer dano: golpe, espalhado, queimadura, queimadura em acúmulos, veneno, explosão, espinhos; só o dano DELE, auditado em 120 lutas no shrink_check; caído, a queimadura dele que ainda mata não dá) = +1 acúmulo, só na queda FINAL (alvo que levanta, como o Trippi Troppi ou com revive, não dá na queda em que levantou): +4% de Velocidade por acúmulo POR CIMA de tudo (`BattleEngine` `shrinkFactor` no `speedOf`) e o modelo 5% menor por acúmulo (0,95^N, nunca abaixo de 5% do tamanho do começo da luta; só na tela, o tamanho do brainrot não muda), barra de vida e ícones descem junto (`Ui.applyShrink` no `BattleController`, `StatusIcons:SetHeight`), ícone 🔬 "Nx" (status `Shrink`). Acúmulos ficam a descida toda em `Cards.ShrinkStacks` (o `unitBonuses` põe no efeito; começo da luta já pequeno pelo `Shrink` do `script.Units`); caiu de verdade (evento "Death") = perde metade para baixo; levantou na luta (Chupa-cabra etc.) = não perde (`DungeonRules.shrinkAfterFight`). Evento "Shrink" logo depois do "Death" de quem caiu; `checkDown` ganhou o 4º argumento `credit` (quem deu o golpe final sem levar a explosão do Bombombini). Conferir `lune run tools/battlesim/shrink_check`.
- 15/12/2026 (pedido do usuário): texto da carta **Máquina de encolhimento** reescrito e com a letra quase 2x maior: `Details` no `DungeonConfig.Cards` (Intro, Title, Good em verde, Bad em vermelho), desenhado pelo `detailsText` do `DungeonBattle`; o `Text` fica só para a mochila. Não fala mais do tamanho, do máximo de 20, do teto de 60% de esquiva nem de perder ao cair (as regras continuam iguais).
- 15/12/2026 (bug do usuário): **Máquina de encolhimento** voltava ao tamanho cheio e sem o ícone 🔬 em toda sala. O servidor mandava os acúmulos certos; na tela, `Ui.applyShrink` roda no `makeVisual` antes de o modelo entrar no palco e a trava `model.Parent` pulava o `ScaleTo` (a barra e o ícone desciam e o ícone ficava dentro do modelo). Agora, no começo da sala (`instant`), encolhe sempre. Caiu de verdade e renasceu pela carta = tamanho e Velocidade normais (perdeu os acúmulos).
  - 14/12/2026 (pedido do usuário): também +3% de esquiva por acúmulo (`Extra.DodgePerStack`), com a esquiva TOTAL (todas as fontes juntas) até 60% = o teto do Passo fantasma (`Extra.DodgeCap`); `BattleEngine` `shrinkDodge` vira um sorteio a mais de esquiva só com o que falta até esse número (já tem 60% = não soma nada).
  - 14/12/2026 (pedido do usuário): Velocidade 5% por acúmulo (era 4%), -2% de dano por acúmulo (`Extra.AtkPerStack`, no `attackOf`) e no máximo 20 acúmulos fixos (`Extra.MaxStacks`: começo travado em 20, golpe final no 20 não sobe). Simulador da masmorra: campo "Lutas" (5.000 de começo, até 100.000) e lista das cartas que não saíram (carta lendária de um papel só é oferecida em ~0,5% das ofertas; com 5.000 lutas às vezes nenhuma descida pega a Máquina).
  - 14/12/2026 (pedido do usuário, depois): esquiva 2% por acúmulo (era 3%), dano -2% por acúmulo (ficou -3% por pouco tempo e voltou), máximo 20 igual; caiu de verdade = perde TODOS os acúmulos (era metade; `DungeonRules.shrinkAfterFight`).
- 14/12/2026 (pedido do usuário): no Difícil os 💎 do baú crescem ×1,1721 por Guardião (`Chest.DiamondGrowth`; era 1,25, o mesmo das moedas): o teto de 20.000 💎 só chega no Guardião da sala 100 (era na 80). Fácil, Médio e as moedas continuam ×1,25.
- 16/12/2026 (pedido do usuário): clicar numa janela ou botão por cima das cartas (Sair, Finalizar, Salvar e sair, Configurações, mochila) não pega mais a carta de baixo, nem ela cresce no mouse. As cartas ouvem o clique cru (`UserInputService`), então conferem `Client/UI/ScreenCover.at(ponto, DisplayOrder mínimo)`.
- 16/12/2026 (pedido do usuário): no Difícil os 20.000 💎 do baú chegam na sala 90 (`Chest.DiamondGrowth` 1,2038) e os 1.000 estilhaços na 80 (`Shards.GrowthBy` vazio = `Growth` 1,25); os dois eram na 100 desde 14/12. Depois da 80 cada Guardião dá estilhaços fixos: Fácil 8, Médio 20, Difícil 50.
- 16/12/2026 (pedido do usuário): raridade dos inimigos e Guardiões: com o teto no Prismático as de baixo continuam saindo, uma a cada 10 salas, até sobrarem Mítico e Prismático, que nunca deixam de vir (`KeepTopRarities` 2, era 4; vale por cima do que está escrito antes nesta nota). O Difícil agora também perde as de baixo, desde a sala 25 (`RarityRise.From`). Poder médio dos inimigos até ~1,4x o de antes nas salas com a faixa nova.

| Salas | Fácil | Salas | Médio | Salas | Difícil |
|---|---|---|---|---|---|
| 1–34 | Comum a Raro | 1–29 | Incomum a Épico | 1–24 | Épico a Prismático |
| 35–44 | Incomum a Épico | 30–39 | Raro a Lendário | 25–34 | Lendário a Prismático |
| 45–54 | Raro a Lendário | 40–49 | Épico a Mítico | 35+ | Mítico e Prismático |
| 55–64 | Épico a Mítico | 50–59 | Lendário a Prismático | | |
| 65–74 | Lendário a Prismático | 60+ | Mítico e Prismático | | |
| 75+ | Mítico e Prismático | | | | |

#### Pele de metal (16/12/2026, pedido do usuário)
- Carta Lendária do Tanque, uma vez só, **no lugar da Inabalável** (o teto `HitCap` de 20% da Vida saiu do motor): já **começa a luta ativa**; o próximo ataque que ele levar causa 90% menos dano **final**, depois de todas as reduções, e gasta ela. Volta no fim do 3º turno **geral** depois do que gastou (de qualquer brainrot, turno perdido também conta) (`TankMetalSkin`, efeito `MetalSkin` `Percent`/`Every`; `BattleEngine.metalHit`/`metalReady`/`metalTurn`).
- Vale para dano verdadeiro, Jakalopita, Julgamento de Eyros e estouro da bolha do mesmo golpe. "Ataque" = todos os golpes do mesmo brainrot naquele turno (rajada inteira). Veneno, queimadura, espinhos, Raio em cadeia e Mártir explosivo não gastam nem diminuem. Não acumula. Os espinhos dele continuam pelo golpe cheio.
- Tela: degradê de aço azulado andando pelo corpo, mais forte que o do Arco-íris (`Client/UI/MetalSkinFx`, `BattleFxConfig.MetalSkin`, imagens `tools/paint_metal_stripes.py`), ícone 🦾. Na 1ª pancada (`MetalBreak`) o metal some na hora, com os cacos de vidro do Quebra-escudo do Tung (`GlassShards`) e o som de bater em escudo 40% mais alto (`MetalSkin.BreakSound`), sem o som do vidro.
- 17/12/2026: imagens do metal subidas (estavam sem id, o corpo de metal não aparecia em ninguém); a camada fica por cima das listras do Arco-íris em todas as faces.
- Conferir: `lune run tools/battlesim/metal_skin_check`.

#### Congelado sem melhorias (16/12/2026, pedido do usuário)
- Enquanto está no bloco de gelo (`inIce`), o `effects` do `BattleEngine` devolve nada para ele: habilidade, artefatos e bênçãos desligados (espinhos, esquiva, redução, cura, reviver, Mártir). Também param a redução acumulada (`guardOf`), a Pele de metal e o escudo (fica guardado, o golpe vai direto na Vida). Tudo volta ao descongelar. Vida, Ataque e Velocidade continuam. Vale por cima da regra de 13/12.
- Carta: `Footnote` no `DungeonConfig.Cards` = letra pequena e cinza embaixo do texto, uma linha pulada (`DungeonBattle` `buildCard`).
- Conferir: `lune run tools/battlesim/frozen_check`.
- 17/12/2026 (bug do usuário): a cura por sala entrava já ao pegar a carta (barras subiam na escolha) e parecia curar de novo na sala seguinte. Agora a vitória só guarda a cura (`run.HealNext`, vai na descida salva) e ela entra quando a próxima sala começa de verdade (`fightRoom`, antes das fotos `PreBoss`/`PreFight`); quem reviveu pela carta volta com `RevivePercent` + Fonte sagrada e ganha a cura por sala junto com os outros.
- 17/12/2026 (pedido do usuário): o time montado na tela da masmorra vira o time equipado de verdade, na ordem da formação (Tanque, Lutador, Assassino): todo `saveFormation` do `DungeonService` (remote `DungeonSaveFormation` e `DungeonStart`) chama `TeamService:SetTeam` (tira do pedestal; a academia solta pelo `GymService`; pula quem está na mina). Só a Fonte sagrada cura na hora em que a carta é pega.

- 17/12/2026 (pedido do usuário): "Continuar" da pergunta "Masmorra salva" ao entrar = remote `TeleportToPortal` (`TeleportService`; na frente do `PromptPoint`, `TeleportConfig.PortalDistance`, virado para o portal, sem o tempo entre teleportes) e depois `DungeonResume`. No fim da descida o jogador fica no portal.

- 17/12/2026 (bug do usuário): clicar no prompt "Entrar no portal" abria e fechava na hora (o "clicar fora fecha" da janela via o mesmo clique). Agora clique já tratado (`processed`) ou até 0,3 s depois de abrir não fecha (`prep.openedClock`). A correção de 16/12 (espiral sem `Active`) não era a causa.
- 18/12/2026 (pedido do usuário): **easter egg do Chupa-cabra**: brainrot SEU que cai e levanta pela Chupa-cabra = a luta congela de verdade (`Ui.chupaCabra` no `BattleController`: pausa os eventos, `BlockAnimController:Paralyze` em todos, tweens e partículas do palco paradas), branco 50% → 0 em 0,25 s revelando "CHUPA-CABRA" enorme tremendo (cópias rosa/azul em glitch, raios girando, brilhos), confetes rosa/amarelo/azul das laterais com física de papel, sons (`BattleFxConfig.ChupaCabra.Sounds`: 0,5 s com fade 0,25; +0,2 s; +0,3 s; 15 toques em 1,25 s); em 3 s some tudo de uma vez e toca o revive normal. Tela `Client/UI/ChupaCabraFx`. Pular a luta corta na hora.

### Treino

Pedido do usuário em 13/12/2026. Volta para Brainrot Fighter. Usa a tela de Luta e Torre.

#### Como funciona
- Boneco de treino com alvo no peito (desenho do usuário, 22/12/2026; antes era só um alvo; `Theme.HudIcons.Training`, `assets/ui/hud/Treino.png`) à esquerda do jornal das [Notas de atualização](metas.md), do mesmo tamanho (`DevToggle.TrainingSize`).
- Abre a tela da luta da Torre com o seu time contra o **Coco de treino**: um Burbaloni sempre no coco, só visual (sem habilidade), que balança ao apanhar como qualquer inimigo e **nunca cai**: chega a 0 de Vida e a luta segue.
- Em cima do coco: ❤️ com − e + (5.000 por clique, mínimo 5.000, começa em 5.000) e 🛡️ com − e + (2.500 por clique, mínimo 0, começa em 0).
- Embaixo de cada brainrot seu: espada (balão "Atacar") = ele vai no coco e dá um ataque básico, nunca a habilidade (16/12/2026); do lado, **varinha** roxa (balão "Usar habilidade", desenhada: o 🪄 não existe na fonte do Roblox) = ele usa a habilidade agora:
  - Cargas (Glorbo, Bolha, Pirueta da Ballerina, Casca de Coco, Nadadeiras, "a cada N ataques": Tung, NUKE, Za Warudo, Onda, Câmara Fria...) = cargas cheias e o turno dele já é a habilidade.
  - Dossiê do Spioniro (só no 1º ataque) = o próximo ataque volta a ser o 1º.
  - Reage a golpe (esquivas, revide do Cappuccino, Tentáculos, espinhos, reduções, Raízes) = conta como se ele tivesse apanhado: golpe "fantasma" de 10% da Vida máxima dele (`TrainingConfig.Skill.HitShare`), com a chance da habilidade em 100%, SEM o coco jogar (evento com `Ghost`: a tela não mexe o coco, só desenha a pancada); Músculo de Frappé = o escudo volta e o golpe estoura ele; Sete Vidas = golpe que derruba e ele levanta.
  - Cura que precisa de ferido (Água de Coco, Gravidade Zero, Nadadeiras com Vida cheia) = golpe fantasma antes em quem seria curado.
  - Sem Sinal = turno extra agora; de início (Arrancada, Gravidade, Napalm) = sai de novo sem gastar o turno.
  - O resto = o turno dele com as chances da habilidade em 100% (crítico, atordoar, queimar, enfraquecer, ataque extra).
  - Antes, o coco perde o atordoamento/lentidão que esse brainrot pôs nele (senão o 2º clique não mostraria nada).
- **O coco nunca joga** (pedido do usuário, 13/12/2026), nem com Dano no menu. A cada rodada do seu time o atordoamento e a lentidão dele descontam um turno, em silêncio; o Burbaloni do seu time sai do coco depois de 2 turnos dentro (o coco não quebra o escudo dele).
- Embaixo no meio: **Iniciar simulação** (verde) = luta sem fim contra o coco; vira **Parar batalha** (vermelho).
- À direita do coco: "+" abre o menu com 2 quadrados de artefato em cima e Espinhos, Redução de dano, Esquiva, Vida, Dano e Velocidade com − e +. Dano e Velocidade não mudam nada (o coco nunca joga). Time que cair (golpes fantasmas da varinha) volta sozinho com a Vida cheia.
- Embaixo do coco: os mesmos 2 quadrados (vazio = "+") e o coraçãozinho que cura (Vida e escudo cheios de novo).
- Os números do coco ficam guardados enquanto você está no servidor (não vão para o save). Nada é ganho.

#### Código
- `Shared/Config/TrainingConfig` (passos, limites, stats do menu, ritmo da simulação).
- Motor: `BattleEngine.openTraining` / `trainingStep` (chave = esse brainrot age agora) / `trainingDummy` / `trainingTeamUp`. O coco tem `Immortal`: a Vida para num quase-zero (`BattleEngine.ImmortalFloor`), os efeitos de acerto continuam valendo nele; o serviço manda 0 para a tela.
- `Server/Services/TrainingService` (remotes `TrainingOpen`, `TrainingAct`, `TrainingClose`): a luta fica aberta no servidor e anda aos pedaços.
- `Client/Controllers/TrainingController` (alvo, pedidos, simulação pede `TrainingConfig.StepTurns` turnos quando faltam menos de `Backlog` eventos) + `Client/UI/TrainingBattle` (botões por cima da tela, tela `TrainingBattle` no `KEEP_GUIS`).
- `BattleController`: modo "Training" (sem Auto/Pular, Sair fecha), o laço do roteiro espera mais eventos (`PlayTraining`, `TrainingBacklog`, `TrainingApply`, `SetTrainingHooks`, evento `TrainDummy`).
- Varinha: `BattleEngine.trainingSkill(sessão, chave, golpe)` (`skillPlan` escolhe o jeito; `TrainingAct` "Skill").
- Conferir: `lune run tools/battlesim/training_check` e `lune run tools/battlesim/training_skill_check` (varinha em todas as espécies, 3 vezes seguidas).
- Tela `TrainingBattle` sempre escura (`Palette.AlwaysDark`, 13/12/2026); quadrados de artefato do coco vazios sem riscos (`Plain`). A tela tem ZIndex global: quadrado de artefato dentro de janela com ZIndex alto precisa subir as camadas dele junto.
- Modelo do coco (13/12/2026, pedido do usuário): `Config/BlockModels/CocoTreino` = o Burbaloni já fechado, com uma animação só (o "power_idle" dele como "idle"); sem entrar nem sair do coco. `TrainingConfig.DummyModel`, montado no `BattleController` `makeVisual` para a unidade com `Training`.

#### 14/12/2026 (pedido do usuário)
- − e + desenhados com barrinhas (`signButton`), centralizados; folga à esquerda na lista de artefatos do coco.
- Coração embaixo da espada e da varinha de cada brainrot: Vida cheia (`TrainingAct` "HealUnit" → `BattleEngine.trainingHeal`, sem corta-cura).
- Escudo do coco conta a Carapaça de Dziga (`TrainingService` `shieldCap`): curar enche, trocar artefato soma/tira a diferença.

#### 15/12/2026 (pedido do usuário)
- Sem o botão "Esconder artefatos" no treino; os artefatos aparecem sempre, mesmo se foram escondidos numa luta antes.
- **Piñata no treino**: no alto da direita, embaixo da engrenagem, "Simular piñata absurda", "Melhor da piñata" e o quadro "Dano na piñata" (somem com o menu do coco ou a lista de artefatos aberta).
  - Remote `TrainingPinata(melhor)` → `TrainingService:Pinata` → `Server/Events/PinataSim`: uma Piñata inteira (`EventConfig.Events.Pinata.Duration`) calculada na hora (uns 3 ms) com o `BrawlSkills` de verdade e relógio de mentira (`BrawlSkills.withClock`). O sorteio dos golpes muda um pouco o número a cada clique.
  - "Melhor da piñata": mesma escolha do botão do Coliseu (`PinataBestService:Plan`), mas SÓ no treino (`record.Team`, cópias): não mexe no time nem nos artefatos de verdade; sair do treino volta ao time equipado.
  - O golpe e o veneno são cópia do `Events/Pinata` (`onHit`, `tickPoison`): mudou lá = mudar no `PinataSim` e no `simcore`. Conferir: `lune run tools/battlesim/pinata_sim_check`. Ver [Tralhas e Octógono](eventos.md).

#### 16/12/2026 (pedido do usuário)
- **Atacar = só o ataque básico, sempre.** A habilidade da espécie que troca o ataque (onda do Tralalero, NUKE, Za Warudo, rajada...), sai junto dele (ataque extra, cura das Nadadeiras) ou depende de chance (atordoar, queimar, enfraquecer) não sai nesse botão: ela fica para a varinha e a simulação.
  - Cargas: o ataque básico ainda acende as bolinhas; cheias, ficam cheias esperando. Burbaloni dentro do coco sai dele para atacar.
  - Continuam valendo: crítico, artefatos, árvore de skills e o que está em todo golpe (veneno do Pa Pa Pim, quebra-escudo do Tung, pedra do Indo Ali).
  - Código: `state.basicOnly` + `basicHolds`/`basicAttack` no `BattleEngine` (ligado pelo `trainingStep` com chave). Espécie nova com habilidade em outro lugar do motor = conferir `lune run tools/battlesim/training_basic_check` (todas as espécies).
- **Arrastar a formação** com a luta parada (sem simulação e sem golpe passando): igual à tela antes da luta, com contorno em quem está embaixo do mouse. A Vida e as cargas ficam.
  - Só no treino: vale para a piñata de lá e quando o time cai e volta; sair = formação de sempre. Não mexe no save.
  - Código: `Ui.canDrag`/`Ui.cancelDrag` e o `drop` de sempre no `BattleController` → `context.OnOrderChanged` → remote `TrainingFormation` → `BattleEngine.trainingOrder`.

- 17/12/2026 (pedido do usuário): sem a linha do tempo dos turnos (cabeças em cima) no treino (`Ui.noTimeline` no `BattleController`).

- 17/12/2026 (pedido do usuário): quem está treinando mostra "TREINO" verde no torso para todos (atributo `InTraining` do Player, posto no `TrainingService:Open` e tirado no `Close`; desenho no `Client/Controllers/MenuLabelController`, cor em `TrainingConfig.Label`).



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



# Eventos (Coliseu e ilha)

> A agenda global, cada evento do Coliseu e da ilha (regras, ataques, tempos, prêmios), tacos e tralhas do Coliseu.

**Números atuais (JSON gerado do jogo):**
- [EventConfig](data/EventConfig.json) (28 KB)
- [AirdropConfig](data/AirdropConfig.json) (6 KB)
- [ArenaBattleConfig](data/ArenaBattleConfig.json) (2 KB)
- [BrawlConfig](data/BrawlConfig.json) (1 KB)
- [BatBotConfig](data/BatBotConfig.json) (1 KB)
- [KnockConfig](data/KnockConfig.json) (1 KB)
- [PinataBestConfig](data/PinataBestConfig.json) (7 KB)

## Resumo

Agenda global de 12 min: **Coliseu** no minuto 3 min, **ilha** no minuto 9 min.
Anúncio 60 s antes, contagem de 10 s. Qualquer um entra a qualquer hora, sem fila.
"Participou" = 30 s dentro e 30 studs andados.

Os números de cada evento estão em `EventConfig.Events.<Id>` (o Bombardiro em `AirdropConfig`, a Arena em `ArenaBattleConfig`, tacos em `AirdropConfig.*Bat`).

### Coliseu (`EventConfig.Rotation`)
| Id | Evento | Em uma linha |
|---|---|---|
| `CosmicEgg` | Ovo Cósmico | batata quente: segure o ovo até o fim (Tung com taco atrapalha); prêmio = Ovo Cósmico grande + 💎/Cofre por segundos segurando |
| `Pinata` | Piñata Absurda | burro pendurado no centro; prêmio pelo dano dos SEUS brainrots (a cada meta de dano, % do Cofre + 💎) |
| `KingOfTheRing` | Rei da Colina | círculos que pulam pela arena; mais tempo dentro ganha |
| `PatapimBoss` | Chefão Brr Brr Patapim | jogadores batem nele com o Taco do Patapim (% da Vida máxima por tacada, `BatDamage`); ele anda e ataca (onda de choque, raízes, Floresta, PULE!, investida); quem tirou 12% da Vida dele ganha o Ovo da Natureza (2 com 30%) |
| `Ufo` | Invasão OVNI | naves soltam raios; o mais perto do meio de cada raio ganha talento e 💎 no time |
| `ArenaBattle` | Arena (4 times) | luta em tempo real de 4 jogadores (robôs completam); prêmio por colocação |

### Ilha (`EventConfig.IslandRotation`)
| Id | Evento | Em uma linha |
|---|---|---|
| `Airdrop` | Bombardiro | o avião solta uma caixa num ponto da ilha; tacos para disputar; quem abre ganha Ovos Cósmicos, 💎 e % do Cofre |
| `GoldenFrigo` | Frigo Dourado | um Frigo dourado corre pela ilha; quem encosta primeiro ganha |
| `EggHunt` | Caça aos Ovos | 10 ovos de Páscoa escondidos em 1 minuto; cada um paga na hora |
| `Balloon` | Balão da Fortuna | balão roda a ilha jogando moedas (💰 Cofre, 💎, talento, níveis) |
| `Volcano` | Vulcão | quem está na praça vai para uma ilha flutuante; fugir das bolas de fogo; quem sobrevive ganha |
| `Hexagon` | Hexágono | camadas de pisos que somem ao pisar; o último de pé ganha |
| `LavaFloor` | Caos | arena no mar; a cada 5 s um perigo: tornado, chuva de meteoros ou lava subindo; quem sobrevive ganha |

Prêmios crescem com o nível do melhor brainrot do jogador (nível 1 = metade do % do Cofre) e com o **bônus de evento** (+% por dificuldade da Torre completa e por rebirth).
As notas abaixo descrevem cada evento em detalhe (ataques, tempos, bots, tacos, tralhas do Coliseu e a tabela completa de prêmios).


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Eventos e prêmios

Lista de todos os eventos e do que cada um dá (12/11/2026; números conferidos no código em 21/11/2026). Agenda em Evento do Bombardiro (ciclo global de 12 min desde 12/11/2026; era 20). Os ovos de evento (Cósmico, caixa do Bombardiro, Ovo da Natureza) vêm com tamanho sorteado igual ao do campo (`EggService:StoreEventEgg`).

"Pelo nível" = o valor vai do mínimo (brainrot mais alto no nível 1) ao máximo (nível 200): `Server/Events/Reward.byTopLevel`. "% do Cofre" = fração do limite do Cofre paga em moedas, com o multiplicador. "N s de renda" = N × o que os pedestais geram por segundo (o "Moedas/s" do Tab, com o multiplicador; mínimo 13/s): `Reward.income` = `ShowcaseService:GetIncome` (14/11/2026; antes valia sempre 13/s, então "270 s" dava bem menos que 270 × a renda). Vale também nas recompensas do PvP (divisões, vitórias do dia).

**Cofre pelo nível** (21/11/2026, pedido do usuário): o % do Cofre de todo evento, menos Arena e Piñata, é o do brainrot mais alto no nível 200; no nível 1 vale a metade, em linha reta no meio (`EventConfig.VaultLevelOne` 0,5, `Reward.vaultByLevel`/`vaultLevelScale`). Bombardiro e Caça aos Ovos pagavam em segundos de renda e agora pagam em % do Cofre.

**Diamantes em dobro** (11/12/2026, pedido do usuário): todo 💎 de evento × 2 (menos Piñata e OVNI) e a moeda 💎 do Balão × 3 (60 → 180), direto nos números das configs. A tabela de cada evento abaixo ("# | Evento | Cofre | 💎") ainda tem os valores de antes.

Bônus de evento (`Reward.bonus`): tudo abaixo × (1 + 15% por dificuldade da Torre completa + 15% por rebirth, até 10) = de ×1 a ×3,4. Ficam de fora os ⭐ níveis do Balão e o OVNI.

| Evento | Onde | Quem ganha | Prêmio |
|---|---|---|---|
| Ovo Cósmico | Coliseu | Quem estiver com o ovo no fim | Ovo Cósmico na mochila, com [Tamanho](brainrots.md) sorteado de 250% a 400%, todos com a mesma chance (`EggConfig` `MinSize`; desde 16/12/2026 também o do Bombardiro). Moedas e 💎 só pelo prêmio de segurar, linha de baixo (17/11/2026: saiu o 100% do Cofre + 100–300 💎 do vencedor) |
| Ovo Cósmico | Coliseu | Todo jogador que segurou o ovo 1 s ou mais, vencedor incluído (17/11/2026; antes só quem mais segurou) | De 1 a 25 s em linha reta: 20–400 💎 (11/12/2026; era 10–200) (× 2 no nível 200) e 20%–175% do Cofre (nível 1) a 40%–350% (nível 200) (`HoldPrize`; 21/11/2026, era até 600%) |
| Ovo Cósmico | Coliseu | Quem participou (30 s dentro e andou 30 studs) | 45 s de renda (mín. 150 moedas) + 10 s de renda por roubo |
| Piñata Absurda | Coliseu | Cada jogador pelo próprio dano | 50% do Cofre + 40 💎 a cada 20 mil de dano dos SEUS brainrots (fica fora do dobro de 11/12/2026; 40 💎 desde 28/11/2026, era 50; 13/11/2026: era 75% pelo dano do servidor inteiro; antes 15% a cada 76,5 mil e sem diamantes; `DiamondsPerGoal`) |
| Rei da Colina | Coliseu | 1º e 2º (mais tempo no círculo) | 1º: 400–1.600 💎 (11/12/2026; era 200–800) + 200%–400% do Cofre, os dois pelo nível (21/11/2026; era 400% fixo; 14/11/2026, o dobro, era 100–400 e 200%); 2º: metade (taco do Rei desde 12/11/2026: recarga de 3 s e metade da força, `AirdropConfig.KingBat`) |
| Chefão Brr Brr Patapim | Coliseu | Quem tirou 12% da Vida dele com o taco (07/12/2026; era 10%, `EggShare`), se ele morrer | **1 Ovo da Natureza** na mochila, ou **2** com 30% ou mais da Vida (16/12/2026, `EggCount`, `BigEggShare`/`BigEggCount`; Raro 44%, Épico 25%, Lendário 12,5%, Mítico 12,5%, Prismático 6% = Patapim 3% + Morangofanto 3%; sem Comum e Incomum desde 13/11/2026) + 100%–200% do Cofre + 200–400 💎 (11/12/2026; era 100–200), os dois pelo nível (21/11/2026; era 150% fixo e sem 💎). Desde 07/12/2026 a luta é com o Taco do Patapim: 3–4% da Vida por tacada |
| Invasão OVNI | Coliseu | Só o mais perto do meio de cada raio (um ganhador por nave; raio de 5 s a cada 7 s, uns 50 s no evento) | Sem moedas e sem bônus de evento. Por segundo, em cada um dos 3 do time: +4 num talento atual sorteado, até o teto (era +2 até 21/11/2026), e 3,5% do máximo de diamantes do brainrot de volta (enche em uns 29 s; era 7% até 07/12/2026; fica fora do dobro de 11/12/2026); marca verde no chão (o círculo do Cofre) sempre embaixo da nave, do tamanho da área que ganha (12/11/2026) (taco do OVNI com recarga de 3 s desde 12/11/2026, `AirdropConfig.UfoBat`; o campo de ovos continua 2 s) |
| Arena (4 times) | Coliseu | 1º a 4º lugar | 1º: 500–1.400 💎 pelo nível + 300% do Cofre (11/12/2026, era 250–700; 13/11/2026: era 250–1.500); 2º: 40% disso; 3º: 25%; 4º: 10%. Isso é com 1 jogador contra 3 robôs: cada jogador de verdade a mais na mesma luta soma +40% para todos (`PerExtraPlayer`; 4 jogadores = ×2,2, o 1º leva até 3.080 💎 + 660% do Cofre) |
| Bombardiro (caixa) | Ilha | Quem abrir a caixa | 30% de chance de um Ovo Cósmico, e cada um que sai rola de novo (pode vir vários; 14/11/2026, antes 1 garantido + 25% de mais um; `AirdropConfig.CosmicEggChance`) + 250%–500% do Cofre pelo nível (21/11/2026, `AirdropConfig.VaultShare`; era 900 s de renda) + 600–1.400 💎 pelo nível (11/12/2026, era 300–700; 13/11/2026: era 200–2.000). Ninguém abriu: quem mais segurou E ganha 50% dos 💎, sem ovo. Com 5+ jogadores caem 2 caixas (`ExtraCrates`) e a mesma pessoa pode abrir as duas |
| Frigo Dourado | Ilha | Quem encostar primeiro | 500–1.400 💎 (11/12/2026; era 250–700) + 250%–500% do Cofre, os dois pelo nível (21/11/2026; era 100% fixo; 💎 desde 13/11/2026, era 150–1.500). Quem persegue: 8% disso por segundo perto, até 100% |
| Caça aos Ovos | Ilha | Cada ovo achado (10 no total, divididos entre todos, 1 minuto) | Por ovo, na hora: 100–350 💎 (11/12/2026; era 50–175) + 30%–60% do Cofre, os dois pelo nível (21/11/2026; era 75–225 s de renda). Os 10: até 3.500 💎 + 600% do Cofre |
| Balão da Fortuna | Ilha | Cada moeda pega (9 rajadas, de 6 + 1 por jogador moedas) | Por moeda: 💰 15%–30% do Cofre pelo nível (21/11/2026; era 42% fixo, antes 60%) · 💎 180 (11/12/2026; era 60) · ⚔️ +8 num talento de cada um do time (21/11/2026) · ⭐ +8 níveis em todo o time (20/11/2026, sem bônus de evento); chances 37/33/16/14%. Sozinho caem 63 moedas: pegar todas no nível 200 dá uns 700% do Cofre + 3.750 💎 |
| Evento Vulcão | Ilha | Quem sobrevive até o fim | 200–1.600 💎 (11/12/2026; era 100–800) + 300%–600% do Cofre, os dois pelo nível (21/11/2026; era 240%–840%). Morreu: 10% a 50% disso, pelo tempo que ficou vivo |
| Hexágono | Ilha | Quem sobra (ou todos de pé no fim dos 90 s) | 200–1.600 💎 (11/12/2026; era 100–800) + 300%–600% do Cofre, os dois pelo nível (igual ao Vulcão; 23/11/2026). Caiu: 10% (1º a cair) a 50% (2º lugar) disso, pela colocação |
| Caos | Ilha | Quem sobrevive aos perigos até o fim | Igual ao 1º da Arena: 500–1.400 💎 pelo nível + 300% do Cofre; morreu: 10% (1º a morrer) a 40% (último). Tudo × jogadores que entraram: até 4 igual à Arena (2,2x), 8 = 4,4x (06/12/2026). 💎 em dobro desde 11/12/2026 junto com a Arena |

Números: `EventConfig.Events.*`, `AirdropConfig`, `ArenaBattleConfig.Reward`/`PlaceShares`.

#### Ranking (21/11/2026)
Prêmio de quem ganha, brainrot mais alto no nível 200, sem o bônus de evento. Ordem: % do Cofre, depois 💎.

| # | Evento | Cofre | 💎 | Extra |
|---|---|---|---|---|
| 1 | Vulcão (sobreviveu) | 600% | 800 | |
| 2 | Bombardiro | 500% | 700 | 30% de Ovo Cósmico, rola de novo |
| 3 | Frigo Dourado | 500% | 700 | |
| 4 | Rei da Colina (1º) | 400% | 800 | |
| 5 | Ovo Cósmico (segurou 25 s) | 350% | 400 | Ovo Cósmico |
| 6 | Arena (1º, contra robôs) | 300% (fixo) | 700 | |
| 7 | Patapim | 200% | 200 | Ovo da Natureza |
| 8 | Caça aos Ovos (por ovo) | 60% | 175 | |
| 9 | Piñata (por 20K de dano) | 50% (fixo) | 50 | sem teto |
| 10 | Balão (por moeda) | 30% | 60 | talento, níveis |
| 11 | OVNI | — | — | talento e 💎 dos brainrots |

Nível 1 = metade do Cofre (menos Arena e Piñata, que são fixos).

Maior potencial (evento perfeito para um jogador, nível 200): Piñata (sem teto: 200K de dano = 500% + 400 💎), Bombardiro com 2 caixas (1.000% + 1.400 💎 + ovos sem teto), Balão (sozinho, pegar as 63: ~700% + ~1.250 💎; com mais gente caem mais, mas divididas), Arena com 4 jogadores (660% + 1.540 💎), Caça aos Ovos (os 10: 600% + 1.750 💎), Vulcão (600% + 800 💎), Frigo Dourado (500% + 700 💎), Rei da Colina (400% + 800 💎), Ovo Cósmico (350% + 400 💎 + ovo).
- Ovo Cósmico (12/11/2026): quem pega corre +130% por 1,5 s (era +90%) e quem carrega fica 30% mais lento (06/12/2026, pedido do usuário; era 25%, antes 15%).
- Piñata: os marcos NÃO sobem com o tempo; é sempre um a cada 20 mil de dano do próprio jogador (20K, 40K, 60K...), pela conta `math.floor(dano do jogador / GoalDamage)` (individual desde 13/11/2026).
- Eventos da ilha (12/11/2026, pedido do usuário): faltando 10 s para começar (`EventConfig.IslandHideTeamsBefore`) até acabar, os brainrots que seguem os jogadores somem para todo mundo (atributo `IslandTeamsHidden` no Workspace, posto pelo `AirdropService` e pelo `EventService`; `FollowController` esconde). O cartão do Frigo Dourado diz "EVENTO DA ILHA" (como o do Bombardiro) e "🏝️ Evento da ilha, fora do Coliseu!" no aviso.
- Frigo Dourado, perseguição (12/11/2026, pedido do usuário): cada segundo a até 40 studs do Frigo (era 30 até 13/11/2026) vale 8% do prêmio de quem pega (13/11/2026; era 6%, antes 2,5% e 1%) (diamantes e moedas do Cofre), pago no fim, até 100% (`ChaseRange`, `ChasePerSecond`). Quem pegou o Frigo ganha só o prêmio inteiro.
- Frigo Dourado, movimento (13/11/2026, pedido do usuário): muda de direção a cada 0,75 s (`ForceTurnEvery`; era 1,5), pelo menos 40° (`ForceTurnMin`), sempre para um lado com o trecho inteiro até a próxima troca livre (+30%, `TurnClearExtra`; sem nenhum, aceita a metade). Algo na frente antes da hora: vira na hora, sem parar (`turn` no `Server/Events/GoldenFrigo`). A batida (parar e escolher, `bounce`) só sobra quando não tem nenhum lado livre.
- Frigo Dourado, pegar (22/12/2026, pedido do usuário): quem vê o toque é a TELA do jogador, no Frigo desenhado nela (`GoldenFrigoController` `touched`, a até `TouchRadius` 3 studs). Na hora ele para e sai a explosão amarela, e o remote `FrigoTouch` vai para o servidor. Lá (`GoldenFrigo` `claim`) só se confere: ninguém pegou antes (ordem de chegada no servidor) e, nos últimos `TouchRewind` 0,3 s, o jogador esteve a até `TouchServerRadius` 6 studs de algum lugar por onde o Frigo de verdade passou (`trail` + `PositionHistory`). Recusou = ele volta a correr e a tela só tenta de novo em `TouchRetry` 0,3 s. Saiu o `TouchBackExtra` (hitbox 7 studs mais comprida para trás). Ver Servidor e cliente.

- **Bônus da Torre** (13/11/2026): cada dificuldade da Torre completa soma +15% em tudo (13/11/2026; era 25%, vale também para quem já tinha completado) o que os eventos pagam (moedas, diamantes e partes do Cofre; `Server/Events/Reward.bonus`, `TowerConfig.EventBonusPerStage`, pelo `data.TowerStages`). Ver [Luta e Torre](pve.md).
- 14/11/2026 (pedido do usuário: textos "mal formatados, expositivos e confusos"): o `Goal` de cada evento (`EventConfig`) e os textos do cartão do Bombardiro (`AirdropController`) ficaram curtos, com o prêmio na frente e uma quebra de linha (ex.: "Encoste no Frigo Dourado primeiro!" / "Ganha 💎 e moedas!"). OVNI = texto do usuário: "Aumenta talentos e recupera os diamantes dos brainrots equipados!". No aviso, "Corre pro Coliseu!"/"Fique no Coliseu!"/"🏝️ Fora do Coliseu!" com uma linha em branco antes do `Goal`.
- 14/11/2026 (pedido do usuário): roubar o Ovo Cósmico encostando +30% de alcance no chão (`StealRadius` 3,38; era 2,6).
- 14/11/2026 (pedido do usuário): o ovo do evento aparece como um ovo do campo de 250% (`VisualSize`: 3,6 × 4,2 = 15 studs, no chão e na cabeça) e o círculo embaixo dele, que também é a área de pegar, cresce 4,2x (raio 16,8; era 4). O roubo conta a distância até o corpo de quem carrega, não até o ovo.
- 18/11/2026 (pedido do usuário): no Frigo Dourado, de 10 s antes até o fim, os times seguem em tamanho 0% (sem o Tamanho), na formação normal (`EventConfig` `TeamsZeroSize` → Workspace `IslandTeamsZeroSize` → `FollowController`).
- 14/11/2026 (pedido do usuário): perseguição do Frigo Dourado vale a até 60 studs dele (`ChaseRange`; +50%, era 40).
- 14/11/2026 (pedido do usuário): PvP (Arena Ranqueada) dá boost de moedas pelo rank ATUAL, enquanto os troféus ficarem lá: Platina III ou acima +100%, Mestre I ou acima +300% (vale o maior; `ArenaConfig.RankBoosts`, `ArenaService` `refreshRankBoost` a cada mudança de troféus e ao entrar, aviso quando muda). Saiu o Boost de Campeão (+50% por 30 min ao chegar em Platina). Diamantes dos prêmios de rank do PvP ×10: Prata 1.000, Ouro 2.500, Platina 5.000, Diamante 10.000 💎 (`ArenaConfig` `Prize.Diamonds`; as [Conquistas](metas.md) voltaram ao valor de antes).
- 14/11/2026 (pedido do usuário: o "Boost do PvP" e o aviso de Platina saíam antes de a luta acabar): no PvP os troféus vão para o save na hora (sair no meio não escapa da derrota), mas as moedas da luta, os prêmios de rank, a coluna de troféus, o boost e o aviso do servidor só entram quando a luta acaba de passar na tela ("BattleShown", pular/fechar ou o prazo; `BattleService:AfterShown`) ou o jogador sai (`ArenaService` `releaseFight`, `pendingFight`/`held`). Os valores mostrados no fim saem do `Reward.quote` (calcula sem pagar) e o boost novo vale da luta seguinte em diante.

### Tralhas e Octógono

O Octógono é o Coliseu no meio do mapa (`Map.Octagon`). Volta para Brainrot Fighter.

**Velocidade** (05/11/2026): fora do Octógono o jogador anda **40% mais rápido** (24 × 1.4 = 33.6; `GameConfig.OutsideArenaSpeed`). Dentro dele volta ao `WalkSpeed` 24, pelo atributo `InArena` (`CharacterService`).

#### Tralhas (`JunkService`, `Config/JunkConfig`)
- **Cair:** 12 tipos de tralha caem no chão do Octógono, mais rápido quanto mais gente estiver coletando. Cada uma tem um halo na cor da categoria (Comum, Prata, Dourada, Rara). As Raras ganham um feixe de luz e um aviso para o servidor inteiro.
- **Pegar:** é só encostar. A pilha fica soldada na cabeça.
- **Mochila:** a melhoria Mochila limita quantas cabem (3 a 15).
- **Lentidão** (05/11/2026; números de 09/11/2026): as **3 primeiras tralhas deixam 8% mais lento cada**, e as outras **5% cada**, somando (3 = 24%, 4 = 29%, 5 = 34%...). A [Árvore de skills](terreno.md) (Jogador) tira uma parte. A lentidão nunca passa de **60%** (`JunkConfig.SlowFirstCount/SlowFirst/SlowPerJunk/MaxSlow` 0.6; antes 12%/8% e até 70%). Cabem **4** tralhas na mão (`CarryCapacity`, era 3).
- **Braços para cima:** com tralha na mão, os braços do personagem ficam para cima e parados, segurando a pilha. Todos os jogadores veem (`Client/CarryPoseController`; giro do ombro em `JunkConfig.CarryArmAngle`). Funciona com as juntas antigas (`Motor6D`) e as novas (`AnimationConstraint`). Se não achar os braços, escreve no Output `[BF][C][CarryPose] ... Juntas: ...`. Ver Conceitos de Roblox (Motor6D).
- **Entregar:** basta entrar no PRÓPRIO terreno (pisar no `Floor` dele). Todas as tralhas viram moedas **dentro do Cofre** (05/11/2026): Cada tralha vale um **valor fixo**: Comum, Prata e Dourada valem **10** moedas, e a **Rara vale 150** (`JunkConfig.Categories.*.Coins`, 05/11/2026). Desde 09/11/2026 os valores são **3x** os de 07/11 (Comum 90, Incomum 135, Rara 225, Épica 450, Lendária 1350). Em 10/11/2026 tudo pela metade e a Lendária dobrada depois: Comum 45, Incomum 68, Rara 113, Épica 225, Lendária 1350. Em 14/11/2026 (pedido do usuário): **Comum 45, Incomum 100, Rara 200, Épica 400, Lendária 3000**. A [Árvore de skills](terreno.md) soma mais. O jogador coleta encostando no Cofre, e aí entra o multiplicador. Ver [Cofre e vitrine](terreno.md).
- **Morreu carregando:** as tralhas caem de volta no Octógono.
- **Com tralha na mão não dá para teleportar** (05/11/2026): o jogador tem que levar andando. Setas em "V" no chão mostram o caminho até o terreno (`JunkGuideController`). As mesmas setas levam ao Ovo de Ninho até o jogador comprar o 1º ovo (10/11/2026).
- **Botão "🗑️ Largar"** (05/11/2026): fica no meio da tela, embaixo, e só aparece com tralha na mão. Ele apaga as tralhas sem pagar nada (remote `DropJunk`, `Client/Controllers/JunkDropController`). Depois de largar, fica **1.25 s sem poder pegar tralha** (`JunkConfig.DropPickupBlock`).
- Atributos no Player: `Carrying` (quantas carrega) e `CarryCapacity`.
- A **Trituradora** foi tirada em 05/11/2026.

- **Tralhas novas** (06/11/2026, pedido do usuário): os 20 modelos da pasta `models/TRALHAS` (`.obj` do Blockbench com textura PNG). O `tools/obj_to_bbmodel.py` refaz cada caixa (eixos pelas arestas, posição, UV de cada face pelos cantos; conferido com o rádio, igual ao `.bbmodel` original) e o `tools/bbmodel_to_luau.py --scale 0.25 --max-zoom 4` (o dobro do tamanho de antes, pedido do usuário; 16 unidades = 4 studs) monta `Config/BlockModels/Junk<Nome>`. Todas as faces dos 20 numa imagem só (`assets/models/Junk/atlas.png`, `tools/merge_atlases.py`, que reempacota face por face).
  - O pneu vem sem as peças "agua" do `.obj` (`--skip agua`): o usuário quer o pneu vazio.
  - **Comum (10 moedas):** Pneu Velho, Coco Vazio, Latinhas Amassadas, Caranguejo de Bandeja, Sacos de Lixo, Cone de Trânsito, Vaso de Planta.
  - **Incomum (15):** Rádio Velho, Liquidificador, Placa de Pedestre. (A Boia Salva-vidas saiu: o modelo tem um defeito.) **Rara (25):** Bandeja de Lanche, Notebook Rachado, Poltrona Rasgada, Cadeira de Luxo. **Épica (50):** TV Antiga, Geladeira Enferrujada, Fogão Velho, Caixa Registradora. **Lendária (150):** Mala Perdida.
  - **Chance de cair:** a raridade primeiro (Comum 75%, Incomum 15%, Rara 6%, Épica 3%, Lendária 1%; `JunkConfig.RarityChance`), depois uma tralha dela, todas iguais.
  - Todas menos as Comuns têm um feixe de luz na cor da raridade (`BeamHeight` 10). Épica e Lendária giram; a Lendária avisa o servidor.
  - **Como caem:** a cada 15–25 s caem de 3 a 6, até 25 no chão; o servidor abre com 6. **Duram 3 min e meio** no chão (`Lifetime` 210).
  - **Não afundam no chão:** o `JunkModel` põe o pivô no ponto mais baixo de todas as peças (peça "Base", 0,03 abaixo) e o `JunkService` mede a altura de verdade do chão com um raio em cada ponto (o piso do mapa está 0,2–0,4 acima do antigo `FloorY` 3,0, e as baixinhas ficavam enterradas).
  - **Resolução:** atlas a 8x (`--max-zoom 8`), em várias imagens (`assets/models/Junk/atlas.png`, `atlas_2.png`...; `tools/merge_atlases.py` põe cada modelo inteiro numa página). O liquidificador usa `--translucent` (o vidro semitransparente aparece com a transparência).
  - **Pegar** (07/11/2026): caixa invisível "Hitbox" fixa no centro da tralha (`HitboxSize`; era 7x6x7 e crescia com a tralha, 1x2x1 desde 12/11/2026, 1,5x2x1,5 desde 06/12/2026). Além do Touched, o `JunkService` confere a cada 0,1 s quem está dentro da caixa (`pickupTick`): o Touched de peça ancorada às vezes não disparava (rádio e placa não eram pegos passando por cima).
  - **Pegar na hora na sua tela** (06/12/2026, pedido do usuário): o `JunkController` confere a mesma caixa por quadro; dentro dela e, pelo que o cliente sabe, dá para pegar (vivo, sem ovo do campo, `Carrying` + pegadas ainda sem resposta < `CarryCapacity`, não largou nos últimos `DropPickupBlock`) = a tralha some só na sua tela (peças, brilho e feixe) e toca o som de pegar. O servidor continua decidindo e a pilha na cabeça só aparece quando ele confirma (essa confirmação não toca o som de novo). Sem resposta em 1,2 s (`PREDICT_TIMEOUT`) = volta a aparecer e só some de novo depois de sair da caixa e voltar.
  - **Brilho no chão** (07/11/2026): as Comuns não têm (`Categories.Common.Halo = false`); as outras têm um brilho redondo que some nas bordas (8 círculos um dentro do outro, cada um com 7,5% de cor, num `SurfaceGui` 0,08 acima do chão; `JunkConfig.Halo`). Antes era um disco Neon cheio.
  - Pneu: modelo `.obj` novo do usuário (07/11/2026), mesma textura.
  - **Flutuando** (07/11/2026): o raio do chão saía 12 studs acima e via tudo do mapa, inclusive as coisas dos eventos (pasta do evento fica no `Map`): tralhas paravam em cima da Piñata, do disco do Rei etc., lá no alto e sem dar para pegar. Agora só o piso do Octógono (peças sólidas) e o Terrain, saindo 2,5 acima do `FloorY`.
  - **Chão embaixo da tralha inteira** (07/11/2026): o raio mede o centro e 8 pontos num círculo do tamanho da tralha e usa o mais alto (`floorUnder`); o caranguejo entrava no emblema do meio (0,2 mais alto) quando caía na borda dele.
  - **Pilha na cabeça:** `StackHeight` por tralha (fração da altura que conta); o vaso de planta e a cadeira de luxo usam 0,5.
  - **Piscar antes de sumir** (07/11/2026): pisca a tralha inteira (peças sólidas e as faces `Texture` das peças finas). Antes só as sólidas piscavam e as finas ficavam (pernas do caranguejo, fiapos do coco): parecia modelo quebrado.
  - **Tralhas "sem partes"** (07/11/2026, causa de verdade): o `JunkController` guardava a posição com `GetPivot()` na hora em que a tralha chegava no cliente; às vezes a `PrimaryPart` ainda não estava ligada, a posição saía do meio da tralha e, ao cair ou girar, ela era enterrada (sobravam só as peças de cima: bocas e botões do fogão). Agora usa a peça "Base" (espera por ela) e liga a `PrimaryPart` no cliente.
  - **Largar** (07/11/2026, pedido do usuário): as tralhas da mão caem no chão num círculo de `DropRadius` 5,5 em volta do jogador (raio no mapa todo, só peças sólidas), sem cair do céu (atributo `Dropped`): saem do peito do jogador (atributo `DropFrom`) num arco curto de 0,45 s, girando um pouco, e somem em `DroppedLifetime` 20 s (piscam só no último quarto). Pegou de novo, ficam na mão como qualquer outra. `onFloor` guarda quando cada uma some.
  - **Travas do Largar** (07/11/2026, pedido do usuário): cada tralha conta quantas vezes foi largada (atributo `DropCount` no chão, `carryDrops` na mão); na 3ª (`DropFastAfter`) some em 1 s (`DropFastLifetime`). Largar fora do Octógono não põe nada no chão: as tralhas caem do céu dentro dele (com aviso).
  - **Valor 3x** (07/11/2026): Comum 30, Incomum 45, Rara 75, Épica 150, Lendária 450.
  - Árvore de skills: "Caçador de raras" vale para Rara, Épica e Lendária; "Tralha valiosa" para Comum e Incomum.

- **Feixe e brilho das tralhas** (08/11/2026, ideia do usuário: rodavam 180°, deitavam, afundavam no chão e se soltavam da tralha ao largar):
  - O servidor **não cria mais** feixe nem brilho dentro do Model da tralha.
  - Cada cliente faz os dois à parte (`JunkController`, pasta `Workspace.JunkFx`), no X/Z da peça "Base" e na altura do chão de verdade, achada por um raio que ignora as tralhas e os personagens.
  - Eles ficam parados e em pé. Cair do céu, girar e o arco da largada mexem só na tralha.
  - Somem junto com ela.
  - A 1ª tentativa, que tirava do Model os que vinham do servidor, não resolveu.
- **Log da tralha da mão** (08/11/2026): o Output avisa cada vez que alguém fica sem as tralhas da mão sem entregar no terreno, com o motivo:
  - morreu (voltam ao Octógono);
  - largou durante um evento (somem, porque o chão está guardado);
  - entrou na luta da Arena.

#### Lixeira (06/12/2026, pedido do usuário)
- **Chances como os ovos e Sorte de caixa** (06/12/2026, pedido do usuário): o detalhe da mochila mostra "Chances (+X% de Sorte de caixa e baú)", 💰 % do Cofre 100%, a raridade do brainrot na cor dela (Prismático em arco-íris) e ele embaixo (??? até descobrir), cada um com a chance (`Extra.renderTrashOdds`). A chance do brainrot cresce com a Sorte de caixa e baú pela regra dos ovos (`EggOdds.single`: fatia × (1 + Sorte × peso da raridade), o "nada" fica igual; servidor `ShopService` e tela usam a mesma conta). 0,4% aparece como "?" (abaixo de 1%, `LuckConfig.HiddenChanceBelow`); +100% de Sorte = 1,6%, +200% = 2,7%.
- Item `ShopConfig.TrashCan` ("Lixeira", Raro, efeito `TrashCan`), fora da `ShopConfig.Chests` (não sai pescando nem de baú). Fica na seção **Caixas** da aba Itens da mochila, a segunda, depois de Baús (`Extra.ItemKinds` Id "Crates"; `Extra.itemKind`; 26/12/2026, pedido do usuário: a seção Tralhas saiu), botão "Abrir" e, com 2 ou mais, "Abrir xN" igual ao dos baús (até `ShopConfig.ChestMultiOpenMax` 10; 06/12/2026, pedido do usuário): cada uma com o próprio dado do brainrot, moedas somadas.
- **Ganhar**: na ENTREGA no terreno, cada tralha entregue tem `JunkChance` (6%) de dar uma (`JunkService` `grantTrashCans` no `deliverTick`), só a que ninguém tinha largado antes de pegar (`DropCount` 0 guardado em `carryDrops`: largar e pegar de novo não sorteia). Um aviso no alto da tela com o total: "🗑️ Ganhou N lixeira(s) na tralha!".
- **Abrir** (`ShopService`): SEMPRE `VaultShare` (10%) do limite do Cofre em moedas × (1 + "Caçador de raras" `JunkValuePercent`), **sem** o multiplicador de moedas (`ShopConfig.trashVaultShare`). `BrainrotChance` (≈0,133%, um terço dos 0,4% de antes desde 06/12/2026) de vir o **Pa Pa Pim Pa Pa Pum** (só sai daqui; `EggService:GrantSpecies`: talentos com Sorte de talento, mutação como ovo, tamanho por faixas `SizeBands` (06/12/2026: 0–199% 66,58%, 200–349% 27,06%, Titã 350–400% 6,36%; era 0–400% igual), passa do limite da mochila, aviso para o servidor).
- Texto da mochila com a % de verdade do jogador (`ShopConfig.describe(item, JunkValuePercent)`; Correio mostra a base).
- Tela: `HatchController:PlayDirect` = só o fim da animação de abrir ovo (sem ovo nem chacoalhar): o brainrot girando com os textos, depois o 💰 parado no meio com o valor exato (`Format.integer`). Várias: `HatchController:PlayDirectMany` (os brainrots lado a lado) e depois o 💰 com o total. Resposta `{ Trash = { Coins, Results, Result?, Count } }`. O 💰 tem 60% da célula por `UIScale` em cima de texto de 100 px (`COIN_ICON`/`COIN_TEXT`): o `TextScaled` para em 100 px e o 💰 ficava pequeno.

#### Briga no Octógono
- Os brainrots do time batem nos dos outros jogadores no ringue, sempre no inimigo mais perto. Sem brainrot inimigo, eles empurram o jogador inimigo. O jogador nunca perde Vida.
- A Vida da briga fica guardada por brainrot. Um nocauteado só volta depois de o dono ficar 10 s fora do ringue, e volta com 25%. A Vida enche no terreno.

#### Eventos (`EventService`)
Os eventos duram de 60 a 90 s. **Agenda global** (10/11/2026, pedido do usuário; `Shared/Events/EventSchedule`, `EventConfig.Schedule`): ciclo de 20 min contado de um horário fixo (`Epoch` 10/11/2026 00:00 UTC), igual em TODOS os servidores, sem guardar nada: minuto 0 e 10 = a Máquina de Vendas troca o estoque (rodadas de 10 min do `ShopRules`, que já caem nesses minutos; os ovos depois), minuto 5 = evento do Coliseu (`Rotation`, com peso), minuto 15 = evento da ilha (`IslandRotation`: Bombardiro e Frigo Dourado). O evento de cada ciclo sai de `Random.new(Seed + ciclo)` e nunca é um dos 2 anteriores da mesma lista (a da ilha só tem 2, então alterna). Não adia nem sorteia de novo. O telão mostra sempre o próximo do Coliseu. O `EventService` roda os do Coliseu e o Frigo; o `AirdropService` roda o Bombardiro (o minuto 15 é a hora em que ele aparece no céu). Saíram `EventConfig.Interval`/`FirstDelay`, o saco embaralhado, `AirdropConfig.Interval`/`MinPlayers`/`RetryDelay` e o `EventLock`. (Antes: a cada 8 min, num saco embaralhado.) Nunca acontecem junto com o Evento do Bombardiro, que é fora do ringue.
- **Ovo Cósmico:** batata quente (sem o emoji de ovo em cima desde 05/11/2026; o feixe de luz mostra onde está). Pega encostando e rouba com chance pelo Poder. Quem estiver com ele no fim ganha. Desde 10/11/2026 os times dos jogadores **não aparecem** no Coliseu durante ele (`HideTeams`: o `BrawlService:SetHidden` para de mandar as posições e o `BrawlController` some com eles pelo atributo `TeamsHidden` do Coliseu). Roubo por toque (12/11/2026, hitbox afinada a pedido do usuário): raio 2 no chão entre as raízes (era 4), de 3 abaixo até 7 acima de quem carrega (antes sem limite de altura), compensação de atraso 0,15 s (era 0,3); `EventConfig...CosmicEgg.StealRadius/StealAbove/StealBelow/StealLagSeconds`. Em 13/11/2026 (pedido do usuário): raio 2,6 (+30%) e até 5 abaixo (2 studs a mais). A hitbox do roubo é a do jogador que carrega (raiz dele), nunca a do ovo. Desde 14/11/2026 o ovo tem o tamanho de um ovo do campo de 250% e o círculo/área de pegar cresce junto (`VisualSize`, ver Eventos e prêmios).
  - **Círculo de luz no chão** (07/11/2026, pedido do usuário): enquanto o ovo está solto, um tapete invisível "EggRing" com `AreaRing.mark` (o mesmo efeito do Cofre e da Máquina de Vendas, `Client/AreaRingController`) do tamanho da área de pegar (`PickRadius` 4), na cor do brilho do ovo. Desde 07/11/2026 aparece já com o ovo caindo do céu e voltando ao centro (no chão onde ele vai parar) e só some quando alguém pega o ovo e no fim.
  - **Pulo duplo** (06/11/2026, pedido do usuário): dentro do Octógono, enquanto vale, apertar pular no ar dá mais um pulo da mesma altura (uma vez até encostar no chão), com uma fumacinha no pé que some em 0,75 s. `EventConfig.Events.CosmicEgg.DoubleJump` (outro evento ganha pulo duplo só pondo o campo), `Client/DoubleJumpController` (o pulo é do cliente; segurar o botão não dispara); remote `DoubleJump` → o `EventService` repassa `DoubleJumpFx` para os outros verem a fumaça.
- **Piñata Absurda:** ganha prêmio quem causar dano.
- **Rei da Colina** (antes "Rei do Ringue", refeito em 05/11/2026; `Server/Events/KingOfTheRing`):
  - um círculo dourado no piso fica parado 2 s e pula bruscamente (0,35 s) para outro lugar, por 1 minuto;
  - visual: cilindro dourado semitransparente que some em degradê subindo (`Shared/Events/FadeBeam`: placas finas com `SurfaceGui` + `UIGradient`, porque peça não tem transparência em degradê; desde 06/11/2026 todos os feixes do jogo usam o mesmo: caixa do Bombardiro, tralhas raras e Ovo Cósmico; os das tralhas raras e do Ovo Cósmico com metade da altura desde 06/11) e um disco no piso com o topo 0,06 acima e o resto afundado (antes a base ficava no plano do piso e piscava);
  - ganha quem ficou mais tempo dentro dele (a linha do alto mostra o seu tempo e o do 1º);
  - 1º: 50 a 200 💎 pelo nível do seu maior brainrot (`Reward.byTopLevel`) e 50% do limite do Cofre em moedas (com o multiplicador); 2º: metade; os outros nada.
- **Chefão Brr Brr Patapim:** só ataca jogadores e dá o Ovo da Natureza. Cada golpe tira **40 de Vida fixo** (o jogador tem 100, mais os nós de Vida da [Árvore de skills](terreno.md)). Cada ataque de brainrot tira **0,2%** da Vida máxima dele (`HitFraction`, 05/11/2026). Tempos em `EventConfig.Events.PatapimBoss` (05/11/2026):
  - o círculo vermelho das raízes enche em **1.5 s** (`Roots.Telegraph`; a animação "summon" toca mais rápido para pisar na hora, `StompAt`);
  - a espera entre um ataque e outro é de **1 a 2.5 s** (`AttackGap`).
- O Portal Glitch, que dava mutação, foi tirado junto com as mutações.
- **Arena** (08/11/2026): luta de 4 jogadores com o time inteiro, que entra pelo círculo verde do centro. Tudo em Arena (evento).

Falta testar tudo isso com vários jogadores (ver as pendências em Brainrot Fighter).
- **Telão (Jumbotron)** subiu 12 studs (06/11/2026, pedido do usuário; feito no Studio pelo MCP, no mapa salvo): `Jumbotron`, as duas `JumbotronTrim`, `HubCable` e `Hub` em `Map/Octagon`; os 4 `Cable` foram refeitos da mesma ponta na torre até o novo centro (y 58, ~60,9 studs cada). Vai para `map/` no Ctrl+S.

#### Mudanças de 06/11/2026 (pedido do usuário)
- **Sem PvP na briga**: os brainrots não batem mais nos brainrots nem nos jogadores dos outros (`BrawlConfig.PvP = false`); só nos alvos de evento (Piñata, chefão). Desde 10/11/2026 as habilidades de área também não acham os brainrots dos outros (`enemiesNear`).
- **Dono morto**: o time some e para tudo até ele renascer (o `BrawlService` conta morto como fora do Octógono; o `FollowController` esconde).
- **Taco de treino** (`AirdropConfig.EventBat`; desde 09/11/2026 com o modelo do taco do Bombardiro, antes duas peças de madeira; já vem na mão e não dá para guardar, `Bat.keepEquipped`): quem está no Octógono no **Rei da Colina** e no **OVNI** ganha; derruba 1 s e joga menos longe (45 studs, subida 60). Sai ao deixar o Octógono e no fim do evento (`Server/Events/EventBats`). Os dois tacos ficam no `Server/Events/Bat` (`Bat.give/has/remove/removeAll/lastHitAt`).
- Nave tombada (corrigido 06/11): o pivô era o disco, um cilindro girado; agora é uma peça invisível "Root" sem rotação.
- **Textos de ganho**: `BrainrotService:AnnounceGain(player, brainrot, { Talent = { Hp = 2 }, Diamonds = 12 })` → remote `BrainrotGain` → `Client/GainFxController` mostra "+2 ❤️ talento" / "+12 💎" subindo em cima do brainrot (modelo da briga ou o que segue o dono). Usar em toda fonte nova de talento/diamante.
- OVNI (ajuste de 06/11/2026): **só um ganha** por vez, quem está mais perto do meio do raio (para os jogadores se baterem), e ele brilha verde (Highlight "UfoGlow"); a nave vai até 25 studs do centro (era 18) a 11 studs/s (era 9); diamantes 10% por segundo (era 5%). Em 10/11/2026: diamantes 7% por segundo, e entrar no raio já paga um tick na hora (uma vez por raio; o próximo vem 1 s depois). Hitbox do raio 20% maior que o desenho (`BeamHitScale` 1.2: 6 studs de raio, o feixe continua com 5).

- **Todos os eventos com qualquer número de jogadores** (07/11/2026, pedido do usuário): o `MinPlayers` saiu do Rei da Colina, do Patapim e do OVNI; o Bombardiro usa `MinPlayers = 1`.
- **Entrega das tralhas** (07/11/2026): direto no saldo ao entrar no terreno, não mais no Cofre.

#### Ajustes de 07/11/2026 (noite)
- Feixe de luz das tralhas: `FadeBeam.build{ Rigid = true }` deixa todas as placas ancoradas e sem solda. Antes elas eram soltas e soldadas na base, e às vezes a física derrubava o feixe (deitado ou entrando no chão).
- "🗑️ Largar" durante um evento que guardou as tralhas do chão (`JunkService:StoreFloor` até o `RestoreFloor`): as da mão só somem, não caem no Octógono.
- Velocidade do jogador +20%: `GameConfig.WalkSpeed` 24 → 28,8 (fora do Octógono continua ×1,4).

**Ritmo dos golpes na briga** (13/11/2026, pedido do usuário): igual ao da Arena (evento), pela Velocidade do brainrot (`CombatConfig.attackInterval`; 500 = 1/s, 2000 = 2/s), com lentidão e SpdUp mudando a Velocidade (`BrawlSkills.attackInterval`). O `Interval` dos papéis em `BrawlConfig.Roles` não marca mais o ritmo (o `Damage` continua).

#### Coliseu 50% maior (13/11/2026)
- Tralhas caem até 39 do centro (`JunkConfig.Spawn.Apothem`, era 26; o piso útil `BrawlConfig.FloorApothem` 40,5). Eventos com as medidas × 1,5: OVNI zanza até 37,5 a 16,5 studs/s; Rei da Colina até 28,5 do centro e pulos de no mínimo 18; círculos do Patapim até 36; Ovo Cósmico com área 73,5, portões a 75,75 (vão 27, altura 21, LED do mesmo tamanho da borda da arena), Tung nascendo a 36 do centro e o ovo caindo de 90 (o telão vai até ~87). Contagem grande para quem está até 150 do centro. O tamanho dos círculos, das hitboxes e dos brainrots da briga não mudou (os jogadores têm o mesmo tamanho).

#### Rei da Colina com 2 círculos, Patapim com mais linhas, 2º OVNI (13/11/2026, pedido do usuário)
- **Rei da Colina:** círculo de raio 9 (era 6) e **dois círculos** (`Circles` 2) pulando juntos. O destino de um nunca encosta no do outro: centros a pelo menos 2 × raio + 1 (`CircleGap`). Contar = estar em qualquer um. Atributos do 2º com "2" no fim (`KingFrom2`...). Bots vão para o círculo mais perto.
- **Patapim:** a onda de choque sai em **+1 linha reta a cada 3 jogadores batendo nele** (brainrots que acertaram nos últimos 5 s), até **3 linhas** de uma vez (`Slam.PlayersPerExtraLine/MaxLines/HitterWindow`). A 1ª no jogador mais perto, as outras nos próximos (pelo menos 40° entre elas, `MinLineAngle`) ou espalhadas. Quem está em mais de uma linha leva uma vez só.
- **Tung do Ovo Cósmico:** mais rápido (`Bot.SpeedFactor` 0,46552; +15% em 14/11 e de novo em 16/11/2026) e pulo mais alto (`Bot.JumpHeight` 15,625; +25% em 14/11 e em 16/11). Hitbox alta desde 16/11/2026 (jogadores na pilastra escapavam): `TungBat.HitHeight` 46 / `HitBelow` 6 = de 6 abaixo da barriga até 40 acima, através de parede (o taco nunca checou parede). Roubar o ovo vale até 11 studs abaixo de quem carrega (`StealBelow`, era 5).
- **OVNI:** com **5 ou mais jogadores no servidor** quando começa, vem uma **segunda nave** (`ExtraShipPlayers`, `MaxShips`), com trajeto, raio e ganhador próprios. Atributos da 2ª com "2" no fim.
- **Tralhas:** +30% por vez: 4 a 8 a cada leva (era 3 a 6) e 7 na chuva pós-evento (era 5). O limite no chão continua 25 (`MaxOnFloor`).

- 13/11/2026 (pedido do usuário): onda de choque do Patapim com +50% de alcance (`Slam.Length` 45, era 30) e +25% de largura (`Width` 15, era 12).
- 14/11/2026 (pedido do usuário): tralhas acima de Comum caem 50% mais (`JunkConfig.RarityChance`: Comum 62,5%, Incomum 22,5%, Rara 9%, Épica 4,5%, Lendária 1,5%; eram 75/15/6/3/1) e os lotes caem 25% mais rápido (`Spawn.Interval` 11,25 a 18,75 s; era 15 a 25).

- **Saco de Diamantes** (14/11/2026, modelo do usuário `saco de diamante.bbmodel` → `Config/BlockModels/JunkDiamondBag`, `--scale 0.25 --max-zoom 8`, atlas próprio em `assets/models/JunkDiamondBag`): tralha **Lendária** que vale só **50 💎** (`JunkConfig` campo `Diamonds`), nenhuma moeda. Os 💎 crescem só com o "Caçador de raras" (`JunkValuePercent`); a "Tralha valiosa" e o multiplicador de moedas não contam (`JunkService` `junkDiamonds`). Entregou no terreno = `AddDiamonds`. O chip da mochila no HUD cresce para o lado com " · 💎N" quando tem um na mão (atributo `CarryDiamonds`). Divide a chance da Lendária com a Mala Perdida. Flutua 1,2 stud acima do chão subindo e descendo 0,3 a cada 2,4 s (`Float`, só desenho no `JunkController`); aviso "Um Saco de Diamantes" (`Article`).
- **Patapim (14/11/2026, pedido do usuário):** a onda de choque sai **sempre em 3 linhas** (`Slam.Lines`; a regra de +1 a cada 3 jogadores só vale sem `Lines`), a pelo menos **15°** uma da outra (`MinLineAngle`, era 40), cada uma mirando um jogador diferente (o mais perto primeiro; faltando jogador, espalhadas em volta). Raízes: **7 círculos sorteados** + 1 embaixo de cada jogador (`Roots.RandomCircles`, era 5).
- Saco de Diamantes vale **45 💎** (14/11/2026, pedido do usuário; era 50), × Caçador de raras.

#### Patapim: Floresta e itens (14/11/2026, pedido do usuário)
- 3º ataque **Floresta** (`EventConfig.Events.PatapimBoss.Forest`, EventFx `BossForest`): chão inteiro (raio 45) enche de vermelho do centro à borda em 1,5 s (50% mais que as Roots), menos 2 círculos verdes (raio 7, efeito `AreaRing` como o do Cofre); cheio, espinhos no chão todo; quem ficou fora dos verdes leva dano e fica preso (`RootSeconds`). Os ataques são sorteados entre os três (o 1º é a onda).
- Itens contra ele: Jakalopita e Julgamento tiram `ArtificialFraction` (0,05%) cada, a cada golpe (`OnArtificial` do `SetBag` ← `BrawlSkills.bagAttack`). A parte de cada jogador agora é a fração tirada (`dealtBy`).
- Briga: a janela do Julgamento recomeça junto com as habilidades de início, a cada `RestartSeconds` (10 s).
- Floresta (ajuste 14/11/2026): carga 1,8 s (+20%), espinhos e prisão de `SpikeSeconds` 1,25 s, disco verde opaco 0,12 acima do vermelho (`SAFE_LIFT`; o vermelho transparente cobria o verde).
- OVNI (14/11/2026, pedido do usuário): naves pelo número de jogadores no servidor (`ShipsByPlayers`: 2 com 3+, 3 com 7+; `MaxShips` 3); quem entra durante o evento faz nascer as que faltam.
- Floresta (ajuste 2, 14/11/2026): carga 1,62 s (-10%), espinhos/prisão 1 s; da carga até os espinhos sumirem, paredes invisíveis nos 8 lados da borda do Coliseu (LED, `MapConfig.Octagon.Apothem`): ninguém entra nem sai (`buildForestWalls`).

#### Paredes invisíveis do alto (15/11/2026, pedido do usuário)
- **Só no Ovo Cósmico desde 26/12/2026** (pedido do usuário; `ClosedArena = true` no `EventConfig`). As paredes da borda na Floresta e no Pulo do Patapim NÃO entram nisso: são parte do ataque e ficam (tirei por engano e o usuário mandou voltar no mesmo dia).
- Coliseu do Blender (26/12/2026): a pasta `Blockers_mid_event` é montada pelo `tools/coliseum/new_coliseum` e fica direto em `Map/Coliseu`: 8 paredes rentes à parede por dentro, de 17,3 (alto dos corredores) a 72 de altura, então nenhuma cornija nem janela serve de degrau; mais uma coluna em cada torre. As dos 8 pilares com tocha saíram em 31/12/2026 (pedido do usuário): dá para subir neles também no Ovo Cósmico. `lune run tools/coliseum/check` enche o Coliseu de "ar" a partir do meio e confere que não há saída, e que o lugar mais alto para ficar, fora os pilares, é o último degrau (17,36).
- Luzes que marcam o limite: `ZoneEdge` (LED em volta da arena, apótema 44,4, topo em 5,33, por cima do meio-fio) vale para todo evento da arena; no Ovo Cósmico ele some e acende o LED dos 4 portões (`EventStageController` `refreshGates`, `Gates.StripDistance` 72,45). Rei da Colina, OVNI e Arena desenham as próprias luzes por cima da areia (4,76) e da estrela (5,04), mais baixas que as de antes (4,80 e 5,15).
- Pasta `Map/Coliseu/Coliseu externo/Blockers_mid_event` (`MapConfig.Octagon.MidEventBlockers`), salva no mapa. O usuário fez 3 de exemplo e o resto foi copiado girando em volta do centro: `COLISEU_BLOCKER_WALL` em cima das 8 faces, portões e diagonais (y 37–67), `COLISEU_BLOCKER` alto em cima das 8 torres e `COLISEU_BLOCKER` baixo nas 4 faces diagonais (y 18–32). 20 peças.
- Só colidem durante evento do Coliseu (`EventService` `setMidEventBlockers`: liga no `startEvent` se o evento não é `Outside`, desliga no `finishEvent`). Os portões continuam livres; quem fecha é o evento (`EggGateBlock` do Ovo Cósmico). Desde 09/12/2026 (pedido do usuário) o `EggGateBlock` só é sólido para quem está com o ovo (atributo `EggCarrier` do Coliseu, conferido no cliente pelo `EventStageController`); o resto entra e sai durante o evento.
- Mexer à mão: manter dentro da pasta (qualquer peça nela vira bloqueador).

#### Piñata: gráfico de dano (15/11/2026, pedido do usuário)
- `Pinata` soma o dano de cada brainrot (`damageByUnit`) e manda no `EventResult` o `DamageReport`; o `EventController` abre o `Client/UI/DamageReport` só com a aba Dano causado (opção `Fields`).

#### Piñata pendurada, de blocos (26/11/2026, pedido do usuário)
- Modelo novo no estilo dos modelos de blocos (fotos de piñatas de burro do usuário): `tools/modelgen/pinata.py` gera o `.bbmodel` (abre no Blockbench) e, com `--luau`, `Config/BlockModels/PinataDonkey` + `assets/models/PinataDonkey/atlas.png` (id da textura em `assets/models/textures.json` "PinataDonkey"). Franja de papel crepom pintada pela altura de verdade (listras de 5 pixels que continuam de perna a orelha: linguetas de 1–2 pixels da faixa de cima, linha de sombra, tiras de 2 colunas em dois tons), cascos pretos, focinho creme com narinas, olhos de papel, rabo de tiras. Osso vazio `Hang` = onde a corda prende. Prévia sem o Studio: `--preview saida.png` (`tools/modelgen/flat_preview.py`, Python puro). O antigo `Config/EventModels/PinataDonkey` (peças redondas) foi apagado.
- Cliente (`Client/Controllers/PinataController`): monta o burro e a corda (`Hang.RopeLength` 40, pedaços com a transparência de `RopeFade`, some no ar), gira devagar na corda (`SpinSeconds` 26, pela hora do servidor). A cada marco SEU de dano (`GoalDamage`, 26/11/2026; antes a cada 6 golpes, `Swing.Hits` saiu; o servidor manda `EventFx` "PinataGoal" só para o dono): pisca branco (Highlight, `FlashSeconds`) e leva um tranco para a esquerda/direita da TELA (eixo = olhar da câmera na hora), alternando o lado; pico em `Attack` 0,05 s, depois balanço que morre (`Period`, `Decay`); tranco novo no meio troca na hora. Cada tranco toca o som `Swing.Sound` (26/11/2026, áudio do usuário 119803404503059; 3D no burro, volume 0,216 (era 0,27; antes 0,45), ouve até 400 studs, tom sorteado de 40% mais grave a 25% mais fino a cada toque (`PitchMin` 0,6, `PitchMax` 1,25): `PitchMin`/`PitchMax`). Só na tela de quem bateu (o som também: cada um ouve o seu). Junto com o tranco, moedas e diamantes estouram do burro (`Client/UI/PinataLootFx`, `Pinata.Loot`): clarão dourado (`VaultCoinFx.burstAt`) com o som de coletar o Cofre (todas as camadas do `SoundConfig.VaultCollect`, a mais alta em 0,18 e as outras na mesma proporção, tom sorteado de 20% mais grave a 20% mais agudo: `Loot.CollectSound`), 16 moedas 3D (a moeda do Cofre) e 10 💎 de tela (BillboardGui) para cima e para os lados, quicam 2 vezes no chão do Coliseu e somem encolhendo; Gráficos Baixo = metade. Textura borrada ao nascer (26/11/2026): o atlas já era pré-baixado, mas o Roblox só sobe a textura em alta quando desenha o modelo; então a marca `PinataAnchor` vai na contagem de 10 s (`Pinata.Prepare`, atributo `Hidden`; `Cancel` apaga) e o cliente monta o burro com 0,99 de transparência (1 o Roblox nem desenha) até o `Start` tirar o `Hidden`. O ícone de redução de dano vai no modelo do cliente.
- Textura pré-carregada ao entrar no jogo (`Client/Controllers/ImagePreloadController` `EVENT_MODELS`, junto com os atlas dos brainrots): sem isso o burro surgia em blocos de cor lisa até a textura baixar. Modelo de blocos novo que aparece de repente num evento = pôr o id nessa lista.
- **Roda de 24 lugares** (26/11/2026, pedido do usuário): `EventConfig.Events.Pinata.Spots` (`Count` 24, `PerOwner` 3, `Radius` 10) vai no `SetBag`; o `BrawlService` (`bagSpot`) dá a cada dono um grupo de 3 lugares vizinhos no círculo (um por brainrot do time, pelo `Index`), guardado em `bag.SpotGroups` até ele sair do servidor; os primeiros donos ficam o mais longe possível uns dos outros (2 jogadores = lados opostos). O brainrot anda até o lugar dele e só bate parado lá. Com os 8 jogadores, os 24 formam o círculo inteiro. Na tela (`BrawlController`), parado ele olha para a `PinataAnchor`. Sem `Spots` (Patapim) continua como antes.

- 20/11/2026 (pedido do usuário): Ovo Cósmico sem prorrogação. No zero, só ganha quem está COM o ovo; ovo no chão = ninguém ganha.
- 21/11/2026 (pedido do usuário): lotes de 6 a 10 (era 4 a 8) e `RarityChance` Comum 57%, Incomum 22,5%, Rara 12%, Épica 6%, Lendária 2,5%.
- 06/12/2026 (pedido do usuário): lotes de 8 a 12 (era 6 a 10) e, sem nenhuma tralha no chão, o tempo até o próximo lote corre 2x (`Spawn.EmptySpeed`; `JunkService` conta o que falta, `batchLeft`).
- **Som das habilidades na briga** (04/12/2026, pedido do usuário: "apenas as habilidades"): Piñata, Ovo Cósmico, Rei da Colina, Patapim etc. tocam os mesmos sons de habilidade da luta por turnos (`BattleFxConfig`), mas 3D no lugar do brainrot pelo `Client/UI/BrawlSound` (inteiro até 30 studs, some até 220: `BattleFxConfig.BrawlSound`). Liga no `BrawlController` `onSkill`: pneu/Arrancada (`RushSounds`), Napalm (explosão), Sete Vidas (`ReviveSound`), curas (`HealSound`, uma por vez), mordida do Glorbo (`PassiveHitSounds`), revide do Cappuccino no soco de sangue e o do Blueberrini (Fx `Counter`, emitido pelo `BrawlSkills` na Guarda do 1º golpe); onda e Bobrito no `BrawlFx`; bombas e Za Warudo já tinham. Golpe básico e levar golpe seguem sem som na briga. **Só os SEUS** (04/12/2026, pedido do usuário): habilidade de brainrot de outro jogador não toca som (Piñata e eventos do Coliseu; `unit.silent` no `onSkill`, que o `BrawlFx` também olha); a Arena (luta) continua com todos.
- 05/12/2026 (bug do usuário): sons das habilidades da briga (Piñata, Patapim, Ovo Cósmico...) e explosões somem até 120 studs do brainrot (`BattleFxConfig.BrawlSound`/`ExplosionSounds` `MaxDistance`, eram 220): só dentro do Coliseu e um pouco fora.

#### Guia até o Coliseu (06/12/2026)
Evento do Coliseu no anúncio, na contagem ou acontecendo: placa "EVENTO" (Evento Vulcão usa a mesma, `Client/UI/EventSign`; desde 06/12/2026 no desenho da seta "SEU TERRENO": texto e ▼ na cor do evento com contorno escuro) na entrada da rua que sai da praça e setas verdes no chão andando em esteira até o portão (`Client/Controllers/ColiseuGuideController`; rua reta x 0, z 263–348, chão medido por raio). Só no cliente.

**Time na briga = o mesmo modelo** (06/12/2026, pedido do usuário: aparecia uma "cópia"): o servidor continua mandando nas posições da briga (`BrawlService`), mas o `BrawlController` pega emprestado o modelo que já seguia o dono (`FollowController:Lend`; anda `BLEND_TIME` 0,4 s de onde estava até a posição da briga) e devolve ao sair (`GiveBack`: tira barra, Highlight e selo da briga; o time volta andando de onde ficou). Emprestado = o `FollowController` não mexe nele (`lent`). Dono entra com `InArena`: o time segue à vista até `LEND_WAIT` 1,5 s esperando a briga (menos com `TeamsHidden`). Sem modelo do time, a briga monta um novo como antes.

- 07/12/2026: Rei da Colina com 45 s (`Duration`, era 60); o seu contorno amarelo é conta da sua tela (`EventStageController` `kingInsideHere`, todo quadro), o servidor continua contando o tempo. Contorno verde das áreas de evento todo quadro (`EventZoneController`).

#### Patapim com taco, andando e o ataque PULE! (07/12/2026, pedido do usuário)
- **Luta com o taco**: os brainrots não lutam mais nele e somem no Coliseu (`HideTeams`). Quem está no Coliseu ganha o **Taco do Patapim** (`AirdropConfig.PatapimBat`: o Super Taco do Balão na aparência e na recarga, hitbox 40% menor para os lados e para a frente), que **não pega em jogador**, só nele (`Bat.addExtraTarget`). Cada tacada tira **3% a 4% da Vida máxima** (`BatDamage` 0,04 − até `BatDamageJitter` 0,01). Acerto = piscada branca + animação de levar golpe + som do taco acertando + um som do coco do Burbaloni (`CocoHitVolume`), para todos (EventFx `BossBatHit`); quem bate vê na hora (previsão pela mesma conta da hitbox, `Shared/Events/BatReach`).
- **Prêmio com 12%** da Vida dele tirada (`EggShare`, era 10%): 1 Ovo da Natureza; com **30% ou mais** são 2 (`BigEggShare`/`BigEggCount`, 16/12/2026).
- **Anda** entre os ataques (`WalkSpeed` 9, vai para perto de um jogador sorteado, `WallMargin` 8 da parede, troca a cada `Retarget` 3 s; `AttackGap` 1,5–3 s, era 0,25–1,75). Atributos `WalkFrom/WalkTo/WalkAt/WalkSpeed/Facing` no modelo (`Shared/Events/PatapimArena`), desenho no `Client/Controllers/PatapimController` (o servidor nunca move as peças).
- **Avisos nunca passam da parede** do Coliseu: linhas da onda param na parede (nenhum canto passa, `barToWall`, `Length` no EventFx); círculos das raízes que passariam são desenhados em 24 faixas cortadas na parede (`PatapimArena.strips`); raízes sorteadas caem em volta do centro da arena; Floresta e Pulo enchem a partir do centro da arena.
- **4º ataque PULE!** (`Jump`, EventFx `BossJump`): igual à Floresta sem círculos verdes, paredes na borda e "PULE!" piscando na cabeça dele até encher. Na hora, a tela de cada um confere se o personagem está no ar (`FloorMaterial` Air); no chão e dentro da arena = remote `PatapimJumpHit` → dano + preso 1 s.
- 07/12/2026 (pedido do usuário): Patapim anda 2x mais rápido (`WalkSpeed` 18), ataca a cada 1,5 s (`AttackGap` 1,5–1,5, era 1,5–3) e o Taco do Patapim tem 2 s de recarga (era 6,8).

- 07/12/2026: Pulo do Patapim sem espinhos: o vermelho enche a partir DELE (faixas de 1,5 stud cortadas pelas duas bordas na parede, `PatapimArena.strips`/`farthestCorner`) e na hora saem 3 ondas de choque do 3º golpe do Tung (`BattleFx.shockwave`, a onda pode passar da parede; `EventConfig...Jump.Waves`).
- 07/12/2026: Floresta também enche a partir dele (mesmo vermelho cortado, `fillFloor`); Floresta e Pulo com raio 67,5 (+50%, `FloorRadius`; fora = salvo, conferido no servidor e na tela); verdes a até SafeSpread dele e sempre inteiros dentro do Coliseu.
- 07/12/2026: 5º ataque do Patapim, **Investida** (`EventConfig...Charge`, `PatapimBoss` startCharge/updateCharge): animação nova "roar" (gorila comemorando) mirando num jogador sorteado (atributo `AimTarget` no modelo → `PatapimController` gira certinho e põe a borda vermelha), corre 3x mais rápido até 10 studs ou 2 s; chegou = círculo de 8,4 (EventFx `BossHammer`, 40% maior que o meteoro) em 0,6 s + animação nova "hammer" (punho martelo duplo) + onda de choque; quem está nele = dano, preso 1 s (`root` com `quiet`) e afunda 50% só no desenho (atributo `PatapimSinkUntil` no personagem; C0 da junta da raiz; volta ao morrer). Animações em `tools/modelgen/patapim_anims.py`.
- 07/12/2026: onda do Pulo anda o vermelho inteiro (`Jump.Waves` TimeScale/WallHeight/Segments/Rocks → `BattleFx.shockwave(..., extra)`); Floresta prende 1,4 s; Investida raio 10,5 e pulável com os pés a 6+ studs do chão (conferido na tela, remote `PatapimHammerHit`); ataques com cargas escondidas (`Charges` 2, volta cheia depois de `RechargeAfter` 3 outros) e no máximo `MaxRepeat` 2 seguidos (`PatapimBoss` `pickAttack`/`spendCharge`).
- 07/12/2026: Investida atropela (`Charge.Ram`, `PatapimBoss` `ram`); `PlayerDamage` 49; `Charge.Telegraph` 0,4.
- 16/12/2026 (pedido do usuário): PULE! tira 99 de Vida de quem não pulou (`EventConfig...Jump.Damage`; os outros ataques seguem o `PlayerDamage`).
- 08/12/2026: Investida enche em 0,3 s (`Charge.Telegraph`), raio 13,65 (+30%) e pés a 5+ studs do chão escapam (`SafeHeight`).
- 07/12/2026: Piñata: veneno do Pa Pa Pim Pa Pa Pum (`EventConfig.Events.Pinata.Poison`: cada golpe +1 acúmulo até o MaxStacks; a cada 2,5 s, 20% do Ataque por acúmulo como dano verdadeiro, número verde, conta como habilidade no gráfico; `Pinata` `tickPoison`).
- 07/12/2026: fim do Patapim (morreu ou acabou o tempo) = tudo dele some na hora: avisos, ondas, raízes, espinhos e "PULE!" ficam na pasta `EventStage/PatapimFx` (`EventStageController` `Boss`, apagada quando o `EventState` sai de Running; agendados conferem `Boss.gen`, nem avisam o servidor); no servidor o `Finish` solta quem estava preso (`rootedJump` + `Push.release`) e tira o `PatapimSinkUntil`.
- 07/12/2026: veneno da Piñata é de cada um: acúmulos, dano e marcos por dono, e o número verde vai só para a tela dele (`Net.fire` no `tickPoison`, não `ctx.fx`).

- Evento que leva o jogador para outro lugar (Arena, Vulcão, Hexágono, Caos) apaga as tralhas da mão sem pagar (`JunkService:ClearCarried`; 07/12/2026, pedido do usuário). Evento novo que teleporta = chamar o mesmo.
- 08/12/2026 (pedido do usuário): **todos os ataques do Patapim conferidos no cliente**. Onda (as linhas de terra), raízes, Floresta e atropelo da Investida: cada ataque abre um relatório com id (`PatapimBoss` `openReport`, vale até `HitReportWindow` 1,5 s depois do fim); a tela de quem foi pego manda `PatapimHit(id)` (onda: `EventStageController` `runWave` a cada quadro; raízes/Floresta: na hora do impacto; atropelo: `PatapimController` `checkRam`, atributos `RamId`/`BodySize` no modelo). O servidor só confere id, hora e Coliseu e aplica uma vez. Pulo e martelo já eram assim (`PatapimJumpHit`/`PatapimHammerHit`).
- 08/12/2026 (pedido do usuário): na Piñata, veneno 40% do Ataque por acúmulo a cada 2,5 s (`EventConfig...Pinata.Poison.AtkShare`, era 20%) e Jakalopita dobrada (`MaxHpHitPinataMultiplier` 10, era 5: 2% → +20%).

#### Melhor da piñata (13/12/2026, pedido do usuário)
- Mochila, aba Brainrots: dentro do Coliseu (`InArena`) com a Piñata anunciada, na contagem ou rolando (`EventId` "Pinata" + `EventState` Announce/Countdown/Running), o "Equipar melhores" vira **"Melhor da piñata"**: rosa (`Theme.Pixel.Tints.Pink`) com o contorno em arco-íris (`Client/UI/PinataBestButton`). Remote `EquipPinataBest` → `PinataBestService` (confere a Piñata e o Coliseu: `EventService:GetShownId`, `BrawlService:IsInArena`).
- Conta (`Shared/Brainrot/PinataBest`): Ataque × 0,9 × golpes por segundo pela Velocidade (`CombatConfig.attackInterval`) × habilidade (`Config/PinataBestConfig.Factors`, por espécie e estrelas) + crítico dos artefatos (`CritGains`: o crítico só vale nos golpes) × redução do burro furada pelas Chamas de Goes × (1 + Jakalopita × 7) + veneno do Pa Pa Pim. Só Tridente, Sapatos, Flecha, Chamas de Goes e Jakalopita contam (`ArtifactBases`).
- `PinataBestConfig` é GERADO pela Piñata de verdade do simulador (`lune run tools/battlesim/pinata_factors runs=80`): rodar de novo ao mudar habilidade, a Piñata ou o crítico. Conferir a conta contra o simulador: `lune run tools/battlesim/pinata_best_check`. O veneno fica FORA dos `Factors` (o `PinataBest.dps` soma à parte; 16/12/2026: contava duas vezes).
- Escolha: os 10 melhores sem artefato, cada um com a melhor dupla; os 3 de cima pegam os artefatos em ordem (pilha primeiro, depois os que os escolhidos usavam, depois de outros brainrots livres, que ficam com o lugar vazio). Academia e expedição da mina ficam de fora (eles e os artefatos deles). Parado num carrinho da mina entra e, escolhido, sai do carrinho (17/12/2026, pedido do usuário: "carrinho não é mina em si"; antes ficava de fora sem marca no cartão). Vale para todo botão que o jogador clica ("Equipar melhores", expor melhores); só o encher pedestal sozinho continua pulando o carrinho. [Mina](mina.md)
- **Artefatos voltam no fim** (16/12/2026, pedido do usuário): antes de trocar, o `PinataBestService` guarda em `data.PinataArtifacts` os artefatos de cada brainrot em que mexeu (clicar de novo não troca o que foi guardado primeiro). Acabou a Piñata (ou foi tirada) = `PinataBest.restore` devolve tudo, com aviso na tela; saiu no meio = volta ao entrar. O que foi fundido ou posto à mão em outro brainrot não volta (lugar vazio, nunca cópia). O time não volta, só os artefatos.

### Arena (evento)

Evento novo do rodízio do Octógono (08/11/2026, pedido do usuário). São 4 jogadores, cada um com o time dele (até 3 brainrots), cada um por si. Volta para Brainrot Fighter. Os outros eventos ficam em Tralhas e Octógono, e as regras de golpe são as mesmas da [Luta e Torre](pve.md).

Não confundir com o **PvP** (a antiga Arena Ranqueada; ícone PvP, `ArenaService`), que é outra coisa. No código, o evento se chama `ArenaBattle`.

#### Como funciona
1. **Aviso 1 minuto antes**, como os outros eventos.
   - As tralhas do chão somem quando o círculo aparece e voltam no fim, com a chuva pós-evento.
   - As da **mão** só são apagadas de quem entra na luta, na preparação (`JunkService:ClearCarried`).
   - "Largar" durante qualquer evento continua apagando as da mão, regra de 07/11.
   - O Output mostra o motivo sempre que a tralha da mão some.
2. **Círculo verde no centro** por 60 s (`LobbyTime`). Usa o mesmo efeito do Cofre e da Máquina de Vendas (`AreaRing`), com raio 12. Entram os **4 primeiros** que pisaram no círculo e continuam dentro, e precisam ter time. O 5º em diante fica na fila e entra se alguém sair (decisão minha: o usuário não tinha dito como escolher).
3. **Preparação** (15 s): cada jogador vai para uma arquibancada sorteada e fica parado em pé na fileira colorida da frente. A câmera fica fixa atrás dele, e os 3 brainrots ficam no piso, na frente da arquibancada. Dá para **arrastar** os seus para trocar de lugar. Os outros só veem a formação de quando os brainrots chegaram. Linhas no chão mostram quem luta com quem (as suas em amarelo).
4. **Vagas que sobram viram robôs:** nível = a média dos níveis de todos os brainrots dos jogadores (pedido do usuário, 08/11/2026), com a conta de um brainrot de verdade, sem estrelas nem talento. Cada robô copia de um jogador sorteado o tamanho do time e as raridades, com espécies sorteadas sem repetir no time (no mesmo nível, um Comum tem ~14x menos Poder que um Secreto). Antes, o Poder médio era dividido por 3 e os stats esticados, e aparecia Comum "Nv 200" com stats além do nível 200. O avatar é o padrão clássico do Roblox (cabeça amarela, tronco azul, pernas verdes), com o nome "🤖 Robô <cor>".
5. **Contagem de 5 s** com a formação de verdade de todos e depois a **luta**.
6. **Fim:** a faixa "🏆 <time> VENCEU A ARENA!" para quem lutou. Depois de 6 s (`EndHold`), o cartão do evento mostra a colocação. A câmera e as telas voltam, e o jogador fica solto na arquibancada.
7. **Prêmios:** ainda não definidos (pedido do usuário). O gancho já existe: `ArenaBattleConfig.Rewards[colocação] = { Diamonds, VaultShare }`.

#### Os lugares (`Shared/Events/ArenaBattleLayout`)
- Os times ficam nas 4 faces diagonais do Octógono, na frente das arquibancadas coloridas: A = Verde (NE), B = Vermelho (SE), C = Azul (SO), D = Amarelo (NO).
- Formação, com o time olhando para o centro: **1 = esquerda, 2 = meio, 3 = direita**.
- **Pares do começo:** a esquerda luta com a direita do time da esquerda, na frente do portão entre os dois. O meio luta com o meio do time da frente, no centro. Cada par anda até o meio do caminho.
- **Indo Ali** (16/12/2026, pedido do usuário): não anda; luta parado no lugar da formação e os outros vão até ele, em 4 vagas em volta só para isso. [Habilidade Pedrada](combate.md)
- **24 lugares de luta:** 12 onde cada par se encontra e 12 vagas. A vaga do lado de cada lutador do portão fica para o lado do centro. As 4 vagas do centro ficam na direção dos portões, cada uma colada em 2 dos 4 do meio.
- Os 4 do meio ficam em losango, a 3,5 do centro: golpe em área pega mais de um.
- 08/11/2026: a fila foi para mais perto do centro (raio 22, espaço 6) porque os das pontas ficavam atrás das pilastras dos cantos. O usuário vai diminuir as pilastras depois.

#### A luta (`Server/Combat/ArenaEngine`)
- **Mesmas regras de golpe da Torre:** passivas, crítico, esquiva, espinhos, escudo, a árvore de skills do dono. O `BattleEngine` ganhou ganchos (`targetOf`, `areaOf`, `startFoes`, `onDeath`, `stamp`), e a Torre continua igual.
- **Tempo em segundos:** ataques por segundo em linha reta pela Velocidade (`CombatConfig.RealtimeAttack`/`attackInterval`, 13/11/2026): (1500 + Velocidade) ÷ 2000 = +0,25/s a cada 500 → 0 = 0,75/s, 500 = 1/s, 1000 = 1,25/s, 2500 = 2/s, sem teto (20/11/2026 foi a +0,2 e voltou no mesmo dia; antes +0,33 por 500). Lentidão e bônus de velocidade (SpdUp) mudam a Velocidade, como na Torre. Vale também na briga do Coliseu (Patapim, Piñata; Tralhas e Octógono). A Torre continua por turnos.
- **1 turno = 2,5 segundos** (`ArenaBattleConfig.TurnSeconds`, 13/11/2026, pedido do usuário; foi 6 e depois 4 no mesmo dia): atordoamento, lentidão, fraqueza e arrancada duram turnos × 2,5 s (hora `Until` no motor: `state.turnSeconds`/`state.now` no `BattleEngine`); queimadura, cura por turno e fúria batem a cada 4 s. O balão dos ícones não fala de turnos na Arena.
- **Morte súbita** (`ArenaBattleConfig.Overtime`, 13/11/2026, pedido do usuário): aos 32 s (era 40 até 14/11/2026, pedido do usuário) o dano de todos sobe +300%, e a cada 10 s mais +300% (`state.damageBonus`). Cada degrau manda o evento `Overtime` e a tela mostra "🔥 MORTE SÚBITA! DANO +N%".
- **Vida × 2 na Arena** (`HpMultiplier`): com a Vida da Torre a luta acabava em ~15 s. Com o dobro dura ~40 s e dá para ver as trocas de lugar.
- **Alvo:** o par marcado enquanto estiver colado (alcance 7,5). Quando ele cai:
  - se tem inimigo colado, bate nele sem andar;
  - se tem inimigo vindo para perto, espera;
  - senão, vai para a **vaga livre** mais perto dele que fica colada no inimigo mais perto. A vaga fica **reservada na hora**, e ninguém mais vai para lá.
- Ninguém apanha andando.
- Golpe em área pega os inimigos até 8,5 de quem bate. O enfraquecimento do começo (Gravidade) pega quem vai lutar perto.
- Za Warudo para o tempo do mundo: o resto congela pela duração dele.
- Vence o último time de pé. No limite de 150 s, vence quem tem mais % de Vida. A colocação vem de quem caiu por último.

#### Na tela (`Client/Controllers/ArenaBattleController`)
- Tudo é desenhado no cliente, a partir do roteiro que o servidor manda inteiro (`"Fight"`). Várias lutas acontecem ao mesmo tempo: o golpe começa antes, para a pancada cair na hora.
- O Tung segue o ritmo das 3 animações. Quem errou e vai levar revide fica parado na frente até o revide acertar (ver a coreografia em [Luta e Torre](pve.md)).
- **Barras de Vida e nomes** com um tamanho mínimo em pixels (pedido do usuário: de longe ficavam pequenas). A plaquinha (nome + barra + ícones de buff) fica presa num **ponto invisível no meio do círculo** do brainrot (`labelAnchor`), não no modelo. Ela só anda quando ele anda de um lugar para outro; golpes, avanços, pulinhos e habilidades (onda, voo do Bombardiro) não a mexem (pedido do usuário). As plaquinhas **nunca se encostam**. A cada quadro, na tela, funcionam **em cascata** (`declutter`, `BillboardGui.SizeOffset`, indo rápido mas sem tremer):
  - A plaquinha **mais alta na tela** é posta primeiro e fica no lugar.
  - Cada uma mais embaixo que encostar numa já posta vai para o lado (até 75% da largura dela, `LABEL_MAX_SHIFT`) ou **desce** até ficar livre (`LABEL_DROP_COST`).
  - A de baixo nunca passa por cima da de cima. Pedido do usuário: a barra do Tung passava por cima da Dolphinita, que estava mais no alto.
  - Ficar perto de onde estava no quadro anterior também conta (`LABEL_STICKY`), para a plaquinha não ficar pulando quando os brainrots se mexem.
  - Histórico: no começo só a do meio subia; depois todas subiam; depois iam para o lado; agora é a cascata para baixo. Isso vale de qualquer arquibancada e durante a luta. Antes, só a do meio subia, e nos times vistos de perfil ela caía em cima da do vizinho. Cada brainrot tem um anel na cor do time no chão.
- **Nome** com letra de tamanho fixo, cortado com "…" se for comprido, para não passar da barra. O nível fica à esquerda do nome ("Nv 30. Frigo Camelo"; pedido do usuário) e dentro da barra só o número de Vida.
- **Números flutuantes** (pedido do usuário):
  - dano nos **seus** brainrots em **vermelho**;
  - dano nos outros em **branco** (quem só assiste vê tudo branco);
  - cura de qualquer um em **verde**.
- Placar à direita, com os 4 times e as bolinhas de quem está de pé. A plaquinha "vs ..." em cada lugar saiu (pedido do usuário: informação demais).
- Quem está lutando: as outras telas somem, e as setas das tralhas e os brainrots que seguem o dono também (atributo `ArenaFighter`). O teleporte fica bloqueado.
- As **tralhas da mão são apagadas** quando o jogador vai para a arquibancada, sem pagar e sem cair no chão (`JunkService:ClearCarried`; pedido do usuário).

#### Câmera de quem luta
`ArenaBattleConfig.Camera`. O ângulo é o que o usuário deixou parado no Studio em 08/11/2026: 44,2 do centro, 31,6 de altura, olhando 39° para baixo, para o ponto a 9,3 do centro na direção da arquibancada. A versão anterior era mais baixa.

O mesmo ângulo vale para as 4 arquibancadas (`Layout.cameraCFrame`). Para mudar de novo:
1. Deixar a câmera do Studio parada no ângulo desejado, atrás da arquibancada Verde (NE).
2. Ler `workspace.CurrentCamera` e converter para distância, altura e ponto olhado.

#### Para testar
- "Octógono: começar Arena (4 times)" (círculo de 60 s);
- "Octógono: Arena rápida (círculo 10 s)".

Sozinho, entram 3 robôs. Falta testar com 2 a 4 jogadores de verdade.

#### Prêmios (12/11/2026)
- No molde do Rei da Colina: o 1º ganha 75 a 300 💎 (pelo nível do brainrot mais alto, `Reward.byTopLevel`) + 60% do limite do Cofre em moedas. 2º: metade; 3º: 25%; 4º: 10% (`ArenaBattleConfig.Reward` e `PlaceShares`). Robôs não ganham.
- **Mais jogadores, mais prêmio** (14/11/2026, pedido do usuário): o prêmio acima é o de 1 jogador contra 3 robôs; cada jogador de verdade a mais na mesma luta soma +40% para todos (`ArenaBattleConfig.PerExtraPlayer`; 2 = 1,4x, 3 = 1,8x, 4 = 2,2x). Hoje: 1º lugar 250–700 💎 + 300% do Cofre.

#### Duas lutas ao mesmo tempo (12/11/2026, pedido do usuário)
- Entrada: **20 s** (`LobbyTime`, era 60) e **dois círculos** verdes, cada um com feixe e a placa "ARENA 1"/"ARENA 2" (`ArenaBattleConfig.Rings`: Arena 1 em +14 no X, à esquerda de quem entra pela porta norte; Arena 2 em −14). Até 4 por círculo (fila em cada um).
- Quem luta com quem: somando os dois círculos até 4 jogadores → **uma luta só**, com todos (ex.: 2 + 2). Mais que 4 → **uma luta por círculo, ao mesmo tempo**; quem entrou junto sempre luta junto e as vagas viram robôs (ex.: 3 + 2 → Arena 1 com 3 jogadores e 1 robô, Arena 2 com 2 jogadores e 2 robôs).
- As duas lutas usam as mesmas arquibancadas e o mesmo piso. O servidor manda a cada jogador só as mensagens da luta dele; quem não está lutando recebe a da Arena 1. Atributo `ArenaGroup` (1/2) no Player (fica até o fim do evento) e nos avatares dos robôs (etiqueta `ArenaBotAvatar`); o `Client/ArenaGroupController` esconde, só naquela tela, os jogadores que estão lutando na outra luta e os robôs dela.
- Uma luta acabou e a outra não: quem lutou nela é solto (sai da arquibancada) e os robôs dela somem; o Workspace ganha `ArenaBusyGroup`/`ArenaBusyAt` e quem não está na luta que continua vê no meio do Coliseu "Batalha da arena N em andamento". O evento acaba quando as duas acabam; os prêmios saem no fim, pela colocação em cada luta (o resultado mostra as duas: "Arena 1: … | Arena 2: …", e os dois vencedores ganham o "venceu").
- Nível travado (12/11/2026, pedido do usuário): todo brainrot da Arena luta no nível 50 (`ArenaBattleConfig.FixedLevel`), jogadores e robôs; a força muda por estrelas, talento, tamanho, artefato e árvore de skills.
- **Versão da arena** das habilidades (13/11/2026, pedido do usuário): botão no detalhe do brainrot na mochila, embaixo do nome da habilidade; troca o texto pelo `ArenaDescription` do `SpeciesConfig` (curto, direto; `{1.Turns:s}` = segundos e `{turn}` = um turno, `PassiveText.describe(passive, true)`).
  - Habilidades iguais nas duas versões (25) usam o texto novo como `Description` e não têm `ArenaDescription` (o botão mostra o mesmo texto); só as 16 que mudam na Arena (turnos em segundos, área só perto, NUKE na Arena inteira) têm as duas (13/11/2026, pedido do usuário).

#### Coliseu 50% maior (13/11/2026)
- Todas as medidas da Arena × 1,5 junto com o Coliseu: círculos (raio 18, em ±21), fila do time (33 do centro, 9 entre eles), vagas, alcance (11,25) e área (12,75) dos golpes, velocidade de andar (21), arquibancada (53,25 do centro, pés em 8,46), câmera (66,3 do centro, 47,4 de altura, olhando 13,95 do centro) e o **tamanho dos brainrots** (`UnitScale` 1,5). A luta fica igual na tela; os efeitos de área usam o `AreaRadius` e crescem junto. O alcance dos golpes de cada espécie (`Reach`) cresce com o `UnitScale`.
- Time incompleto (13/11/2026, pedido do usuário): durante a entrada, quem tem 1 ou 2 brainrots equipados vê embaixo da linha do cartão, em vermelho, "⚠️ Só N/3 brainrots equipados!" (`ArenaBattle` `lobbyHud`, `BrainrotConfig.TeamSize`).
- Fim da Arena (14/11/2026): quem lutou vê a tabela de dano do próprio time (Dano causado/recebido/Vida curada; ver [Luta e Torre](pve.md)). Desde 17/11/2026 o fim (`End` com `{}`, sem `Ranked`) não dá mais erro antes da tabela.

- **Troca de alvo** (15/11/2026, pedido do usuário): quem leva `ArenaBattleConfig.SwitchAfterHits` (2) golpes de alguém que não é o alvo dele, e esse alguém tem MENOS Vida atual que o alvo e está colado (`AttackRange`), passa a bater nele (`ArenaEngine` `provoke`, chamado no `stamp` de cada golpe; contagem por atacante em `unit.Provoked`).

- 16/11/2026: preparação 10 s (era 15) e contagem 3 s (era 5), `ArenaBattleConfig`.

- 18/11/2026: círculos da entrada com a parede de luz levantada da área do Vulcão (`Ring.WallHeight` 5, `WallBottom` 0,35) e borda mais forte (`AreaRing.mark` opções `WallBottom`/`Strong`).

- Velocidade das habilidades (19/11/2026, pedido do usuário): até 1 ataque/s nada muda; acima disso as pancadas do padrão (Tung), o StrikeGap, o RecoverTime e as animações aceleram na mesma proporção (2 ataques/s = 2x). Arena: `ArenaEngine` `turnRate` pelo `Rate` dos golpes (o cliente já acelerava por `Ranked.animRate`). Briga do Coliseu: `BrawlSkills.animRate` divide o `hitDelay` e vai no 7º argumento do `BrawlSkill` para o `BrawlController`. Torre (por turnos) não muda.

- 25/11/2026 (bug do usuário): o aviso "🔥 MORTE SÚBITA!" só aparece para quem tem time na luta (`current.mySide`); quem assiste de fora não vê.
- **Combo do Tung sem cortar** (25/11/2026, bug do usuário): depois da última pancada do padrão, o próximo turno espera `ComboTiming.settle` (resto da animação + hora da pancada do golpe 1) + `ArenaBattleConfig.ComboSettle` 0,18 (a andada até o alvo), em vez de só o `RecoverTime` 0,5 (`ArenaEngine` `comboWait`). No mesmo dia (pedido do usuário): a animação da última pancada fica no máximo `ComboLinger` 0,3 s depois dela, aí é cortada e o próximo golpe começa. Vale no evento e no PvP Ranqueado/Solo (mesmo motor). Ciclo do Tung 4,0 → ~4,2 s.
- **Som só perto do Coliseu** (05/12/2026, bug do usuário: ouvia a luta da Torre): quem só assiste o evento ouve inteiro até `BattleFxConfig.ArenaHearing.Full` (100) studs do centro do Coliseu e nada a partir de `Silent` (150). Os sons da luta são de tela (`UiSound`): o `ArenaBattleController` liga o volume (`Ranked.soundScale`) só enquanto desenha a Arena e trata os avisos do servidor, e volta a 1 depois; antes o `ArenaVolume` 0,65 vazava para a luta da Torre ao mesmo tempo. Som atrasado leva o volume de agora (`UiSound.getScale` no 3º argumento do `play`). 17/12/2026 (bug do usuário: explosão do Bombardiro ouvida no mapa todo): a bomba (`BrawlFx.bombs`) cai depois de um `task.delay` e tocava no volume 1; agora guarda o volume ao começar e passa em `ExplosionSound.play(nil, volume)`. 18/12/2026 (bug do usuário: pescando longe, a tela ficava cinza com o Za Warudo e tremia): efeitos de TELA (cinza do Za Warudo, tremor da câmera) só para quem luta e quem está a até `ArenaHearing.Full` do centro do Coliseu (`Ranked.refreshHearing` → `Ranked.screenFx` → `noScreen` no ctx do `BattleFx`, que pula `shake` e o cinza do `timeStop`); a conta do volume é a mesma e já roda no 1º quadro da luta (antes o 1º quadro tocava no volume cheio).
- Desempate sorteado na luta (16/12/2026): ver [Duelo e Arena Ranqueada](pvp.md).

### Evento do Bombardiro

Evento que acontece **fora do Octógono** (pedido do usuário, 05/11/2026). Volta para Brainrot Fighter. Os eventos do ringue estão em Tralhas e Octógono.

#### Como funciona
- **Desde 12/11/2026: minuto 9 do ciclo de 12 min** (o resto abaixo fala do ciclo antigo de 20).
- **Desde 10/11/2026: evento da ilha na agenda global** (ver Tralhas e Octógono): no minuto 15 do ciclo de 20 min em que a lista da ilha sorteia o Bombardiro (alterna com o Frigo Dourado), em todos os servidores ao mesmo tempo; o minuto 15 é quando ele aparece no céu. O que está abaixo sobre 15–30 min e adiar é o jeito antigo.
  - antes de avisar, o `AirdropService` confere se o ringue está parado e se o próximo evento dele está longe;
  - se não estiver, tenta de novo 30 s depois;
  - o `EventService` adia o próximo evento do ringue se cair no tempo da caixa (`Server/Events/EventLock`).
- A linha do tempo, com T = a hora em que a caixa cai:
  - **T − 60 s:** aviso para todos.
  - **T − 20 s:** o Bombardiro Crocodilo aparece no horizonte, bem longe e alto. Ele voa reto com uma **caixa pendurada no lugar do TNT** (só este Bombardiro; o osso `tnt` fica escondido).
  - O voo sempre **atravessa a ilha por cima do Coliseu**, com velocidade sorteada (30 a 60 studs/s, `FlightSpeed`). Metade das vezes a caixa cai antes do meio, metade do outro lado, depois de atravessar (`FarSideChance`).
  - **T − 10 s:** quem está fora do Octógono e sem tralha na mão ganha um **taco de beisebol**, já na mão (09/11/2026, pedido do usuário: todo evento com taco equipa sozinho, como o Ovo Cósmico antes; guardar na mochila põe de volta; com tralha na mão fica guardado até largar). Todos os tacos usam o modelo deste (`Taco`).
  - **T:** a caixa cai num ponto aleatório da ilha (fora da água, entre 90 e 218 studs do centro da ilha: depois do canal; o Coliseu fica na ponta sul desde 09/11/2026). Ela sobe um **feixe dourado meio transparente** que se vê de longe.
  - A caixa fica **1 minuto** no chão. Quando alguém pega ou o tempo acaba, a caixa some e os tacos saem de todo mundo.
- **Pegar a caixa:** segurar E por **2 s inteiros**. Quem leva uma tacada enquanto segura não ganha e precisa segurar de novo.
- **Prêmios:**
  - sempre 1 do **melhor ovo da loja** (o Ovo Estelar);
  - 30% de chance de um **Ovo Cósmico**, e cada um que sai rola os 30% de novo (vários ovos possíveis; 14/11/2026, pedido do usuário; antes 1 garantido + 25% de mais um) e **500% do Cofre** em moedas no nível 200, metade no nível 1 (21/11/2026, `AirdropConfig.VaultShare` + `Reward.vaultByLevel`; era 900 s de renda);
  - **diamantes de 300 a 700**, pelo nível do brainrot de nível mais alto de quem pegou (13/11/2026; era 200 a 2000).
  - Os ovos vão para a mochila.
  - **Ninguém abriu** (13/11/2026): o jogador que mais tempo segurou E na caixa (somando as tentativas; a tacada corta a conta) ganha **50% dos diamantes, sem ovo** (`AirdropConfig.ConsolationShare`). Bots não contam.
- **Taco:**
  - tira **60 de Vida** de quem leva (`AirdropConfig.Bat.PlayerDamage`, 13/11/2026; o jogador tem 100 + skills); os tacos do ovo não tiram Vida.
  - bate uma vez a cada 2 s;
  - acerta quem está até 7 studs na frente;
  - arremessa o atingido em arco (`Server/Events/Knock`, 06/11/2026): sobe a 160 studs/s (`LaunchUp`, ~65 studs de altura, ~1,6 s no ar) e cai 180 studs à frente (`KnockStuds`; o dobro da velocidade para a frente de antes), como **ragdoll** (`Client/UI/Ragdoll`: juntas trocadas por `BallSocketConstraint`, membros colidindo, servidor com a posse da física) por 3 s, e levanta em pé sozinho. No voo o tronco gira (`LaunchSpin`) e os membros saem mais devagar (`LimbLag`) para balançarem: com a mesma velocidade em tudo o corpo voava duro e só amolecia ao cair. Ele fica caído (`PlatformStand`) ANTES do arremesso: em pé, o Humanoid segurava o personagem no chão e só sobrava o empurrão para o lado, e ele fica caído sem levantar por 3 s (`PlatformStand` + velocidade 0); Desde 08/11/2026 o servidor só manda os dados e cada tela desenha: ver Servidor e cliente.
  - a pancada (06/11/2026) é o **braço direito do golpe "attack" do Tung Tung Tung Sahur** tocado no ombro, cotovelo e pulso do personagem R15, e desde 08/11/2026 também o **osso `body` na cintura** (`Waist`: o tronco gira junto, as pernas ficam paradas) (`Client/BatSwingController`, `AirdropConfig.Bat.Swing`). O servidor marca `BatSwingAt` no jogador e o acerto sai 0,3 s depois (`Swing.HitDelay`, pedido do usuário). A animação padrão do Roblox ("toolslash", da espada clássica) foi testada e o usuário achou estranha;
  - pegada (06/11/2026): o `Handle` (invisível, pequeno) fica no **pivô que o usuário marcou no Blockbench** (a origem dos cubos do `baseball.bbmodel`, no cabo) e o modelo é soldado nele. Ao equipar, o servidor calcula o `Grip` pelo `RightGripAttachment` da mão: o pivô no ponto de pegar e o taco apontando para a frente (10° para cima, `GripTilt`) com o braço para baixo, como o taco do Tung. (A pegada da espada clássica deixava o taco em pé no meio do corpo; o grupo "Tudo" do arquivo ainda tem o pivô no topo, por isso vale o dos cubos.)

#### Onde está no código
- Números: `Shared/Config/AirdropConfig`.
- Servidor: `Server/Services/AirdropService` (agenda, caixa, prêmios e taco).
  - Atributos no Workspace: `AirdropPhase` ("Announce", "Flying" ou "Landed"), `AirdropDropAt`, `AirdropEndsAt`, `AirdropFrom` e `AirdropTo`.
- Caixa (a mesma no chão e pendurada): `Shared/Events/AirdropCrate`. O feixe dourado é um `Shared/Events/FadeBeam` (some em degradê subindo), aceso quando a caixa chega no chão.
- Cliente: `Client/Controllers/AirdropController`.
  - Cartão do evento no canto de baixo à direita (`EventCard` "Airdrop", ver [Telas do jogo](fluxo.md)): em breve, chegando, caindo, no chão; quem pegou a caixa (atributos `AirdropTakenBy`/`AirdropTakenAt`) aparece 5 s antes de ele sair. Sem os avisos no meio da tela para todos.
  - Voo do Bombardiro, montado só no cliente: a caixa fica pendurada na ponta da corda (osso `rope`) e o centro dela passa exatamente pelo caminho do voo, para a caixa do servidor nascer no mesmo lugar.
- O empurrão usa o `Push` dos eventos do ringue (Tralhas e Octógono).
- **Hitbox do taco** (08/11/2026, pedido do usuário): alcance 10,5 studs nos dois tacos (era 7), à frente e para os lados. A hitbox nasce 0,3 s depois do clique (`Swing.HitDelay`) e vale por mais 0,15 s (`Swing.ActiveTime`): a cada quadro o servidor olha onde o atacante está e para onde está virado, então virar antes ou dar um "flick" durante a janela acerta. Cada alvo só leva uma vez por pancada.
- **Acerto pelo que quem bate vê** (08/12/2026, pedido do usuário: com lag dava para bater "na frente" de quem corre e acertar sempre, porque o servidor conferia a hitbox nas posições dele, mais novas que as da tela de quem bate). Agora a tela de quem bate roda a mesma hitbox (`Client/Controllers/BatHitController`, `BatReach`, números nos atributos `Bat*` do Tool) nos personagens como aparecem para ela e manda `BatHit(alvo, onde eu estava)`; o servidor volta no tempo (`Server/Events/PositionHistory`, uma foto por quadro, 1,2 s) e aceita se o alvo esteve na hitbox (+1,5 studs) em algum momento dos últimos 0,7 s; acerto de mais de 200 ms atrás só vale se o alvo está agora a até 30 studs de onde levou (`StrictAfter`/`MaxDrift`, pedido do usuário) e quem bate estava a até 5 studs de onde disse (`AirdropConfig.LagComp`). Imunidade, píer, `CanHit`, caído etc. continuam no servidor. Bots e alvos extras (Patapim, zumbis) continuam pela hitbox do servidor. Custo: com ping alto de quem bate, quem leva pode levar até 0,7 s "depois", desde que não tenha ido mais de 30 studs longe de sair na tela dele.
- **Altura da hitbox** (08/11/2026): `HitHeight` 6 studs em todos os tacos, centrada na barriga de quem bate: pular alto desvia. Desde 09/11/2026 (pedido do usuário) 60% mais alta só para cima: `HitHeight` 9,6 com `HitBelow` 3 (de 3 abaixo da barriga até 6,6 acima; conta em `Bat.inHeight`, também no Tung do ovo). Taco do ovo = `AirdropConfig.EggBat` (cópia do `Bat` com as velocidades em 10%).

#### Falta
- Teste real com 2 ou mais jogadores (tacadas e disputa da caixa).

#### Modelo e congelado (06/11/2026)
- O taco é o modelo do usuário (Blockbench, taco com arame farpado e pregos): `assets/models/Taco` → `Config/BlockModels/Taco` (`--scale 0.2`, 4,38 studs, atlas `rbxassetid://127798203471030`). No Tool, um `Handle` invisível no pivô de pegar e o modelo soldado nele (sem a tag do `BlockAnimController`).
- Quem leva tacada fica **congelado** enquanto está caído: atributo `FrozenUntil` no jogador → `Client/FrozenController` mostra o ícone de gelo do usuário (`StatusConfig.Frozen`, `assets/ui/status/Frozen.png`, balão "Caído, sem conseguir levantar por N s") e um contorno azul (`Highlight`). Igual ao ícone de lento ([Buffs e debuffs](combate.md)).

#### Bots (09/11/2026, pedido do usuário)
- Junto com os tacos (10 s antes de a caixa cair) entram **3 bots** a 25–45 studs de onde ela vai cair (`Server/Events/BatBots`, números em `BatBotConfig.Airdrop`; `Count` 0 desliga). Nascem com o taco do Bombardiro na mão e levam tacada como um jogador.
- Andam a esmo até 40 studs do ponto da caixa. Alguém (jogador ou outro bot) chegou a **20 studs**: vão atrás para bater. Acertou: **5 s** sem ir atrás de ninguém. Foram atrás e em **2 s** não chegaram perto para bater: desistem, voltam para a caixa e ficam **2 s** sem ir atrás de ninguém.
- Com a caixa no chão vão até ela e seguram o "E" (2 s, barrinha dourada em cima da cabeça). Bater vem antes da caixa, mas quem começou a abrir **não larga**; só uma tacada cancela. Bot que abre leva a caixa (sem prêmio) e o evento acaba ("AirdropTakenBy" = nome do bot).
- No cliente: corrida/parado pelo `EggDebugBotController` e o golpe do taco pelo `BatSwingController`, os dois pela etiqueta `BatBot` (`Bat.botSwing` marca `BatSwingAt` no Model do bot).

#### Bots levantam onde caem, recarga à vista (09/11/2026, pedido do usuário)
- Antes, num bot (sem jogador) só a cópia de cada tela voava; o corpo do servidor ficava parado e ele "voltava" ao levantar. Agora o `Server/Events/Knock` (`flyBot`) solta o corpo do bot no servidor (`PlatformStand`, velocidade da tacada) e, no fim do `FrozenUntil`, ele levanta em pé onde caiu (raio até o chão). O bot da praça é ancorado de novo nesse lugar. Vale para os bots do Bombardiro, do Rei da Colina, do Ovo Cósmico e o da praça.
- Todos os tacos menos o do Bombardiro derrubam **1,5 s** (`EventBat.DownSeconds`, era 1; os do ovo já eram 1,5). Todos com **2 s** de recarga (`Cooldown`). Desde 13/11/2026 o do Bombardiro tem **2,8 s** (+40%) e 15% menos força (subida 108,8, distância 83,2, giro 5,95); os do Ovo Cósmico continuam com 2 s e a força de antes (`EGG_BASE`).
- Barra fina em cima de quem bateu, descendo até a próxima pancada poder sair (`Client/BatCooldownController`, `AirdropConfig.CooldownBar`; tempo do atributo `BatCooldown` do Tool). Aparece para todo mundo que bate, jogadores e bots.

#### Imune com menu de loja ou da Torre (26/11/2026, pedido do usuário)
- Com a janela da Máquina de Vendas, da Loja de Caixas, da Peixaria, do Correio ou da Torre aberta, ninguém acerta tacada em você (todos os tacos, jogadores e bots).
- O cliente só diz qual janela está aberta (`MenuLabelController` → `MenuOpen` "Shop"/"Tower", sem texto no torso); o `MenuLabelService` confere a cada 0,2 s se o personagem está a até 30 studs do tapete da loja, do balcão, da caixa do Correio ou da entrada da Torre e põe o atributo `MenuShield` no personagem; `Bat.isImmune` olha ele. Números em `AirdropConfig.MenuShield`. Janela aberta longe do lugar não protege. 05/12/2026: também a Máquina de Fusão (`MenuOpen` "Fusion", só dentro do círculo roxo do chão, `FusionConfig.RingRadius`) e a tela da luta aberta conta como "Tower" (formação e luta da Torre/Super chefe, quando a janela da Torre já fechou; `BattleController:IsOnScreen`).

#### Pontos de queda, voo de 7 s e queda rápida (09/11/2026, pedido do usuário)
- A caixa cai num de **52 pontos** salvos em `Config/AirdropDropPoints` (inclui o centro da ilha, já que o Coliseu saiu dali). Gerados pelo MCP no Studio: raio do céu numa grade de 8 studs, só terra sem água, ruas (`Map/Paths`) e a praça; 5 studs livres em volta (sem copa de árvore), fora dos terrenos (+8), do Coliseu e da Torre; dos 1057 bons, 52 espalhados (o mais longe dos já escolhidos). Não repete o da vez anterior. Mudou o mapa: apagar o ponto ruim ou gerar de novo.
- O Bombardiro aparece só **7 s** antes (`AppearBefore`), num ponto sorteado do círculo `SpawnRadius` (330–480) e voa reto até a caixa: a velocidade = distância ÷ 7 s, muda a cada evento. Voa em y **74** (`FlightAltitude`, onde ficava o de enfeite); o de enfeite subiu para y 170 (`WorldLifeController`).
- Queda em **1 s** (era 3). Ao começar a cair: marca no chão = cilindro do Rei da Colina 25% mais alto (`LandingMark`), até a caixa sumir, e feixe dourado saindo da caixa no ar (só anda, não gira); no chão fica o feixe do servidor. Desenho em `EventStageController`.
- Prompt "Abrir caixa" num `Attachment` 5 studs abaixo com alcance 15: para cima 10 studs (igual), para baixo 20 (2x).
- **Barra de captura** (13/11/2026, pedido do usuário): em cima de quem está abrindo a caixa, bot OU jogador. Servidor só marca o personagem (etiqueta `CrateCasting` + atributo `CrateCastAt`; jogador pelo `PromptButtonHoldBegan`/`HoldEnded`, bot no `showCast`); o `AirdropController` desenha (`AirdropConfig.CastBar`): aparece já 10% cheia (`StartFill`, compensa o atraso da rede) e enche até a hora de abrir; tacada depois de começar (`FrozenUntil` > `CrateCastAt`) esconde.

#### Bots pelo número de jogadores e Bombardiro de enfeite (13/11/2026, pedido do usuário)
- Bots: 3 com 1 jogador no servidor e 1 a menos para cada jogador a mais (2 jogadores = 2, 3 = 1, 4 ou mais = nenhum), contados na hora em que nascem; nascem 10 s antes do zero do cronômetro (`BatBotConfig.Airdrop.SpawnBefore`, era 15).
- O Bombardiro de enfeite que voa em cima do mapa (`Client/WorldLifeController`) some do aviso (1 min antes) até o fim do evento (enquanto existe o atributo `AirdropPhase` no Workspace).

- 13/11/2026: os bots do evento também perdem Vida com o taco (`PlayerDamage` 60; opção `TakesBatDamage` do `BatBots`). Vida 0 = o bot morre e some.

#### Taco Dourado (14/11/2026)
- O taco do Bombardiro agora se chama **Taco Dourado**: ouro metálico (`AirdropConfig.Bat.Gold`: peça Metal dourada + desenho tingido e 35% transparente, `Bat` `paintMetal`). Os tacos do ovo/Tung copiados dele tiram o `Gold`.
- Também aparece na Caça aos Ovos.

- 16/11/2026: com 5+ jogadores no servidor cai mais uma caixa em outro ponto (`AirdropConfig.ExtraCrateMinPlayers`/`ExtraCrates`/`ExtraCrateMinDistance`); acaba quando abrirem todas. Atributo `AirdropCrates` = quantas no chão (cartão "2 caixas no chão!"). Cada caixa a mais tem o próprio Bombardiro (`AirdropPlanes`, `AirdropFrom2`/`AirdropTo2`, decidido quando os aviões aparecem).
- 22/11/2026 (pedido do usuário): som da caixa batendo no chão ouve 25% mais longe (`AirdropConfig.LandSound` 31,25–312,5, era 25–250).
- **Caído não bate** (26/11/2026, pedido do usuário; vale para todo taco, de jogador e de bot): pancada de quem está no chão de uma tacada (`FrozenUntil` no futuro, `Knock.isDown`) é recusada pelo servidor, e quem cai no meio da própria pancada (entre o golpe e a hitbox) perde a hitbox na hora. Antes, na tela de quem batia a pancada saía antes de cair, mas chegava ao servidor depois e acertava o outro já com ele no chão. Quem bate primeiro no servidor ganha. Servidor e cliente

### Caça aos Ovos

Evento da ilha (14/11/2026, pedido do usuário). Entra no rodízio da ilha (`EventConfig.IslandRotation`) junto com o Evento do Bombardiro e o Frigo Dourado: com 3 eventos e `NoRepeat` 2, os três se revezam sempre na mesma ordem, no minuto 9 do ciclo de 12 min.

#### Como funciona
- Nascem **10 Ovos de Páscoa** (`EventConfig.Events.EggHunt.Count`) em lugares sorteados entre os 60 de `Config/EggHuntPoints`.
- **1 minuto** (`Duration` 60). Acaba antes se pegarem todos.
- Segurar **E por 0,5 s** (`HoldDuration`) pega o ovo. Cada ovo vale uma vez, para quem pegar primeiro.
- Prêmio na hora, por ovo, pelo nível do brainrot mais alto (1 a 200), com o bônus da Torre:
  - 💎 50 a 175 (`DiamondsMin/Max`; era 50 a 125)
  - 💰 60% do Cofre no nível 200, metade (30%) no nível 1 (21/11/2026, `VaultShare` + `Reward.vaultByLevel`; era 75 a 225 segundos de renda, antes 50 a 175)
- Cartão "EVENTO DA ILHA": objetivo, "Faltam N de 10 ovos" e "Você achou N ovos". No fim, cada um vê o total do que achou.

#### Onde fica
- Servidor: `Server/Events/EggHunt` (peças invisíveis "EasterEgg", etiqueta `EggHuntEgg`, com o ProximityPrompt; atributos `EggHuntLeft`/`EggHuntTotal` no Coliseu; `EventHud` no jogador).
- Cliente: `Client/Controllers/EggHuntController` desenha o ovo (`EggConfig.Extra.EasterEgg`, ver [Brainrots e ovos](ovos.md)) subindo, descendo e girando, com brilhinhos; estouro de brilhos quando pegam (EventFx `EggHuntPick`). A linha "Faltam N" está no `eggLine` do `EventController`.
- Lugares: tirados das 40 peças rosas da pasta `EggLocations` que o usuário pôs no Studio (só o X e o Z; o chão achado por baixo de copa, tronco e galho). Seis caíam dentro de algo (casa da vila, casa do terreno 5, máquina de fusão, dois troncos, fonte) e foram empurrados 1,5 a 2,5 studs para o lado livre. A pasta foi apagada.

#### Pendências
- Teste do usuário no Play.

#### Taco Dourado e velocidade (14/11/2026)
- Durante o evento, quem está fora do Coliseu fica com o Taco Dourado (`AirdropConfig.Bat`) na mão (`EventConfig.Events.EggHunt.GoldenBat`).
- Todos correm +40% (`SpeedBonus` 0.4, `CharacterService:SetSpeedFactor` fonte "EggHunt"). Tudo sai no fim.

- Times no tamanho 0% durante o evento (19/11/2026, pedido do usuário): `EventConfig.Events.EggHunt.TeamsZeroSize` (era `TeamsNormalSize`).

- 21/11/2026: pegar ovo = som da moeda do Balão (`SoundConfig.BalloonCoinPick`) + explosão amarela do Frigo (`VaultCoinFx.burstAt`) + `EggFieldConfig.PickSound` 20% mais baixo, no lugar do ovo (`EggHuntController`).

- 23/12/2026 (pedido do usuário, terrenos maiores): 10 lugares colados no muro dos terrenos saíram; entraram 6 na praia (em volta da ilha), 2 na praia atrás do Coliseu e 2 no [Píer de pesca](pesca.md). Continuam 40. Falta o teste dele no Play.
- 24/12/2026 (pedido do usuário): de 40 para 60 lugares; os 20 novos na praia, em volta do Coliseu e no gramado do meio, a 14 studs ou mais dos terrenos. Continuam nascendo 10 ovos por evento.

### Balão da Fortuna

Evento da ilha (15/11/2026, pedido do usuário). Ver Eventos e prêmios, Caça aos Ovos, Servidor e cliente.

- Um balão vermelho remendado roda a ilha por **1 minuto** (círculo de raio 150 em volta de (0, 0, 15), 45 de altura, uma volta a cada 30 s). Começa num de 6 pontos do círculo (`StartPoints`), sorteado pela hora do começo em `BalloonPath` (16/11/2026; antes era sempre o mesmo).
- A cada **6 s** joga **6 moedas + 1 por jogador** (16/11/2026; eram 5) em arco, em volta do ponto embaixo dele (45,5 a 123,5 studs, ângulos espalhados como largar tralhas). Faltando **1 s** para acabar, mais uma rajada (`LastBurstBefore`, 25/11/2026).
- Não cai: fora de 225 do centro, nos terrenos (Floor + 4), no canal (57–88), no centro da praça (36), na Fusão (34), em telhado/árvore (chão acima de 4) nem na água.
- Brilho no chão de 14 studs em volta de cada moeda; o cesto tem uma SpotLight amarela apontando para o chão (`Light`).
- Do aviso de 10 s antes até o fim: times pequenos em fila atrás do dono (`TeamsSmall` → Workspace `IslandTeamsSmall`, `FollowController`) e o Bombardiro de enfeite sai do céu (`ClearSky` → `IslandSkyClear`, `WorldLifeController`).
- Durante o evento todos pulam +20% (`JumpBonus`, `CharacterService:SetJumpFactor`) e têm pulo duplo em qualquer lugar (`DoubleJump` + `Outside`).
- Durante o evento todos correm +30% (`SpeedBonus`) e quem está fora do Coliseu fica com o **Taco do Balão** (`AirdropConfig.BalloonBat`): o taco normal com o modelo 2x maior (`ModelScale`, `Bat` escala a partir do pegador), hitbox 2,6x a do dourado (2x e +30%), empurra 2x mais longe, derruba 1,3 s (0,5 a menos), recarga 6,8 s (+4), sem dano.
- **Super Taco na mão à força** (18/11/2026, pedido do usuário): `Bat.forceEquip` a cada passo tira o taco do centro (ou qualquer outro taco) da mão e põe o Super Taco; trocar pela barra volta para ele. Tralha, ovo do campo na cabeça e ovo da mochila na mão ainda seguram as mãos.
- Bot (`BatBotConfig.Balloon`): com até 2 jogadores no servidor entra 1 bot com o Taco do Balão, perto de um jogador. Jogador a até 20 studs: persegue por no máximo 1 s e bate (começa o golpe a 15 studs); depois 3 s sem perseguir e vai na moeda caída mais perto (pega sem prêmio). Sem moeda, anda embaixo do balão.
- Encostar pega. Moedas (todas × bônus de evento, `Reward.bonus`):
  - 💰 normal: 30% do Cofre no nível 200, metade (15%) no nível 1 (21/11/2026, `Reward.vaultByLevel`; era 42% fixo, antes 60%)
  - 💎 diamante: 180 💎 (11/12/2026, pedido do usuário; era 60)
  - ⚔️ espadas: +8 de talento atual (21/11/2026; era 16, antes 7 e 5) (número fixo, com o texto flutuante em cima de cada brainrot, como no OVNI) num stat sorteado de cada brainrot do time
  - ⭐ estrela: +8 níveis em TODOS do time que ainda podem subir (+8 desde 20/11/2026; todos desde 18/11/2026)
- Sem brainrot que possa ganhar (time vazio, nível máximo, talento no teto): a moeda ⭐/⚔️ fica no chão para os outros.
- Chances: `EventConfig.Events.Balloon.Coins` (Weight 37/33/16/14 desde 16/11/2026: 💰 + 💎 = 70%; era 35/30/20/15).

Código:
- `Shared/Events/BalloonPath` (onde está o balão pela hora `BalloonStartAt` do Workspace).
- `Server/Events/Balloon` (peças invisíveis `BalloonCoin` com `Kind`/`From`/`LaunchAt`/`Flight`, pegar por distância).
- `Client/Controllers/BalloonController` (balão de peças, moedas voando e girando, brilho no chão, EventFx `BalloonCoinPick`).

- 15/11/2026 (pedido do usuário): moedas +50% (`CoinDiameter` 4,8, `CoinThickness` 0,9, `CoinHover` 3) e encostar +50% (`PickRadius` 7,5, `PickHeight` 12). Depois +15% no encostar (`PickRadius` 8,625, `PickHeight` 13,8).
- **21/12/2026 (pedido do usuário): todas as moedas duram até o fim do evento + 10 s** (`CoinsAfterEnd`) e somem juntas, não importa quando caíram; era 20 s depois de cair (`Lifetime`).
- 15/11/2026 (pedido do usuário): a moeda tem hora de sumir (atributo `ExpiresAt`), pisca nos últimos `BlinkSeconds` 3 (mais rápido no último segundo) e some; não morre mais no fim do evento. Ficam em `Workspace.BalloonCoins` (não na pasta do evento) e um laço depois do `Finish` continua conferindo quem pega (paga normal, só não entra no resumo).

- Taco do Balão fica mais 5 s depois do fim (19/11/2026, pedido do usuário; `EventConfig.Events.Balloon.BatAfterEnd`).
- 22/11/2026 (pedido do usuário): som de pegar moeda ouve 40% mais longe (`SoundConfig.BalloonCoinPick` 21–126, era 15–90).
- **Pisca sem recriar** (07/12/2026, print do console do usuário: ~200 instâncias novas por segundo no fim do evento): a moeda e o brilho do chão piscam só na tela (`BalloonController` `setShown`: LocalTransparencyModifier e Enabled), em vez de sair e voltar do mundo a cada piscada.
- 23/12/2026 (pedido do usuário): os desenhos dentro das moedas de 💰 e 💎 são os sem borda (`Theme.HudIcons.CoinsPlain`/`DiamondsPlain`, `symbolFace` do `BalloonController`). [Telas do jogo](fluxo.md)

### Evento Vulcão

Evento da ilha (16/11/2026, pedido do usuário). Entra no rodízio `IslandRotation` junto com Evento do Bombardiro, Frigo Dourado, Caça aos Ovos e Balão da Fortuna.

- **Antes**: no último minuto (anúncio) a praça inteira até a borda de fora da faixa bege fica verde, com parede de luz na borda (`EventConfig.Events.Volcano.Zone`, apótema 43,5 em volta de `MapConfig.Spawn.Center`).
- **Começo**: quem está na área verde vai para a ilha flutuante; a tela de todos treme só se pelo menos uma pessoa foi para a ilha (17/11/2026); o fogo do vulcão acende (`WorldService:SetVolcanoFire`).
- **Ilha**: `Map/Evento Vulcao` (editável no Studio). No Play o `WorldService` guarda no ServerStorage e o evento põe uma cópia (`GetVolcanoIsland`). Medidas em `MapConfig.VolcanoIsland` (mexeu na ilha = conferir).
- **Bolas de fogo**: círculos vermelhos de 8,1 studs (+35%), enchem em 1,3 s e matam com um golpe. A cada 5 s mais círculos por rajada e menos tempo entre elas (`Volley`, `VolleyGrow`, `Interval`, `IntervalDecay`, `MinInterval`). Metade mira em quem está vivo.
- **Morreu/caiu**: atributo `VolcanoSpectate` → câmera fixa em cima da ilha até o fim. Na ilha não dá para teleportar (`VolcanoAlive`).
- **Sandálias do Vento** não valem na ilha (23/12/2026, pedido do usuário; `CharacterService:SetSandalsOff`); voltam ao morrer ou no fim, e o tempo delas continua correndo. As skills de velocidade e pulo continuam valendo.
- **Fim**: 45 s ou ninguém vivo. Quem sobreviveu ganha 💎 e moedas pelo nível mais alto e volta à praça.
- Ilha: paredes invisíveis de 80 studs em cima da cerca (`IlhaFlutuante/Paredes`), ninguém cai.
- Prêmio: quem sobrevive 100–800 💎 e 300–600% do Cofre (pelo nível mais alto; 21/11/2026: nível 1 = metade do nível 200, `Reward.vaultByLevel`; era 240–840%, antes 400–1400%); quem foi e morreu, 10% a 50% disso pelo tempo que ficou vivo.
- Durante o evento o Taco do centro (campo de ovos) derruba só 0,3 s (`BatDownSeconds`).
- **Vulcão mais longe** (22/11/2026, pedido do usuário): o vulcão (chão + `Map/Island/VulcanFire`, `Smoke`, `LavaGlow`) andou (188, 0, −100); centro em (284,5; 0; −700,5) (`MapConfig.Volcano.Center`), a 756 do centro da ilha (era 608). As bolas de fogo saem da peça com a etiqueta `VolcanoFire` (`craterPosition`), então seguem o vulcão sozinhas; o ponto reserva do código foi junto. A ilha flutuante do evento (`Map/Evento Vulcao`) não mudou. Cópia do chão de antes: `TerrainBackup_Volcano` (apagada do Studio em 24/12/2026; está em `backups/place-antes-do-commit-29.rbxl`).
- Área verde da praça (23/11/2026): agora genérica (`Shared/Events/PlazaZone`, desenho no `Client/Controllers/PlazaZoneController`), usada também pelo Hexágono. Desde 06/12/2026 tem a placa "EVENTO" com seta em V flutuando em cima da praça, subindo e descendo devagar (`SIGN` no controller).

### Hexágono

Evento da ilha (23/11/2026, pedido do usuário, como o do Fall Guys). Entra no rodízio `IslandRotation` junto com Evento Vulcão, Evento do Bombardiro, Frigo Dourado, Caça aos Ovos e Balão da Fortuna.

- **Entrada**: igual ao Vulcão. No anúncio a praça fica verde (`PlazaZone = true` + `Zone` no `EventConfig.Events.Hexagon`); quem está nela quando começa vai para a camada de cima. Área verde agora é genérica: `Shared/Events/PlazaZone` (servidor e cliente) e `Client/Controllers/PlazaZoneController` (desenho; saiu do `VolcanoController`).
- **Pisos**: 3 camadas de 61 hexágonos (`Rings` 4, `TileRadius` 5,5; 23/11/2026, pedido do usuário: sem o anel de fora e uma camada a menos, eram 4 de 91) em cima do campo de ovos (`EggFieldConfig.Center`); a de baixo 100 studs acima do chão (`BottomHeight`), 62 entre camadas (`LayerGap`; era 22, +40 em 23/11/2026 a pedido do usuário). Cores de cima para baixo: laranja, roxo, ciano (`LayerColors`). Montados na contagem (`Hexagon.Prepare`, chamado pelo `EventService` 10 s antes) num Model `Persistent` (chega inteiro em todas as telas), ESCONDIDOS (invisíveis e sem colisão) até o começo (`revealArena` no `Start`; 23/11/2026, apareciam no ar antes). Cada piso = 3 retângulos girados de 60° (alturas um pouco diferentes, sem z-fighting).
- **Pisou**: o servidor confere os pés a cada tick (5 pontos em volta do corpo, depois de `StartDelay` 3 s); o piso fica claro (`SteppedColor`) e some em 1 s (`FallDelay`). Na sua tela o desenho afunda 1,5 studs NA HORA (era 3) (`SinkStuds`/`SinkSeconds`; o `HexagonController` confere o próprio pé por raio a cada quadro, os outros pelo `SteppedAt`): a peça do servidor (colisão) fica no lugar, escondida só na tela (`LocalTransparencyModifier`), e uma cópia local mais baixa aparece; sem confirmação do servidor em 1,5 s o desenho volta. Nos últimos 0,4 s antes de sumir a cópia muda do claro até vermelho (`DarkenSeconds`/`DarkColor`; 23/11/2026 preto, 24/11/2026 vermelho, pedidos do usuário; era branco até o fim) e, ao chegar 100% no vermelho, some NA HORA, sem animação de queda: o desenho é apagado e a peça do servidor perde a colisão nesta tela (quem está em cima já cai), sem esperar o `FellAt`. `FellAt` chegando antes = some na hora também.
- **Fora**: caiu da camada de baixo (`FallBelow`), morreu ou saiu. Quem cai MORRE (Vida 0) e assiste até o fim, como no Evento Vulcão (23/11/2026, pedido do usuário): atributo `HexagonSpectate` no Player → câmera de lado no `HexagonController` (`EventConfig.Events.Hexagon.Spectate`: olha para o norte, 110 studs, 12° para baixo), que segue um vivo só na horizontal da tela e na altura (profundidade fixa, suave); clicar/tocar segue o próximo (jogadores, depois bots com a etiqueta `HexagonBot`); o seguido caiu = passa para outro sozinho. Liga NA HORA: a própria tela vê o personagem passar da camada de baixo ou morrer e já entra (o servidor confirma depois; sem confirmação em 3 s, sai). Sem jogador vivo, o evento continua com os bots até sobrar um (ou o tempo acabar), para quem caiu assistir. Embaixo: "👁 Nome" e "Clique/Toque para trocar". Os personagens dos vivos ficam `Persistent` durante o evento e os bots nascem `Persistent` (`BatBots` opções `Persistent`/`Tags`) (chegam na tela de quem assiste, mesmo longe; voltam ao modo de antes no fim). Mensagem com a colocação.
- **Fim**: sobrou um (jogador ou bot), todos os jogadores saíram do jogo, ou 1 min 30 s (`Duration` 90, 23/11/2026, era 150; aí todos os vivos ganham). O tempo máximo NÃO aparece em lugar nenhum (pedido do usuário, 23/11/2026): o `Hexagon` não chama `ctx.setTimer`, e o cartão do evento sem `EventEndsAt` fica sem cronômetro e sem linha do tempo (`EventController`). Vencedor 100–800 💎 e 600% do Cofre (como o Vulcão); quem caiu 10% a 50% disso pela colocação. Vivos voltam para a praça.
- **Bots** (`Bots`): 1 ou 2 jogadores = 2 bots, 3 = 1, 4+ = nenhum. `BatBots` sem taco; andam de piso em piso preferindo os não pisados, às vezes param (`BotPauseChance`) ou erram de propósito (`BotMistakeChance`).
- Nos pisos (23/11/2026, pedido do usuário): velocidade × 0,72 da de fora do Coliseu (`SpeedFactor`; era 0,6, +20%) e pulo +15% (`JumpFactor`), também nos bots; skills de velocidade e pulo, pulo duplo e Sandálias do Vento não valem (`CharacterService:SetUpgradesOff`; pulo duplo no `EventService`). Contagem 3, 2, 1, "VAI!" batendo no meio da tela de quem subiu (`ResultPunch`, até o `HexagonGoAt`); o som de começo de evento toca no 3 (é o começo), de novo no 2 e no 1, e no VAI! 30% mais agudo (`GoPitch`). Taco do centro na mão (`EggFieldConfig.Bat`, os pisos estão em cima do campo), derrubando só 0,6 s (`BatDownSeconds`), igual ao Evento Vulcão (23/11/2026, pedido do usuário; antes não tinha); a tacada não pega nos bots. Ninguém leva tacada da contagem até 3 s depois do VAI! (`BatImmuneSeconds`; atributo `BatImmuneUntil` no personagem, `Bat.isImmune`, vale para qualquer taco; 26/11/2026, pedido do usuário). Sem teleporte (`HexagonAlive`), time escondido, ícone da Mina some (`MineController` `iconAllowed`; 23/11/2026, pedido do usuário; só para quem está vivo nos pisos). Cartão: "Prepare-se! N" e "Sobrando: X de Y".
- Conquista "Pé firme" (`WinHexagon`, 500 💎, 26/11/2026): vencer (os `Winners` do resultado). [Conquistas](metas.md)
- Falta o teste do usuário.

- 17/12/2026 (pedido do usuário): espectador com giro (igual ao Caos): botão direito segurado gira em volta de quem você assiste (Yaw/Pitch em `watch`, `config.Spectate` TurnSpeed/MinPitch/MaxPitch); no dedo, arrastar gira e tocar troca. Texto de baixo "Clique: trocar · Botão direito: girar" em branco com contorno fino (o dourado com contorno grosso ficava escuro).

### Caos

Evento da ilha "Caos" (06/12/2026, pedido do usuário; era "O Chão é Lava", criado no mesmo dia). No código o id continua `LavaFloor` (como o Coliseu é `Octagon`). Entra no rodízio `IslandRotation` junto com Evento Vulcão, Hexágono, Evento do Bombardiro, Frigo Dourado, Caça aos Ovos e Balão da Fortuna.

#### Perigos a cada 5 s (06/12/2026, pedido do usuário)
- Depois do VAI!, a cada `Chaos.Every` (5 s) acontece um perigo. A faixa de cima diz qual vem e quanto falta ("🌪️ TORNADO EM 5", "☄️ CHUVA DE METEOROS EM 5", "🌋 A LAVA SUBIRÁ EM 5"); na hora o nome bate na tela ("TORNADO!") e a faixa já mostra o próximo. Depois do último: as fases da lava ou "⏳ AGUENTE FIRME!".
- Plano inteiro sorteado no começo (`LavaFloor` `makePlan`, atributo `ChaosPlan` = "5:Tornado,10:Lava:High,...", contas em `Shared/Events/ChaosRules`): chances em `Chaos.Weights` (Tornado 4, Meteoros 4, Lava 3), o 1º também é sorteado (era sempre Tornado até 07/12/2026), nunca mais de `MaxRepeat` (2) iguais seguidos, e os que não ficam até o fim (lava, tornado, chuva ácida) nunca dois iguais seguidos (08/12/2026, pedido do usuário; lava e depois chuva pode), lava só com a anterior já embaixo do chão, tornado só até `Tornado.Max` (6 desde 07/12/2026; era 4) vivos (depois de 6 nunca mais), meteoros uma vez só (ficam ligados); nada pode sair = a vez é pulada (sem faixa). Nível da lava por `Chaos.LavaLevels` = Média ou Alta, mesma chance (Baixa e Muito alta saíram, 06/12/2026, pedido do usuário); a 1ª lava pode ser qualquer uma (a regra de a 1ª nunca ser a mais alta saiu junto com a Muito alta).
- **Lava**: igual à de antes (sobe a 6 studs/s, segura 1 s (Hold, era 4; 06/12/2026, pedido do usuário), desce a 8), mas sem o aviso próprio de 6 s (o aviso é a faixa do plano). `LavaTide` agora recebe as lavas com a hora de cada uma (`LavaPlan` = "10:High,25:Low"). A lava não decide mais o fim: o evento vai até os 80 s.
- **Tornados** (06/12/2026, pedido do usuário: nascem sempre 2 por vez, `Tornado.Count`, a 50+ studs um do outro (`Apart`); até 6 vivos (`Max`, 07/12/2026; era 4); faixa no plural "TORNADOS EM 5" / "TORNADOS!"). Cada um (`Server/Events/ChaosHazards`, desenho `Client/UI/TornadoModel` + `Client/Controllers/ChaosController`): nasce longe de todos (26 studs), cresce 0,8 s, anda por pontos sorteados (metade perto de alguém vivo) a 11 studs/s e NUNCA some (06/12/2026, pedido do usuário: sem duração máxima; `Life = math.huge`): fica até o fim do evento, dando a volta nos pontos do caminho. Com o `Max` 6, só saem 3 vezes tornados por evento. Caminho no atributo `ChaosTornados` (JSON) e posição pela hora (`ChaosRules.tornadoAt`), nada de posição pela rede. Até 18 studs em volta dele (`PullRadius`, 06/12/2026, pedido do usuário: 8 → 12 → 18) suga de leve girando em volta, sem tirar o controle (`PullMin` 5 studs/s na borda a `PullMax` 12 quase encostando; o jogador anda ~16; só na tela do próprio jogador). Pega só quem ENCOSTA: a forma do funil do modelo na altura do corpo (`ChaosRules.funnelRadius`/`bodyRadius`, ~6,3 studs do eixo no chão com a `TouchMargin` 3,7; 07/12/2026, pedido do usuário: +2,5 de raio, era 1,2 e ~3,8), até 40 de altura: gira 1,4 s subindo até 26 studs e é arremessado num arco de 2 s (com cambalhotas) para um lugar livre da arena a 35+ studs do tornado (cai na lava se ela estiver alta). Jogador: atributos `ChaosThrowAt/Tornado/From/Land`, a tela dele move o corpo (`ChaosRules.throwAt`); bot: o servidor move (ancorado). No ar nem lava nem queda valem; depois 2 s sem ser pego de novo. Nuvenzinha onde pegou (`ChaosCaught`). Caído de tacada (ragdoll) também é sugado e pego (07/12/2026, pedido do usuário): `Knock.cancel` acaba a tacada no servidor (tira `FrozenUntil`, solta o boneco do bot) e avisa as telas (`CharacterKnocked` com `Cancel`, `KnockController:Cancel`); só uma tacada NOVA no meio do voo para o voo. Girando no tornado o corpo não colide com nada (grupo `Tornado.GhostGroup`, registrado no `ChaosHazards`, trocado na tela de quem foi pego até o arremesso; 07/12/2026, pedido do usuário): o tornado tira a pessoa de dentro de abrigo com teto.
- **Chuva de meteoros** (06/12/2026, pedido do usuário): sai uma vez só e fica ligada até o fim: a cada 3 s (`Meteors.Every`) uma leva de 10 lugares sorteados da arena (`Count`, sem mirar em ninguém), +10 a cada leva que já caiu (`GrowBy`: 10, 20, 30...; 07/12/2026, pedido do usuário; antes +4 a cada 10 s). Cada lugar = raio do céu no topo do que tem ali (chão, telhado, pedra, pilastra; parede invisível = sorteia outro), círculo vermelho virado como a superfície (`Normal` no EventFx) 1 s antes de cair (`Warn`, 07/12/2026; era 1,25) (um a cada 0,18 s), bola de fogo inclinada do céu, explosão com o som das bolas do Vulcão. Acerta quem está a 6 studs do ponto, de 3 abaixo a 20 acima dele (`KillBelow`/`KillAbove`; era 10 acima até 08/12/2026). EventFx `ChaosMeteors`.
- **Dano** (06/12/2026, pedido do usuário): sucção do tornado 3 a cada 0,5 s (era 4 até 07/12/2026) (`PullDamage`/`PullDamageEvery`), ser pego 50 na hora do arremesso (`CatchDamage`, `throwHurt`; morreu = o corpo vira boneco de pano no servidor e voa até onde ia cair), meteoro 80 (`Meteors.Damage`; antes matava). Vida zerada = eliminado (`ChaosHazards` `hurt`).
- **Chuva ácida** (06/12/2026, pedido do usuário): perigo novo do plano (`Chaos.Weights.AcidRain` 3, pode repetir; faixa "🌧️ CHUVA ÁCIDA EM 5" / "CHUVA ÁCIDA! PROCURE UM TETO!"). Chove 5 s (`AcidRain.Duration`) e conta como perigo até parar: o próximo perigo do plano só vem 5 s depois do fim dela (`GapAfter`; 10 s depois do começo); a cada 0,7 s (`Every`) quem está sem teto leva 40 (`Damage`). Teto = 5 raios para cima do topo da cabeça (meio e 4 cantos a 1,1 stud, `Probe`) batem TODOS numa peça com colisão da arena (parede invisível não conta; folha de árvore sem colisão não protege; `ChaosHazards` `roofed`). Quem está no ar do tornado não leva. Bots não procuram teto. Conta do teto em `ChaosRules.roofed` (servidor e tela usam a mesma). Atributos `ChaosAcidFrom`/`ChaosAcidUntil` no Coliseu → `ChaosController`: gotas = a imagem do usuário (`Client/UI/AcidRainDrops`, `AcidRain.DropsFx`): Beams fixos numa grade em volta da câmera, 4 studs entre colunas e sacudida de 0,5 = no mínimo 3 studs entre duas, 324 gotas (gráfico Baixo 144); tocou o chão = a mesma gota volta para cima (nada é criado de novo), tela levemente amarelada SÓ enquanto o seu corpo está sem teto (confere a cada 0,1 s), borda verde pisca no dano (EventFx `ChaosAcidHit`), som 5911952995 do usuário em loop com fade in 1 s e fade out 1 s (`AcidRain.Sound`). Gotas, cor e som só para quem está no Caos (vivo `LavaAlive` ou assistindo `LavaSpectate`; 06/12/2026, antes o servidor inteiro ouvia).
- **Taco** (06/12/2026, pedido do usuário): quase não joga para cima (`BatLaunchUp` 12) e empurra para a frente 20% mais que o taco do centro (`BatForwardFactor`; `Knock` aceita `ForwardSpeed`). Hitbox 40% maior que a do taco do centro para a frente e na altura; para os lados igual (`Bat`: `ForwardRange` maior que o `Range` alcança mais à frente sem alargar) (`BatHitboxFactor` 1,4; 06/12/2026, pedido do usuário). Dano pela metade do taco do centro: 20 de Vida (`BatDamageFactor` 0,5; 06/12/2026, pedido do usuário).
- **Velocidade** na arena: `SpeedFactor` 0,936 da de fora (06/12/2026, pedido do usuário: +30%, era 0,72; bots também).

#### Ajustes de 06/12/2026 (tarde, pedidos do usuário)
- **Giro dos gomos parado (bug)**: o ângulo era hora do servidor (~1,7e9 s) × velocidade e o `CFrame.Angles` guarda em float32: o giro sumia. `TornadoModel` `wrap` deixa todo ângulo entre 0 e 2π (gomos, fitas, pedacinhos). Regra para tudo que gira pela hora do servidor.
- **Sucção do tornado**: `PullRadius` 35 studs desde 07/12/2026 (era 27); desde 07/12/2026 (pedido do usuário) `PullMin` 8 studs/s na borda subindo até `PullMax` 35 (+40%, era 25) a `PullFullAt` 10 studs do funil, e 35 dali para dentro (era 6 → 16 só encostando).
- **Meteoros**: círculo enche e cai em 1,25 s (`Warn`; `Flight` 1,1); cada círculo da leva aparece só `Warn` s antes da queda dele (antes os últimos da fila esperavam mais, `ChaosController` `meteor`).
- **Fim com um só vivo**: sobrou um (jogador ou bot) de quem entrou = acaba na hora e ele ganha (`LavaFloor.Tick` `lastOne`).
- **Plano não trava mais**: quando só a lava podia sair e já tinham saído 2 seguidas (`MaxRepeat`), o plano parava ("AGUENTE FIRME" até o fim). Agora, se só o repetido pode sair, ele sai.
- **Lava depois de lava**: vem `Chaos.LavaRepeatDelay` (4 s) mais tarde.

#### Modelo do tornado (Blender, 06/12/2026)
- Giro dos gomos (06/12/2026, pedido do usuário): a ponta gira para um lado sorteado por tornado e cada gomo de cima gira para o lado contrário do de baixo (`TornadoModel` `FirstDirection`).
- `assets/models/Tornado/make_tornado.py` (rodar no Blender: `exec(...); build()`; prévia `preview_tornado(caminho)` → `preview.png`; `export_tornado(caminho)` → `Tornado.fbx`). Cartoon: rolos bojudos empilhados com faixas em espiral lisa (a malha gira a cada linha, sem degrau), borda de cima branca, de baixo escura, parede de dentro (sem buraco visto de cima); ponta fina com terra embaixo; fitas de vento em espiral. Cores chapadas da paleta `palette.png`.
- 3 malhas: `TornadoTip`, `TornadoRing` (o jogo empilha 8, cada um 1,2x o de baixo), `TornadoWisp` (3, meio transparentes, giram mais rápido). Tamanhos do Blender em `Tornado.BlenderSize`.
- **VFX no jogo** (`TornadoModel`): cada rolo gira sozinho (os de cima mais devagar), o funil balança com atraso de baixo para cima (serpenteia) e cada rolo inclina para o de cima; pedacinhos (tábuas, pedras, grama) girando em volta; poeira de terra saindo em roda no pé, folhinhas, nuvens no topo. Gráfico Baixo = metade das partículas e sem pedacinhos.
- **Falta o Import 3D** do `Tornado.fbx` pelo usuário (Merge Meshes desligado) e pôr os ids em `EventConfig.Events.LavaFloor.Tornado.Meshes` (`{ MeshId, MeshSize }`) e `Texture` (TextureID da paleta). Sem os ids o jogo usa esferas achatadas no lugar.
- Sem som de vento ainda (`SoundConfig` não tem; esperando um do usuário).

#### Do Chão é Lava (continua valendo)
- **Entrada**: igual ao Vulcão e ao Hexágono. No anúncio a praça fica verde (`PlazaZone = true` + `Zone` no `EventConfig.Events.LavaFloor`); quem está nela quando começa vai para os pontos da pasta `Spawns` da arena (fora: quem está em luta, na Arena ou com ovo na cabeça).
- **Arena** (2ª versão, 06/12/2026, pedido do usuário: "está tudo muito feio"): pasta `Map/Evento Lava` (`map/Evento Lava.rbxm`, `MapConfig.LavaArena`), editável no Studio, onde fica no mar a leste (centro do chão em 780, 90, 0). No Play o `WorldService` guarda ele no ServerStorage (`GetLavaArena`). Na contagem (`LavaFloor.Prepare`, 10 s antes) uma cópia `Persistent` vai para 2000 studs acima do lugar (fora da vista, só para chegar inteira nas telas); no começo ela desce para o MESMO lugar do Studio (06/12/2026, pedido do usuário; antes ia para cima do campo de ovos): peça `Origin` (centro do topo do chão) em `LavaArena.Center` (780, 0, 0), chão em `FloorY` 90. Os 2 trechos do muro invisível da ilha (`Map/Island/Boundary`, atributo `UnderLavaArena`) que cruzavam a arena vão só até y 70 (embaixo dela).
  - **Ilha escondida** (06/12/2026, pedido do usuário, por otimização): quem está na arena ou assistindo não desenha o `Map` (`LocalTransparencyModifier` 1 em tudo fora do Model com a etiqueta `LavaArena`, até no que o streaming trouxer; o valor de antes volta). O chão (Terrain) não some. O Rojo não guarda o `PrimaryPart` do arquivo: o servidor põe de novo pela peça `Origin`.
  - **Editar à mão** (06/12/2026, pedido do usuário): a raiz `Evento Lava` é uma PASTA e cada objeto (casa, pilastra, pórtico, pedra/bloco de terra, pedra do Stonehenge, trecho de muro com a barreira de cima, mancha) é um Model: no Studio um clique pega o objeto inteiro (colisão invisível + malha) para mover; Alt+clique pega uma peça só. No Play o `WorldService` põe tudo num Model (etiqueta `LavaArena`, pivô `Origin`). Depois que o usuário mexer, **não rodar mais o `build.luau`** (ele refaz a arena do zero e apaga o que foi mexido); mudança no gerador = só com o OK dele.
  - Chão de dentro 432 x 224 (o dobro nos dois lados; `Half` 216 x 112), cantos redondos (raio 56). Muros = penhascos de terra baixos em duas camadas (frente 15,5–21, trás 22,5–29; eram 36–64), trechos tortos de 13–28 studs com grama em cima (desenho = penhasco cartoon do kit esticado no trecho, de −1 ao topo; colisão = as caixas `Cliff`/`CliffGrass` invisíveis; embaixo do chão a terra lisa `CliffBase`), arbustos e árvores da ilha em cima (a rampinha de grama do pé saiu com o kit). Parede invisível em cima de cada trecho do muro até 170 (`Barriers`) e, desde 06/12/2026 (pedido do usuário), outra 7 studs para dentro do pé do muro, do fundo até 170 (`InnerBarrier`; desde 06/12/2026 só 12 peças, desenho do usuário: 4 retas e duas peças por canto, 22,5° e 45°; eram ~230 trechos de 4 studs): ninguém sobe nos muros nem sai.
  - Manchas de grama mais escura (`Patches`): polígonos tortos planos (triângulos de duas cunhas finas, sem colisão; topo rente ao chão, 0,0042 + 0,0003 por mancha, na altura do Patch8 que o usuário baixou (0,0055); o resto enterrado; tinta 237, 234, 234 em todas, a que o usuário pôs no Patch9) com a textura da grama presa ao mundo (a conta do Textura alinhada, etiqueta `AlignedTexture`: o plugin refaz se mexer).
  - Lugares seguros: Baixa ≈ 5, Média ≈ 10,8, Alta ≈ 16,6 (lava 3/9/15). **Stonehenge** em ruínas a oeste (`Stonehenge`; desenho = pedras cartoon do kit, `PedraPe`/`PedraToco`/`PedraLintel`/`PedraAzul`, colisão de antes invisível): anel de 30 pedras (de pé com lintéis em cima = Alta 16,6; tocos quebrados 10,8 com uma pedra azul de 5,2 na frente = o caminho; inclinadas, caídas, faltando), ferradura de 5 trílitos no meio (3 inteiros de 17,2 com toco e pedra azul do lado, um com a pedra inclinada e o lintel caído, o grande com a pedra alta de 20,5 e o lintel no chão) e o altar. **Pilastras** (`Pillars`) em 6 pares, malhas do kit cartoon creme/pêssego (sulcos mais escuros, cores da referência do usuário): quebrada (10,7, topo quebrado em degraus) e inteira (16,6, capitel), cada uma TORTA inteira com o plinto (4–9°, afundada 0,45; como a 2ª referência do usuário), tambor caído (5,5) para subir e capitel caído (peças lisas creme). 2 pórticos de mármore (viga a 16,6; pilar quebrado 10,8; bloco caído 5,2). **Blocos de terra** (`Rocks`, eram pedras; 06/12/2026, pedido do usuário): pedaços de terra com grama em cima no estilo dos muros (`TerraBaixa`/`TerraMedia`/`TerraAlta` do kit pela altura de cada um; mesa grande no noroeste, escada de 3 no leste, menir no sul...). **Ruína grande** de pedra (paredes em degraus até 16,6 e piso de cima 11), **casa em ruínas** do kit (`RuinHouse`, no lugar da ruína de tijolo, que tinha a chaminé 16,4: paredes de reboco quebradas em degraus até 11,4 = Média, sobe pelo canto da frente à direita 2,6 → 5,4 e pela parede de trás 4 → 11,4). **Casa grande** (enxaimel lilás, telhado vermelho, varanda; telhado Alta) e **casinha** (telhado azul) do kit, com a colisão de antes invisível. Arbustos, flores e árvores copiados de `map/Bushes`, `Flowers` e `Trees` (sem colisão; os arbustos quase todos encostados nas pedras/ruínas).
  - `LavaArea` = peça invisível que diz onde a lava fica (mexeu nela no Studio = a lava muda junto; o servidor lê o tamanho no começo, atributo `LavaHalf`). `Spawns` = 16 peças invisíveis no chão livre.
  - Gerador: `lune run tools/lava_arena/build` (da raiz). **Rodar de novo apaga o que foi mexido à mão.** Ele também confere a arena: mapa de alturas (`tools/lava_arena/heights.txt`; imagem de cima com `python -I tools/lava_arena/preview.py`), para cada nível quanto chão fica seguro e o pior tempo até um lugar seguro jogando perfeito (06/12/2026: baixa 2,7 s, média 3,5 s, alta 4,3 s; nenhum lugar do chão sem saída) e os lugares altos que ninguém alcança ("Alto sem acesso"; só a pedra alta do trílito grande, de enfeite). Cerca de 2.500 peças e 3.000 texturas (as plantas da ilha são a maior parte).
- **Lava** (`Shared/Events/LavaTide`, a mesma conta no servidor e no cliente pela hora do servidor): rodadas (`Rounds`), cada uma com aviso de 6 s (`Warn`; sempre o mesmo tempo depois que ela desce, pedido do usuário; era 8 até 06/12/2026) → sobe a 6 studs/s (`RiseSpeed`) → fica `Hold` 4 s → desce a 8 studs/s (`DrainSpeed`). Plano inteiro sorteado no começo (06/12/2026, pedido do usuário; `config.Plan`): ordem e alturas já sabidas, só rodadas que cabem no `Duration`, pelo menos uma de cada nível (`Min`; era 2 Alta e 2 Muito alta), a 1ª nunca Muito alta (`NeverFirst`) e, se der, sem repetir o nível de antes; tempo sobrando = rodadas a mais de `Extra`. Níveis: baixa 3, média 9, alta 15, muito alta 22,1 (folha `Very High`, criada pelo usuário). Com 80 s e aviso de 6 s: as 4 obrigatórias levam ~55 s e cabe uma 5ª rodada de qualquer nível (6ª nunca). Bots miram acima da lava mais alta que tem chão alto o bastante. **Altura de cada nível = folhas coloridas** (06/12/2026, pedido do usuário): pasta `Map/Evento Lava/LavaLevels` com as peças `Low` azul, `Medium` verde, `High` vermelha (55% transparentes, sem colisão, só no Studio); subir/descer a folha no Studio muda a altura máxima daquela lava (centro da folha − `Origin`). A cópia do evento lê, apaga a pasta (ninguém vê no jogo) e manda no atributo `LavaHeights`; `LavaTide.setHeights`; sem folha = `Height` do `EventConfig`. Os bots miram acima da folha `High`. **O nível nunca aparece** (pedido do usuário): sem plano fantasma, só "a lava subirá em X". Parada, a lava fica logo embaixo do chão (`RestHeight` −2,6). Plano no atributo `LavaPlan` ("Low,High,...") e VAI! em `LavaGoAt` (Coliseu).
  - **Câmera atravessa a madeira da ruína** (16/12/2026, pedido do usuário): `Houses/Ruin` `UpperFloor` e `Beam` visíveis sem colisão + cópias invisíveis `UpperFloorHitbox`/`BeamHitbox` com colisão (a câmera do Roblox só para em peça visível e com colisão). Mover a madeira = mover a cópia junto.
- **Morte**: pés mais de 0,3 abaixo da lava (`KillMargin`) dentro da `LavaArea` = pega fogo (`Fire` no corpo) e morre; caiu da arena também. Morto assiste até o fim: atributo `LavaSpectate` → câmera fixa em cima da arena (`SpectateCamera`), como no Vulcão. Mensagem com a colocação.
- **Fim**: 80 s depois da chegada na arena (`Duration`, pedido do usuário: no máximo 1 min 20 s; todos os vivos ganham; desde 06/12/2026 o cartão do evento mostra o tempo que falta e a barra, até a última lava acabar ou os 80 s, o que vier antes, `ctx.setTimer`, e some no texto do ganhador), ninguém vivo ou todos saíram do jogo (se o plano acabar antes, a última rodada não desce e acaba no Hold). Antes de voltar (06/12/2026, pedido do usuário): "🏆 X é o ganhador!" (ou "X e Y ganharam!", "N jogadores ganharam!", "A lava pegou todo mundo!") na faixa por 2 s (`WinnerSeconds`, atributo `LavaWinner`), ninguém mais sai nesse tempo, a ilha volta a aparecer e a praça já carrega (`RequestStreamAroundAsync`); só então o evento acaba e os vivos voltam para a praça. Prêmio igual ao do evento Arena (06/12/2026, pedido do usuário; era 100–800 💎 e 600% do Cofre pelo nível, mortos 10% a 50%): quem sobrevive leva o do 1º lugar (`ArenaBattleConfig.Reward`: 250–700 💎 pelo maior nível + 300% do Cofre, sem o corte pelo nível); quem morreu 10% (1º a morrer, = 4º da Arena) a 40% (último, = 2º da Arena) disso. Tudo × `PlayerMultiplier` pelos jogadores de verdade que entraram: 1 = 1x, 2 = 1,4x, 3 = 1,8x, 4 = 2,2x (igual à Arena), 5 = 2,75x, 6 = 3,3x, 7 = 3,85x, 8 = 4,4x (o dobro do máximo da Arena).
- **Na arena**: velocidade × 0,72 e pulo +15% como no Hexágono, sem skills de velocidade/pulo, pulo duplo e Sandálias (`CharacterService:SetUpgradesOff`; pulo duplo no `EventService`). Taco da Lava = o do Hexágono (taco do centro, derruba 0,85 s desde 08/12/2026 (era 0,4; antes 0,6), tira 40 de Vida) com recarga × 1,5 (3 s; `BatCooldownFactor`), só acerta quem está vivo na arena; o taco do centro do campo de ovos não vem junto (`EggFieldService` olha `LavaAlive`). Ninguém leva tacada da chegada até 3 s depois do VAI!. Sem teleporte (`LavaAlive`), time escondido (também de quem assiste), ícone da Mina some.
- **Tela** (`Client/Controllers/LavaFloorController`): contagem 3, 2, 1, VAI! como no Hexágono; a faixa em cima diz "🌋 A LAVA SUBIRÁ EM 5" (sons nos últimos 3 s), "🔥 A LAVA ESTÁ SUBINDO!", "🔥 SEGURE!" e "A LAVA ESTÁ BAIXANDO", sem o nível. Brasas saindo da lava (90 por segundo; não no gráfico Baixo). Cartão do evento: "Prepare-se! N" e "Vivos: X de Y".
- **Textura da lava**: folha do usuário 32x512 (16 quadros 32x32 em pé) a 5 quadros por segundo. Desenho em faixas de 8 studs em Z (`Texture.Tile`), cada uma com um `Texture` no topo mostrando UM quadro: `StudsPerTileV` = 8 × quadros por imagem, quadro = `OffsetStudsV`; todas as telas no mesmo quadro (hora do servidor). `python -I tools/lava_arena/split_lava.py assets/lava/lava.png` corta em 2 imagens de 8 quadros, 4x maiores (128x1024, sem borrar) → `assets/lava/lava_1.png`/`lava_2.png`; ids na ordem em `EventConfig.Events.LavaFloor.Texture.Images`. Imagens subidas em 06/12/2026 com o OK do usuário (`assets/lava/lava.png` = a folha original); sem ids, a lava usa o material de lava do Roblox. Conferir a licença da folha antes de publicar.
- Sem bots e sem conquista própria nesta versão.
- **Kit cartoon do Blender** (06/12/2026, pedido do usuário; MCP do Blender): `assets/models/LavaHouses/make_kit.py` monta tudo por código (rodar dentro do Blender: `exec(open(...).read()); build()`), cada peça = uma malha com a cor de uma paleta (`palette.png`, quadrados de cor chapada), caixa de cada peça em `kit.json`; peças: CasaGrande, CasaPequena, Predio (3 andares; desde 06/12/2026 o `Houses/Building`, encostado no leste da StairHigh: telhado em 20,4, o lugar mais alto da arena, se chega pulando da pedra; sacadas só com o piso de colisão), PilastraInteira, PilastraQuebrada, CasaRuina, PenhascoA/B (muro da frente), PenhascoFundo (de trás); 2º lote (`LavaKit2.fbx`, importado em 06/12/2026, paleta própria `KIT2_TEXTURE`): penhascos e blocos de terra com a grama descendo pela parede em pedaços largos de alturas diferentes (`grass_skirt`: faixa e pedaços fundidos numa malha só, sem linha de emenda; chanfro só nas bordas de baixo; quinas sempre cheias, também no lado; nada de pedaço ou vão pequeno), pedras do Stonehenge cinza-quente/azul arredondadas e os 3 blocos de terra. 3º lote (`LavaKit3.fbx`, importado em 06/12/2026): casas com o telhado sem face do avesso (uma água saía espelhada; o Roblox não desenha o lado de trás: `slab` acerta as normais), terra numa parede só com as faixas de cor inteiras (`banded`; colunas com degrau deixavam linhas verticais feias) e grama de baixo sem arredondar as quinas (só o chanfro das bordas de baixo, sombra lisa por face). No `KIT` a peça do 2º lote leva a textura dela como 3º valor; sem id, a peça fica como era (o `build.luau` troca as pedras/terra pelo nome e tamanho depois de montar, sem mudar os sorteios). Exportar = `LavaKit.fbx` (Forward −Z, Up Y, bake) → o usuário sobe pelo **Import 3D** (Merge Meshes desligado) → ler `MeshId`/`TextureID`/`MeshSize` pelo MCP (o Import 3D encolhe o kit inteiro para o maior lado = 2048 e a malha chega girada 180°: X = −u, Z = −v) → tabela `KIT` do `build.luau` (Part + SpecialMesh, `kitMesh`) → apagar o Model importado. Peça mudou = exportar, importar e trocar o id dela no `KIT`.
- O `build.luau` guarda os sorteios das peças antigas (tambores, faixa de pedra, ruína de tijolo) para o resto da arena sair igual. Conferência depois do kit: Alta pior 4,7 s, só o "Alto sem acesso" de sempre (pedra alta do trílito grande, 20,5).
- Falta o teste do usuário da 2ª versão com o kit (os 2 lotes já estão na arena). ~123 penhascos de ~1.300 triângulos (~160K) só durante o evento: conferir no celular.

#### Bots, pulo duplo e textos (06/12/2026, pedido do usuário)
- **Bots**: com 1 jogador entram 3, com 2 entram 2, com 3 entra 1, com 4+ nenhum (`config.Bots`). Grupo `BatBots` com o Taco da Lava, etiqueta `LavaBot`, Persistent. Sobem sempre nos lugares mais altos: `Server/Events/LavaBots` mede um mapa de alturas da arena (raios numa grade de 2 studs, sem as paredes invisíveis `Barrier`/`InnerBarrier`; começa no `Prepare`, com a cópia no alto) e faz um Dijkstra de trás para a frente a partir das células acima da lava Alta; cada bot segue a célula seguinte, pula na beira e dá pulo duplo quando o degrau passa de um pulo (`BotNav`), com pulinhos andando e pulo duplo no ar (`EventFx` "BotDoubleJump" → fumaça e mortal no `DoubleJumpController`). **Todo pulo é pulo duplo, segurando para a frente** até o ponto da queda (`AirTarget`, `AirCells` células à frente no caminho; o 2º pulo mantém a velocidade para lá; solta só em cima do ponto, `LandRadius`) (06/12/2026, pedido do usuário: pulavam sem direcional). **Fuga** (06/12/2026, pedido do usuário): de `PanicBefore` (7) s antes de uma lava até ela descer, cada bot procura o caminho de verdade de onde está (Dijkstra para a frente com o que pulo/pulo duplo sobem: ponto que não alcança nem conta, nada de grudar na parede pulando) até os pontos altos (`LavaBots.spots`: cada lugar acima da lava mais baixa ganha até 2 pontos no topo, longe da beira, `SpotsPerPlace`/`SpotMinGap`) e vai para o MAIS ALTO a até 90 studs (`GiveUpDistance`); nenhum tão perto = o mais perto que alcança; ponto de outro bot fica para depois entre os da mesma altura; caiu do caminho = procura de novo (`Replan` 0,6 s). Batem SÓ em quem chega a `BotHitRange` (3 do meio = ~1 stud entre os corpos), não seguem ninguém. O taco dos jogadores acerta bot vivo (atributo `LavaBotAlive`). Morrem na lava/queda como jogador e contam na colocação; sem jogador vivo, o evento acaba (06/12/2026; antes seguia com eles); ganhador pode ser bot (nome no texto do fim, prêmio só para jogador).
- **Pulo duplo** vale na arena (antes não); a skill Pulo alto continua desligada lá (`SetUpgradesOff`).
- **Textos mais para cima**: contagem 3, 2, 1, VAI! a 32% da altura da tela (`PUNCH_HEIGHT`; `ResultPunch.show` ganhou a altura) e a faixa (aviso, ganhador) a 20% (`BANNER_HEIGHT`).
- **Teto em cima** (07/12/2026, pedido do usuário): antes de pular, o bot olha para cima (raio da raiz até `DoubleStep` + 2, só peças da arena com colisão). Tem peça em cima que o pulo duplo alcança = sobe NELA primeiro: anda até a célula aberta mais perto na altura dos pés colada numa célula do topo (`ClimbSearch` 6 células) e pula para cima; lá em cima segue o caminho. Também vale parado embaixo de um teto (o mapa de alturas mede de cima, então a célula tinha a altura do topo e o bot achava que já estava lá). Desiste em `ClimbTimeout` 5 s e só olha de novo em `ClimbRetry` 2 s (`LavaBots` `planClimb`/`state.Climb`).
- **Lag na contagem** (06/12/2026, reclamação do usuário): a arena (~7 mil instâncias, 3,8 mil texturas) ia para todas as telas num quadro só no `Prepare`, e o servidor medía ~24 mil raios dos bots em blocos de 2500 por quadro. Agora entra aos poucos (`StreamPerFrame` 120 por quadro, ~1 s; o Start completa o que faltar) e os bots contam por tempo (`BotNav.FrameBudget` 2 ms por quadro); o mapa de alturas e o caminho ficam guardados no servidor e a partir do 2º evento não medem de novo.
- **Chegada** (06/12/2026, pedido do usuário): 16 pontos no chão na pasta `Spawns` da arena (`Spawn1`…`Spawn16` de oeste para leste, editáveis no Studio; conferido: nada em cima de nenhum); o jogador aparece com os pés no chão. No começo são embaralhados e cada jogador, depois cada bot, pega um diferente; mais gente que pontos = aviso no Output.
- **Morto não renasce até o fim** (06/12/2026, pedido do usuário: renascia na arena e caía na água quando ela sumia): ao sair (lava, queda, morte) o evento segura o renascer (`CharacterService:HoldRespawn(player, "LavaFloor", true)`); no `Finish`, depois de apagar a arena, solta e quem está morto nasce na hora no terreno (ou no spawn).
- **Arena sumindo** (06/12/2026, bugs do usuário: chão invisível, espectador só vendo a lava, bots vivos mas sumidos): o `MapDistanceController` escondia peças da arena pela distância do PERSONAGEM (morto/longe = tudo some) e a ilha escondida pegava `Map/EventObjects` (onde ficam os bots). Agora a distância conta da CÂMERA, a arena (etiqueta `LavaArena`) e o `EventObjects` nunca somem por distância, e o `LavaFloorController` pula o `EventObjects` ao esconder a ilha.
- **Espectador** (06/12/2026, pedido do usuário; era uma câmera fixa bem longe): terceira pessoa um pouco mais longe e de cima para baixo atrás de um vivo (jogador ou bot), seguindo o giro dele devagar (`SpectateCamera` Distance 24, Pitch 32°); parede da arena no meio = a câmera chega mais perto. Clique/toque passa para o próximo; nome embaixo ("👁 Nome", "Clique para trocar"). Ninguém vivo = a vista de cima de antes (`Overview`).
- 06/12/2026 (pedido do usuário): som quando alguém (jogador ou bot) cai na lava: `SoundConfig.LavaBurn` (alto, 3D onde caiu, ouvido de longe na arena: 60–320 studs); servidor manda `EventFx` "LavaBurn" com a posição no `burn`, o `LavaFloorController` toca pelo `WorldSound`. Junto toca o `SoundConfig.LavaBurn2` (mesmo lugar e alcance).
- 06/12/2026 (pedido do usuário): barulho da lava em loop (`SoundConfig.LavaAmbient`, 3D no meio da arena, inteira no MinDistance 250, some até 420) enquanto a lava está acima do chão: liga quando passa do chão na subida e desliga (fade 0,5 s) quando some toda depois de descer (`LavaFloorController` `updateLava`, `lava.Sound`).
- 06/12/2026 (bug do usuário: nascia preso num canto, ele e um bot "flutuando"): as 12 paredes invisíveis (`Barriers/InnerBarrier`) vieram soltas (sem `Anchored`) do Studio, caíam e tombavam no evento; uma deitada no ar virava chão invisível. O `WorldService` agora ancora todas as peças da arena ao guardar o modelo.
- **Chuva ácida** (07/12/2026, pedido do usuário): o próximo perigo vem 5 s depois de ela parar (`AcidRain.GapAfter`; foi 3 e 4 em 07/12/2026) e, enquanto chove, "Procure um teto" pequeno embaixo da faixa (`AcidRain.Hint`, `LavaFloorController` `screen.Hint`).
- **1º desastre** 5 s depois do VAI! (`Chaos.FirstAt`, 07/12/2026, pedido do usuário; antes vinha no `Every`, 7 s); os outros continuam a cada 7 s.

#### Zumbis (07/12/2026, pedido do usuário)
- **Perigo novo "Zombies"** (🧟 ZUMBIS): nascem 2 por vez (`Zombies.Count`), **sem limite**, longe de todos (`MinSpawnDistance` 40), saindo do chão com poeira (`Rise` 1,2 s). Ficam até o fim do evento.
- **Cabeça** (`Server/Events/ChaosZombies`, chamado pelo `ChaosHazards`): vagando a 6,5 studs/s (07/12/2026, pedido do usuário; era 8, antes 11, o do tornado), uma direção por 5–8 s, depois gira 30–270° e só escolhe direção com 100 studs livres para a frente (parede, pedra, casa, parede invisível e a borda da área contam; nenhuma serve = a mais livre). Viu alguém (até 150 studs, 60° de cada lado de onde olha, sem nada no meio) = persegue 30% mais rápido enquanto ele estiver a até 150; passou disso = vai até onde o viu por último, e no caminho persegue outro que veja; chegou sem ver ninguém = volta a vagar. Encostou (4 studs) = golpe; 0,36 s depois quem ainda está perto leva 60 de dano (a cada 1,2 s; era 25). Persegue bots também; quem está voando no tornado não conta.
- **Rede**: servidor = dados. Atributo `ChaosZombies` no Coliseu (JSON: posição, direção, velocidade, hora da foto, hora do golpe e de nascer), mandado só quando algo muda (no máximo a cada 0,15 s) ou a cada 1 s. A tela (`Client/Controllers/ChaosZombieController`) anda com eles pela conta e corrige aos poucos; o pé segue o chão da arena por um raio.
- **Modelo**: o do usuário (`husk.geo.bbmodel`, textura verde `zombie.png`) em `assets/models/Zombie` → `Config/BlockModels/Zombie` (escala 0,2, 6,5 studs). `tools/modelgen/zombie.py` prepara (camadas de roupa com o "inflate" de verdade, olhos para fora do rosto) e gera as animações: walk molenga (braços para a frente balançando, perna direita dá o passo e a esquerda vem arrastando atrasada, cabeça caída), run (o mesmo mais rápido), idle e attack (os dois braços sobem e descem juntos). Atlas `rbxassetid://81003869298463` (em `textures.json`).
- **Escalar** (07/12/2026, pedido do usuário): parede na frente (achada na altura do joelho) com chão em cima até 40 studs acima = sobe encostado nela a 5 studs/s (animação "climb" em laço pelo `BaseAnimation`) e passa 2,5 studs para cima em 0,45 s (`Zombies.Climb`). Antes ele pulava nos degraus e parecia teleportar. 08/12/2026: 7,5 studs/s (+50%) e atravessa o que estiver em cima (beiral, sacada, telhado), subindo até a parede acabar (medida de `ScanStep` em `ScanStep` studs na frente dele; para quando fica livre na altura da cintura). Jogador no meio da subida (até `GrabRange` de lado, pés entre o começo e o topo): sobe até `GrabAbove` acima dos pés dele, larga a parede e pula do lado dele (`grabFromWall`, pulo "J" de `GrabSeconds`), já perseguindo.
- **Parede de verdade** (07/12/2026, pedido do usuário: atravessavam as casas): o caminho é conferido com 9 raios (meio e os dois lados do corpo, no joelho, na cintura e na cabeça); antes era um raio só no meio e metade do corpo entrava na parede. Beiral até 8 studs abaixo do topo não impede subir (`Climb.EaveSlack`; antes o beiral barrava e ele contornava). Alvo no alto sem parede no caminho (ex.: ele embaixo da varanda) ou 1 s sem chegar mais perto (`StuckSeconds`) = procura em volta do alvo (anéis `SpotRings`) o lugar mais perto de onde dá para escalar e vai até lá. Conferido pela simulação no Studio (modo de edição): casa pequena e grande e o objeto mais alto, ele sobe e ataca no telhado.
- **Pulo** (07/12/2026): só para DESCER (queda de até 14 studs) num arco de 0,7 s (animação "jump"; `Zombies.Jump`).
- **Movimento suave**: a tela leva o pé até a altura do chão aos poucos (degrau sem salto). Anima em qualquer distância (atributo `AlwaysAnimate`, 07/12/2026, pedido do usuário; o `BlockAnimController` parava os modelos longe); atrás da câmera continua parado.
- **Sons** (07/12/2026, pedido do usuário; `Zombies.Sounds`, presos no corpo): um dos 3 gemidos (100949226522885, 129294628821291, 130156156621885) de 0 a 1 s depois de nascer e outro 3–5 s depois de cada um acabar; golpe = 107170201056097. Volume 0,96 / 1,08 e ouvidos de 25 a 300 studs (07/12/2026, pedido do usuário: +20% e +150%; eram 0,8 / 0,9 e 10 a 120).
- **Cinza** (07/12/2026): as camadas de roupa do husk não têm desenho na textura verde e o conversor fazia delas caixas cinza sólidas; o `zombie.py` tira cubos vazios (9).
- **Tacada** (07/12/2026, pedido do usuário): todo taco acerta o zumbi (`Bat.addExtraTarget`, hitbox igual à dos jogadores no meio do corpo). Voa 16 studs para longe de quem bateu (menos se tiver parede), cai de costas, fica deitado 1,2 s, levanta e vai atrás de quem bateu (`Zombies.Knock`). Não morre. Na foto: `M` = arco (pulo "J" / tacada "K") e `D` = caído até.
- **Textura pré-carregada** (07/12/2026): `Zombie` no `EVENT_MODELS` do `ImagePreloadController` (aparecia sem textura).
- **Sem 3 iguais seguidos**: o plano não deixa mais o mesmo perigo sair 3 vezes seguidas nem quando só ele poderia sair (antes saía; agora pula a vez).
- **Vida cheia** (07/12/2026, pedido do usuário): na chegada, no VAI! e no fim (quem sobreviveu) a Vida enche (`LavaFloor` `healFull`).
- **Kaiju** (07/12/2026, pedido do usuário; perigo novo 🦖 KAIJU, peso 3 como os zumbis, sem limite): monstro gigante (modelo do usuário "Boss.bbmodel" em `assets/models/Kaiju` → `Config/BlockModels/Kaiju`, escala 0,35, 30,8 studs; animações walk/attack/idle dele, as outras 3 ficaram de fora). `Server/Events/ChaosKaiju` (pelo `ChaosHazards`, atributo `ChaosKaiju`) + `Client/Controllers/ChaosKaijuController`; números em `EventConfig...Kaiju`. Anda como o zumbi a 8 studs/s, vê até 75 (metade), não corre ao ver ninguém, não escala nem pula (degrau até 3). Alguém a até 14 studs = tapa: 0,6 s depois sai a hitbox (24 para a frente, 20 de largura, 30 de altura, 5 abaixo do pé) e quem está nela leva 30 e voa para a frente e para a esquerda dele (`Knock.hit`, `Kaiju.Launch`). Nasce saindo do chão (2 s) longe de todos. Atlas `rbxassetid://86550498805322` (em `textures.json`).
- **Kaiju, 2ª versão** (07/12/2026, pedido do usuário): 12 studs/s (+50%, era 8). Persegue no máximo 5 s (`ChaseMax`, contando a busca do último lugar e a troca de alvo); aí para, vira para um ângulo sorteado, espera 0–3 s (`ChasePause`) e volta a vagar, sem ver ninguém por 1 s (`NoLockAfterChase`); o tapa em quem chega perto continua valendo. Colisão = caixa do corpo inteiro (8 de largura, de 3,2 a 30 acima do pé) arrastada para a frente (`Workspace:Blockcast` em todas as pastas da arena menos LavaArea/Origin/Spawns/LavaLevels; `BodyBottom`/`BodyTop`): antes eram raios em 3 alturas e ele atravessava a terra flutuante.
- **Faixa na chuva ácida** (07/12/2026, pedido do usuário): enquanto chove a faixa diz "🌧️ CHUVA ÁCIDA" com uma barra verde embaixo que esvazia até a chuva parar (`LavaFloorController` `screen.AcidBar`), "Procure um teto" abaixo dela; o próximo perigo só aparece quando a chuva acaba. `AcidRain.GapAfter` voltou a 5 s.
- **Kaiju passa por cima** (07/12/2026, pedido do usuário): anda por cima de tudo com até 9 studs de altura (`StepUp` 9, era 3; a caixa do corpo começa em 9,2, `BodyBottom`); mais alto é parede. Desce até 9 também; queda maior ele não pula.
- **Dano** (07/12/2026, pedido do usuário): chuva ácida 30 a cada 0,7 s (era 40); tapa do Kaiju 60 (era 30).
- **Kaiju** (07/12/2026, pedido do usuário): persegue no máximo 3,5 s (`ChaseMax`, era 5); walk 20% mais devagar (`BlockAnimConfig` `Rates = { walk = 0.8 }`, opção nova do `BlockAnimController`).
- **Tapa do Kaiju maior** (08/12/2026, pedido do usuário): a caixa que acerta na hora do tapa (já começado) tem +10 para a frente e +10 para cima (34 para a frente, 40 de altura; `Kaiju.SlapExtra`). A caixa que faz ele COMEÇAR o tapa continua a `Hitbox`.
- **Som dos tornados** (07/12/2026, pedido do usuário): cada tornado toca em loop o 93035214379043 preso no pé (`Tornado.Sound`: volume 0,7 × o quanto está crescido, ouvido de 30 a 200 studs (era 350), some em 0,5 s quando o tornado vai embora; `Client/UI/TornadoModel`).
- **Voltar para a praça voando** (07/12/2026, bug do usuário): acabar com alguém no ar do tornado ou caído de um empurrão (taco, Kaiju) deixava ele na arena (a tela dele mexe o próprio corpo e desfazia o teleporte). Agora, no começo do fim e de novo antes do teleporte, o `LavaFloor` `stopMoving` tira o voo (`ChaosHazards.forget`) e a tacada (`Knock.cancel`) e zera a velocidade; 0,6 s depois do teleporte confere e, ainda longe da praça, manda de novo.

- 07/12/2026: tornado pega até 90 studs acima do chão (`CatchHeight`; acima do topo vale o raio do topo, `ChaosRules.funnelTop`) e puxa quem está caído (ragdoll: o corpo inteiro anda). Tapa do Kaiju +30% (`KnockStuds` 143) e mais para cima (`LaunchUp` 100).

- 07/12/2026: faixa do Caos (nome do perigo, barra da chuva ácida e "Procure um teto") mais alta na tela (`BANNER_HEIGHT` 0,2 → 0,13).

- 07/12/2026: zumbis se jogam de qualquer altura (`Jump.Drop` 14 → 400; queda alta demora como queda livre, `Jump.Gravity` 110).

- 07/12/2026: lava não mata mais na hora: 60 de Vida a cada 0,5 s (`LavaDamage`/`LavaDamageEvery`), som ao entrar; zerou = pega fogo e sai.

- 07/12/2026: tornado pega zumbis também (`ChaosZombies.tornadoCatch`, chamado no `tickTornados`): giram e voam pela mesma conta dos jogadores (`ChaosRules.throwAt`, arco `K = "T"` com `Tn` = Id do tornado; a tela guarda os tornados vistos em `tornadoCache`), caem deitados `Knock.Down` s e não são pegos de novo por `Tornado.Immune` s.

- 07/12/2026: bots não ficam mais embaixo de teto que não alcançam (varanda da casa vermelha): só vale como lugar alto o que se alcança do chão (`LavaBots` `findReach`, `BotNav.ReachFloor`); embaixo de um teto contam da altura dos pés.

- 07/12/2026: arena já no lugar `ArenaReadyBefore` (2 s) antes do começo (`LavaFloor.Prepare` agenda pelo `context.startsAt` do `EventService`): com lag o teleporte chegava antes do chão. Meteoros somem na hora no fim (`ChaosController` `meteorsOn`: Running e sem `LavaWinner`). Bots: teto fino (ar `CoverProbe` abaixo do topo e chão `CoverRoom` abaixo) vale o chão de baixo no mapa de alturas (varanda da casa vermelha).

#### Bunkers (07/12/2026, pedido do usuário)
- `Server/Events/ChaosBunkers`: acha os bunkers (pasta `Bunkers` da arena; peça `Collision/Base` = meio e piso, uma `Ramp` na frente de cada porta) e dá o próximo ponto para entrar (`enterStep`: de lado da porta = vai para a frente dela, alinhado = entra reto) ou sair (`exitStep`). Números em `EventConfig.Events.LavaFloor.Bunker`.
- Bots: de `ShelterLead` (6 s) antes da chuva ácida até ela parar vão para a porta mais perto (Pathfinding longe, reto perto) e ficam num lugar lá dentro (`SpotSpread`); depois saem pela porta por `ExitSeconds`. Fugir da lava vem antes (`LavaFloor` `shelterBot`/`leaveBunker`).
- Zumbis: alvo (ou o último lugar onde viu) dentro de um bunker e o zumbi fora = vai até a frente da porta mais perto e entra (`ChaosZombies` `throughDoor`). Golpe não atravessa a parede: só acerta quem está dentro estando até `HitExtra` fora da parede (na porta).
- 07/12/2026: Kaiju persegue 5 s de novo (`ChaseMax`, era 3,5).
- 07/12/2026: hitbox do Taco da Lava só 2 studs de altura (`BatHitHeight` 2, `BatHitBelow` 1: de 1 abaixo a 1 acima da barriga de quem bate; era 17,6, até 12 acima).
- 07/12/2026: hitbox do Taco da Lava +4 para baixo (`BatHitHeight` 6, `BatHitBelow` 5: de 5 abaixo a 1 acima da barriga).

- 07/12/2026: Kaiju fosco (variante `LisoFosco`, sem reflexo, no `ChaosKaijuController`); chuva ácida conta quem está deitado (ragdoll) como em pé no lugar da raiz (`ChaosRules.roofed`); perigo depois da lava vem `Chaos.LavaGapExtra` (2 s) mais tarde; tacada no zumbi toca o som do taco acertando jogador × `Zombies.Sounds.BatHitVolume` (0,5) + o da gororoba do Pa Pa Pim no volume cheio do taco (08/12/2026).
- 07/12/2026: chuva ácida: coberto = o raio do meio (em cima da cabeça) bate num teto OU `AcidRain.CoverRays` (3) dos 5; antes precisava dos 5 e a viga fina (`Beam`, 1 stud) das ruínas não protegia (`ChaosRules.roofed`, mesma conta no servidor e na tela).
- 08/12/2026: espectador do Caos: o giro da câmera é só do jogador. Começa atrás de quem assiste e só muda com o botão direito segurado (`SpectateCamera.TurnSpeed`, `MinPitch`/`MaxPitch`); trocar de quem assiste não mexe no giro. No dedo: arrastar gira, tocar sem arrastar troca (`LavaFloorController`, campo `watch`).
- 08/12/2026: chuva ácida simplificada (pedido do usuário): um raio reto para cima da cabeça; tem QUALQUER peça da arena em cima (visível, com ou sem colisão) = protegido, senão leva o dano. Voando de tacada ou de tornado também leva (antes ficava imune no voo). Saíram `Probe`/`CoverRays`; a tela olha só a arena (etiqueta `LavaArena`), igual ao servidor.
- 08/12/2026: 1º perigo sempre um que fica até o fim (`Chaos.Permanent`: meteoros, zumbis, Kaiju; sorteado pelos Weights); lava 70 de dano (era 60), chuva ácida 35 (era 30), Kaiju 13,8 de velocidade (+15%, era 12).
- 08/12/2026: bots: sempre 4 com até 4 jogadores; 5 = 3, 6 = 2, 7 = 1, 8 = nenhum (`LavaFloor.Bots`; era 3/2/1 com 1/2/3).
- 08/12/2026: Kaiju só desiste no fim do `ChaseMax` se quem ele perseguia está a mais de `GiveUpDistance` (100 studs); mais perto, o tempo recomeça (`ChaosKaiju` `ChaseKey`).
- 09/12/2026 (pedido do usuário): blocos de terra com grama da arena (malhas `TerraBaixa/Media/Alta`) com a variante `LisoFosco`: em SmoothPlastic puro reluziam. Feito no Studio pelo MCP (31 peças) e no `tools/lava_arena/build.luau`.
- 09/12/2026 (pedido do usuário): Kaiju começa o tapa com o jogador mais alto: altura `AttackHeight` 36 (era a da `Hitbox`, 30). A caixa do tapa não mudou.
- 09/12/2026 (pedido do usuário): 1º perigo 3 s depois do VAI! (`Chaos.FirstAt`, era 5).



# Lojas e mercado

> Máquina de Vendas, Loja de Caixas (artefatos e baús), Loja de Cosméticos e o Correio (mercado entre servidores).

**Números atuais (JSON gerado do jogo):**
- [ShopConfig](data/ShopConfig.json) (23 KB)
- [CosmeticConfig](data/CosmeticConfig.json) (8 KB)
- [MarketConfig](data/MarketConfig.json) (2 KB)

## Resumo

| Loja | Onde | Vende | Moeda |
|---|---|---|---|
| **Máquina de Vendas** | praça | itens de Sorte, do próximo ovo (talento, tamanho), sprays de mutação, iscas... estoque por raridade que troca a cada 6 min (igual em todos os servidores) | moedas/💎 (`ShopConfig`) |
| **Loja de Caixas** | praça ("🛒 LOJA") | caixas de artefatos (roleta mostra o prêmio) e baús de itens; mesma regra de estoque | 💎 |
| **Loja de Cosméticos** | praça | trilhas e auras que seguem o personagem (💎) e molduras da foto do terreno (uma a cada 5 rebirths) | `CosmeticConfig` |
| **Correio** | caixa vermelha da praça | mercado de TODOS os servidores: brainrots, ovos, itens e artefatos entre jogadores; taxa de 10%; comprar libera depois do Difícil da Torre; mostra o preço médio | 💎 |
| **Peixaria** | píer | compra peixes; roleta grátis; ver [Pesca](pesca.md) | moedas |
| **Loja do Portal** | Portal da Masmorra | troca estilhaços; ver [PvE](pve.md) | estilhaços |
| **Loja do PvP** | menu PvP | ver [PvP](pvp.md) | prêmios do PvP |

Estoque: cada item tem chance de aparecer pela raridade (`StockChance`), Comum/Incomum sempre têm um; a mesma rodada vale em qualquer servidor e a compra conta por rodada.
Caixas e baús usam a **Sorte de caixa e baú**; a janela mostra as chances de cada raridade como nos ovos.


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Máquina de Vendas

Criada em 06/11/2026, a pedido do usuário (no lugar da barraquinha LANCHES, que parou de vender).

#### Como funciona
- A **máquina de vendas** é o modelo do usuário no Blockbench (`assets/models/VendingMachine`, `Config/BlockModels/VendingMachine`), salvo no mapa em `Map/Spawn/Vendor`, no canto de baixo à esquerda da praça do spawn, virado para a fonte e encostado na borda. O vidro tem uma **textura animada** (spritesheet de 12 quadros, 7 por segundo): `tools/animated_texture.py` converte e monta `sprite.png` só com as faces que mudam; o `Client/SpriteTextureController` troca o quadro mudando o deslocamento do Texture (ver Modelos do Blockbench). Placa "🛒 Máquina de Vendas / Itens novos a cada 10 min".
- Na frente dela fica um **círculo de luz no chão** (tapete invisível `ShopPad`, ver "Efeito de área" abaixo), entrando um pouco por baixo da máquina. **O usuário pode arrastar o Model `Vendor` inteiro** no Studio (o tapete vai junto; o servidor e a tela leem a posição do tapete quando o jogo começa). **Entrar no círculo abre a loja**; sair fecha. Fechar no X só reabre depois de sair e entrar de novo.
- A tela mostra **todos os itens sempre**: ícone, nome e raridade (Prismático em arco-íris), o que faz, "3 restantes" ou **"Sem estoque"** (embaixo da raridade, no canto de cima à direita, desde 26/11/2026), e o botão de preço: verde = dá para comprar, vermelho = falta dinheiro, cinza = sem estoque. Em cima, "Novos itens em 07:44"; embaixo, suas moedas e diamantes.
- A cada **10 minutos** a loja troca o estoque de todos os itens. O estoque é o mesmo para todo mundo (sai de uma semente pela rodada) e cada jogador compra até ele.

#### Estoque (o "dado")
- Cada item rola um dado com a chance da raridade dele: caiu 1, ganha mais uma cópia e rola de novo; caiu 0, para.
  - **Mais cópias** (13/11/2026, pedido do usuário): a 1ª cópia sai pela chance abaixo; depois dela o dado rola com a chance de vir mais um, maior: Comum 60%, Incomum 45%, Raro 35%, Épico 25%, Lendário 20%, Mítico 20%, Prismático 10% (`ShopConfig.ExtraChance`; números do usuário, os primeiros eram 80/70/60/50/40/30/20%). A chance de o item aparecer não mudou. As duas lojas mostram essas chances numa linha embaixo do título, cada raridade na cor dela.
  - Comum 75%, Incomum 50%, Raro 60% (13/11/2026; era 35%), Épico 35%, Lendário 20% (13/11/2026; eram 20% e 15%), Mítico 10%, Prismático 5% (13/11/2026; eram 8% e 3%) (`ShopConfig.StockChance`). Vale igual na Loja de Caixas.
- **Comum e Incomum sempre têm pelo menos um à venda** (o Raro saiu em 13/11/2026, pedido do usuário: agora aparece em 60% das rodadas): um item sorteado de cada uma dessas raridades começa com 1 cópia e depois rola o dado normal (`ShopConfig.Guaranteed`).
- Teto de 20 cópias por item numa rodada (`MaxStock`).

#### Itens (06/11/2026)
- Os 3 lanches que eram da barraquinha: 🍪 Biscoito Crocante (Comum, 30K 💰, +10% Sorte de ovo por 5 min), 🍝 Prato de Massa (Raro, 200K 💰, +25% por 10 min), 🍗 Banquete da Nonna (Épico, 1M 💰, +50% por 15 min) (preços de 13/11/2026; eram 200, 3.000 e 40.000). Comprar de novo soma tempo, até 24 h.
- Os visuais ainda são emoji; o usuário vai mandar os desenhos depois. A loja vai ter muitos itens diferentes.

#### Texto flutuante das lojas (23/11/2026, pedido do usuário)
- A placa "🛒 Máquina de Vendas" / "Itens novos a cada 6 min" fica salva no mapa (`Vendor/SignAnchor/Sign`, 10x3 studs). O cliente (`Client/UI/ShopSign`, chamado pelo `ShopController`) cuida do tamanho e da distância: some a 180 studs (era 120, +50%) e de longe para de encolher no tamanho que teria a 60 studs, o dobro do menor de antes. Números em `ShopConfig.Sign`.
- A Loja de Caixas e o Mercado do Correio usam a mesma placa: título branco e frase amarela, mesmo tamanho e mesma distância.

#### Efeito de área (círculo de luz no chão)
- `Client/Controllers/AreaRingController`: toda peça com a etiqueta **`AreaRing`** ganha, só no cliente, um disco translúcido com o anel mais forte na borda (pulsando), uma parede de luz baixinha que some para cima (`Shared/Events/FadeBeam`) e brilhinhos subindo (textura de brilho que já vem no Roblox, nada enviado). A peça original fica invisível.
- Atributos (`Shared/Util/AreaRing.mark`): `RingColor`, `RingRadius` (opcional) e o **corte** `RingCutDir`/`RingCut`: o efeito para na frente da caixa de colisão do objeto que ele encosta (máquina ou Cofre). Atenção: o **SurfaceGui não corta** o que passa da placa; o círculo fica dentro de um Frame com `ClipsDescendants`, senão o resto dele era desenhado embaixo da máquina e aparecia por cima dela (06/11/2026). O círculo do Cofre é 10% maior que o tapete (`ShowcaseConfig.VaultRingScale`). Usado na Loja (verde, `ShopService`) e no **Cofre** de cada terreno (dourado, `ShowcaseService`, `ShowcaseConfig.VaultRingColor`).

#### Código
- `Shared/Config/ShopConfig`: itens (Id, Icon, Rarity, Price, Currency, Description, Effect), chances e a rodada.
- `Shared/Shop/ShopRules`: `rotation`, `nextRotationAt`, `stock(rodada)` e `left` — iguais no servidor e no cliente.
- `Server/Services/ShopService`: remote `BuyShopItem(id)`, confere distância, estoque e dinheiro, aplica o efeito (Sorte pelo `LuckService`, fonte "Shop:<id>") e salva `data.ShopPurchases = { Rotation, Bought }`. Põe a etiqueta `AreaRing` no `ShopPad`.
- `Client/Controllers/ShopController`: a tela. Atalho para testes: `PlayerGui.Shop:SetAttribute("Open", true)`.
- Saíram: `FoodService`, `FoodShopController`, `FoodConfig` e o remote `BuyFood`. A barraquinha LANCHES continua no mapa só de enfeite.

#### Itens na mochila (07/11/2026, pedido do usuário)
- Comprar não usa mais na hora: o item vai para `data.Items` (id → quantos) e aparece na aba **🧪 Itens** da mochila; o botão "✨ Usar" chama o remote `UseShopItem`, que aplica o efeito (`ShopService.applyEffect`) e tira um.
- **Usar xN** (28/11/2026, pedido do usuário, igual ao "Abrir xN" dos baús): cartão do item com 2 ou mais mostra "Usar x2" até "Usar x5" (`ShopConfig.ItemMultiUseMax`) embaixo do "Usar"; o servidor usa um por um (`applyEffect` N vezes) e manda um aviso só. Só os de `ShopConfig.multiUsable` (fora: caixas e baús, que têm o deles, sprays e Bala Rara, que pedem um brainrot, e itens de expedição). Chuva de Diamantes para quando todos os brainrots enchem e devolve o resto.
- 13/11/2026: o código virou de duas lojas (`ShopConfig.Shops`); a outra é a Loja de Caixas. A máquina continua igual.
- **Bala Rara** 🍬 (26/11/2026, pedido do usuário): Mítica, 500M moedas (era 1B até 05/12/2026). "Usar" abre a mochila para escolher o brainrot (como os sprays, `Extra.pickForLevels`), confirma "Nível X >> Y" e ele sobe **25 níveis** (era 40 até 10/12/2026, antes 50) na hora, até o 200 (efeito `BrainrotLevels`, `ShopService`; recusa sem gastar no nível máximo ou na mina).
- **Depois de usar num brainrot** (02/12/2026, pedido do usuário; Bala Rara e sprays, `Extra.pickUsed`): deu certo = som `SoundConfig.ItemUse` (pop da bolha do Aquapim, Pitch 1,3, volume 0,45); ainda sobrou do item = continua na tela de escolher; acabou = a mochila abre no brainrot. Entrar na escolha limpa a pesquisa da aba Brainrots; desde 06/12/2026 (pedido do usuário) a pesquisa aparece na escolha, numa linha própria embaixo do aviso (vale para toda escolha de brainrot: sprays, Bala Rara, artefato, pedestal).
- **Pó Mutante** ✨ (26/11/2026, pedido do usuário): Prismático, 5B. O próximo ovo aberto tem **+40% de Dourado e +10% de Arco-íris** (28/11/2026; era +20%/+5%) somados à chance normal (2% × rebirths → 42%; 0,3% → 10,3%). Desde 28/11/2026 (pedido do usuário) ovo Dourado/Arco-íris do campo não usa nem gasta o Pó (fica para o próximo ovo normal; `ItemStacks.consumeOne(..., keep)`). Usar vários não soma a chance: empilha nos itens do próximo ovo (`NextEggStacks`), um por ovo (efeito `EggMutation`, `MutationConfig.rollEgg(..., bonus)`, buff `LuckConfig.Kinds.EggMutation`).
- Os dois também saem dos baús (e da pesca, pelos baús), da expedição da mina (prêmio Itens) e vendem no Correio, como todo item da máquina. Tela da máquina com **7 cartões por linha** (14 lugares em 2 linhas; cartões 166 de largura, eram 190 com 6 por linha), 26/11/2026.
- **Pilhas** (25/11/2026, pedido do usuário): Tônico, Elixir, Shake de Proteína e Cogumelo Gigante agora empilham: dá para usar vários, vale um de cada por ovo aberto e sai um de cada (`Server/Data/ItemStacks`, `data.NextEggStacks`; "x3" no quadrado do canto). O que está escrito abaixo sobre "não acumula"/"um ativo por vez" ficou velho. Ver [Peixaria](pesca.md) (as iscas usam o mesmo).
- **Itens de 13/11/2026** (pedido do usuário): 🧪 **Tônico do Talento** (Épico, 1M) e ⚗️ **Elixir do Talento** (Lendário, 10M): o próximo ovo aberto ganha +8% / +14% DO TETO no talento atual de cada stat, sem passar do teto (teto 75, sorteou 40 → 46); efeito `EggTalent`, dado `NextEggTalentBoost` (não acumula, recusa o menor), gasto no `EggService:Grant`. 👡 **Sandálias do Vento** (Lendário, 50M desde 28/11/2026, o preço do Elixir do Talento; era Prismático 5B): por **6 min** (04/12/2026, pedido do usuário; 3 min de 22/11 a 04/12, antes 10) (usar de novo soma o tempo), sem a lentidão da tralha (`CharacterService.JunkSlowSource`; desde 28/11/2026 a do ovo vale) e +60% de velocidade (04/12/2026; era +40%) fora do campo de ovos (atributo `InEggField` posto pelo `EggFieldService`; era +10% em todo lugar; desde 06/12/2026, pedido do usuário, vale também no campo, menos segurando o E num ovo, atributo `EggPickHold` do `EggFieldService`, e carregando um, `CarriedEgg`); efeito `SlowImmune` com `Duration`; o tempo é um buff do `LuckService` com Kind "Windwalker" (`LuckConfig.Kinds`, só para o cronômetro no canto de buffs, não é Sorte) e o `ShopService` liga/desliga `CharacterService:SetSlowImmune`. O 🩴 não aparece no Roblox.
- **Tela** (13/11/2026, pedido do usuário): Máquina 930x650 (era 770x560) e Caixas 930x400, cartões de 208x262 (eram 228x236), 4 por linha nas duas; descrição em até 3 linhas com os números em amarelo (`highlightNumbers`, RichText).
- **Tela sem rolagem** (14/11/2026, pedido do usuário): cartões compactos de 206x242 (ícone 64, nome de 28 numa linha que encolhe, descrição de 21 (caixas 20) em até 3 linhas que encolhe se passar, botão de 36; letras +20%, +10% e +10% no mesmo dia: `NAME_SIZE`, `TEXT_SIZE`, `CRATE_TEXT_SIZE`), até 5 por linha (`COLUMNS`), e a janela calcula o tamanho para caber TODOS os itens (`windowSize`; Máquina com 9 itens = 1116x646, Caixas = 900x394). A grade é um Frame comum, não ScrollingFrame. Item novo = a janela cresce sozinha (com mais de 15 itens passa de 3 linhas: rever).
- **Tela com 6 por linha** (24/11/2026, pedido do usuário: todos os itens sempre à vista; a Máquina passou de 10 para 11): `COLUMNS` 6 (era 5), cartões de 190x242 (eram 206), nome 27 e descrição 20 (eram 28 e 21) = 12 lugares em 2 linhas (Máquina 1236x616, cabe na tela de referência 1280x720); e a janela encolhe inteira se não couber na altura da tela (`Responsive.attach(holder, altura + 24)`), então item novo nunca fica cortado (13+ itens = 3 linhas, menor).
- 🥤 **Shake de Proteína** (24/11/2026, pedido do usuário; nome da academia, meu): Incomum, 500K moedas (preço meu). O próximo ovo aberto nasce com o talento ATUAL de cada stat × 1,7 (era × 1,3 no mesmo dia), até o teto (não mexe no teto; `Effect.Current`, depois dos pontos do Tônico/Elixir, soma com eles; `EggService:Grant`), buff "Shake de Proteína +70%" no canto (`LuckConfig.Kinds.TalentShake`). Único Incomum da Máquina: com `Guaranteed` (Comum e Incomum sempre um à venda), aparece em toda rodada.

#### Sorte de 5 min e Sorte de caixa (13/11/2026, pedido do usuário)
- Todos os itens de Sorte duram 5 min: Biscoito +10%, Prato de Massa +20% (era 25% por 10 min), Banquete da Nonna +40% (era 50% por 15 min).
- **Moeda da Fontana Épica** (04/12/2026, pedido do usuário): era Lendária; preço igual (5M). Aparece na máquina com a chance do Épico e sai nos itens Épicos dos baús.
- **Lendários** (28/11/2026, pedido do usuário): Moeda da Fontana (era Raro) e Ferradura Dourada (era Épico) agora são Lendários; o Raro ficou sem item na máquina. Baús só sorteiam raridade com item (`ShopConfig.chestOdds`; antes o Raro vazio fazia o baú não abrir).
- **Sorte ×3** (15/11/2026, pedido do usuário): Biscoito +30%, Prato de Massa +60%, Banquete +120% (Sorte de ovo); Moeda da Fontana +60%, Ferradura Dourada +120% (Sorte de caixa). Regra nova da Sorte em [Brainrots e ovos](ovos.md).
- Itens novos de **Sorte de caixa** (`LuckConfig.Kinds.Crate`): Moeda da Fontana ⛲ (era 🪙, que não aparece no Roblox) (Raro, 200K, +20%) e Ferradura Dourada 🧲 (Épico, 1M, +40%), 5 min. Preços nos degraus do Prato e do Banquete (escolha minha). Ver Loja de Caixas. 14/11/2026 (pedido do usuário: ícone de moeda): pixel art `assets/ui/icons/MoedaFontana.png` (24x24 ampliada 16x, `tools/paint_coin_icon.py`), enviada com o OK do usuário: `Image` = rbxassetid://115473405909500 (pré-carregada; o ⛲ continua nos textos).
- 💎 **Chuva de Diamantes** (14/11/2026, pedido do usuário; Prismático e 1B moedas desde 18/11/2026; antes Mítico, era Lendário): enche 15% do máximo de diamantes (era 35% até 07/12/2026) (`Diamonds.max`, com as estrelas) de TODOS os brainrots (time, pedestais, academia, mochila), até o máximo; efeito `DiamondRefill` no `ShopService`. Com todos cheios, recusa sem gastar. "+N 💎" flutuando só nos do time.

#### Tônico e Elixir consertados (13/11/2026)
- O usuário usou o Tônico e o brainrot veio com tetos 26/21/41: o item somava 8% DO TETO só no talento atual (+2) e não mexia no teto. Agora o TETO e o ATUAL de cada stat sobem 8 pontos (Elixir 14) por cima do sorteio normal, até 100 (`EggService:Grant`).
- 13/11/2026 (pedido do usuário): Tônico/Elixir guardado aparece no canto de buffs com o ícone do usuário (`assets/ui/buffs/TalentBoost.png`, `rbxassetid://117025423764396`; `LuckConfig.Kinds.EggTalent`, "+8"/"+14", sem prazo). O `ShopService` põe (`LuckService:SetPermanent`, fonte `Shop:EggTalent`, e de novo ao entrar no jogo) e o `EggService` tira quando o ovo abre.
- Sorte de caixa: o ícone vai ser o trevo da Sorte de ovo em azul escuro (`tools/recolor_png.py`, `assets/ui/buffs/CrateLuck.png`), subido com o OK do usuário: `rbxassetid://102298785409499`.

- **Cogumelo Gigante** 🍄 (15/11/2026, pedido do usuário): Prismático, 1B moedas desde 18/11/2026. Texto: "Seu brainrot do próximo ovo que você abrir será maior". De verdade: +40 a 90 de tamanho (ver [Tamanho](brainrots.md)), sorteado quando o ovo abre (`EggService:Grant`, dado `NextEggSizeBoost`); um ativo por vez; ícone no canto de buffs sem número até abrir.

### Loja de Caixas

Criada em 13/11/2026, a pedido do usuário: a construção "🛒 LOJA" da praça virou uma loja de verdade, que funciona igual à Máquina de Vendas e vende caixas de [Artefatos](combate.md).

#### Onde fica
- Construção `Map/Shops/GeneralShop` (já existia no mapa, só de enfeite). Na frente do balcão, na rua, o tapete invisível **`ShopPad`** (7,4 × 0,2 × 7,4 em (38,9; 0,62; 198,9), topo em 0,72, acima do chão mais alto ali, 0,65, para o disco não piscar). Posto pelo MCP: precisa de **Ctrl+S** no Studio para ir para `map/`.
- O `ShopService` marca o tapete com `AreaRing` (círculo de luz dourado, `CRATE_RING_COLOR`) e o atributo `Area = "CrateShop"`. Entrar no círculo abre a tela, sair fecha (igual à máquina).

#### Lojas no código (13/11/2026)
- `ShopConfig.Shops` = `Vending` (a máquina, com os campos de sempre do `ShopConfig`) e `Crates`. Cada loja: `Title`, `Icon`, `Area` (atributo do tapete), `Pad` (caminho no Map), `PurchasesField` (`ShopPurchases` / `CratePurchases`), rodada, semente, chances do dado, garantidos e itens. `ShopConfig.get`/`ids` olham todas as lojas; `ShopConfig.shopOf(item)` diz de qual loja é.
- `ShopRules.rotation/stock/left/nextRotationAt` recebem a loja (sem ela, a máquina, que também marca a rodada dos ovos do campo).
- `ShopService`: um `BuyShopItem` para as duas (confere a distância do tapete da loja do item). O que se compra vai para a mochila, aba Itens.
- `ShopController`: uma janela por loja (`PlayerGui.Shop` e `PlayerGui.CrateShop`; atalho `:SetAttribute("Open", true)`). A janela cresce pelo número de itens (até 5 por linha, sem rolar), a mesma conta da máquina: as 5 caixas cabem numa linha. Nos cartões das caixas, as chances em cores no lugar do texto.

#### Caixas
| Caixa | Raridade | Preço | Chances |
|---|---|---|---|
| Caixa de Madeira | Comum | 250.000 💰 | Comum 83% · Incomum 15% · Rara 2% |
| Caixa de Ferro | Incomum | 5.000.000 💰 | Comum 30% · Incomum 58% · Rara 10% · Épica 2% |
| Caixa Dourada | Rara | 40.000.000 💰 | Incomum 30% · Rara 40% · Épica 21% · Lendária 9% |
| Caixa Épica | Épica | 300.000.000 💰 | Incomum 10% · Rara 30% · Épica 40% · Lendária 15% · Mítica 5% |
| Caixa Lendária | Lendária | 1.000.000.000 💰 | Rara 10% · Épica 38% · Lendária 40% · Mítica 10% · Prismática 2% |

Preços de 20/11/2026 (pedido do usuário). As chances da tabela podem estar velhas: valem as do `ShopConfig`.

- As chances em negrito no pedido do usuário; a que ele não disse ficou com o resto (Madeira Incomum, Ferro Comum, Dourada Incomum, Épica Incomum). 13/11/2026 (pedido do usuário): +2% Rara na Madeira, +2% Épica no Ferro, +2% Lendária na Dourada, Épica com Lendária 8% e Mítica 2%; tirado do Comum na Madeira e do Incomum nas outras. Preços do usuário (13/11/2026; no começo eram 5K/25K/100K/400K, escolhidos pelo Claude), em `ShopConfig` (`crate(...)`). 14/11/2026 (pedido do usuário): Dourada sem Comum e Incomum 30%, os 23% que sobraram para Épica e Lendária na proporção de antes (5:2 → 21% e 9%); Épica 10/30/40/15/5.
- Caixa Lendária (14/11/2026, pedido do usuário): chances dele; preço 50M (5x a Épica, escolha do Claude). Aparece em 20% das rodadas (`StockChance.Legendary`). Desenho do usuário em `assets/ui/crates/CrateLegendary.png` (original `original/caixa_lendaria.webp`); enviada em 14/11/2026: 100777946722142 (`CRATE_IMAGES`).
- Estoque: as MESMAS regras da máquina, iguais em tudo (13/11/2026, pedido do usuário: "global e equalizado"); troca junto com ela a cada 6 min, semente 9173. Madeira e Ferro sempre à venda; a **Dourada aparece em 60%** das rodadas; a Épica em 35%.
- Desenhos do usuário (uma imagem com as 4), recortados pelo navegador do app (WebP com transparência: canvas → PNG) em `assets/ui/crates/<Id>.png` (512, fundo transparente; original em `assets/ui/crates/original/`). Enviadas em 13/11/2026 (`CRATE_IMAGES` no `ShopConfig`): Madeira 140111789212100, Ferro 138242073127668, Dourada 86312125844454, Épica 93033231157519. Aparecem na loja, na mochila, na roleta e são pré-carregadas (`ImagePreloadController`).

#### Abrir (roleta)
- Na mochila, aba Itens, o botão da caixa diz **"Abrir"**. `UseShopItem`: o servidor sorteia a raridade pelos pesos (`Effect.Odds`) e um artefato dela (`ArtifactConfig.List`), tira a caixa, dá o artefato (`ArtifactService:Give`) e devolve `{ Crate = { Item, Rarity, Artifact } }`.
- `Client/Controllers/CrateRollController` (só mostra): a caixa e o nome em cima; uma faixa horizontal de 56 quadrados (cor chapada da raridade com degradê leve, o nome dela e um losango claro no lugar do desenho), sorteados pelos pesos da caixa, com o quadrado 48 = a raridade que saiu. A faixa corre 6 s e vai freando (quártica) até ele parar embaixo do risco dourado do meio, num ponto sorteado dele (não sempre no centro). O risco dá um tranco a cada quadrado que passa; as pontas da faixa somem em sombra. "Pular" vai direto para o fim; clicar ou tocar em qualquer lugar da tela também (13/11/2026). O vencedor cresce com borda branca e os outros apagam (0,8 s).
- Prêmio (tela própria): raios girando atrás na cor da raridade, cartão com borda da raridade entrando com um pulo, faíscas, "NOVO ARTEFATO!", o artefato em 2x (`ArtifactSlot`, pixel inteiro), nome e raridade na cor dela, o que faz e "Aperte qualquer tecla para continuar" piscando (no celular "Toque na tela para continuar"; desde 13/11/2026 no lugar do botão "Pegar!": qualquer tecla, clique, toque ou botão do controle fecha, depois de 0,6 s). Lendário para cima: clarão branco na tela.
- Referência: vídeo do usuário de abertura de caixa de outro jogo (faixa horizontal que freia embaixo de um risco); o visual é nosso.
- Sem som (falta um som de tique; todo som novo vai no `SoundGroup` "Sounds").
- **Abrir x5** (16/11/2026, pedido do usuário): com 5 ou mais da mesma caixa, o cartão da mochila mostra "Abrir x5" embaixo do "Abrir" (quantidade no canto de cima à direita do cartão). `UseShopItem(id, ShopConfig.CrateMultiOpen)` sorteia as 5 antes de gastar e devolve `{ Crates = lista }`; `CrateRollController:PlayMany` toca 5 roletas uma em cima da outra, 45% menores (`MULTI_STRIP_SCALE`), correndo e freando juntas (o "Pular" e o clique pulam todas), e depois mostra os 5 prêmios juntos (3 em cima, 2 embaixo, `MULTI_SPOTS`/`MULTI_SCALE`), com o fundo escuro, faíscas e raios na cor de cada raridade. Cada conjunto de raios fica no seu ZIndex (1 a 5) e todos os cartões acima deles (10+), sem dois brilhos no mesmo plano.
- Roleta (13/11/2026, pedido do usuário): o quadrado ganhador sai da faixa (que recorta) para a moldura dela e cresce a partir do meio, por cima da moldura; o risco amarelo continua na frente (`CrateRollController`, `landed`).

#### Sorte de caixa (13/11/2026)
- Chance abaixo de 1% aparece como "?" nos textos das caixas (15/11/2026, `Format.chance`).
- **Todas as raridades em toda caixa** (15/11/2026, pedido do usuário; igual aos ovos do campo): as que faltam acima da melhor ganham 0,4/0,15/0,04/0,01% (`EggConfig.TinyRarities`), pagas pela maior fatia (`ShopConfig` `withTinyRarities`). Madeira: Épico 0,4%, Lendário 0,15%, Mítico 0,04%, Prismático 0,01% (Comum 82,4%); Ferro: Lendário 0,4%, Mítico 0,15%, Prismático 0,04% (Incomum 57,4%); Dourada: Mítico 0,4%, Prismático 0,15% (Raro 39,45%); Épica: Prismático 0,4% (Épico 39,6%); Lendária já tinha todas.
- A roleta sorteia a raridade com a Sorte de caixa do jogador (`LuckService:GetLuck(player, "Crate")`), pela mesma regra da Sorte de ovo (`EggOdds.fromWeights`; desde 15/11/2026 cada raridade multiplicada pelo peso `LuckConfig.RarityWeights`, e desde 16/12/2026 aos poucos até a Sorte máxima de caixa, `LuckConfig.FullLuck.Crate` +180%; depois volta a 100%). Fontes: Moeda da Fontana e Ferradura Dourada da Máquina de Vendas. O texto das chances no cartão da caixa continua sem a Sorte.

- **Vale nos baús também** (26/11/2026, pedido do usuário): a raridade de cada item do baú (Madeira/Dourado/Premium) passa pela mesma Sorte (`ShopService` `rollChestItem`, `EggOdds.fromWeights`). Nome do buff "Sorte de caixa e baú"; Moeda da Fontana e Ferradura Dourada dizem "caixa e baú". O detalhe do baú na mochila mostra as chances com a Sorte e a linha "📦 +X%" (`ShopConfig.chestOddsLines(item, shares)`); o Correio mostra sem.
- Mochila (13/11/2026, pedido do usuário): na aba Itens, a caixa escolhida mostra "📦 +X% de Sorte de caixa" e as chances já com a Sorte (atributo `CrateLuck` do Player, publicado pelo `LuckService`; mesma conta do servidor, `EggOdds.fromWeights`). Sem Sorte, o texto de sempre.

- 14/11/2026: tirada a linha "Chance de vir mais um" das duas lojas; placa flutuante "📦 Loja de Caixas" (cópia da da Máquina de Vendas, SignAnchor salvo no mapa em Map/Shops/GeneralShop).
- 23/11/2026: o SignAnchor tinha sumido do mapa; a placa agora é feita pelo cliente (`ShopController` `watchSigns` + `Client/UI/ShopSign`), "📦 Loja de Caixas" / "Caixas novas a cada 6 min", `ShopConfig.Sign.Height` acima do `ShopPad`. Tamanho e distância iguais aos da Máquina de Vendas.
- Detalhe da caixa na mochila igual ao do ovo (15/11/2026, pedido do usuário): uma linha por raridade com o nome na cor dela e a chance (com a Sorte de caixa), a linha da Sorte e "Sai um artefato da raridade sorteada" (`InventoryController` `renderItemDetail`).

### Loja de Cosméticos

Criada em 16/12/2026, a pedido do usuário, no lugar da barraca LANCHES da praça. Vende **trilhas** (rastro atrás do personagem) e **auras** (efeito em volta do corpo), caras de propósito: é um jeito de gastar 💎.

#### Como funciona
- Entrar no círculo abre a janela e sair fecha, com tudo da Máquina de Vendas: som, seus brainrots somem, texto no peito, placa flutuante, imune a tacada.
- Comprou = para sempre e já equipa. Uma trilha e uma aura por vez. Ficam no [Rebirth](terreno.md).
- **Provar**: o efeito aparece 10 s no seu personagem, só na sua tela; a janela sai da frente por 5 s e volta se você ainda estiver no círculo.

| Trilha | Preço 💎 | Aura | Preço 💎 |
|---|---|---|---|
| Nuvem | 10K | Faíscas | 10K |
| Rastro do Amor (novo) | 15K | | |
| Elétrico | 40K | Purpurina | 40K |
| Sakura (novo) | 60K | Sakura (nova) | 60K |
| Fogo | 150K | Turbilhão | 150K |
| Rastro Sombrio (novo) | 250K | Fogo (nova) | 250K |
| Dourado | 500K | Super Guerreiro | 500K |
| Rastro de Gelo (novo) | 750K | Nevasca (nova) | 750K |
| Galáctico | 2M | Guerreiro Lendário | 2M |
| | | Fogo Negro | 2M |
| | | Tempestade (nova) | 3M |
| Arco-íris | 7,5M | Senhor do Tempo | 3,5M |
| Quebra Temporal | 12M | | |
| Prismático | 25M | Galáxia | 7,5M |
| | | Constelação (nova) | 9M |
| | | Aura Máxima | 25M |

#### Visual em camadas
Refeito em 16/12/2026: o usuário achou a 1ª versão fraca, transparente e "unidimensional" (Arco-íris e Prismático quase iguais) e mandou referências.
- Trilha = fita larga com textura própria + fios girando em volta do corpo (viram espiral ao correr) + partículas. O Arco-íris tem sete faixas lado a lado; o Prismático é uma fita de cristal que troca de cor com três espirais.
- Auras de chama (Fogo Negro até 18/12/2026; a Super Guerreiro até 17/12/2026) eram dezenas de **mechas soltas** (`flameSet`, apagado em 18/12/2026): nascem na casca de um cilindro em volta do corpo, em três andares (abre no pé, sobe na cintura, fecha em cima da cabeça). O meio fica vazio e, correndo, a chama deita só um pouquinho (`Lean` 0,18; o usuário não quer "inércia": sobe reta e anda com o personagem; a `Acceleration` de partícula presa na peça conta no eixo da peça, não do mundo). A 1ª versão era uma imagem só do corpo inteiro: o usuário achou "um gif colado", espetada para fora e em bloco.
- **Fogo Negro** (17/12/2026, pedido do usuário): chão igual ao da Super Guerreiro (`energyGround` + `energyBurst`, velocidade 2), em roxo; saíram os riscos grossos e compridos do `ground`.
- **Super Guerreiro** (17/12/2026, pedido do usuário): chão igual ao do Guerreiro Lendário, em dourado e 2x mais rápido (`energyGround` + `energyBurst`, usados pelas duas), e chama refeita com labaredas de lugar marcado (`crown` com a textura `Wisp`, sem subir imagem), rápida e transparente (`LEGEND_SHEER`, a mesma da verde). Só acelerar o `flameSet` antigo ficou horrível: labareda deitada que gira e pontas para baixo. Raios continuam azuis, um pouco mais transparentes. Chama 0,7 stud mais alta: a base fina fica acima do chão, que antes cortava as labaredas na parte larga. **Chama em volume** (mesmo dia, TESTE: de cima a coroa plana ficava chata): `volume`/`tongue` = três rodas de labaredas em volta do corpo, altas atrás e baixas na frente, abertas para fora (a de baixo é uma saia contínua em `Tube` de 28 pontos: labaredas separadas pareciam pétalas de flor); `Petals` com `Turn`/`Depth` e `Upright` no `CosmeticFx`, e `ZOffset` 0, porque empurrar para longe da câmera faz a chama entrar no chão vista de cima. Em volume ela voltou a descer 0,7 stud (pedido do usuário) e ficou 20% mais estreita em volta do corpo, com a mesma altura; o topo afina um pouco mais. Aprovada e levada para o Guerreiro Lendário no mesmo dia. Ajuste final das duas: 0,5 stud mais baixas e labaredas mais transparentes, medido na tela (verde 10% com `LEGEND_SHEER` 0,69, dourada 30% com `SAIYAN_SHEER` 0,83).
- **Guerreiro Lendário** (`AuraLegendary`, 17/12/2026, pedido do usuário com referências da aura do Broly; mesmo preço da Fogo Negro): verde-limão, pontuda e elétrica, para não parecer uma Super Guerreiro verde.
  - **Coroa de pétalas** (desenho do usuário): 13 labaredas com lugar marcado (`crown`/`petal` no `CosmeticConfig`, camada `Petals` + `Back` do `CosmeticFx`), cada uma posta pela PONTA dela: a do meio, e dos dois lados quase em pé, diagonal alta, diagonal baixa, duas que fecham o vão até o chão (pedido do usuário: estava vazio ali) e a deitada no chão. Pontas separadas com vales entre elas. Cada pétala se refaz no mesmo lugar (curva, tamanho e desenho sorteados), então a silhueta fica e a chama não para.
  - **Em volume** desde o mesmo dia (pedido do usuário, estilo da Super Guerreiro): as mesmas pontas da coroa em volta do corpo (`volume`/`tongue` com a textura `Petal`) e saia contínua de labaredas largas no círculo inteiro (com as lâminas finas `Blade` a frente parecia grama; a `Blade` ficou sem uso).
  - **No jogo ficava borrada, sem pontas** (print do usuário, 17/12/2026; a prévia fora do Studio não mostrava): o ParticleEmitter mistura dois quadros da folha (`FlipbookBlendFrames`, ligado por padrão) e os desenhos da `Petal` são espelhados; e o Roblox mistura transparência em luz linear, onde o claro vence o escuro (miolo e halo lavavam o verde). Agora `Flip.Sharp` (sem mistura), pontas com `Light` 0 e `Brightness` 1 (`LEGEND_SHEER` 0,6), halo quase sem força e `Glow` 0,4 (a luz pintava a grama da cor da aura). Textura com quadros diferentes entre si = usar `Sharp`. Super Guerreiro com o mesmo ajuste no mesmo dia (`SAIYAN_SHEER` 0,72, cores mais amarelas e `Brightness` 1,7: sem a luz somada o dourado virava laranja queimado). Depois (print do usuário: monocromática e opaca): cada camada com o seu tom (altas e saia de fora âmbar claro, meio dourado, saia de dentro amarelo, miolo quase branco) e as duas auras com uns 27% a menos de cobertura (`LEGEND_SHEER` 0,76, `SAIYAN_SHEER` 0,84). Agulhas que sobem da Super Guerreiro: 2x mais rápidas, uns 30% mais finas e no mundo (`Locked = false`). Depois, 40% do comprimento com a mesma largura (o `Squash` do Roblox afina e também estica). Os raios azuis do corpo também no mundo.
  - Não serviu: lâminas sorteadas em roda (as da frente e de trás apontavam para cima e para baixo), todas mirando uma ponta só (virou um triângulo, "geométrico demais") e lâmina que nasce deitada e se endireita com a `Accel` (feio e rápido demais). Regra: **a chama nasce já no ângulo em que sobe e nunca gira** (`Tube.Rise`, sem `Accel`).
  - Transparência (pedidos do usuário no mesmo dia: 20%, depois mais 20%): `LEGEND_SHEER` 0,69 só na chama e no clarão (`sheer`); raios 30% transparentes e 40% mais raros (opacos e muitos, o usuário não gostou).
  - 50% mais rápida desde o mesmo dia (pedido do usuário; `LEGEND_SPEED`, pelo `faster`: tudo menos o clarão).
  - Mais: enchimento baixo de lâminas colado no corpo, raios grossos de desenho (`LegendBolts`, branco com contorno verde) na frente das chamas e atrás do corpo, clarão, fiozinhos brancos, agulhas subindo, sopro de riscos finos (até 12 studs) e poeira do chão em 360° (só para os lados viravam listras vistos de cima; riscos grossos e sopro de 19 studs chamavam atenção demais, tirados), eletricidade correndo pelo chão e poucas brasas de energia subindo, 70% transparentes (pedido do usuário).
  - Agulhas que sobem: 2x mais rápidas, metade do comprimento e metade da quantidade (17/12/2026, pedido do usuário).
  - Raios do corpo, poeira do chão e agulhas que sobem ficam **no mundo** (`Locked = false`, 17/12/2026, pedido do usuário): correndo, ficam para trás onde nasceram. Chama, clarão, brasas e a eletricidade e o sopro do chão continuam andando com o corpo.
  - Texturas `Petal`, `Blade` (folhas 2x2) e `LegendBolts` (4x4), já coloridas. Subidas com o OK do usuário em 17/12/2026 (ids em `CosmeticConfig.Textures`). Falta o teste no jogo. Visual acertado numa prévia em WebGL fora do Studio (mesma conta do `CosmeticFx`).
- **Purpurina** (17/12/2026, pedido do usuário): metade dos brilhos anda com o corpo e metade fica no mundo, para trás correndo (`glitterStars`). Entraram três laços rosa subindo, purpurina fina caindo, poeira rosa e anéis rosa e dourados que abrem do pé e somem (o sopro de riscos não combinou, pedido do usuário; sem raios, é a aura delicada). Anéis e luz rosa iguais.
- **Aura Máxima** (referência "MAX AURA" do usuário) = explosão que sai de um disco ATRÁS do corpo, sempre do lado oposto à câmera (`Back`), com as cores do centro para fora: roxo, azul, ciano, verde, amarelo, laranja, vermelho. Nada passa na frente do personagem. 50% mais rápida desde 16/12/2026 (pedido do usuário; `MAX_SPEED`): `faster` acelera a camada sem mudar o tamanho (vive menos, nasce mais) e solta 15% a mais na explosão para não abrir buraco.
  - **Refeita em 17/12/2026** (pedido do usuário: "over the board"): explosão com metade da largura (`shrunk(0.5)`); raios soltos no mundo; chão = o sopro fino das outras auras (`energyBurst`) em três cores, no lugar dos riscos e do sopro antigos (`ground` apagado). Camadas novas: fitas arco-íris subindo, cometas girando nos dois sentidos, dois anéis de pé atrás do corpo, círculo girando no chão e ondas de choque. Quase tudo com `Cycle` (troca de cor sem parar). A 1ª versão tinha pontas nítidas, coroa de chamas em volta do corpo: o usuário achou "spikada" demais e saíram no mesmo dia. Em volta do corpo é luz colorida macia + mechas que se desmancham na ponta; spike só no chão: o sopro de riscos e a saia de chamas pontudas em volta do pé (esta saiu por engano e voltou no mesmo dia, ele gostou).
  - **Mais exagerada** (17/12/2026, pedido do usuário): explosão 20% maior (`shrunk(0.6)`); disparos (`maxShots`, campo novo `Shots` no `CosmeticFx`: ponto e hora sorteados, a cada 0,08 a 0,32 s um pedaço com luz e faíscas voa bem mais longe); faixas com o arco-íris inteiro, galáxia girando atrás do corpo e ondas de energia de pé que abrem e somem. **Só os raios (e o contraste da linha de baixo) ficam no mundo** (também os do chão; nascem até 40% mais longe do corpo), todo o resto anda com o corpo; tudo em volta do corpo 15% mais largo (a explosão cresceu mais 30% depois: `shrunk(0.9)`).
  - **Contraste** (17/12/2026, pedido do usuário: "infinidade de coisas ao mesmo tempo", com cores que destoem): `maxContrast` = mini círculos mágicos dourados que abrem no ar até 6 studs do corpo e pó de ouro, os dois soltos no mundo (o confete de quadradinhos saiu no mesmo dia: "muito feio"); com o corpo, coroa de cometas dourados em cima da cabeça e galáxia deitada embaixo do pé. A aura em si continua presa no jogador.
  - **Spikada de novo** (17/12/2026, pedido do usuário): depois de testar a macia, voltaram as pontas nítidas (`SHARP_FLIP`), a coroa de chamas (`rainbowCrown`) e saiu a luz macia; explosão em `shrunk(0.75)`, o mesmo alcance visível da macia; vale por cima do que está escrito acima. Testado e tirado: fogo rosa e preto contornando o corpo (formato e cores estranhos).
- Chão: `ground` = riscos e poeira saindo do pé, `burst` = sopro que abre. **Velocidade sempre igual** (sem `Drag`). Tudo que é desenho deitado ou redondo é `Floors` (Beam girado pela hora): em partícula o giro acelerava e parava sozinho.
- **Camada em roda do corpo** (`Tube`) = `Points` pontos em círculo, cada um com o seu emissor e a sua fatia da `Rate`. O formato Cylinder do ParticleEmitter foi medido e não serve: cospe para poucos lados, aos montinhos (era o chão que "parava e disparava"). A `Acceleration` conta no eixo do ponto, então é virada para cada um.
- `Floors` com `Back` = o desenho fica de pé atrás do corpo, virado para a câmera (a galáxia das costas). `halo` pequeno e para cima: encostando no chão, o chão corta ele numa linha reta.
- Faíscas = riscos curtos e rápidos que saltam do corpo para os lados e apagam antes de cair (pedido do usuário: estavam compridas, lentas e caíam demais; 50% mais rápidas, metade da vida), com estalos de luz; sem círculo (o usuário achou feio).
- Turbilhão = redemoinho de vento (refeito em 17/12/2026, referências do vento do Yasuo; antes era uma mola de fitas iguais que fechava em ponta e o usuário achou pouco vento, vazio): `Swirls`, feitas de Beams emendados (andam junto com o personagem; um Trail ficaria para trás), em quatro camadas (`gust`):
  - lâminas de vento: curtas (3/4 de volta), sobem em DIAGONAL num funil que abre para cima (`Radius` → `RadiusTop`, `Drop` 2,2: com pouca queda parecia anéis empilhados), em pé na parede do funil (`Wall`), cabeça grossa e 25% transparente e cauda comprida sumindo (`Taper`, `Tail`); cor da cabeça para a cauda (`Colors`); cada fita com raio, largura e começo sorteados de novo a cada vez que nasce (`Jitter`), sem ficar mecânico;
  - fios brancos finos, mais rápidos e mais por fora (viram para a câmera);
  - véu largo de ar bem transparente (deixa cheio sem esconder o corpo);
  - rajadas no chão que abrem em espiral a partir do pé (`Grow`).
  - Partículas: só poeira no pé, que sai de lado e faz a curva no sentido do giro (`Tube` com `Tangent` + `Pull` = puxão para o meio; velocidade² ÷ raio = volta redonda, menos = abre em espiral). Sem os raios espetados para fora (pareciam energia, não vento).
  - **Nada de risco de partícula reto** (17/12/2026, o usuário achou "pedaços retos e duros, sem curvatura" horríveis): partícula é sempre um desenho reto, mesmo fazendo a curva; vento é só com as fitas curvas.
  - Cor: azul clarinho quase branco (pedido do usuário no mesmo dia; era verde).
  - Transparência (17/12/2026, pedido do usuário: "15% mais transparente" depois das fitas 25%): todas as camadas perderam 15% da opacidade (cabeça das lâminas 0,36, véu 0,68, fios 0,15, chão 0,24, poeira e brilhos também).
  - Prévia sem o Studio: página de canvas com a mesma conta do `placeSwirl` (forma e movimento; foi assim que a inclinação foi escolhida).
- Relógio, 17/12/2026 (pedido do usuário: de longe a silhueta sumia): branco puro e mais brilhante (`Board.Brightness`), três aros lisos e grossos e mostrador leitoso desenhados por baixo (`Discs`, sem textura), traço repetido por cima (`Copies`), ponteiros mais largos (`Wide`) e menos névoa na frente. Sem imagem nova. Depois, a pedido dele: menos bloom (`Brightness` 1,8 → 1,15) e os aros lisos e o leitoso saíram de cima dos quadradinhos da borda, que ficam vazados. Testados e recusados: borda sem quadradinhos e quadradinhos grandes ("perdeu a classe"); o desenho fica o original.
- Relógio (antes): branco levemente amarelo, traço cheio (névoa e brilho na pintura é que deixavam borrado), nas costas e acima do chão, sem nada no chão. Não vira para a câmera (pedido do usuário): é um `Board`, placas com `SurfaceGui` em distâncias diferentes (aro, mostrador e ponteiros), com luz, fumaça e brilhos em volta que viram. "Senhor do Tempo" (relógio) entrou por causa de uma referência. Desde 17/12/2026 (pedido do usuário: "divino", clean e branco, minimalista) sem os riscos retos que subiam: camada `Numerals` = números romanos (I a XII) em Josefin Sans Regular (Thin ficou fino demais) saem de dentro do corpo (nunca na frente do rosto), voam para fora rápido e freiam forte (`Ease` 6), crescem enquanto saem, boiam um pouco e somem, um a cada 0,45–0,9 s, até 6 juntos (a 1ª versão só subia em volta do corpo) (`CosmeticFx` `addNumerals`/`placeNumerals`, BillboardGui com atributo `KeepFont`, que o `HudStyleController` deixa fora da Fredoka).
- Nada fica na frente do corpo a ponto de esconder o personagem (`ZOffset` negativo).
- Luz somada (`LightEmission` 1) some no céu claro do jogo: o corpo do efeito usa de 0 a 0,5.
- A trilha só aparece andando. Comprimento = velocidade × tempo de vida: quem corre mais tem a trilha maior. 35% mais curtas desde 16/12/2026 (pedido do usuário; `CosmeticConfig.TrailLife`, vale para todas).

#### Fitas que rolam (21/12/2026)
Pedido do usuário: quase toda trilha tinha uma "bandeira" 100% estática seguindo o player; a textura tem que rolar, em todas.
- Toda fita larga (`ribbon`, `Roll = true`) é um `Trail` com `TextureMode` **Static**: marca no ar exatamente por onde o corpo passou e some. A textura fica solta do corpo: para quem corre, ela rola para trás na velocidade da corrida (uns 40 studs/s, o dobro da versão anterior; quem corre mais vê mais rápido). Mesma imagem, cor, largura e comprimento de sempre, sem upload.
- **Já tentado e recusado pelo usuário no mesmo dia, não voltar**: (1) vários `Beam` emendados no caminho (dava para ver a separação dos pedaços); (2) um `Beam` só em curva ("virou um objeto colado", feio no pulo duplo). A trilha tem que ser a de verdade, a que fica no ar.
- **Só a textura mexe**: a fita não sai do quadril, que sobe, desce e torce a cada passo. Sai de um ponto firme (`steadyFrame` no `CosmeticFx`: raiz do personagem + distância do tronco seguida devagar), posto a cada quadro pelo `rollTrails`.
- **Rastro de Fogo**: a saída da fita anda para os lados e para cima por um ruído (`FIRE_WAVE`: `Side`, `Up`, `Speed`), então o rastro fica serpenteado no ar, e a largura mexe na fita inteira (`Width`). Os quadros trocam em ordem, no lugar do `Jitter`.
- Teleporte (mais de 25 studs num quadro) recomeça a fita em vez de riscar o mapa.
- Presos no corpo como antes: a fita dos raios do Elétrico (`Roll = false`, já muda sozinha e o usuário gosta) e os fios em espiral (`strand`, já giram).
- **O desenho anda sozinho** (22/12/2026, pedido do usuário: a fita ficou do jeito que ele queria, mas solta no ar a textura parecia fixa; "só fazer a textura rolar"). `Scroll` = voltas do desenho por segundo, do corpo para a ponta; velocidade de todas em `SCROLL_SPEED` (`CosmeticConfig`, 3). Formato, cor, tamanho e jeito de seguir iguais.
	- `Trail` não tem velocidade de textura, e nenhum ajuste rola uma fita que já existe (medido no Studio: no Static cada pedaço guarda para sempre o desenho com que nasceu, mudar o `TextureLength` depois não mexe nele, ao contrário do que diz a documentação; Wrap e Stretch contam a partir do corpo = "bandeira").
	- Por isso cada fita tem 20 cópias (`SCROLL_LANES`) nos mesmos Attachments, cada uma nascida com o desenho 1/20 mais para trás, e só uma aparece por vez: trocar em ordem, uma por quadro, faz o desenho andar. O atraso vem da "arrancada" (`stepRunup`): 5 quadros com largura zero em que cada cópia tem outro `TextureLength`.
	- Escondida = `WidthScale` 0 (continua marcando o caminho). Cor, largura, brilho e imagem passam de uma cópia para a outra na troca.
	- Fita vazia zera a conta: janela minimizada = todas recomeçam ao voltar (`WindowFocused`).
	- Desempenho: fita que começa a mais de 120 studs da câmera (60 no gráfico Baixo) liga uma cópia só e não rola.
	- Conferido no Studio em modo de edição (corrida de 25 s, parada curta, as 12 trilhas sem erro). Falta o teste do usuário jogando.

#### Rastro Elétrico (trilha)
17/12/2026, pedido do usuário: a fita com a imagem de raio era parada e parecia "uma bandeira que anda te seguindo por trás"; raio tem que ficar mudando.
- Por quê: a fita é um `Trail` com `TextureMode` Wrap, que prende a imagem atrás do corpo e anda junto. A imagem não muda nunca.
- O visual continua o MESMO (fita de energia azul + fita do raio + estalinhos): **só a imagem da fita do raio troca** 14 vezes por segundo entre 8 desenhos do mesmo estilo (`TrailBolt` + `TrailBolt2..8` do `paint_cosmetic_fx.py`, sorteado, nunca o mesmo duas vezes), e o brilho pisca de 80% a 120% a cada troca. Camada `Trails` com `Frames`/`Fps`/`Flicker`, trocada pelo `CosmeticFx` (`flipTrail` dentro do `orbit`).
- Tentativa que NÃO serve (mesmo dia): trocar tudo por raios feitos de Beams pelo caminho. O usuário achou que estragou: "aquela parte fixa do efeito elétrico era bonita, só queria que os raios se movessem". Mudar o movimento sem mudar o desenho.
- Os 7 desenhos novos foram subidos com o OK do usuário (17/12/2026): ids `TrailBolt2..8` em `CosmeticConfig.Textures` (assim o `ImagePreloadController` baixa antes e a 1ª troca não mostra a fita vazia), lista `TRAIL_BOLT_FRAMES`.
- Mais errático (pedido do usuário no mesmo dia): a cada troca os raios também saem um pouco do lugar (`Jitter`): o desenho escorrega ±20% ao longo da fita (`TextureLength`), a largura muda ±35% em 6 pontos sorteados ao longo dela (vale na fita inteira na hora, porque a largura conta pela idade de cada pedaço) e o ponto de saída da fita pula até 1,4 stud para o lado e 0,9 para cima/baixo (`Shift`, só o pedaço novo: a fita do raio sai da azul em zigue-zague). 1ª versão (±12%, ±18%, 0,3 stud) o usuário não sentiu: "os raios tão bem colados no rastro azul"; no mesmo teste as 7 imagens novas ainda estavam sendo processadas pelo Roblox ("No asset content representation found") e não trocavam; minutos depois carregaram. A fita de energia por baixo não mexe.
- Pré-carga (pedido do usuário: na 1ª corrida os desenhos ainda não tinham chegado e ficava feio): a fita só troca para um desenho que já baixou (`readyFrames`, `PreloadAsync` por desenho ao montar a fita), e cada desenho fica sendo desenhado desde a montagem num fiozinho `Beam` de 0,05 stud com Transparency 0,98 dentro do corpo (`CosmeticWarm`), para a placa de vídeo já ter a imagem. Falta o teste do usuário.

#### Quebra Temporal (trilha)
Criada em 17/12/2026, a pedido do usuário, com referências do "voltar no tempo" do Ekko (LoL): silhuetas azuis com glitch.
- A cada **3,2 studs andados** fica para trás uma **cópia azul do corpo PARADA na pose daquela hora**, no máximo **6** ao mesmo tempo (a 7ª apaga a mais velha; eram 2,5 studs e 4 até o pedido do usuário no mesmo dia). A pose nunca mexe; só os efeitos em volta.
- Cópia = as peças do corpo, acessórios e o que está na mão copiados em Neon azul (sem juntas, roupa, rosto nem textura). A mais nova inteira, as de trás cada vez mais fracas; parado, somem em ~1,6 s (correndo cada uma vive ~0,9 s até a 7ª apagar ela, então o tempo só começa a apagar em 0,9 s); perto da câmera somem (correndo, a câmera atravessa elas). Roupa em camadas fica de fora (sairia torta).
- Glitch: bordas vermelha e azul (mais duas cópias só do corpo) tremendo para os lados e às vezes pulando longe; piscadas; uma tela de frente para quem olha com rasgos na horizontal, quadrados vazados, pontinhos e lascas. Piscada branca ao nascer.
- Mais: fita azul fina com fios vermelho e azul dos lados e pedacinhos quadrados (textura `SquareParticle` que já vem no Roblox, sem upload).
- Gráfico Baixo: sem as bordas e com metade dos enfeites.
- **Desempenho** (17/12/2026, o usuário viu o FPS cair de 120 para 50 andando; medido no Play): o que pesava NÃO era desenhar as cópias, era (1) trocar peça entre Transparency 1 (fora do desenho) e visível, a cada cópia nova, sumiço e bordas ligando (20 trocas por quadro = +8 ms) e (2) mover peça de muito longe para perto (+5 ms). Agora peça sumida fica em 0,99 no lugar onde estava (`GHOST_HIDDEN`), nunca 1, nunca guardada longe; mudar transparência entre 0,99 e visível e mover perto é quase de graça. Também: transparência em 8 degraus (`PaintSteps`), sem piscar as peças, bordas só nas 3 mais novas (`Fringe.Newest`), tela do glitch só nas 4 mais novas a 30 Hz (`Glitch.Hz`). Resultado medido: de +8–13 ms para ~0,3 ms por quadro.
- Código: camada `Clones` do `Look` (`CosmeticConfig`), feita pelo `CosmeticFx` (`stepClones` dentro do `orbit`). As cópias ficam num estoque reaproveitado em `Workspace.CosmeticGhosts` (só na tela): nascer = mover as peças; só copia de novo quando o corpo troca de peças. Testado no modo de edição com um boneco andando: no máximo 4, pose parada, somem paradas, sem juntas.

#### Noite de 18/12/2026 (pedido do usuário: "crie auras enquanto eu durmo")
Conferido no Studio, modo de edição, com um boneco parado e andando (sem Play).
- **Rastro de Fogo**: a fita troca de desenho sem parar (6 quadros, `TrailFire2..6`), foguinhos amarelos, brasas, fumaça e **fogueirinhas que ficam no chão** queimando 1 a 2 s (fogo do Ovo de Fogo, `eggFlames`, `KeepLife` = a vida não é cortada pelo `TrailLife`).
- **Aura de Fogo** (nova, Rara): o corpo pega fogo, cada membro com a sua chama (camada `Limbs` do `CosmeticFx`: um emissor por peça do corpo, ou só as peças da lista), cabeça queimando, fumaça subindo, faíscas laranja; correndo, um pouco de fogo e fumaça fica para trás. Depois do teste: chamas sobem mais alto e mais rápido (`Accel` 22), brasas e faíscas 2x mais rápidas e quase retas (Spread 14/18, subida endireita a curva; antes saíam tortas).
- **Faíscas**: metade das faíscas presas em você e metade no mundo (`halves`: duas cópias, `Locked` true/false).
- **Galáxia**: nebulosas (textura `Nebula`) atrás do corpo e em roda, braços de galáxia em espiral, disco de galáxia na cintura, cometas e poeira de estrelas. Nebulosa forte demais vira uma bola rosa que esconde o personagem: a de trás fica atrás (`Offset` Z +1,6) e a da roda bem transparente.
- **Fogo Negro**: refeito no estilo das novas (volume de labaredas magenta/roxas, saia larga no pé com base de largura, miolo e saia preta 30% transparentes, fumaça roxa que fica, brasas metade soltas, chão de energia).
- **Sakura** (aura e trilha): pétalas rodando em volta (`circling`) e caindo soltas, virando no ar (`FLUTTER` no `Squash`). Depois do teste da aura: as que rodam ficam presas no corpo e vivem pouco (o puxão do `circling` é reto: passou de ~1,3 × raio ÷ velocidade, a pétala sai da roda; era isso que voava longe); as que vão para longe são soltas no mundo, metade da distância, com `Sway` (camada nova do `CosmeticFx`: `{ Amount, Period }`, a Acceleration de lado vai e volta, 20x por segundo, cada ponto do Tube com a sua fase = folha caindo de um lado para o outro).
- **Nevasca**: chama fria azul (volume), cristais de gelo nascendo do pé, flocos girando e caindo, névoa fria. Cristais brancos e grandes viravam uma parede opaca: pequenos, azulados, 35% transparentes. Depois do teste: os flocos que rodavam para fora viraram neve caindo de cima e um pouco da direita, curvando ~20° para a esquerda (presa no corpo, `Speed` negativa = solta para baixo, `Accel` no eixo do corpo), e a cada ~0,6 s um floco maior em volta (fora do corpo) que nasce pequeno, cresce rápido, fica no mundo e desce bem devagar balançando de leve.
- **Tempestade**: nuvem escura pequena em cima da cabeça que pisca por dentro, chuva, raios descendo até o chão, respingos e eletricidade. Nuvem grande virava uma bola em cima do personagem. Depois do teste: nuvem 3 studs mais alta, raio menor saindo de baixo dela (nascia por cima), chuva saindo da nuvem e raio só de vez em quando (~0,5 por segundo somando os três).
- **Rastro do Amor**: corações rosa e brancos. **Rastro Sombrio**: fumaça escura macia (a textura `TrailSmoke` foi repintada com a borda macia: com borda dura a fita parecia uma bandeira), raios e brasas roxas. **Rastro de Gelo**: fita de gelo e cristais que ficam no chão. **Rastro Galáctico**: nuvens de nebulosa soltas.
- Janela da loja: 2 linhas à vista e o resto rolando (`ScrollingFrame`).
- Aprendido: textura recém-subida demora a aparecer no Studio (a 1ª foto vem sem ela); tamanho de pétala/pena ≈ 0,4–0,5 (0,8 parecia folha gigante).

#### Aura da Constelação (18/12/2026, pedido do usuário)
- 2ª versão (18/12/2026, pedido do usuário: o círculo e a estrela 3D tiravam a direção do desenho): uma "caneta" de luz risca retas em zigue-zague em volta do corpo (cada reta sobe ou desce `MinRise`–`MaxRise`: curva aguda em cada ponto, nunca giro), ligando 4 ou 5 bolinhas de luz (3 a 4 retas por desenho, pedido do usuário). Bolinha = só efeito (`Dot`: `BillboardGui` com brilho dourado e miolo branco, pulinho `Pop`/`PopScale` ao nascer, pisca de leve). Fica 0,5 s, apaga do começo para o fim e começa outro desenho (cada um diferente). Reta em 0,077 s (30% mais rápida que os 0,1 de antes). Em volta, nebulosa roxa/azul e estrelinhas de ouro; um pouco das estrelas grandes fica para trás, solta no mundo (18/12/2026, pedido do usuário; a fumaça solta no mundo foi testada e saiu).
- Grossura: cada reta sai grossa da bolinha (`Width`) e afina um pouco até a próxima (`End`); a seguinte começa grossa de novo (pedido do usuário: só o bastante para não parecer uma reta só).
- Cometa como o GIF do usuário: ponta grossa e branca que afina para trás (`Streak`: Beam sem textura, `Tail` = largura da cauda; a cauda alcança a ponta `StreakLag` depois). Largura 0,24 (0,5 virava uma cunha branca, 18/12/2026) e, ao chegar na bolinha, a ponta afina enquanto a cauda alcança. Pontinhos e cruzinhas (`Sparkles`) piscam atrás da ponta, num punhado ao nascer cada bolinha e de leve em volta do desenho parado.
- Dois desenhos ao mesmo tempo no máximo, nunca começando juntos (`Stagger` 0,45 s) e cada um num lado do corpo (o novo nasce do lado oposto ao do outro, `Apart` ±40°; cada desenho fica num lado só, `Step` 26–40°). Depois de apagar, espera `Gap` 0,1–0,4 s.
- Camada `Look.Constellation` → `Client/UI/ConstellationFx` (chamado no `orbit` do `CosmeticFx`): retas = `Beam`, presas no centro firme da aura e virando com o corpo; estoque fixo por desenho de 4 retas, o cometa, 5 bolinhas e a caneta.
- A 1ª versão (círculos com estrela 3D do Blender, `assets/models/Constellation/make_star.py`, malha 136728862699498) saiu; o arquivo do Blender ficou de reserva.

#### No código
- `Shared/Config/CosmeticConfig` (lista, preços, `Look`): cosmético novo = uma entrada, montada com as camadas prontas (`ribbon`, `strand`, `starDust`, `wisps`, `blades`, `eggFlames`, `smoke`, `drift`, `circling`, `halves`, `crown`, `ground`, `gust`, `flames`, `streaks`, `bolts`, `halo`, `flat`, `disc`, `pixels`; `stack` junta; cópias paradas = `Clones`; fita que troca de desenho = `Frames` no `ribbon`).
- Texturas: `tools/paint_cosmetic_fx.py` → `assets/ui/cosmetics` (46, subidas com o OK do usuário; ids em `CosmeticConfig.Textures`; camada com id vazio não aparece).
- `Client/UI/CosmeticFx` monta as camadas num tronco.
- `CosmeticService`: remotes `BuyCosmetic`/`EquipCosmetic`, dados `Cosmetics`, `CosmeticTrail`, `CosmeticAura`; o equipado vira atributo do Player.
- **Luz das auras** (23/12/2026, pedido do usuário: "igual ao Ovo de Fogo", na cor da aura): toda aura tem `Glow` com `Pulse`, o ritmo da luz: `Fire` (treme como chama: Fogo, Super Guerreiro, Lendário, Fogo Negro, Máxima), `Storm` (clarões: Faíscas, Tempestade), `Breathe` (sobe e desce devagar: as outras). Fica mais forte e mais longe conforme anoitece (`WorldLight.dark`, ver [Dia e noite](fluxo.md)); a Aura Máxima troca de cor pelo arco-íris (`Cycle`). Números em `CosmeticConfig.AuraLight`, conta no `CosmeticFx` `stepLight`. Aura nova = pôr `Glow` com `Pulse`. No gráfico Baixo não tem luz.
- `CosmeticFxController` desenha em todos os jogadores, só na tela (`Trail` + `ParticleEmitter` 2D); longe ou escondido desliga, gráfico Baixo = metade das partículas e sem luz, mas **nunca some** (pedido do usuário: o `GraphicsController` desliga toda partícula do mundo no Baixo, menos as com o atributo `GraphicsConfig.KeepInLow`, que o `CosmeticFx` põe nas dele); refaz quando o personagem volta pelo streaming. Ver Servidor e cliente.
- As caixas invisíveis das camadas ficam direto no personagem, sem colisão. O `Shared/Events/Ragdoll` só deixa sólidas as peças ligadas por junta: antes deixava elas também e a tacada tremia o corpo e a câmera (16/12/2026).
- Janela larga desde 17/12/2026 (pedido do usuário): 5 colunas x 2 linhas, abas na linha do título.
- `CosmeticShopController` = janela; quem confere o círculo é o `ShopController`.

#### Casa
- Blender: `assets/models/CosmeticShop/make_shop.py` (estilo das casas do [Caos](eventos.md)): `build_shop()`, `shop_preview()`, `export_shop()`. Duas malhas: `CosmeticShop` (16 mil triângulos; o limite é 20 mil; molduras, enxaimel e toldo numa peça só por `lattice`, sem emenda, pedido do usuário) e `CosmeticTower` (torrinha que flutua, à esquerda).
- Placa sem letras na malha (pedido do usuário, 16/12/2026): o nome é um `SurfaceGui` parado na frente dela (`SignText`, não vira para a câmera), escrito na língua do Roblox de cada jogador por `CosmeticConfig.Facade` (19 entradas; língua fora da lista = inglês).
- No mapa: `Map/Shops/CosmeticShop` com `ShopPad` (posto pelo `place.luau`). Depois do Import 3D do `CosmeticShop.fbx`, `tools/cosmetic_shop/place.luau` monta a casa com colisão, apaga a barraca `FoodShop` e o importado.

#### Falta
- O teste das auras e trilhas de 18/12/2026 no jogo.
- O teste da Constelação no jogo.
- O teste do resto no jogo (compra, trilhas).
- O teste do Guerreiro Lendário no jogo.

Import 3D feito em 16/12/2026 (modelo 94668078806779): malhas 126854232941925 (casa) e 119463933852694 (torrinha), textura 133797027469107. A barraca `FoodShop` e o sorvete gigante (`GiantGelato`, pedido do usuário) saíram do mapa.

- 17/12/2026 (pedido do usuário): fitas do Turbilhão 25% transparentes; a camada aceita `Transparency` (0 = opaca; desde a versão de vento é a da cabeça da fita).
- 17/12/2026 (pedido do usuário): no Turbilhão, fios brancos e rajadas do chão 25% mais transparentes (0,36 e 0,43) e véu de ar levemente mais opaco (0,58).

#### Molduras da foto do terreno (23/12/2026, pedido do usuário)
- A moldura amarela da foto do dono em cima do terreno virou cosmético. **Não se compra**: uma nova nos [Rebirth](terreno.md)s 5, 10 e 15, para sempre, e já vem equipada. Quem já tinha os rebirths ganha ao entrar.
- Aba **Molduras** da loja: Equipar/Tirar (tirar = volta o aro amarelo) ou "Rebirth N" em cinza. A janela do rebirth avisa quando o próximo dá moldura.
- **O usuário vai desenhar as 3** (no espírito das de perfil do LoL). Não fazer por conta própria. Até lá, aro amarelo e nomes provisórios ("Moldura do Rebirth 5").
- Quando chegarem: imagem quadrada com o buraco no meio (512x512, buraco com metade da largura), subir com o OK dele, ids em `TEX.BorderRebirth5/10/15`, e nome, ícone, raridade e cores em `CosmeticConfig.Borders`; buraco de outro tamanho = `CosmeticConfig.BorderScale`.
- Código: `CosmeticConfig.Borders`/`borderAt`, `CosmeticService` `grantBorders` (dado e atributo `CosmeticBorder`), `Client/UI/AvatarBorder` (foto + moldura), `PlotOwnerController`. Conferir: `lune run tools/battlesim/borders_check`.

### Correio

Mercado de todos os servidores na praça (20/11/2026, pedido do usuário). Volta para Brainrot Fighter. Ligado a [Depósito](terreno.md), [Rebirth](terreno.md), [Doação de ovo](ovos.md).

#### No jogo
- Caixa de correio vermelha no estilo americano (corpo com teto redondo, portinha, bandeira do lado, poste preto; sem texto), na borda leste da praça perto da LOJA, de frente para a praça: `Map/Spawn/Mailbox` (salva no mapa, editável; peças simples, 21/11/2026).
- Na frente dela, o tapete invisível `MarketPad` com a etiqueta `MarketMailbox` (o código acha pela etiqueta, não pelo caminho): círculo de luz igual ao da LOJA (`AreaRing`, cor `MarketConfig.RingColor`, raio `PadRadius`). Abrir = **E dentro do círculo** (prompt "Abrir · Mercado" num Attachment no meio do círculo, na altura do HumanoidRootPart, alcance = o raio). Texto flutuante "📮 Mercado" / "Compre e venda" em cima da caixa, feito pelo cliente; desde 23/11/2026 igual à placa da Máquina de Vendas (`Client/UI/ShopSign`, `ShopConfig.Sign`).
- Janela com 3 abas (`Client/Controllers/MarketController`; atalho `PlayerGui.Market:SetAttribute("Open", true)`). Cores fixas (21/11/2026): Comprar verde, Vender laranja (`Theme.Pixel.Tints.Orange`), Meus anúncios azul; a aba fechada fica clarinha (`TAB_IDLE`). Letra dos botões maior e no meio do botão inteiro (`button` do controller):
- **Sempre escuro** (20/11/2026, pedido do usuário): mesmas cores da mochila escura, com ou sem o modo escuro (`Palette.AlwaysDark` = `Market`). Caixas brancas por `Palette.set(..., "Box")`; cor trocada depois = `PixelUI.paint`.
- **Valor médio** (20/11/2026, pedido do usuário): `MarketRules.priceKey` (brainrot = espécie + estrelas + mutação + faixa do teto dos talentos de 15 em 15%, `MarketConfig.TalentBand`; ovo = tipo; item = id). Média = vendas dos últimos 30 dias (DataStore `MarketPrices_v1`, gravadas em cada compra, `recordSale`) + anúncios à venda agora; só com 3 ou mais (`MarketConfig.PriceMinSamples`). Comprar: cada anúncio vem com `Average` (contando ele mesmo) e selo `MarketRules.verdict`: até ±12% (`PriceBand`) "BOM VALOR!" verde, acima "CARO" vermelho, abaixo "BARATO!" azul-claro. Vender: "Valor médio: X 💎" ou "não há" (remote `MarketAverage`) e o selo do preço digitado. Cartões mostram tamanho (amarelo, à direita do modelo) e "Talentos · N%" (teto dos talentos).
  - **Comprar** (catálogo desde 24/11/2026): um cartão por TIPO de coisa à venda em todos os servidores (o mesmo "tipo" do valor médio: brainrot = espécie + estrelas + mutação + faixa de talento; ovo; item; artefato), com "a partir de 💎 X" e "N à venda"; filtro Todos/Brainrots/Ovos/Itens/Artefatos, raridade, pesquisa pelo nome, ordem (mais novos, preço, raridade, poder), páginas de 20, 🔄. Clicar no cartão abre a **prateleira** do tipo: os anúncios dele (mais barato primeiro; ordem preço/novos/poder; pesquisa pelo vendedor ou dono original), "◀ Voltar" e o detalhe com tudo do brainrot e "Comprar".
  - **Vender**: Brainrots, Ovos, Itens e Depósito; escolhe, digita o preço, vê o mínimo e quanto recebe, "Anunciar". Barra de pesquisa pelo nome (28/11/2026, igual à da aba Comprar: no fim da linha dos botões, mesma caixa; filtra na hora, `state.SellSearch`, zera ao abrir o Correio).
  - **Meus anúncios**: os seus à venda (máx. 20), "Tirar anúncio" (volta para onde estava: mochila ou Depósito), botão "Tirar todos" no alto (27/11/2026; confirmação, remote `MarketCancelAll` → `MarketService` `cancelAll`: marca todos Cancelled ao mesmo tempo e um `settle` só devolve) e as últimas vendas/compras.
  - **Comprar nunca mostra os seus anúncios** (27/11/2026): prateleira e brainrots um por um tiram os do `SellerId` = você; o cartão de tipo em que você também vende é refeito pela prateleira sem os seus (`withoutOwn`; só os seus = cartão some).
- Só diamantes. Taxa de 10%: anunciou 10.000, o comprador paga 10.000, você recebe 9.000 (`MarketRules.payout`).
- Ovo: preço mínimo = preço dele em 💎 + 10% (Trovão 990, Fogo 2.750, Buraco Negro 8.800). Ovo sem preço em 💎 (Ninho, prêmios): mínimo 10 💎. Item (23/11/2026, `MarketConfig.ItemMinShare`): um terço do mínimo do brainrot da mesma raridade, para cima (Prismático 3.334, Mítico 1.667, Lendário 834, Épico 500, Raro 167, Comum/Incomum 17). Brainrot e ovo de raridade garantida (Raro, Épico, Lendário, Mítico, Prismático, Mestre; `egg.Rarity`) pela raridade (21/11/2026, `MarketConfig.BrainrotMinPrice`): Prismático 10.000, Mítico 5.000, Lendário 2.500, Épico 1.500, Raro 500, Comum/Incomum 50. Mutação (20/11/2026, `MarketConfig.MutationMinMultiplier`): Dourado 2x e Arco-íris 4x o mínimo da raridade. Estrelas (05/12/2026, `MarketConfig.StarMinBonus`): +25% com 1★, +50% com 2★, +75% com 3★, em cima da mutação (Prismático Arco-íris 3★ = 70.000).
- **Comprar** só depois do Difícil da Torre (`TradeUnlocked`, para sempre). **Vender** desde o começo.
- Brainrot anunciado sai do time, pedestal e academia; artefatos voltam para a lista. Travado ou na mina não anuncia.
- Comprou: chega como coisa normal, mesmo se veio do Depósito de alguém. O brainrot guarda o "Dono original".

#### Sem marcas de troca (14/12/2026, pedido do usuário)
- Saíram as marcas de troca: qualquer um compra qualquer coisa no Correio, **até o que já foi seu** (sem os 7 dias de espera para recomprar). Brainrot guarda só o dono original (`OriginalOwner`/`OriginalOwnerId`). `Server/Data/TradeTags` apagado, `MarketRules.blocked` e `MarketConfig.ResellSeconds` saíram, `data.EggTags/DepotEggTags/ItemTags/DepotItemTags` e o `LockedBy`/`SoldBy` dos brainrots apagados pela migração 16 (`DataVersion` 16). Anúncios antigos no DataStore com `Tags`/`LockedBy`/`SoldBy`: o `MarketService` tira (`plain`) ao mostrar, comprar e devolver. Lote agora é só a contagem (`item.Count`; a compra tira `units` dela).
- **Continua**: comprar no Correio e doar ovo só depois do Difícil da Torre (`data.TradeUnlocked`, [Depósito](terreno.md)); Ovo de Ninho não se vende.

#### Travado e vendido (21/11/2026, velho desde 14/12/2026)
- **Ovo de Ninho não se vende** (`MarketConfig.Unsellable`; nem aparece na aba Vender).
- **Vendido**: ao comprar, a coisa ganha `SoldBy[vendedor] = hora`. Quem vendeu não vê nem compra **essa mesma coisa** de volta por 7 dias (`MarketConfig.ResellSeconds`). Vale para brainrot, ovo e item.
- **Artefatos** (24/11/2026, pedido do usuário): aba "Artefatos" em Vender (só os guardados em `data.Artifacts`, nunca os equipados) e filtro "Artefatos" em Comprar; tipo `Artifact`, coisa `{ Artifact = id }`, vende em lote como item; mínimo fixo pela raridade (`MarketConfig.ArtifactMinPrice`, mesmos números dos itens: Comum 50 … Prismático 4.000); valor médio pela chave `A:<id>`. Artefato não tem marca de troca (sem `LockedBy`/`SoldBy`: o rebirth não trava artefato). Botões das linhas de filtro com a largura do texto (`chipWidth`), para caber.
- Brainrot guarda `LockedBy`/`SoldBy` nele mesmo. Ovos e itens são contagens, então cada unidade com história tem uma marca ao lado: `data.EggTags`, `data.DepotEggTags`, `data.ItemTags` (`Server/Data/TradeTags`). A marca anda junto: Mercado, doação de ovo (`GiftService`, `pending.Tag`), Depósito, anúncio cancelado.
- **Fusão junta as marcas** (21/11/2026, pedido do usuário: contra conta secundária se ajudando): o brainrot fundido fica com o `LockedBy` de todos que entraram (base e cópias) e a venda mais nova de cada vendedor no `SoldBy` (`TradeTags.mergeBrainrots`, chamado no `FusionService`). Fundir um brainrot travado por você como cópia numa base limpa da outra conta não deixa ele voltar para você pelo Correio. Ver [Estrelas e fusão](brainrots.md).
- Quem sai primeiro: abrir/usar gasta uma unidade sem marca (ou uma que não te trava); vender/doar manda primeiro a que te trava. Itens gastos aos montes cortam as marcas que sobram (`TradeTags.trim` no `ShopService` e no `MineService`).

#### Como funciona (servidor `MarketService`)
- **DataStore** `Market_v1`: um registro por anúncio, a verdade. Status Active → Sold / Cancelled ("Void" = nunca saiu). Nunca apaga.
- **Prateleiras** (24/11/2026, pedido do usuário; `Server/Market/Shelves`, DataStore `MarketShelves_v1`): a lista para procurar. Uma prateleira por tipo (`MarketRules.priceKey`), em páginas de 100 anúncios (`ShelfPageSize`, chave `S_<hash>_<n>`), até 30 páginas (3.000 anúncios iguais; cheia = "O Correio está lotado disso agora"). Catálogo dos tipos à venda em 32 pedaços (`C_<n>`, `CatalogShards`): por página, quantos, unidades, menor preço, mais novo, maior Poder e a versão da página (a maior ganha). Página grava na hora; o catálogo cada servidor junta e grava a cada 30 s (`CatalogFlushSeconds`) e ao fechar. Cópia local: catálogo 60 s, prateleira 30 s; o aviso de outro servidor joga fora antes. `data.MarketListings[id].Shelf` = a página do anúncio (sem = o settle põe; assim entram também os anúncios de antes das prateleiras quando o dono entra). Teste sem o Studio: `lune run tools/market/shelves_test` (dois servidores de mentira, 24 conferências).
- **Por que saiu o MemoryStore** (24/11/2026; o amigo do usuário num servidor privado não via os anúncios dele): a cota do MemoryStore é 64 KB + 1 KB por jogador ONLINE no jogo inteiro. Com 2 jogadores ≈ 66 KB = uns 50 anúncios (cada brainrot ~1 KB); cheio, o anúncio novo falhava calado (só um log) e ficava só no servidor de quem anunciou. A Arena Ranqueada (`ArenaService`, pool `ArenaPool_*`) ainda usa MemoryStore e divide a mesma cota.
- **MessagingService** `Market_v1`: "shelf"/"cat" (prateleira/catálogo mudou: os outros servidores leem de novo), "del"/"upd" para o vendedor receber na hora, "sale" (valor médio).
- À prova de duplicar (mesma ideia da [Doação de ovo](ovos.md)): a coisa sai da mochila e o save tem que CONFIRMAR antes de o anúncio sair; o comprador paga e confirma o save antes de marcar "vendido". Caiu no meio = conferido ao entrar (`resolvePending` e `settle`).
- Vendedor recebe ao entrar, no aviso do servidor do comprador ou a cada 3 min (`SettleSeconds`).
- Dados: `MarketListings` (meus anúncios, com o que foi anunciado), `MarketPending` (compra no meio), `MarketHistory` (últimas 20).
- Números em `Config/MarketConfig`; contas iguais no servidor e na tela em `Shared/Market/MarketRules`.

- **Anúncio vendido que ficava na tela** (04/12/2026, bug de jogador): vendido enquanto o servidor reiniciava (update), o settle ao entrar tirava o anúncio antes de a tela receber a cópia dos dados, e a mudança se perdia; "Tirar anúncio" dava "Esse anúncio não é seu.". Causa corrigida no `PlayerDataController` (mudanças guardadas antes da cópia, mesma correção do [Depósito](terreno.md)); por garantia, `MarketCancel`/`MarketCancelAll` sem o anúncio no servidor mandam a lista de novo (`MarkChanged`) e o cartão some ("Esse anúncio já saiu.").

#### Falta
- Teste do usuário com 2 contas (MessagingService entre servidores só no jogo publicado).
- **Studio com place não publicada** (arquivo local, PlaceId 0; 21/11/2026): o Roblox bloqueia o DataStore ("O Correio está fechado agora."). Desde 21/11/2026 o `MarketService` usa então um modo de teste na memória do servidor (`mockStore`, também para as prateleiras, log "Correio em modo de teste"): funciona, mas os anúncios somem ao parar o Play. Para testar salvo de verdade, abrir a place publicada (File → Open from Roblox) com "Enable Studio Access to API Services".
- Teste das prateleiras no jogo publicado com 2 contas em servidores diferentes (um anuncia, o outro vê em até ~1,5 min: 30 s de gravação do catálogo + releitura). Anúncios antigos (do MemoryStore) só aparecem quando o dono entrar de novo.

- **Lote** (20/11/2026, pedido do usuário): ovo/item com mais de uma unidade ganha "Quantidade" (−/+/Tudo, até `MarketConfig.MaxBundle` 100) na aba Vender; vira UM anúncio com essas unidades (`item.Count` = quantas restam, nome "x4"). `record.Price` = preço POR UNIDADE (mínimo, valor médio e selo também, `MarketRules.countOf`). Na aba Comprar o comprador escolhe quantas leva (mesma linha de Quantidade; `MarketBuy`(id, preço, quantos)): cada compra entra em `record.Sales` (`Ref` do `MarketPending` para conferir se cair no meio) e tira as unidades com as marcas delas (`item.Tags`); acabou = "Sold". O vendedor recebe venda por venda (`entry.PaidSales`), no settle e pelo aviso "upd" entre servidores; cancelar paga as vendidas e devolve o resto. `LockedBy`/`SoldBy` do lote = todas somadas. Linha da quantidade (22/11/2026): "Quantidade" em cima e −/caixa/+/Tudo centralizados embaixo (o detalhe é estreito).
- Selo de estrelas + ícone da mutação (`StarBadge`, como na mochila) nos cartões de brainrot e no detalhe (22/11/2026, `addStarBadge`).
- Detalhe do brainrot (24/11/2026, pedido do usuário): embaixo do tamanho, "Moedas/s" (`Gold.perSecond`) e "Diamantes atual/máximo" (`brainrot.Diamonds` / `Diamonds.max`), nas cores da mochila.
- **Prazo** (20/11/2026, pedido do usuário): anúncio dura `MarketConfig.ListingSeconds` (30 dias) e o prazo NÃO aparece em lugar nenhum. Passou: some da lista (`MarketRules.expired`, no MarketBrowse e na cópia local), ninguém compra (conferido também no UpdateAsync), e o settle do vendedor (online ou ao entrar) marca "Expired", paga o que já tinha vendido do lote e devolve o resto (mochila ou Depósito), com o aviso "Anúncio retirado".

- 21/11/2026: Ovo Cósmico com mínimo de 5.000 💎 cada (`MarketConfig.EggMinPrice`, vale por cima das outras regras de ovo).
- 21/11/2026: ovo Dourado/Arco-íris do campo com mínimo = mínimo do ovo normal × 2 / × 3 (`MarketConfig.MutatedEggMinMultiplier`; Trovão Dourado 1.980, Trovão Arco-íris 2.970). Raridade no filtro = a do ovo normal. [Campo de ovos](ovos.md)

#### Catálogo: brainrots um por um e detalhe direto (25/11/2026, pedido do usuário)
- Brainrots não empilham: no `MarketBrowse` do catálogo, cada cartão de brainrot da página vira os anúncios dele (`MarketService` `expandBrainrots`, com `Listing = true`, `Average` e o filtro de travados/vencidos; lê só as prateleiras dos cartões DESTA página, em paralelo). A página pode ter mais de 20 cartões; o total e as páginas contam por tipo.
- Ovo/item/artefato: clicar no cartão do tipo NÃO abre mais a prateleira. A direita mostra o anúncio mais barato de outro jogador (`ui.loadCheapest` = `MarketBrowse` da prateleira em "Menor preço"), com detalhe, preço, Comprar e "Ver todos (N)" (`ui.shelfButton`, abre a prateleira).

#### Depósito e trava (04/12/2026, pedido do usuário)
- Comprar brainrot com a mochila cheia: vai para o [Depósito](terreno.md) (aviso), sem recusar. Anúncio de brainrot cancelado com a mochila cheia também.
- "Travado no rebirth" acabou: `MarketRules.blocked` só olha `SoldBy` (quem vendeu há pouco); a mensagem "🔒 Você travou isso no rebirth" saiu. Cartões do Depósito na aba Vender com 📦 (era cadeado) e "📦 Está no Depósito" no detalhe.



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



# Mina (expedições)

> Carrinhos, profundidades, prêmios, chance de retorno e fragmentos de mapa.

**Números atuais (JSON gerado do jogo):**
- [MineConfig](data/MineConfig.json) (5 KB)

## Resumo

A **Mina** abre ao completar o Inferno da Torre. Pelo ícone da picareta só a câmera vai até lá (o personagem fica).

- 3 **carrinhos**: um brainrot em cada.
- **Expedição** de 3 h (menos com rebirths) numa das 4 **profundidades** (`MineConfig.Depths`).
- Prêmio fixo por carrinho com brainrot: moedas (× multiplicador de moedas), diamantes, itens e caixas pela chance de cada raridade da profundidade (só a Sorte do rebirth vale).
- Cada brainrot tem uma **chance de voltar**: quem não volta é perdido (o prêmio é pago mesmo assim). Dá para salvar com diamantes antes de pegar.
- **Fragmentos de mapa**: juntar 5 abre a profundidade seguinte.
- Enquanto está na expedição o brainrot fica travado ("Na mina").


---

## Detalhes (notas de desenvolvimento)

_Escritas a cada mudança, em ordem de data: quando uma linha nova contradiz uma antiga, vale a nova. Os números de verdade estão nos JSON acima; nomes em `código` são os campos desses JSON ou partes do código do jogo._

### Mina

Criada em 18/11/2026, a pedido do usuário, pelas referências dele (carrinhos de mina num trilho, túnel escuro com lanternas, ícones da picareta e da porta). Brainrots vão em **expedição** nos carrinhos e trazem prêmios; desde 14/12/2026 o prêmio é o da **profundidade** escolhida (abaixo).

#### Como funciona no jogo
- Ícone **⛏️ Mina** (picareta do usuário) embaixo do Inventário, na coluna da direita. Aparece depois do tutorial.
- Clicou: só a **câmera** vai para a mina, na hora (sem tela de carregar). O personagem fica parado onde estava, com **"MINA"** laranja no peito para os outros verem ([Telas do jogo](fluxo.md), texto do menu aberto).
- Na mina a coluna da esquerda (Index, Skills, PvP, teleportes, botões de expor) e os teleportes de baixo (Terreno/Praça/Torre) somem; o ícone **🚪 Sair** (porta do usuário) fica no centro de baixo, 35% maior (`MineConfig.ExitScale`), e devolve a câmera.
- Só sai sozinho se começar uma luta, um duelo ou a Arena (25/11/2026, bug do usuário: antes o fim do [Hexágono](eventos.md)/[Evento Vulcão](eventos.md), morrer, renascer, teleporte e tacada tiravam da mina e a câmera ficava presa). A câmera da mina é refeita a cada quadro antes da câmera padrão (`BindToRenderStep` "MineCamera") e vale por cima das outras; os espectadores do Hexágono e do Vulcão e o tremor do Vulcão param enquanto `MineView.active()`. Personagem novo também fica ancorado. Ao sair, a câmera volta sempre à normal (Custom); espectador ainda ligado pega de novo no quadro seguinte.
- **3 carrinhos** num trilho que desce 6°. Mouse em cima: borda clara e o carrinho **sobe 5 studs**, suave, enquanto o mouse estiver lá. Clique (ou toque no celular): janela **"Selecione um brainrot para levar em expedição"** com todos os brainrots (mais raros primeiro, depois o Poder). Em cima, quem está no carrinho com o botão **Tirar**.
- O brainrot escolhido fica **dentro do carrinho**, virado para a câmera, com o idle. Tamanho no carrinho: o tamanho dele conta só 1/8, então 400% parece 50% (1,5x) e 0% fica no tamanho normal.
- Um brainrot fica num carrinho só (escolher em outro tira do primeiro). Por enquanto ele **continua** podendo ficar no time, no pedestal e na academia (marcas ⛏️ ⚔️ 🏠 nos cartões).

#### Redesign (18/11/2026, print do usuário)
- Madeira trocada de `WoodPlanks` (a textura dela no jogo é vermelha, parecia tijolo) para `Fabric` (= `TabuaCarvalho`, tábua de carvalho), em tons de marrom.
- O trilho subiu (aterro mais alto na esquerda) e na direita entra num **túnel escuro** (pasta `Tunnel`): fachada de pedra, batente de madeira com lanterna na boca, dois batentes lá dentro sumindo no escuro, paredes cada vez mais escuras e o fundo preto. O chão da sala para na boca do túnel. O fim do trilho não aparece.
- Rodas, cubos e eixos dos carrinhos quadrados (blocos, não cilindros).
- Câmera (`CameraPoint`) um pouco mais alta para os carrinhos mais altos. Caixas, cristais e o poste com lanterna saíram da frente do túnel.

#### Onde fica no código
- Mapa: `Map/Mine` (`map/Mine.rbxm` depois do Ctrl+S), longe da ilha em (-3000, 300, 3000). Montada uma vez pelo MCP (539 peças: caverna de pedra `Rock`, chão `Ground`, trilho em cascalho `Cobblestone`, dormentes e vigas `WoodPlanks`, 3 lanternas e um poste com `PointLight` (5 luzes quentes nos `Glow`, devolvidas em 18/11/2026), cristais azuis e roxos, monte de ouro, caixas, barris, picareta, escada). Conferida com o `tools/zfight_check.luau`: 0 visíveis.
  - `Cart1`..`Cart3` (Model, atributo `MineCart`): peças `Seat` (onde o brainrot pisa) e `Hitbox` (clique; PrimaryPart). Cart1 = o da esquerda na tela.
  - `CameraPoint`: peça invisível = câmera da mina (mover/girar no Studio muda o ângulo). Campo de visão em `MineConfig.CameraFov`.
  - `Origin`: PrimaryPart, centro do chão.
- No Play o `WorldService` move `Map/Mine` para o `ReplicatedStorage` (como o palco das lutas): chega inteira em toda tela, sem streaming. O `Client/Controllers/MineController` tira **uma** cópia ao começar e só põe no mundo enquanto a câmera está lá. Fora disso nada da mina é desenhado (em nenhum gráfico), e longe como está, a ilha não aparece de lá.
- `Shared/Config/MineConfig`: câmera, `HoverLift` (1)/`HoverSpeed`, `HoverCursor` (mãozinha no mouse em cima do carrinho), cor da borda, `SizeShare` (1/8) e `cartScale`, `SeatLift`, luz da tela dentro da mina (`Lighting`: Ambient/OutdoorAmbient escuros, Brightness 0,4; volta a de antes ao sair) e o texto do peito; `LoadingSeconds` 0,75 = tela preta "Carregando..." ao entrar.
- **Carrinho não é mina** (17/12/2026, pedido do usuário): sem expedição, os botões que escolhem brainrots (Equipar melhores, expor melhores, Melhor da piñata) pegam quem está num carrinho e ele sai do carrinho ao chegar no time/pedestal. Só o encher pedestal sozinho (`FillFreeSlots`) pula o carrinho, senão devolveria ao pedestal quem acabou de ir para ele.
- `Server/Services/MineService`: remote `MineSetCart`(carrinho, id ou ""), dado `MineCarts` ("1".."3" → id). Brainrot que some sai do carrinho; ids velhos são limpos ao entrar. O Rebirth zera.
- `Client/UI/MineView`: estado "câmera na mina" (o `MenuLabelController` manda "Mine" no `MenuOpen`).
- Personagem parado = raiz ancorada só na tela do jogador (igual à luta).
- O brainrot no carrinho tem o atributo `IgnoreMotion` (o `BlockAnimController` não troca para andar/correr enquanto o carrinho sobe).
- Atalho de teste: `PlayerGui.MineHud:SetAttribute("Enter", true)` / `("Exit", true)`.

#### Ícones
- `assets/ui/hud/Mina.png` (picareta) e `assets/ui/hud/Sair.png` (porta; o original veio sem transparência, fundo preto recortado pela borda). 512x512, sem o `paint_hud_icon`.
- Subidos em 18/11/2026: `Theme.HudIcons.Mine` = rbxassetid://138580757481176, `Exit` = rbxassetid://112005118644724. Com o id vazio o `HudIcon` mostra ⛏️ e 🚪 no lugar (opção `Emoji`).

#### Ícones do HUD 20% menores (18/11/2026)
- 22/12/2026 (pedido do usuário): mais 20% menores, `HudIcon.Size` 83 → 67 (SCALE 0,64), encostados nas mesmas bordas; o topo da coluna da direita ficou no lugar. O "Sair" da mina continua do mesmo tamanho (`ExitScale` 1,6875).
- Pedido junto com a mina: `HudIcon.Size` 104 → 83, texto e contorno × 0,8 (`HudIcon.Scale`, `HudIcon.scaled(px)`). As colunas (Index/Skills/PvP/teleportes, Conquistas/Inventário/Ovos/Mina, Terreno/Praça/Torre) e as bolinhas de notificação encolhem juntas; `Theme.Hud.InventoryBottom`/`EggsTop` × 0,8.
- No PC, os cartões de evento (embaixo à direita) param antes da picareta (`EventCard`).

#### Profundidades (14/12/2026, "rework na mina", pedido do usuário; vale por cima do que a seção Expedição diz de prêmio e Sorte)
- **4 profundidades** (`MineConfig.Depths`). Painel à direita da mina (`MineExpeditionController`, desenho do usuário): uma linha por profundidade; clique escolhe (check verde e, embaixo, "Chance de retorno X%" = média dos brainrots nos carrinhos nela). Trancada: ícone do fragmento de mapa + "N/5" na cor da raridade; clique avisa o que falta; balão de cada linha diz o que ela dá. Na mina a coluna da direita (Conquistas, Inventário, Ovos) some (`MineController` `HIDDEN_FRAMES`; o Frame do Inventário ganhou o nome `InventoryHud`). O painel só aparece junto com o botão (sem expedição, sem janela aberta).
- Botão **"Preparar expedição"** mais largo (420) com "Profundidade N" embaixo (subiu 30 px para caber acima do Sair). A janela tem o título em degradê **"⛏️ Profundidade N"** (era "⛏️ Expedição"); os 3 cartões só têm o brainrot, o item de expedição, nível/tamanho e a chance de retorno (sem o "vai trazer" de cada um); embaixo UMA caixa com o **prêmio total** (💎, 💰, itens, caixas dos carrinhos com brainrot, "se todos voltarem"), a Sorte do rebirth (só com rebirth), o fragmento que sai e as chances dos itens e das caixas. Rodapé: "Quem não voltar não traz o prêmio do carrinho". Remote `MineStartExpedition`(itens, profundidade); a escolhida fica em `data.MineDepth` (a próxima visita começa nela).
- **Prêmio fixo por carrinho com brainrot** (o brainrot só muda a chance de voltar; os itens de expedição somam em cima):

| Prof. | 💎 | 💰 (× multiplicador) | Itens | Caixas | Caixas que saem | Fragmento |
|---|---|---|---|---|---|---|
| 1 | 400 | 5M | 2 | 1 | Madeira | Lendário |
| 2 | 860 | 25M | 4 | 2 | Madeira, Ferro | Mítico |
| 3 | 1.860 | 110M | 7 | 3 | + Ouro | Prismático |
| 4 | 4.000 | 500M | 12 | 6 | todas | — |

  - 14/12/2026 (pedido do usuário): a 4 = 4.000 💎, 12 itens e 6 caixas por brainrot (era 4.450/16/9); as outras na mesma proporção (💎 × 0,9, itens × 0,75, caixas × 2/3, arredondado; antes 445/3/2, 960/5/3, 2.070/9/5).
  - Regras do usuário: a 4 = o que 3 Prismáticos perfeitos (3★, 400%, nível 200, teto 100, Arco-íris) traziam antes, com o **dobro de diamantes**; a 1 = 10x menos diamantes, ~5x menos itens, chances bem piores, só Caixa de Madeira. **Moedas** (2ª mensagem do usuário, mesmo dia: 5,26B era demais): 5M na 1 e 500M na 4 (a 2 e a 3 no meio, × ~4,6 cada: escolha minha), **× o multiplicador de moedas do jogador** (`MineConfig.coinsFor`; a tela usa o atributo `CoinMultiplier`, o servidor multiplica no `claim` com `CurrencyService:GetMultiplier` e a tela do fim já mostra o valor pago).
- **Lista PRÊMIOS em ordem** (16/12/2026, pedido do usuário): diamantes, moedas, depois do Prismático ao Comum e alfabética na mesma raridade (`MineExpeditionController` `sortedRewards`, só na tela).
- **Sem Sorte na mina** (2ª mensagem do usuário: "não é para ter sorte"): cada profundidade tem a **chance fixa de cada raridade** (`Depths[n].Chances.Items`, em %; as caixas tinham `.Crates` até 17/12/2026, ver abaixo). A 4 = o que um Prismático perfeito tinha antes (Sorte +555% sobre `ItemRarityChance`/`RarityChance`; o `mine_depths_check` confere que bate); a 1, a 2 e a 3 = as mesmas contas com +25%/+100%/+250% (escolha minha), escritas como número. Itens Mítico/Prismático: 1 = 0,76%/0,33%, 2 = 1,4%/0,64%, 3 = 2,25%/1,05%, 4 = 3,16%/1,5%. A única Sorte que sobra é a do rebirth (`MineConfig.rebirthLuck`, +25% por rebirth, por cima das chances fixas; regra do usuário na 1ª mensagem); a linha "🍀 Rebirth: +X% de sorte" só aparece com rebirth. Balão de cada profundidade: chance de item Mítico e Prismático. Membro guarda `RebirthLuck` (expedição sem profundidade continua com a `Luck` do brainrot e as chances de antes: `MineConfig.chances(..., depth nil)`).
  - **Caixa = chance de um item da mesma raridade** (17/12/2026, pedido do usuário: Caixa Lendária saía 12% com 3,1% num item Lendário, "diminua as caixas"): sem tabela própria; cada caixa da profundidade tem a MESMA chance de UM item da raridade dela na lista dos itens (mesma Sorte do rebirth e mesmo fragmento; Chuva de Diamantes, com `ItemShare`, não conta), e a de Madeira fica com o resto até 100% (`MineConfig` `depthCrates`). Sem rebirth: 2 = Ferro 7,75%; 3 = Ferro 9%/Dourada 5%; 4 = Ferro 10,5%/Dourada 6,6%/Épica 2%/Lendária 1,8% (Madeira 79%). Com +135% (print do usuário) na 4: Ferro 8,4%, Dourada 7,4%, Épica ~2,9%, Lendária 3,1%. `mine_depths_check` confere.
- **Chance de retorno** = (base da raridade NA profundidade + nível + estrelas + talento máximo + tamanho + mutação) × `Return.Scale`, + item de expedição, no máximo 100% (`MineConfig.returnChance(brainrot, profundidade)`). Bases Comum/Incomum/Raro/Épico/Lendário/Mítico/Prismático: prof. 1 = 20/30/40/55/70/100/100 (Mítico e Prismático sempre voltam, Lendário 70%: regras do usuário); prof. 2 = 10/18/26/36/48/65/80; prof. 3 = 4/9/15/22/30/42/55 × 0,9; prof. 4 = as de antes (0/3/6/10/15/25/35) × 0,8 (uns 20% menos: Prismático perfeito Arco-íris 106 >> **85%**, pedido do usuário). Os números da 2 e da 3 e das raridades que o usuário não disse: escolha minha.
- **Desligado no mesmo dia (14/12/2026, pedido do usuário): sempre ganha o prêmio de todos os carrinhos; quem não volta só some** (`LootNeedsReturn = false`; com `true` volta a regra antiga). Antes: o prêmio de um carrinho só voltava com o brainrot dele: quem não volta não traz nada, e **salvar com diamantes salva só o brainrot** (senão mandar um Comum na 4 e salvar seria barato). Escolha minha; tela do fim diz "Não voltou · sem prêmio" e "Só quem voltou trouxe o prêmio". Expedição começada antes do update (sem `Depth`) paga como era.
- **Fragmento de mapa** (desenho do usuário, `assets/ui/mine/Fragmento.png`, 512 com transparência, subido em 14/12/2026 com OK do usuário: `MineConfig.Fragment.Image` = rbxassetid://82467256876987; vazio = emoji 🗺️): só existe na mina (`data.MineFragments` = raridade → quantos, até 5; não é item da mochila). Sai como um item a mais na lista dos itens, com a chance da raridade INTEIRA dele (a de `Chances.Items` da profundidade), só enquanto faltam: **com os 5 juntos não sai mais** (some da lista e o balão diz "Fragmentos daqui completos"; no sorteio, no máximo o que falta). Prof. 1 dá o Lendário, 2 o Mítico, 3 o Prismático; 5 liberam a seguinte (`FragmentsToUnlock`, `MineConfig.unlocked`/`deepestUnlocked`/`fragmentDrop`). Aviso "🗺️ Profundidade N liberada!" no "Pegar". Não zera no rebirth (escolha minha).
  - Conta (todos voltando, 3 carrinhos, rebirth 0): prof. 1 2,8% por item = ~20 expedições para 5; prof. 2 1,4% = ~24; prof. 3 1,0% = ~18 (~62 expedições, ~186 h para abrir tudo). Prismático nos itens: 0,33% na 1 >> 1,5% na 4. Conferir: `lune run tools/battlesim/mine_depths_check [rebirths]`.
- Janela de escolher brainrot do carrinho: ordena e mostra **"↩ X% de voltar"** na profundidade escolhida (saíram os botões Itens/Diamantes); "Profundidade N" no alto à direita (`MineController:SetDepth`).
- Saíram do `MineConfig`: `Expedition.Diamonds/CoinHours/CoinMultiplier/Amount/Luck`, `points`, `rolls`, `diamonds`, `diamondParts`, `coins` e a Sorte por brainrot.

#### Expedição (19/11/2026)
- **10/12/2026** (pedido do usuário): diamantes base **74 por raridade** (um terço a menos; era 111): Comum 74 … Prismático 518. Moedas **9×** as de 3 h no pedestal (`CoinMultiplier`, o triplo; era 3×).
- **Todos os prêmios juntos** (05/12/2026, pedido do usuário; vale por cima do que as linhas de baixo dizem de abas e de escolher): não escolhe mais Itens, Diamantes ou Caixas. Cada brainrot traz TUDO: 💎 + 💰 + itens + caixas (`MineConfig.haul(brainrot, item)` = `diamonds` + `coins` + `rolls("Items")` + Lupa/Capacete + `rolls("Crates")` + Lupa/Capacete), tirado na saída (`Members[] = { Id, Cart, Return, Gear, Diamonds, Coins, Items, Crates, Luck }`). Remote `MineStartExpedition`(itens) só com os itens de expedição. Saíram `Expedition.Kinds/KindInfo/DefaultKind`, `gearLoot` (a Bolsa já entra em `diamonds`/`coins`) e `gearUseful`. Expedição que já estava andando no update paga como era (`member.Kind`; o `claim` e o `speedUpFull` entendem os dois formatos). Diamantes base **111 por raridade** (era 333; "dois terços a menos"): Comum 111 … Prismático 777; Prismático perfeito Arco-íris 3.338 (sem Bolsa). Acelerar fica mais caro porque conta tudo o que vem (3 Prismáticos perfeitos: ~120K 💎 cheio).
  - Janela: no lugar das abas, a caixa "VAI TRAZER" maior com 4 pílulas (💎, 💰, 🧪 itens, 📦 caixas; balão: partes dos 💎, conta das moedas, do que a quantidade depende) e embaixo as chances, primeiro dos itens e depois das caixas, rolando. Subtítulo "Cada brainrot traz itens, diamantes, moedas e caixas". Rodapé soma tudo. Descrições da Lupa, Capacete e Bolsa sem "em qualquer prêmio".
- Pedido do usuário: botão "Iniciar expedição" no centro de baixo com a câmera na mina (`Client/Controllers/MineExpeditionController`, tela `MineExpeditionHud`). Menos de 3 brainrots nos carrinhos = pergunta "Iniciar com apenas X brainrots?" (`ConfirmDialog`).
- Janela (refeita em 19/11/2026, pedido do usuário: "mais bonita e elegante", tudo à vista): faixa de cima com "⛏️ Expedição" em degradê dourado e "⏱ 3 horas"; 3 cartões lado a lado, um por carrinho (vazio = cartão apagado): palco com degradê e o brainrot de corpo inteiro no idle, nome na cor da raridade, "Nv · Força na mina", abas 🧪 Itens / 💎 Diamantes / 📦 Caixas (a escolhida cheia na cor dela) e a caixa "VAI TRAZER" sempre à vista (diamantes de X a Y, ou quantos itens/caixas + as 4 chances maiores). Rodapé: total dos 3 + "Começar expedição" → remote `MineStartExpedition`(tipo de cada carrinho). Prêmios: cartõezinhos em grade que rola (25/11/2026: muitos itens passavam da janela) + "Pegar".
- Dura `MineConfig.Expedition.Duration` (3 horas). Começou: os carrinhos saem para a direita da câmera, devagar e acelerando (`MineConfig.Travel`, `MineController:Depart`), e fica só "Expedição em andamento" com os pontinhos (como a tela de carregamento) e "Volta em H:MM:SS" no meio da tela (o botão some).
- Voltou (19/11/2026, pedido do usuário: sem botão de coletar): com a câmera na mina pega sozinho (`MineClaimExpedition`; diamantes no saldo, itens e caixas em `data.Items`) e abre a tela dos prêmios; "Pegar" (ou ✖) fecha e os carrinhos voltam pela esquerda, freando (`MineController:Arrive`). Fora da mina: bolinha `NotifyHud` no ícone da picareta; entrar já mostra os prêmios (espera a tela preta "Carregando..."). Entrar com expedição andando = carrinhos já fora (`MineController:SetAway`).
- Prêmios (19/11/2026, 2ª versão, regras do usuário; `MineConfig.Expedition`): **Diamantes** (26/11/2026, pedido do usuário; era 75% do máximo de diamantes dele) = soma fixa (`MineConfig.Expedition.Diamonds`, `MineConfig.diamonds`/`diamondParts`). **30/11/2026 (pedido do usuário, vale por cima do resto): só a raridade é a BASE** (**111 por raridade desde 05/12/2026**, dois terços a menos, Comum 111 … Prismático 777; **333 de 03/12 a 05/12/2026**, pedido do usuário: um terço a menos, Comum 333 … Prismático 2.331; era 500, Comum 500 … Prismático 3500, e os números de melhor/mais fraco abaixo são dessa época: hoje dão ~2/3 deles); o resto é % da base, somado: +20% por estrela, +20% a cada 90% de tamanho, +5% a cada 25 níveis, +7% a cada 10% de teto de talento na MÉDIA de Vida, Ataque e Velocidade (até 100%); a mutação também é % da base, somada junto (Dourado +40%, Arco-íris +80%; eram 25% e 50% até o fim do dia 30/11); depois × a Bolsa do Minerador (+50%). Máximo = base × 4,3 (3★ +60%, 400% +80%, nível 200 +40%, teto 100 +70%, Arco-íris +80%). Melhor de cada raridade (3★ 400% nível 200 teto 100, sem / Dourado / Arco-íris): Comum 1.750 / 1.950 / 2.150, Incomum 3.500 / 3.900 / 4.300, Raro 5.250 / 5.850 / 6.450, Épico 7.000 / 7.800 / 8.600, Lendário 8.750 / 9.750 / 10.750, Mítico 10.500 / 11.700 / 12.900, Prismático 12.250 / 13.650 / 15.050 (22.575 com a Bolsa). Mais fraco (0★ 0% nível 1 teto 20) = base × 1,14: Comum 570 … Prismático 3.990. (Histórico do mesmo dia: mutação fixa → %; estrela fixa → %; tamanho 250 → 200 e nível 125 → 100; o máximo foi 12.250 → 14.625 → 16.200 → 15.240 → 18.375 → 14.000 (mutação só da base) → 15.050 (Dourado 40%, Arco-íris 80%). Antes: 28/11 tudo pela metade, eram 1000/2000/2500 e 5000/500/250/250; 26/11 o melhor dava 43.200.) Mais 3× as moedas de 3 h no pedestal (era 2×). **Itens/Caixas**: quantidade por pontos (19/11/2026, `MineConfig.points`/`rolls`, `Expedition.Amount`): +1 com soma dos talentos MÁXIMOS ≥ 220, +1 com tamanho ≥ 300%, +1 com nível ≥ 90 (máx. 3) + raridade (`RarityAdd`: Comum/Incomum +1, Raro/Épico +2, Lendário/Mítico +3, Prismático +4) + estrelas acumulando (`StarAdd` 1/2/2: 1★ +1, 2★ +3, 3★ +5) = itens (Prismático perfeito 12); caixas = itens ÷ 2 para baixo + 1 (máx. 7); Lupa/Capacete somam depois, nos dois (19/11/2026; antes era pontos × % da raridade). Raridade sorteada por `RarityChance` (Comum 77 / Incomum 13 / Raro 7 / Épico 2 / Lendário 1 / Mítico 1 / Prismático 0,4% desde 04/12/2026 (eram 74,6 / … / Épico 3 / Lendário 2); caixa não tem Mítico nem Prismático, então as caixas dão 77/13/7/2/1%; só das caixas desde 28/11/2026: os ITENS usam `ItemRarityChance` = Comum 75 / Incomum 13,1 / Raro 7,1 / Épico 3,05 / Lendário 2,05 / Mítico 0,5 / Prismático 0,2, pedido do usuário: Mítico e Prismático pela metade, o resto mais no Comum; raridade sem item na loja sai da conta, as outras voltam a 100%; itens da raridade dividem por igual) com a **Sorte da mina** do brainrot pela regra da Sorte de ovo/caixa (`EggOdds.fromWeights`): raridade 0/5/10/15/45/100/200%, nível até 30% (200), talento ATUAL até 15% por atributo (×3), tamanho até 50% (400%), estrelas 0/15/40/80% (`MineConfig.luck`). Quantidade, diamantes e Sorte ficam guardados na saída (`Members[].Amount`/`Luck`). Cartão: "Nv · 🍀 Sorte na mina +X%" com balão das partes.
- Durante a expedição o brainrot sai do time, do pedestal e da academia e não pode voltar a nada disso, nem fundir, vender ou deletar (`MineConfig.busy`, checado no Team/Showcase/Gym/Fusion/BrainrotService). Mochila: "Na mina" em branco com borda preta no topo do cartão (`MineTag`). Os carrinhos ficam trancados até pegar os prêmios.
- **Chance de retorno** (19/11/2026, pedido do usuário; `MineConfig.Expedition.Return`, `MineConfig.returnChance`): base pela raridade (Comum 0%, Incomum 3%, Raro 6%, Épico 10%, Lendário 15%, Mítico 25%, Prismático 35%; desde 23/11/2026, eram 30% e 45%) + mutação (Dourado +5%, Arco-íris +15%) + 1% a cada 20 níveis (até 10%) + 7% por estrela (até 21%) + 1% a cada 8 pontos na média dos talentos MÁXIMOS (até 12%) + 1% a cada 30% de tamanho (até 13%), no máximo 100% (2ª versão, 19/11/2026). Guardada na saída (`Members[].Return`). Na coleta o resultado fica em `data.MineExpedition.Results` (prêmios sorteados + quem voltou) até o "Pegar"; **os prêmios só são pagos no "Pegar"** (23/11/2026, pedido do usuário; marca `Unpaid` no resultado, os de antes já tinham sido pagos). Tela do fim: "QUEM RETORNOU" (um cartão por brainrot: ✅ Voltou, ou cinza com 💀 "Não voltou" e botão "Salvar · 💎 N" → `MineRescue`; preços `Return.RescueCost` desde 04/12/2026: Comum 500, Incomum 1.000, Raro 2.500, Épico 5.000, Lendário 7.500, Mítico 15.000, Prismático 20.000 (23/11 a 04/12: 100/250/500/1.000/2.500/10.000/20.000)) e "PRÊMIOS". "Pegar" → `MineCollectExpedition` (pergunta antes se alguém não foi salvo): quem não foi salvo é apagado (`BrainrotService:Remove`, artefatos voltam). Até lá TODOS da expedição continuam "Na mina" e presos (`MineConfig.busy`, 23/11/2026: antes quem voltou ficava livre no fim), e quem não voltou não morre de verdade antes do "Pegar" e os carrinhos trancados; fechar a tela por outra janela = ela abre sozinha de novo quando a outra fechar; sair do jogo = a tela volta ao entrar na mina. Cartão: linha "Chance de retorno X%" de vermelho (0%) a amarelo a verde (100%) (`MineConfig.returnColor`), balão com a conta. Avisos: ao pôr Mítico/Prismático no carrinho (`WarnRarities`) e ao começar, se alguém tem menos de 100% (lista com a chance de cada um + linha a mais para Mítico/Prismático).
- Cartões do fim da expedição (21/11/2026, pedido do usuário): selo de estrelas + ícone da mutação no canto do palco (`StarBadge.apply`) e modelo com a mutação (`BrainrotModel.forBrainrot`), também no que não voltou (💀). Lê o brainrot da mochila (ainda existe até o "Pegar"); o resultado guarda `Stars`/`Mutation` de reserva.
- Dado `data.MineExpedition` = `{}` ou `{ StartedAt, EndsAt, Members = { { Id, Cart, Return, Gear, Diamonds, Coins, Items, Crates, Luck } } }` (antes de 05/12/2026: `Kind`, `Amount`, `Extra*`). O Rebirth zera.
- Atalho: `PlayerGui.MineExpedition:SetAttribute("Open", true)`.

#### Falta
- Teste do usuário (PC e celular).
- Números certos dos prêmios da expedição (usuário) e a mutação no score.
- 19/11/2026: botão vermelho "Remover todos" no centro do topo da mina (`MineExpeditionController`, `CLEAR_TOP`): tira os brainrots dos 3 carrinhos; só aparece sem expedição e com alguém nos carrinhos.

- Acelerar o tempo (19/11/2026): botão verde embaixo de "Expedição em andamento", remote `MineSpeedUp`, preço `MineConfig.speedUpCost(expedição, faltando)`. Desde 24/11/2026 (pedido do usuário; era 20K 💎 caindo até 1K): preço cheio pelo que a expedição vai trazer (`speedUpFull`, pelos `Members[].Amount` tirados na saída): 1.850 💎 a cada 1.000 💎 (era 1.500 no mesmo dia), 1.000 por item, 2.000 por caixa (as do item de expedição também); cheio com a expedição inteira faltando, cai em linha reta até o cheio ÷ 15 com 10 min faltando e fica assim (`Expedition.SpeedUp`).
- **Cancelar expedição** (08/12/2026, pedido do usuário): botão vermelho embaixo do "Acelerar o tempo" → janela de confirmação ("Você não vai ganhar nada", "Todos os brainrots voltam", itens de expedição usados não voltam) → remote `MineCancelExpedition` (`MineService` `cancel`; só com a expedição andando, sem resultado): `data.MineExpedition` = {}, carrinhos destrancam com os mesmos brainrots e voltam pela esquerda (`MineController:Arrive`).

- Itens de expedição (19/11/2026, pedido do usuário): `ShopConfig.MineItems` com `Effect.Type = "ExpeditionGear"` (`ReturnBonus` = +% de chance de retorno); nenhuma loja vende, só saem da expedição (prêmio Itens, `MineConfig.chances`; até 14/12/2026 saíam também dos baús, pesca inclusa, e saíram da `ShopConfig.chestPool` a pedido do usuário); ficam na mochila, mas o "Usar" recusa. Lanterna 🏮 (Épica, `MineLantern`, +10%), Lupa do Pesquisador 🔍 (Rara, `MineMagnifier`, +1 item ou caixa), Capacete de Mineração ⛑️ (Lendário, `MineHelmet`, +3) e Mapa da Mina 🗺️ (Mítico, `MineMap`, +25%; nome meu), 19/11/2026. **Óleo de rodinha** 🛢️ (Raro, `MineOil`, 14/12/2026, pedido do usuário): `TimeCut` 10 = expedição 10% mais curta; cada óleo nos carrinhos com brainrot soma, junto com o rebirth (`MineConfig.expeditionDuration(rebirths, gear)`, corte máximo 90%); o tempo no alto da janela muda na hora (`ui.refreshDuration`). `AmountBonus` = +N itens/caixas no carrinho (não vale para diamantes), por `MineConfig.rollsWithGear`; texto do efeito por `MineConfig.gearText`. Cada cartão da expedição tem o lugar de item (quadrado no canto de cima à direita): clicar abre um mini menu (`openGearMenu`) com os itens de expedição que você tem livres ("Vazio" se nenhum) e "Tirar" quando já tem um posto; `ui.gear` = carrinho → item. Gastos na saída: `MineStartExpedition`(tipos, itens), `MineConfig.gear`/`gearList`/`returnWithGear`, `Members[].Gear`.
- 20/11/2026 (pedido do usuário):
  - Aba Diamantes traz **moedas também**: `MineConfig.coins` = `CoinMultiplier` (2) × o que o brainrot geraria num pedestal em `CoinHours` (3) horas (`Gold.perSecond`, sem o multiplicador de moedas do jogador). Tirado na saída (`member.Coins`), pago direto no saldo no fim (prêmio `Coins`). Aba escrita "💎 Diamantes / 💰 Moedas" (`KindInfo.Diamonds.Tab`).
  - Itens de expedição valem em QUALQUER aba (a trava por aba foi tirada no mesmo dia, pedido do usuário). Lupa e Capacete = +1/+3 **caixas** sempre (`MineConfig.gearCrates`, `member.ExtraCrates`), mesmo em Itens ou Diamantes, sorteadas com a Sorte da mina do brainrot que leva o item. A Bolsa pode ir em qualquer aba, mas só faz algo na aba Diamantes (aviso "Só faz algo na aba Diamantes" no menu, `gearUseful`).
  - Item novo **Bolsa do Minerador** 💰 (`MineBag`, Lendário, `ShopConfig.MineItems`, `LootBonus` 100): +100% de moedas e diamantes trazidos (desde 28/11/2026, pedido do usuário: diamantes +50%, `DiamondLootBonus` 50; moedas continuam +100%; desde 04/12/2026 moedas +75%; **desde 14/12/2026 +100% de moedas e +100% de diamantes**, `LootBonus` 100 e `DiamondLootBonus` 100, pedido do usuário). Sai das expedições na aba Itens, como os outros itens da mina.
  - 24/11/2026 (pedido do usuário): **Lupa** Rara >> Incomum e +1 caixa **e +2 itens**; **Capacete** +3 caixas **e +3 itens** (`ItemBonus`, `MineConfig.gearItems`, `member.ExtraItems`: itens sorteados com a Sorte da mina do brainrot, em qualquer aba). **Bolsa** vale em qualquer aba: em Itens/Caixas o brainrot traz também 100% dos diamantes e moedas que traria na aba Diamantes (`MineConfig.gearLoot`, `member.ExtraDiamonds/ExtraCoins`, tirados na saída); na aba Diamantes continua dobrando. O aviso "Só faz algo na aba Diamantes" não aparece mais (`gearUseful`). Cartão e total mostram os itens e os 💎/💰 a mais.
- Trevo do HUD (20/11/2026, pedido do usuário): o balão mostra também a Sorte de mina e a chance de mutação do jogador com as fontes (hoje só o rebirth; `CurrencyHudController`). Não muda o número do chip.

- **16/12/2026 (pedido do usuário; vale por cima das linhas de baixo): a Mina abre ao completar o Inferno da Torre pela 1ª vez**, sem precisar do rebirth, junto com o [Chefão da Torre](pve.md) e o [Abismo](pve.md) (`MineConfig.open` = `TowerConfig.endgameOpen` ou expedição guardada). A janela do rebirth não diz mais "Libera a Mina"; a recompensa do Inferno diz "🔓 Libera o Super chefe, o Abismo e a Mina".
- 14/12/2026 (velho desde 16/12/2026): a Mina só abria depois do primeiro rebirth (`MineConfig.open(dados)` = `Rebirths` ≥ `MineConfig.OpenRebirths` (1), ou expedição ainda guardada em `MineExpedition` para ninguém perder o prêmio; ícone da picareta escondido, `MineSetCart`/`MineStartExpedition` recusam com `MineConfig.LockedText`). Quem usou a mina antes sem rebirth perde o ícone depois de pegar a expedição. A missão "Mande uma expedição na Mina" saiu ([Missões](metas.md)); a janela do rebirth mostra "⛏️ Libera a Mina" no primeiro.
- 21/11/2026: ícone da picareta só depois do prêmio da missão "Chegue a 5 níveis de Skills" ([Missões](metas.md), `MissionRules.mineUnlocked`); quem já tinha expedição ou carrinho continua vendo. `MineSetCart`/`MineStartExpedition` recusam antes.
- Itens de expedição (22/11/2026, pedido do usuário): mouse em cima de um item do mini menu mostra o que ele faz (nome, `Description` do `ShopConfig` e "Clique para pôr"); com item posto, botão vermelho "remover" embaixo do lugar do item. O balão do que estava embaixo do menu não abre mais: o `HoverTip` ignora alvo coberto por peça `Active` (`GetGuiObjectsAtPosition`), em todo o jogo.
- Janela de escolher brainrot do carrinho (24/11/2026, pedido do usuário): botões **🧪 Itens** (padrão) e **💎 Diamantes** no alto à direita (`picker.sort`, `MineController`): a lista vem primeiro com quem traz mais itens (`MineConfig.rolls("Items")`) ou mais diamantes (`MineConfig.diamonds`, sem item de expedição), depois raridade e Poder; cada cartão mostra embaixo "🧪 N itens" ou "💎 N".

#### Carrinho sem expedição não trava (26/11/2026, pedido do usuário)
- Brainrot só no carrinho, sem expedição começada: **não** aparece "Na mina" (mochila, Fusão, Correio) e pode ser usado em tudo (Correio e rebirth também; o rebirth zera os carrinhos).
- Ele sai do carrinho sozinho quando vai para outro lugar: time ou academia (`DataService.Changed` de `Team`/`GymBrainrots`), pedestal (`Slot`), base de uma fusão (`FusionService` chama `MineService:ReleaseCart`); se sumir (vendido, cópia de fusão, apagado), sai como antes.
- Só a CHEGADA conta, nunca o estar lá (26/11/2026, bug: os 💎 do pedestal mudam o brainrot a cada poucos segundos e o `Team` é gravado de novo à toa, então quem já estava no pedestal/time saía do carrinho segundos depois). O `MineService` guarda uma foto por jogador (`placed`: `Slot` por id, ids do time e da academia, tirada no `ProfileLoaded`) e só tira quem não estava lá antes. Pôr no carrinho (26/11/2026, pedido do usuário) tira na hora do time, do pedestal e da academia (`release` no `MineSetCart`, depois `FillFreeSlots`), e o que escolhe sozinho (`FillFreeSlots`/`bestStored`, "Expor" melhores, "Equipar melhores") pula quem está num carrinho (`MineConfig.cartOf`). Preset do time e pôr à mão continuam tirando do carrinho.
- Com expedição andando ou esperando o "Pegar" nada sai (carrinhos trancados; `ReleaseCart` não faz nada). A expedição agora é gravada ANTES de tirar os brainrots do time/pedestal/academia, para o `FillFreeSlots` não pôr um deles de volta num pedestal.
- Na janela de escolher do carrinho, quem está em outro carrinho mostra "⛏️ Num carrinho" (era "Na mina").

#### Travada ao abrir o carrinho e ao pôr nele (26/11/2026, bug do usuário)
- Pôr no carrinho travava uns 2 s: o servidor muda carrinho, time, academia e pedestais (cada um chega separado) e a janela, ainda aberta, refazia a lista inteira a cada mudança. Agora a janela fecha ANTES de pedir (se o servidor recusar, abre de novo) e várias mudanças no mesmo quadro viram um redesenho só (`picker.refillQueued`, `task.delay(0)`).
- Abrir o carrinho com 150 brainrots dava um quadro de ~340 ms: os cartões são montados fora da tela e entram na grade prontos, 24 por quadro (`picker.perFrame`; `picker.fillGen` para o redesenho antigo quando começa outro).
- Medido no Play (150 brainrots, 12 pedestais): abrir 337 ms >> 64 ms no pior quadro; pôr um brainrot do pedestal no carrinho = 21 ms no pior quadro. Ver Desempenho.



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
