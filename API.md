# Brainrot Simulator — API pública

Simulador das lutas do **Brainrot Fighter** (Roblox). O motor é o mesmo código Luau do jogo (`engine.luau`), então o
resultado é o mesmo do jogo. Não tem servidor: tudo roda no navegador (ou no seu terminal, com o Lune).

> **Full game API:** everything else about the game (systems, events, shops, economy, every config number) is in
> [`game/`](game/README.md): start at `game/index.json` or `game/llms.txt`. Static files, separate from the simulator.
>
> **For AI agents (English summary):** this is a static site. Modes: 3v3 PvP fight, Piñata, `"Mode": "Tower"`
> (full Inferno climb, floors 181–210, with `Rebirths` 0–15) and `"Mode": "Dungeon"` (5000 Portal Dungeon fights,
> `Difficulty` 1–3: cards that took your team deepest, enemies that hit hardest, your team's damage) and `"Mode": "Super"`
> (the Tower's rotating Super boss: pick `Boss` ability, Prismatic `Species` and `Difficulty` 1–4; win rate). Three ways to use it:
> 1. **Static data:** `GET data.json` → species, artifacts, rarities, mutations, limits (no JavaScript needed).
> 2. **Browser page:** open `api.html?q=<URL-encoded JSON request>`; when `document.body.dataset.done == "1"` the
>    result JSON is in `<pre id="result">`. `api.html?cmd=data` returns the same as `data.json`.
>    From JavaScript on that page: `await window.BrainrotSim.run(request)` / `await window.BrainrotSim.data()`.
> 3. **Local (no browser):** download `engine.luau` and `cli.luau`, install [Lune](https://lune-org.github.io/docs),
>    then `lune run cli.luau run request.json`.
> Request/response format below. Species and artifact ids come from `data.json`.
>
> **Roles ("only tanks", "AoE team"...):** filter species by `Species[].Tags` (`Tank`, `AoE`, `SingleTarget`, `MultiHit`,
> `Ranged`, `Back`; meanings in the top-level `Tags[]`). A species can have several tags; `["None"]` = no role. Do NOT use `Species[].Role`: it is
> an old field and does not match the real roles.

## O que ele simula

- **Luta 3x3 do PvP** (Arena Ranqueada, em tempo real): time A contra time B, centenas de lutas com sementes diferentes.
- **Piñata Absurda** (`Mode = "Pinata"`): dano do time A no burro do evento do Coliseu.

- **Torre: Inferno** (`Mode = "Tower"`): a subida inteira do Inferno com os inimigos de 0 a 15 rebirths.
- **Portal da Masmorra** (`Mode = "Dungeon"`): `Fights` lutas (padrão 5.000) da masmorra (Fácil, Médio ou Difícil), descida atrás de
  descida, com as cartas do jogo escolhidas como um jogador (maior raridade primeiro): quais cartas levaram o seu time mais longe, quais inimigos te dão
  mais dano e o dano do seu time.
- **Super chefe** (`Mode = "Super"`): o chefe do rodízio da Torre sozinho contra o seu time. O jogo sorteia o brainrot
  do chefe a cada rodízio (pelo `Random` do Roblox, que o site não repete): escolha a habilidade, o brainrot e a dificuldade.

Não entram: árvore de skills do dono na luta 3x3 e na Piñata, Abismo.

## Pedido (`run`)

```json
{
  "Runs": 200,
  "Teams": {
    "A": {
      "1": { "Species": "PaPaPimPaPaPum", "Level": 200, "Stars": 3, "Talent": 100, "Mutation": "Rainbow",
             "Artifact": "Heart_Secret", "Artifact2": "Torch_Secret" },
      "2": { "Species": "TralaleroTralala", "Level": 200, "Stars": 3 }
    },
    "B": {
      "1": { "Species": "TungTungTungSahur", "Level": 200, "Stars": 3 }
    }
  }
}
```

| Campo | O que é |
|---|---|
| `Runs` | quantas lutas (1–2000; Piñata 1–500) |
| `Teams.A` / `Teams.B` | lugares `"1"`, `"2"`, `"3"` (o 1 fica na frente) |
| `Species` | id da espécie (`data.json` → `Species[].Id`; só Épico para cima) |
| `Level` | 1 até `MaxLevel` |
| `Stars` | 0 até `MaxStars` (a habilidade cresce com as estrelas) |
| `Talent` | % de talento nos 3 atributos, 0 até `MaxTalent` |
| `Mutation` | `data.json` → `Mutations[].Id` (ex.: `Golden`, `Rainbow`) ou vazio. Espécie com `DefaultMutation` (Beegy) nunca é normal: vazio = `Golden` |
| `Artifact`, `Artifact2` | `data.json` → `Artifacts[].Id` (ex.: `Heart_Secret` = Carapaça de Dziga Prismática) |

Torre (Inferno, andares 181–210): `{ "Mode": "Tower", "Rebirths": 10, "Runs": 1, "Skills": true, "Seed": 123, "Teams": { "A": { ... } } }`
(`Rebirths` 0–15 = exatamente os mesmos inimigos do jogo naquele número de rebirths; `Runs` 1–50 subidas; `Skills` = árvore de skills de combate
inteira, padrão `true`; `Seed` opcional; brainrots também aceitam `Size` 0–400). Vida passa de um andar para o outro e
cada vitória cura 15% (50% depois do mini chefe), igual ao jogo.

Masmorra: `{ "Mode": "Dungeon", "Difficulty": 3, "Fights": 5000, "Skills": true, "Seed": 123, "Teams": { "A": { ... } } }`
(`Difficulty` 1 = Fácil, 2 = Médio, 3 = Difícil; `Fights` 1–100000, padrão 5000; lugar `"1"` = Tanque, `"2"` = Lutador,
`"3"` = Assassino; `Skills` = árvore de skills de combate inteira, padrão `true`). Opcional `Session` (texto) + `Step`:
cada chamada luta só `Step` lutas e responde `{ "Done": false, "Fights", "Total" }`; chamar de novo com a mesma
`Session` até vir `Done = true` (o site usa para a barra de progresso).

Super chefe: `{ "Mode": "Super", "Boss": "EndlessFury", "Species": "PrrPrrAquapim", "Difficulty": 4, "Runs": 200, "Skills": true, "Teams": { "A": { ... } } }`
(`Boss` = `data.json` → `Super.Skills[].Id`; `Species` = `Super.Species[].Id` (Prismáticos); `Difficulty` 1 = Fácil,
2 = Médio, 3 = Difícil, 4 = Expert; `Runs` 1–1000). Resposta: `Wins`, `Runs`, `AvgTurns`, `FastestWin`, `BossHpLeft`
(Vida média do chefe nas derrotas), `Boss` (stats, Poder, artefatos), `MyPower`, `Units[]` (dano médio por luta).

Piñata: `{ "Mode": "Pinata", "Runs": 50, "Duration": 60, "Reduction": 0.5, "Teams": { "A": { ... } } }`
(`Duration` e `Reduction` são opcionais; padrão = os do jogo).

## Resposta

Luta:

```json
{
  "Runs": 200, "Failures": 0,
  "Wins": { "A": 140, "B": 58 }, "Draws": 2,
  "AvgSeconds": 23.4,
  "Reasons": { "KO": 200 },
  "Units": [
    { "Key": "A1", "Side": "A", "Slot": 1, "Species": "...", "MaxHp": 0, "Atk": 0, "Spd": 0,
      "Dealt": 0, "Taken": 0, "Healed": 0, "Survived": 0.7 }
  ]
}
```

`Dealt`/`Taken`/`Healed` = média por luta; `Survived` = fração das lutas em que ele terminou vivo.

Piñata: `Total`, `Best`, `Worst`, `Dps`, `Goal`, `Goals` e `Units[]` (`Total`, `Basic`, `Skill`, `Goes`, `Jakalopita`, `Poison`, `Hits`, `Dps`).

Torre: `Wins` (subidas que passaram), `Stops` (andar → quantas caíram nele) e `Climb` = a 1ª subida: `StoppedAt` (nil =
passou), `Floors[]` (`Floor`, `Won`, `Hp` = fração da Vida de cada lugar depois do andar), `Units[]` (`Dealt`, `Taken`,
`Healed`, `FellAt`) e `TopEnemies[]` (os 10 inimigos que mais te bateram: `Floor`, `Species`, `Name` do chefe, `Dealt`).

Masmorra (`Done = true`): `Fights`, `Wins`, `WinRate` (por luta), `Descents` (descidas que caíram), `AvgDepth` (sala
média em que caiu), `Best`, `Guardians` (vencidos), `Unfinished` (sala da última descida, se ainda estava de pé),
`Deaths[]` (`Room`, `Count`), `Rooms[]` (`Room`, `Fights`, `Wins`), `Cards[]` (`Id`, `Name`, `Target`, `Picks`, `Runs`
= descidas que caíram tendo pego a carta, `AvgDepth`/`MaxDepth` = sala média/mais funda em que elas caíram, `Without` =
sala média das descidas que venceram o mesmo Guardião sem ela, `Gain` = salas a mais, `Enough` = 5+ descidas para
comparar; ordem = ranking por `Gain`), `Enemies[]` (`Species`, `Name`, `Rarity`, `Guardian`,
`Fights`, `Dealt` total, `Avg` por luta, `Best` maior numa luta) e `Team[]` (`Slot`, `Role`, `Fights`, `Dealt`, `Taken`,
`Healed` = totais, `Falls` = vezes que caiu).

Erro: `{ "Error": "mensagem" }`.

## Dados (`data`)

`data.json` (ou `api.html?cmd=data`, ou `lune run cli.luau data`):
`Species[]` (Id, Name, Rarity, `Tags`, Role, Base, `DefaultMutation` = nunca é normal, `PassiveByStars` = texto da habilidade com 0..3★), `Artifacts[]`
(Id, Name, Rarity, Value, Description), `Mutations[]`, `Rarities[]`, `MaxLevel`, `MaxStars`, `MaxTalent`, `Pinata`, `Dungeon` (`Difficulties[]` com `Recommended`,
`Roles[]`, `Fights`), `Super` (`Skills[]`, `Species[]`, `Difficulties[]`, `Powers` = espécie → Poder do chefe em cada dificuldade).

### Papéis na luta (`Tags`)

"Só com tanks", "time de dano em área"... = filtrar `Species[].Tags` (nomes e descrições em `Tags[]` do `data.json`):

| Tag | O que é |
|---|---|
| `Tank` | Tanque: aguenta pancada (muita Vida, redução, escudo, espinhos ou cura) |
| `AoE` | Área: dano em vários inimigos |
| `SingleTarget` | Alvo único: dano forte num alvo só |
| `MultiHit` | Vários golpes num ataque; combina com a Jakalopita |
| `Ranged` | À distância: fica no lugar `"3"` e só usa artefato de dano |
| `Back` | Fundo (Sharex): fraco na frente, sempre no lugar `"3"`, atrás até do `Ranged` |

- Um brainrot pode ter mais de uma tag (Boneca Ambalabu = `Tank` + `AoE`) ou nenhuma (`["None"]`).
- As tags não mudam dano nem Vida. Dizem o papel de cada um.
- Na luta 3x3 nada é escolhido pelas tags: os lugares e artefatos são os do pedido.
- Nos inimigos da Torre e da Masmorra, elas decidem a fila e os artefatos, igual ao jogo.
- `Role` é um campo antigo e **não** serve para isso: nele o Bombardiro é `Tank` (o papel dele é `AoE`) e o Blueberrini é
  `Fighter` (o papel dele é `Tank`).

## Exemplo de link

```
api.html?q=%7B%22Runs%22%3A100%2C%22Teams%22%3A%7B%22A%22%3A%7B%221%22%3A%7B%22Species%22%3A%22TungTungTungSahur%22%2C%22Level%22%3A200%2C%22Stars%22%3A3%7D%7D%2C%22B%22%3A%7B%221%22%3A%7B%22Species%22%3A%22BrrBrrPatapim%22%2C%22Level%22%3A200%2C%22Stars%22%3A3%7D%7D%7D%7D
```

Em JavaScript: `"api.html?q=" + encodeURIComponent(JSON.stringify(pedido))`.
