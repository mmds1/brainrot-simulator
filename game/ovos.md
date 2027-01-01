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
