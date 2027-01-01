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
