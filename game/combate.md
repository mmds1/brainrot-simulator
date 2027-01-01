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
