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
