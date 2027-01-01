# Brainrot Fighter — API do jogo completo

> **For AI agents:** static files describing the whole Roblox game Brainrot Fighter (rules, systems, events, shops,
> every number). Start at `index.json` (or this file), read `fluxo.md` (game flow), then each topic's `.md` guide
> and its `data/*.json`. JSON files are the source of truth (generated from the game's config at build time);
> guide notes are a dated changelog — newer lines win. Text is in Portuguese. One-file versions: `everything.md`
> (all guides) and `all-data.json` (all configs). Battle outcomes: use the simulator API (`../API.md`).

Versão do jogo: 99b3da4 2026-12-24 · montado em 2027-01-01T12:49:20.591071300+00:00

## Tópicos

- **[Fluxo do jogo (visão geral)](fluxo.md)** — O que é o jogo, o caminho do jogador do 1º minuto ao fim, moedas, agenda global e onde fica cada coisa no mapa.
- **[Brainrots (personagens)](brainrots.md)** — Espécies, raridades, stats, nível, talento, tamanho, estrelas e fusão, mutações, moedas/s e diamantes de cada um.
- **[Ovos, campo de ovos e Sorte](ovos.md)** — Todos os ovos e as chances, o campo de ovos do centro (Rush, Blitz, ovos mutados), Sorte e doação de ovo.
- **[Terreno, economia e progressão da conta](terreno.md)** — Pedestais, Cofre, casa e academia, tralhas, árvore de skills, moedas offline, Depósito e Rebirth.
- **[Combate (lutas, habilidades, artefatos, status)](combate.md)** — Como a luta por turnos e a luta em tempo real funcionam, crítico, esquiva, escudo, status, cargas, artefatos e as habilidades especiais.
- **[Torre, Super chefe, Abismo, Masmorra e Treino](pve.md)** — Todo o conteúdo contra o computador: as 7 dificuldades da Torre, o Super chefe que troca a cada 3 dias, o Abismo semanal, o Portal da Masmorra e o Treino.
- **[PvP (Ranqueado Solo, Arena Ranqueada e Duelo)](pvp.md)** — Elo, ranks, robôs, prêmios e regras do PvP.
- **[Eventos (Coliseu e ilha)](eventos.md)** — A agenda global, cada evento do Coliseu e da ilha (regras, ataques, tempos, prêmios), tacos e tralhas do Coliseu.
- **[Lojas e mercado](lojas.md)** — Máquina de Vendas, Loja de Caixas (artefatos e baús), Loja de Cosméticos e o Correio (mercado entre servidores).
- **[Pesca, Peixaria e mar](pesca.md)** — Píer, barra de força, minigame, peixes, baús e brainrots no anzol, iscas, roleta da Peixaria e o Tralalero do mar.
- **[Mina (expedições)](mina.md)** — Carrinhos, profundidades, prêmios, chance de retorno e fragmentos de mapa.
- **[Tutorial, missões, conquistas, Index e atualizações](metas.md)** — O que guia o jogador: tutorial, missões em ordem, conquistas, prêmios do Index e o histórico de atualizações.

## Arquivos

- [index.json](index.json): esta lista em JSON (tópicos, guias, dados)
- [everything.md](everything.md): todos os guias num arquivo só
- [all-data.json](all-data.json): todos os números num arquivo só
- `data/<Config>.json`: um arquivo por Config do jogo:
  - [AbyssConfig](data/AbyssConfig.json) (3 KB)
  - [AchievementConfig](data/AchievementConfig.json) (7 KB)
  - [AirdropConfig](data/AirdropConfig.json) (6 KB)
  - [ArenaBattleConfig](data/ArenaBattleConfig.json) (2 KB)
  - [ArenaConfig](data/ArenaConfig.json) (8 KB)
  - [ArtifactConfig](data/ArtifactConfig.json) (39 KB)
  - [BatBotConfig](data/BatBotConfig.json) (1 KB)
  - [BattleTagConfig](data/BattleTagConfig.json) (3 KB)
  - [BrainrotConfig](data/BrainrotConfig.json) (1 KB)
  - [BrawlConfig](data/BrawlConfig.json) (1 KB)
  - [CombatConfig](data/CombatConfig.json) (2 KB)
  - [CosmeticConfig](data/CosmeticConfig.json) (8 KB)
  - [DepotConfig](data/DepotConfig.json) (1 KB)
  - [DuelConfig](data/DuelConfig.json) (1 KB)
  - [DungeonConfig](data/DungeonConfig.json) (25 KB)
  - [EconomyConfig](data/EconomyConfig.json) (1 KB)
  - [EggConfig](data/EggConfig.json) (34 KB)
  - [EggFieldConfig](data/EggFieldConfig.json) (5 KB)
  - [EventConfig](data/EventConfig.json) (28 KB)
  - [FishConfig](data/FishConfig.json) (8 KB)
  - [FishWheelConfig](data/FishWheelConfig.json) (1 KB)
  - [FishingConfig](data/FishingConfig.json) (4 KB)
  - [FusionConfig](data/FusionConfig.json) (1 KB)
  - [GameConfig](data/GameConfig.json) (1 KB)
  - [GiftConfig](data/GiftConfig.json) (1 KB)
  - [GymConfig](data/GymConfig.json) (2 KB)
  - [HouseConfig](data/HouseConfig.json) (1 KB)
  - [IndexConfig](data/IndexConfig.json) (1 KB)
  - [JunkConfig](data/JunkConfig.json) (5 KB)
  - [KnockConfig](data/KnockConfig.json) (1 KB)
  - [LuckConfig](data/LuckConfig.json) (2 KB)
  - [MarketConfig](data/MarketConfig.json) (2 KB)
  - [MineConfig](data/MineConfig.json) (5 KB)
  - [MissionConfig](data/MissionConfig.json) (5 KB)
  - [MutationConfig](data/MutationConfig.json) (1 KB)
  - [PatchNotesConfig](data/PatchNotesConfig.json) (101 KB)
  - [PinataBestConfig](data/PinataBestConfig.json) (7 KB)
  - [RarityConfig](data/RarityConfig.json) (1 KB)
  - [RebirthConfig](data/RebirthConfig.json) (1 KB)
  - [SeaMonsterConfig](data/SeaMonsterConfig.json) (1 KB)
  - [SettingsConfig](data/SettingsConfig.json) (3 KB)
  - [ShopConfig](data/ShopConfig.json) (23 KB)
  - [ShowcaseConfig](data/ShowcaseConfig.json) (2 KB)
  - [SizeConfig](data/SizeConfig.json) (2 KB)
  - [SkillConfig](data/SkillConfig.json) (13 KB)
  - [SpeciesConfig](data/SpeciesConfig.json) (48 KB)
  - [StatusConfig](data/StatusConfig.json) (2 KB)
  - [TeleportConfig](data/TeleportConfig.json) (1 KB)
  - [TowerBossConfig](data/TowerBossConfig.json) (2 KB)
  - [TowerConfig](data/TowerConfig.json) (14 KB)
  - [TrainingConfig](data/TrainingConfig.json) (1 KB)
  - [TutorialConfig](data/TutorialConfig.json) (1 KB)
  - [UpgradeConfig](data/UpgradeConfig.json) (1 KB)

## Como ler os JSON

- Raridades por id: `Common` Comum, `Uncommon` Incomum, `Rare` Raro, `Epic` Épico, `Legendary` Lendário, `Mythic` Mítico, `Secret` **Prismático**.
- Frações (0,25) costumam ser porcentagens (25%); tempos em segundos; distâncias em studs (1 stud ≈ 28 cm).
- Cores viram `#rrggbb`; imagens, sons e modelos não vão (só o visual).
- Fórmulas que estão no código (não nos Configs) são explicadas no texto dos guias.
