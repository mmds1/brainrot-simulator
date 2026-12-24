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
