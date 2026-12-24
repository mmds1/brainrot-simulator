-- Simulador de lutas 3x3 (Brainrot Fighter). Gerado por tools/battlesim/build_site: não editar à mão.
local SOURCES = {}
SOURCES["src/server/Combat/ArenaEngine.luau"] = [=[
--[[
	ArenaEngine — a luta do evento Arena: 4 times de até 3 brainrots, cada um por si (Config/ArenaBattleConfig,
	Shared/Events/ArenaBattleLayout; pedido do usuário, 08/11/2026).

		ArenaEngine.run(teams, { Seed = n? }) → roteiro { Version, Seed, Mode = "ArenaBattle", Units, Events, Result }
		teams = { { Side = "A", Slots = { [1|2|3] = UnitSpec } }, ... }   (slot vazio = ninguém ali)

	As regras de golpe são as da Torre (BattleEngine.Core: passivas, crítico, esquiva, espinhos, escudo...). O que muda:
	  - Tempo em SEGUNDOS do "mundo": ataques por segundo em linha reta pela Velocidade atual (CombatConfig.RealtimeAttack:
	    500 → 1/s, 2500 → 1,8/s, +0,2/s a cada 500; lentidão e SpdUp mudam a Velocidade, 13/11/2026), e os
	    golpes de um mesmo turno saem com StrikeGap entre eles (as pancadas do Tung seguem as animações: ComboTiming).
	    Cada evento ganha At. O Za Warudo para o mundo: os golpes dele têm o At do "TimeStop" e StopAt (s dentro da
	    parada), e o "TimeStop" tem Duration (o cliente congela o resto por esse tempo).
	  - Posição: cada brainrot ocupa um lugar de Layout.Points ("Move" = { U, To, At, Arrive }). No começo todos andam
	    até o lugar do par (o meio do caminho) com o alvo marcado (Layout.opponent). Ninguém apanha andando.
	  - Alvo: o marcado enquanto estiver colado (AttackRange). Se cair (ou sair de perto): inimigo colado → bate nele
	    sem andar; inimigo vindo para perto → espera; senão vai para a vaga livre mais perto dele que fica colada no
	    inimigo mais perto (reservada na hora: ninguém mais vai para lá).
	  - Indo Ali (BackShot; 16/12/2026, pedido do usuário): nunca anda, nem no começo; luta no lugar da formação e atira
	    no inimigo parado com MENOS Vida atual. Quem tem ele como alvo vai para uma vaga em volta dele (Layout.guardPoints).
	  - Troca de alvo: quem leva SwitchAfterHits golpes de alguém que não é o alvo dele, com MENOS Vida atual que o alvo,
	    passa a bater nele (se estiver colado; provoke, 15/11/2026)
	  - Empate (16/12/2026, pedido do usuário): times agindo no mesmo instante = sorteio de quem vai primeiro (untie);
	    alvos empatados = o TieRoll de cada um, sorteado no começo. Nunca a ordem da lista nem a letra do time.
	  - Golpe em área pega os inimigos até AreaRadius de quem bate; o enfraquecimento do início, quem vai lutar perto.
	Fim: um time de pé (ou nenhum) ou MaxSeconds (vence quem tem a maior fração de Vida). Result.Placement = os times
	do 1º ao último (quem caiu depois fica na frente).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ArenaBattleConfig = require(Shared.Config.ArenaBattleConfig)
local CombatConfig = require(Shared.Config.CombatConfig)
local ComboTiming = require(Shared.Brainrot.ComboTiming)
local Layout = require(Shared.Events.ArenaBattleLayout)
local BattleEngine = require(script.Parent.BattleEngine)

local core = BattleEngine.Core
local config = ArenaBattleConfig

local SCRIPT_VERSION = 1
local MAX_STEPS = 20000 -- trava de segurança do laço
local STRIKES = { Attack = true, Blow = true, Extra = true, Counter = true }

export type TeamInput = { Side: string, Slots: { [number]: BattleEngine.UnitSpec } }

local ArenaEngine = {}

local function round2(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

function ArenaEngine.run(teams: { TeamInput }, options: { Seed: number? }): { [string]: any }
	local seed = options.Seed or Random.new():NextInteger(1, 2 ^ 31 - 1)
	local state: { [string]: any } = {
		rng = Random.new(seed),
		units = {},
		sides = {},
		events = {},
		turns = 0,
		tieSide = nil,
		-- "1 turno" = TurnSeconds segundos do mundo (durações e efeitos por turno; BattleEngine)
		turnSeconds = config.TurnSeconds,
	}
	local info: { [string]: { [string]: any } } = {}
	local byKey: { [string]: any } = {}
	local holder: { [number]: any } = {} -- lugar → quem está nele (ou indo para ele)
	local eliminatedAt: { [string]: number } = {}
	local order: { string } = {}

	-- Relógio: clock = hora do mundo do que está acontecendo; cursor = segundos dentro do turno atual
	local clock, cursor, strikes, comboBase = 0, 0, 0, 0
	-- Velocidade de ataque do turno (19/11/2026, pedido do usuário): até 1 ataque/s = 1; acima disso, os tempos dos
	-- golpes do turno (pancadas do padrão, StrikeGap e RecoverTime) encolhem na mesma proporção, junto com as animações
	-- (o cliente acelera pelo Rate do evento, ArenaBattleController Ranked.animRate)
	local turnRate = 1
	-- Depois da última pancada do padrão (Tung): quanto o próximo turno espera para a animação dela terminar
	-- (ComboTiming.settle até ComboLinger + ComboSettle; 25/11/2026)
	local comboWait = 0
	-- Habilidade com animação longa nesta ação (CombatConfig.SkillPace; 18/12/2026, pedido do usuário): skillPace = o
	-- ritmo dela (no lugar do turnRate), skillEnd = quando a animação acaba (o próximo golpe espera)
	local skillPace: number? = nil
	local skillEnd = 0
	local actor: any = nil -- quem age agora
	local stopEvent: { [string]: any }? = nil
	local stopCursor, stopStrikes, totalStop = 0, 0, 0
	local lastAt = 0

	---------------------------------------------------------------- brainrots

	for _, team in teams do
		table.insert(order, team.Side)
		state.sides[team.Side] = {}
		for slot = 1, 3 do
			local spec = team.Slots[slot]
			if spec then
				local unit = core.makeUnit(spec, team.Side, slot)
				-- Ataques por segundo em linha reta pela Velocidade ATUAL (já com lentidão e bônus de velocidade)
				unit.IntervalOf = CombatConfig.attackInterval
				-- Vida da Arena (HpMultiplier): a luta dura mais, igual para todos
				unit.MaxHp = math.max(1, math.floor(unit.MaxHp * config.HpMultiplier + 0.5))
				unit.Hp = math.max(1, math.floor(unit.Hp * config.HpMultiplier + 0.5))
				unit.Slot = slot
				unit.Species = spec.Species
				unit.Pos3 = Layout.formation(team.Side, slot)
				unit.Point = nil
				unit.Target = nil
				unit.MovingUntil = 0
				unit.ThinkAt = nil
				-- Alvos empatados: quem tem o menor número (16/12/2026; era a letra do time, e todos batiam no A primeiro)
				unit.TieRoll = state.rng:NextNumber()
				table.insert(state.sides[team.Side], unit)
				table.insert(state.units, unit)
				byKey[unit.Key] = unit
				info[unit.Key] = {
					Side = team.Side,
					Slot = slot,
					Species = spec.Species,
					Passive = unit.PassiveId,
					PassiveName = unit.PassiveName,
					Level = spec.Level,
					Stars = spec.Stars,
					Mutation = spec.Mutation, -- Dourado (19/11/2026)
					MaxHp = unit.MaxHp,
					Hp = unit.Hp,
					Atk = unit.Atk,
					Spd = unit.Spd,
					Scale = spec.Scale or 1,
					Size = spec.Size, -- % de tamanho (balão de stats; 13/11/2026)
					Artifacts = spec.Artifacts, -- balão da foto na tabela de dano (Client/UI/FighterTip; 20/11/2026)
				}
			end
		end
	end

	local function settled(unit: any): boolean
		return unit.MovingUntil <= clock + cursor + 1e-6
	end

	local function sideAlive(side: string): boolean
		for _, unit in state.sides[side] do
			if unit.Alive then
				return true
			end
		end
		return false
	end

	local function aliveSides(): number
		local alive = 0
		for _, side in order do
			if sideAlive(side) then
				alive += 1
			end
		end
		return alive
	end

	local function hpShare(side: string): number
		local hp, max = 0, 0
		for _, unit in state.sides[side] do
			max += unit.MaxHp
			if unit.Alive then
				hp += unit.Hp
			end
		end
		return if max > 0 then hp / max else 0
	end

	-- Inimigos colados nele (de pé e parados no lugar): o mais perto primeiro; empate → o mais machucado
	local function adjacent(unit: any): { any }
		local list = {}
		for _, other in state.units do
			if
				other.Side ~= unit.Side
				and other.Alive
				and settled(other)
				and flatDistance(unit.Pos3, other.Pos3) <= config.AttackRange
			then
				table.insert(list, other)
			end
		end
		table.sort(list, function(a, b)
			local distanceA, distanceB = flatDistance(unit.Pos3, a.Pos3), flatDistance(unit.Pos3, b.Pos3)
			if math.abs(distanceA - distanceB) > 0.01 then
				return distanceA < distanceB
			end
			local shareA, shareB = a.Hp / a.MaxHp, b.Hp / b.MaxHp
			if math.abs(shareA - shareB) > 1e-6 then
				return shareA < shareB
			end
			return a.TieRoll < b.TieRoll
		end)
		return list
	end

	---------------------------------------------------------------- ganchos do motor

	state.now = function(): number
		return clock + cursor
	end
	-- Morte súbita (config.Overtime): aos Start s o dano de todos × (1 + Bonus), e mais Bonus a cada Every s
	local overtime = config.Overtime
	local function overtimeLevel(at: number): number
		if at < overtime.Start then
			return 0
		end
		return math.floor((at - overtime.Start) / overtime.Every) + 1
	end
	state.damageBonus = function(): number
		return 1 + overtimeLevel(clock + cursor) * overtime.Bonus
	end

	-- Troca de alvo (15/11/2026, pedido do usuário): conta os golpes que cada um leva de quem NÃO é o alvo dele; no
	-- SwitchAfterHits-ésimo, se quem bate tem menos Vida atual que o alvo e está colado, vira o alvo novo
	local function provoke(event: { [string]: any })
		local attacker, victim = byKey[event.U], byKey[event.Target]
		if not attacker or not victim or attacker == victim or not attacker.Alive or not victim.Alive then
			return
		end
		local focus = victim.Target
		if focus == attacker then
			victim.Provoked = nil
			return
		end
		victim.Provoked = victim.Provoked or {}
		local count = (victim.Provoked[attacker.Key] or 0) + 1
		victim.Provoked[attacker.Key] = count
		if
			count >= config.SwitchAfterHits
			and focus
			and focus.Alive
			and attacker.Hp < focus.Hp
			and settled(attacker)
			and flatDistance(victim.Pos3, attacker.Pos3) <= config.AttackRange
		then
			victim.Target = attacker
			victim.Provoked = nil
		end
	end

	-- Carimba a hora de cada evento (ver o cabeçalho); "Turn" não vai para o roteiro
	state.stamp = function(event: { [string]: any }): boolean?
		local kind = event.T
		if kind == "Turn" then
			return false
		end
		if STRIKES[kind] and event.Target then
			provoke(event)
		end
		if kind == "Overtime" then
			return true -- a hora vem pronta (a do degrau)
		end
		if kind == "TimeStop" then
			event.At = round2(clock + cursor)
			stopEvent, stopCursor, stopStrikes = event, config.TimeStop.Intro, 0
			return true
		end
		local stop = stopEvent
		if kind == "TimeResume" and stop then
			stop.Duration = round2(stopCursor + config.TimeStop.Outro)
			event.At = stop.At
			event.StopAt = round2(stopCursor)
			totalStop += stop.Duration
			stopEvent = nil
			return true
		end
		-- Alvos seguintes de um golpe em todos (Za Warudo) ou da onda do Tralalero (08/12/2026, pedido do usuário: cada
		-- alvo a mais esperava a folga StrikeGap e apanhava bem depois de a onda passar) saem na mesma hora do primeiro
		local counted = STRIKES[kind] and not ((event.All or event.Fx == "Wave") and not event.FxFirst)
		if stop then
			if counted then
				if stopStrikes > 0 then
					stopCursor += config.TimeStop.Gap
				end
				stopStrikes += 1
			end
			event.At = stop.At
			event.StopAt = round2(stopCursor)
			return true
		end
		-- Habilidade com animação longa (CombatConfig.SkillPace): anda no ritmo dela e o próximo golpe espera ela acabar.
		-- Pace vai para a tela tocar a animação nesse ritmo
		local striker = byKey[event.U]
		-- Só de quem age agora (revide de outro no meio da ação não conta)
		if STRIKES[kind] and striker and striker == actor and CombatConfig.isPacedSkill(event.Fx) then
			-- Esquivou (evento sem Rate): a velocidade de agora de quem bateu
			local rate = tonumber(event.Rate) or 1 / CombatConfig.attackInterval(core.speedOf(striker))
			event.Rate = event.Rate or rate
			local pace = CombatConfig.skillPace(rate)
			event.Pace = round2(pace)
			if not skillPace then
				skillPace = pace
				turnRate = pace
				-- Fim: a hora do 1º golpe dela + a animação inteira (a sobra = o começo do próximo golpe)
				skillEnd = clock + cursor + (CombatConfig.skillSeconds(event.Fx, rate) or 0)
			end
		end
		if counted then
			if not skillPace then
				turnRate = math.max(turnRate, tonumber(event.Rate) or 1)
			end
			if kind == "Blow" and event.Twin then
				-- Ataque duplo (Morbura, 23/12/2026): sempre Gap s depois do 1º, em qualquer velocidade de ataque
				cursor = math.max(cursor, comboBase + CombatConfig.TwinStrike.Gap)
				comboWait = 0
			elseif kind == "Blow" then
				-- Pancadas seguidas do padrão (Tung): no ritmo das animações de golpe do modelo
				local unit = byKey[event.U]
				local offset = ComboTiming.offset(unit and unit.Species or "", event.Hit or 2)
				cursor = math.max(cursor + 0.05, comboBase + offset / turnRate)
				comboWait = ComboTiming.settle(unit and unit.Species or "", event.Hit or 2, config.ComboLinger)
					+ config.ComboSettle
			else
				comboWait = 0
				if strikes > 0 then
					cursor += (config.StrikeGap[kind] or 0.4) / turnRate
				end
			end
			if kind == "Attack" then
				comboBase = cursor
			end
			strikes += 1
		end
		event.At = round2(clock + cursor)
		lastAt = math.max(lastAt, event.At)
		return true
	end

	-- Pedrada de trás (BackShot, Indo Ali; 16/12/2026, pedido do usuário): não sai do lugar da formação, atira de lá no
	-- inimigo vivo com MENOS Vida atual da Arena inteira (ninguém apanha andando: só os parados); empate = o mais longe
	local function shooter(unit: any): boolean
		return unit.Effects.BackShot ~= nil
	end
	local function weakest(unit: any): any?
		local best, bestHp, bestDistance = nil, math.huge, -1
		for _, other in state.units do
			if other.Side ~= unit.Side and other.Alive and settled(other) then
				local distance = flatDistance(unit.Pos3, other.Pos3)
				if other.Hp < bestHp or (other.Hp == bestHp and distance > bestDistance + 0.01) then
					best, bestHp, bestDistance = other, other.Hp, distance
				end
			end
		end
		return best
	end
	-- Longe = onde ele não alcançaria com um golpe comum (FarPercent)
	state.farFrom = function(unit: any, target: any): boolean
		return flatDistance(unit.Pos3, target.Pos3) > config.AttackRange
	end
	-- Brainrots vivos no caminho reto entre quem atira e o alvo (até ShotLane studs para os lados)
	state.betweenOf = function(unit: any, target: any): number
		local from, way = unit.Pos3, target.Pos3 - unit.Pos3
		local line = Vector3.new(way.X, 0, way.Z)
		if line.Magnitude < 0.1 then
			return 0
		end
		local count = 0
		for _, other in state.units do
			if other ~= unit and other ~= target and other.Alive then
				local offset = other.Pos3 - from
				local along = (offset.X * line.X + offset.Z * line.Z) / line.Magnitude
				local side = math.abs(offset.X * line.Z - offset.Z * line.X) / line.Magnitude
				if along > 0.1 and along < line.Magnitude - 0.1 and side <= config.ShotLane then
					count += 1
				end
			end
		end
		return count
	end

	state.targetOf = function(unit: any): any?
		if shooter(unit) then
			unit.Target = weakest(unit)
			return unit.Target
		end
		local target = unit.Target
		if
			target
			and target.Alive
			and settled(target)
			and flatDistance(unit.Pos3, target.Pos3) <= config.AttackRange
		then
			return target
		end
		local list = adjacent(unit)
		unit.Target = list[1]
		return list[1]
	end

	state.areaOf = function(unit: any): { any }
		local found = {}
		for _, other in state.units do
			if
				other.Side ~= unit.Side
				and other.Alive
				and settled(other)
				and flatDistance(unit.Pos3, other.Pos3) <= config.AreaRadius
			then
				table.insert(found, other)
			end
		end
		return found
	end

	-- Lugar do começo de cada um: o do par; quem tem o Indo Ali como alvo vai até ele (a vaga em volta mais perto);
	-- o Indo Ali fica onde está (sem entrada aqui)
	local startPoint: { [any]: number } = {}
	local function startSpot(unit: any): Vector3
		return if startPoint[unit] then Layout.Points[startPoint[unit]] else unit.Pos3
	end
	do
		local visitors = {}
		for _, unit in state.units do
			local side, slot = Layout.opponent(unit.Side, unit.Slot)
			unit.Target = byKey[side .. slot]
			if shooter(unit) then
				continue
			end
			startPoint[unit] = Layout.fightPoint(unit.Side, unit.Slot)
			if unit.Target and shooter(unit.Target) then
				table.insert(visitors, unit)
			end
		end
		for _, unit in visitors do
			startPoint[unit] = nil
		end
		for _, unit in visitors do
			local best, bestDistance = Layout.fightPoint(unit.Side, unit.Slot), math.huge
			for _, index in Layout.guardPoints(unit.Target.Side, unit.Target.Slot) do
				local point, free = Layout.Points[index], true
				for _, other in state.units do
					-- (quem ainda não tem lugar vai sair da formação: não ocupa nada)
					if
						other ~= unit
						and (startPoint[other] or shooter(other))
						and flatDistance(startSpot(other), point) < config.GuardSpots.MinGap
					then
						free = false
						break
					end
				end
				local distance = flatDistance(unit.Pos3, point)
				if free and distance < bestDistance then
					best, bestDistance = index, distance
				end
			end
			startPoint[unit] = best
		end
	end

	-- Enfraquecimento do início (Gravidade): quem vai lutar perto dele (pelos lugares do começo)
	state.startFoes = function(unit: any): { any }
		local mine = startSpot(unit)
		local found = {}
		for _, other in state.units do
			local theirs = startSpot(other)
			if other.Side ~= unit.Side and flatDistance(mine, theirs) <= config.AreaRadius then
				table.insert(found, other)
			end
		end
		return found
	end

	state.onDeath = function(unit: any)
		if unit.Point and holder[unit.Point] == unit then
			holder[unit.Point] = nil
		end
		local now = clock + cursor
		for _, other in state.units do
			if other.Target == unit then
				other.Target = nil
				if other.Alive and settled(other) then
					other.ThinkAt = math.min(other.ThinkAt or math.huge, now + config.ReactionTime)
				end
			end
		end
		if not sideAlive(unit.Side) and not eliminatedAt[unit.Side] then
			eliminatedAt[unit.Side] = now
		end
	end

	---------------------------------------------------------------- andar e decidir

	local function moveTo(unit: any, index: number)
		if unit.Point and holder[unit.Point] == unit then
			holder[unit.Point] = nil
		end
		holder[index] = unit
		unit.Point = index
		local destination = Layout.Points[index]
		local start = clock + cursor
		local arrive = start + flatDistance(unit.Pos3, destination) / config.WalkSpeed
		unit.Pos3 = destination
		unit.MovingUntil = arrive
		unit.Next = math.max(unit.Next, arrive + config.SettleTime)
		core.emit(state, { T = "Move", U = unit.Key, To = index, Arrive = round2(arrive) })
	end

	-- Vaga tomada por alguém fora dos 24 lugares (o Indo Ali e quem está em volta dele)? As vagas em volta dele olham todo
	-- mundo que está de pé
	local function crowded(unit: any, index: number): boolean
		for _, other in state.units do
			if
				other ~= unit
				and other.Alive
				and (index > Layout.BasePoints or not other.Point or other.Point > Layout.BasePoints)
				and flatDistance(other.Pos3, Layout.Points[index]) < config.GuardSpots.MinGap
			then
				return true
			end
		end
		return false
	end

	-- "attack" (alvo colado), "wait", hora (alguém vem para perto, ou não há vaga), "move", lugar
	local function decide(unit: any): (string, number?)
		local now = clock + cursor
		-- Indo Ali: nunca anda; todo mundo andando = espera o primeiro chegar
		if shooter(unit) then
			local arrival = math.huge
			for _, other in state.units do
				if other.Side ~= unit.Side and other.Alive and not settled(other) then
					arrival = math.min(arrival, other.MovingUntil)
				end
			end
			return "wait", if arrival < math.huge then arrival + config.SettleTime else now + config.RetryTime
		end
		local close = adjacent(unit)
		if close[1] then
			unit.Target = close[1]
			return "attack", nil
		end
		-- Inimigo andando para um lugar colado nele: espera ele chegar
		local coming, soonest = nil, math.huge
		for _, other in state.units do
			if
				other.Side ~= unit.Side
				and other.Alive
				and not settled(other)
				and flatDistance(other.Pos3, unit.Pos3) <= config.AttackRange
				and other.MovingUntil < soonest
			then
				coming, soonest = other, other.MovingUntil
			end
		end
		if coming then
			unit.Target = coming
			return "wait", soonest + config.SettleTime
		end
		-- O inimigo mais perto que tem vaga livre colada nele
		local enemies = {}
		for _, other in state.units do
			if other.Side ~= unit.Side and other.Alive then
				table.insert(enemies, other)
			end
		end
		table.sort(enemies, function(a, b)
			local distanceA, distanceB = flatDistance(unit.Pos3, a.Pos3), flatDistance(unit.Pos3, b.Pos3)
			if math.abs(distanceA - distanceB) > 0.01 then
				return distanceA < distanceB
			end
			return a.TieRoll < b.TieRoll
		end)
		for _, enemy in enemies do
			local best, bestDistance = nil, math.huge
			local guards = if shooter(enemy) then Layout.guardPoints(enemy.Side, enemy.Slot) else nil
			for index, point in Layout.Points do
				-- Vagas em volta da formação: só para ir no Indo Ali que está nela
				if index > Layout.BasePoints and not (guards and table.find(guards, index)) then
					continue
				end
				local owner = holder[index]
				if
					(owner == nil or not owner.Alive)
					and index ~= unit.Point
					and flatDistance(point, enemy.Pos3) <= config.AttackRange
					and not crowded(unit, index)
				then
					local distance = flatDistance(unit.Pos3, point)
					if distance < bestDistance then
						best, bestDistance = index, distance
					end
				end
			end
			if best then
				unit.Target = enemy
				return "move", best
			end
		end
		return "wait", now + config.RetryTime
	end

	-- Hora de decidir (o alvo caiu): bate em quem está colado, espera ou anda
	local function think(unit: any)
		unit.ThinkAt = nil
		-- Andando: decide quando chegar (no turno); atordoado: não anda, decide no turno
		-- Preso na bolha (Bubble, 26/11/2026): também não anda
		if not settled(unit) or unit.Stun > 0 or unit.Bubble or shooter(unit) then
			return
		end
		local kind, value = decide(unit)
		if kind == "move" then
			moveTo(unit, value :: number)
		elseif kind == "wait" then
			unit.ThinkAt = math.max(value :: number, clock + 0.05)
		end
	end

	-- Hora do turno: sem ninguém colado, anda (o turno fica para quando chegar); senão o turno do motor da Torre
	local function turn(unit: any)
		if not settled(unit) then
			unit.Next = unit.MovingUntil + config.SettleTime
			return
		end
		if unit.Stun == 0 and not unit.Bubble and not state.targetOf(unit) then
			local kind, value = decide(unit)
			if kind == "move" then
				moveTo(unit, value :: number)
				return
			elseif kind == "wait" then
				unit.Next = math.max(unit.Next, value :: number)
				return
			end
		end
		core.takeTurn(state, unit)
		if unit.Alive then
			unit.Next =
				math.max(unit.Next, clock + cursor + math.max(config.RecoverTime, comboWait) / turnRate, skillEnd)
		end
	end

	---------------------------------------------------------------- a luta

	-- Começo (escudos, arrancada, Gravidade) e todos andam até o lugar do par, já com o alvo marcado
	core.startBattle(state)
	for _, unit in state.units do
		if shooter(unit) then
			unit.Next = math.max(unit.Next, config.ShotAim) -- fica no lugar: mira e atira de lá
			continue
		end
		moveTo(unit, startPoint[unit])
		if not unit.Target then
			unit.ThinkAt = unit.MovingUntil + config.SettleTime
		end
	end

	-- Times diferentes agindo no mesmo instante: sorteia qual vai primeiro (16/12/2026, pedido do usuário; antes ia sempre
	-- quem estava antes na lista: Tung contra Tung dava 93% para o A). Os outros agem logo depois, na mesma hora
	local function untie(chosen: any, thinking: boolean, time: number): (any, boolean, number)
		local tied: { string } = {}
		local first: { [string]: { Unit: any, Thinking: boolean, At: number } } = {}
		local function add(unit: any, isThinking: boolean, at: number)
			if at - time >= CombatConfig.TieEpsilon then
				return
			end
			local best = first[unit.Side]
			if not best then
				table.insert(tied, unit.Side)
			end
			if not best or at < best.At then
				first[unit.Side] = { Unit = unit, Thinking = isThinking, At = at }
			end
		end
		for _, unit in state.units do
			if unit.Alive then
				add(unit, false, unit.Next)
				if unit.ThinkAt then
					add(unit, true, unit.ThinkAt)
				end
			end
		end
		if #tied <= 1 then
			return chosen, thinking, time
		end
		local pick = first[tied[state.rng:NextInteger(1, #tied)]]
		return pick.Unit, pick.Thinking, pick.At
	end

	local reason = "KO"
	local steps = 0
	local overtimeShown = 0
	while aliveSides() > 1 do
		steps += 1
		if steps > MAX_STEPS then
			reason = "TimeLimit"
			break
		end
		local chosen, thinking, time = nil, false, math.huge
		for _, unit in state.units do
			if unit.Alive then
				if unit.Next < time then
					chosen, thinking, time = unit, false, unit.Next
				end
				if unit.ThinkAt and unit.ThinkAt < time then
					chosen, thinking, time = unit, true, unit.ThinkAt
				end
			end
		end
		if not chosen then
			break
		end
		chosen, thinking, time = untie(chosen, thinking, time)
		if time > config.MaxSeconds then
			reason = "TimeLimit"
			break
		end
		-- Degraus da morte súbita que chegaram antes desta ação: aviso na tela na hora certa
		while overtimeShown < overtimeLevel(time) do
			overtimeShown += 1
			local at = overtime.Start + (overtimeShown - 1) * overtime.Every
			core.emit(state, {
				T = "Overtime",
				Level = overtimeShown,
				Pct = overtimeShown * overtime.Bonus,
				At = round2(at),
			})
		end
		clock, cursor, strikes, comboBase, turnRate, comboWait = math.max(clock, time), 0, 0, 0, 1, 0
		skillPace, skillEnd, actor = nil, 0, if thinking then nil else chosen
		if thinking then
			think(chosen)
		else
			turn(chosen)
		end
	end

	-- Colocação: quem está de pé primeiro (pela fração de Vida), depois quem caiu por último
	local placement = table.clone(order)
	table.sort(placement, function(a, b)
		local fallenA, fallenB = eliminatedAt[a], eliminatedAt[b]
		if (fallenA == nil) ~= (fallenB == nil) then
			return fallenA == nil
		end
		if fallenA == nil then
			local shareA, shareB = hpShare(a), hpShare(b)
			if math.abs(shareA - shareB) > 1e-9 then
				return shareA > shareB
			end
			return a < b
		end
		if math.abs(fallenA - (fallenB :: number)) > 1e-6 then
			return fallenA > (fallenB :: number)
		end
		return a < b
	end)
	local winner = placement[1]
	core.emit(state, { T = "End", Winner = winner, Reason = reason })

	local finalHp, eliminated = {}, {}
	for _, unit in state.units do
		finalHp[unit.Key] = if unit.Alive then unit.Hp else 0
	end
	for side, at in eliminatedAt do
		eliminated[side] = round2(at)
	end
	return {
		Version = SCRIPT_VERSION,
		Seed = seed,
		Mode = "ArenaBattle",
		Units = info,
		Events = state.events,
		Result = {
			Winner = winner,
			Reason = reason,
			Placement = placement,
			Eliminated = eliminated,
			FinalHp = finalHp,
			WorldTime = round2(lastAt),
			-- segundos de tela: o tempo do mundo + as paradas do Za Warudo + a folga do fim
			Duration = round2(lastAt + totalStop + config.EndTail),
		},
	}
end

return ArenaEngine
]=]
SOURCES["src/server/Combat/BattleEngine.luau"] = [=[
--[[
	BattleEngine — o motor da luta por turnos (Torre, duelos e Arena usam o mesmo).

		BattleEngine.run(sideA, sideB, options) → Script (o "roteiro")

	Calcula a luta INTEIRA de uma vez, com um gerador sorteado pela semente (Random.new(seed): a mesma
	semente repete a mesma luta), e devolve o roteiro: a lista de tudo que aconteceu, já com os números.
	O cliente só anima (Client/Controllers/BattleController). Regras em docs/design-etapas-6-8.md, parte 3:

	  Linha do tempo: cada brainrot tem um relógio Next; age quem tiver o menor; depois do turno,
	  Next += ActionTime / Velocidade atual. Alvo: sempre o primeiro vivo da fila inimiga.
	  Turno: queimadura → regeneração → fúria → (atordoado? perde a ação) → extra "antes" (bomba) →
	  ataque principal (padrão de ataques) → extra "depois" → enfraquecimentos descontam → próximo Next.
	  Golpe: esquiva → variação → crítico → multiplicadores → redução → arredonda → escudo → Vida →
	  roubo de vida → espinhos → efeitos de acerto (atordoar, queimar, enfraquecer) → quem chegou a 0.

	sideA = quem desafia (o jogador na Torre), sideB = quem defende. Cada lado: 1 a 3 UnitSpec, na ordem
	da fila (1 = frente). A passiva vem de SpeciesConfig.get(spec.Passive).Passive.Effects.

	Ganchos do estado (08/11/2026, evento Arena de 4 times: Server/Combat/ArenaEngine): sem eles vale a luta de 2
	lados de sempre. targetOf(unit) = quem ele golpeia agora (padrão: o primeiro vivo da fila inimiga); areaOf(unit) =
	quem o golpe em área pega (padrão: o lado inimigo inteiro); startFoes(unit) = quem o enfraquecimento do início
	pega; onDeath(unit) = alguém caiu; stamp(event) = carimba a hora do evento (false = não guarda). O motor da Arena
	usa as mesmas regras de golpe por BattleEngine.Core.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ArtifactConfig = require(Shared.Config.ArtifactConfig)
local CombatConfig = require(Shared.Config.CombatConfig)
local SpeciesConfig = require(Shared.Config.SpeciesConfig)
local PassivePower = require(Shared.Brainrot.PassivePower)
local ChargeRules = require(Shared.Brainrot.ChargeRules)
local DotBatch = require(Shared.Brainrot.DotBatch)

export type UnitSpec = {
	Species: string,
	Passive: string, -- espécie de onde vem a passiva
	Level: number,
	Stars: number,
	Mutation: string?, -- mutação (Config/MutationConfig), só para o modelo da tela (19/11/2026)
	Stats: { Hp: number, Atk: number, Spd: number },
	SpdTalent: number, -- desempate na linha do tempo
	BossName: string?,
	Scale: number?,
	Size: number?, -- % de tamanho (SizeConfig), só para o balão de stats da tela
	MaxHpHitShare: number?, -- eficácia da Jakalopita (MaxHpHit) contra este (chefão do rodízio: ArtifactConfig.MaxHpHitBossShare)
	SuperBoss: boolean?, -- Super chefe (o chefão do rodízio da Torre): DodgeRiposte faz só SuperBossShare do dano nele
	StartHp: number?, -- começa com esta Vida (subida da Torre: a Vida não volta entre os andares)
	ExtraEffects: { SpeciesConfig.Effect }?, -- efeitos a mais, além da passiva (árvore de skills do dono)
	ArtifactEffects: { SpeciesConfig.Effect }?, -- efeitos do artefato equipado (ArtifactConfig)
	Artifacts: { string }?, -- ids dos artefatos, só para o balão de stats da tela (16/11/2026)
	NoPassive: boolean?, -- sem a habilidade da espécie (carta Idade da pedra da masmorra, 14/12/2026)
}

-- Aura na hora (15/11/2026, pedido do usuário; Torre e Chefão): OnKill(chave de quem caiu do lado B) devolve a Aura
-- que ele deu (número em cima dele) e quem do lado A subiu de nível, com os stats novos. O motor aplica na hora: a Vida
-- máxima cresce e a Vida atual sobe o mesmo tanto; Ataque e Velocidade trocam. Eventos "KillAura" e "LevelUp"
export type KillGain = { Level: number, Stats: { Hp: number, Atk: number, Spd: number }? }
export type KillResult = { Aura: number, Gains: { [string]: KillGain } }

export type Options = {
	Mode: string, -- "Tower" | "Duel" | "Arena"
	Seed: number?,
	Floor: number?,
	OnKill: ((key: string) -> KillResult?)?,
	-- Boneco de treino (carta Espantalho do Portal da Masmorra; 11/12/2026, pedido do usuário): fica na FRENTE do lado A
	-- (chave "A0"), nunca age, não conta para vencer/perder e não recebe nada dos aliados (cura, escudo, mordida...).
	-- Shield = escudo do começo da luta
	Dummy: (UnitSpec & { Shield: number? })?,
}

export type Script = {
	Version: number,
	Seed: number,
	Mode: string,
	Floor: number?,
	Units: { [string]: any },
	Events: { { [string]: any } },
	Result: {
		Winner: string,
		Reason: string,
		Turns: number,
		HpA: number,
		HpB: number,
		Duration: number,
		FinalHp: { [string]: number }, -- Vida de cada um no fim (0 = caiu)
	},
}

type Effect = SpeciesConfig.Effect

type Debuff = { Stat: string, Percent: number, Turns: number }

type Unit = {
	Key: string,
	LastAt: number, -- hora do último turno dele (o próximo é recalculado a partir daqui se a Velocidade mudar)
	Side: string,
	Pos: number,
	MaxHp: number,
	Hp: number,
	Atk: number,
	Spd: number,
	SpdTalent: number,
	Shield: number,
	Alive: boolean,
	Next: number,
	PassiveId: string,
	PassiveName: string,
	Effects: { [string]: { Effect } }, -- por tipo
	Stun: number,
	Vulnerable: number, -- dano extra recebido enquanto atordoado
	StunImmune: boolean,
	Burn: { Percent: number, Turns: number }?,
	-- Veneno (Cheiro de problema do Pa Pa Pim Pa Pa Pum, 06/12/2026): Stacks × Percent da Vida máxima por turno em dano
	-- verdadeiro, até o fim da luta (Arena: a cada turnSeconds, NextTick); By = quem envenenou por último
	-- Share = fração do dano (Super chefe: SuperBossShare do efeito)
	Poison: { Percent: number, Stacks: number, By: string, Share: number }?,
	Debuffs: { [string]: Debuff },
	Fury: number,
	Guard: number, -- redução de dano que sobe por turno (AttackStacking GuardPerTurn; 15/11/2026)
	InitiativeTurns: number,
	InitiativeBonus: number,
	Attacks: number,
	PendingBonus: number,
	Revives: number,
	ActionTime: number, -- intervalo entre turnos = isto / Velocidade (a Arena troca por segundos)
	IntervalOf: ((speed: number) -> number)?, -- Arena: intervalo em s pela Velocidade atual (no lugar do ActionTime)
	[string]: any, -- campos do motor da Arena (posição, alvo...)
}

type State = {
	rng: Random,
	units: { Unit },
	sides: { [string]: { Unit } },
	events: { { [string]: any } },
	turns: number,
	tieSide: string?,
	emptiedFirst: string?, -- lado que ficou sem ninguém primeiro (DeathBlast)
	-- Ganchos da Arena (ver o cabeçalho); nil = luta de 2 lados
	targetOf: ((Unit) -> Unit?)?,
	betweenOf: ((Unit, Unit) -> number)?, -- Arena: brainrots no caminho da pedra (BackShot)
	farFrom: ((Unit, Unit) -> boolean)?, -- Arena: alvo fora do alcance de um golpe comum (FarPercent do BackShot)
	areaOf: ((Unit) -> { Unit })?,
	startFoes: ((Unit) -> { Unit })?,
	onDeath: ((Unit) -> ())?,
	stamp: (({ [string]: any }) -> boolean?)?,
	-- Arena (13/11/2026, pedido do usuário): "1 turno" vira turnSeconds segundos do mundo; now() = a hora do mundo
	turnSeconds: number?,
	now: (() -> number)?,
	damageBonus: (() -> number)?, -- Arena: multiplicador do dano de todos (morte súbita)
	[string]: any,
}

local SCRIPT_VERSION = 2
local NO_EFFECTS: { Effect } = {}
local STATUS_OF_STAT = { Atk = "AtkDown", Spd = "SpdDown" }

local BattleEngine = {}

local function round(value: number): number
	return math.floor(value + 0.5)
end

local function roundTo(value: number, decimals: number): number
	local factor = 10 ^ decimals
	return math.floor(value * factor + 0.5) / factor
end

local function emit(state: State, event: { [string]: any })
	if state.stamp and state.stamp(event) == false then
		return
	end
	table.insert(state.events, event)
end

local function roll(state: State, chance: number?): boolean
	local value = chance or 0
	if value >= 1 then
		return true
	elseif value <= 0 then
		return false
	end
	return state.rng:NextNumber() < value
end

-- Congelado no bloco de gelo (carta Congelamento, até o atordoamento acabar). 16/12/2026 (pedido do usuário): todas as
-- melhorias dele ficam desligadas: passiva, artefatos e bênçãos (effects devolve nada: esquiva, espinhos, redução, cura,
-- reviver, Mártir...), a redução acumulada (Guard), a Pele de metal e o escudo (o golpe vai direto na Vida). Voltam
-- quando o gelo acaba. 13/12/2026: era só esquiva e espinhos
local function inIce(unit: Unit): boolean
	return (unit :: any).Iced == true and unit.Stun > 0
end

local function effects(unit: Unit, kind: string): { Effect }
	if inIce(unit) then
		return NO_EFFECTS
	end
	return unit.Effects[kind] or NO_EFFECTS
end

-- Redução de dano acumulada (AttackStacking GuardPerTurn); congelado não tem
local function guardOf(unit: Unit): number
	return if inIce(unit) then 0 else unit.Guard or 0
end

-- Penetração (Chamas de Goes, efeito Pierce; 15/11/2026): soma do campo `field` ("ShieldPierce" ou "ReductionPierce")
-- de quem bate, até 100%
local function pierceOf(unit: Unit, field: string): number
	local total = 0
	for _, effect in effects(unit, "Pierce") do
		total += (effect :: any)[field] or 0
	end
	return math.min(1, total)
end

local function other(side: string): string
	return if side == "A" then "B" else "A"
end

local function front(state: State, side: string): Unit?
	for _, unit in state.sides[side] do
		if unit.Alive then
			return unit
		end
	end
	return nil
end

-- Pedrada de trás (BackShot, Indo Ali; 16/12/2026, pedido do usuário): o alvo é sempre o ÚLTIMO inimigo vivo da fila
-- (o boneco de treino só quando é o único que sobrou)
local function rear(state: State, side: string): Unit?
	local last: Unit? = nil
	for _, unit in state.sides[side] do
		if unit.Alive and (not unit.Dummy or last == nil) then
			last = unit
		end
	end
	return last
end

-- Brainrots vivos entre quem atira e o alvo: na luta de 2 lados, os aliados na frente dele e os inimigos na frente do
-- alvo; na Arena, o gancho conta os que estão no caminho
local function betweenOf(state: State, attacker: Unit, target: Unit): number
	if state.betweenOf then
		return state.betweenOf(attacker, target)
	end
	local count = 0
	local function ahead(unit: Unit)
		for _, mate in state.sides[unit.Side] do
			if mate == unit then
				return
			end
			if mate.Alive and not mate.Dummy then
				count += 1
			end
		end
	end
	ahead(attacker)
	if state.grabbed ~= target then -- agarrado pelo Glorbo: está na frente de todos
		ahead(target)
	end
	return count
end

-- Quem ele golpeia agora: na luta de 2 lados, o primeiro vivo da fila inimiga; na Arena, o gancho decide
local function targetOf(state: State, unit: Unit): Unit?
	-- Alvo agarrado pela mordida do Glorbo (Grab): os inimigos dele batem nele enquanto estiver de pé
	local grabbed = state.grabbed :: Unit?
	if grabbed and grabbed.Alive and grabbed.Hp > 0 and grabbed.Side ~= unit.Side then
		return grabbed
	end
	if state.targetOf then
		return state.targetOf(unit)
	end
	if effects(unit, "BackShot")[1] then
		return rear(state, other(unit.Side))
	end
	return front(state, other(unit.Side))
end

-- Quem um golpe em área pega: o lado inimigo inteiro, ou (Arena) os inimigos perto dele
local function areaOf(state: State, unit: Unit): { Unit }
	if state.areaOf then
		return state.areaOf(unit)
	end
	return state.sides[other(unit.Side)]
end

-- Produto dos enfraquecimentos de um stat, nunca abaixo de MinStatFactor.
-- Lentidão (17/11/2026, pedido do usuário): fontes diferentes não somam, vale só a MAIS FORTE; as outras continuam
-- guardadas contando o tempo delas e voltam a valer quando a mais forte acaba
local function debuffFactor(unit: Unit, stat: string): number
	local factor, strongest = 1, 0
	for _, debuff in unit.Debuffs do
		if debuff.Stat == stat then
			if stat == "Spd" then
				strongest = math.max(strongest, debuff.Percent)
			else
				factor *= 1 - debuff.Percent
			end
		end
	end
	return math.max(CombatConfig.MinStatFactor, factor * (1 - strongest))
end

-- Máquina de encolhimento (carta da masmorra, 14/12/2026): acúmulos (até MaxStacks) e o efeito
local function shrinkStacks(unit: Unit): (number, any)
	local effect = effects(unit, "Shrink")[1] :: any
	if not effect then
		return 0, nil
	end
	local stacks = (unit :: any).ShrinkStacks or 0
	return math.min(stacks, effect.MaxStacks or math.huge), effect
end

-- Máquina de encolhimento: Velocidade × (1 + Percent × acúmulos) por cima de tudo
local function shrinkFactor(unit: Unit): number
	local stacks, effect = shrinkStacks(unit)
	if not effect then
		return 1
	end
	return 1 + (effect.Percent or 0) * stacks
end

-- Máquina de encolhimento: dano × (1 - AtkPerStack × acúmulos), nunca abaixo de MinStatFactor
local function shrinkAttack(unit: Unit): number
	local stacks, effect = shrinkStacks(unit)
	if not effect then
		return 1
	end
	return math.max(CombatConfig.MinStatFactor, 1 - (effect.AtkPerStack or 0) * stacks)
end

local function attackOf(unit: Unit): number
	return unit.Atk * (1 + unit.Fury) * debuffFactor(unit, "Atk") * shrinkAttack(unit)
end

-- Esquiva da Máquina de encolhimento (14/12/2026, pedido do usuário): DodgePerStack por acúmulo somado à esquiva que ele
-- já tem (todas as fontes, chance junta), com a total até DodgeCap. Volta a chance de UM sorteio a mais que leva a total
-- até esse número (0 = nada a somar)
local function shrinkDodge(unit: Unit): number
	local stacks, effect = shrinkStacks(unit)
	if not effect or stacks <= 0 or (effect.DodgePerStack or 0) <= 0 then
		return 0
	end
	local miss = 1
	for _, dodge in effects(unit, "Dodge") do
		miss *= 1 - math.clamp(dodge.Chance or 0, 0, 1)
	end
	local current = 1 - miss
	local want = math.min(effect.DodgeCap or 1, current + effect.DodgePerStack * stacks)
	if want <= current or miss <= 0 then
		return 0
	end
	return 1 - (1 - want) / miss
end

local function speedOf(unit: Unit): number
	local bonus = if unit.InitiativeTurns > 0 then unit.InitiativeBonus else 0
	return math.max(0.01, unit.Spd * debuffFactor(unit, "Spd") * (1 + bonus) * shrinkFactor(unit))
end

-- Tempo entre dois turnos pela Velocidade atual (com lentidão e bônus). A Arena troca a conta por IntervalOf.
local function intervalOf(unit: Unit): number
	if unit.IntervalOf then
		return unit.IntervalOf(speedOf(unit))
	end
	return unit.ActionTime / speedOf(unit)
end

-- Dano direto (queimadura, espinhos, golpe). Escudo (07/11/2026, pedido do usuário): com qualquer escudo, o golpe
-- inteiro bate só no escudo (tira até o escudo todo e o que sobra se perde); a Vida só cai no golpe seguinte.
-- Retorna quanto do golpe o escudo segurou e quanto disso passou do escudo que tinha (Over nos eventos: o número da
-- tela mostra só o que o escudo perdeu; 16/12/2026, pedido do usuário).
-- pierce = penetração de escudo de quem bateu (Chamas de Goes, 15/11/2026): do que passa do escudo, esta fração chega
-- na Vida (1001 de dano em 1 de escudo com 50% = 500 na Vida)
-- pure = o mesmo golpe sem a redução de dano de quem leva (só para a bolha da Arena; nil = amount)
-- Coco de treino (Immortal, 13/12/2026, Server/Services/TrainingService): a Vida para num quase-zero (a tela mostra 0) e
-- ele nunca cai; com mais que 0 os efeitos de acerto (queimadura, atordoar, cargas...) continuam valendo nele
BattleEngine.ImmortalFloor = 1e-6

local function hpFloor(unit: Unit): number
	local holder = unit :: any
	return if holder.Undying then 1 elseif holder.Immortal then BattleEngine.ImmortalFloor else 0
end

local function hurt(unit: Unit, amount: number, pierce: number?, pure: number?): (number, number)
	-- Bolha na Arena (26/11/2026, pedido do usuário): soma TODO o dano que ele leva dentro dela (estoura no fim do tempo).
	-- 11/12/2026 (pedido do usuário): golpe conta SEM a redução de dano dele (pure), como o estouro por turnos
	local bubble = (unit :: any).Bubble
	if bubble and bubble.Until and amount > 0 then
		bubble.Taken += math.max(amount, pure or 0)
	end
	if unit.Shield > 0 and not inIce(unit) then
		-- Maior escudo que já teve (Quebra-escudo do Tung, ShieldBreak): o escudo só cai aqui, então o pico é o valor antes
		local holder = unit :: any
		holder.ShieldPeak = math.max(holder.ShieldPeak or 0, unit.Shield)
		-- Penetração de escudo (Chamas de Goes, 16/11/2026, pedido do usuário): esta fração do golpe vai direto na Vida e
		-- o resto bate no escudo (40% = 40% na Vida, 60% no escudo; o que passar do escudo se perde, como sempre)
		local through = if (pierce or 0) > 0 then round(amount * math.min(1, pierce :: number)) else 0
		local blocked = amount - through
		local over = math.max(0, blocked - unit.Shield)
		unit.Shield = math.max(0, unit.Shield - blocked)
		if through > 0 then
			unit.Hp = math.max(hpFloor(unit), unit.Hp - through)
		end
		return blocked, over
	end
	-- Fúria berserk (LastStand): enquanto dá os golpes de pé, nada derruba ele
	unit.Hp = math.max(hpFloor(unit), unit.Hp - amount)
	return 0, 0
end

-- Over do evento (16/12/2026, pedido do usuário: 70K num escudo de 1K mostra 1K): quanto de cada número passou do escudo
-- e se perdeu. Só para o número flutuante (Client/UI/HurtText.amount); Dmg continua o golpe inteiro, que é o que roubo de
-- vida, espinhos, estilhaços e a tabela de dano usam. nil = nada se perdeu
function BattleEngine.over(dmg: number, maxHpHit: number?, firstStrike: number?): { [string]: number }?
	if dmg <= 0 and (maxHpHit or 0) <= 0 and (firstStrike or 0) <= 0 then
		return nil
	end
	return { Dmg = dmg, MaxHpHit = maxHpHit, FirstStrike = firstStrike }
end

-- Fração do dano que passa pela redução que vale sempre (DamageReduction de Chance 1 + Guard), com o teto de 90%:
-- espinhos e queimadura (11/12/2026, pedido do usuário: queimadura não é dano verdadeiro, a redução vale nela)
local function steadyKept(unit: Unit): number
	local kept = 1
	for _, guard in effects(unit, "DamageReduction") do
		if (guard.Chance or 1) >= 1 then
			kept *= 1 - (guard.Percent or 0)
		end
	end
	return math.max(1 - CombatConfig.MaxDamageReduction, kept * (1 - guardOf(unit)))
end

-- name = de onde vem a cura quando não é a passiva (artefato): a tela mostra na hora da pancada
-- steal = cura do roubo de vida (Lifesteal no evento: a tela mostra junto com o golpe)
-- silent = cura de efeito Silent (artefato, árvore): sem nome de habilidade na tela (16/11/2026: a Lâmina de Dante
-- mostrava o texto da habilidade do brainrot em todo golpe)
-- from = fonte da cura na tabela de dano (BattleDamage.HealSources; 25/11/2026, pedido do usuário): nil = habilidade
local function heal(
	state: State,
	unit: Unit,
	amount: number,
	source: Unit?,
	name: string?,
	steal: boolean?,
	silent: boolean?,
	from: string?
)
	-- Fúria berserk: a Vida fica travada em 1 durante os golpes (10/12/2026, pedido do usuário)
	if (unit :: any).Undying then
		return
	end
	-- Fragrância de Luana (HealCut, 14/12/2026, pedido do usuário): cura recebida cortada enquanto durar
	local cut = (unit :: any).HealCut
	if cut then
		amount = math.floor(amount * (1 - cut.Percent) + 0.5)
	end
	local healed = math.min(amount, unit.MaxHp - unit.Hp)
	if healed > 0 and unit.Alive and unit.Hp > 0 then
		unit.Hp += healed
		emit(state, {
			T = "Heal",
			U = unit.Key,
			Amount = healed,
			Hp = unit.Hp,
			Passive = if silent then nil else name or (if source then source.PassiveName else unit.PassiveName),
			Source = if source then source.Key else nil,
			Artifact = if name then true else nil,
			Lifesteal = if steal then true else nil,
			From = from,
		})
	end
end

-- "Atacar" do treino (16/12/2026, pedido do usuário: só o ataque básico, sempre): state.basicOnly = quem está dando esse
-- ataque. A habilidade da espécie que troca o ataque, sai junto dele ou depende de chance não sai (nem gasta as cargas);
-- artefato (Name) e árvore de skills (Silent) valem
local function basicHolds(state: State, unit: Unit, effect: any): boolean
	return state.basicOnly == unit and effect.Name == nil and not effect.Silent
end

-- Maçã (artefato): conta os golpes que acertaram, dados ou levados; a cada Every, cura Percent da Vida máxima.
-- Com Dealt (Trulimero, 14/11/2026): só os golpes que ELE deu contam. dealt = este golpe foi dele
local function countHit(state: State, unit: Unit, dealt: boolean)
	local list = effects(unit, "HealEveryHits")
	if #list == 0 then
		return
	end
	local holder = unit :: any
	holder.HitCount = (holder.HitCount or 0) + 1
	-- "Atacar" do treino: só o golpe, sem a cura das Nadadeiras; a carga cheia espera (basicHolds)
	local held = false
	if dealt then
		for _, effect in list do
			local every = effect.Every or 0
			if
				(effect :: any).Dealt
				and every > 0
				and ((holder.DealtCount or 0) + 1) % every == 0
				and basicHolds(state, unit, effect)
			then
				held = true
			end
		end
		if not held then
			holder.DealtCount = (holder.DealtCount or 0) + 1
		end
	end
	for _, effect in list do
		local every = effect.Every or 0
		local count = if (effect :: any).Dealt
			then (if dealt and not held then holder.DealtCount else 0)
			else holder.HitCount
		if every > 0 and count > 0 and count % every == 0 then
			-- Com Name = artefato (Maçã Dourada); sem = habilidade (Trulimero)
			local name = (effect :: any).Name
			heal(
				state,
				unit,
				round((effect.Percent or 0) * unit.MaxHp),
				nil,
				name,
				nil,
				nil,
				if name then "Apple" else nil
			)
		end
	end
end

-- Arena: durações em segundos (state.turnSeconds). Nil = luta por turnos (as durações contam os turnos de quem sofre)
local function timed(state: State): number?
	return state.turnSeconds
end

local function worldNow(state: State): number
	return if state.now then state.now() else 0
end

-- Levou dano (golpe, espinhos, explosão de escudo, queimadura) e continua de pé (13/11/2026, pedido do usuário):
--   HurtCharge (Pirueta da Ballerina): o próximo ataque dela dá Multiplier o dano
--   LowHpRush (Sem Sinal do Pot Hotspot): a Vida caiu abaixo de uma das marcas (Thresholds; mais marcas com as
--   estrelas) → o próximo turno é dele (na Arena: ataca na hora, o tempo do ataque recomeça do zero). Cada marca vale
--   uma vez na luta; um golpe que passa de duas dá um turno só.
-- Cargas na tela (definida perto do chargeHit)
local syncCharge: (State, Unit, { [string]: any }?, string?) -> ()

-- direct = golpe ou habilidade de um inimigo (13/12/2026, pedido do usuário: a Pirueta só carrega com eles; espinhos,
-- queimadura, veneno, explosões e estouro da bolha não)
local function onHurt(state: State, unit: Unit, direct: boolean?)
	if not unit.Alive or unit.Hp <= 0 then
		return
	end
	local holder = unit :: any
	for _, effect in if direct then effects(unit, "HurtCharge") else {} do
		local multiplier = effect.Multiplier or 1
		if multiplier > (holder.Charged or 1) then
			holder.Charged = multiplier
			emit(state, { T = "Charge", U = unit.Key, Mult = multiplier, Passive = unit.PassiveName })
			syncCharge(state, unit) -- a bolinha da Pirueta acende
		end
	end
	for _, effect in effects(unit, "LowHpRush") do
		holder.RushCrossed = holder.RushCrossed or {}
		if PassivePower.crossThresholds(effect, holder.RushCrossed, unit.Hp / unit.MaxHp) then
			holder.Rush = true
			local now = if timed(state) then worldNow(state) else (state.clock or unit.Next)
			unit.Next = math.min(unit.Next, now)
			emit(state, { T = "Rush", U = unit.Key, Passive = unit.PassiveName })
		end
	end
end

-- Casca de Coco: sai do coco (definida perto do playTurn; aqui antes porque quem revive dentro dele sai)
local shellLeave: (State, Unit, Unit?) -> ()

-- Máquina de encolhimento (carta da masmorra, 14/12/2026): quem deu o golpe final ganha um acúmulo (menor na tela e
-- + Percent de Velocidade por cima de tudo, speedOf). Evento "Shrink" no mesmo instante da queda
local function shrinkKill(state: State, unit: Unit)
	local effect = effects(unit, "Shrink")[1] :: any
	if not effect or not unit.Alive or unit.Hp <= 0 then
		return
	end
	local holder = unit :: any
	if (holder.ShrinkStacks or 0) >= (effect.MaxStacks or math.huge) then
		return -- no máximo: nada muda
	end
	holder.ShrinkStacks = (holder.ShrinkStacks or 0) + 1
	emit(state, {
		T = "Shrink",
		U = unit.Key,
		Stacks = holder.ShrinkStacks,
		Pct = (effect.Percent or 0) * holder.ShrinkStacks,
		Spd = round(unit.Spd * shrinkFactor(unit)),
	})
end

local function unitByKey(state: State, key: string?): Unit?
	for _, unit in state.units do
		if unit.Key == key then
			return unit
		end
	end
	return nil
end

-- Quem chegou a 0 de Vida: volta (Sete Vidas) ou cai.
-- credit = quem deu o golpe final quando não é o killer (queimadura, veneno, explosão: o killer leva a explosão do
-- Bombombini, o credit só conta a morte; 14/12/2026)
local function checkDown(state: State, unit: Unit, killer: Unit?, credit: Unit?)
	if not unit.Alive or unit.Hp > 0 then
		return
	end
	-- Fúria berserk (LastStand, carta do Portal da Masmorra; 10/12/2026, pedido do usuário): ia cair = fica de pé com 1
	-- de Vida, sem poder cair, rouba o próximo turno (Rush) e dá Hits golpes seguidos (playTurn); depois cai. Uma vez
	-- por luta; vale antes do reviver (caiu depois dos golpes = o reviver ainda pode levantar)
	local holder = unit :: any
	local stand = effects(unit, "LastStand")[1]
	if stand and not holder.LastStandUsed then
		holder.LastStandUsed = true
		holder.Undying = true
		holder.LastStandName = (stand :: any).Name
		holder.LastStandHits = math.max(1, math.floor(((stand :: any).Hits or 4) + 0.5))
		holder.Rush = true
		unit.Next = math.min(unit.Next, if timed(state) then worldNow(state) else (state.clock or unit.Next))
		unit.Hp = 1
		emit(state, { T = "LastStand", U = unit.Key, Hp = unit.Hp, Passive = (stand :: any).Name })
		emit(state, { T = "Expire", U = unit.Key, Status = "Berserk" })
		return
	end
	-- Pool (Segunda chance do Portal da Masmorra, 09/12/2026): cargas divididas pelo time inteiro (PoolUses no lado),
	-- não por brainrot; o evento leva o Pool para o servidor descontar as cargas usadas.
	-- Vários efeitos de reviver (10/12/2026, pedido do usuário: Trippi Troppi + bênção Ressurreição = levanta duas
	-- vezes): cada um tem os próprios usos; vale o primeiro que ainda tem
	-- Mártir explosivo (DeathBurst): explode em TODA queda, também nas que ele levanta de novo (12/12/2026,
	-- pedido do usuário; antes só na queda final). Devolve se acertou alguém
	local burstHit: { Unit } = {}
	local function burstNow(): boolean
		local burstShare = 0
		for _, effect in effects(unit, "DeathBurst") do
			burstShare += effect.Percent or 0
		end
		local hit = false
		if burstShare > 0 then
			local full = math.max(1, round(burstShare * unit.MaxHp))
			for _, foe in areaOf(state, unit) do
				if foe.Alive and foe.Hp > 0 then
					local amount = full
					hurt(foe, amount, 1)
					emit(state, {
						T = "DeathBlast",
						U = unit.Key,
						Target = foe.Key,
						Dmg = amount,
						True = true,
						Hp = foe.Hp,
						Shield = foe.Shield,
						Burst = true,
						First = if not hit then true else nil,
					})
					table.insert(burstHit, foe)
					hit = true
				end
			end
		end
		return hit
	end
	local revive: Effect? = nil
	local pool, poolKey = nil, nil
	local used: { [any]: number } = (unit :: any).ReviveUses or {}
	for _, effect in effects(unit, "Revive") do
		local effectPool = (effect :: any).Pool
		local key = if effectPool then `{unit.Side}:{effectPool}` else nil
		local usable = if key
			then ((state.pools or {})[key] or 0) < ((effect :: any).PoolUses or 1)
			else (used[effect] or 0) < (effect.Uses or 1)
		if usable then
			revive, pool, poolKey = effect, effectPool, key
			break
		end
	end
	if revive then
		burstNow()
		if poolKey then
			state.pools = state.pools or {}
			state.pools[poolKey] = (state.pools[poolKey] or 0) + 1
		else
			used[revive] = (used[revive] or 0) + 1
			(unit :: any).ReviveUses = used
		end
		unit.Revives += 1
		-- Caiu dentro do coco (Burbaloni, 13/12/2026, bug do usuário): sai do coco antes de levantar, com o escudo dele
		if (unit :: any).Shell then
			shellLeave(state, unit)
			unit.Shield = 0
		end
		unit.Hp = math.max(1, round((revive.Percent or 0) * unit.MaxHp))
		unit.Burn = nil
		if unit.Poison then
			unit.Poison = nil
			emit(state, { T = "Expire", U = unit.Key, Status = "Poison" })
		end
		unit.Stun = 0
		(unit :: any).Iced = nil
		table.clear(unit.Debuffs)
		unit.Vulnerable = 0
		unit.Fury += revive.Fury or 0
		emit(state, {
			T = "Revive",
			U = unit.Key,
			Hp = unit.Hp,
			Passive = (revive :: any).Name or unit.PassiveName,
			Pool = pool,
		})
		for _, foe in burstHit do
			checkDown(state, foe, nil, unit)
		end
		return
	end
	unit.Alive = false
	(unit :: any).Bubble = nil -- caiu na bolha (queimadura): a tela estoura ela junto da queda
	-- Explosão ao morrer (DeathBlast, Bombombini Gusini; 15/11/2026, pedido do usuário): quem o derrubou leva
	-- Multiplier × o Ataque dele, direto (sem esquiva). Sai no MESMO instante da queda (o evento vem antes do "Death",
	-- a tela mostra os dois juntos), mas conta DEPOIS: se o time dele acabou aqui, ele já perdeu (emptiedFirst), mesmo
	-- que a explosão derrube o último do outro time
	local blasts = if killer and killer.Alive and killer.Hp > 0 then effects(unit, "DeathBlast") else {}
	local blasted = false
	for _, effect in blasts do
		if killer and killer.Alive and killer.Hp > 0 then
			local blast = math.max(1, round((effect.Multiplier or 1) * attackOf(unit)))
			local _, over = hurt(killer, blast)
			emit(state, {
				T = "DeathBlast",
				U = unit.Key,
				Target = killer.Key,
				Dmg = blast,
				Over = BattleEngine.over(over),
				Hp = killer.Hp,
				Shield = killer.Shield,
				Passive = unit.PassiveName,
			})
			blasted = true
		end
	end
	-- Mártir explosivo (DeathBurst, cartas do Portal da Masmorra; 09/12/2026, pedido do usuário): ao cair, explode
	-- Percent × a Vida máxima dele em TODOS os inimigos de pé, direto (sem esquiva). Um evento "DeathBlast" por alvo
	-- (Burst = true; First no primeiro: a tela explode nele uma vez só). 12/12/2026 (pedido do usuário): dano
	-- verdadeiro, atravessa o escudo também (True no evento: número rosa)
	if burstNow() then
		blasted = true
	end
	emit(state, { T = "Death", U = unit.Key })
	local taker = credit or killer
	if taker and taker.Side ~= unit.Side then
		shrinkKill(state, taker)
	end
	if blasted and not state.emptiedFirst then
		local standing = false
		for _, mate in state.sides[unit.Side] do
			standing = standing or (mate.Alive and not mate.Dummy)
		end
		if not standing then
			state.emptiedFirst = unit.Side
		end
	end
	if state.onDeath then
		state.onDeath(unit)
	end
	if blasted and killer then
		checkDown(state, killer, nil, unit)
	end
	for _, foe in burstHit do
		if foe ~= killer then
			checkDown(state, foe, nil, unit)
		end
	end
end

-- Lista das lentidões de um brainrot para a tela (17/11/2026, pedido do usuário): um ícone por fonte, só a mais forte
-- vale (Active). Evento "Slows" { U, List = { { Pct, Turns, Until, Active } } }, mandado sempre que a lista muda
local function emitSlows(state: State, unit: Unit)
	local list, strongest = {}, nil
	for key, debuff in unit.Debuffs do
		if debuff.Stat == "Spd" then
			local entry = {
				Key = key,
				Pct = debuff.Percent,
				Turns = debuff.Turns,
				Until = (debuff :: any).Until,
				Global = if (debuff :: any).EndTurn then true else nil, -- conta os turnos de todos ("turno global")
			}
			table.insert(list, entry)
			if not strongest or entry.Pct > strongest.Pct then
				strongest = entry
			end
		end
	end
	table.sort(list, function(a, b)
		if a.Pct ~= b.Pct then
			return a.Pct > b.Pct
		end
		return a.Key < b.Key
	end)
	for _, entry in list do
		entry.Active = entry == strongest or nil
		entry.Key = nil
	end
	emit(state, { T = "Slows", U = unit.Key, List = list })
end

local function hasDebuff(unit: Unit, stat: string): boolean
	for _, debuff in unit.Debuffs do
		if debuff.Stat == stat then
			return true
		end
	end
	return false
end

-- Enfraquecimento: o mesmo, vindo da mesma passiva, não acumula (só renova). Retorna se mudou algo.
-- Nada dura para sempre (12/11/2026): Turns ausente ou 0 vira CombatConfig.MinDebuffTurns
local function debuffTurns(effect: any): number
	return math.max(CombatConfig.MinDebuffTurns, math.floor(tonumber(effect.Turns) or 0))
end

local function applyDebuff(state: State, source: Unit, target: Unit, effect: Effect): boolean
	local stat = effect.Stat or "Atk"
	local key = `{source.PassiveId}:{stat}`
	local turns = debuffTurns(effect)
	local seconds = timed(state)
	-- Arena: dura turnos × turnSeconds a partir de agora (Until); na luta por turnos, Turns conta os turnos dele
	local untilAt = if seconds then worldNow(state) + turns * seconds else nil
	local existing = target.Debuffs[key]
	if existing then
		if untilAt then
			if (existing.Until or 0) >= untilAt then
				return false
			end
			existing.Until = untilAt
			if stat == "Spd" then
				emitSlows(state, target)
			end
			return true
		end
		if existing.Turns >= turns then
			return false
		end
		existing.Turns = turns
		if (existing :: any).EndTurn then
			(existing :: any).EndTurn = state.turns + turns
		end
		if stat == "Spd" then
			emitSlows(state, target)
		end
		return true
	end
	target.Debuffs[key] = { Stat = stat, Percent = effect.Percent or 0, Turns = turns, Until = untilAt } :: any
	-- Global (16/12/2026, pedido do usuário; Gravidade da Vaca Saturno): conta os turnos de TODOS, como veneno e
	-- queimadura, não os dele. Acaba depois do turno EndTurn (tickGlobalDebuffs); Arena continua pela hora (Until)
	if (effect :: any).Global and not untilAt then
		(target.Debuffs[key] :: any).EndTurn = state.turns + turns
	end
	if stat == "Spd" then
		emitSlows(state, target)
	end
	-- Velocidade mudou: o próximo turno dele é recalculado inteiro com a velocidade nova, a partir do último
	-- (06/11/2026, pedido do usuário: quem ia jogar logo depois pode passar para trás de outro)
	if stat == "Spd" then
		target.Next = math.max(target.Next, target.LastAt + intervalOf(target))
	end
	return true
end

local function tryStun(
	state: State,
	source: Unit,
	target: Unit,
	turns: number,
	passiveName: string,
	vulnerable: number?,
	trap: boolean?,
	ice: boolean?, -- congelado no bloco de gelo (carta Congelamento; só o visual muda)
	bury: boolean? -- enterrado no chão até o atordoamento acabar (THUMP do Morangofanto; só o visual muda)
)
	-- Já atordoado por outro: o atordoamento não renova, mas o esmagão enterra ele do mesmo jeito, até acabar
	local function buryOnly()
		if bury and target.Stun > 0 and not target.StunImmune then
			(target :: any).BuriedStun = true
			emit(state, {
				T = "Status",
				U = source.Key,
				Target = target.Key,
				Status = "Stun",
				Turns = target.Stun,
				Buried = true,
				Quiet = true,
				Passive = passiveName,
			})
		end
	end
	local wasBuried = target.Stun > 0 and (target :: any).BuriedStun == true
	local seconds = timed(state)
	if seconds then
		-- Arena: atordoado até StunUntil (turnos × turnSeconds); Stun > 0 só marca que está atordoado
		local untilAt = worldNow(state) + turns * seconds
		if target.StunImmune or (target.Stun > 0 and untilAt <= (target.StunUntil or 0)) then
			buryOnly()
			return
		end
		target.StunUntil = untilAt
		target.Stun = math.max(target.Stun, turns)
	else
		if target.StunImmune or turns <= target.Stun then
			buryOnly()
			return
		end
		target.Stun = turns
	end
	(target :: any).BuriedStun = bury == true or wasBuried
	if vulnerable and vulnerable > target.Vulnerable then
		target.Vulnerable = vulnerable
	end
	if ice then
		(target :: any).Iced = true -- no gelo até o atordoamento acabar (inIce)
	end
	emit(state, {
		T = "Status",
		U = source.Key,
		Target = target.Key,
		Status = "Stun",
		Turns = turns,
		Trap = trap,
		Ice = ice,
		Buried = bury,
		Passive = passiveName,
	})
end

-- Enterrado pelo THUMP do Morangofanto (16/12/2026, pedido do usuário: completamente paralisado): não esquiva
local function isBuried(unit: Unit): boolean
	return (unit :: any).BuriedStun == true and unit.Stun > 0
end

-- Efeitos de acerto do atacante (o alvo levou dano e continua de pé)
local function applyOnHit(state: State, attacker: Unit, target: Unit, patternStun: number?, bury: boolean?)
	if patternStun and patternStun > 0 then
		tryStun(state, attacker, target, patternStun, attacker.PassiveName, nil, nil, nil, bury)
	end
	for _, effect in effects(attacker, "Stun") do
		if not basicHolds(state, attacker, effect) and roll(state, effect.Chance) then
			tryStun(state, attacker, target, effect.Turns or 1, attacker.PassiveName, effect.Vulnerable)
		end
	end
	for _, effect in effects(attacker, "Burn") do
		if not basicHolds(state, attacker, effect) and roll(state, effect.Chance) then
			local turns = effect.Turns or 1
			local current = target.Burn
			local seconds = timed(state)
			-- Arena: queima a cada turnSeconds (NextTick), Turns vezes
			local renew = if seconds
				then not current or (current :: any).Until < worldNow(state) + turns * seconds
				else not current or current.Turns < turns
			if renew then
				-- By = quem queimou (o dano da queimadura conta para ele na tabela de dano; Shared/Brainrot/BattleDamage)
				local burn: any = { Percent = effect.Percent or 0, Turns = turns, By = attacker.Key }
				if seconds then
					local at = worldNow(state)
					burn.Until = at + turns * seconds
					burn.NextTick = at + seconds
				end
				target.Burn = burn
				emit(state, {
					T = "Status",
					U = attacker.Key,
					Target = target.Key,
					Status = "Burn",
					Turns = turns,
					Pct = effect.Percent,
					Passive = attacker.PassiveName,
				})
			end
		end
	end
	-- Queimadura em acúmulos (Scorch, carta "Brasa viva" do Lutador; 11/12/2026, pedido do usuário): todo golpe que
	-- acerta põe Stacks acúmulos; cada um tira Percent × o Ataque de quem queimou por turno do queimado, até o fim da luta.
	-- Uma queimadura por atacante (11/12/2026, pedido do usuário: o dano depende do Ataque de quem queimou, então dois
	-- atacantes = duas queimaduras e dois ícones, não uma só somada): target.Scorch = lista na ordem em que pegou fogo
	local scorchStacks, scorchPercent = 0, 0
	for _, effect in effects(attacker, "Scorch") do
		scorchStacks += (effect :: any).Stacks or 0
		scorchPercent = math.max(scorchPercent, (effect :: any).Percent or 0)
	end
	if scorchStacks > 0 and target.Alive and target.Hp > 0 then
		local list: any = (target :: any).Scorch
		if not list then
			list = {}
			(target :: any).Scorch = list
		end
		local scorch: any = nil
		for _, entry in list do
			if entry.By == attacker.Key then
				scorch = entry
				break
			end
		end
		if not scorch then
			scorch = { Stacks = 0, PerStack = 0, By = attacker.Key }
			table.insert(list, scorch)
		end
		scorch.Stacks += scorchStacks
		scorch.PerStack = math.max(scorch.PerStack, scorchPercent * attackOf(attacker))
		emit(state, {
			T = "Status",
			U = attacker.Key,
			Target = target.Key,
			Status = "Scorch",
			Source = attacker.Key, -- um ícone por atacante
			Pct = scorchPercent,
			Stacks = scorch.Stacks,
			Quiet = scorch.Stacks > scorchStacks or nil, -- texto "QUEIMANDO!" só na primeira vez
		})
	end
	for _, effect in effects(attacker, "Debuff") do
		if
			not effect.AtStart
			and not basicHolds(state, attacker, effect)
			and roll(state, effect.Chance or 1)
			and applyDebuff(state, attacker, target, effect)
		then
			emit(state, {
				T = "Status",
				U = attacker.Key,
				Target = target.Key,
				Status = STATUS_OF_STAT[effect.Stat or "Atk"],
				Turns = debuffTurns(effect),
				Pct = effect.Percent,
				Passive = attacker.PassiveName,
			})
		end
	end
end

-- Veneno (efeito Poison, Cheiro de problema do Pa Pa Pim Pa Pa Pum; 06/12/2026, pedido do usuário): +1 acúmulo no
-- alvo, até MaxStacks. Cada acúmulo tira Percent da Vida máxima por turno em dano verdadeiro, até o fim da luta.
-- First = o 1º acúmulo (a tela mostra "ENVENENADO" grande e toca o som)
local function addPoison(state: State, source: Unit, target: Unit, effect: any)
	if not target.Alive or target.Hp <= 0 then
		return
	end
	-- Imune a veneno (Antídoto, carta lendária do Tanque na Masmorra; 10/12/2026)
	if #effects(target, "PoisonImmune") > 0 then
		return
	end
	local current: any = target.Poison
	local limit = effect.MaxStacks or 1
	if current and current.Stacks >= limit then
		current.By = source.Key
		return
	end
	local first = current == nil
	if first then
		-- Super chefe (06/12/2026, pedido do usuário): o veneno faz só SuperBossShare do dano nele (um terço desde 07/12/2026)
		local share = if target.SuperBoss then effect.SuperBossShare or 1 else 1
		current = { Percent = effect.Percent or 0, Stacks = 0, By = source.Key, Share = share }
		local seconds = timed(state)
		if seconds then
			current.NextTick = worldNow(state) + seconds
		end
		target.Poison = current
	end
	current.Stacks += 1
	current.By = source.Key
	current.Percent = math.max(current.Percent, effect.Percent or 0)
	emit(state, {
		T = "Status",
		U = source.Key,
		Target = target.Key,
		Status = "Poison",
		Pct = current.Percent * current.Share,
		Stacks = current.Stacks,
		First = first or nil,
		Passive = if effect.Silent then nil else source.PassiveName,
	})
end

-- Cargas por golpe levado (HitCharge, Mordida Suculenta do Glorbo; 28/11/2026, pedido do usuário): todo golpe que ele
-- leva e acerta (básico, habilidade, área, contra-ataque) dá uma carga, até Need. Com Need, o próximo ataque dele vira o
-- Step (chargedStep, no act) e gasta todas. Na tela (bolinhas em cima do nome): o evento "Charges" do começo da luta
-- mostra as vazias; o resto vai NO PRÓPRIO GOLPE para acender/apagar na hora da pancada (28/11/2026, pedido do usuário:
-- em evento separado aparecia depois da animação inteira): Charge = cargas de quem levou depois deste golpe;
-- ChargeSpent = este Attack é o da carga cheia (apaga as de quem bate)
-- Bolha do Prr Prr Aquapim (29/11/2026, pedido do usuário): as mesmas cargas (Need no efeito Bubble), começando com
-- StartCharges; com Need, o próximo ataque é a bolha (chargedBubble, no playTurn)
local function chargeEffect(unit: Unit): any?
	local glorbo = effects(unit, "HitCharge")[1]
	if glorbo then
		return glorbo
	end
	for _, effect in effects(unit, "Bubble") do
		if (effect :: any).Need then
			return effect
		end
	end
	return nil
end

-- No máximo UMA carga por turno do oponente (30/11/2026, pedido do usuário): habilidade de vários golpes (rajada do
-- Bobrito, pancadas do Tung, Za Warudo) não enche as cargas de uma vez; ataque básico e habilidade valem igual
local function chargeHit(state: State, unit: Unit)
	local effect = chargeEffect(unit)
	if not effect then
		return
	end
	local holder = unit :: any
	if holder.ChargeTurn == state.turns then
		return
	end
	holder.ChargeTurn = state.turns
	local count = holder.HitCharges or 0
	if count < (effect.Need or 3) then
		holder.HitCharges = count + 1
	end
end

-- O ataque deste turno é o da carga cheia? Devolve o passo (e zera as cargas) ou nil
local function chargedStep(unit: Unit): any?
	local effect = effects(unit, "HitCharge")[1] :: any
	local holder = unit :: any
	if not effect or (holder.HitCharges or 0) < (effect.Need or 3) then
		return nil
	end
	holder.HitCharges = 0
	return effect.Step or {}
end

-- Bolha com as cargas cheias? Devolve o efeito (as cargas só zeram se a bolha sair, no playTurn)
local function chargedBubble(unit: Unit): any?
	local effect = chargeEffect(unit)
	if not effect or effect.Type ~= "Bubble" or ((unit :: any).HitCharges or 0) < effect.Need then
		return nil
	end
	return effect
end

-- Cargas de TODAS as habilidades que carregam batendo ou apanhando (30/11/2026, pedido do usuário; regras em
-- Shared/Brainrot/ChargeRules): bolinhas embaixo da barra de vida. A habilidade com cargas do brainrot (guardada)
local function chargeInfo(unit: Unit): ChargeRules.Info?
	local holder = unit :: any
	if holder.ChargeInfo == nil then
		local list = {}
		for _, kind in ChargeRules.Kinds do
			for _, effect in unit.Effects[kind] or NO_EFFECTS do -- direto na lista: fica guardado, o gelo não conta
				table.insert(list, effect)
			end
		end
		holder.ChargeInfo = ChargeRules.info(list) or false
	end
	return holder.ChargeInfo or nil
end

-- Quantas cargas ele tem agora (pela conta de cada habilidade no motor)
local function chargeCount(unit: Unit, info: ChargeRules.Info): number
	local holder = unit :: any
	local count = 0
	if info.Kind == "Hit" then
		count = holder.HitCharges or 0
	elseif info.Kind == "Hurt" then
		count = if (holder.Charged or 1) > 1 then 1 else 0
	elseif info.Kind == "Shell" then
		count = if holder.Shell then 0 else holder.ShellCount or 0
	elseif info.Kind == "Dealt" then
		count = (holder.DealtCount or 0) % (info.Every or 1)
	elseif info.Kind == "Period" then
		count = ChargeRules.periodCount(info, unit.Attacks)
	end
	return math.clamp(count, 0, info.Need)
end

-- Manda as cargas para a tela quando mudam: num campo de um evento que já existe (event[field]: Charge = de quem levou
-- o golpe, AttackerCharge = de quem bateu; acendem/apagam na pancada) ou num evento "Charges" próprio
syncCharge = function(state: State, unit: Unit, event: { [string]: any }?, field: string?)
	local info = chargeInfo(unit)
	if not info then
		return
	end
	local holder = unit :: any
	local count = chargeCount(unit, info)
	if holder.ShownCharge == count then
		return
	end
	holder.ShownCharge = count
	if event and field then
		event[field] = count
		if field == "AttackerCharge" and count == 0 then
			event.ChargeSpent = true -- gastou todas (o nome antigo, das ferramentas de teste)
		end
	else
		emit(state, { T = "Charges", U = unit.Key, Charges = count, Max = info.Need })
	end
end

-- Fim de um ataque: as cargas de quem bateu vão no 1º golpe dele (acendem/apagam na pancada); sem golpe, evento próprio
local function syncAttackerCharge(state: State, unit: Unit, mark: number)
	if not chargeInfo(unit) then
		return
	end
	for index = mark + 1, #state.events do
		local event = state.events[index]
		if
			event.U == unit.Key
			and event.Target
			and (event.T == "Attack" or event.T == "Blow" or event.T == "Extra")
		then
			syncCharge(state, unit, event, "AttackerCharge")
			return
		end
	end
	syncCharge(state, unit)
end

type StrikeOptions = {
	Multiplier: number?,
	ForcedCrit: number?, -- crítico garantido com esse multiplicador (padrão de ataques)
	StunTurns: number?,
	Passive: string?, -- passiva que aparece no golpe
	Fx: string?, -- animação especial na tela da luta
	FxFirst: boolean?, -- primeiro golpe da animação (golpe em área: um evento por alvo)
	Chain: number?, -- 2º, 3º extra seguido
	All: boolean?, -- golpe em área
	Wave: {}?, -- o mesmo golpe em área (todos os alvos dele): o Julgamento de Eyros sai em todos, com 33%
	Assist: boolean?, -- golpe no alvo agarrado (Grab do Glorbo; o strike também marca sozinho pelo state.grabbed)
	Basic: boolean?, -- ataque básico (não é passo de habilidade): o que o RetaliateDebuff do alvo responde
	-- Dano verdadeiro (revide do Cappuccino, 17/11/2026): atravessa 100% da redução de dano e do escudo
	True: boolean?,
	-- Dano pela Vida máxima de quem bate (THUMP do Morangofanto, 16/12/2026, pedido do usuário): esta fração dela no lugar
	-- do Ataque × variação; crítico, redução e escudo valem como em qualquer golpe
	OwnHpDamage: number?,
	Bury: boolean?, -- o atordoamento deste golpe enterra o alvo (só o visual: Buried no evento Status)
	-- Quebra o escudo INTEIRO antes do dano, que vai todo na Vida (esmagão do Morangofanto, 16/12/2026, pedido do usuário)
	BreakShield: boolean?,
	Twin: boolean?, -- golpe do ataque duplo (TwinStrike, Morbura): o 2º ("Blow") vale como ataque básico inteiro
}

local riposte: (State, Unit, Unit, StrikeOptions) -> ()

-- Roubo de vida (14/11/2026, pedido do usuário: vale para TODO dano que o brainrot causa): golpe, Jakalopita, Julgamento,
-- espinhos, escudo que explode e queimadura
local function stealLife(state: State, unit: Unit, amount: number, direct: boolean?)
	if amount <= 0 then
		return
	end
	for _, effect in effects(unit, "Lifesteal") do
		-- Fonte na tabela: com Name = artefato (Lâmina de Dante); Silent sem Name = árvore de skills; senão a habilidade
		local extra = effect :: any
		local from = if extra.Name then "Dante" elseif extra.Silent then "Tree" else "Lifesteal"
		heal(state, unit, round((effect.Percent or 0) * amount), nil, nil, true, extra.Silent, from)
	end
	-- Escudo de sangue (ShieldSteal, carta Lendária do Lutador na Masmorra; 14/12/2026, pedido do usuário): igual ao
	-- roubo de vida, mas Percent do dano causado vira escudo. Steal = a tela mostra junto com o golpe. Só dano de ataque
	-- básico e habilidade (direct; 14/12/2026, pedido do usuário): espinhos, queimadura, veneno, raio etc. não contam
	if direct and unit.Alive then
		for _, effect in effects(unit, "ShieldSteal") do
			local gain = round((effect.Percent or 0) * amount)
			if gain > 0 then
				unit.Shield += gain
				emit(state, { T = "Shield", U = unit.Key, Amount = unit.Shield, Gain = gain, Steal = true })
			end
		end
	end
end

-- Crítico de um golpe: base (CombatConfig) + Crit das passivas/árvore + ForcedCrit. Crítico recarrega a esquiva
-- garantida (FirstDodge do Cappuccino), até Recharges vezes na luta; simulate = só a conta, sem recarregar
local function rollCrit(state: State, attacker: Unit, options: StrikeOptions, simulate: boolean?): (number, boolean)
	-- Um sorteio só (20/11/2026, pedido do usuário): as chances SOMAM (base + passivas + árvore + artefatos), igual à
	-- tela; 100%+ nunca falha. Multiplicador = o maior das fontes; nome da passiva se alguma não-Silent tiver chance
	local chance, multiplier, named = CombatConfig.BaseCritChance, CombatConfig.BaseCritMultiplier, false
	for _, effect in effects(attacker, "Crit") do
		chance += effect.Chance or 0
		multiplier = math.max(multiplier, effect.Multiplier or CombatConfig.BaseCritMultiplier)
		if (effect.Chance or 0) > 0 and not (effect :: any).Silent then
			named = true
		end
	end
	local crit, critByPassive = 1, false
	if chance >= 1 or roll(state, chance) then
		crit, critByPassive = multiplier, named
	end
	if options.ForcedCrit and options.ForcedCrit > crit then
		crit, critByPassive = options.ForcedCrit, true
	end
	-- Dano crítico a mais (CritDamage, carta da Masmorra; 11/12/2026, pedido do usuário): soma Bonus no multiplicador
	-- do crítico (1,75x + 0,8 = 2,55x)
	if crit > 1 then
		for _, effect in effects(attacker, "CritDamage") do
			crit += (effect :: any).Bonus or 0
		end
		-- Chance acima de 100% vira dano crítico pela metade (11/12/2026, pedido do usuário)
		crit += CombatConfig.critOverflow(chance)
	end
	-- Crítico recarrega a esquiva garantida (FirstDodge), até Recharges vezes na luta
	if crit > 1 and not simulate then
		for _, effect in effects(attacker, "FirstDodge") do
			local holder = attacker :: any
			-- Sem Recharges = sem limite (Cappuccino desde 16/11/2026)
			if
				holder.FirstDodgeSpent
				and (effect.Recharges == nil or (holder.FirstDodgeRecharges or 0) < effect.Recharges)
			then
				holder.FirstDodgeSpent = false
				holder.FirstDodgeRecharges = (holder.FirstDodgeRecharges or 0) + 1
			end
		end
	end
	return crit, critByPassive
end

-- Dano de um golpe que acertou: Ataque efetivo × variação × crítico × multiplicadores × redução. simulate = só a conta
-- (revide do Cappuccino: o dano que ele tomaria do golpe que esquivou), sem recarregar esquiva de ninguém
-- Mãos pesadas (carta da Masmorra; 10/12/2026): o ataque básico ("Attack") tira mais Percent da Vida máxima de quem bate
local function heavyHands(attacker: Unit, kind: string): number?
	if kind ~= "Attack" then
		return nil
	end
	local share = 0
	for _, effect in effects(attacker, "OwnHpHit") do
		share += effect.Percent or 0
	end
	return if share > 0 then share * attacker.MaxHp else nil
end

-- Golpe sorrateiro (Ambush, masmorra; 11/12/2026, pedido do usuário): no 1º turno de quem tem, todo golpe (ataque ou
-- habilidade) causa Percent a mais; cópias somam
local function ambushOf(attacker: Unit): number
	if not (attacker :: any).FirstTurnActive then
		return 1
	end
	local bonus = 0
	for _, effect in effects(attacker, "Ambush") do
		bonus += effect.Percent or 0
	end
	return 1 + bonus
end

-- Pedrada de trás (BackShot): Percent a mais por brainrot no caminho até o alvo; na Arena, mais FarPercent em quem não
-- está perto (16/12/2026, pedido do usuário). Os dois somam
local function backShotOf(state: State, attacker: Unit, target: Unit): number
	local shot = effects(attacker, "BackShot")[1]
	if not shot then
		return 1
	end
	local far = state.farFrom ~= nil and state.farFrom(attacker, target)
	return 1
		+ (shot.Percent or 0) * betweenOf(state, attacker, target)
		+ (if far then (shot :: any).FarPercent or 0 else 0)
end

local function rollDamage(
	state: State,
	attacker: Unit,
	target: Unit,
	options: StrikeOptions,
	simulate: boolean?,
	flat: number?
): (number, number, boolean, boolean, boolean, string?, boolean, number, number, number)
	local variation = state.rng:NextNumber(CombatConfig.DamageMin, CombatConfig.DamageMax)
	local crit, critByPassive = rollCrit(state, attacker, options, simulate)
	local executed = false
	for _, effect in effects(attacker, "Execute") do
		local multiplier = effect.Multiplier or 1
		if target.Hp <= (effect.Threshold or 0) * target.MaxHp and multiplier > crit then
			crit, critByPassive, executed = multiplier, true, true
		end
	end
	local reduction, shownReduction = 1, false
	for _, effect in effects(target, "DamageReduction") do
		if roll(state, effect.Chance or 1) then
			reduction *= 1 - (effect.Percent or 0)
			shownReduction = shownReduction or not (effect :: any).Silent
		end
	end
	-- Guarda do 1º golpe (FirstHitGuard, Blueberrini; 18/11/2026): Percent de redução até levar o 1º golpe
	if not (target :: any).FirstHitTaken then
		for _, effect in effects(target, "FirstHitGuard") do
			reduction *= 1 - (effect.Percent or 0)
			shownReduction = true
		end
	end
	-- Caçador de Escudos (chefe da Torre): muito mais dano em quem está sem escudo, bem menos em quem tem
	local hunter, hunterName = 1, nil
	for _, effect in effects(attacker, "ShieldHunter") do
		if target.Shield > 0 and not inIce(target) then
			hunter *= effect.ShieldMultiplier or 1
		else
			hunter *= effect.NoShieldMultiplier or 1
			hunterName = (effect :: any).Name
		end
	end
	local shatter = target.Stun > 0 and target.Vulnerable > 0
	-- Penetração de redução de dano (Chamas de Goes, 15/11/2026): tira esta fração da redução que sobrou depois do teto
	local unpierced = math.max(1 - CombatConfig.MaxDamageReduction, reduction * (1 - guardOf(target))) -- teto de 90%
	local guarded = unpierced + (1 - unpierced) * pierceOf(attacker, "ReductionPierce")
	if options.True then -- dano verdadeiro: nenhuma redução vale
		unpierced, guarded, shownReduction = 1, 1, false
	end
	local base = if options.OwnHpDamage then options.OwnHpDamage * attacker.MaxHp else attackOf(attacker) * variation
	local raw = base
		* hunter
		* crit
		* (options.Multiplier or 1)
		* guarded
		* (if shatter then 1 + target.Vulnerable else 1)
		* (if state.damageBonus then state.damageBonus() else 1)
		* ambushOf(attacker)
		* backShotOf(state, attacker, target)
	-- Dano fixo a mais (Mãos pesadas: % da Vida máxima de quem bate; 10/12/2026): passa pela redução, sem crítico
	raw += (flat or 0) * guarded
	local damage = math.max(1, round(raw))
	-- Dano a mais só pela penetração de redução (tabela de dano: pedaço "Chamas de Goes"; 15/11/2026, pedido do usuário)
	local pierced = if guarded > unpierced
		then math.max(0, math.min(damage, round(raw)) - math.max(1, round(raw * unpierced / guarded)))
		else 0
	-- Dano sem NENHUMA redução (DamageReduction, Guarda do 1º golpe, Guard): base dos espinhos (18/11/2026, pedido do
	-- usuário: espinhos são pré-mitigação, redução de dano não diminui o que volta)
	local unreduced = if guarded > 0 then math.max(1, round(raw / guarded)) else damage
	-- Quanto do golpe veio do dano fixo (tabela de dano: "Mãos pesadas"; 17/12/2026, pedido do usuário)
	local heavy = if flat and raw > 0 then damage * flat * guarded / raw else 0
	return damage, crit, critByPassive, executed, shownReduction, hunterName, shatter, pierced, unreduced, heavy
end

-- Pele de metal (MetalSkin, carta Lendária do Tanque na Masmorra; 16/12/2026, pedido do usuário): já começa a luta
-- ligada; o próximo ataque que ele levar causa Percent a menos no dano FINAL: depois das reduções dele, e vale também para
-- dano verdadeiro, Jakalopita, Julgamento e estouro da bolha. Gastou = volta depois de Every turnos GERAIS (de qualquer
-- brainrot, perdidos também). "Ataque" = todos os golpes do mesmo brainrot no mesmo turno (rajada do Bobrito inteira).
-- Veneno, queimadura, espinhos, raio e explosão de quem caiu não são ataque: não gastam nem diminuem. Devolve a fração
-- do dano que passa e se este golpe é o que quebra a pele (MetalBreak no evento: a tela tira o metal na pancada)
function BattleEngine.metalHit(attacker: Unit, target: Unit): (number, boolean?)
	local skin = (target :: any).MetalSkin
	if not skin or inIce(target) or (skin.By and skin.By ~= attacker) then
		return 1, nil -- sem pele, ou outro atacante no mesmo turno (aliados na mordida do Glorbo): já gastou
	end
	local first = skin.By == nil
	skin.By = attacker
	return 1 - skin.Percent, first or nil
end

-- Pele pronta: no começo da luta (startBattle) e na volta (metalTurn)
function BattleEngine.metalReady(state: State, unit: Unit)
	local effect = effects(unit, "MetalSkin")[1]
	if not effect then
		return
	end
	(unit :: any).MetalSkin = { Percent = effect.Percent or 0 }
	emit(state, {
		T = "Status",
		U = unit.Key,
		Target = unit.Key,
		Status = "MetalSkin",
		Pct = effect.Percent or 0,
		Turns = 0,
		Quiet = true,
	})
end

-- Fim de cada turno, de qualquer brainrot: acaba a pele que levou um ataque nele, e volta a gasta há Every turnos
function BattleEngine.metalTurn(state: State)
	for _, unit in state.units do
		local holder = unit :: any
		local skin = holder.MetalSkin
		if skin and skin.By then
			holder.MetalSkin = nil
			holder.MetalSpent = state.turns
			if unit.Alive then
				emit(state, { T = "Expire", U = unit.Key, Status = "MetalSkin" })
			end
		elseif not skin and holder.MetalSpent and unit.Alive then
			local effect = effects(unit, "MetalSkin")[1] :: any
			if effect and state.turns - holder.MetalSpent >= (effect.Every or 1) then
				BattleEngine.metalReady(state, unit)
			end
		end
	end
end

-- Um golpe: "Attack" (principal), "Extra", "Blow" (golpe a mais do padrão) ou "Counter". Devolve se acertou (false =
-- o alvo esquivou)
-- Casca de Coco: conta um golpe dado ou levado (definida perto do playTurn)
local shellCount: (State, Unit, boolean?, Unit?) -> ()
local shellFlush: (State, Unit) -> ()
-- Bolha: lança uma bolha agora (definida perto do bubbleFoe); devolve se prendeu/acertou alguém. spent = saiu pelas
-- cargas cheias (ChargeSpent no evento: as bolinhas de quem lança apagam)
local castBubble: (State, Unit, any, boolean?) -> boolean

-- Fragrância de Luana (artefato, 14/12/2026, pedido do usuário; efeito HealCut): todo golpe (ataque ou habilidade) e
-- o raio dos estilhaços cortam Percent das curas que o alvo recebe por Turns turnos DELE (Arena: Turns × turnSeconds).
-- 14/12/2026 (pedido do usuário): as do MESMO brainrot somam (duas Prismáticas = 100%); de brainrots diferentes não
-- somam: vale a maior já posta e todo golpe com a fragrância renova o tempo inteiro
local function applyHealCut(state: State, source: Unit, target: Unit)
	if not target.Alive or target.Hp <= 0 then
		return
	end
	local percent, turns = 0, 0
	for _, effect in effects(source, "HealCut") do
		percent += effect.Percent or 0
		turns = math.max(turns, debuffTurns(effect))
	end
	percent = math.min(1, percent)
	if percent <= 0 then
		return
	end
	local holder = target :: any
	local seconds = timed(state)
	local untilAt = if seconds then worldNow(state) + turns * seconds else nil
	local current = holder.HealCut
	holder.HealCut =
		{ Percent = math.max(percent, if current then current.Percent else 0), Turns = turns, Until = untilAt }
	emit(state, {
		T = "Status",
		U = source.Key,
		Target = target.Key,
		Status = "HealCut",
		Pct = holder.HealCut.Percent,
		Turns = turns,
		Quiet = true,
	})
end

-- Estilhaços (Splash, cartas do Portal da Masmorra; 09/12/2026): Percent do dano vai direto nos OUTROS inimigos de pé
-- (sem esquiva; não espalha de novo nem ativa espinhos). Desde 10/12/2026 (pedido do usuário) vale para TODO dano que
-- não é debuff: golpe, contra-ataque, golpe em área, habilidade, espinhos, escudo que estoura, bolha. Veneno e
-- queimadura não. O evento sai logo depois do dano que espalhou (a tela mostra junto)
local function splashFrom(state: State, source: Unit, target: Unit, damage: number)
	if damage <= 0 or not source.Alive then
		return
	end
	local share = 0
	for _, effect in effects(source, "Splash") do
		share += effect.Percent or 0
	end
	if share <= 0 then
		return
	end
	local full = math.max(1, round(share * damage))
	-- Artefatos de quem espalha valem no raio (10/12/2026, pedido do usuário): Chamas de Goes passam a parte delas pelo
	-- escudo (ShieldPierce) e a Jakalopita tira o Percent da Vida máxima de cada um que o raio pega. Redução de dano já
	-- não segura o raio (vai direto)
	local shieldPierce = pierceOf(source, "ShieldPierce")
	local hpShare = 0
	for _, effect in effects(source, "MaxHpHit") do
		hpShare += effect.Percent or 0
	end
	local splashed: { Unit } = {}
	local stolen = 0
	for _, foe in areaOf(state, source) do
		if foe ~= target and foe.Side ~= source.Side and foe.Alive and foe.Hp > 0 then
			local amount = full
			local _, over = hurt(foe, amount, shieldPierce)
			local extra, extraOver = 0, 0
			local share2 = hpShare * ((foe :: any).MaxHpHitShare or 1)
			if share2 > 0 and foe.Hp > 0 then
				extra = math.max(1, round(share2 * foe.MaxHp))
				_, extraOver = hurt(foe, extra, shieldPierce)
			end
			stolen += amount
			emit(state, {
				T = "Splash",
				U = source.Key,
				From = target.Key, -- quem levou o dano que espalhou (o raio sai dele; 10/12/2026)
				Target = foe.Key,
				Dmg = amount,
				Over = BattleEngine.over(over, extraOver),
				MaxHpHit = if extra > 0 then extra else nil, -- Jakalopita à parte (a tela soma; a tabela de dano separa)
				Hp = foe.Hp,
				Shield = foe.Shield,
			})
			table.insert(splashed, foe)
		end
	end
	if #splashed > 0 then
		stealLife(state, source, stolen)
		for _, foe in splashed do
			onHurt(state, foe, true)
			applyHealCut(state, source, foe)
			checkDown(state, foe, source)
		end
	end
end

local function strike(
	state: State,
	attacker: Unit,
	target: Unit,
	kind: string,
	hit: number,
	options: StrikeOptions
): boolean
	-- Estilingue (BackShot, Indo Ali): todo golpe dele que não tem efeito próprio é uma pedra atirada do lugar. Between
	-- = brainrots no caminho (a tela faz o arco passar por cima deles)
	local shot = effects(attacker, "BackShot")[1]
	local between = nil
	if shot then
		options.Fx = options.Fx or shot.Fx
		between = betweenOf(state, attacker, target)
	end
	-- 1. Esquiva do alvo (contra-ataque não pode ser esquivado). Preso na bolha (Bubble) não esquiva: o golpe sempre
	-- acerta a bolha e estoura
	-- Arena (bubble.Until): o golpe não estoura a bolha, que só estoura no fim do tempo (playTurn); só não esquiva
	local bubble = (target :: any).Bubble
	local bubbled = bubble ~= nil
	local timedBubble = bubbled and bubble.Until ~= nil
	-- Congelado também não esquiva de nada (como na bolha)
	local noDodge = bubbled or inIce(target) or isBuried(target)
	-- Esquiva garantida do 1º golpe (Golpe Ninja do Cappuccino): fica pronta de novo quando ele acerta um crítico
	if kind ~= "Counter" and not noDodge then
		local holder = target :: any
		if effects(target, "FirstDodge")[1] then
			if not holder.FirstDodgeSpent then
				holder.FirstDodgeSpent = true
				emit(state, {
					T = kind,
					U = attacker.Key,
					Target = target.Key,
					Hit = hit,
					Dmg = 0,
					Dodged = true,
					Fx = options.Fx,
					FxFirst = options.FxFirst,
					Between = between,
					Hp = target.Hp,
					Shield = target.Shield,
					Passive = target.PassiveName,
				})
				riposte(state, target, attacker, options)
				return false
			end
		end
	end
	-- Assassino das sombras (OpeningDodge, carta do Portal da Masmorra; 10/12/2026, pedido do usuário): esquiva de tudo
	-- até acabar o Turns-ésimo turno GLOBAL (de qualquer um; 17/12/2026, pedido do usuário: era turno dele e brainrot
	-- lento, como a Vaca Saturno, esquivava de tudo por muito tempo). Contra-ataque e revide também (10/12/2026, pedido
	-- do usuário: o revide do Cappuccino matava o Lirilì com a carta)
	local opening = if not noDodge then effects(target, "OpeningDodge")[1] else nil
	if opening and state.turns <= ((opening :: any).Turns or 0) then
		emit(state, {
			T = kind,
			U = attacker.Key,
			Target = target.Key,
			Hit = hit,
			Dmg = 0,
			Dodged = true,
			Fx = options.Fx,
			FxFirst = options.FxFirst,
			Between = between,
			Hp = target.Hp,
			Shield = target.Shield,
			Passive = (opening :: any).Name,
		})
		if kind ~= "Counter" then -- esquivou de um revide: não revida de volta (sem pingue-pongue)
			riposte(state, target, attacker, options)
		end
		return false
	end
	if kind ~= "Counter" and not noDodge then
		local dodges = effects(target, "Dodge")
		local shrinkChance = shrinkDodge(target)
		if shrinkChance > 0 then
			dodges = table.clone(dodges)
			table.insert(dodges, { Type = "Dodge", Chance = shrinkChance, Silent = true } :: any)
		end
		for _, dodge in dodges do
			if roll(state, dodge.Chance) then
				emit(state, {
					T = kind,
					U = attacker.Key,
					Target = target.Key,
					Hit = hit,
					Dmg = 0,
					Dodged = true,
					Miss = dodge.Miss,
					Fx = options.Fx,
					FxFirst = options.FxFirst,
					Between = between,
					Hp = target.Hp,
					Shield = target.Shield,
					-- Esquiva do stat (base/árvore de skills, Silent) não mostra o nome da passiva
					Passive = if (dodge :: any).Silent then nil else target.PassiveName,
				})
				if (dodge.NextAttackBonus or 0) > 0 then
					target.PendingBonus = dodge.NextAttackBonus or 0
				end
				if (dodge.CounterPercent or 0) > 0 and attacker.Alive then
					strike(state, target, attacker, "Counter", 1, {
						Multiplier = dodge.CounterPercent,
						Passive = target.PassiveName,
					})
				end
				riposte(state, target, attacker, options)
				return false
			end
		end
	end

	-- Quebra-escudo (ShieldBreak, Tung; 08/12/2026, pedido do usuário): todo golpe que acerta tira Percent do MAIOR escudo
	-- que o alvo já teve, ANTES do dano (o dano já bate no escudo que sobrou)
	local shieldBroken = 0
	if target.Shield > 0 and not inIce(target) then
		local share = 0
		for _, effect in effects(attacker, "ShieldBreak") do
			share += effect.Percent or 0
		end
		if share > 0 or options.BreakShield then
			local holder = target :: any
			holder.ShieldPeak = math.max(holder.ShieldPeak or 0, target.Shield)
			shieldBroken = if options.BreakShield
				then target.Shield
				else math.min(target.Shield, math.max(1, round(math.min(1, share) * holder.ShieldPeak)))
			target.Shield -= shieldBroken
		end
	end

	-- 2. Dano (rollDamage: toda habilidade passa pela conta normal, 17/11/2026). Dano verdadeiro (options.True, revide
	-- do Cappuccino): atravessa 100% da redução de dano e do escudo
	local damage, crit, critByPassive, executed, shownReduction, hunterName, shatter, pierced, unreduced, heavy =
		rollDamage(state, attacker, target, options, nil, heavyHands(attacker, if options.Twin then "Attack" else kind))
	-- Pele de metal: corta o dano final e os extras do golpe. Os espinhos continuam pelo golpe cheio (unreduced)
	local metal, metalBreak = BattleEngine.metalHit(attacker, target)
	if metal < 1 then
		damage = math.max(1, round(damage * metal))
		pierced = math.min(damage, round(pierced * metal))
		heavy *= metal
	end
	-- Bolha: este golpe estoura ela (Pop no evento → a tela estoura e mostra "POP!"); o extra em dano verdadeiro vem depois
	if bubbled and not timedBubble then
		(target :: any).Bubble = nil
	end

	-- 3. Escudo e Vida
	local hadShield = target.Shield > 0 or (options.BreakShield == true and shieldBroken > 0)
	local hpBefore = target.Hp -- espinhos devolvem no máximo isto (07/11/2026)
	local shieldPierce = if options.True then 1 else pierceOf(attacker, "ShieldPierce")
	-- Penetração de escudo: o que passou do escudo e foi na Vida (sem ela o escudo seguraria o golpe inteiro) também é
	-- dano a mais das Chamas de Goes (Pierced no evento, só para a tabela de dano). 16/11/2026 (pedido do usuário): conta
	-- no máximo o escudo que sobrava (e a Vida): 1 de escudo e 1000 de golpe com 40% = só 1 das Chamas
	local function pierceHurt(amount: number, pure: number?): (number, number)
		local shieldBefore, hpNow = target.Shield, target.Hp
		local blocked, over = hurt(target, amount, shieldPierce, pure)
		if shieldBefore > 0 and not options.True and not inIce(target) then
			pierced += math.min(amount - blocked, shieldBefore, hpNow)
		end
		return blocked, over
	end
	local absorbed, over = pierceHurt(damage, unreduced)
	-- Jakalopita (artefato, 13/11/2026, pedido do usuário; efeito MaxHpHit): todo golpe que acerta tira mais Percent da
	-- Vida MÁXIMA do alvo, separado (a tela mostra um número roxo à parte; MaxHpHit no evento). Não conta para roubo de
	-- vida nem espinhos
	local maxHpHit, maxHpOver = 0, 0
	if target.Hp > 0 then
		local share = 0
		for _, effect in effects(attacker, "MaxHpHit") do
			share += effect.Percent or 0
		end
		-- Chefão do rodízio (15/11/2026, pedido do usuário): só ArtifactConfig.MaxHpHitBossShare (40%; 60% menos desde 20/11/2026) de eficácia
		share *= (target :: any).MaxHpHitShare or 1
		if share > 0 then
			maxHpHit = math.max(1, round(share * target.MaxHp * metal))
			_, maxHpOver = pierceHurt(maxHpHit)
		end
	end
	-- Julgamento de Eyros (artefato, 14/11/2026, pedido do usuário; efeito FirstStrike): durante o PRIMEIRO TURNO do
	-- brainrot (FirstTurnActive, marcado no takeTurn), todo golpe que ele acerta tira mais Percent × o Ataque dele, à
	-- parte (número amarelo; FirstStrike no evento). Ataque básico num alvo só: o extra inteiro; golpe de habilidade (padrão,
	-- extra, NUKE, Za Warudo...) ou em área (options.Wave): ArtifactConfig.FirstStrikeAreaShare (33%) da força
	local firstStrike, firstOver = 0, 0
	if target.Hp > 0 and (attacker :: any).FirstTurnActive then
		local share = 0
		for _, effect in effects(attacker, "FirstStrike") do
			share += effect.Percent or 0
		end
		if share > 0 then
			local full = (kind == "Attack" or options.Twin == true) and options.Basic == true and options.Wave == nil
			local efficacy = if full then 1 else ArtifactConfig.FirstStrikeAreaShare
			firstStrike = math.max(1, round(share * efficacy * attackOf(attacker) * metal))
			_, firstOver = pierceHurt(firstStrike)
		end
	end
	-- Bolha (Bubble, 26/11/2026, pedido do usuário): o golpe que estourou a bolha tira mais Bonus × o dano dele em DANO
	-- VERDADEIRO (sem redução nem escudo), à parte (número rosa; PopTrue no evento). 11/12/2026 (pedido do usuário): o
	-- dano do golpe contado SEM a redução de dano do alvo (unreduced): com 100% de Bonus, contra quem tem redução, o
	-- estouro tira mais que o golpe que estourou
	local popTrue = 0
	local mark = #state.events -- o evento deste golpe (cargas do Glorbo: Charge nele)
	if bubble and not timedBubble and target.Hp > 0 and (bubble.Bonus or 0) > 0 then
		popTrue = math.max(1, round(bubble.Bonus * unreduced * metal))
		hurt(target, popTrue, 1)
	end
	emit(state, {
		T = kind,
		U = attacker.Key,
		Target = target.Key,
		Hit = hit,
		Dmg = damage,
		Over = BattleEngine.over(over, maxHpOver, firstOver), -- o que passou do escudo (o número da tela tira)
		MaxHpHit = if maxHpHit > 0 then maxHpHit else nil,
		FirstStrike = if firstStrike > 0 then firstStrike else nil,
		Pierced = if pierced > 0 then pierced else nil, -- dano a mais das Chamas de Goes (já dentro de Dmg e dos extras)
		Heavy = if heavy >= 1 then round(heavy) else nil, -- parte do Dmg que veio de Mãos pesadas (tabela de dano)
		Crit = crit > 1,
		Basic = options.Basic or nil, -- ataque básico (a tela põe o número dele acima dos de habilidade/item; 12/12/2026)
		Twin = options.Twin or nil, -- ataque duplo: a tela solta o 2º golpe CombatConfig.TwinStrike.Gap s depois do 1º
		True = options.True or nil, -- dano verdadeiro: número rosa choque na tela
		-- Arena (17/11/2026, pedido do usuário): ataques por segundo agora; acima de 1 a animação do básico acelera junto
		-- (habilidades e revide também, 17/11/2026)
		Rate = if attacker.IntervalOf then 1 / intervalOf(attacker) else nil,
		Reduced = shownReduction,
		Hp = target.Hp,
		Shield = target.Shield,
		Absorbed = absorbed,
		ShieldBroken = if shieldBroken > 0 then shieldBroken else nil, -- escudo quebrado antes do golpe (ShieldBreak)
		Passive = options.Passive or hunterName or (if critByPassive then attacker.PassiveName else nil),
		Fx = options.Fx,
		FxFirst = options.FxFirst,
		Between = between,
		Execute = executed or nil,
		Shatter = shatter or nil,
		MetalBreak = metalBreak, -- quebrou a Pele de metal
		Pop = (bubbled and not timedBubble) or nil, -- estourou a bolha (Bubble)
		PopTrue = if popTrue > 0 then popTrue else nil, -- extra da bolha em dano verdadeiro (fora de Dmg)
		Chain = options.Chain,
		All = options.All,
		Assist = options.Assist or (state.grabbed == target) or nil,
	})
	onHurt(state, target, true)
	applyHealCut(state, attacker, target)

	-- 4. Roubo de vida do atacante (conta o que o escudo do alvo absorveu, e o extra da Jakalopita e do Julgamento)
	stealLife(state, attacker, damage + maxHpHit + firstStrike + popTrue, true)

	-- 4b. Estilhaços: todo golpe espalha (contra-ataque e área também; splashFrom)
	splashFrom(state, attacker, target, damage + maxHpHit + firstStrike + popTrue)

	-- 5. Espinhos do alvo: valem para TODO golpe, até contra-ataque e revide (07/11/2026, pedido do usuário). O dano
	-- devolvido é direto (hurt), não é golpe: não ativa os espinhos de quem levou, nem dá para esquivar dele.
	-- Espinhos não são chance: com qualquer % sempre devolvem, no mínimo 1 de dano.
	-- Pré-mitigação (18/11/2026, pedido do usuário): a % vale sobre o dano que o golpe daria SEM a redução de dano de
	-- quem tem os espinhos (unreduced), então ter redução e espinhos juntos não se atrapalha
	if not inIce(target) then -- congelado não devolve espinhos (effects)
		-- 14/12/2026 (pedido do usuário): várias fontes de espinhos (passiva, Cacto, árvore) somam num número só
		local percent, named = 0, false
		for _, effect in effects(target, "Reflect") do
			percent += effect.Percent or 0
			named = named or not (effect :: any).Silent
		end
		do
			-- No máximo a Vida que quem tem os espinhos tinha antes do golpe (100 de Vida e 400% de espinhos levando
			-- 1000 devolve 100, não 4000; pedido do usuário, 07/11/2026)
			local back = if percent > 0 then math.max(1, math.min(round(percent * unreduced), hpBefore)) else 0
			-- Habilidade em área (onda do Tralalero e do Orcalero, Za Warudo do Lirilì, NUKE, pneu...) leva só
			-- ThornsAreaShare dos espinhos de cada alvo (16/12/2026, pedido do usuário)
			if back > 0 and options.Wave then
				back = math.max(1, round(back * CombatConfig.ThornsAreaShare))
			end
			-- Espinhos passam pela redução de dano de quem bateu (19/11/2026, pedido do usuário; teto de 90%)
			if back > 0 then
				back = math.max(1, round(back * steadyKept(attacker)))
			end
			if back > 0 and attacker.Alive and attacker.Hp > 0 then
				local _, backOver = hurt(attacker, back)
				emit(state, {
					T = "Reflect",
					U = target.Key,
					Target = attacker.Key,
					Dmg = back,
					Over = BattleEngine.over(backOver),
					Hp = attacker.Hp,
					Shield = attacker.Shield,
					Passive = if named then target.PassiveName else nil,
				})
				stealLife(state, target, back)
				onHurt(state, attacker)
				splashFrom(state, target, attacker, back)
			end
		end
	end
	-- Golpe em área conta uma vez só para quem bateu (o 1º alvo; explosão = tudo junto); quem levou conta sempre.
	-- Área que passa um por um (onda do Tralalero, pneu da Boneca; CombatConfig.SequentialAreaFx) conta cada alvo
	-- (11/12/2026, pedido do usuário)
	if options.FxFirst ~= false or CombatConfig.SequentialAreaFx[options.Fx or ""] then
		countHit(state, attacker, true)
	end
	countHit(state, target, false)
	-- Levou um golpe: conta para a Casca de Coco (Burbaloni) e pode entrar no coco na hora; conta para a Bolha
	if target.Alive and target.Hp > 0 then
		shellCount(state, target, true, attacker)
		local hitEvent = nil
		for index = mark + 1, #state.events do
			local event = state.events[index]
			if event.T == kind and event.U == attacker.Key and event.Target == target.Key then
				hitEvent = event
				break
			end
		end
		chargeHit(state, target)
		-- Bolinhas de quem levou (Glorbo, Aquapim, Burbaloni...) acendem na hora da pancada: Charge no golpe
		syncCharge(state, target, hitEvent, "Charge")
		shellFlush(state, target)
		-- Escudo do coco quebrou neste golpe: sai do coco agora, antes do próximo golpe (08/12/2026, pedido do usuário)
		if (target :: any).Shell and target.Shield <= 0 then
			shellLeave(state, target, attacker)
		end
	end
	if kind ~= "Counter" then
		-- Escudo que estoura pode explodir em quem quebrou
		if hadShield and target.Shield <= 0 and attacker.Alive and attacker.Hp > 0 then
			for _, effect in effects(target, "Shield") do
				-- 16/11/2026 (pedido do usuário): fração da Vida MÁXIMA de quem tinha o escudo (era × Ataque)
				if (effect.BreakHpDamage or 0) > 0 then
					local blast = math.max(1, round((effect.BreakHpDamage or 0) * target.MaxHp))
					local _, blastOver = hurt(attacker, blast)
					emit(state, {
						T = "ShieldBreak",
						U = target.Key,
						Target = attacker.Key,
						Dmg = blast,
						Over = BattleEngine.over(blastOver),
						Hp = attacker.Hp,
						Shield = attacker.Shield,
						Passive = target.PassiveName,
					})
					stealLife(state, target, blast)
					onHurt(state, attacker)
					splashFrom(state, target, attacker, blast)
				end
			end
		end
	end

	-- Veneno de quem bateu: o golpe saiu antes de ele congelar no passo 6, então este ainda envenena
	local poisons = effects(attacker, "Poison")

	-- 6. Efeitos de acerto (só se o alvo continua de pé; o contra-ataque não aplica)
	if kind ~= "Counter" and target.Hp > 0 then
		applyOnHit(state, attacker, target, options.StunTurns, options.Bury)
		if kind == "Attack" and attacker.Alive and attacker.Hp > 0 then
			for _, effect in effects(target, "Trap") do
				if roll(state, effect.Chance) then
					-- Name/Ice: Congelamento (carta da Masmorra; 11/12/2026) = bloco de gelo em quem bateu
					local extra = effect :: any
					tryStun(
						state,
						target,
						attacker,
						effect.Turns or 1,
						extra.Name or target.PassiveName,
						nil,
						true,
						extra.Ice
					)
				end
			end
		end
		-- Quem bate nele com ataque básico leva o enfraquecimento (RetaliateDebuff; Raízes Fundas do Patapim,
		-- 14/11/2026: 25% mais lento). Golpe de habilidade não conta
		-- (ataque duplo = UM ataque: responde só ao 1º golpe)
		if options.Basic and not (options.Twin and hit > 1) and attacker.Alive and attacker.Hp > 0 then
			for _, effect in effects(target, "RetaliateDebuff") do
				if roll(state, effect.Chance or 1) and applyDebuff(state, target, attacker, effect) then
					emit(state, {
						T = "Status",
						U = target.Key,
						Target = attacker.Key,
						Status = STATUS_OF_STAT[effect.Stat or "Spd"],
						Turns = debuffTurns(effect),
						Pct = effect.Percent,
						Passive = target.PassiveName,
					})
				end
			end
		end
	end

	-- 6b. Guarda do 1º golpe (FirstHitGuard, Blueberrini; 18/11/2026, pedido do usuário): o 1º golpe que ele leva na
	-- luta acaba a redução; de pé, revida com Multiplier × o Ataque dele e atordoa quem bateu por StunTurns turnos (os
	-- turnos não crescem com estrela)
	local guardHolder = target :: any
	if not guardHolder.FirstHitTaken and effects(target, "FirstHitGuard")[1] then
		guardHolder.FirstHitTaken = true
		emit(state, { T = "Expire", U = target.Key, Status = "DamageReduction" })
		for _, effect in effects(target, "FirstHitGuard") do
			if target.Hp > 0 and attacker.Alive and attacker.Hp > 0 then
				strike(state, target, attacker, "Counter", 1, {
					Multiplier = effect.Multiplier or 1,
					Passive = target.PassiveName,
					Fx = (effect :: any).Fx,
				})
				-- Arena: congelado o tempo da animação (ArenaFreeze, como o parry do Cappuccino) e depois o atordoamento
				local freeze = (effect :: any).ArenaFreeze or 0
				if timed(state) and freeze > 0 and attacker.Alive and attacker.Hp > 0 then
					local rate = math.max(1, 1 / math.max(0.01, intervalOf(target)))
					local frozen = attacker :: any
					frozen.Frozen = (frozen.Frozen or 0) + freeze / rate
				end
				local stun = (effect :: any).StunTurns or 0
				if stun > 0 and attacker.Alive and attacker.Hp > 0 then
					tryStun(state, target, attacker, stun, target.PassiveName)
				end
			end
		end
	end

	-- 6c. Veneno (Poison): todo golpe de quem tem envenena o alvo (OnHit); levar um ATAQUE BÁSICO envenena quem bateu
	-- (OnHurt; 07/12/2026, pedido do usuário: golpe de habilidade não conta mais)
	for _, effect in poisons do
		if (effect :: any).OnHit then
			addPoison(state, attacker, target, effect)
		end
	end
	if options.Basic and not (options.Twin and hit > 1) and attacker.Alive and attacker.Hp > 0 then
		for _, effect in effects(target, "Poison") do
			if (effect :: any).OnHurt then
				addPoison(state, target, attacker, effect)
			end
		end
	end

	-- 7. Quem chegou a 0
	checkDown(state, target, attacker)
	checkDown(state, attacker, target)
	return true
end

-- Revide de quem esquivou (DodgeRiposte, Cappuccino Assassino): Multiplier × o Ataque DELE, como dano pronto (Flat):
-- contra-ataque, não dá para esquivar; pode critar (e o crítico recarrega a esquiva garantida). 15/11/2026, pedido do
-- usuário: não devolve mais o dano do golpe esquivado (antes: esse dano + 1,5x o Ataque dele; 07/11/2026: 3x o Ataque
-- de quem errou)
riposte = function(state: State, dodger: Unit, attacker: Unit, _options: StrikeOptions)
	if not (dodger.Alive and dodger.Hp > 0 and attacker.Alive and attacker.Hp > 0) then
		return
	end
	for _, effect in effects(dodger, "DodgeRiposte") do
		-- Limit = revides por luta (16/11/2026); a esquiva continua depois disso
		local holder = dodger :: any
		local limit = (effect :: any).Limit
		if limit and (holder.RipostesUsed or 0) >= limit then
			continue
		end
		holder.RipostesUsed = (holder.RipostesUsed or 0) + 1
		-- Super chefe (18/11/2026, pedido do usuário): o revide faz só SuperBossShare do dano (Cappuccino: metade)
		local share = if (attacker :: any).SuperBoss then (effect :: any).SuperBossShare or 1 else 1
		strike(state, dodger, attacker, "Counter", 1, {
			Multiplier = (effect.Multiplier or 0) * share,
			True = (effect :: any).True, -- dano normal desde 11/12/2026 (pedido do usuário); True = verdadeiro
			Passive = dodger.PassiveName,
			Fx = (effect :: any).Fx,
		})
		-- 17/11/2026 (pedido do usuário): o parry paralisa quem levou o revide (StunTurns, atordoado). Arena
		-- (18/11/2026, pedido do usuário): sem atordoar; quem levou fica "congelado" o tempo do parry (ArenaFreeze s,
		-- na velocidade da animação): o relógio do próximo ataque dele para (Frozen, somado no endTurn)
		local stun = (effect :: any).StunTurns or 0
		if timed(state) then
			local freeze = (effect :: any).ArenaFreeze or 0
			if freeze > 0 and attacker.Alive and attacker.Hp > 0 then
				local rate = math.max(1, 1 / math.max(0.01, intervalOf(dodger)))
				local frozen = attacker :: any
				frozen.Frozen = (frozen.Frozen or 0) + freeze / rate
			end
		elseif stun > 0 and attacker.Alive and attacker.Hp > 0 then
			tryStun(state, dodger, attacker, stun, dodger.PassiveName)
		end
	end
end

-- Passo do padrão de ataques para o ataque principal nº count (nil = ataque normal)
local function patternStep(unit: Unit, count: number): SpeciesConfig.PatternStep?
	local effect = effects(unit, "AttackPattern")[1]
	local pattern = effect and effect.Pattern
	if not pattern or #pattern == 0 then
		return nil
	end
	if effect.Repeat then
		return pattern[((count - 1) % #pattern) + 1]
	end
	return pattern[count]
end

-- Ataque extra sai? Com Every: garantido no 1º ataque e depois a cada Every ataques (1º, 4º, 7º... com Every 3;
-- 13/11/2026, Orcalero), uma vez só; sem Every: sorteio de Chance (Chain = quantas vezes pode repetir)
-- 15/11/2026 (pedido do usuário): o de Every é a habilidade do turno, NO LUGAR do ataque (skillTurn); aqui só o de Chance
local function extraFires(state: State, _unit: Unit, effect: Effect): boolean
	if (effect :: any).Every then
		return false
	end
	return roll(state, effect.Chance)
end

-- Golpe em área com queda (Falloff; Tralalero, 26/11/2026, pedido do usuário): o alvo de sempre primeiro com o
-- Multiplier inteiro e cada alvo a mais leva Falloff a menos que o anterior (1.75x → 0.875x → 0.4375x com 0.5). Na Arena,
-- os outros pela distância de quem surfa (o mais perto primeiro)
local function falloffOrder(unit: Unit, primary: Unit, list: { Unit }): { Unit }
	local rest = {}
	for index, foe in list do
		if foe ~= primary then
			table.insert(rest, { Unit = foe, Index = index })
		end
	end
	local from = (unit :: any).Pos3
	if typeof(from) == "Vector3" then
		local function distance(foe: any): number
			local at = foe.Pos3
			if typeof(at) ~= "Vector3" then
				return math.huge
			end
			return Vector2.new(at.X - from.X, at.Z - from.Z).Magnitude
		end
		table.sort(rest, function(a, b)
			local da, db = distance(a.Unit), distance(b.Unit)
			if da ~= db then
				return da < db
			end
			return a.Index < b.Index
		end)
	end
	local ordered = {}
	if table.find(list, primary) then
		table.insert(ordered, primary)
	end
	for _, entry in rest do
		table.insert(ordered, entry.Unit)
	end
	return ordered
end

-- Ataque extra por Chance. replace = true: os que são o ataque do turno, no lugar do golpe (Replace; onda do Tralalero,
-- 15/12/2026, pedido do usuário); false: os que saem depois do golpe. Retorna true se algum saiu
local function extraAttacks(state: State, unit: Unit, replace: boolean): boolean
	local fired = false
	for _, effect in effects(unit, "ExtraAttack") do
		local count = 0
		while
			((effect :: any).Replace == true) == replace
			and count < (effect.Chain or 1)
			and extraFires(state, unit, effect)
		do
			count += 1
			local target = targetOf(state, unit)
			if not target or not unit.Alive then
				return fired
			end
			fired = true
			if effect.AllTargets then
				-- Lista feita antes: quem cai no meio do bombardeio não muda os alvos
				local targets = table.clone(areaOf(state, unit))
				local falloff = (effect :: any).Falloff
				if falloff then
					targets = falloffOrder(unit, target, targets)
				end
				local first = true
				local wave = {} -- golpe em área (Julgamento de Eyros em todos os alvos)
				local hit = 0 -- alvos vivos já acertados (a queda conta só eles)
				for _, foe in targets do
					if foe.Alive and unit.Alive then
						strike(state, unit, foe, "Extra", 1, {
							Multiplier = (effect.Multiplier or 1) * (1 - (falloff or 0)) ^ hit,
							Passive = unit.PassiveName,
							Fx = effect.Fx,
							FxFirst = first,
							Wave = wave,
						})
						first = false
						hit += 1
					end
				end
			else
				strike(state, unit, target, "Extra", 1, {
					Multiplier = effect.Multiplier or 1,
					Passive = unit.PassiveName,
					Chain = if count > 1 then count else nil,
				})
			end
		end
	end
	return fired
end

-- Za Warudo sai neste ataque? Com First (Lirilì; 13/11/2026, pedido do usuário): no 1º ataque e depois a cada Every
-- (1º, 5º, 9º... com Every 4); sem First: no Every-ésimo (4º, 8º...). Os golpes da própria habilidade não contam
local function timeStopFires(effect: any, attacks: number): boolean
	local every = effect.Every or 0
	if every <= 0 or attacks <= 0 then
		return false
	end
	return if effect.First then (attacks - 1) % every == 0 else attacks % every == 0
end

-- Za Warudo: golpes com o tempo parado (ninguém mais age; nenhum relógio muda). Retorna true se saiu
local function timeStop(state: State, unit: Unit): boolean
	local fired = false
	for _, effect in effects(unit, "TimeStop") do
		if timeStopFires(effect, unit.Attacks) and unit.Alive and targetOf(state, unit) then
			fired = true
			emit(state, { T = "TimeStop", U = unit.Key, Actions = effect.Actions or 1, Passive = unit.PassiveName })
			for _ = 1, effect.Actions or 1 do
				local target = targetOf(state, unit)
				if not target or not unit.Alive then
					break
				end
				-- AllTargets (Lirilì; 13/11/2026, pedido do usuário): cada golpe acerta TODOS os inimigos da luta (na Arena,
				-- de todos os outros times, perto ou longe), juntos
				if (effect :: any).AllTargets then
					local first = true
					local wave = {}
					for _, foe in state.units do
						if foe.Side ~= unit.Side and foe.Alive and unit.Alive then
							strike(state, unit, foe, "Extra", 1, {
								Multiplier = effect.Multiplier or 1,
								Passive = unit.PassiveName,
								FxFirst = first,
								All = true,
								Wave = wave,
							})
							first = false
						end
					end
					continue
				end
				strike(
					state,
					unit,
					target,
					"Extra",
					1,
					{ Multiplier = effect.Multiplier or 1, Passive = unit.PassiveName }
				)
			end
			emit(state, { T = "TimeResume", U = unit.Key })
		end
	end
	return fired
end

-- Onda/ataque em área de Every (Orcalero): no 1º ataque e depois a cada Every (1º, 4º, 7º... com Every 3). Retorna true
-- se saiu
local function everyExtra(state: State, unit: Unit): boolean
	local fired = false
	for _, effect in effects(unit, "ExtraAttack") do
		local every = (effect :: any).Every
		if every and (unit.Attacks - 1) % every == 0 and unit.Alive then
			local target = targetOf(state, unit)
			if not target then
				break
			end
			fired = true
			if effect.AllTargets then
				local first = true
				local wave = {}
				for _, foe in table.clone(areaOf(state, unit)) do
					if foe.Alive and unit.Alive then
						strike(state, unit, foe, "Extra", 1, {
							Multiplier = effect.Multiplier or 1,
							Passive = unit.PassiveName,
							Fx = effect.Fx,
							FxFirst = first,
							Wave = wave,
						})
						first = false
					end
				end
			else
				strike(state, unit, target, "Extra", 1, {
					Multiplier = effect.Multiplier or 1,
					Passive = unit.PassiveName,
					Fx = effect.Fx,
				})
			end
		end
	end
	return fired
end

-- Ação do turno: habilidade no lugar do golpe OU ataque principal → extra "depois"
-- NUKE de novo a cada Every ataques (a função fica mais abaixo, em nuke)
local nukeAgain: (State, Unit, any) -> ()
local act: (State, Unit) -> ()

-- Mordida que agarra (Grab, Glorbo; 13/11/2026, pedido do usuário): o alvo que levou a mordida e ficou de pé é puxado
-- para o lugar de quem mordeu ("Grab") e cada aliado vivo faz um ATAQUE INTEIRO nele (act: conta para o padrão de
-- ataques e solta as habilidades, como o 3º golpe do Tung; state.grabbed faz o targetOf mirar nele enquanto estiver de
-- pé; 13/11/2026, pedido do usuário: antes era só uma pancada simples, sem habilidade). Depois ele é solto ("Release"). O atordoamento vem
-- do StunTurns do passo. Na Arena (tempo real) não puxa: fica só o golpe e o atordoamento. Mordida dentro de outra
-- (dois Glorbos no time) só morde e atordoa.
-- Quase sozinho (28/11/2026, pedido do usuário): com SoloFinish aliados vivos ou menos na hora da mordida, depois dos
-- aliados ele solta o alvo e dá um ataque básico nele (golpe simples, sem habilidade); só então o alvo volta
local function grab(state: State, unit: Unit, target: Unit, soloFinish: number?)
	if timed(state) or state.grabbed or not (unit.Alive and unit.Hp > 0 and target.Alive and target.Hp > 0) then
		return
	end
	emit(state, { T = "Grab", U = unit.Key, Target = target.Key, Passive = unit.PassiveName })
	-- Aliados vivos contados NA HORA DA MORDIDA (pedido do usuário, 28/11/2026)
	local allies = 0
	for _, ally in state.sides[unit.Side] do
		if ally ~= unit and not ally.Dummy and ally.Alive and ally.Hp > 0 then
			allies += 1
		end
	end
	state.grabbed = target
	for _, ally in table.clone(state.sides[unit.Side]) do
		if ally ~= unit and not ally.Dummy and ally.Alive and ally.Hp > 0 and target.Alive and target.Hp > 0 then
			act(state, ally)
		end
	end
	if soloFinish and allies <= soloFinish and unit.Alive and unit.Hp > 0 and target.Alive and target.Hp > 0 then
		-- Na tela: ele solta a mordida ("LetGo"), dá o ataque básico e só depois o alvo volta ("Release")
		emit(state, { T = "LetGo", U = unit.Key, Target = target.Key })
		strike(state, unit, target, "Attack", 1, { Multiplier = 1, Basic = true })
	end
	state.grabbed = nil
	emit(state, { T = "Release", U = unit.Key, Target = target.Key })
end

-- O ataque do "Atacar" do treino (state.basicOnly): um golpe básico e mais nada. A conta de ataques para uma antes da
-- habilidade (cargas cheias ficam cheias: ela sai na varinha ou na simulação)
local function basicAttack(state: State, unit: Unit)
	local target = targetOf(state, unit)
	if not unit.Alive or not target then
		return
	end
	local info = chargeInfo(unit)
	local full = info ~= nil and info.Kind == "Period" and chargeCount(unit, info) >= info.Need
	local step = patternStep(unit, unit.Attacks + 1)
	if not full and (step == nil or next(step :: any) == nil) then
		unit.Attacks += 1
	end
	local bonus = unit.PendingBonus
	unit.PendingBonus = 0
	-- Ataque duplo (Morbura): o ataque básico dela já é os dois golpes
	local twin = effects(unit, "TwinStrike")[1] :: any
	for hit = 1, if twin then 2 else 1 do
		if not target.Alive or not unit.Alive then
			break
		end
		strike(state, unit, target, if hit == 1 then "Attack" else "Blow", hit, {
			Multiplier = (1 + bonus) * (if twin then twin.HitShare or 1 else 1),
			Passive = if bonus > 0 then unit.PassiveName else nil,
			Basic = true,
			Twin = twin ~= nil or nil,
		})
	end
end

local function actInner(state: State, unit: Unit)
	if state.basicOnly == unit then
		basicAttack(state, unit)
		return
	end
	-- Dentro do coco (Casca de Coco) não ataca, nem pela mordida do Glorbo
	if (unit :: any).Shell then
		return
	end
	if not unit.Alive or not targetOf(state, unit) then
		return
	end

	unit.Attacks += 1
	-- Habilidade de "a cada N ataques" saindo agora (Za Warudo, NUKE, Tung...): as bolinhas apagam já no começo dela
	local periodic = chargeInfo(unit)
	if periodic and periodic.Kind == "Period" and chargeCount(unit, periodic) == 0 then
		syncCharge(state, unit)
	end
	-- A cada Every ataques, mais escudo para o time todo (soma ao que ainda tiver): Câmara Fria do Frigo Camelo
	for _, effect in effects(unit, "TeamShieldEvery") do
		if unit.Attacks % (effect.Every or 1) == 0 then
			for _, ally in state.sides[unit.Side] do
				if ally.Alive and not ally.Dummy then
					local base = if effect.OwnMaxHp then ally.MaxHp else unit.MaxHp
					ally.Shield += round((effect.Percent or 0) * base)
					emit(state, { T = "Shield", U = ally.Key, Amount = ally.Shield, Passive = unit.PassiveName })
				end
			end
		end
	end
	for _, effect in effects(unit, "TeamHeal") do
		if unit.Attacks % (effect.Every or 1) == 0 then
			-- Cura quem está com a menor fração de Vida (só se alguém estiver ferido)
			local worst: Unit? = nil
			for _, ally in state.sides[unit.Side] do
				if
					ally.Alive
					and not ally.Dummy
					and ally.Hp < ally.MaxHp
					and (not worst or ally.Hp / ally.MaxHp < worst.Hp / worst.MaxHp)
				then
					worst = ally
				end
			end
			if worst then
				heal(state, worst, round((effect.Percent or 0) * unit.MaxHp), unit)
			end
		end
	end
	-- Turno de habilidade (15/11/2026, pedido do usuário): a NUKE, o Za Warudo e a onda de Every SÃO o ataque do turno,
	-- no lugar do golpe normal (antes saíam depois dele). A carga da Pirueta e o bônus guardado ficam para o próximo golpe
	local skillUsed = false
	for _, effect in effects(unit, "OpeningStrike") do
		local every = (effect :: any).Every or 0
		local due = unit.Attacks == 1 or (every > 0 and (unit.Attacks - 1) % every == 0)
		if due and unit.Alive and targetOf(state, unit) then
			nukeAgain(state, unit, effect)
			skillUsed = true
		end
	end
	if timeStop(state, unit) then
		skillUsed = true
	end
	if everyExtra(state, unit) then
		skillUsed = true
	end
	-- Onda do Tralalero (15/12/2026, pedido do usuário): quando sai, é o ataque do turno
	if not skillUsed and extraAttacks(state, unit, true) then
		skillUsed = true
	end
	if skillUsed then
		return
	end

	-- Cargas cheias (HitCharge do Glorbo): este ataque é a habilidade, no lugar do básico
	local fromCharge = chargedStep(unit)
	local step = fromCharge or patternStep(unit, unit.Attacks)
	local special = step ~= nil and next(step :: any) ~= nil
	local bonus = unit.PendingBonus
	unit.PendingBonus = 0
	-- Pirueta (HurtCharge): levou dano antes → este ataque dá Charged o dano (o crítico multiplica por cima)
	local charge = (unit :: any).Charged or 1
	(unit :: any).Charged = nil
	if charge > 1 then
		-- A tela tira o sinal da carga (a xícara cheia da Ballerina)
		emit(state, { T = "Discharge", U = unit.Key })
	end
	local hits = if step and step.Hits then step.Hits else 1
	-- Ataque duplo (TwinStrike, Morbura; 23/12/2026, pedido do usuário): o ataque básico vira 2 golpes no mesmo alvo, cada
	-- um com HitShare × o Ataque e tudo o que um ataque básico tem
	local twin = if special then nil else effects(unit, "TwinStrike")[1] :: any
	if twin then
		hits = 2
	end
	local locked = if twin or (step and step.SameTarget) then targetOf(state, unit) else nil
	-- Passo em área: um golpe em cada inimigo vivo
	if step and step.AllTargets then
		hits = 0
		local multiplier = (step.Multiplier or 1) * (1 + bonus) * charge
		local struck: { Unit } = {}
		local wave = {}
		for _, foe in table.clone(areaOf(state, unit)) do
			if foe.Alive and unit.Alive then
				strike(state, unit, foe, "Attack", 1, {
					Multiplier = multiplier,
					Passive = unit.PassiveName,
					All = true,
					Wave = wave,
					Fx = step.Fx,
					FxFirst = #struck == 0,
				})
				table.insert(struck, foe)
			end
		end
		-- Enfraquecimento do passo (pneu da Boneca: -30% de Velocidade): depois de todos os golpes, para a
		-- tela tocar o ataque em área inteiro de uma vez; só em quem continua de pé
		local debuff = step.Debuff
		if debuff then
			for _, foe in struck do
				if foe.Alive and foe.Hp > 0 and applyDebuff(state, unit, foe, debuff :: any) then
					emit(state, {
						T = "Status",
						U = unit.Key,
						Target = foe.Key,
						Status = STATUS_OF_STAT[debuff.Stat] or debuff.Stat,
						Turns = debuffTurns(debuff),
						Pct = debuff.Percent,
						Passive = unit.PassiveName,
					})
				end
			end
		end
	end
	local bitten: Unit? = nil -- Grab: quem levou a mordida (e não esquivou)
	for hit = 1, hits do
		local target = locked or targetOf(state, unit)
		if locked and not locked.Alive then
			break -- o alvo caiu: as pancadas que faltavam não vão para outro
		end
		if not target or not unit.Alive then
			return
		end
		local multiplier, forcedCrit = 1, nil
		if step then
			if step.Crit then
				forcedCrit = step.Multiplier or CombatConfig.BaseCritMultiplier
			else
				multiplier *= step.Multiplier or 1
			end
			if step.FinalMultiplier and hit == hits then
				multiplier *= step.FinalMultiplier
			end
		end
		if bonus > 0 then
			multiplier *= 1 + bonus
		end
		multiplier *= charge * (if twin then twin.HitShare or 1 else 1)
		local landed = strike(state, unit, target, if hit == 1 then "Attack" else "Blow", hit, {
			Multiplier = multiplier,
			ForcedCrit = forcedCrit,
			StunTurns = if step then step.StunTurns else nil,
			OwnHpDamage = if step then step.OwnHpDamage else nil,
			Bury = if step then step.Bury else nil,
			BreakShield = if step then step.BreakShield else nil,
			Passive = if special or bonus > 0 or charge > 1 then unit.PassiveName else nil,
			Fx = if step then step.Fx else nil,
			Basic = not special,
			Twin = twin ~= nil or nil,
		})
		if landed and hit == 1 then
			bitten = target
		end
	end
	if step and step.Grab and bitten then
		grab(state, unit, bitten, (step :: any).SoloFinish)
	end
	if step and step.HealPercent and unit.Alive then
		heal(state, unit, round(step.HealPercent * unit.MaxHp))
	end
	if unit.Alive and targetOf(state, unit) then
		extraAttacks(state, unit, false)
	end
end

-- Um ataque (o do turno, ou o dos aliados na mordida do Glorbo) + as cargas de quem bateu no 1º golpe dele
act = function(state: State, unit: Unit)
	local mark = #state.events
	actInner(state, unit)
	syncAttackerCharge(state, unit, mark)
end

local function endTurn(state: State, unit: Unit)
	-- O próximo turno é marcado ANTES de descontar: "lento por 2 turnos" atrasa os 2 próximos turnos dele
	-- (05/11/2026; antes o último turno do enfraquecimento já saía na velocidade normal)
	-- Sem Sinal (LowHpRush) disparou durante o próprio turno (espinhos): age de novo logo em seguida
	if (unit :: any).Rush then
		unit.Next = unit.LastAt
	else
		unit.Next += intervalOf(unit)
	end
	-- Congelado pelo parry do Cappuccino na Arena (Frozen, em segundos): o próximo ataque espera esse tempo a mais
	local frozenHolder = unit :: any
	if frozenHolder.Frozen then
		unit.Next += frozenHolder.Frozen
		frozenHolder.Frozen = nil
	end
	if timed(state) then
		return -- Arena: as durações acabam pela hora (expireTimed), não pelos turnos
	end
	-- Fragrância de Luana: desconta 1 turno dele
	local cut = (unit :: any).HealCut
	if cut then
		cut.Turns -= 1
		if cut.Turns <= 0 then
			(unit :: any).HealCut = nil
			emit(state, { T = "Expire", U = unit.Key, Status = "HealCut" })
		end
	end
	-- Enfraquecimentos com duração recebidos por este brainrot descontam 1 turno
	local expired = {}
	local slowed = false
	for key, debuff in unit.Debuffs do
		if debuff.Turns > 0 and not (debuff :: any).EndTurn then -- os globais contam em tickGlobalDebuffs
			slowed = slowed or debuff.Stat == "Spd"
			debuff.Turns -= 1
			if debuff.Turns == 0 then
				unit.Debuffs[key] = nil
				expired[debuff.Stat] = true
			end
		end
	end
	if slowed then
		emitSlows(state, unit)
	end
	for _, stat in { "Atk", "Spd" } do
		if expired[stat] and not hasDebuff(unit, stat) then
			emit(state, { T = "Expire", U = unit.Key, Status = STATUS_OF_STAT[stat] })
		end
	end
	if unit.InitiativeTurns > 0 then
		-- Cada Arrancada desconta 1 turno; as que acabam saem da soma
		local rushes = (unit :: any).Rushes or {}
		unit.InitiativeBonus, unit.InitiativeTurns = 0, 0
		for index = #rushes, 1, -1 do
			local rush = rushes[index]
			rush.Turns -= 1
			if rush.Turns <= 0 then
				table.remove(rushes, index)
			else
				unit.InitiativeBonus += rush.Bonus
				unit.InitiativeTurns = math.max(unit.InitiativeTurns, rush.Turns)
			end
		end
		if unit.InitiativeTurns == 0 then
			emit(state, { T = "Expire", U = unit.Key, Status = "SpdUp" })
		end
	end
end

-- Enfraquecimentos globais (Global no efeito): a cada turno de QUALQUER um, no começo dele, descontam e acabam os que
-- já passaram do turno EndTurn. Só na luta por turnos
local function tickGlobalDebuffs(state: State)
	for _, unit in state.units do
		local expired, changed = {}, false
		for key, debuff in unit.Debuffs do
			local endTurn = (debuff :: any).EndTurn
			if endTurn then
				local left = endTurn - state.turns + 1 -- este turno conta
				if left <= 0 then
					unit.Debuffs[key] = nil
					expired[debuff.Stat] = true
					changed = changed or debuff.Stat == "Spd"
				elseif left ~= debuff.Turns then
					debuff.Turns = left
					changed = changed or debuff.Stat == "Spd"
				end
			end
		end
		if changed and unit.Alive then
			emitSlows(state, unit)
		end
		for _, stat in { "Atk", "Spd" } do
			if expired[stat] and not hasDebuff(unit, stat) then
				emit(state, { T = "Expire", U = unit.Key, Status = STATUS_OF_STAT[stat] })
			end
		end
	end
end

-- Arena: o que já passou da hora acaba (enfraquecimentos e arrancada), antes do turno
local function expireTimed(state: State, unit: Unit, now: number)
	local cut = (unit :: any).HealCut
	if cut and (cut.Until or 0) <= now then
		(unit :: any).HealCut = nil
		emit(state, { T = "Expire", U = unit.Key, Status = "HealCut" })
	end
	local expired = {}
	for key, debuff in unit.Debuffs do
		local untilAt = (debuff :: any).Until
		if untilAt and untilAt <= now then
			unit.Debuffs[key] = nil
			expired[debuff.Stat] = true
		end
	end
	if expired.Spd then
		emitSlows(state, unit)
	end
	for _, stat in { "Atk", "Spd" } do
		if expired[stat] and not hasDebuff(unit, stat) then
			emit(state, { T = "Expire", U = unit.Key, Status = STATUS_OF_STAT[stat] })
		end
	end
	if unit.InitiativeTurns > 0 then
		local rushes = (unit :: any).Rushes or {}
		unit.InitiativeBonus = 0
		for index = #rushes, 1, -1 do
			if (rushes[index].Until or 0) <= now then
				table.remove(rushes, index)
			else
				unit.InitiativeBonus += rushes[index].Bonus
			end
		end
		if #rushes == 0 then
			unit.InitiativeTurns = 0
			emit(state, { T = "Expire", U = unit.Key, Status = "SpdUp" })
		end
	end
end

-- Fúria (AttackStacking): +PerTurn de ataque por turno, até Max. Com EveryTurn (15/11/2026, Patapim do Chefão) sobe a
-- cada turno de QUALQUER um na luta (everyTurn = true), não só nos dele
local function stackFury(state: State, unit: Unit, everyTurn: boolean?)
	for _, effect in effects(unit, "AttackStacking") do
		local max = effect.Max or 0
		local same = (effect.EveryTurn == true) == (everyTurn == true)
		if same and unit.Fury < max then
			unit.Fury = math.min(max, unit.Fury + (effect.PerTurn or 0))
			emit(state, {
				T = "Buff",
				U = unit.Key,
				Stat = "Atk",
				Pct = roundTo(unit.Fury, 2),
				-- acúmulos ("1x", "2x"... no ícone; 13/12/2026, pedido do usuário, Odin Din Din Dun)
				Stacks = if (effect.PerTurn or 0) > 0 then math.floor(unit.Fury / effect.PerTurn + 0.5) else nil,
				Passive = unit.PassiveName,
			})
		end
		-- Redução de dano que sobe junto (15/11/2026, Patapim do Chefão): +GuardPerTurn por turno, até GuardMax
		local guardMax = (effect :: any).GuardMax or 0
		if same and (effect :: any).GuardPerTurn and unit.Guard < guardMax then
			unit.Guard = math.min(guardMax, unit.Guard + (effect :: any).GuardPerTurn)
			emit(
				state,
				{ T = "Buff", U = unit.Key, Stat = "Def", Pct = roundTo(unit.Guard, 2), Passive = unit.PassiveName }
			)
		end
	end
end

-- Arena: quantas vezes um efeito "por turno" bate até agora (a cada turnSeconds desde `nextAt`)
local function dueTicks(nextAt: number, now: number, seconds: number, limit: number): number
	if now < nextAt then
		return 0
	end
	return math.min(limit, math.floor((now - nextAt) / seconds) + 1)
end

-- Escudo de início (Shield) num brainrot: Percent da Vida máxima dele
local function addShield(state: State, unit: Unit, effect: any)
	unit.Shield += round((effect.Percent or 0) * unit.MaxHp)
	emit(state, {
		T = "Shield",
		U = unit.Key,
		Amount = unit.Shield,
		Passive = if effect.Silent then nil else unit.PassiveName,
	})
end

-- Arrancada (Initiative): +SpeedBonus de Velocidade por Turns turnos (Arena: Turns × turnSeconds desde agora)
-- 17/11/2026 (pedido do usuário): velocidade a mais SOMA (ao contrário da lentidão). Cada fonte fica numa lista
-- (unit.Rushes) com o próprio tempo; InitiativeBonus = soma, InitiativeTurns = o maior tempo que sobra
local function startInitiative(state: State, unit: Unit, initiative: any)
	local holder = unit :: any
	holder.Rushes = holder.Rushes or {}
	local turns = initiative.Turns or 1
	local seconds = timed(state)
	table.insert(holder.Rushes, {
		Bonus = initiative.SpeedBonus or 0,
		Turns = turns,
		Until = if seconds then worldNow(state) + turns * seconds else nil,
	})
	unit.InitiativeBonus, unit.InitiativeTurns = 0, 0
	for _, rush in holder.Rushes do
		unit.InitiativeBonus += rush.Bonus
		unit.InitiativeTurns = math.max(unit.InitiativeTurns, rush.Turns)
		if rush.Until then
			unit.InitiativeUntil = math.max(unit.InitiativeUntil or 0, rush.Until)
		end
	end
	emit(state, {
		T = "Initiative",
		U = unit.Key,
		Pct = unit.InitiativeBonus,
		Turns = unit.InitiativeTurns,
		Passive = if initiative.Silent then nil else unit.PassiveName,
	})
end

-- Habilidades "de início" dos brainrots, no 1º turno de cada um (14/11/2026, pedido do usuário; antes saíam antes de
-- todo mundo agir): Arrancada (a velocidade vale a partir do próximo turno). Escudos voltaram para o início (16/11). As da
-- árvore de skills (Silent) continuam no início da luta (startBattle)
local function firstTurnSkills(state: State, unit: Unit)
	if (unit :: any).FirstTurnDone then
		return
	end
	(unit :: any).FirstTurnDone = true
	-- Escudo e escudo do time saíram daqui (16/11/2026, pedido do usuário): antes de todos agirem (startBattle)
	-- 17/11/2026: todas somam (antes só a maior)
	for _, initiative in effects(unit, "Initiative") do
		if not (initiative :: any).Silent and not (initiative :: any).AtStart then
			startInitiative(state, unit, initiative)
		end
	end
	-- A NUKE saiu daqui (15/11/2026): agora é o 1º ataque dele (act), no lugar do golpe
end

-- Casca de Coco (CocoShell, Burbaloni; 19/11/2026, pedido do usuário): no Every-ésimo turno ele entra no coco ("Shell")
-- em vez de atacar e ganha Percent de redução de dano e Thorns de espinhos. Fica Turns turnos dentro (o de entrar conta),
-- sem atacar ("ShellHold"); no turno seguinte sai ("ShellOut") e age normal. Os efeitos entram na lista do próprio
-- brainrot (unit.Effects) e saem na volta
-- `by` = o golpe de outro quebrou o escudo do coco (08/12/2026, pedido do usuário): sai NA HORA, no meio do turno do
-- outro (numa rajada, as balas seguintes já pegam sem a redução); a tela congela quem bateu enquanto ele sai
shellLeave = function(state: State, unit: Unit, by: Unit?)
	local holder = unit :: any
	local shell = holder.Shell
	if not shell then
		return
	end
	holder.Shell = nil
	for kind, effect in shell.Added do
		local list = unit.Effects[kind]
		local index = list and table.find(list, effect)
		if index then
			table.remove(list, index)
		end
	end
	emit(state, { T = "ShellOut", U = unit.Key, By = if by and by ~= unit then by.Key else nil })
	emit(state, { T = "Expire", U = unit.Key, Status = "DamageReduction" })
end

-- Entra no coco (efeitos na lista dele, eventos para a tela). Pode ser no turno dele ou no meio do turno de outro
-- 08/12/2026 (pedido do usuário): sem espinhos; ganha Shield × Vida máxima de escudo e fica até ele quebrar
-- `by` = entrou logo depois de um golpe de outro (08/12/2026, pedido do usuário): o evento leva By e a tela congela quem
-- bate, como o revide do Cappuccino; numa rajada (Bobrito) entra no meio dela e os golpes seguintes já pegam o coco
local function shellEnter(state: State, unit: Unit, effect: any, by: Unit?)
	local holder = unit :: any
	holder.ShellCount = 0
	local added = {
		DamageReduction = { Type = "DamageReduction", Percent = effect.Percent or 0, Chance = 1, Silent = true },
	}
	for kind, extra in added do
		unit.Effects[kind] = unit.Effects[kind] or {}
		table.insert(unit.Effects[kind], extra)
	end
	holder.Shell = { Hits = 0, LastTurn = state.turns, Added = added }
	unit.Shield += round((effect.Shield or 0) * unit.MaxHp)
	emit(state, {
		T = "Shell",
		U = unit.Key,
		Passive = unit.PassiveName,
		Fx = effect.Fx,
		By = if by and by ~= unit then by.Key else nil,
	})
	emit(state, {
		T = "Status",
		U = unit.Key,
		Target = unit.Key,
		Status = "DamageReduction",
		Pct = effect.Percent or 0,
		Turns = 0,
		Quiet = true,
	})
	emit(state, { T = "Shield", U = unit.Key, Amount = unit.Shield })
end

-- 19/11/2026 (pedido do usuário): entra no coco depois de Every golpes somando os que deu e os que levou (1 ataque + 1
-- golpe levado já basta). Dentro do coco não conta; depois de sair começa do zero
-- taken = golpe levado: no máximo uma carga por turno do oponente (30/11/2026, pedido do usuário, como o Glorbo)
shellCount = function(state: State, unit: Unit, taken: boolean?, by: Unit?)
	local holder = unit :: any
	local effect = effects(unit, "CocoShell")[1] :: any
	local shell = holder.Shell
	if shell then
		-- Dentro do coco: cada ATAQUE levado conta uma vez (vários golpes do mesmo turno, ex.: rajada do Bobrito, = 1)
		if shell.LastTurn ~= state.turns then
			shell.LastTurn = state.turns
			shell.Hits += 1
		end
		return
	end
	if not effect then
		return
	end
	if taken then
		if holder.ShellTakenTurn == state.turns then
			return
		end
		holder.ShellTakenTurn = state.turns
	end
	holder.ShellCount = (holder.ShellCount or 0) + 1
	-- 08/12/2026 (pedido do usuário): cargas cheias (Every − 1, as bolinhas) = no próximo turno dele entra no coco no
	-- lugar do ataque (shellReady); se encheu APANHANDO, entra na hora, logo depois do golpe (para quem bateu)
	local need = math.max(1, (effect.Every or 2) - 1)
	if holder.ShellCount >= need then
		-- entra logo depois que a bolinha cheia aparece (shellFlush): apanhando, depois do golpe que encheu; atacando,
		-- no fim do ataque dele, já de volta no lugar
		holder.ShellPending = by or unit
	end
end

-- Encheu as cargas apanhando (shellCount): entra no coco agora, depois do golpe (as bolinhas já apareceram cheias nele)
shellFlush = function(state: State, unit: Unit)
	local holder = unit :: any
	local by = holder.ShellPending
	holder.ShellPending = nil
	if not by or holder.Shell or not unit.Alive or unit.Hp <= 0 then
		return
	end
	local effect = effects(unit, "CocoShell")[1]
	if effect then
		shellEnter(state, unit, effect, if by ~= unit then by else nil)
		syncCharge(state, unit)
	end
end

-- Começo do turno dele com as cargas da Casca de Coco cheias (Every − 1)? Então o turno é entrar no coco
local function shellReady(_state: State, unit: Unit): boolean
	local holder = unit :: any
	if holder.Shell or not unit.Alive or unit.Hp <= 0 then
		return false
	end
	local effect = effects(unit, "CocoShell")[1] :: any
	return effect ~= nil and (holder.ShellCount or 0) >= math.max(1, (effect.Every or 2) - 1)
end

-- Começo do turno dele: dentro do coco? Fica Turns turnos dele sem atacar ("ShellHold") e sai no seguinte ("ShellOut"),
-- que é um turno normal. true = este turno é só ficar no coco
local function shellTurn(state: State, unit: Unit): boolean
	local shell = (unit :: any).Shell
	if not shell then
		return false
	end
	emit(state, { T = "ShellHold", U = unit.Key, Shield = unit.Shield })
	return true
end

-- Este turno vai ser perdido (atordoado, congelado ou preso na bolha)? Arena: só enquanto a hora não acabou
local function losesTurn(state: State, unit: Unit, now: number): boolean
	local bubble = (unit :: any).Bubble
	if timed(state) then
		return (unit.Stun > 0 and now < (unit.StunUntil or now))
			or (bubble ~= nil and bubble.Until ~= nil and now < bubble.Until - 1e-6)
	end
	return unit.Stun > 0 or bubble ~= nil
end

-- Efeitos de começo do turno DELE (cura por turno, cura do aliado, Fúria, habilidades do 1º turno). 15/12/2026 (pedido
-- do usuário): quem perde a vez não ativa nada disto, porque o turno dele nunca começou (as do 1º turno ficam para o
-- primeiro turno que começar). Arena: batem a cada turnSeconds, não a cada ação
local function startOfTurn(state: State, unit: Unit, now: number)
	local seconds = timed(state)
	local periodic = 1
	if seconds then
		periodic = dueTicks(unit.PeriodicAt or seconds, now, seconds, math.huge)
		unit.PeriodicAt = (unit.PeriodicAt or seconds) + periodic * seconds
	end
	for _ = 1, periodic do
		for _, effect in effects(unit, "HealPerTurn") do
			-- Silent (Regeneração das cartas do Portal da Masmorra): sem o nome da habilidade do brainrot na tela
			local silent = (effect :: any).Silent
			heal(
				state,
				unit,
				round((effect.Percent or 0) * unit.MaxHp),
				nil,
				nil,
				nil,
				silent,
				if silent then "Regen" else nil
			)
		end
		-- Começo do turno: cura o aliado com a menor fração de Vida, nunca ele mesmo, em Percent da Vida máxima DELE
		-- (Giraffa Celeste, 17/11/2026, pedido do usuário)
		for _, effect in effects(unit, "TurnHealAlly") do
			local worst: Unit? = nil
			for _, ally in state.sides[unit.Side] do
				if
					ally ~= unit
					and not ally.Dummy
					and ally.Alive
					and ally.Hp < ally.MaxHp
					and (not worst or ally.Hp / ally.MaxHp < worst.Hp / worst.MaxHp)
				then
					worst = ally
				end
			end
			if worst then
				heal(state, worst, round((effect.Percent or 0) * unit.MaxHp), unit)
			end
		end
	end
	for _ = 1, periodic do
		stackFury(state, unit)
	end
	firstTurnSkills(state, unit)
end

local function playTurn(state: State, unit: Unit)
	state.turns += 1
	unit.LastAt = unit.Next
	state.clock = unit.Next; -- hora do turno que está passando (o Sem Sinal marca o próximo para esta hora)
	(unit :: any).Rush = nil -- este turno já é o que o Sem Sinal pediu
	emit(state, { T = "Turn", U = unit.Key, N = state.turns, At = roundTo(unit.Next, 2) })
	if not timed(state) then
		tickGlobalDebuffs(state)
	end
	local own = unit :: any
	-- Fúria berserk: o turno roubado = os golpes seguidos (nem atordoamento segura) e depois cai. Se o outro time
	-- acabou nesse meio tempo, ele venceu e fica de pé com 1 de Vida; se curou, fica de pé com o que curou
	if own.LastStandHits then
		local hits = own.LastStandHits
		own.LastStandHits = nil
		for _ = 1, hits do
			local target = targetOf(state, unit)
			if not target or not unit.Alive then
				break
			end
			strike(state, unit, target, "Extra", 1, { Multiplier = 1, Passive = own.LastStandName })
		end
		own.Undying = nil
		-- Depois dos golpes cai, mesmo curado (10/12/2026, pedido do usuário); só sobrevive se a luta acabou nesse meio
		-- tempo (nenhum inimigo de pé)
		if unit.Alive and front(state, other(unit.Side)) then
			unit.Hp = 0
			checkDown(state, unit, nil)
		end
		unit.Next += intervalOf(unit)
		return
	end
	local seconds = timed(state)
	local now = worldNow(state)
	if seconds then
		expireTimed(state, unit, now)
	end
	-- Fúria que sobe a cada turno de qualquer um (EveryTurn); no turno que ele mesmo perde, a dele não sobe
	local lost = losesTurn(state, unit, now)
	for _, fighter in state.units do
		if fighter.Alive and not (lost and fighter == unit) then
			stackFury(state, fighter, true)
		end
	end

	-- 1. Queimadura e veneno (acontecem mesmo atordoado: não são dele, são de quem aplicou). Arena: batem a cada
	-- turnSeconds, não a cada ação. Os efeitos de começo do turno DELE vêm depois, só se ele não perder a vez (startOfTurn)
	-- Luta por turnos (13/12/2026, pedido do usuário: o Bombardiro queimava os 3 e cada um queimava no próprio turno, em
	-- horas diferentes): igual ao veneno, bate em TODO queimado a cada turno que passa, de qualquer um, todos juntos
	-- (a tela junta pelo DotBatch). Mesmo número de ticks (Turns), só mais cedo. Arena: no turno dele, por turnSeconds
	local burned: { Unit } = {}
	if seconds then
		if unit.Burn then
			table.insert(burned, unit)
		end
	else
		for _, fighter in state.units do
			if fighter.Alive and fighter.Burn then
				table.insert(burned, fighter)
			end
		end
	end
	for _, victim in burned do
		local burn: any = victim.Burn
		if not burn or not victim.Alive then
			continue
		end
		local burnTicks = 1
		if seconds then
			burnTicks = dueTicks(burn.NextTick, now, seconds, burn.Turns)
			burn.NextTick += burnTicks * seconds
		end
		for _ = 1, burnTicks do
			if not victim.Alive or victim.Burn ~= burn then
				break
			end
			-- Redução de dano vale na queimadura; o escudo segura ela como um golpe (hurt) (11/12/2026, pedido do usuário)
			local damage = math.max(1, round(burn.Percent * victim.MaxHp * steadyKept(victim)))
			burn.Turns -= 1
			local _, over = hurt(victim, damage)
			emit(state, {
				T = "Burn",
				U = victim.Key,
				By = burn.By,
				Dmg = damage,
				Over = BattleEngine.over(over),
				Hp = victim.Hp,
				Shield = victim.Shield,
				Left = burn.Turns,
			})
			-- Quem queimou rouba vida da queimadura também
			for _, burner in state.units do
				if burner.Key == burn.By then
					stealLife(state, burner, damage)
					break
				end
			end
			onHurt(state, victim)
			if burn.Turns <= 0 then
				victim.Burn = nil
			end
			checkDown(state, victim, nil, unitByKey(state, burn.By))
		end
	end
	if not unit.Alive then
		return
	end
	-- Queimadura em acúmulos (Scorch): Stacks × o dano de um acúmulo. Igual ao veneno (11/12/2026, pedido do
	-- usuário): bate em TODO queimado a cada turno que passa, de qualquer um, não só no turno dele
	-- Uma por atacante (cada uma com o Ataque de quem queimou), na ordem em que pegou fogo
	local scorched: { Unit } = {}
	for _, fighter in state.units do
		local list: any = (fighter :: any).Scorch
		if fighter.Alive and list and #list > 0 then
			table.insert(scorched, fighter)
		end
	end
	for _, victim in scorched do
		for _, scorch in (victim :: any).Scorch do
			if not victim.Alive then
				break
			end
			if scorch.Stacks <= 0 then
				continue
			end
			local damage = math.max(1, round(scorch.Stacks * scorch.PerStack * steadyKept(victim)))
			local _, over = hurt(victim, damage)
			emit(state, {
				T = "Scorch",
				U = victim.Key,
				By = scorch.By,
				Dmg = damage,
				Over = BattleEngine.over(over),
				Hp = victim.Hp,
				Shield = victim.Shield,
				Stacks = scorch.Stacks,
			})
			for _, burner in state.units do
				if burner.Key == scorch.By then
					stealLife(state, burner, damage)
					break
				end
			end
			onHurt(state, victim)
			checkDown(state, victim, nil, unitByKey(state, scorch.By))
		end
	end
	if not unit.Alive then
		return
	end
	-- Veneno: Stacks × Percent da Vida máxima em dano verdadeiro (atravessa escudo e redução), todo turno até o fim.
	-- Luta por turnos (07/12/2026, pedido do usuário): bate em TODO envenenado a cada turno que passa, de qualquer um;
	-- Arena: a cada turnSeconds, conferido no turno dele
	local poisoned: { Unit } = {}
	if seconds then
		if unit.Poison then
			table.insert(poisoned, unit)
		end
	else
		for _, fighter in state.units do
			if fighter.Alive and fighter.Poison then
				table.insert(poisoned, fighter)
			end
		end
	end
	for _, victim in poisoned do
		local poison: any = victim.Poison
		-- Levantado no meio da rodada (Chupa-cabra, Renascer, Ressurreição) perde o veneno: pula (11/12/2026; antes dava
		-- "attempt to index nil" e a luta travava)
		if not poison or not victim.Alive then
			continue
		end
		local poisonTicks = 1
		if seconds then
			poisonTicks = dueTicks(poison.NextTick, now, seconds, math.huge)
			poison.NextTick += poisonTicks * seconds
		end
		for _ = 1, poisonTicks do
			if not victim.Alive or victim.Poison ~= poison then
				break -- caiu, ou caiu e levantou sem o veneno, num tick de antes
			end
			local damage = math.max(1, round(poison.Percent * poison.Share * poison.Stacks * victim.MaxHp))
			hurt(victim, damage, 1)
			emit(state, {
				T = "Poison",
				U = victim.Key,
				By = poison.By,
				Dmg = damage,
				Hp = victim.Hp,
				Shield = victim.Shield,
				Stacks = poison.Stacks,
			})
			for _, poisoner in state.units do
				if poisoner.Key == poison.By then
					stealLife(state, poisoner, damage)
					break
				end
			end
			onHurt(state, victim)
			checkDown(state, victim, nil, unitByKey(state, poison.By))
		end
	end
	if not unit.Alive then
		return
	end
	-- O veneno pode ter derrubado o último de um lado: ninguém para atacar
	if not seconds then
		for side in state.sides do
			if not front(state, side) then
				return
			end
		end
	end
	-- Bolha na Arena (26/11/2026, pedido do usuário): preso até bubble.Until (o próximo turno dele fica para essa hora,
	-- castBubble); na hora estoura e tira PopBonus × todo o dano que ele levou dentro dela, em dano verdadeiro
	local timedBubble = (unit :: any).Bubble
	if seconds and timedBubble and timedBubble.Until then
		if now < timedBubble.Until - 1e-6 then
			emit(state, { T = "BubbleHold", U = unit.Key })
			unit.Next = timedBubble.Until
			own.TurnLost = true
			return
		end
		(unit :: any).Bubble = nil
		local by: Unit? = nil
		for _, fighter in state.units do
			if fighter.Key == timedBubble.By then
				by = fighter
				break
			end
		end
		local popTrue = if timedBubble.Taken > 0 and (timedBubble.Bonus or 0) > 0
			then math.max(1, round(timedBubble.Bonus * timedBubble.Taken))
			else 0
		if popTrue > 0 then
			hurt(unit, popTrue, 1)
		end
		emit(state, {
			T = "BubblePop",
			U = timedBubble.By,
			Target = unit.Key,
			Dmg = popTrue,
			True = if popTrue > 0 then true else nil,
			Total = timedBubble.Taken, -- dano levado dentro da bolha
			Hp = unit.Hp,
			Shield = unit.Shield,
		})
		if popTrue > 0 then
			if by and by.Alive and by.Hp > 0 then
				stealLife(state, by, popTrue)
				splashFrom(state, by, unit, popTrue)
			end
			onHurt(state, unit)
			checkDown(state, unit, by)
			if not unit.Alive then
				return
			end
		end
		-- O turno de antes da bolha ainda não tinha chegado: espera por ele
		if (timedBubble.ResumeAt or 0) > now + 1e-6 then
			unit.Next = timedBubble.ResumeAt
			own.TurnLost = true
			return
		end
		unit.PeriodicAt = math.max(unit.PeriodicAt or seconds, now) -- o que bateria dentro da bolha se perde
	end

	-- 2. Atordoado perde a ação e fica imune a novo atordoamento até agir. Arena: atordoado até StunUntil; o
	-- próximo turno fica para essa hora
	if seconds and unit.Stun > 0 then
		local untilAt = unit.StunUntil or now
		if now < untilAt then
			unit.StunImmune = true
			emit(state, { T = "Skip", U = unit.Key, Reason = "Stun", Left = math.ceil((untilAt - now) / seconds) })
			unit.Next = untilAt
			unit.PeriodicAt = math.max(unit.PeriodicAt or seconds, untilAt) -- o que bateria atordoado se perde
			own.TurnLost = true
			return
		end
		unit.Stun, unit.StunUntil, unit.Vulnerable = 0, nil, 0
		(unit :: any).Iced = nil
		emit(state, { T = "Expire", U = unit.Key, Status = "Stun" })
	end
	if unit.Stun > 0 then
		unit.Stun -= 1
		unit.StunImmune = true
		if unit.Stun == 0 then
			unit.Vulnerable = 0
			(unit :: any).Iced = nil
		end
		own.TurnLost = true
		emit(state, { T = "Skip", U = unit.Key, Reason = "Stun", Left = unit.Stun })
		-- Atordoado dentro do coco: continua no coco (só sai por ataques levados)
	else
		unit.StunImmune = false
		if (unit :: any).Bubble then
			-- Preso na bolha (Bubble): perde a vez até alguém acertar um golpe nele
			own.TurnLost = true
			emit(state, { T = "BubbleHold", U = unit.Key })
			endTurn(state, unit)
			return
		end
		startOfTurn(state, unit, now)
		if not unit.Alive then
			return
		end
		if state.basicOnly == unit then
			-- "Atacar" do treino: sempre o golpe básico. Dentro do coco sai dele antes; a carga da Casca de Coco acende,
			-- mas ele não entra no coco
			shellLeave(state, unit)
			act(state, unit)
			if unit.Alive and unit.Hp > 0 then
				shellCount(state, unit);
				(unit :: any).ShellPending = nil
				syncCharge(state, unit)
			end
		elseif shellReady(state, unit) then
			-- Cargas cheias da Casca de Coco: a habilidade é o turno dele (entra no coco, sem atacar)
			shellEnter(state, unit, effects(unit, "CocoShell")[1])
			syncCharge(state, unit)
		elseif not shellTurn(state, unit) then
			-- Cargas cheias da Bolha (29/11/2026, pedido do usuário; começa cheia): a bolha NO LUGAR do ataque e gasta
			-- todas; sem inimigo para prender, ataca normal e as cargas ficam
			local cast = false
			local bubble = chargedBubble(unit)
			if bubble and unit.Alive and castBubble(state, unit, bubble, true) then
				cast = true
			end
			if not cast then
				act(state, unit)
			end
			-- O ataque dele conta para a Casca de Coco (a bolinha acende depois do ataque)
			if unit.Alive and unit.Hp > 0 then
				shellCount(state, unit)
				syncCharge(state, unit)
				shellFlush(state, unit) -- o ataque encheu as cargas: entra no coco agora, no mesmo turno
			end
		end
	end

	-- 3. Fim do turno
	if unit.Alive then
		endTurn(state, unit)
	end
end

-- Bolha: o primeiro inimigo vivo, com ou sem bolha (luta de 2 lados: pela fila, da frente; Arena: o alvo dele, depois
-- os de perto, depois qualquer um). 26/11/2026 (pedido do usuário): não pula mais quem já está numa bolha; a bolha nova
-- estoura a antiga (castBubble)
local function bubbleFoe(state: State, unit: Unit): Unit?
	local candidates: { Unit } = {}
	if state.targetOf then
		local current = state.targetOf(unit)
		if current then
			table.insert(candidates, current)
		end
		for _, foe in areaOf(state, unit) do
			table.insert(candidates, foe)
		end
		for _, foe in state.units do
			table.insert(candidates, foe)
		end
	else
		candidates = state.sides[other(unit.Side)]
	end
	for _, foe in candidates do
		if foe.Side ~= unit.Side and foe.Alive and foe.Hp > 0 then
			return foe
		end
	end
	return nil
end

-- Bolha (Bubble, 26/11/2026, pedido do usuário): lança a bolha (cargas cheias, playTurn). Quem está nela sobe
-- um pouco e fica envolto (a tela desenha); fica atordoado (perde a vez) até levar um golpe, e esse golpe tira mais
-- PopBonus × o dano dele em dano verdadeiro
-- Criar a bolha causa Multiplier × o Ataque de quem lança (26/11/2026, pedido do usuário: 100% com zero estrelas, cresce
-- com as estrelas pelo PassivePower), pela conta normal (crítico e redução valem, não dá para esquivar); quem morre do
-- dano não fica preso (Trapped = false no evento)
castBubble = function(state: State, by: Unit, effect: any, spent: boolean?): boolean
	if not by.Alive or by.Hp <= 0 then
		return false
	end
	local target = bubbleFoe(state, by)
	if not target then
		return false
	end
	local damage, crit, unreduced, over = 0, 1, 0, 0
	local metal, metalBreak = 1, nil
	if (effect.Multiplier or 0) > 0 then
		local rolled = table.pack(rollDamage(state, by, target, { Multiplier = effect.Multiplier }))
		damage, crit, unreduced = rolled[1], rolled[2], rolled[9]
		metal, metalBreak = BattleEngine.metalHit(by, target) -- a bolha é um ataque: gasta a Pele de metal
		damage = math.max(1, round(damage * metal))
		_, over = hurt(target, damage, pierceOf(by, "ShieldPierce"), unreduced)
	end
	-- Já estava numa bolha (26/11/2026, pedido do usuário): a bolha nova estoura a antiga, que tira mais o Bonus DELA ×
	-- o dano da bolha nova (sem a redução do alvo) em dano verdadeiro (Pop/PopTrue no evento). Arena: estoura agora, com o Bonus × todo o dano
	-- levado dentro dela (a bolha nova já conta, pelo hurt)
	local old = (target :: any).Bubble
	local popTrue = 0
	if old then
		(target :: any).Bubble = nil
		-- por turnos: o dano da bolha nova SEM a redução do alvo (11/12/2026, como o golpe que estoura)
		local base = if old.Until then old.Taken or 0 else unreduced
		if target.Alive and target.Hp > 0 and (old.Bonus or 0) > 0 and base > 0 then
			popTrue = math.max(1, round(old.Bonus * base * metal))
			hurt(target, popTrue, 1)
		end
	end
	local trapped = target.Alive and target.Hp > 0
	local bonus = effect.PopBonus or 0
	if trapped then
		local bubble: { [string]: any } = { Bonus = bonus, By = by.Key }
		-- Arena (26/11/2026, pedido do usuário): fica preso por ArenaSeconds e só estoura no fim (playTurn); o turno dele
		-- vai para a hora do estouro (ResumeAt = o que ele já tinha, se for depois; bolha em cima de bolha = o da antiga)
		local arenaSeconds = effect.ArenaSeconds or 0
		if timed(state) and arenaSeconds > 0 then
			bubble.Until = worldNow(state) + arenaSeconds
			bubble.Taken = 0
			bubble.ResumeAt = if old and old.Until then old.ResumeAt else target.Next
			target.Next = bubble.Until
		end
		(target :: any).Bubble = bubble
	end
	-- Saiu pelas cargas cheias: gasta todas (as bolinhas de quem lança apagam quando a bolha sai: AttackerCharge 0)
	if spent then
		(by :: any).HitCharges = 0
	end
	local bubbleEvent = {
		T = "Bubble",
		U = by.Key,
		Target = target.Key,
		Passive = by.PassiveName,
		Fx = effect.Fx,
		Dmg = if damage > 0 then damage else nil,
		Over = BattleEngine.over(over),
		Crit = if crit > 1 then true else nil,
		Pop = if old then true else nil, -- estourou a bolha que ele já tinha
		PopTrue = if popTrue > 0 then popTrue else nil, -- extra da bolha antiga em dano verdadeiro (fora de Dmg)
		MetalBreak = metalBreak, -- quebrou a Pele de metal
		Hp = target.Hp,
		Shield = target.Shield,
		Trapped = trapped,
	}
	emit(state, bubbleEvent)
	splashFrom(state, by, target, damage + popTrue)
	if spent then
		syncCharge(state, by, bubbleEvent, "AttackerCharge")
	end
	-- A bolha é uma habilidade: quem leva e fica de pé ganha carga (Glorbo, Aquapim, Burbaloni; uma por turno)
	if damage > 0 and target.Alive and target.Hp > 0 then
		chargeHit(state, target)
		shellCount(state, target, true, by)
		syncCharge(state, target) -- evento próprio, depois da bolha
		shellFlush(state, target)
	end
	if trapped then
		-- Ícone no balão de status (StatusConfig.Bubble): fica até estourar
		emit(state, {
			T = "Status",
			U = by.Key,
			Target = target.Key,
			Status = "Bubble",
			Pct = bonus,
			Turns = 0,
			Quiet = true,
		})
	end
	if damage + popTrue > 0 then
		stealLife(state, by, damage + popTrue, true)
		onHurt(state, target, true)
		checkDown(state, target, by)
	end
	return true
end

-- Um turno; o 1º de cada brainrot fica marcado enquanto dura (FirstTurnActive: Julgamento de Eyros, 14/11/2026). Turno
-- perdido (TurnLost) não conta como o 1º: o bônus fica para o primeiro que começar (15/12/2026)
local function takeTurn(state: State, unit: Unit)
	local holder = unit :: any
	holder.FirstTurnActive = not holder.TookTurn
	holder.TurnLost = nil
	playTurn(state, unit)
	holder.TookTurn = holder.TookTurn or not holder.TurnLost
	holder.FirstTurnActive = nil
	BattleEngine.metalTurn(state)
	-- Casca de Coco: escudo quebrado = sai no fim deste turno (o ataque inteiro bate com a redução; 08/12/2026, era
	-- depois de Turns ataques levados)
	-- Todos os vivos no coco = ninguém bateria mais: saem todos (senão a luta trava até o limite de turnos)
	local allInside = true
	for _, fighter in state.units do
		if fighter.Alive and not (fighter :: any).Shell then
			allInside = false
			break
		end
	end
	for _, fighter in state.units do
		local shell = (fighter :: any).Shell
		if shell and fighter.Alive and (fighter.Shield <= 0 or allInside) then
			shellLeave(state, fighter)
		end
	end
end

-- Quem age agora: o menor Next; empate → maior Velocidade atual → maior talento de Velocidade →
-- lados diferentes: sorteio no 1º empate e depois alterna → mesmo lado: a frente primeiro
local function pickNext(state: State): Unit?
	-- Sem Sinal (LowHpRush): quem pediu o próximo turno vai antes de todos (o Next dele já é a hora de agora)
	for _, unit in state.units do
		if unit.Alive and (unit :: any).Rush then
			return unit
		end
	end
	local minTime = math.huge
	for _, unit in state.units do
		if unit.Alive and not unit.Dummy and unit.Next < minTime then
			minTime = unit.Next
		end
	end
	local top: { Unit } = {}
	local function better(a: Unit, b: Unit): boolean
		local speedA, speedB = speedOf(a), speedOf(b)
		if math.abs(speedA - speedB) > 1e-9 then
			return speedA > speedB
		end
		return a.SpdTalent > b.SpdTalent
	end
	for _, unit in state.units do
		if unit.Alive and not unit.Dummy and unit.Next - minTime < CombatConfig.TieEpsilon then
			if #top == 0 or better(unit, top[1]) then
				top = { unit }
			elseif not better(top[1], unit) then
				table.insert(top, unit)
			end
		end
	end
	if #top <= 1 then
		return top[1]
	end
	local side = top[1].Side
	for _, unit in top do
		if unit.Side ~= side then
			if not state.tieSide then
				state.tieSide = if state.rng:NextInteger(0, 1) == 0 then "A" else "B"
			end
			side = state.tieSide :: string
			state.tieSide = other(side)
			break
		end
	end
	local chosen: Unit? = nil
	for _, unit in top do
		if unit.Side == side and (not chosen or unit.Pos < chosen.Pos) then
			chosen = unit
		end
	end
	return chosen
end

local function makeUnit(spec: UnitSpec, side: string, pos: number): Unit
	-- NoPassive (Idade da pedra da masmorra, 14/12/2026): sem a habilidade da espécie; os efeitos a mais continuam
	local species = if spec.NoPassive then nil else SpeciesConfig.get(spec.Passive) or SpeciesConfig.get(spec.Species)
	local byType: { [string]: { Effect } } = {}
	if species then
		-- A passiva cresce com as estrelas de quem luta (PassivePower, 13/11/2026)
		for _, effect in PassivePower.effects(species, spec.Stars) do
			byType[effect.Type] = byType[effect.Type] or {}
			table.insert(byType[effect.Type], effect)
		end
	end
	for _, list in { spec.ExtraEffects or {}, spec.ArtifactEffects or {} } do
		for _, effect in list do
			byType[effect.Type] = byType[effect.Type] or {}
			table.insert(byType[effect.Type], effect)
		end
	end
	return {
		Key = side .. pos,
		Side = side,
		Pos = pos,
		MaxHp = math.max(1, spec.Stats.Hp),
		Hp = math.clamp(spec.StartHp or spec.Stats.Hp, 1, math.max(1, spec.Stats.Hp)),
		Atk = spec.Stats.Atk,
		Spd = spec.Stats.Spd,
		SpdTalent = spec.SpdTalent,
		MaxHpHitShare = spec.MaxHpHitShare,
		SuperBoss = spec.SuperBoss,
		Shield = 0,
		Alive = true,
		Next = 0,
		PassiveId = if species then species.Id elseif spec.NoPassive then "" else spec.Passive,
		PassiveName = if species then species.Passive.Name else "",
		Effects = byType,
		Stun = 0,
		Vulnerable = 0,
		StunImmune = false,
		Burn = nil,
		Poison = nil,
		Debuffs = {},
		Fury = 0,
		Guard = 0,
		InitiativeTurns = 0,
		InitiativeBonus = 0,
		Attacks = 0,
		PendingBonus = 0,
		Revives = 0,
		LastAt = 0,
		ActionTime = CombatConfig.ActionTime,
	}
end

-- O boneco de treino (Dummy) não conta: só ele de pé = o lado caiu
local function sideAlive(state: State, side: string): boolean
	for _, unit in state.sides[side] do
		if unit.Alive and not unit.Dummy then
			return true
		end
	end
	return false
end

local function hpShare(state: State, side: string): number
	local hp, max = 0, 0
	for _, unit in state.sides[side] do
		if not unit.Dummy then
			max += unit.MaxHp
			if unit.Alive then
				hp += unit.Hp
			end
		end
	end
	return if max > 0 then hp / max else 0
end

local function aliveCount(state: State, side: string): number
	local count = 0
	for _, unit in state.sides[side] do
		if unit.Alive and not unit.Dummy then
			count += 1
		end
	end
	return count
end

-- Golpe de abertura (OpeningStrike, NUKE do Bombardiro; 13/11/2026, pedido do usuário): no 1º turno dele (era no início
-- da luta até 14/11/2026), um golpe de
-- Multiplier em TODOS os inimigos da luta (na Arena, de todos os outros times, perto ou longe). Com Every, a NUKE sai
-- de novo depois de cada Every ataques de quem tem (4º, 8º...; 13/11/2026, pedido do usuário)
local function nuke(state: State, unit: Unit, effect: any)
	local foes = {}
	for _, foe in state.units do
		if foe.Side ~= unit.Side and foe.Alive then
			table.insert(foes, foe)
		end
	end
	local first = true
	local wave = {}
	for _, foe in foes do
		if foe.Alive and unit.Alive then
			strike(state, unit, foe, "Extra", 1, {
				Multiplier = effect.Multiplier or 1,
				Passive = unit.PassiveName,
				Fx = effect.Fx,
				FxFirst = first,
				All = true,
				Wave = wave,
			})
			first = false
		end
	end
end

nukeAgain = nuke

-- Napalm de abertura (OpeningSnipe, Bombombini Gusini; 15/11/2026, pedido do usuário): ANTES do 1º turno de todos, voa
-- por cima do inimigo com MENOS Vida da luta (na Arena, de qualquer outro time) e solta um napalm só nele: Multiplier ×
-- o Ataque (golpe normal: pode esquivar e critar). Dois com a habilidade na luta: o mais rápido solta primeiro (e o
-- segundo já mira em quem tiver menos Vida depois do primeiro)
local function weakestFoe(state: State, unit: Unit): Unit?
	local best: Unit? = nil
	for _, foe in state.units do
		if foe.Side ~= unit.Side and foe.Alive and foe.Hp > 0 then
			if not best or foe.Hp < best.Hp or (foe.Hp == best.Hp and foe.Pos < best.Pos) then
				best = foe
			end
		end
	end
	return best
end

local function openingSnipes(state: State)
	local snipers: { Unit } = {}
	for _, unit in state.units do
		if effects(unit, "OpeningSnipe")[1] then
			table.insert(snipers, unit)
		end
	end
	table.sort(snipers, function(a, b)
		local speedA, speedB = speedOf(a), speedOf(b)
		if speedA ~= speedB then
			return speedA > speedB
		elseif a.SpdTalent ~= b.SpdTalent then
			return a.SpdTalent > b.SpdTalent
		end
		return a.Key < b.Key
	end)
	for _, unit in snipers do
		for _, effect in effects(unit, "OpeningSnipe") do
			local target = if unit.Alive and unit.Hp > 0 then weakestFoe(state, unit) else nil
			if target then
				strike(state, unit, target, "Extra", 1, {
					Multiplier = effect.Multiplier or 1,
					Passive = unit.PassiveName,
					Fx = effect.Fx,
				})
			end
		end
	end
end

-- Início da luta: Gravidade (Vaca Saturno) e o que vem da árvore de skills (Silent: escudo, arrancada) → primeiro Next.
-- As habilidades "de início" dos brainrots (escudo, escudo do time, Arrancada, NUKE) saem no 1º turno de cada um
-- (firstTurnSkills; 14/11/2026, pedido do usuário: estavam fortes demais; a Vaca ficou igual)
local function startBattle(state: State)
	for _, unit in state.units do
		-- Cargas (ChargeRules; 30/11/2026, pedido do usuário: todas as habilidades que carregam): as bolinhas desde o
		-- começo (Bolha, Za Warudo, NUKE... começam cheias)
		local charge = chargeInfo(unit)
		if charge then
			if charge.Kind == "Hit" then
				(unit :: any).HitCharges = charge.Start
			end
			(unit :: any).ShownCharge = chargeCount(unit, charge)
			emit(state, { T = "Charges", U = unit.Key, Charges = (unit :: any).ShownCharge, Max = charge.Need })
		end
		-- Guarda do 1º golpe (Blueberrini, 18/11/2026): o escudo da redução de dano em cima dele até levar o 1º golpe
		-- (Quiet = só o ícone, sem texto subindo; some no Expire "DamageReduction" do strike)
		for _, effect in effects(unit, "FirstHitGuard") do
			emit(state, {
				T = "Status",
				U = unit.Key,
				Target = unit.Key,
				Status = "DamageReduction",
				Pct = effect.Percent or 0,
				Turns = 0,
				Quiet = true,
			})
		end
		-- Redução fixa (artefatos, habilidade, árvore; 20/11/2026, pedido do usuário): ícone do escudo a luta inteira
		-- Mesma conta do golpe (multiplica); só as que valem sempre (sem Chance ou Chance 1)
		local kept = 1
		for _, effect in effects(unit, "DamageReduction") do
			if (effect.Chance or 1) >= 1 then
				kept *= 1 - (effect.Percent or 0)
			end
		end
		local armor = 1 - kept
		if armor > 0 then
			emit(state, {
				T = "Status",
				U = unit.Key,
				Target = unit.Key,
				Status = "Armor",
				Pct = armor,
				Turns = 0,
				Quiet = true,
			})
		end
		-- Espinhos fixos (artefato Cacto, habilidade, árvore; 24/11/2026, pedido do usuário): o 🌵 da Casca de Coco a luta
		-- inteira. Status próprio ("ThornsFixed") para a saída do coco não apagar este
		local thorns = 0
		for _, effect in effects(unit, "Reflect") do
			thorns += effect.Percent or 0
		end
		if thorns > 0 then
			emit(state, {
				T = "Status",
				U = unit.Key,
				Target = unit.Key,
				Status = "ThornsFixed",
				Pct = thorns,
				Turns = 0,
				Quiet = true,
			})
		end
		-- Fúria berserk por usar (10/12/2026, pedido do usuário): machado na barra até ativar
		if effects(unit, "LastStand")[1] then
			emit(state, {
				T = "Status",
				U = unit.Key,
				Target = unit.Key,
				Status = "Berserk",
				Pct = 0,
				Turns = 0,
				Quiet = true,
			})
		end
		BattleEngine.metalReady(state, unit) -- Pele de metal: já começa ligada
		-- Escudo (Músculo de Frappé e árvore) e escudo do time (Câmara Fria): antes de todos agirem (16/11/2026, pedido
		-- do usuário; de 14 a 16/11 saíam no 1º turno de cada um)
		for _, effect in effects(unit, "Shield") do
			addShield(state, unit, effect)
		end
		for _, effect in effects(unit, "TeamShield") do
			for _, ally in state.sides[unit.Side] do
				if ally.Alive and not ally.Dummy then
					local base = if effect.OwnMaxHp then ally.MaxHp else unit.MaxHp
					ally.Shield += round((effect.Percent or 0) * base)
					emit(state, { T = "Shield", U = ally.Key, Amount = ally.Shield, Passive = unit.PassiveName })
				end
			end
		end
		for _, initiative in effects(unit, "Initiative") do
			-- AtStart (16/11/2026, pedido do usuário: Arrancada do Tracotucotulu): passiva que liga já no começo.
			-- 17/11/2026: todas somam (antes só a maior)
			if (initiative :: any).Silent or (initiative :: any).AtStart then
				startInitiative(state, unit, initiative)
			end
		end
	end
	for _, unit in state.units do
		for _, effect in effects(unit, "Debuff") do
			if effect.AtStart then
				local foes = if state.startFoes then state.startFoes(unit) else state.sides[other(unit.Side)]
				local keys = {}
				for _, foe in foes do
					applyDebuff(state, unit, foe, effect)
					table.insert(keys, foe.Key)
				end
				emit(state, {
					T = "Debuff",
					U = unit.Key,
					Targets = "All",
					Foes = if state.startFoes then keys else nil, -- Arena: quem foi pego
					Stat = effect.Stat,
					Pct = effect.Percent,
					Turns = debuffTurns(effect),
					Passive = unit.PassiveName,
				})
			end
		end
	end
	openingSnipes(state)
	-- Só a Arrancada de passiva (AtStart, sem Silent) sai na frente no tempo 0. A da árvore de skills (Patas ligeiras,
	-- Silent) só soma Velocidade (18/11/2026: fazia o time inteiro agir antes de qualquer inimigo, até de um 5x mais rápido)
	for _, unit in state.units do
		local first = false
		for _, initiative in effects(unit, "Initiative") do
			if (initiative :: any).AtStart and not (initiative :: any).Silent then
				first = true
			end
		end
		unit.Next = if first and unit.InitiativeTurns > 0 then 0 else intervalOf(unit)
		-- Golpe sorrateiro (Ambush, masmorra; 11/12/2026, pedido do usuário): age antes de todos, até da Arrancada
		if effects(unit, "Ambush")[1] then
			unit.Next = -0.01
		end
	end
end

local function duration(events: { { [string]: any } }): number
	local total = CombatConfig.EventTime.Start
	for index, event in events do
		-- Veneno e fogo seguidos saem juntos na tela (DotBatch): a conta faz igual
		local dotWait = DotBatch.wait(events, index)
		-- (2º golpe do ataque duplo: cabe no tempo do 1º)
		total += if dotWait
			then dotWait
			elseif event.Twin and event.T == "Blow" then 0
			else (CombatConfig.EventTime :: any)[event.T] or 0
	end
	return total
end

function BattleEngine.run(sideA: { UnitSpec }, sideB: { UnitSpec }, options: Options): Script
	local seed = options.Seed or Random.new():NextInteger(1, 2 ^ 31 - 1)
	local state: State = {
		rng = Random.new(seed),
		units = {},
		sides = { A = {}, B = {} },
		events = {},
		turns = 0,
		tieSide = nil,
	}
	local units = {}
	for side, specs in { A = sideA, B = sideB } do
		for pos, spec in specs do
			local unit = makeUnit(spec, side, pos)
			table.insert(state.sides[side], unit)
			-- Máquina de encolhimento: acúmulos que já vinham das salas de antes
			local shrink = effects(unit, "Shrink")[1] :: any
			if shrink then
				(unit :: any).ShrinkStacks =
					math.clamp(math.floor((shrink.Stacks or 0) + 0.5), 0, shrink.MaxStacks or math.huge)
			end
			units[unit.Key] = {
				Shrink = if shrink and (unit :: any).ShrinkStacks > 0
					then {
						Stacks = (unit :: any).ShrinkStacks,
						Pct = (shrink.Percent or 0) * (unit :: any).ShrinkStacks,
						Spd = round(unit.Spd * shrinkFactor(unit)),
					}
					else nil,
				Side = side,
				Pos = pos,
				Species = spec.Species,
				Passive = unit.PassiveId,
				PassiveName = unit.PassiveName,
				Level = spec.Level,
				Stars = spec.Stars,
				Mutation = spec.Mutation, -- Dourado (19/11/2026)
				MaxHp = unit.MaxHp,
				Hp = unit.Hp,
				Atk = unit.Atk,
				Spd = if shrink then round(unit.Spd * shrinkFactor(unit)) else unit.Spd, -- com a Máquina de encolhimento
				Scale = spec.Scale or 1,
				Size = spec.Size, -- % de tamanho (balão de stats; 13/11/2026)
				Artifacts = spec.Artifacts, -- ids dos artefatos (balão de stats; 16/11/2026)
				BossName = spec.BossName,
				Role = (spec :: any).Role, -- função na formação do Portal da Masmorra (09/12/2026)
			}
		end
	end
	-- Boneco de treino (options.Dummy): "A0", o primeiro da fila do lado A (o alvo de quem bate na frente)
	local dummySpec = options.Dummy
	local dummy: Unit? = nil
	if dummySpec then
		local made = makeUnit(dummySpec, "A", 0)
		made.Dummy = true
		made.Effects = {}
		made.Shield = math.max(0, round(dummySpec.Shield or 0))
		dummy = made
		table.insert(state.sides.A, 1, made)
		units[made.Key] = {
			Side = "A",
			Pos = 0,
			Species = dummySpec.Species,
			Passive = "",
			PassiveName = "",
			Level = dummySpec.Level,
			Stars = 0,
			MaxHp = made.MaxHp,
			Hp = made.Hp,
			Atk = 0,
			Spd = 0,
			Scale = dummySpec.Scale or 1,
			BossName = dummySpec.BossName,
			Dummy = true,
		}
	end
	-- Ordem fixa (A0, A1, A2, A3, B1, B2, B3): o dicionário acima não garante ordem
	for _, side in { "A", "B" } do
		for _, unit in state.sides[side] do
			table.insert(state.units, unit)
		end
	end

	-- Aura na hora em que um inimigo cai (options.OnKill): número em cima dele e o level up de quem subiu
	if options.OnKill then
		local onKill = options.OnKill
		state.onDeath = function(dead: Unit)
			if dead.Side ~= "B" then
				return
			end
			local result = onKill(dead.Key)
			if not result then
				return
			end
			if result.Aura > 0 then
				emit(state, { T = "KillAura", U = dead.Key, Aura = result.Aura })
			end
			for _, unit in state.sides.A do
				local gain = result.Gains[unit.Key]
				if gain then
					local stats = gain.Stats
					if stats and unit.Alive then
						local grow = math.max(0, stats.Hp - unit.MaxHp)
						unit.MaxHp = math.max(unit.MaxHp, stats.Hp)
						if not (unit :: any).Undying then
							unit.Hp = math.min(unit.MaxHp, unit.Hp + grow)
						end
						unit.Atk = stats.Atk
						unit.Spd = stats.Spd
					end
					emit(state, {
						T = "LevelUp",
						U = unit.Key,
						Level = gain.Level,
						MaxHp = unit.MaxHp,
						Hp = if unit.Alive then unit.Hp else 0,
						Atk = unit.Atk,
						Spd = unit.Spd,
						Alive = unit.Alive or nil,
					})
				end
			end
		end
	end

	-- Morte súbita (CombatConfig.SuddenDeath; 14/11/2026): a partir do turno StartTurn o dano de todos sobe, em degraus
	local sudden = CombatConfig.SuddenDeath
	local suddenLevel = 0
	state.damageBonus = function(): number
		return 1 + suddenLevel * sudden.Bonus
	end

	if dummy and dummy.Shield > 0 then
		emit(state, { T = "Shield", U = dummy.Key, Amount = dummy.Shield })
	end
	startBattle(state)
	if dummy then
		dummy.Next = math.huge -- nunca é a vez dele
	end
	local winner, reason = "B", "KO"
	while true do
		if not sideAlive(state, "A") or not sideAlive(state, "B") then
			-- Os dois caíram juntos: perde o time que acabou primeiro (explosão do Bombombini depois da queda, 15/11/2026);
			-- no mesmo golpe (espinhos no último golpe), vence quem defende
			if sideAlive(state, "A") or sideAlive(state, "B") then
				winner = if sideAlive(state, "A") then "A" else "B"
			elseif state.emptiedFirst then
				winner = other(state.emptiedFirst)
			else
				winner = "B"
			end
			reason = "KO"
			break
		end
		if state.turns >= CombatConfig.MaxTurns then
			reason = "TurnLimit"
			local shareA, shareB = hpShare(state, "A"), hpShare(state, "B")
			if math.abs(shareA - shareB) > 1e-9 then
				winner = if shareA > shareB then "A" else "B"
			else
				winner = if aliveCount(state, "A") > aliveCount(state, "B") then "A" else "B"
			end
			break
		end
		local level = if state.turns >= sudden.StartTurn
			then math.floor((state.turns - sudden.StartTurn) / sudden.Every) + 1
			else 0
		if level > suddenLevel then
			suddenLevel = level
			emit(state, { T = "Overtime", Level = level, Pct = level * sudden.Bonus })
		end
		local unit = pickNext(state)
		if not unit then
			break
		end
		takeTurn(state, unit)
	end
	emit(state, { T = "End", Winner = winner, Reason = reason })

	local finalHp = {}
	for _, unit in state.units do
		finalHp[unit.Key] = if unit.Alive then unit.Hp else 0
	end
	return {
		Version = SCRIPT_VERSION,
		Seed = seed,
		Mode = options.Mode,
		Floor = options.Floor,
		Units = units,
		Events = state.events,
		Result = {
			Winner = winner,
			Reason = reason,
			Turns = state.turns,
			HpA = roundTo(hpShare(state, "A"), 3),
			HpB = roundTo(hpShare(state, "B"), 3),
			Duration = roundTo(duration(state.events), 1),
			FinalHp = finalHp,
		},
	}
end

---------------------------------------------------------------- treino contra o Coco
--[[
	Treino (13/12/2026, pedido do usuário; Server/Services/TrainingService): a luta fica ABERTA no servidor e anda aos
	pedaços. O seu time é o lado A; o lado B é só o Coco de treino ("B1"): nunca cai (Immortal: fica com 0 de Vida e a
	luta segue), sem habilidade, só os efeitos do treino (espinhos, redução, esquiva, artefatos). Nunca joga (nunca é a
	vez dele, nem com Dano).

		BattleEngine.openTraining(time, coco, efeitos)  → sessão, eventos do começo
		BattleEngine.trainingStep(sessão, chave?)       → eventos (chave = esse brainrot dá um ataque básico agora, nunca a
		                                                  habilidade; nil = o turno normal do próximo da fila)
		BattleEngine.trainingOrder(sessão, chaves)      → muda a formação do seu time (1ª chave = frente)
		BattleEngine.trainingSkill(sessão, chave, golpe) → eventos (a varinha: esse brainrot usa a habilidade agora)
		BattleEngine.trainingDummy(sessão, mudança)     → eventos (Vida, escudo, stats e efeitos do coco)
		BattleEngine.trainingTeamUp(sessão)             → alguém do seu time ainda está de pé?
]]
export type Training = { state: State, units: { [string]: any }, dummy: Unit, idleBeats: number? }
export type DummyChange = {
	MaxHp: number?,
	Hp: number?,
	Shield: number?,
	Atk: number?,
	Spd: number?,
	Effects: { Effect }?,
}

local function takeEvents(state: State): { { [string]: any } }
	local list = state.events
	state.events = {}
	return list
end

local function effectsByType(list: { Effect }): { [string]: { Effect } }
	local byType: { [string]: { Effect } } = {}
	for _, effect in list do
		byType[effect.Type] = byType[effect.Type] or {}
		table.insert(byType[effect.Type], effect)
	end
	return byType
end

-- Ícones fixos do coco (redução e espinhos), como no começo da luta (startBattle)
local function dummyStatuses(state: State, unit: Unit)
	emit(state, { T = "Expire", U = unit.Key, Status = "Armor" })
	emit(state, { T = "Expire", U = unit.Key, Status = "ThornsFixed" })
	local kept, thorns = 1, 0
	for _, effect in effects(unit, "DamageReduction") do
		if (effect.Chance or 1) >= 1 then
			kept *= 1 - (effect.Percent or 0)
		end
	end
	for _, effect in effects(unit, "Reflect") do
		thorns += effect.Percent or 0
	end
	if 1 - kept > 0 then
		local event = { T = "Status", U = unit.Key, Target = unit.Key, Status = "Armor", Pct = 1 - kept }
		event.Turns, event.Quiet = 0, true
		emit(state, event)
	end
	if thorns > 0 then
		local event = { T = "Status", U = unit.Key, Target = unit.Key, Status = "ThornsFixed", Pct = thorns }
		event.Turns, event.Quiet = 0, true
		emit(state, event)
	end
end

-- O coco nunca joga (13/12/2026, pedido do usuário): a cada rodada do seu time (um turno por brainrot de pé) o
-- atordoamento e os enfraquecimentos que ele levou descontam um turno, em silêncio (senão ficavam para sempre)
local function idleDummy(session: Training)
	local state, dummy = session.state, session.dummy
	session.idleBeats = (session.idleBeats or 0) + 1
	if (session.idleBeats :: number) < math.max(1, aliveCount(state, "A")) then
		return
	end
	session.idleBeats = 0
	if dummy.Stun > 0 then
		dummy.Stun -= 1
		if dummy.Stun == 0 then
			dummy.Vulnerable = 0
			(dummy :: any).Iced = nil
			emit(state, { T = "Expire", U = dummy.Key, Status = "Stun" })
		end
	end
	endTurn(state, dummy)
end

-- O coco não quebra o escudo da Casca de Coco (Burbaloni do seu time): sai sozinho depois de SHELL_HOLDS turnos
-- dentro (senão ficava no coco para sempre)
local TRAINING_SHELL_HOLDS = 2

-- Um turno no treino: o turno + a saída do coco + o turno parado do coco de treino
local function trainingTurn(session: Training, unit: Unit)
	local state = session.state
	local holder = unit :: any
	local shell = holder.Shell
	takeTurn(state, unit)
	if unit.Side ~= "A" then
		return
	end
	if shell and holder.Shell == shell then
		shell.TrainingHolds = (shell.TrainingHolds or 0) + 1
		if shell.TrainingHolds >= TRAINING_SHELL_HOLDS and unit.Alive then
			shellLeave(state, unit)
		end
	end
	idleDummy(session)
end

-- Nunca é a vez do coco (13/12/2026, pedido do usuário: o coco nunca joga, nem com Dano)
local function dummyClock(_state: State, dummy: Unit)
	dummy.Next = math.huge
end

function BattleEngine.openTraining(
	team: { UnitSpec },
	dummySpec: UnitSpec & { Shield: number? },
	dummyEffects: { Effect }
): (Training, { { [string]: any } })
	local state: State = {
		rng = Random.new(),
		units = {},
		sides = { A = {}, B = {} },
		events = {},
		turns = 0,
		tieSide = nil,
	}
	local units = {}
	local function describe(unit: Unit, spec: UnitSpec): { [string]: any }
		return {
			Side = unit.Side,
			Pos = unit.Pos,
			Species = spec.Species,
			Passive = unit.PassiveId,
			PassiveName = unit.PassiveName,
			Level = spec.Level,
			Stars = spec.Stars,
			Mutation = spec.Mutation,
			MaxHp = unit.MaxHp,
			Hp = unit.Hp,
			Atk = unit.Atk,
			Spd = unit.Spd,
			Scale = spec.Scale or 1,
			Size = spec.Size,
			Artifacts = spec.Artifacts,
			BossName = spec.BossName,
		}
	end
	for pos, spec in team do
		local unit = makeUnit(spec, "A", pos)
		table.insert(state.sides.A, unit)
		units[unit.Key] = describe(unit, spec)
	end
	local dummy = makeUnit(dummySpec, "B", 1);
	(dummy :: any).Immortal = true
	dummy.Effects = effectsByType(dummyEffects)
	dummy.PassiveId, dummy.PassiveName = "", ""
	dummy.Shield = math.max(0, round(dummySpec.Shield or 0))
	table.insert(state.sides.B, dummy)
	local dummyInfo = describe(dummy, dummySpec)
	dummyInfo.Training = true
	dummyInfo.Stars = 0
	dummyInfo.Artifacts = nil -- os quadrados do coco são da tela do treino
	units[dummy.Key] = dummyInfo
	for _, side in { "A", "B" } do
		for _, unit in state.sides[side] do
			table.insert(state.units, unit)
		end
	end
	if dummy.Shield > 0 then
		emit(state, { T = "Shield", U = dummy.Key, Amount = dummy.Shield })
	end
	startBattle(state)
	dummy.Next = math.huge
	return { state = state, units = units, dummy = dummy }, takeEvents(state)
end

function BattleEngine.trainingTeamUp(session: Training): boolean
	return sideAlive(session.state, "A")
end

function BattleEngine.trainingStep(session: Training, key: string?): { { [string]: any } }
	local state = session.state
	if not sideAlive(state, "A") then
		return takeEvents(state)
	end
	local unit: Unit? = nil
	if key then
		for _, fighter in state.sides.A do
			if fighter.Key == key and fighter.Alive then
				unit = fighter
			end
		end
		if unit then
			-- Age agora: a hora do turno é a de agora (o próximo dele conta daqui)
			unit.Next = state.clock or 0
		end
	else
		unit = pickNext(state)
	end
	if unit then
		state.basicOnly = if key then unit else nil
		trainingTurn(session, unit)
		state.basicOnly = nil
	end
	dummyClock(state, session.dummy)
	return takeEvents(state)
end

-- Formação mudada arrastando (16/12/2026, pedido do usuário): chaves na ordem nova; quem não veio (caído) vai para o fim
function BattleEngine.trainingOrder(session: Training, keys: { string })
	local side = session.state.sides.A
	local order: { Unit } = {}
	for _, key in keys do
		for _, unit in side do
			if unit.Key == key and not table.find(order, unit) then
				table.insert(order, unit)
			end
		end
	end
	for _, unit in side do
		if not table.find(order, unit) then
			table.insert(order, unit)
		end
	end
	for pos, unit in order do
		unit.Pos = pos
		side[pos] = unit
	end
end

-- Varinha do treino (13/12/2026, pedido do usuário): o brainrot usa a habilidade AGORA, e o coco nunca joga. Só a
-- habilidade da espécie (efeito sem Name, que é de artefato, e sem Silent, que é da árvore de skills):
--   Cargas (ChargeRules: Glorbo, Bolha, Pirueta, Casca de Coco, Nadadeiras, "a cada N ataques") = cargas cheias e o turno
--   Padrão só no começo (Dossiê do Spioniro) = o próximo ataque volta a ser o 1º
--   Reagir a um golpe (esquiva, revide, espinhos, redução, guarda do 1º golpe, Raízes, escudo que explode, Sete Vidas) =
--     conta como se ele tivesse apanhado: um golpe "fantasma" de `hitShare` da Vida máxima dele, sem o coco jogar (Ghost
--     no evento: a tela não mexe o coco, só desenha a pancada nele); Sete Vidas = golpe que derruba
--   Sem Sinal = turno extra agora · De início (Arrancada, Gravidade, Napalm) = sai de novo, sem gastar o turno
--   Cura de quem está ferido (Água de Coco, Gravidade Zero, Nadadeiras) com todos cheios = golpe fantasma antes
--   O resto (chance de crítico, atordoar, queimar, enfraquecer, ataque extra; ou de todo turno) = o turno com as chances 100%
--   O coco perde antes o atordoamento e os enfraquecimentos que esse brainrot pôs nele (freshFoe)
local REACT_KINDS =
	{ "FirstHitGuard", "FirstDodge", "DodgeRiposte", "Dodge", "Reflect", "DamageReduction", "RetaliateDebuff" }
local FORCE_KINDS = { "Crit", "Stun", "Burn", "Debuff", "ExtraAttack", "Dodge", "DamageReduction", "Trap" }

local function ownOf(unit: Unit, kind: string): { any }
	local list = {}
	for _, effect in effects(unit, kind) do
		if (effect :: any).Name == nil and not (effect :: any).Silent then
			table.insert(list, effect)
		end
	end
	return list
end

-- Chances das habilidades da espécie em 100% até o `restore` (troca no lugar, na mesma lista: o coco da Casca põe
-- efeitos nela no meio do turno)
local function forceChances(unit: Unit): () -> ()
	local swaps: { { list: { Effect }, index: number, from: Effect, to: Effect } } = {}
	for _, kind in FORCE_KINDS do
		local list = unit.Effects[kind]
		if not list then
			continue
		end
		local critTotal = CombatConfig.BaseCritChance
		if kind == "Crit" then
			for _, effect in list do
				critTotal += effect.Chance or 0
			end
		end
		for index, effect in list do
			local extra = effect :: any
			if extra.Name ~= nil or extra.Silent or extra.AtStart or extra.Every or effect.Chance == nil then
				continue
			end
			local chance = if kind == "Crit" then effect.Chance + math.max(0, 1 - critTotal) else 1
			if chance > (effect.Chance or 0) then
				local copy = table.clone(effect :: any)
				copy.Chance = chance
				list[index] = copy
				table.insert(swaps, { list = list, index = index, from = effect, to = copy })
			end
		end
	end
	return function()
		for _, swap in swaps do
			if swap.list[swap.index] == swap.to then
				swap.list[swap.index] = swap.from
			end
		end
	end
end

-- Golpe fantasma (conta como se ele tivesse apanhado): o golpe do coco com Ataque `atk` só nele, sem turno do coco
-- (o coco nunca joga) e com Ghost nos eventos do golpe (a tela não mexe o coco)
local function ghostHit(state: State, dummy: Unit, target: Unit, atk: number, options: StrikeOptions)
	local savedAtk, savedTarget, savedStamp = dummy.Atk, state.targetOf, state.stamp
	dummy.Atk = math.max(1, atk)
	state.targetOf = function()
		return if target.Alive then target else nil
	end
	state.stamp = function(event)
		if event.U == dummy.Key and event.Target == target.Key then
			event.Ghost = true
		end
		return if savedStamp then savedStamp(event) else nil
	end
	strike(state, dummy, target, "Attack", 1, options)
	state.targetOf, state.stamp = savedTarget, savedStamp
	dummy.Atk = savedAtk
end

-- O que a varinha faz com este brainrot
local function skillPlan(unit: Unit): string
	if chargeInfo(unit) then
		return "Charge"
	end
	local pattern = ownOf(unit, "AttackPattern")[1] :: any
	if pattern and not pattern.Repeat and typeof(pattern.Pattern) == "table" then
		return "Opening"
	end
	if ownOf(unit, "Revive")[1] then
		return "Revive"
	end
	for _, effect in ownOf(unit, "Shield") do
		if ((effect :: any).BreakHpDamage or 0) > 0 then
			return "Shield"
		end
	end
	for _, kind in REACT_KINDS do
		if ownOf(unit, kind)[1] then
			return "Struck"
		end
	end
	if ownOf(unit, "LowHpRush")[1] then
		return "Rush"
	end
	if ownOf(unit, "OpeningSnipe")[1] then
		return "Cast"
	end
	for _, kind in { "Initiative", "Debuff" } do
		for _, effect in ownOf(unit, kind) do
			if (effect :: any).AtStart then
				return "Cast"
			end
		end
	end
	return "Turn"
end

-- Cargas cheias agora (a tela acende as bolinhas antes do turno)
local function fillCharges(state: State, unit: Unit)
	local info = chargeInfo(unit) :: ChargeRules.Info
	local holder = unit :: any
	if info.Kind == "Hit" then
		holder.HitCharges = info.Need
	elseif info.Kind == "Hurt" then
		for _, effect in effects(unit, "HurtCharge") do
			local multiplier = effect.Multiplier or 1
			if multiplier > (holder.Charged or 1) then
				holder.Charged = multiplier
				emit(state, { T = "Charge", U = unit.Key, Mult = multiplier, Passive = unit.PassiveName })
			end
		end
	elseif info.Kind == "Shell" then
		if not holder.Shell then
			holder.ShellCount = info.Need
		end
	elseif info.Kind == "Dealt" then
		holder.DealtCount = (info.Every or 1) - 1
	elseif info.Kind == "Period" then
		unit.Attacks = (info.Phase or 1) - 1
	end
	syncCharge(state, unit)
end

-- Habilidades "de início" de novo, agora (sem turno)
local function castStart(state: State, unit: Unit)
	for _, effect in ownOf(unit, "Initiative") do
		if (effect :: any).AtStart then
			startInitiative(state, unit, effect)
		end
	end
	for _, effect in ownOf(unit, "Debuff") do
		if (effect :: any).AtStart then
			for _, foe in state.sides[other(unit.Side)] do
				if foe.Alive then
					applyDebuff(state, unit, foe, effect)
				end
			end
			emit(state, {
				T = "Debuff",
				U = unit.Key,
				Targets = "All",
				Stat = effect.Stat,
				Pct = effect.Percent,
				Turns = debuffTurns(effect),
				Passive = unit.PassiveName,
			})
		end
	end
	for _, effect in ownOf(unit, "OpeningSnipe") do
		local target = if unit.Alive and unit.Hp > 0 then weakestFoe(state, unit) else nil
		if target then
			strike(state, unit, target, "Extra", 1, {
				Multiplier = effect.Multiplier or 1,
				Passive = unit.PassiveName,
				Fx = (effect :: any).Fx,
			})
		end
	end
end

-- Antes da varinha: o coco perde o atordoamento e os enfraquecimentos que ESTE brainrot pôs nele (atordoado não leva
-- outro atordoamento e enfraquecimento igual não renova: a habilidade não apareceria de novo)
local function freshFoe(state: State, unit: Unit, foe: Unit)
	if foe.Stun > 0 or foe.StunImmune then
		local had = foe.Stun > 0
		foe.Stun, foe.StunImmune, foe.Vulnerable = 0, false, 0
		(foe :: any).Iced = nil
		if had then
			emit(state, { T = "Expire", U = foe.Key, Status = "Stun" })
		end
	end
	local prefix = `{unit.PassiveId}:`
	local expired = {}
	for key, debuff in foe.Debuffs do
		if string.sub(key, 1, #prefix) == prefix then
			foe.Debuffs[key] = nil
			expired[debuff.Stat] = true
		end
	end
	if expired.Spd then
		emitSlows(state, foe)
	end
	for _, stat in { "Atk", "Spd" } do
		if expired[stat] and not hasDebuff(foe, stat) then
			emit(state, { T = "Expire", U = foe.Key, Status = STATUS_OF_STAT[stat] })
		end
	end
end

-- Cura que só aparece com alguém ferido (Água de Coco, Gravidade Zero, Nadadeiras): golpe fantasma antes em quem ela
-- curaria
local function healTarget(state: State, unit: Unit): Unit?
	local info = chargeInfo(unit)
	local selfHeal = ownOf(unit, "HealPerTurn")[1] ~= nil or (info ~= nil and info.Kind == "Dealt")
	if selfHeal and unit.Hp >= unit.MaxHp then
		return unit
	end
	if ownOf(unit, "TurnHealAlly")[1] then
		local candidate: Unit? = nil
		for _, ally in state.sides[unit.Side] do
			if ally ~= unit and not ally.Dummy and ally.Alive and ally.Hp > 0 then
				if ally.Hp < ally.MaxHp then
					return nil -- já tem alguém para curar
				end
				candidate = candidate or ally
			end
		end
		return candidate
	end
	return nil
end

function BattleEngine.trainingSkill(session: Training, key: string, hitShare: number): { { [string]: any } }
	local state, dummy = session.state, session.dummy
	local unit: Unit? = nil
	for _, fighter in state.sides.A do
		if fighter.Key == key and fighter.Alive and fighter.Hp > 0 then
			unit = fighter
		end
	end
	if not unit or not sideAlive(state, "A") then
		return takeEvents(state)
	end
	local holder = unit :: any
	local plan = skillPlan(unit)
	freshFoe(state, unit, dummy)
	local restore = forceChances(unit)
	if plan == "Struck" or plan == "Shield" or plan == "Revive" then
		local atk = unit.MaxHp * hitShare
		local options: StrikeOptions = { Multiplier = 1, Basic = true }
		if plan == "Struck" then
			-- Prontas de novo: guarda do 1º golpe (Blueberrini), esquiva garantida e revides (Cappuccino)
			if holder.FirstHitTaken and effects(unit, "FirstHitGuard")[1] then
				holder.FirstHitTaken = nil
				for _, effect in effects(unit, "FirstHitGuard") do
					emit(state, {
						T = "Status",
						U = unit.Key,
						Target = unit.Key,
						Status = "DamageReduction",
						Pct = effect.Percent or 0,
						Turns = 0,
						Quiet = true,
					})
				end
			end
			holder.FirstDodgeSpent = nil
			holder.RipostesUsed = 0
		elseif plan == "Shield" then
			-- Músculo de Frappé: o escudo volta (se já estourou) e o golpe estoura ele (o escudo segura o golpe inteiro:
			-- só estoura, a Vida fica)
			if unit.Shield <= 0 then
				for _, effect in ownOf(unit, "Shield") do
					addShield(state, unit, effect)
				end
			end
			atk = unit.Shield * 15 + 10
		else
			-- Sete Vidas: golpe que derruba (dano verdadeiro, sem esquiva) e a vida extra volta a valer
			holder.ReviveUses = nil
			atk = unit.MaxHp * 3 + 10
			options.True = true
		end
		local stash: { [string]: { Effect }? } = {}
		if plan == "Revive" then
			for _, kind in { "FirstDodge", "OpeningDodge", "Dodge" } do
				stash[kind] = unit.Effects[kind]
				unit.Effects[kind] = nil
			end
		end
		ghostHit(state, dummy, unit, atk, options)
		for kind, list in stash do
			unit.Effects[kind] = list
		end
	elseif plan == "Cast" then
		castStart(state, unit)
	else
		local wounded = healTarget(state, unit)
		if wounded then
			ghostHit(state, dummy, wounded, wounded.MaxHp * hitShare, { Multiplier = 1, Basic = true })
		end
		if plan == "Charge" then
			fillCharges(state, unit)
		elseif plan == "Opening" then
			local pattern = (ownOf(unit, "AttackPattern")[1] :: any).Pattern
			for index, step in pattern do
				if next(step) ~= nil then
					unit.Attacks = index - 1
					break
				end
			end
		elseif plan == "Rush" then
			emit(state, { T = "Rush", U = unit.Key, Passive = unit.PassiveName })
		end
		unit.Next = state.clock or 0
		trainingTurn(session, unit)
	end
	restore()
	dummyClock(state, dummy)
	return takeEvents(state)
end

-- Coração embaixo do brainrot no treino (14/12/2026, pedido do usuário): Vida cheia na hora, sem passar pelo corta-cura
function BattleEngine.trainingHeal(session: Training, key: string): { { [string]: any } }
	local state = session.state
	for _, unit in state.sides.A do
		if unit.Key == key and unit.Alive and unit.Hp > 0 and unit.Hp < unit.MaxHp then
			local amount = unit.MaxHp - unit.Hp
			unit.Hp = unit.MaxHp
			emit(state, { T = "Heal", U = unit.Key, Amount = amount, Hp = unit.Hp, Artifact = true })
		end
	end
	return takeEvents(state)
end

function BattleEngine.trainingDummy(session: Training, change: DummyChange): { { [string]: any } }
	local state, dummy = session.state, session.dummy
	if change.MaxHp then
		dummy.MaxHp = math.max(1, round(change.MaxHp))
	end
	if change.Hp then
		dummy.Hp = math.clamp(change.Hp, BattleEngine.ImmortalFloor, dummy.MaxHp)
	end
	dummy.Hp = math.clamp(dummy.Hp, BattleEngine.ImmortalFloor, dummy.MaxHp)
	if change.Shield then
		dummy.Shield = math.max(0, round(change.Shield))
	end
	if change.Atk then
		dummy.Atk = math.max(0, round(change.Atk))
	end
	if change.Spd then
		dummy.Spd = math.max(1, round(change.Spd))
	end
	if change.Effects then
		dummy.Effects = effectsByType(change.Effects)
		dummyStatuses(state, dummy)
	end
	dummyClock(state, dummy)
	emit(state, {
		T = "TrainDummy",
		U = dummy.Key,
		Hp = dummy.Hp,
		MaxHp = dummy.MaxHp,
		Shield = dummy.Shield,
		Atk = dummy.Atk,
		Spd = dummy.Spd,
	})
	return takeEvents(state)
end

-- Peças do motor para a Arena de 4 times (Server/Combat/ArenaEngine): as mesmas regras de golpe, com os ganchos do
-- estado no lugar da fila inimiga
BattleEngine.Core = {
	makeUnit = makeUnit,
	startBattle = startBattle,
	takeTurn = takeTurn,
	speedOf = speedOf,
	emit = emit,
	roundTo = roundTo,
}

return BattleEngine
]=]
SOURCES["src/server/Events/BrawlSkills.luau"] = [=[
--[[
	BrawlSkills — as habilidades (passivas de SpeciesConfig) valendo na briga do Coliseu, em tempo real.

	As mesmas regras da luta por turnos (Combat/BattleEngine), com "1 turno" = BrawlConfig.Skills.TurnSeconds.
	A Vida de briga vem do papel, então porcentagens de Vida usam a Vida de briga e os multiplicadores
	valem sobre o dano do papel. Só regras: quem desenha e guarda é o BrawlService, que passa o "ctx":

		ctx.rng                          → Random
		ctx.enemiesNear(unit, raio)      → brainrots inimigos de pé até esse raio
		ctx.allies(unit)                 → o time dele (inclusive ele)
		ctx.emit(unit, nome, fx?, golpe?) → avisa os clientes (nome da habilidade, efeito especial)
		ctx.changed(unit)                → a Vida mudou (guardar)
		ctx.onKo(quemBateu?, alvo)       → nocauteado
		ctx.onRevive(unit)               → usou a Revive (só uma vez até curar no terreno)

	Tipos: AttackPattern, AttackStacking, Burn, Crit, DamageReduction, Debuff, Dodge, ExtraAttack,
	HealPerTurn, Initiative, Lifesteal, Reflect, Revive, Shield, Stun, TeamHeal, TeamShield, TeamShieldEvery.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ComboTiming = require(Shared.Brainrot.ComboTiming)
local BattleFxConfig = require(Shared.Config.BattleFxConfig)
local ArtifactConfig = require(Shared.Config.ArtifactConfig)
local BrawlConfig = require(Shared.Config.BrawlConfig)
local CombatConfig = require(Shared.Config.CombatConfig)
local SpeciesConfig = require(Shared.Config.SpeciesConfig)
local PassivePower = require(Shared.Brainrot.PassivePower)

local SKILLS = BrawlConfig.Skills

local BrawlSkills = {}

-- Relógio das habilidades: o de verdade, ou o de mentira da Piñata simulada (Events/PinataSim, 15/12/2026)
local Time = { clock = os.clock, delay = task.delay :: any }

-- Roda fn com outro relógio (fn não pode esperar nada: a briga de verdade usa o mesmo módulo)
function BrawlSkills.withClock(clock: () -> number, delay: (number, () -> ()) -> (), fn: () -> ())
	local realClock, realDelay = Time.clock, Time.delay
	Time.clock, Time.delay = clock, delay
	local ok, err = pcall(fn)
	Time.clock, Time.delay = realClock, realDelay
	if not ok then
		error(err, 0)
	end
end

-- Aviso de habilidade (ctx.emit) que também marca a animação longa dela: o próximo golpe espera ela acabar
-- (skillCooldown; 18/12/2026, pedido do usuário: o Tralalero mordia enquanto surfava)
local function emit(ctx: any, unit: any, name: string, fx: string?, ...: any)
	local seconds = CombatConfig.skillSeconds(fx, 1 / BrawlSkills.attackInterval(unit, Time.clock()))
	if seconds and seconds > 0 then
		unit.SkillLock = math.max(unit.SkillLock or 0, seconds)
	end
	ctx.emit(unit, name, fx, ...)
end

-- Espera do próximo golpe com a animação longa marcada neste turno (emit)
local function skillCooldown(unit: any, cooldown: number): number
	local lock = unit.SkillLock
	unit.SkillLock = nil
	return if lock then math.max(cooldown, lock) else cooldown
end

-- Za Warudo sai neste ataque? Com First (Lirilì; 13/11/2026, pedido do usuário): no 1º ataque e depois a cada Every
-- (1º, 5º, 9º... com Every 4); sem First: no Every-ésimo (4º, 8º...). Os golpes da própria habilidade não contam
local function timeStopFires(effect: any, attacks: number): boolean
	local every = effect.Every or 0
	if every <= 0 or attacks <= 0 then
		return false
	end
	return if effect.First then (attacks - 1) % every == 0 else attacks % every == 0
end

local function effects(unit: any, kind: string): { any }
	return unit.Effects[kind] or {}
end

local function roll(ctx: any, chance: number?): boolean
	return ctx.rng:NextNumber() < (chance or 1)
end

local function debuffFactor(unit: any, stat: string, now: number): number
	-- Lentidão (17/11/2026, igual ao BattleEngine): só a mais forte vale; as outras esperam o tempo delas
	local factor, strongest = 1, 0
	for _, debuff in unit.Debuffs do
		if debuff.Stat == stat and debuff.Until > now then
			if stat == "Spd" then
				strongest = math.max(strongest, debuff.Percent)
			else
				factor *= 1 - debuff.Percent
			end
		end
	end
	return math.max(SKILLS.MinStatFactor, factor * (1 - strongest))
end

-- Monta os campos das habilidades em um brainrot da briga (passiveId = id da espécie dona da passiva)
-- stars = estrelas do brainrot: a passiva cresce com elas (PassivePower, 13/11/2026)
function BrawlSkills.attach(
	unit: any,
	passiveId: string,
	revivesUsed: number,
	artifactEffects: { any }?,
	stars: number?
)
	local species = SpeciesConfig.get(passiveId)
	local passive = species and species.Passive
	local grouped: { [string]: { any } } = {}
	for _, effect in if species then PassivePower.effects(species, stars) else {} do
		grouped[effect.Type] = grouped[effect.Type] or {}
		table.insert(grouped[effect.Type], effect)
	end
	for _, effect in artifactEffects or {} do
		grouped[effect.Type] = grouped[effect.Type] or {}
		table.insert(grouped[effect.Type], effect)
	end
	unit.PassiveId = passiveId
	unit.PassiveName = if passive then passive.Name else ""
	unit.PassiveFx = passive and passive.Fx
	unit.Effects = grouped
	unit.Attacks = unit.Attacks or 0
	unit.Fury = unit.Fury or 0
	unit.Shield = unit.Shield or 0
	unit.PendingBonus = unit.PendingBonus or 0
	unit.StunUntil = unit.StunUntil or 0
	unit.StunImmuneUntil = unit.StunImmuneUntil or 0
	unit.Vulnerable = unit.Vulnerable or 0
	unit.Debuffs = unit.Debuffs or {}
	unit.Queue = unit.Queue or {}
	unit.Revives = revivesUsed
	unit.InitiativeHits = unit.InitiativeHits or 0
	unit.HealTimer = unit.HealTimer or 0
	unit.BurnUntil = unit.BurnUntil or 0
	unit.BurnPercent = unit.BurnPercent or 0
	unit.BurnTimer = unit.BurnTimer or 0
end

-- Velocidade para andar e bater
-- Segundos até o próximo ataque: a mesma reta da Arena pela Velocidade do brainrot (unit.Spd, posto pelo
-- BrawlService) × lentidão/SpdUp (13/11/2026, pedido do usuário; antes era o Interval do papel ÷ esses efeitos)
function BrawlSkills.attackInterval(unit: any, now: number): number
	return CombatConfig.attackInterval(
		(unit.Spd or CombatConfig.RealtimeAttack.Low.Spd) * BrawlSkills.speedFactor(unit, now)
	)
end

function BrawlSkills.speedFactor(unit: any, now: number): number
	local bonus = 0
	if unit.InitiativeHits > 0 then
		local initiative = effects(unit, "Initiative")[1]
		bonus = if initiative then initiative.SpeedBonus or 0 else 0
	end
	return debuffFactor(unit, "Spd", now) * (1 + bonus)
end

-- Ícones de status do brainrot na briga (16/11/2026; ids do StatusConfig, iguais aos da luta por turnos). Turns = turnos
-- de briga que faltam (TurnSeconds cada), 0 = sem fim
function BrawlSkills.statusOf(unit: any, now: number): { { Id: string, Percent: number, Turns: number } }
	local list = {}
	local function add(id: string, percent: number, untilTime: number?, inactive: boolean?)
		local turns = if untilTime then math.max(1, math.ceil((untilTime - now) / SKILLS.TurnSeconds)) else 0
		table.insert(
			list,
			{ Id = id, Percent = math.floor(percent * 100 + 0.5) / 100, Turns = turns, Inactive = inactive }
		)
	end
	if (unit.Fury or 0) > 0 then
		add("AtkUp", unit.Fury)
	end
	if (unit.InitiativeHits or 0) > 0 then
		local initiative = effects(unit, "Initiative")[1]
		if initiative and (initiative.SpeedBonus or 0) > 0 then
			add("SpdUp", initiative.SpeedBonus)
		end
	end
	if (unit.StunUntil or 0) > now then
		add("Stun", 0, unit.StunUntil)
	end
	if (unit.BurnUntil or 0) > now then
		add("Burn", unit.BurnPercent or 0, unit.BurnUntil)
	end
	local worst: { [string]: any } = {}
	for _, debuff in unit.Debuffs or {} do
		if debuff.Until > now and (not worst[debuff.Stat] or debuff.Percent > worst[debuff.Stat].Percent) then
			worst[debuff.Stat] = debuff
		end
	end
	if worst.Atk then
		add("AtkDown", worst.Atk.Percent, worst.Atk.Until)
	end
	-- Lentidão (17/11/2026): um ícone por fonte; só a mais forte vale, as outras apagadas esperando
	local slows = {}
	for _, debuff in unit.Debuffs or {} do
		if debuff.Stat == "Spd" and debuff.Until > now then
			table.insert(slows, debuff)
		end
	end
	table.sort(slows, function(a, b)
		return a.Percent > b.Percent
	end)
	for index, debuff in slows do
		add("SpdDown", debuff.Percent, debuff.Until, index > 1 or nil)
	end
	return list
end

function BrawlSkills.isStunned(unit: any, now: number): boolean
	return unit.StunUntil > now
end

function BrawlSkills.isBurning(unit: any, now: number): boolean
	return unit.BurnUntil > now
end

local function heal(ctx: any, unit: any, amount: number)
	if unit.Ko or amount <= 0 or unit.Hp >= unit.MaxHp then
		return
	end
	-- Fragrância de Luana (HealCut, 14/12/2026): cura cortada até HealCutUntil
	if (unit.HealCutUntil or 0) > Time.clock() then
		amount *= 1 - (unit.HealCut or 0)
	end
	unit.Hp = math.min(unit.MaxHp, unit.Hp + amount)
	ctx.changed(unit)
end

-- Maçã (artefato): conta os golpes que acertaram, dados ou levados; a cada Every, cura Percent da Vida máxima
-- Com Dealt (Trulimero, 14/11/2026): só os golpes que ELE deu contam. dealt = este golpe foi dele
local function countHit(ctx: any, unit: any, dealt: boolean)
	local list = effects(unit, "HealEveryHits")
	if #list == 0 then
		return
	end
	unit.HitCount = (unit.HitCount or 0) + 1
	if dealt then
		unit.DealtCount = (unit.DealtCount or 0) + 1
	end
	for _, effect in list do
		local count = if effect.Dealt then (if dealt then unit.DealtCount else 0) else unit.HitCount
		if (effect.Every or 0) > 0 and count > 0 and count % effect.Every == 0 and not unit.Ko then
			heal(ctx, unit, (effect.Percent or 0) * unit.MaxHp)
			emit(ctx, unit, effect.Name or unit.PassiveName, if effect.Name then "ArtifactHeal" else "Heal")
		end
	end
end

-- Tira Vida (o escudo absorve antes); cuida da Revive e do nocaute. Roubo de vida de quem causou vale em TODO dano
-- (14/11/2026, pedido do usuário): golpe, Jakalopita, Julgamento, espinhos, escudo que explode e queimadura
-- Penetração (Chamas de Goes, efeito Pierce; 15/11/2026), igual ao motor: soma do campo de quem bate, até 100%
local function pierceOf(unit: any, field: string): number
	local total = 0
	for _, effect in effects(unit, "Pierce") do
		total += effect[field] or 0
	end
	return math.min(1, total)
end

-- Fração do dano que passa pela redução que vale sempre (DamageReduction de Chance 1), teto de 90%: espinhos e
-- queimadura (11/12/2026, pedido do usuário: queimadura não é dano verdadeiro, igual ao BattleEngine)
local function steadyKept(unit: any): number
	local kept = 1
	for _, guard in effects(unit, "DamageReduction") do
		if (guard.Chance or 1) >= 1 then
			kept *= 1 - (guard.Percent or 0)
		end
	end
	return math.max(1 - CombatConfig.MaxDamageReduction, kept)
end

-- indirect = espinhos, escudo quebrado, queimadura: não carregam a Pirueta (13/12/2026, pedido do usuário)
local function damage(ctx: any, source: any?, target: any, amount: number, indirect: boolean?)
	if source and source ~= target and not source.Ko and amount > 0 then
		for _, effect in effects(source, "Lifesteal") do
			heal(ctx, source, (effect.Percent or 0) * amount)
		end
	end
	-- Escudo (07/11/2026): com qualquer escudo, o golpe inteiro bate só nele (o que sobra se perde)
	-- Penetração de escudo de quem bateu (Chamas de Goes, 16/11/2026, pedido do usuário): esta fração do golpe vai
	-- direto na Vida, o resto bate no escudo (40% = 40% na Vida e 60% no escudo)
	local absorbed = if target.Shield > 0 then amount else 0
	if absorbed > 0 then
		local pierce = if source and source ~= target then pierceOf(source, "ShieldPierce") else 0
		absorbed = amount * (1 - pierce)
		target.Shield = math.max(0, target.Shield - absorbed)
	end
	target.Hp -= amount - absorbed
	-- Fragrância de Luana (HealCut): dano direto de quem tem corta a cura do alvo por Turns × TurnSeconds
	if source and source ~= target and not indirect then
		-- do mesmo brainrot somam (até 100%); de outro, fica a maior e o tempo renova
		local percent, turns = 0, 0
		for _, effect in effects(source, "HealCut") do
			percent += effect.Percent or 0
			turns = math.max(turns, math.max(1, effect.Turns or 1))
		end
		if percent > 0 then
			local active = (target.HealCutUntil or 0) > Time.clock()
			target.HealCut = math.max(math.min(1, percent), if active then target.HealCut or 0 else 0)
			target.HealCutUntil = Time.clock() + turns * SKILLS.TurnSeconds
		end
	end
	if target.Hp <= 0 then
		local revive = effects(target, "Revive")[1]
		if revive and target.Revives < (revive.Uses or 1) then
			target.Revives += 1
			target.Hp = math.max(1, (revive.Percent or 0) * target.MaxHp)
			target.BurnUntil = 0
			target.StunUntil = 0
			table.clear(target.Debuffs)
			target.Vulnerable = 0
			target.Fury += revive.Fury or 0
			ctx.onRevive(target)
			emit(ctx, target, target.PassiveName)
		else
			target.Hp = 0
			target.Ko = true
			target.Queue = {}
			ctx.onKo(source, target)
		end
	end
	ctx.changed(target)
	if target.Ko or target.Hp <= 0 then
		return
	end
	-- Levou dano e está de pé (13/11/2026, igual ao motor, BattleEngine onHurt):
	--   HurtCharge (Pirueta): o próximo ataque dá Multiplier o dano
	--   LowHpRush (Sem Sinal): a Vida caiu abaixo de uma marca (Thresholds) → o tempo do ataque recomeça do zero
	for _, effect in if indirect then {} else effects(target, "HurtCharge") do
		local multiplier = effect.Multiplier or 1
		if multiplier > (target.Charged or 1) then
			target.Charged = multiplier
		end
	end
	for _, effect in effects(target, "LowHpRush") do
		target.RushCrossed = target.RushCrossed or {}
		-- Na briga a Vida fica guardada entre as entradas: marca que a Vida voltou a passar (cura) fica pronta de novo
		if PassivePower.crossThresholds(effect, target.RushCrossed, target.Hp / target.MaxHp, true) then
			target.Cooldown = 0
			emit(ctx, target, target.PassiveName, target.PassiveFx)
		end
	end
end

local function tryStun(ctx: any, source: any, target: any, turns: number, now: number, vulnerable: number?)
	if target.StunImmuneUntil > now or target.Ko then
		return
	end
	target.Vulnerable = vulnerable or 0
	local seconds = turns * SKILLS.TurnSeconds
	target.StunUntil = now + seconds
	target.StunImmuneUntil = now + seconds + SKILLS.StunImmuneSeconds
	emit(ctx, source, source.PassiveName)
end

local function addDebuff(ctx: any, source: any, target: any, effect: any, now: number): boolean
	local key = `{source.PassiveId}:{effect.Stat or "Atk"}`
	-- Nada dura para sempre (12/11/2026, CombatConfig.MinDebuffTurns)
	local turns = math.max(CombatConfig.MinDebuffTurns, math.floor(tonumber(effect.Turns) or 0))
	local untilTime = now + turns * SKILLS.TurnSeconds
	local existing = target.Debuffs[key]
	if existing and existing.Until >= untilTime then
		return false
	end
	target.Debuffs[key] = { Stat = effect.Stat or "Atk", Percent = effect.Percent or 0, Until = untilTime }
	emit(ctx, source, source.PassiveName)
	return true
end

local function onHit(ctx: any, attacker: any, target: any, stunTurns: number?, now: number)
	if stunTurns and stunTurns > 0 then
		tryStun(ctx, attacker, target, stunTurns, now)
	end
	for _, effect in effects(attacker, "Stun") do
		if roll(ctx, effect.Chance) then
			tryStun(ctx, attacker, target, effect.Turns or 1, now, effect.Vulnerable)
		end
	end
	for _, effect in effects(attacker, "Burn") do
		if roll(ctx, effect.Chance) then
			target.BurnUntil = now + (effect.Turns or 1) * SKILLS.TurnSeconds
			target.BurnPercent = effect.Percent or 0
			target.BurnSource = attacker
			emit(ctx, attacker, attacker.PassiveName)
		end
	end
	for _, effect in effects(attacker, "Debuff") do
		if not effect.AtStart and roll(ctx, effect.Chance) then
			addDebuff(ctx, attacker, target, effect, now)
		end
	end
end

type StrikeOptions = {
	Multiplier: number?,
	ForcedCrit: number?,
	StunTurns: number?,
	Push: boolean?,
	NoReaction: boolean?, -- contra-ataque: não pode ser esquivado nem aplica efeitos
	Basic: boolean?, -- ataque básico (não é passo de habilidade): o que o RetaliateDebuff do alvo responde
	Wave: {}?, -- o mesmo golpe em área (todos os alvos dele): o Julgamento de Eyros sai em todos, com 33%
	-- Hora em que a ação começou (04/12/2026, pedido do usuário): as pancadas da mesma habilidade (3 do Tung, golpes do
	-- Za Warudo) contam UMA vez para a Casca de Coco e as cargas de quem leva; sem = a hora do golpe
	Action: number?,
}

local riposte: (any, any, any, number) -> ()

-- Velocidade das habilidades (19/11/2026, pedido do usuário): até 1 ataque/s = 1; acima disso as pancadas e as
-- animações aceleram na mesma proporção (2 ataques/s = 2x). O cliente recebe no BrawlSkill (BrawlController)
function BrawlSkills.animRate(unit: any, now: number): number
	return math.max(1, 1 / BrawlSkills.attackInterval(unit, now))
end

-- Velocidade da animação de um efeito: habilidade com animação longa (onda, NUKE, pneu...) no ritmo do
-- CombatConfig.SkillPace (18/12/2026, pedido do usuário); o resto pelo animRate
function BrawlSkills.paceFor(unit: any, fx: string?, now: number): number
	if CombatConfig.isPacedSkill(fx) then
		return CombatConfig.skillPace(1 / BrawlSkills.attackInterval(unit, now))
	end
	return BrawlSkills.animRate(unit, now)
end

-- Segundos depois do começo do golpe em que a pancada `hit` acerta. Pulo na Cabeça (Fx "HeadJump", Chimpanzini): cada
-- pulo cai a Seconds/Hops do anterior, e o dano sai quando ele TOCA o alvo, inclusive no 1º (13/11/2026: o 1º saía
-- quando o pulo começava); os outros, no ritmo das animações (ComboTiming)
local function hitDelay(unit: any, step: any?, hit: number): number
	-- Habilidade com animação longa: no ritmo dela (BrawlSkills.paceFor; 18/12/2026)
	local pace = BrawlSkills.paceFor(unit, step and step.Fx, Time.clock())
	if step and step.Fx == "HeadJump" then
		local jump = BattleFxConfig.HeadJump
		return hit * jump.Seconds / jump.Hops / pace
	end
	return ComboTiming.offset(unit.Species or "", hit) / pace
end

-- Casca de Coco: conta um golpe dado ou levado (definida perto do attack)
local shellCount: (any, any, number, any?, number?) -> ()

-- Cargas por golpe levado (HitCharge, Glorbo; 28/11/2026, igual ao BattleEngine): cada golpe levado dá uma carga, até
-- Need; com Need, o próximo ataque dele é o Step e gasta todas
-- Uma carga por ação de quem bateu (04/12/2026): as pancadas da mesma habilidade = 1, como no motor (uma por turno)
local function chargeHit(unit: any, attacker: any, action: number)
	local effect = effects(unit, "HitCharge")[1]
	if effect and not unit.Ko then
		if unit.ChargeBy == attacker and unit.ChargeAction == action then
			return
		end
		unit.ChargeBy, unit.ChargeAction = attacker, action
		unit.HitCharges = math.min((unit.HitCharges or 0) + 1, effect.Need or 3)
	end
end

local function chargedStep(unit: any): any?
	local effect = effects(unit, "HitCharge")[1]
	if not effect or (unit.HitCharges or 0) < (effect.Need or 3) then
		return nil
	end
	unit.HitCharges = 0
	return effect.Step or {}
end

-- Passo que bate pela Vida do dono (OwnHpDamage, THUMP do Morangofanto; 16/12/2026): vira multiplicador do golpe. Na
-- briga é só o dano: no Coliseu os brainrots não apanham (Piñata, Patapim), então as cargas dele não enchem lá
local function ownHpMultiplier(unit: any, step: any?): number
	local share = step and step.OwnHpDamage
	local role = BrawlConfig.Roles[unit.Role]
	return if share and role then share * unit.MaxHp / math.max(1, role.Damage) else 1
end

local function strike(ctx: any, attacker: any, target: any, now: number, options: StrikeOptions)
	if attacker.Ko or target.Ko then
		return
	end
	-- Enfraquecimento "de início da luta": vale do primeiro golpe em cada inimigo em diante
	for _, effect in effects(attacker, "Debuff") do
		if effect.AtStart then
			addDebuff(ctx, attacker, target, effect, now)
		end
	end
	if not options.NoReaction then
		-- Esquiva garantida do 1º golpe (Golpe Ninja): um crítico dele deixa pronta de novo (até Recharges vezes)
		if effects(target, "FirstDodge")[1] and not target.FirstDodgeSpent then
			target.FirstDodgeSpent = true
			emit(ctx, target, target.PassiveName, "Dodge")
			riposte(ctx, target, attacker, now)
			return
		end
		for _, dodge in effects(target, "Dodge") do
			if roll(ctx, dodge.Chance) then
				emit(ctx, target, target.PassiveName, "Dodge")
				if dodge.NextAttackBonus then
					target.PendingBonus = dodge.NextAttackBonus
				end
				if dodge.CounterPercent then
					strike(ctx, target, attacker, now, { Multiplier = dodge.CounterPercent, NoReaction = true })
				end
				riposte(ctx, target, attacker, now)
				return
			end
		end
	end

	local role = BrawlConfig.Roles[attacker.Role]
	local factor = math.clamp(
		(attacker.Power / math.max(1, target.Power)) ^ BrawlConfig.PowerExponent,
		BrawlConfig.PowerMin,
		BrawlConfig.PowerMax
	)
	-- Um sorteio só, chances somadas (20/11/2026, igual ao BattleEngine)
	local critChance, critMultiplier, critNamed = BrawlConfig.CritChance, BrawlConfig.CritMultiplier, false
	for _, effect in effects(attacker, "Crit") do
		critChance += effect.Chance or 0
		critMultiplier = math.max(critMultiplier, effect.Multiplier or BrawlConfig.CritMultiplier)
		critNamed = critNamed or (effect.Chance or 0) > 0
	end
	local crit, critByPassive = 1, false
	if critChance >= 1 or roll(ctx, critChance) then
		crit, critByPassive = critMultiplier, critNamed
	end
	if options.ForcedCrit and options.ForcedCrit > crit then
		crit, critByPassive = options.ForcedCrit, true
	end
	-- Chance acima de 100% vira dano crítico pela metade (11/12/2026, pedido do usuário)
	if crit > 1 then
		crit += CombatConfig.critOverflow(critChance)
	end
	for _, effect in effects(attacker, "Execute") do
		local multiplier = effect.Multiplier or 1
		if target.Hp <= (effect.Threshold or 0) * target.MaxHp and multiplier > crit then
			crit, critByPassive = multiplier, true
		end
	end
	if critByPassive then
		emit(ctx, attacker, attacker.PassiveName)
	end
	if crit > 1 then
		for _, effect in effects(attacker, "FirstDodge") do
			if
				attacker.FirstDodgeSpent
				and (effect.Recharges == nil or (attacker.FirstDodgeRecharges or 0) < effect.Recharges)
			then
				attacker.FirstDodgeSpent = false
				attacker.FirstDodgeRecharges = (attacker.FirstDodgeRecharges or 0) + 1
			end
		end
	end
	local reduction = 1
	for _, effect in effects(target, "DamageReduction") do
		if roll(ctx, effect.Chance) then
			reduction *= 1 - (effect.Percent or 0)
		end
	end
	-- Guarda do 1º golpe (FirstHitGuard, Blueberrini; 18/11/2026, igual ao motor): redução até levar o 1º golpe
	local guardHit = not target.FirstHitTaken and effects(target, "FirstHitGuard")[1] ~= nil
	if guardHit then
		target.FirstHitTaken = true
		for _, effect in effects(target, "FirstHitGuard") do
			reduction *= 1 - (effect.Percent or 0)
		end
	end
	-- Penetração de redução de dano (Chamas de Goes): tira esta fração da redução que sobrou depois do teto
	local guarded = math.max(1 - CombatConfig.MaxDamageReduction, reduction) -- teto universal de 90% (15/11/2026)
	guarded += (1 - guarded) * pierceOf(attacker, "ReductionPierce")
	local variation = ctx.rng:NextNumber(BrawlConfig.Variation[1], BrawlConfig.Variation[2])
	local amount = role.Damage
		* factor
		* variation
		* crit
		* guarded
		* (options.Multiplier or 1)
		* (1 + attacker.Fury)
		* debuffFactor(attacker, "Atk", now)
		* (if target.StunUntil > now then 1 + target.Vulnerable else 1)
	-- Espinhos são pré-mitigação (18/11/2026, pedido do usuário): contam sobre o golpe sem a redução de dano do alvo
	local unreduced = if guarded > 0 then amount / guarded else amount
	local hpBefore = target.Hp -- espinhos devolvem no máximo isto (07/11/2026)
	local hadShield = target.Shield > 0
	damage(ctx, attacker, target, amount)
	-- Crítico (16/11/2026, pedido do usuário): a tela mostra o número laranja com o ícone (aviso "Crit" no ALVO, com a
	-- Vida que ele perdeu de verdade; o escudo que segurou tudo não conta). Golpe que derruba não tem número
	if crit > 1 and not target.Ko then
		local lost = hpBefore - target.Hp
		if lost >= 1 then
			emit(ctx, target, "", "Crit", math.floor(lost + 0.5))
		end
	end
	-- Jakalopita (artefato, MaxHpHit; 13/11/2026): mais Percent da Vida máxima do alvo, à parte; a tela mostra o número
	-- roxo pelo aviso "MaxHpHit" (emit no ALVO, com o valor no lugar do golpe)
	if not target.Ko then
		local share = 0
		for _, effect in effects(attacker, "MaxHpHit") do
			share += effect.Percent or 0
		end
		if share > 0 then
			local extra = math.max(1, share * target.MaxHp)
			damage(ctx, attacker, target, extra)
			emit(ctx, target, "", "MaxHpHit", math.floor(extra + 0.5))
		end
	end
	-- Julgamento de Eyros (artefato, FirstStrike; 14/11/2026): durante o 1º "turno" deste brainrot na briga (um
	-- TurnSeconds a partir do 1º golpe dele, FirstStrikeAt), todo golpe tira mais Percent × o dano base dele, à parte;
	-- número amarelo pelo aviso "FirstStrike". Ataque básico num alvo só: inteiro; habilidade ou área: FirstStrikeAreaShare
	attacker.FirstStrikeAt = attacker.FirstStrikeAt or now
	if not target.Ko and now - attacker.FirstStrikeAt <= SKILLS.TurnSeconds then
		local share = 0
		for _, effect in effects(attacker, "FirstStrike") do
			share += effect.Percent or 0
		end
		if share > 0 then
			local full = options.Basic == true and options.Wave == nil
			local efficacy = if full then 1 else ArtifactConfig.FirstStrikeAreaShare
			local extra = math.max(1, share * efficacy * role.Damage)
			damage(ctx, attacker, target, extra)
			emit(ctx, target, "", "FirstStrike", math.floor(extra + 0.5))
		end
	end

	if options.Push then
		local away = target.Position - attacker.Position
		away = Vector3.new(away.X, 0, away.Z)
		local direction = if away.Magnitude > 0.01
			then away.Unit
			else Vector3.new(ctx.rng:NextNumber(-1, 1), 0, ctx.rng:NextNumber(-1, 1) + 0.01).Unit
		local studs = BrawlConfig.PushStuds
			* math.clamp(factor, BrawlConfig.PushMin, BrawlConfig.PushMax)
			* (if crit > 1 then 2 else 1)
		target.Velocity = direction * (studs / BrawlConfig.PushTime)
		target.PushUntil = now + BrawlConfig.PushTime
	end

	-- Espinhos: devolvem uma parte do dano recebido, em TODO golpe (até revide e contra-ataque; 07/11/2026). É dano direto (não é golpe): não ativa os espinhos de quem
	-- levou de volta, senão os dois ficariam se rebatendo para sempre
	-- 14/12/2026 (pedido do usuário): várias fontes de espinhos somam num número só
	local reflectPercent = 0
	for _, effect in effects(target, "Reflect") do
		reflectPercent += effect.Percent or 0
	end
	do
		if not attacker.Ko then
			local percent = reflectPercent
			if percent > 0 then
				-- sempre pelo menos 1 e no máximo a Vida que ele tinha antes do golpe (07/11/2026)
				local thorns = math.max(1, math.min(percent * unreduced, hpBefore))
				-- Espinhos passam pela redução de dano de quem bateu (19/11/2026, pedido do usuário; teto de 90%)
				thorns = math.max(1, thorns * steadyKept(attacker))
				damage(ctx, target, attacker, thorns, true)
				emit(ctx, target, target.PassiveName, "ThornBurst")
				-- O número laranja em quem bateu (15/11/2026, como o "MaxHpHit": no ALVO dos espinhos, com o valor)
				emit(ctx, attacker, "", "Thorns", math.floor(thorns + 0.5))
			end
		end
	end
	countHit(ctx, attacker, true)
	countHit(ctx, target, false)
	-- Levou um golpe: conta para a Casca de Coco (Burbaloni) e pode entrar no coco na hora
	local action = options.Action or now
	shellCount(ctx, target, now, attacker, action)
	chargeHit(target, attacker, action)
	-- Guarda do 1º golpe: de pé, revida (Multiplier × um golpe normal dele) e atordoa quem bateu por StunTurns turnos
	if guardHit and not target.Ko and not attacker.Ko then
		for _, effect in effects(target, "FirstHitGuard") do
			emit(ctx, target, target.PassiveName, "Counter") -- nome e som do revide (04/12/2026; BrawlController)
			strike(ctx, target, attacker, now, { Multiplier = effect.Multiplier or 1, NoReaction = true })
			if (effect.StunTurns or 0) > 0 and not attacker.Ko then
				tryStun(ctx, target, attacker, effect.StunTurns, now)
			end
		end
	end
	if not options.NoReaction then
		-- Escudo que estoura pode explodir em quem quebrou
		if hadShield and target.Shield <= 0 and not attacker.Ko then
			for _, effect in effects(target, "Shield") do
				if (effect.BreakHpDamage or 0) > 0 then
					damage(ctx, target, attacker, (effect.BreakHpDamage or 0) * target.MaxHp, true)
					emit(ctx, target, target.PassiveName)
				end
			end
		end
		if not target.Ko then
			onHit(ctx, attacker, target, options.StunTurns, now)
			for _, effect in effects(target, "Trap") do
				if not attacker.Ko and roll(ctx, effect.Chance) then
					tryStun(ctx, target, attacker, effect.Turns or 1, now)
				end
			end
		end
		-- Ataque básico nele: quem bateu leva o enfraquecimento (RetaliateDebuff; Patapim, 14/11/2026)
		if options.Basic and not attacker.Ko then
			for _, effect in effects(target, "RetaliateDebuff") do
				if roll(ctx, effect.Chance or 1) then
					addDebuff(ctx, target, attacker, effect, now)
				end
			end
		end
	end
end

-- Revide de quem esquivou (DodgeRiposte, Cappuccino Assassino): na briga não há Ataque, então é um golpe de
-- Multiplier × um golpe normal dele (sem reação)
riposte = function(ctx: any, dodger: any, attacker: any, now: number)
	for _, effect in effects(dodger, "DodgeRiposte") do
		-- Limit = revides por luta (16/11/2026); a esquiva continua depois disso
		if effect.Limit and (dodger.RipostesUsed or 0) >= effect.Limit then
			continue
		end
		dodger.RipostesUsed = (dodger.RipostesUsed or 0) + 1
		local hpBefore = attacker.Hp
		strike(ctx, dodger, attacker, now, { Multiplier = effect.Multiplier or 1, NoReaction = true })
		-- Soco de sangue em quem levou o revide (24/11/2026, efeito do usuário; BattleFxConfig.BloodPunch, Client/UI/BloodPunch)
		if attacker.Hp < hpBefore and (BattleFxConfig :: any).BloodPunch.Species[dodger.Species or ""] then
			emit(ctx, attacker, "", "BloodPunch")
		end
		-- 17/11/2026 (igual ao BattleEngine): o parry paralisa quem levou o revide
		if (effect.StunTurns or 0) > 0 and not attacker.Ko then
			tryStun(ctx, dodger, attacker, effect.StunTurns, now)
		end
	end
end

-- Igual ao motor (BattleEngine extraFires): com Every, garantido no 1º ataque e a cada Every; sem, sorteio de Chance
-- 15/11/2026 (pedido do usuário): o de Every é a habilidade do turno, no lugar do golpe (everyExtra); aqui só o de Chance
local function extraFires(ctx: any, _unit: any, effect: any): boolean
	if effect.Every then
		return false
	end
	return roll(ctx, effect.Chance)
end

-- Onda de Every (Orcalero): no 1º ataque e depois a cada Every, NO LUGAR do golpe. deal = golpe na piñata (bagAttack)
local function everyExtra(ctx: any, unit: any, target: any?, now: number, deal: ((number) -> ())?): boolean
	local fired = false
	for _, effect in effects(unit, "ExtraAttack") do
		if effect.Every and (unit.Attacks - 1) % effect.Every == 0 then
			fired = true
			emit(ctx, unit, unit.PassiveName, effect.Fx)
			if deal then
				deal(effect.Multiplier or 1)
			elseif effect.AllTargets then
				local wave = {}
				for _, foe in ctx.enemiesNear(unit, SKILLS.AreaRadius) do
					strike(ctx, unit, foe, now, { Multiplier = effect.Multiplier or 1, Wave = wave })
				end
			elseif target then
				strike(ctx, unit, target, now, { Multiplier = effect.Multiplier or 1 })
			end
		end
	end
	return fired
end

-- Fúria (AttackStacking): +PerTurn a cada ataque, até Max
local function stackFury(ctx: any, unit: any)
	for _, effect in effects(unit, "AttackStacking") do
		local before = unit.Fury
		unit.Fury = math.min(effect.Max or 0, unit.Fury + (effect.PerTurn or 0))
		if unit.Fury > before then
			emit(ctx, unit, unit.PassiveName)
		end
	end
end

-- Za Warudo: na briga, golpes seguidos que o alvo não consegue esquivar; NO LUGAR do golpe (15/11/2026). deal = piñata
local function zaWarudo(ctx: any, unit: any, target: any?, deal: ((number) -> ())?): boolean
	local fired = false
	for _, effect in effects(unit, "TimeStop") do
		if timeStopFires(effect, unit.Attacks) and (deal or (target and not target.Ko)) then
			fired = true
			emit(ctx, unit, unit.PassiveName, "TimeStop")
			-- AllTargets (Lirilì; 13/11/2026): na briga, todo brainrot inimigo de pé no Coliseu
			local victims = if deal
				then {}
				elseif (effect :: any).AllTargets then ctx.enemiesNear(unit, math.huge)
				else { target }
			-- 13/11/2026 (pedido do usuário): o 1º golpe 0,5 s depois do grito e os outros a cada 0,25 s
			-- (CombatConfig.TimeStopHits); todos os alvos juntos em cada golpe
			local timing = CombatConfig.TimeStopHits
			local started = Time.clock() -- os golpes do Za Warudo são uma habilidade só (Casca de Coco, cargas)
			for action = 1, effect.Actions or 1 do
				Time.delay(timing.Delay + (action - 1) * timing.Gap, function()
					if unit.Ko then
						return
					end
					if deal then
						deal(effect.Multiplier or 1)
						return
					end
					local wave = {}
					for _, victim in victims do
						if not victim.Ko then
							strike(ctx, unit, victim, Time.clock(), {
								Multiplier = effect.Multiplier or 1,
								NoReaction = true,
								Wave = wave,
								Action = started,
							})
						end
					end
				end)
			end
		end
	end
	return fired
end

-- replace (igual ao BattleEngine): true = os que são o ataque, no lugar do golpe (onda do Tralalero, 15/12/2026, pedido do
-- usuário); false = os que saem depois. Retorna true se algum saiu
local function extraAttacks(ctx: any, unit: any, target: any, replace: boolean, now: number): boolean
	local fired = false
	for _, effect in effects(unit, "ExtraAttack") do
		local count = 0
		while (effect.Replace == true) == replace and count < (effect.Chain or 1) and extraFires(ctx, unit, effect) do
			count += 1
			fired = true
			if effect.AllTargets then
				emit(ctx, unit, unit.PassiveName, effect.Fx)
				local wave = {}
				local foes = ctx.enemiesNear(unit, SKILLS.AreaRadius)
				-- Falloff (Tralalero, 26/11/2026, igual ao BattleEngine): o alvo de sempre com o Multiplier inteiro, os outros
				-- do mais perto ao mais longe, cada um com Falloff a menos que o anterior
				local falloff = effect.Falloff
				if falloff then
					local function distance(foe: any): number
						if foe == target then
							return -1
						end
						return (foe.Position - unit.Position).Magnitude
					end
					table.sort(foes, function(a, b)
						return distance(a) < distance(b)
					end)
				end
				for index, foe in foes do
					local multiplier = (effect.Multiplier or 1) * (1 - (falloff or 0)) ^ (index - 1)
					strike(ctx, unit, foe, now, { Multiplier = multiplier, Wave = wave })
				end
			else
				emit(ctx, unit, unit.PassiveName, effect.Fx)
				strike(ctx, unit, target, now, { Multiplier = effect.Multiplier or 1 })
			end
		end
	end
	return fired
end

local function patternStep(unit: any): any?
	local effect = effects(unit, "AttackPattern")[1]
	local pattern = effect and effect.Pattern
	if not pattern then
		return nil
	end
	if effect.Repeat then
		return pattern[((unit.Attacks - 1) % #pattern) + 1]
	end
	return pattern[unit.Attacks]
end

-- A vez do brainrot atacar: igual a uma ação da luta por turnos
-- Casca de Coco (CocoShell, Burbaloni; 19/11/2026, igual ao motor): depois de Every golpes somando os que deu e os que
-- levou, entra no coco sem atacar, com Percent de redução e Shield × Vida máxima de escudo (08/12/2026; eram espinhos)
-- até o escudo quebrar. shellBlocks: true = não ataca agora; a saída é vista na próxima tentativa de ataque
local function shellBlocks(ctx: any, unit: any, _now: number): boolean
	local shell = unit.Shell
	if not shell then
		return false
	end
	-- 08/12/2026 (pedido do usuário): fica no coco até o escudo dele quebrar (era depois de Need ataques levados)
	if (unit.Shield or 0) > 0 then
		return true
	end
	unit.Shell = nil
	unit.ShellCount = 0
	for kind, effect in shell.Added do
		local list = unit.Effects[kind]
		local index = list and table.find(list, effect)
		if index then
			table.remove(list, index)
		end
	end
	emit(ctx, unit, "", "CocoShellOut")
	return false
end

shellCount = function(ctx: any, unit: any, now: number, attacker: any?, action: number?)
	local effect = effects(unit, "CocoShell")[1]
	local shell = unit.Shell
	if shell then
		-- 19/11/2026 (pedido do usuário): dentro do coco, cada ATAQUE levado conta uma vez (golpes do mesmo atacante no
		-- mesmo instante, ex.: rajada do Bobrito, = 1). Need ataques → sai na próxima vez dele (shellBlocks)
		-- 04/12/2026 (pedido do usuário): habilidade também conta, e uma vez só (3 pancadas do Tung, golpes do Za Warudo)
		local key = action or now
		if attacker and (shell.LastBy ~= attacker or shell.LastAt ~= key) then
			shell.LastBy, shell.LastAt = attacker, key
			shell.Hits += 1
		end
		return
	end
	if not effect or unit.Ko then
		return
	end
	-- Apanhando fora do coco: a mesma habilidade dá uma carga só (04/12/2026, como o motor: uma por turno do oponente)
	if attacker then
		local key = action or now
		if unit.ShellTakenBy == attacker and unit.ShellTakenAt == key then
			return
		end
		unit.ShellTakenBy, unit.ShellTakenAt = attacker, key
	end
	unit.ShellCount = (unit.ShellCount or 0) + 1
	-- 08/12/2026 (pedido do usuário, como o motor): cargas cheias (Every − 1) = entra no coco na hora
	if unit.ShellCount < math.max(1, (effect.Every or 2) - 1) then
		return
	end
	unit.ShellCount = 0
	local added = {
		DamageReduction = { Type = "DamageReduction", Percent = effect.Percent or 0, Chance = 1, Silent = true },
	}
	for kind, extra in added do
		unit.Effects[kind] = unit.Effects[kind] or {}
		table.insert(unit.Effects[kind], extra)
	end
	-- 08/12/2026 (pedido do usuário): sem espinhos; escudo de Shield × Vida máxima, sai do coco quando ele quebra
	unit.Shield = (unit.Shield or 0) + (effect.Shield or 0) * unit.MaxHp
	-- LastBy/LastAt = a ação que o fez entrar: as pancadas que faltam dela não contam (como o motor)
	unit.Shell = { Hits = 0, LastBy = attacker, LastAt = action or now, Added = added }
	emit(ctx, unit, unit.PassiveName, "CocoShellIn") -- "CocoShell" sozinho é o efeito genérico da passiva (PassiveFx)
end

local function attackTurn(ctx: any, unit: any, target: any, now: number)
	unit.Attacks += 1
	for _, effect in effects(unit, "TeamShieldEvery") do
		if unit.Attacks % (effect.Every or 1) == 0 then
			for _, ally in ctx.allies(unit) do
				if not ally.Ko then
					ally.Shield += (effect.Percent or 0) * (if effect.OwnMaxHp then ally.MaxHp else unit.MaxHp)
				end
			end
			emit(ctx, unit, unit.PassiveName, "Shield")
		end
	end
	for _, effect in effects(unit, "TeamHeal") do
		if unit.Attacks % (effect.Every or 1) == 0 then
			local worst = nil
			for _, ally in ctx.allies(unit) do
				if
					not ally.Ko
					and ally.Hp < ally.MaxHp
					and (not worst or ally.Hp / ally.MaxHp < worst.Hp / worst.MaxHp)
				then
					worst = ally
				end
			end
			if worst then
				heal(ctx, worst, (effect.Percent or 0) * unit.MaxHp)
				emit(ctx, unit, unit.PassiveName, "Heal")
			end
		end
	end

	-- Turno de habilidade (15/11/2026, pedido do usuário): Za Warudo e onda de Every SÃO o ataque, no lugar do golpe
	-- (15/12/2026: a onda do Tralalero também)
	if
		zaWarudo(ctx, unit, target)
		or everyExtra(ctx, unit, target, now)
		or extraAttacks(ctx, unit, target, true, now)
	then
		stackFury(ctx, unit)
		local interval = BrawlSkills.attackInterval(unit, now)
		if unit.InitiativeHits > 0 then
			unit.InitiativeHits -= 1
		end
		unit.Cooldown = skillCooldown(unit, interval + hitDelay(unit, nil, 1))
		unit.Hitting = true
		return
	end

	local step = chargedStep(unit) or patternStep(unit)
	local special = step ~= nil and next(step) ~= nil
	local bonus = unit.PendingBonus
	unit.PendingBonus = 0
	-- Pirueta (HurtCharge): levou dano antes → este ataque dá Charged o dano
	local charge = unit.Charged or 1
	unit.Charged = nil
	if charge > 1 and not special then
		emit(ctx, unit, unit.PassiveName)
	end
	local hits = if step and step.Hits then step.Hits else 1
	-- Ataque duplo (TwinStrike, Morbura; 23/12/2026, igual ao motor): 2 golpes básicos, Gap s entre eles
	local twin = if special then nil else effects(unit, "TwinStrike")[1]
	local baseMultiplier = (1 + bonus) * charge * ownHpMultiplier(unit, step)
	if twin then
		baseMultiplier *= twin.HitShare or 1
	end
	local forcedCrit = nil
	if step then
		if step.Crit then
			forcedCrit = step.Multiplier or BrawlConfig.CritMultiplier
		else
			baseMultiplier *= step.Multiplier or 1
		end
	end
	if special then
		emit(
			ctx,
			unit,
			unit.PassiveName,
			step and step.Fx,
			if step and step.Fx then 1 else nil,
			target.Position -- no chão, embaixo do alvo (07/11/2026)
		)
	end
	local multiplier = baseMultiplier
	if step and step.FinalMultiplier and hits == 1 then
		multiplier *= step.FinalMultiplier
	end
	if step and step.AllTargets then
		local wave = {}
		for _, foe in ctx.enemiesNear(unit, SKILLS.AreaRadius) do
			strike(ctx, unit, foe, now, { Multiplier = multiplier, Wave = wave })
			-- Enfraquecimento do passo (pneu da Boneca: -30% de Velocidade por 2 turnos)
			if step.Debuff and not foe.Ko then
				addDebuff(ctx, unit, foe, step.Debuff, now)
			end
		end
	elseif step and step.Fx == "HeadJump" then
		-- O 1º pulo também espera tocar o alvo (vai para a fila, sem aviso: o aviso do começo já saiu)
		table.insert(
			unit.Queue,
			{ At = now + hitDelay(unit, step, 1), Target = target, Hit = 1, Multiplier = multiplier, Action = now }
		)
	else
		strike(ctx, unit, target, now, {
			Multiplier = multiplier,
			ForcedCrit = forcedCrit,
			StunTurns = if step then step.StunTurns else nil,
			Push = true,
			Basic = not special,
		})
	end
	if twin then
		table.insert(unit.Queue, {
			At = now + CombatConfig.TwinStrike.Gap,
			Target = target,
			Hit = 2,
			Multiplier = baseMultiplier,
			Twin = true,
			Action = now, -- o mesmo ataque
		})
	end
	-- Os outros golpes do padrão saem em seguida (BrawlSkills.runQueue)
	for hit = 2, hits do
		local final = if step and step.FinalMultiplier and hit == hits then step.FinalMultiplier else 1
		table.insert(unit.Queue, {
			-- No ritmo das animações de verdade (ComboTiming; 07/11/2026: a cada 0,3 s uma cortava a outra)
			At = now + hitDelay(unit, step, hit),
			Target = target,
			Hit = hit,
			Multiplier = baseMultiplier * final,
			Fx = step and step.Fx,
			Action = now, -- mesma habilidade do 1º golpe
		})
	end
	if step and step.HealPercent then
		heal(ctx, unit, step.HealPercent * unit.MaxHp)
	end
	if not unit.Ko and not target.Ko then
		extraAttacks(ctx, unit, target, false, now)
	end
	stackFury(ctx, unit)

	local interval = BrawlSkills.attackInterval(unit, now) -- antes de gastar o golpe do SpdUp
	if unit.InitiativeHits > 0 then
		unit.InitiativeHits -= 1
	end
	unit.Cooldown = skillCooldown(unit, interval + hitDelay(unit, step, hits))
	unit.Hitting = true
end

function BrawlSkills.attack(ctx: any, unit: any, target: any, now: number)
	if shellBlocks(ctx, unit, now) then
		return
	end
	attackTurn(ctx, unit, target, now)
	-- O ataque dele conta para a Casca de Coco
	shellCount(ctx, unit, now)
end

-- Golpe em um alvo de evento (piñata): as habilidades de ataque valem e viram multiplicador em deal(multiplicador).
-- artificial(tipo) (14/11/2026, Patapim): a cada golpe, os itens que dariam dano à parte avisam ("MaxHpHit" da Jakalopita,
-- "FirstStrike" do Julgamento no 1º turno da janela); o alvo decide quanto vale
-- dealHit(multiplicador, básico): básico = o golpe comum, sem padrão de habilidade (gráfico de dano da Piñata, 16/11/2026)
function BrawlSkills.bagAttack(
	ctx: any,
	unit: any,
	now: number,
	dealHit: (number, boolean) -> (),
	artificial: ((string) -> ())?
)
	local function deal(multiplier: number, basic: boolean?)
		dealHit(multiplier, basic == true)
		if not artificial then
			return
		end
		local clock = Time.clock()
		if #effects(unit, "MaxHpHit") > 0 then
			artificial("MaxHpHit")
		end
		if #effects(unit, "FirstStrike") > 0 then
			unit.FirstStrikeAt = unit.FirstStrikeAt or clock
			if clock - unit.FirstStrikeAt <= SKILLS.TurnSeconds then
				artificial("FirstStrike")
			end
		end
	end
	local function extras(replace: boolean): boolean
		local fired = false
		for _, effect in effects(unit, "ExtraAttack") do
			local count = 0
			while
				(effect.Replace == true) == replace
				and count < (effect.Chain or 1)
				and extraFires(ctx, unit, effect)
			do
				count += 1
				fired = true
				emit(ctx, unit, unit.PassiveName, effect.Fx)
				deal(effect.Multiplier or 1)
			end
		end
		return fired
	end
	unit.Attacks += 1
	countHit(ctx, unit, true)
	-- Turno de habilidade (15/11/2026): Za Warudo e onda de Every no lugar do golpe
	if zaWarudo(ctx, unit, nil, deal) or everyExtra(ctx, unit, nil, now, deal) or extras(true) then
		stackFury(ctx, unit)
		local interval = BrawlSkills.attackInterval(unit, now)
		unit.Cooldown = skillCooldown(unit, interval + hitDelay(unit, nil, 1))
		unit.Hitting = true
		return
	end

	local step = chargedStep(unit) or patternStep(unit)
	local hits = if step and step.Hits then step.Hits else 1
	-- Um sorteio só, chances somadas (20/11/2026, igual ao BattleEngine)
	local critChance, critMultiplier, critNamed = BrawlConfig.CritChance, BrawlConfig.CritMultiplier, false
	for _, effect in effects(unit, "Crit") do
		critChance += effect.Chance or 0
		critMultiplier = math.max(critMultiplier, effect.Multiplier or BrawlConfig.CritMultiplier)
		critNamed = critNamed or (effect.Chance or 0) > 0
	end
	local function rollCrit(): number
		if critChance >= 1 or roll(ctx, critChance) then
			if critNamed then
				emit(ctx, unit, unit.PassiveName)
			end
			return critMultiplier + CombatConfig.critOverflow(critChance)
		end
		return 1
	end
	local crit = rollCrit()
	local base = (1 + unit.PendingBonus) * (unit.Charged or 1) * (1 + unit.Fury) * debuffFactor(unit, "Atk", now)
	unit.PendingBonus = 0
	unit.Charged = nil
	base *= ownHpMultiplier(unit, step)
	-- Ataque duplo (TwinStrike, Morbura): o 2º golpe, Gap s depois, com o crítico dele
	local twin = if step == nil or next(step) == nil then effects(unit, "TwinStrike")[1] else nil
	if twin then
		base *= twin.HitShare or 1
		local second = base * rollCrit()
		Time.delay(CombatConfig.TwinStrike.Gap, function()
			if not unit.Ko then
				countHit(ctx, unit, true)
				deal(second, true)
			end
		end)
	end
	if step then
		if step.Crit then
			crit = math.max(crit, step.Multiplier or BrawlConfig.CritMultiplier)
		else
			base *= step.Multiplier or 1
		end
		if next(step) ~= nil then
			emit(ctx, unit, unit.PassiveName, step.Fx, if step.Fx then 1 else nil, ctx.bagGround())
		end
		if step.HealPercent then
			heal(ctx, unit, step.HealPercent * unit.MaxHp)
		end
	end
	local multiplier = base * crit
	local firstHit = multiplier * (if step and step.FinalMultiplier and hits == 1 then step.FinalMultiplier else 1)
	if step and step.Fx == "HeadJump" then
		Time.delay(hitDelay(unit, step, 1), function()
			if not unit.Ko then
				deal(firstHit)
			end
		end)
	else
		deal(firstHit, step == nil or next(step) == nil)
	end
	for hit = 2, hits do
		local final = if step and step.FinalMultiplier and hit == hits then step.FinalMultiplier else 1
		Time.delay(hitDelay(unit, step, hit), function()
			if not unit.Ko then
				emit(ctx, unit, unit.PassiveName, step and step.Fx, hit, ctx.bagGround())
				deal(base * final)
			end
		end)
	end
	extras(false)
	stackFury(ctx, unit)
	unit.Cooldown = skillCooldown(unit, BrawlSkills.attackInterval(unit, now) + hitDelay(unit, step, hits))
	unit.Hitting = true
end

-- Golpes que faltam da sequência. Retorna true se ainda está no meio dela (não anda enquanto isso).
function BrawlSkills.runQueue(ctx: any, unit: any, now: number): boolean
	local queued = unit.Queue[1]
	if not queued then
		return false
	end
	if queued.Target.Ko then
		unit.Queue = {} -- o alvo caiu: as pancadas que faltavam não vão para outro
		return false
	end
	if now >= queued.At then
		table.remove(unit.Queue, 1)
		if queued.Fx then
			emit(ctx, unit, unit.PassiveName, queued.Fx, queued.Hit, queued.Target.Position)
		end
		strike(ctx, unit, queued.Target, now, {
			Multiplier = queued.Multiplier,
			Push = true,
			Action = queued.Action,
			Basic = queued.Twin,
		})
		-- (o 2º golpe do ataque duplo é da mesma animação: não começa outra)
		if not queued.Twin then
			unit.Hitting = true
		end
	end
	return true
end

-- Habilidades "de início da luta" (escudo, escudo do time, Arrancada, golpe de abertura). Na briga não há começo: elas
-- valem ao chegar ao Coliseu e de novo a cada SKILLS.RestartSeconds (13/11/2026, pedido do usuário). O escudo não
-- acumula: volta a ser pelo menos o valor da habilidade
-- Hora (os.clock) em que as habilidades de início de cada brainrot dispararam por último: dono → id → hora.
-- Fica fora da unidade porque tirar e pôr de novo no time cria outra (18/11/2026, pedido do usuário: era um
-- "cheese" para soltar o escudo/NUKE de novo antes dos 10 s)
local lastStart: { [any]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

local function startSkills(ctx: any, unit: any, allies: { any })
	local byId = lastStart[unit.Owner] or {}
	lastStart[unit.Owner] = byId
	byId[unit.BrainrotId] = Time.clock()
	-- O "1º turno" do Julgamento de Eyros recomeça junto (14/11/2026, pedido do usuário): no próximo golpe abre outra janela
	unit.FirstStrikeAt = nil
	for _, effect in effects(unit, "Shield") do
		unit.Shield = math.max(unit.Shield, (effect.Percent or 0) * unit.MaxHp)
		emit(ctx, unit, unit.PassiveName)
	end
	local initiative = effects(unit, "Initiative")[1]
	if initiative then
		unit.InitiativeHits = initiative.Turns or 1
		unit.Cooldown = 0
		emit(ctx, unit, unit.PassiveName)
	end
	for _, effect in effects(unit, "TeamShield") do
		for _, ally in allies do
			if not ally.Ko then
				local amount = (effect.Percent or 0) * (if effect.OwnMaxHp then ally.MaxHp else unit.MaxHp)
				ally.Shield = math.max(ally.Shield, amount)
			end
		end
		emit(ctx, unit, unit.PassiveName, "Shield")
	end
	-- Golpe de abertura (NUKE do Bombardiro): só com alvo de evento (Patapim, piñata); sem evento não tem em quem
	-- (13/11/2026: soltava a NUKE no chão sozinho com o Coliseu vazio)
	if ctx.bagGround() then
		for _, effect in effects(unit, "OpeningStrike") do
			emit(ctx, unit, unit.PassiveName, effect.Fx, nil, ctx.bagGround())
			ctx.hitBag(unit, effect.Multiplier or 1)
		end
		-- Napalm do Bombombini (15/11/2026): na briga o único alvo é o de evento
		for _, effect in effects(unit, "OpeningSnipe") do
			emit(ctx, unit, unit.PassiveName, effect.Fx, nil, ctx.bagGround())
			ctx.hitBag(unit, effect.Multiplier or 1)
		end
	end
end

-- Queimadura e cura por turno, no ritmo de TurnSeconds; habilidades de início a cada RestartSeconds
function BrawlSkills.tick(ctx: any, unit: any, dt: number, now: number)
	if unit.Ko then
		return
	end
	-- Só durante um evento com alvo (Patapim, piñata): parado no Coliseu sem evento, nada se repete (13/11/2026)
	if ctx.bagGround() then
		unit.RestartTimer = (unit.RestartTimer or 0) + dt
		if unit.RestartTimer >= SKILLS.RestartSeconds then
			unit.RestartTimer -= SKILLS.RestartSeconds
			startSkills(ctx, unit, ctx.allies(unit))
		end
	else
		unit.RestartTimer = 0
	end
	if unit.BurnUntil > now then
		unit.BurnTimer += dt
		if unit.BurnTimer >= SKILLS.TurnSeconds then
			unit.BurnTimer -= SKILLS.TurnSeconds
			damage(ctx, unit.BurnSource, unit, unit.BurnPercent * unit.MaxHp * steadyKept(unit), true)
		end
	end
	-- Atordoado não ativa nada "por turno": o relógio dessas curas para (15/12/2026, pedido do usuário)
	if BrawlSkills.isStunned(unit, now) then
		return
	end
	local healing = effects(unit, "HealPerTurn")
	if #healing > 0 and not unit.Ko then
		unit.HealTimer += dt
		if unit.HealTimer >= SKILLS.TurnSeconds then
			unit.HealTimer -= SKILLS.TurnSeconds
			for _, effect in healing do
				heal(ctx, unit, (effect.Percent or 0) * unit.MaxHp)
			end
		end
	end
	-- A cada turno: cura o aliado com a menor fração de Vida, nunca ele mesmo (Giraffa Celeste, 17/11/2026)
	local allyHealing = effects(unit, "TurnHealAlly")
	if #allyHealing > 0 and not unit.Ko then
		unit.AllyHealTimer = (unit.AllyHealTimer or 0) + dt
		if unit.AllyHealTimer >= SKILLS.TurnSeconds then
			unit.AllyHealTimer -= SKILLS.TurnSeconds
			local worst = nil
			for _, ally in ctx.allies(unit) do
				if
					ally ~= unit
					and not ally.Ko
					and ally.Hp < ally.MaxHp
					and (not worst or ally.Hp / ally.MaxHp < worst.Hp / worst.MaxHp)
				then
					worst = ally
				end
			end
			if worst then
				for _, effect in allyHealing do
					heal(ctx, worst, (effect.Percent or 0) * unit.MaxHp)
				end
				emit(ctx, unit, unit.PassiveName, "Heal")
			end
		end
	end
end

-- Chegou ao Coliseu (ou entrou no time lá dentro): as habilidades de início, mas só se já passaram RestartSeconds
-- desde a última vez desse brainrot; senão o relógio continua de onde estava (tirar e pôr não recomeça nada)
function BrawlSkills.onArrive(ctx: any, list: { any })
	local now = Time.clock()
	for _, unit in list do
		if not unit.Ko then
			local byId = lastStart[unit.Owner]
			local last = byId and byId[unit.BrainrotId]
			if last and now - last < SKILLS.RestartSeconds then
				unit.RestartTimer = now - last
			else
				unit.RestartTimer = 0
				startSkills(ctx, unit, list)
			end
		end
	end
end

-- Saiu do servidor: esquece as horas dele
function BrawlSkills.forget(owner: any)
	lastStart[owner] = nil
end

return BrawlSkills
]=]
SOURCES["src/shared/Arena/BotFormation.luau"] = [=[
--[[
	BotFormation — onde os robôs do PvP põem os brainrots na Arena (26/11/2026, pedido do usuário). Na preparação os
	robôs ficam em lugares sorteados (BotFormation.shuffle); quando a luta começa (LUTAR ou fim do tempo) o servidor chama
	BotFormation.arrange e cada robô troca os lugares olhando a formação final dos outros times. A tela já desliza cada
	brainrot para o lugar novo no "Fight" (ArenaBattleController), como quando o jogador arrasta.

	Regras (etiquetas em Config/BattleTagConfig):
	  - Meio (lugar 2): o Tank de mais Vida; sem Tank, o AoE de mais Vida; sem nenhum, o de mais Vida. Ranged (Indo Ali) só
	    vai no meio se todos forem (16/12/2026, pedido do usuário).
	  - Lados (1 e 3): os outros dois, na ordem que dá o melhor confronto com quem está na frente de cada lado
	    (Layout.opponent): SingleTarget quer pegar AoE (melhor) ou Tank e foge de outro SingleTarget; os outros fogem de
	    SingleTarget (AoE mais que todos, porque é o alvo preferido dele).

		BotFormation.shuffle(slots)           → embaralha os lugares (no lugar)
		BotFormation.arrange(teams)           → troca team.Slots de cada time com Bot = true
		BotFormation.slots(team, side, teams) → os lugares que o robô escolhe (sem mudar nada)
		BotFormation.line(specs, get?)        → fila da luta por turnos (PvP Solo e Torre): mais tank na frente, mais frágil atrás, Ranged
		                                        por último
		BotFormation.offMiddle(slots, speciesOf) → tira o Ranged do meio numa formação sorteada (evento Arena)
	teams = lado → { Bot: boolean, Units = { { Spec } }, Slots = { índice em Units ou 0, por lugar 1–3 } }
]]

local Shared = script.Parent.Parent
local BattleTagConfig = require(Shared.Config.BattleTagConfig)
local Layout = require(Shared.Events.ArenaBattleLayout)

local BotFormation = {}

local MIDDLE = 2
local SIDES = { 1, 3 }

local function hp(unit: any): number
	return unit and unit.Spec and unit.Spec.Stats and unit.Spec.Stats.Hp or 0
end

local function has(unit: any, tag: string): boolean
	return unit ~= nil and unit.Spec ~= nil and BattleTagConfig.has(unit.Spec.Species, tag)
end

-- Quanto vale o brainrot `mine` começar a luta contra `foe` (maior = melhor para o robô)
local function matchup(mine: any, foe: any): number
	if not foe then
		return 0
	end
	local foeSingle = has(foe, "SingleTarget")
	if has(mine, "SingleTarget") then
		if foeSingle then
			return -3
		elseif has(foe, "AoE") then
			return 3
		elseif has(foe, "Tank") then
			return 2
		end
		return 0
	end
	if foeSingle then
		return if has(mine, "AoE") then -2 else -1
	end
	return 0
end

-- O brainrot que outro time tem num lugar (nil = vazio)
local function unitAt(teams: { [string]: any }, side: string, slot: number): any
	local team = teams[side]
	local index = team and team.Slots and team.Slots[slot] or 0
	return if team and index > 0 then team.Units[index] else nil
end

function BotFormation.shuffle(slots: { number })
	for index = #slots, 2, -1 do
		local other = math.random(1, index)
		slots[index], slots[other] = slots[other], slots[index]
	end
end

-- Formação sorteada com um Ranged no meio: troca com um dos lados que não seja Ranged
function BotFormation.offMiddle(slots: { number }, speciesOf: (index: number) -> string?)
	local function ranged(slot: number): boolean
		return slots[slot] > 0 and BattleTagConfig.has(speciesOf(slots[slot]), "Ranged")
	end
	if not ranged(MIDDLE) then
		return
	end
	for _, slot in SIDES do
		if slots[slot] > 0 and not ranged(slot) then
			slots[MIDDLE], slots[slot] = slots[slot], slots[MIDDLE]
			return
		end
	end
end

function BotFormation.slots(team: any, side: string, teams: { [string]: any }): { number }
	local indices = {}
	for index in team.Units do
		table.insert(indices, index)
	end
	if #indices == 0 then
		return { 0, 0, 0 }
	end
	-- Meio: Tank de mais Vida, senão AoE de mais Vida, senão o de mais Vida que não seja Ranged, senão qualquer um
	local middle
	for _, tag in { "Tank", "AoE", "Close", "" } do
		for _, index in indices do
			local unit = team.Units[index]
			local fits = tag == "" or (if tag == "Close" then not has(unit, "Ranged") else has(unit, tag))
			if fits and (not middle or hp(unit) > hp(team.Units[middle])) then
				middle = index
			end
		end
		if middle then
			break
		end
	end
	local rest = {}
	for _, index in indices do
		if index ~= middle then
			table.insert(rest, math.random(#rest + 1), index) -- empate = ordem sorteada
		end
	end
	-- Lados: as duas ordens possíveis, fica a de melhor confronto
	local best, bestScore = nil, -math.huge
	for _, order in { { rest[1], rest[2] }, { rest[2], rest[1] } } do
		local score = 0
		for i, slot in SIDES do
			local index = order[i]
			if index then
				local foeSide, foeSlot = Layout.opponent(side, slot)
				score += matchup(team.Units[index], unitAt(teams, foeSide, foeSlot))
			end
		end
		if score > bestScore then
			best, bestScore = order, score
		end
	end
	local slots = { 0, 0, 0 }
	slots[MIDDLE] = middle
	for i, slot in SIDES do
		slots[slot] = best[i] or 0
	end
	return slots
end

-- Fila do PvP Solo (posição 1 = frente, apanha primeiro; 26/11/2026, pedido do usuário): os Tank primeiro, por Vida;
-- depois os outros, por Vida, e o de menos Vida (o mais "de papel") fica no fim. Ranged (Indo Ali) sempre por último,
-- não importa a Vida (16/12/2026, pedido do usuário). Ordena no lugar.
-- get(item) → (espécie, Vida) para listas que não são UnitSpec (inimigos da Torre, 28/11/2026); nil = spec.Species/Stats.Hp
function BotFormation.line(specs: { any }, get: ((any) -> (string, number))?)
	local function key(spec: any): (number, number)
		local species, health
		if get then
			species, health = get(spec)
		else
			species, health = spec.Species, spec.Stats and spec.Stats.Hp or 0
		end
		if BattleTagConfig.has(species, "Ranged") then
			return -1, health
		end
		return if BattleTagConfig.has(species, "Tank") then 1 else 0, health
	end
	table.sort(specs, function(a, b)
		local tankA, hpA = key(a)
		local tankB, hpB = key(b)
		if tankA ~= tankB then
			return tankA > tankB
		end
		return hpA > hpB
	end)
end

function BotFormation.arrange(teams: { [string]: any })
	for _, side in Layout.Sides do
		local team = teams[side]
		if team and team.Bot then
			team.Slots = BotFormation.slots(team, side, teams)
		end
	end
end

return BotFormation
]=]
SOURCES["src/shared/Brainrot/BattleDamage.luau"] = [=[
--[[
	BattleDamage — quanto dano cada lutador causou, recebeu e quanta Vida curou numa luta, contado pelo roteiro do
	BattleEngine (14/11/2026, pedido do usuário: tabela no fim de uma dificuldade da Torre, com as abas Dano causado,
	Dano recebido e Vida curada).

		BattleDamage.tally(roteiro) → { Dealt, Taken, Healed }, cada um { [chave do lutador ("A1", "B2"...)]: número }

	Dano: golpe, contra-ataque, revide e habilidades (Dmg), o extra da Jakalopita (MaxHpHit) e do Julgamento de Eyros
	(FirstStrike), espinhos (Reflect), escudo que explode (ShieldBreak) e queimadura (Burn: vai para quem queimou, By).
	Só conta dano entre lados diferentes (o lado é a letra da chave). O escudo que segurou o golpe conta como dano
	recebido (o golpe bateu nele).
	Cura: a Vida que voltou de verdade (Heal.Amount, já sem passar da Vida máxima), para quem curou: Source (cura em
	aliado) ou o próprio (roubo de vida, regeneração, artefato). Por fonte em HealedBy[chave][fonte] (HealSources).

	De onde veio o dano causado (14/11/2026, pedido do usuário: barra em pedaços na tabela): DealtBy[chave][fonte],
	fontes em BattleDamage.Sources. Golpe principal = ataque básico; golpe a mais do padrão, contra-ataque, golpe em
	área/extra, queimadura e escudo que explode = habilidade; Jakalopita, Julgamento e Chamas de Goes = itens; espinhos =
	stats. Mãos pesadas (carta da masmorra) = Heavy no evento, tirado de dentro do golpe, no pedaço das vantagens.
	Chamas de Goes (15/11/2026, pedido do usuário) = o dano a mais da penetração (Pierced no evento: o que a
	redução tiraria e o que passou do escudo), tirado de dentro do golpe. No golpe que passa da Vida do alvo, o que
	sobra é cortado do fim: primeiro do Julgamento, depois da Jakalopita, das Chamas, por último do golpe.
]]

local BattleDamage = {}

-- Pedaços da barra do dano causado, na ordem (07/12/2026, pedido do usuário: as fontes de um mesmo grupo ficam num
-- pedaço só e o balão separa quanto veio de cada uma). Kind = o que aparece no balão
BattleDamage.Groups = {
	{ Id = "Basic", Label = "Ataque básico", Kind = "Ataque" },
	{ Id = "Skill", Label = "Habilidade", Kind = "Habilidade" },
	-- Cartas do Portal da Masmorra (10/12/2026, pedido do usuário: o raio aparecia como "Habilidade")
	{ Id = "Cards", Label = "Vantagens", Kind = "Vantagem da masmorra" },
	-- Dano verdadeiro (17/11/2026, pedido do usuário; True no evento): pedaço próprio, fora de "Habilidade". Com uma
	-- fonte só, o pedaço leva o nome dela (só veneno = "Veneno")
	{ Id = "True", Label = "Dano verdadeiro", Kind = "Ignora redução e escudo" },
	{ Id = "Goes", Label = "Chamas de Goes", Kind = "Item" }, -- dano a mais da penetração de escudo e de redução
	{ Id = "Jakalopita", Label = "Jakalopita", Kind = "Item" },
	{ Id = "Judgment", Label = "Julgamento de Eyros", Kind = "Item" },
	{ Id = "Thorns", Label = "Espinhos", Kind = "Stats" },
}

-- Fontes do dano causado (DealtBy), cada uma num grupo. A habilidade separada pelo tipo do golpe (07/12/2026)
BattleDamage.Sources = {
	{ Id = "Basic", Label = "Ataque básico", Group = "Basic" },
	{ Id = "Skill", Label = "Golpe de habilidade", Group = "Skill" },
	{ Id = "Counter", Label = "Contra-ataque", Group = "Skill" },
	{ Id = "Burn", Label = "Queimadura", Group = "Skill" },
	{ Id = "ShieldBreak", Label = "Escudo que explode", Group = "Skill" },
	{ Id = "DeathBlast", Label = "Explosão ao cair", Group = "Skill" },
	{ Id = "Splash", Label = "Raio em cadeia", Group = "Cards" }, -- cartas do Portal da Masmorra (era "Estilhaços" até 10/12/2026)
	{ Id = "Martyr", Label = "Mártir explosivo", Group = "Cards" }, -- DeathBlast com Burst (carta; 10/12/2026)
	{ Id = "Scorch", Label = "Brasa viva", Group = "Cards" }, -- queimadura em acúmulos (carta; 11/12/2026)
	{ Id = "Heavy", Label = "Mãos pesadas", Group = "Cards" }, -- carta do Tanque (Heavy no evento; 17/12/2026)
	{ Id = "Poison", Label = "Veneno", Group = "True" }, -- Pa Pa Pim Pa Pa Pum (07/12/2026: fora de "Habilidade")
	{ Id = "True", Label = "Dano verdadeiro", Group = "True" },
	{ Id = "Goes", Label = "Chamas de Goes", Group = "Goes" },
	{ Id = "Jakalopita", Label = "Jakalopita", Group = "Jakalopita" },
	{ Id = "Judgment", Label = "Julgamento de Eyros", Group = "Judgment" },
	{ Id = "Thorns", Label = "Espinhos", Group = "Thorns" },
}

-- Fontes da Vida curada (25/11/2026, pedido do usuário: barra em pedaços também na aba de cura). From no evento Heal do
-- BattleEngine (nil = habilidade). A cura de andar e de mini chefe da Torre fica fora: não é evento da luta
BattleDamage.HealSources = {
	{ Id = "Skill", Label = "Habilidade", Kind = "Habilidade" },
	{ Id = "Lifesteal", Label = "Roubo de vida", Kind = "Habilidade" },
	{ Id = "Tree", Label = "Roubo de vida", Kind = "Árvore de skills" },
	{ Id = "Apple", Label = "Maçã Dourada", Kind = "Item" },
	{ Id = "Dante", Label = "Lâmina de Dante", Kind = "Item" },
	{ Id = "Regen", Label = "Regeneração", Kind = "Vantagem" }, -- cartas do Portal da Masmorra (09/12/2026)
}

-- Tipo do evento → fonte do dano principal dele
local SOURCE_OF_KIND: { [string]: string } = {
	Attack = "Basic",
	Blow = "Skill",
	Extra = "Skill",
	Counter = "Counter",
	Burn = "Burn",
	Poison = "Poison", -- veneno (Pa Pa Pim Pa Pa Pum; 06/12/2026): vai para quem envenenou, By
	Scorch = "Scorch", -- queimadura em acúmulos (carta da Masmorra; 11/12/2026): vai para quem queimou, By
	ShieldBreak = "ShieldBreak",
	DeathBlast = "DeathBlast", -- explosão ao cair (Bombombini; 15/11/2026)
	Splash = "Splash", -- dano espalhado (cartas do Portal da Masmorra; 09/12/2026)
	Reflect = "Thorns",
}

export type Tally = {
	Dealt: { [string]: number },
	Taken: { [string]: number },
	Healed: { [string]: number },
	DealtBy: { [string]: { [string]: number } },
	HealedBy: { [string]: { [string]: number } }, -- Vida curada por fonte (HealSources)
}

-- Lado de um lutador: o Side do Units do roteiro (a Arena de 4 times também tem) ou a letra da chave
local function sideOf(script: any, key: string): string
	local unit = typeof(script.Units) == "table" and script.Units[key]
	return if unit and typeof(unit.Side) == "string" then unit.Side else string.sub(key, 1, 1)
end

local function add(list: { [string]: number }, key: string, amount: number)
	list[key] = (list[key] or 0) + amount
end

function BattleDamage.tally(script: any): Tally
	local result: Tally = { Dealt = {}, Taken = {}, Healed = {}, DealtBy = {}, HealedBy = {} }
	if typeof(script) ~= "table" or typeof(script.Events) ~= "table" then
		return result
	end
	-- Vida e escudo de cada um ao longo da luta (começa pelo Units do roteiro; cada evento traz o depois). O dano
	-- recebido E o causado param no que o alvo tinha (Vida + escudo): o golpe final não conta o que passou da Vida
	-- (14/11/2026, pedido do usuário).
	local hp: { [string]: number } = {}
	local shield: { [string]: number } = {}
	if typeof(script.Units) == "table" then
		for key, unit in script.Units do
			hp[key] = tonumber(unit.Hp) or tonumber(unit.MaxHp)
			shield[key] = 0
		end
	end
	local function after(key: any, event: any)
		if typeof(key) ~= "string" then
			return
		end
		if tonumber(event.Hp) then
			hp[key] = event.Hp
		end
		if tonumber(event.Shield) then
			shield[key] = event.Shield
		end
	end
	for _, event in script.Events do
		if event.T == "Heal" then
			local healer = event.Source or event.U
			local amount = tonumber(event.Amount)
			if typeof(healer) == "string" and amount and amount > 0 then
				add(result.Healed, healer, amount)
				local sources = result.HealedBy[healer] or {}
				result.HealedBy[healer] = sources
				add(sources, if typeof(event.From) == "string" then event.From else "Skill", amount)
			end
			after(event.U, event)
			continue
		elseif event.T == "Shield" then
			if typeof(event.U) == "string" and tonumber(event.Amount) then
				shield[event.U] = event.Amount
			end
			continue
		elseif event.T == "Revive" or event.T == "LevelUp" then
			-- LevelUp (Aura na hora, 15/11/2026): a Vida sobe junto com a Vida máxima, não é cura
			after(event.U, event)
			continue
		end
		local amount = tonumber(event.Dmg)
		if amount and amount > 0 then
			local by, target
			-- Pedaços do dano, na ordem em que o motor tira a Vida: { fonte, quanto }
			local parts = {
				{
					if event.T == "Poison"
						then "Poison"
						elseif event.True then "True"
						elseif event.Twin then "Basic" -- os dois golpes do ataque duplo (Morbura) são ataque básico
						elseif event.T == "DeathBlast" and event.Burst then "Martyr"
						else SOURCE_OF_KIND[event.T] or "Skill",
					amount,
				},
			}
			if event.T == "Burn" or event.T == "Poison" or event.T == "Scorch" then
				by, target = event.By, event.U
			else
				by, target = event.U, event.Target
				local maxHpHit, firstStrike = tonumber(event.MaxHpHit) or 0, tonumber(event.FirstStrike) or 0
				amount += maxHpHit + firstStrike
				-- Chamas de Goes (Pierced): sai do golpe; o que sobrar, da Jakalopita e depois do Julgamento
				local pierced = math.min(tonumber(event.Pierced) or 0, amount)
				local fromMain = math.min(pierced, parts[1][2])
				local fromMaxHp = math.min(pierced - fromMain, maxHpHit)
				parts[1][2] -= fromMain
				-- Mãos pesadas (carta): sai de dentro do golpe, na mesma proporção do que sobrou das Chamas
				local heavy = math.min(tonumber(event.Heavy) or 0, event.Dmg) / event.Dmg * parts[1][2]
				parts[1][2] -= heavy
				table.insert(parts, { "Heavy", heavy })
				table.insert(parts, { "Goes", pierced })
				table.insert(parts, { "Jakalopita", maxHpHit - fromMaxHp })
				table.insert(parts, { "Judgment", firstStrike - (pierced - fromMain - fromMaxHp) })
				-- Bolha (26/11/2026): o extra do golpe que estourou, em dano verdadeiro
				local popTrue = tonumber(event.PopTrue) or 0
				amount += popTrue
				table.insert(parts, { "True", popTrue })
			end
			local taken = amount
			if typeof(target) == "string" and hp[target] then
				taken = math.min(amount, math.max(0, hp[target] + (shield[target] or 0)))
			end
			if
				typeof(by) == "string"
				and typeof(target) == "string"
				and sideOf(script, by) ~= sideOf(script, target)
			then
				add(result.Dealt, by, taken)
				add(result.Taken, target, taken)
				local sources = result.DealtBy[by] or {}
				result.DealtBy[by] = sources
				local left = taken
				for _, part in parts do
					local counted = math.min(part[2], left)
					if counted > 0 then
						add(sources, part[1], counted)
						left -= counted
					end
				end
			elseif event.T == "Burn" and typeof(target) == "string" and by == nil then
				-- Queimadura de roteiro antigo (sem By): ainda conta como dano recebido
				add(result.Taken, target, taken)
			end
		end
		-- Depois do golpe: a Vida e o escudo de quem levou (na queimadura, U)
		after(if event.T == "Burn" or event.T == "Poison" or event.T == "Scorch" then event.U else event.Target, event)
	end
	return result
end

-- Fontes de um lutador com os números inteiros (só as que têm dano), para mandar à tela
function BattleDamage.rounded(sources: { [string]: number }?): { [string]: number }
	local result = {}
	for id, amount in sources or {} do
		local whole = math.floor(amount + 0.5)
		if whole > 0 then
			result[id] = whole
		end
	end
	return result
end

-- Linhas da tabela (Client/UI/DamageReport) dos lutadores que passam no filtro (pelo lado), na ordem da fila, com
-- Species/Stars/Level, os artefatos e o tamanho (balão da foto, Client/UI/FighterTip; 20/11/2026), o lado e os três números
local function rows(script: any, keep: (side: string) -> boolean): { any }
	local tally = BattleDamage.tally(script)
	local keys = {}
	if typeof(script) == "table" and typeof(script.Units) == "table" then
		for key, unit in script.Units do
			-- O boneco de treino (Espantalho da masmorra) não entra na tabela
			if keep(sideOf(script, key)) and not unit.Dummy then
				table.insert(keys, key)
			end
		end
	end
	table.sort(keys)
	local list = {}
	for _, key in keys do
		local unit = script.Units[key]
		table.insert(list, {
			Species = unit.Species,
			Stars = unit.Stars or 0,
			Mutation = unit.Mutation, -- Dourado (19/11/2026)
			Level = unit.Level or 1,
			Size = unit.Size,
			Artifacts = unit.Artifacts,
			BossName = unit.BossName,
			Side = sideOf(script, key),
			Damage = math.floor((tally.Dealt[key] or 0) + 0.5),
			DamageSources = BattleDamage.rounded(tally.DealtBy[key]),
			Taken = math.floor((tally.Taken[key] or 0) + 0.5),
			Healed = math.floor((tally.Healed[key] or 0) + 0.5),
			HealSources = BattleDamage.rounded(tally.HealedBy[key]),
		})
	end
	return list
end

-- Linhas de um lado de UMA luta (o seu time). PvP e Arena (evento) usam direto no cliente.
function BattleDamage.report(script: any, side: string): { any }
	return rows(script, function(other)
		return other == side
	end)
end

-- Linhas de todos os OUTROS lados da luta (os inimigos; na Arena de 4 times, os três outros; 20/11/2026, pedido do
-- usuário: botão ao lado da tabela que abre os inimigos)
function BattleDamage.enemies(script: any, side: string): { any }
	return rows(script, function(other)
		return other ~= side
	end)
end

return BattleDamage
]=]
SOURCES["src/shared/Brainrot/BlockModel.luau"] = [=[
-- Gerado por tools/battlesim/build_site: só a duração das animações (o site não leva os modelos 3D)
local LENGTHS = {
	["BombombiniGusini"] = { ["attack"] = 0.80000000000000004, ["idle"] = 4, ["run"] = 0.69999999999999996, ["walk"] = 1.1000000000000001 },
	["BurbaloniLuliloli"] = { ["attack"] = 0.69999999999999996, ["idle"] = 4, ["interact"] = 0.45000000000000001, ["power"] = 1, ["power_idle"] = 0, ["test"] = 0.69999999999999996, ["walk"] = 1 },
	["GlorboFruttodrillo"] = { ["attack"] = 0.55000000000000004, ["attack_grab"] = 0, ["bite"] = 0.55000000000000004, ["crouch"] = 0, ["grab_backwards_walk"] = 1, ["idle"] = 12, ["idle_2"] = 1.8500000000000001, ["interact"] = 0.40000000000000002, ["run"] = 0.69999999999999996, ["walk"] = 1 },
	["FrigoCamelo"] = { ["attack"] = 1.3, ["crouch"] = 0, ["idle"] = 12, ["interact"] = 0.5, ["run"] = 1, ["walk"] = 1 },
	["LiriliLarila"] = { ["attack"] = 0.65000000000000002, ["clock_idle"] = 0, ["idle"] = 7, ["run"] = 0.55000000000000004, ["walk"] = 0.55000000000000004, ["za_warudo"] = 1.25 },
	["PaPaPimPaPaPum"] = { ["attack"] = 0.78000000000000003, ["drum"] = 2.3999999999999999, ["gororoba"] = 1, ["idle"] = 4, ["run"] = 0.46000000000000002, ["walk"] = 0.71999999999999997 },
	["TungTungTungSahur"] = { ["attack"] = 0.55000000000000004, ["attack2"] = 0.80000000000000004, ["attack3"] = 1, ["aura"] = 2, ["crouch"] = 0, ["idle"] = 8, ["idle_2"] = 2, ["interact"] = 0.55000000000000004, ["laugh"] = 1, ["pose"] = 0, ["run"] = 0.65000000000000002, ["walk"] = 1 },
	["GiraffaCeleste"] = { ["attack"] = 0.80000000000000004, ["idle"] = 4, ["run"] = 0.55000000000000004, ["walk"] = 0.94999999999999996 },
	["Morangofanto"] = { ["attack"] = 0.71999999999999997, ["bounce"] = 2.3999999999999999, ["idle"] = 4, ["run"] = 0.52000000000000002, ["thump"] = 2.2999999999999998, ["walk"] = 0.84999999999999998 },
	["BobritoBandito"] = { ["attack"] = 0.68000000000000005, ["guard"] = 2.7999999999999998, ["idle"] = 4, ["run"] = 0.45000000000000001, ["walk"] = 0.75 },
	["TrulimeroTrulichina"] = { ["attack"] = 0.92000000000000004, ["idle"] = 4.7999999999999998, ["idle_stretch"] = 2.7999999999999998, ["run"] = 0.5, ["walk"] = 0.62 },
	["BallerinaCappuccina"] = { ["crouch"] = 0, ["crouch_walk"] = 1.5, ["idle"] = 4, ["idle_2"] = 2, ["interact"] = 0.5, ["parry"] = 0.64439999999999997, ["power"] = 1.05, ["run"] = 1, ["walk"] = 1 },
	["TralaleroTralala"] = { ["attack"] = 0.71999999999999997, ["dance"] = 1.2, ["idle"] = 4, ["run"] = 0.46000000000000002, ["surf"] = 1.5, ["walk"] = 0.59999999999999998 },
	["Morbura"] = { ["attack"] = 0.95999999999999996, ["idle"] = 4, ["idle_hair"] = 3.2999999999999998, ["idle_order"] = 3, ["idle_threat"] = 4.5999999999999996, ["run"] = 0.68000000000000005, ["walk"] = 0.95999999999999996 },
	["IndoAli"] = { ["attack"] = 1.1000000000000001, ["attack1"] = 1.1000000000000001, ["attack2"] = 1.1000000000000001, ["attack3"] = 1.1000000000000001, ["attack4"] = 1.1000000000000001, ["idle"] = 4, ["run"] = 0.5, ["twirl"] = 3.2000000000000002, ["walk"] = 0.80000000000000004 },
	["BonecaAmbalabu"] = { ["POSE"] = 0, ["POSE2"] = 0, ["crouch"] = 0, ["idle"] = 10, ["interact"] = 0.34999999999999998, ["power_idle"] = 0, ["power_in"] = 0.45000000000000001, ["power_walk"] = 0, ["run"] = 1.7, ["run_2"] = 1.7, ["walk"] = 0.55000000000000004 },
	["OdinDinDinDun"] = { ["attack"] = 0.68000000000000005, ["flex"] = 2, ["idle"] = 4, ["run"] = 0.5, ["walk"] = 0.81999999999999995 },
	["TrippiTroppi"] = { ["attack"] = 0.71999999999999997, ["confused"] = 2.3999999999999999, ["idle"] = 4, ["run"] = 0.41999999999999998, ["walk"] = 0.69999999999999996 },
	["ChimpanziniBananini"] = { ["attack"] = 0.25, ["crouch_walk"] = 0.59999999999999998, ["idle"] = 6, ["mid_air"] = 10, ["power"] = 1.1000000000000001, ["power_in"] = 1.1000000000000001, ["run"] = 0.94999999999999996, ["run_one"] = 0.5, ["run_two"] = 0.45000000000000001, ["walk"] = 1.1499999999999999, ["walk_one"] = 0.65000000000000002, ["walk_two"] = 0.45000000000000001 },
	["BrrBrrPatapim"] = { ["attack"] = 0.84999999999999998, ["hammer"] = 1.1000000000000001, ["idle"] = 2.3999999999999999, ["roar"] = 1.2, ["run"] = 0.54000000000000004, ["slam"] = 1.8, ["summon"] = 2.5, ["tap"] = 1.8, ["walk"] = 0.88 },
	["CappuccinoAssassino"] = { ["attack"] = 0.90000000000000002, ["idle"] = 1.7, ["parry"] = 0.84999999999999998, ["run"] = 0.40000000000000002, ["walk"] = 0.80000000000000004 },
	["LaVacaSaturnoSaturnita"] = { ["attack"] = 0.84999999999999998, ["idle"] = 4, ["orbit"] = 2.6000000000000001, ["run"] = 0.52000000000000002, ["walk"] = 0.88 },
	["PrrPrrAquapim"] = { ["ability"] = 1, ["attack"] = 0.65000000000000002, ["idle"] = 8, ["pose1"] = 0, ["run"] = 1, ["swim"] = 1, ["walk"] = 1 },
	["BombardiroCrocodilo"] = { ["crouch"] = 0, ["idle"] = 6, ["interact"] = 0.59999999999999998, ["power"] = 3, ["run"] = 4, ["walk"] = 2 },
	["BlueberriniOctopussini"] = { ["attack"] = 0.5, ["idle"] = 0, ["run"] = 0.69999999999999996, ["spell"] = 0.59999999999999998, ["walk"] = 1.5 },
}
local BlockModel = {}
function BlockModel.exists(id)
	return LENGTHS[id] ~= nil
end
function BlockModel.rig(id)
	local animations = {}
	for name, length in LENGTHS[id] or {} do
		animations[name] = { length = length }
	end
	return { animations = animations }
end
return BlockModel]=]
SOURCES["src/shared/Brainrot/BrainrotStats.luau"] = [=[
--[[
	BrainrotStats — contas de um brainrot (iguais no servidor e no cliente).

		BrainrotStats.get(brainrot)        → { Hp, Atk, Spd } finais
		BrainrotStats.breakdown(brainrot)  → de onde vem cada stat: { Hp = { Base, Talent, Bonus, Total }, ... }
		BrainrotStats.power(brainrot)      → Poder (número único que resume a força)
		BrainrotStats.powerOf(stats)       → Poder de stats já prontos (ex.: chefe da Torre)
		BrainrotStats.arenaPower(brainrot) → Poder nas lutas em tempo real (Arena Ranqueada, evento Arena, Arena amistosa)
		BrainrotStats.arenaPowerOf(stats)
		BrainrotStats.bestOrder(list)      → a mesma lista na melhor ordem de fila para lutar
		BrainrotStats.perfection(talentMax) → 0 a 1 (média dos tetos ÷ 100; 1 = todos no máximo)
		BrainrotStats.xpToNext(level)      → Aura para passar do nível `level` para o próximo
		BrainrotStats.xpCurve(level)       → a mesma conta sem o teto do nível máximo (Aura dos inimigos da Torre)
		BrainrotStats.income(brainrot)     → moedas por segundo exposto no terreno
		BrainrotStats.displayName(brainrot)

	Base do stat = Base da espécie × (1 + bônus das estrelas)   (a raridade já está na Base)
	Stat = Base × (1 + nível% + talento atual / 100), com nível% = BrainrotConfig.LevelStatBonus × (nível − 1)
	(05/11/2026: cada nível dá +2% da base; ex.: base 300, nível 28 (+54%) e talento 40 → 300 + 162 + 120 = 582)
	Em cima disso, o artefato soma a sua % desse total; o tamanho (12/11/2026; Config/SizeConfig: até +200%) soma a sua % da Base.
]]

local Config = script.Parent.Parent.Config
local ArtifactConfig = require(Config.ArtifactConfig)
local BattleTagConfig = require(Config.BattleTagConfig)
local CombatConfig = require(Config.CombatConfig)
local BrainrotConfig = require(Config.BrainrotConfig)
local RarityConfig = require(Config.RarityConfig)
local SizeConfig = require(Config.SizeConfig)
local MutationConfig = require(Config.MutationConfig)
local SpeciesConfig = require(Config.SpeciesConfig)
local Types = require(script.Parent.Parent.Types)

export type Stats = { Hp: number, Atk: number, Spd: number }
export type StatPart = {
	Base: number, -- o stat da espécie com as estrelas (sem nível e sem talento)
	Level: number, -- % que o nível soma (0.54 = +54%)
	LevelBonus: number, -- quanto o nível soma (Base × Level)
	Talent: number, -- talento atual, em %
	Bonus: number, -- quanto o talento soma (Base × Talent / 100)
	Artifact: number, -- % que o artefato soma no total (0.2 = +20%)
	ArtifactBonus: number, -- quanto o artefato soma
	Size: number, -- % que o tamanho soma no total (0.75 = +75%; Config/SizeConfig)
	SizeBonus: number, -- quanto o tamanho soma
	Mutation: number, -- % que a mutação soma (0.25 = +25%; Config/MutationConfig, Dourado)
	MutationBonus: number, -- quanto a mutação soma
	Total: number,
}
export type Breakdown = { Hp: StatPart, Atk: StatPart, Spd: StatPart }

local STAT_KEYS = { "Hp", "Atk", "Spd" }

local BrainrotStats = {}

BrainrotStats.Keys = STAT_KEYS

local function starBonus(stars: number): number
	return if stars > 0 then BrainrotConfig.StarBonus[math.min(stars, #BrainrotConfig.StarBonus)] else 0
end

local function talentOf(brainrot: Types.BrainrotData, key: string): number
	local talents = brainrot.Talents :: any
	return math.clamp(tonumber(talents and talents[key]) or 0, 0, BrainrotConfig.MaxTalent)
end

function BrainrotStats.breakdown(brainrot: Types.BrainrotData): Breakdown
	local species = SpeciesConfig.get(brainrot.Species)
	local result = {}
	for _, key in STAT_KEYS do
		local base = 0
		if species then
			base = math.floor((species.Base :: any)[key] * (1 + starBonus(brainrot.Stars)) + 0.5)
		end
		local levelShare = BrainrotConfig.LevelStatBonus * (math.max(1, brainrot.Level) - 1)
		local levelBonus = math.floor(base * levelShare + 0.5)
		local talent = talentOf(brainrot, key)
		local bonus = math.floor(base * talent / 100 + 0.5)
		local subtotal = base + levelBonus + bonus
		-- Tamanho: até +200% da BASE (12/11/2026, pedido do usuário: base 1000 com +200% = +2000)
		local size = SizeConfig.statShare((brainrot :: any).Size)
		local sizeBonus = math.floor(base * size + 0.5)
		-- Artefato: +% em cima de TUDO (17/11/2026, pedido do usuário; antes só base + nível + talento). As skills da
		-- árvore multiplicam o total depois (BattleService), e como é multiplicação o artefato vale sobre elas também
		-- Mutação (Dourado +25%, 19/11/2026, pedido do usuário): em cima de base + nível + talento + tamanho; o
		-- artefato vem depois e conta em cima dela
		local mutation = MutationConfig.statBonus(brainrot)
		local mutationBonus = math.floor((subtotal + sizeBonus) * mutation + 0.5)
		local artifact = ArtifactConfig.statBonusOf(brainrot, key)
		local artifactBonus = math.floor((subtotal + sizeBonus + mutationBonus) * artifact + 0.5)
		result[key] = {
			Base = base,
			Level = levelShare,
			LevelBonus = levelBonus,
			Talent = talent,
			Bonus = bonus,
			Artifact = artifact,
			ArtifactBonus = artifactBonus,
			Size = size,
			SizeBonus = sizeBonus,
			Mutation = mutation,
			MutationBonus = mutationBonus,
			Total = subtotal + artifactBonus + sizeBonus + mutationBonus,
		}
	end
	return result :: Breakdown
end

function BrainrotStats.get(brainrot: Types.BrainrotData): Stats
	local parts = BrainrotStats.breakdown(brainrot)
	return { Hp = parts.Hp.Total, Atk = parts.Atk.Total, Spd = parts.Spd.Total }
end

-- Poder = √(Vida × Ataque × Velocidade), para as lutas por turnos (Torre, Abismo, Chefão, PvP Solo, Duelo): lá quem
-- tem o dobro de Velocidade age duas vezes mais, então o tempo para matar o outro = Vida dele ÷ (Ataque × Velocidade) e
-- vence quem tem o maior Vida × Ataque × Velocidade. Conferido em 06/12/2026 (pedido do usuário) com lutas sem
-- habilidade, sem crítico, sem sorteio e sem morte súbita: acerta 95% (o resto é o número de golpes ser inteiro;
-- lune run tools/battlesim/power_check).
function BrainrotStats.powerOf(stats: Stats): number
	return math.floor(math.sqrt(math.max(0, stats.Hp * stats.Atk * stats.Spd)) + 0.5)
end

function BrainrotStats.power(brainrot: Types.BrainrotData): number
	return BrainrotStats.powerOf(BrainrotStats.get(brainrot))
end

-- Poder nas lutas em tempo real (06/12/2026, pedido do usuário: Velocidade sem Ataque não pode dar Poder alto): lá os
-- ataques por segundo sobem pouco com a Velocidade (CombatConfig.attackInterval: 0,75/s parado, +0,25/s a cada 500),
-- então conta = √(Vida × Ataque × ataques/s × PowerSpeed). Igual ao Poder de sempre na Velocidade PowerSpeed (1/s).
-- Acerta 96% nas lutas só de stats; o √(Vida × Ataque × Velocidade) acertava 82–90% lá (power_check)
function BrainrotStats.arenaPowerOf(stats: Stats): number
	local perSecond = 1 / CombatConfig.attackInterval(stats.Spd)
	local scale = CombatConfig.RealtimeAttack.PowerSpeed
	return math.floor(math.sqrt(math.max(0, stats.Hp * stats.Atk * perSecond * scale)) + 0.5)
end

function BrainrotStats.arenaPower(brainrot: Types.BrainrotData): number
	return BrainrotStats.arenaPowerOf(BrainrotStats.get(brainrot))
end

-- Todas as ordens possíveis de uma lista pequena (até 3 itens = 6 ordens)
local function permutations<T>(list: { T }): { { T } }
	if #list <= 1 then
		return { table.clone(list) }
	end
	local result = {}
	for index, item in list do
		local rest = table.clone(list)
		table.remove(rest, index)
		for _, tail in permutations(rest) do
			table.insert(tail, 1, item)
			table.insert(result, tail)
		end
	end
	return result
end

-- Melhor ordem da fila (posição 1 = frente, que apanha primeiro): a de maior
-- F = soma de (Ataque × Velocidade) × (Vida dele + de quem está na frente). Na prática: Tanque na frente.
-- Ranged (Indo Ali, BattleTagConfig) sempre no fim: só valem as ordens em que ninguém fica atrás dele (16/12/2026, pedido
-- do usuário)
function BrainrotStats.bestOrder(list: { Types.BrainrotData }): { Types.BrainrotData }
	local best, bestScore = list, -1
	for _, order in permutations(list) do
		local score, shield = 0, 0
		local rangedBefore, valid = false, true
		for _, brainrot in order do
			local stats = BrainrotStats.get(brainrot)
			shield += stats.Hp
			score += stats.Atk * stats.Spd * shield
			local ranged = BattleTagConfig.has(brainrot.Species, "Ranged")
			if rangedBefore and not ranged then
				valid = false
			end
			rangedBefore = rangedBefore or ranged
		end
		if valid and score > bestScore then
			best, bestScore = order, score
		end
	end
	return best
end

-- Média dos TETOS de talento sobre o máximo possível (06/11/2026, pedido do usuário): 50/50/50 = 50%, 100/100/100 =
-- 100%. Antes contava a partir do mínimo sorteável (20), e 50/50/50 aparecia como 38%.
function BrainrotStats.perfection(talentMax: Types.Talents?): number
	if not talentMax then
		return 0
	end
	local high = BrainrotConfig.TalentMaxMax
	local sum = (talentMax.Hp or 0) + (talentMax.Atk or 0) + (talentMax.Spd or 0)
	return math.clamp(sum / (3 * high), 0, 1)
end

-- A curva de XP sem o teto: quanto custaria passar do nível `level` para o próximo, mesmo no máximo (13/11/2026: a
-- Aura dos inimigos da Torre conta "do 200 para o 201", que não existe)
function BrainrotStats.xpCurve(level: number): number
	return math.floor(
		BrainrotConfig.XpBase + BrainrotConfig.XpScale * (math.max(1, level) - 1) ^ BrainrotConfig.XpExponent
	)
end

-- Aura (XP) para passar do nível `level` para o próximo (math.huge no nível máximo)
function BrainrotStats.xpToNext(level: number): number
	if level >= BrainrotConfig.MaxLevel then
		return math.huge
	end
	return BrainrotStats.xpCurve(level)
end

function BrainrotStats.income(brainrot: Types.BrainrotData): number
	local species = SpeciesConfig.get(brainrot.Species)
	if not species then
		return 0
	end
	return RarityConfig.get(species.Rarity).Income * (1 + BrainrotConfig.IncomePerLevel * (brainrot.Level - 1))
end

function BrainrotStats.displayName(brainrot: Types.BrainrotData): string
	local species = SpeciesConfig.get(brainrot.Species)
	return if species then species.Name else brainrot.Species
end

return BrainrotStats
]=]
SOURCES["src/shared/Brainrot/ChargeRules.luau"] = [=[
--[[
	ChargeRules — as "cargas" das habilidades (30/11/2026, pedido do usuário: todo brainrot que carrega a habilidade
	batendo ou apanhando mostra as bolinhas embaixo da barra de vida, como a Mordida Suculenta do Glorbo, e o texto fala
	em cargas do mesmo jeito).

		ChargeRules.info(efeitos) → Info? (a primeira habilidade com cargas da lista, na ordem de KINDS)
		ChargeRules.periodCount(info, ataques) → cargas depois de `ataques` ataques (Kind "Period")
		ChargeRules.start(info) → cargas no começo da luta

	Kinds (todas no modelo do Glorbo: Need cargas = o PRÓXIMO ataque é a habilidade, ou ela sai na hora):
	  Hit    — cada golpe levado dá uma (HitCharge do Glorbo; Bubble do Aquapim com Need, começa com StartCharges)
	  Hurt   — levar dano dá a única carga (Pirueta da Ballerina, HurtCharge)
	  Shell  — golpe dado ou levado dá uma; com Need, o próximo entra no coco (Casca de Coco do Burbaloni, Every − 1)
	  Dealt  — golpe dado dá uma; com Need, o próximo também cura (Nadadeiras do Trulimero, HealEveryHits Dealt, Every − 1)
	  Period — habilidade a cada Period ataques (padrão de ataques com UM passo especial, NUKE, Za Warudo, onda do Orcalero,
	           escudo do Frigo): cada ataque normal dá uma; Need = Period − 1; o passo especial no 1º ataque = começa cheio

	Só a habilidade da espécie conta: efeito com Name (artefato) ou Silent (árvore de skills) fica de fora.
	O motor (Server/Combat/BattleEngine syncCharge) manda as cargas na tela; o PassiveText usa {charges} e {chargesStart}.
]]

local ChargeRules = {}

export type Info = {
	Kind: string,
	Need: number,
	Start: number,
	Period: number?, -- Kind "Period": a habilidade sai nos ataques Phase, Phase + Period, ...
	Phase: number?,
	Every: number?, -- Kind "Dealt"/"Shell": a conta do motor (Need = Every − 1)
}

-- Ordem de procura (uma habilidade com cargas por brainrot)
ChargeRules.Kinds = {
	"HitCharge",
	"Bubble",
	"HurtCharge",
	"CocoShell",
	"HealEveryHits",
	"AttackPattern",
	"OpeningStrike",
	"TimeStop",
	"ExtraAttack",
	"TeamShieldEvery",
} :: { string }

local function own(effect: any): boolean
	return effect.Name == nil and not effect.Silent
end

local function period(periodLength: number, phase: number): Info?
	if periodLength < 2 then
		return nil
	end
	local info: Info = { Kind = "Period", Need = periodLength - 1, Start = 0, Period = periodLength, Phase = phase }
	info.Start = ChargeRules.periodCount(info, 0)
	return info
end

-- Cargas de um efeito (nil = não tem cargas)
local function of(effect: any): Info?
	local kind = effect.Type
	if kind == "HitCharge" or (kind == "Bubble" and effect.Need) then
		local need = effect.Need or 3
		return { Kind = "Hit", Need = need, Start = math.min(effect.StartCharges or 0, need) }
	elseif kind == "HurtCharge" then
		return { Kind = "Hurt", Need = 1, Start = 0 }
	elseif kind == "CocoShell" and (effect.Every or 2) >= 2 then
		return { Kind = "Shell", Need = (effect.Every or 2) - 1, Start = 0, Every = effect.Every or 2 }
	elseif kind == "HealEveryHits" and effect.Dealt and (effect.Every or 0) >= 2 then
		return { Kind = "Dealt", Need = effect.Every - 1, Start = 0, Every = effect.Every }
	elseif kind == "AttackPattern" and effect.Repeat and typeof(effect.Pattern) == "table" then
		-- Só padrão com UM passo especial (Garamararam alterna dois: não é carga)
		local special = nil
		for index, step in effect.Pattern do
			if next(step) ~= nil then
				if special then
					return nil
				end
				special = index
			end
		end
		return if special then period(#effect.Pattern, special) else nil
	elseif kind == "OpeningStrike" and (effect.Every or 0) > 0 then
		return period(effect.Every, 1)
	elseif kind == "TimeStop" and (effect.Every or 0) > 0 then
		return period(effect.Every, if effect.First then 1 else effect.Every)
	elseif kind == "ExtraAttack" and (effect.Every or 0) > 0 then
		return period(effect.Every, 1)
	elseif kind == "TeamShieldEvery" and (effect.Every or 0) > 0 then
		return period(effect.Every, effect.Every)
	end
	return nil
end

-- Lista de efeitos (Passive.Effects, ou os do brainrot na luta) → a habilidade com cargas
function ChargeRules.info(effects: { any }): Info?
	for _, kind in ChargeRules.Kinds do
		for _, effect in effects do
			if typeof(effect) == "table" and effect.Type == kind and own(effect) then
				local info = of(effect)
				if info then
					return info
				end
			end
		end
	end
	return nil
end

-- Kind "Period": cargas depois de `attacks` ataques = Need − ataques normais que faltam até o próximo especial
function ChargeRules.periodCount(info: Info, attacks: number): number
	local length = info.Period or 1
	local remaining = ((info.Phase or 1) - 1 - attacks) % length
	return info.Need - remaining
end

return ChargeRules
]=]
SOURCES["src/shared/Brainrot/ComboTiming.luau"] = [=[
--[[
	ComboTiming — quando sai cada pancada de uma sequência (as 3 do Tung), pelas animações de verdade do modelo
	(07/11/2026: na briga as 3 saíam a cada 0,3 s e uma animação cortava a outra).

		ComboTiming.offset(speciesId, hit) → segundos depois da 1ª pancada em que a pancada `hit` acerta
		ComboTiming.starts(speciesId, hits) → { [hit] = segundos depois do começo da 1ª animação em que cada uma começa }
		ComboTiming.settle(speciesId, hit, linger?) → segundos depois da pancada `hit` até o próximo golpe poder SAIR: o resto
		                                       da animação dela (no máximo `linger`; depois disso ela é cortada) + a hora da
		                                       pancada do golpe 1; 0 sem animação

	As animações tocam uma atrás da outra (Config/BlockAnimConfig: Attacks[n] = { Name, Hit }): a pancada n acerta no
	começo da animação n + Hit dela. Sem animação de golpe, cai no ritmo fixo (BrawlConfig.Skills.ComboGap).
]]

local Shared = script.Parent.Parent
local BlockAnimConfig = require(Shared.Config.BlockAnimConfig)
local BrawlConfig = require(Shared.Config.BrawlConfig)
local BlockModel = require(script.Parent.BlockModel)

local ComboTiming = {}

local function length(speciesId: string, name: string): number?
	if not BlockModel.exists(speciesId) then
		return nil
	end
	local animation = BlockModel.rig(speciesId).animations[name]
	return animation and animation.length
end

-- Começo de cada animação da sequência (a 1ª em 0)
function ComboTiming.starts(speciesId: string, hits: number): { number }?
	local config = BlockAnimConfig.get(speciesId)
	local attacks = config and config.Attacks
	if not attacks or #attacks < hits then
		return nil
	end
	local result = { 0 }
	for hit = 2, hits do
		local previous = length(speciesId, attacks[hit - 1].Name)
		if not previous then
			return nil
		end
		result[hit] = result[hit - 1] + previous
	end
	return result
end

function ComboTiming.offset(speciesId: string, hit: number): number
	if hit <= 1 then
		return 0
	end
	local starts = ComboTiming.starts(speciesId, hit)
	local attacks = (BlockAnimConfig.get(speciesId) or {}).Attacks
	if not starts or not attacks then
		return (hit - 1) * BrawlConfig.Skills.ComboGap
	end
	return starts[hit] + attacks[hit].Hit - attacks[1].Hit
end

-- 25/11/2026 (bug do usuário: na Arena o 1º ataque normal depois do combo do Tung começava 0,07 s depois da 3ª
-- pancada e cortava o "attack3", parecendo que só vinha UM ataque normal antes do próximo combo). No mesmo dia, pedido
-- do usuário: a animação da última pancada fica no máximo `linger` s depois dela e então o próximo golpe já começa
function ComboTiming.settle(speciesId: string, hit: number, linger: number?): number
	local attacks = (BlockAnimConfig.get(speciesId) or {}).Attacks
	local step = attacks and attacks[hit]
	local total = step and length(speciesId, step.Name)
	if not step or not total then
		return 0
	end
	local rest = math.max(0, total - step.Hit)
	return (if linger then math.min(rest, linger) else rest) + attacks[1].Hit
end

return ComboTiming
]=]
SOURCES["src/shared/Brainrot/DotBatch.luau"] = [=[
--!strict
-- Danos por turno juntos (13/12/2026, pedido do usuário: lutas com muito veneno e fogo ficavam paradas mostrando um
-- tick de cada vez). Queimadura, queimadura em acúmulos e veneno seguidos no roteiro saem todos ao mesmo tempo na tela,
-- com uma espera só no fim (a maior do pacote). No meio do pacote podem vir eventos leves que o tick solta (roubo de
-- vida de quem envenenou/queimou, carga, fim de status) sem quebrar o pacote. Uma queda (Death) quebra: tem a animação
-- e a fila andando.
-- Usado pela tela da luta (BattleController) e pela conta da duração no servidor (BattleEngine), para as duas baterem.

local CombatConfig = require(script.Parent.Parent.Config.CombatConfig)

local DotBatch = {}

local DOTS = { Burn = true, Scorch = true, Poison = true }
-- Eventos que podem ficar no meio de um pacote sem quebrar
local LIGHT = { Burn = true, Scorch = true, Poison = true, Heal = true, Charge = true, Expire = true }

local function timeOf(event: { [string]: any }): number
	return (CombatConfig.EventTime :: any)[event.T] or 0
end

-- Espera depois do evento `index`: nil = fora de um pacote (espera de sempre); 0 = no meio (sem espera); senão a maior
-- espera do pacote inteiro (o último evento dele)
function DotBatch.wait(events: { { [string]: any } }, index: number): number?
	local event = events[index]
	if not event or not LIGHT[event.T] then
		return nil
	end
	-- Começo do pacote: volta enquanto for evento leve
	local first = index
	while first > 1 and LIGHT[events[first - 1].T] do
		first -= 1
	end
	-- Fim do pacote
	local last = index
	while events[last + 1] and LIGHT[events[last + 1].T] do
		last += 1
	end
	local dots = 0
	for i = first, last do
		if DOTS[events[i].T] then
			dots += 1
		end
	end
	if dots < 2 then
		return nil -- um tick só: igual a antes
	end
	if index < last then
		return 0
	end
	local longest = 0
	for i = first, last do
		longest = math.max(longest, timeOf(events[i]))
	end
	return longest
end

return DotBatch
]=]
SOURCES["src/shared/Brainrot/PassivePower.luau"] = [=[
--[[
	PassivePower — as habilidades crescem com as estrelas (13/11/2026, pedido do usuário): cada estrela deixa a
	habilidade CombatConfig.PassiveStarBonus (50%) mais forte, somando (0★ = 1x, 1★ = 1,5x, 2★ = 2x, 3★ = 2,5x).

		PassivePower.factor(estrelas)                → 1 + 0,5 × estrelas
		PassivePower.effects(espécie, estrelas)      → os Effects da passiva já crescidos (cópia, guardada em cache)
		PassivePower.passive(espécie, estrelas)      → a Passive inteira com esses Effects (para PassiveText.describe)

	O que cresce:
	  - chances (Chance, até PassiveMaxChance) e dano (Multiplier, FinalMultiplier, CounterPercent, BreakDamage,
	    NextAttackBonus, Vulnerable), cura do padrão (HealPercent);
	  - o Percent dos efeitos de defesa e cura: redução de dano (até PassiveMaxReduction), espinhos, roubo de vida,
	    escudos, curas, queimadura e a Vida da Revive. Redução POR CHANCE (Escudo Romano do Bombicus): só a chance cresce.
	Melhoria própria: efeito com StarThresholds troca as marcas de Vida pela lista da estrela (Pot Hotspot: 1★ 33/66%,
	2★ 25/50/75%, 3★ 20/40/60/80%). StarAdd = { Campo = n } soma n por estrela num número (o Cappuccino usou para +1 recarga
	da esquiva por ★ e largou no mesmo dia, 15/11/2026; nenhum usa agora).
	O que NÃO cresce: efeitos como lentidão/enfraquecimento (Percent do Debuff), bônus de Velocidade (SpeedBonus), fúria
	(PerTurn/Max e Fury), turnos, contagens. A MENOS que a habilidade não tenha mais nada que cresça: aí esses crescem
	(La Vaca: lentidão; Odin: fúria; Tracotucotulu: arrancada). Habilidade sem nenhum número que cresça fica igual
	(Ta Ta Ta Sahur).
	Só a passiva da espécie cresce; árvore de skills e artefatos não.
]]

local CombatConfig = require(script.Parent.Parent.Config.CombatConfig)

local PassivePower = {}

-- Crescem em qualquer efeito (chances e dano)
local ALWAYS = {
	Chance = true,
	Multiplier = true,
	FinalMultiplier = true,
	CounterPercent = true,
	BreakDamage = true,
	BreakHpDamage = true, -- 16/11/2026: Shield, fração da Vida máxima
	NextAttackBonus = true,
	Vulnerable = true,
	HealPercent = true,
	OwnHpDamage = true, -- THUMP do Morangofanto (16/12/2026): dano pela Vida máxima dele
	FarPercent = true, -- Pedrada na Arena (16/12/2026): dano a mais em quem não está perto
	HitShare = true, -- cada golpe do ataque duplo (Morbura, 23/12/2026): fração do Ataque
	PopBonus = true, -- Bolha (26/11/2026): dano a mais do golpe que estoura
}

-- Tipos em que o Percent é defesa, cura ou dano (cresce sempre)
local PERCENT_TYPES = {
	DamageReduction = true,
	Reflect = true,
	Lifesteal = true,
	Shield = true,
	TeamShield = true,
	TeamShieldEvery = true,
	HealPerTurn = true,
	TeamHeal = true,
	TurnHealAlly = true, -- cura o aliado mais ferido no começo do turno (Giraffa Celeste, 17/11/2026)
	HealEveryHits = true, -- cura a cada N ataques (Trulimero, 14/11/2026)
	Burn = true,
	Revive = true,
	BackShot = true, -- dano a mais por brainrot no caminho da pedra (Indo Ali, 16/12/2026)
	ShieldBreak = true, -- quebra do escudo máximo do alvo a cada golpe (Tung, 08/12/2026)
	CocoShell = true, -- redução de dano da Casca de Coco (Burbaloni, 19/11/2026; teto PassiveMaxReduction)
}

-- Só crescem quando a habilidade não tem mais nada que cresça
local FALLBACK = { SpeedBonus = true, PerTurn = true, Max = true }

local cache: { [string]: { any } } = {}
local grew: { [string]: boolean } = {} -- espécie → os +50% mudaram algum número

function PassivePower.factor(stars: number?): number
	return 1 + CombatConfig.PassiveStarBonus * math.max(0, stars or 0)
end

local function grows(kind: string, field: string, fallback: boolean, source: { [any]: any }): boolean
	if ALWAYS[field] then
		return true
	end
	-- Bloqueio por chance (Escudo Romano do Bombicus; pedido do usuário): só a chance cresce, não o quanto bloqueia
	if field == "Percent" and kind == "DamageReduction" and (source.Chance or 1) < 1 then
		return false
	end
	if field == "Percent" then
		return PERCENT_TYPES[kind] == true or (fallback and kind == "Debuff")
	end
	-- Escudo da Casca de Coco cresce junto (08/12/2026; eram os espinhos, Thorns)
	if (field == "Shield" or field == "Thorns") and kind == "CocoShell" then
		return true
	end
	return fallback and FALLBACK[field] == true
end

local function capped(kind: string, field: string, value: number): number
	if field == "Chance" then
		return math.min(value, CombatConfig.PassiveMaxChance)
	elseif field == "Percent" and (kind == "DamageReduction" or kind == "Debuff" or kind == "CocoShell") then
		return math.min(value, CombatConfig.PassiveMaxReduction)
	end
	return value
end

-- Cópia funda de um efeito (ou passo do padrão) com os números crescidos; changed.n conta o que mudou
local function scale(source: { [any]: any }, kind: string, factor: number, fallback: boolean, changed: { n: number })
	local copy = {}
	for key, value in source do
		if typeof(value) == "table" then
			copy[key] = scale(value, if key == "Debuff" then "Debuff" else kind, factor, fallback, changed)
		elseif typeof(value) == "number" and typeof(key) == "string" and grows(kind, key, fallback, source) then
			local grown = capped(kind, key, value * factor)
			-- Nunca diminui (uma chance acima do teto continua como estava)
			grown = math.max(grown, value)
			if grown ~= value then
				changed.n += 1
			end
			copy[key] = grown
		else
			copy[key] = value
		end
	end
	return copy
end

local function scaleAll(effects: { any }, factor: number, fallback: boolean): ({ any }, number)
	local changed = { n = 0 }
	local list = {}
	for index, effect in effects do
		list[index] = scale(effect, effect.Type or "", factor, fallback, changed)
	end
	return list, changed.n
end

-- Effects da passiva da espécie com as estrelas (species = a tabela do SpeciesConfig)
function PassivePower.effects(species: any, stars: number?): { any }
	local count = math.max(0, math.floor(stars or 0))
	local effects = species.Passive.Effects
	if count == 0 then
		return effects
	end
	local key = `{species.Id}:{count}`
	local cached = cache[key]
	if cached then
		return cached
	end
	local factor = PassivePower.factor(count)
	local list, changed = scaleAll(effects, factor, false)
	if changed == 0 then
		list, changed = scaleAll(effects, factor, true)
	end
	grew[species.Id] = changed > 0
	-- Melhoria própria por estrela (StarThresholds do Sem Sinal do Pot Hotspot): troca as marcas de Vida inteiras
	for _, effect in list do
		local byStars = effect.StarThresholds
		if byStars then
			effect.Thresholds = table.clone(byStars[math.min(count, #byStars)] or effect.Thresholds)
		end
		-- Soma por estrela (StarAdd do Golpe Ninja do Cappuccino: +1 recarga da esquiva por ★)
		for field, add in effect.StarAdd or {} do
			if typeof(effect[field]) == "number" then
				effect[field] += add * count
			end
		end
	end
	cache[key] = list
	return list
end

-- Sem Sinal (LowHpRush): a Vida (fração) passou para baixo de alguma marca ainda não usada? Marca em `crossed` (índice
-- da marca → true) todas as que passou de uma vez e retorna true se passou de alguma (um golpe que atravessa duas
-- marcas dá um turno só). rearm = marca que a Vida voltou a superar fica pronta de novo (briga: cura no terreno).
function PassivePower.crossThresholds(
	effect: any,
	crossed: { [number]: boolean },
	share: number,
	rearm: boolean?
): boolean
	local fired = false
	for index, mark in effect.Thresholds or { effect.Threshold or 0.5 } do
		if share < mark then
			if not crossed[index] then
				crossed[index] = true
				fired = true
			end
		elseif rearm then
			crossed[index] = nil
		end
	end
	return fired
end

-- Os números da habilidade crescem os +50% por estrela? (falso: Ta Ta Ta Sahur, que não tem número que cresça, e
-- Pot Hotspot, que tem melhoria própria). A mochila só escreve "+X% pelas estrelas" quando é verdade.
function PassivePower.growsWithStars(species: any): boolean
	if grew[species.Id] == nil then
		PassivePower.effects(species, 1)
	end
	return grew[species.Id] == true
end

-- A passiva inteira (nome, textos, Fx) com os Effects crescidos
function PassivePower.passive(species: any, stars: number?): any
	if math.max(0, math.floor(stars or 0)) == 0 then
		return species.Passive
	end
	local copy = table.clone(species.Passive)
	copy.Effects = PassivePower.effects(species, stars)
	return copy
end

return PassivePower
]=]
SOURCES["src/shared/Brainrot/PassiveText.luau"] = [=[
--[[
	PassiveText — o texto das habilidades sai dos NÚMEROS dos efeitos (pedido do usuário, 06/11/2026): mudar um
	Multiplier/Chance no SpeciesConfig muda o texto sozinho (no futuro as habilidades vão crescer com as estrelas).

		PassiveText.describe(species.Passive) → "15% de chance de uma onda ... com 0.6x o dano."

	Na Description, cada {caminho} vira o valor do efeito:
	  {1.Chance}                    → Effects[1].Chance
	  {1.Pattern.3.FinalMultiplier} → Effects[1].Pattern[3].FinalMultiplier
	  {1.Pattern#}                  → quantos itens tem Effects[1].Pattern
	Formato pelo nome do campo: dano (Multiplier, FinalMultiplier, CounterPercent, BreakDamage) = "1.5x";
	contagens (Turns, Every, Hits...) = número; o resto (Chance, Percent...) = porcentagem ("15%").
	Caminho que não existe fica como está ({...}), para dar para ver o erro.

	Versão da arena (13/11/2026, pedido do usuário): PassiveText.describe(passive, true) usa o ArenaDescription (se não
	tiver, o Description). Nele, {1.Turns:s} = turnos × ArenaBattleConfig.TurnSeconds ("8 s") e {turn} = um turno ("4 s").

	Cargas (30/11/2026, Shared/Brainrot/ChargeRules): {charges} = quantas cargas a habilidade precisa e {chargesStart} =
	com quantas começa (as mesmas bolinhas da tela da luta).
]]

local ArenaBattleConfig = require(script.Parent.Parent.Config.ArenaBattleConfig)
local ChargeRules = require(script.Parent.ChargeRules)

local PassiveText = {}

local DAMAGE = { Multiplier = true, FinalMultiplier = true, CounterPercent = true, BreakDamage = true }
local COUNT = {
	Turns = true,
	Every = true,
	Actions = true,
	Uses = true,
	Chain = true,
	Recharges = true,
	Hits = true,
	StunTurns = true,
	StartCharges = true, -- cargas do começo da Bolha (29/11/2026)
	ArenaSeconds = true, -- Bolha na Arena (26/11/2026): segundos
	Need = true, -- cargas da Mordida Suculenta (HitCharge, 28/11/2026)
	SoloFinish = true, -- aliados vivos da Mordida Suculenta (28/11/2026)
	MaxStacks = true, -- acúmulos do Veneno (06/12/2026)
}

-- Até 2 casas decimais, sem zeros sobrando: 1 → "1", 0.45 → "0.45", 2.50 → "2.5"
local function number(value: number): string
	local text = string.format("%.2f", value)
	text = string.gsub(text, "0+$", "")
	text = string.gsub(text, "%.$", "")
	return text
end

function PassiveText.format(field: string, value: number): string
	if DAMAGE[field] then
		return number(value) .. "x"
	elseif COUNT[field] then
		return number(value)
	end
	return number(value * 100) .. "%"
end

local function resolve(effects: { any }, path: string): string?
	if path == "charges" or path == "chargesStart" then
		local info = ChargeRules.info(effects)
		return if info then tostring(if path == "charges" then info.Need else info.Start) else nil
	end
	-- Arena: "{caminho:s}" = o número de turnos em segundos
	local seconds = string.sub(path, -2) == ":s"
	if seconds then
		path = string.sub(path, 1, -3)
	end
	local count = string.sub(path, -1) == "#"
	if count then
		path = string.sub(path, 1, -2)
	end
	local node: any = effects
	local last = ""
	for segment in string.gmatch(path, "[^%.]+") do
		if typeof(node) ~= "table" then
			return nil
		end
		local index = tonumber(segment)
		node = if index then node[index] else node[segment]
		last = segment
	end
	if count then
		return if typeof(node) == "table" then tostring(#node) else nil
	end
	if seconds then
		return if typeof(node) == "number" then number(node * ArenaBattleConfig.TurnSeconds) .. " s" else nil
	end
	-- Lista de números (marcas de Vida do Pot Hotspot): "25%, 50% e 75%"
	if typeof(node) == "table" and typeof(node[1]) == "number" then
		local parts = {}
		for _, value in node do
			table.insert(parts, PassiveText.format(last, value))
		end
		if #parts == 1 then
			return parts[1]
		end
		local lastPart = table.remove(parts) :: string
		return table.concat(parts, ", ") .. " e " .. lastPart
	end
	return if typeof(node) == "number" then PassiveText.format(last, node) else nil
end

-- Pedaços do texto (17/11/2026, pedido do usuário; desenhados pelo Client/UI/PassiveLabel): { Text, Damage? }.
-- Damage = o multiplicador do Ataque de um marcador de dano ({1.Multiplier}...), para o balão com o dano em números
-- MaxHp = a fração da Vida máxima DELE (escudo, cura, voltar à vida), para o balão com a conta em números
export type Segment = { Text: string, Damage: number?, MaxHp: number? }

-- Efeitos cujo Percent é da Vida máxima de quem tem a habilidade (BattleEngine)
local OWN_MAX_HP = {
	Shield = true,
	TeamShield = true,
	TeamShieldEvery = true,
	TeamHeal = true,
	TurnHealAlly = true,
	HealPerTurn = true,
	HealEveryHits = true,
	Revive = true,
}

function PassiveText.segments(
	passive: { Description: string, ArenaDescription: string?, Effects: { any } },
	arena: boolean?
): { Segment }
	local source = if arena and passive.ArenaDescription then passive.ArenaDescription else passive.Description
	local list: { Segment } = {}
	local position = 1
	while true do
		local first, last, path = string.find(source, "{([%w%.#:]+)}", position)
		if not first then
			break
		end
		if first > position then
			table.insert(list, { Text = string.sub(source, position, first - 1) })
		end
		local text = if path == "turn"
			then number(ArenaBattleConfig.TurnSeconds) .. " s"
			else resolve(passive.Effects, path)
		local field = string.match(path, "([%a]+)$")
		local node: any = passive.Effects
		local effect: any = nil -- o efeito (Effects[N]) do caminho
		for segment in string.gmatch(path, "[^%.]+") do
			node = if typeof(node) == "table" then node[tonumber(segment) or segment] else nil
			effect = effect or node
		end
		local value = if typeof(node) == "number" then node else nil
		local damage, maxHp = nil, nil
		if field and DAMAGE[field] then
			damage = value
		elseif
			field == "HealPercent"
			or field == "OwnHpDamage"
			or (field == "Percent" and typeof(effect) == "table" and OWN_MAX_HP[effect.Type] and not effect.OwnMaxHp)
		then
			maxHp = value -- % da Vida máxima de quem tem a habilidade
		end
		table.insert(list, { Text = text or string.sub(source, first, last), Damage = damage, MaxHp = maxHp })
		position = last + 1
	end
	if position <= #source then
		table.insert(list, { Text = string.sub(source, position) })
	end
	return list
end

-- Habilidade do PRÓPRIO Super chefe (21/11/2026, pedido do usuário): sem os parágrafos que falam de "Super chefe"
-- (ex.: Cappuccino "Em Super chefes, o revide causa metade do dano"), que valem para quem bate NELE, não para ele
-- (BattleEngine riposte: a metade só quando quem leva o revide é o Super chefe)
function PassiveText.asSuperBoss(passive: any): any
	local copy = table.clone(passive)
	for _, field in { "Description", "ArenaDescription" } do
		local source = passive[field]
		if typeof(source) == "string" then
			local kept = {}
			for _, paragraph in string.split(source, "\n\n") do
				if not string.find(string.lower(paragraph), "super chefe", 1, true) then
					table.insert(kept, paragraph)
				end
			end
			copy[field] = table.concat(kept, "\n\n")
		end
	end
	return copy
end

function PassiveText.describe(
	passive: { Description: string, ArenaDescription: string?, Effects: { any } },
	arena: boolean?
): string
	local source = if arena and passive.ArenaDescription then passive.ArenaDescription else passive.Description
	local turn = number(ArenaBattleConfig.TurnSeconds) .. " s"
	local text = string.gsub(source, "{([%w%.#:]+)}", function(path: string)
		if path == "turn" then
			return turn
		end
		return resolve(passive.Effects, path)
	end)
	-- Marcas de itálico (<i>...</i>, só o PassiveLabel desenha): fora do texto simples
	text = string.gsub(string.gsub(text, "<i>", ""), "</i>", "")
	return text
end

return PassiveText
]=]
SOURCES["src/shared/Brainrot/TowerBossRules.luau"] = [=[
--[[
	TowerBossRules — contas do modo Chefão da Torre, iguais no servidor e no cliente (Config/TowerBossConfig).

		TowerBossRules.current(agora)              → chefe, rodízio (número), fim do rodízio (os.time); o chefe já vem
		                                             montado: habilidade da lista, espécie Prismática sorteada, nome
		TowerBossRules.artifacts(chefe, dificuldade) → ids dos artefatos dele nessa dificuldade (ArtifactConfig)
		TowerBossRules.stats(chefe, dificuldade)   → Vida/Ataque/Velocidade dele nessa dificuldade
		TowerBossRules.cleared(dados, rodízio)     → maior dificuldade vencida neste rodízio (0 = nenhuma)
		TowerBossRules.rewardFor(de, até)          → limite do Cofre a mais por vencer de `de`+1 até `até`

	`agora` = Workspace:GetServerTimeNow() (no cliente e no servidor dá o mesmo relógio).
	Botão DEV "Mudar chefão" (15/11/2026): o atributo TowerBossShift do Workspace (inteiro, só neste servidor) pula para o
	próximo chefe da lista; o número do rodízio anda junto (é outro rodízio: dá para ganhar as recompensas dele).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local TowerBossConfig = require(Shared.Config.TowerBossConfig)
local SpeciesConfig = require(Shared.Config.SpeciesConfig)
local BrainrotStats = require(Shared.Brainrot.BrainrotStats)

local TowerBossRules = {}

local candidates: { string } = {}
for _, species in SpeciesConfig.List do
	if species.Rarity == TowerBossConfig.SpeciesRarity then
		table.insert(candidates, species.Id)
	end
end

local built: { [string]: TowerBossConfig.Boss } = {}

-- O chefe do rodízio: a habilidade da lista (anda uma por rodízio, então sempre muda) numa espécie Prismática sorteada
local function build(skill: TowerBossConfig.Boss, period: number): TowerBossConfig.Boss
	local speciesId = skill.Species
	if #candidates > 0 then
		local rng = Random.new(TowerBossConfig.SpeciesSeed + period * 7919)
		speciesId = candidates[rng:NextInteger(1, #candidates)]
	end
	local key = `{skill.Id}:{speciesId}`
	if built[key] then
		return built[key]
	end
	local species = SpeciesConfig.get(speciesId)
	local boss = table.clone(skill)
	boss.Id = key
	boss.Species = speciesId
	boss.Name = `{if species then species.Name else speciesId} {skill.Title}`
	built[key] = boss
	return boss
end

function TowerBossRules.current(now: number): (TowerBossConfig.Boss, number, number)
	local length = TowerBossConfig.RotationDays * 86400
	local real = math.floor((now - TowerBossConfig.Epoch) / length)
	local shift = Workspace:GetAttribute(TowerBossConfig.ShiftAttribute)
	local period = real + (if typeof(shift) == "number" then shift else 0)
	local bosses = TowerBossConfig.Bosses
	local boss = build(bosses[(period % #bosses) + 1], period)
	return boss, period, TowerBossConfig.Epoch + (real + 1) * length
end

function TowerBossRules.artifacts(boss: TowerBossConfig.Boss, difficulty: number): { string }
	local rarity = TowerBossConfig.Difficulties[difficulty].ArtifactRarity
	local ids = {}
	for _, base in boss.Artifacts or {} do
		table.insert(ids, `{base}_{rarity}`)
	end
	return ids
end

function TowerBossRules.stats(boss: TowerBossConfig.Boss, difficulty: number): { Hp: number, Atk: number, Spd: number }
	local level = TowerBossConfig.Difficulties[difficulty].Level
	local talent = boss.Talent
	local stats = BrainrotStats.get({
		Species = boss.Species,
		Level = level,
		Stars = boss.Stars,
		Talents = { Hp = talent, Atk = talent, Spd = talent },
		TalentMax = { Hp = talent, Atk = talent, Spd = talent },
	} :: any)
	-- Stats de 3 brainrots somados num só (10/11/2026, pedido do usuário) e + o bônus da dificuldade (15/11/2026:
	-- 30/60/90/120%, TowerBossConfig.Difficulties[n].StatBonus)
	local bonus = TowerBossConfig.Difficulties[difficulty].StatBonus or 0
	local scale = boss.StatMultiplier * (1 + bonus)
	-- Velocidade: só TowerBossConfig.SpeedBonusShare (40%) do bônus da dificuldade (21/11/2026; de 18/11 até então, nada)
	local speedScale = boss.StatMultiplier * (1 + bonus * (TowerBossConfig.SpeedBonusShare or 0))
	return {
		Hp = math.floor(stats.Hp * scale + 0.5),
		Atk = math.floor(stats.Atk * scale + 0.5),
		Spd = math.floor(stats.Spd * speedScale + 0.5),
	}
end

function TowerBossRules.cleared(data: any, period: number): number
	local record = data and data.TowerBoss
	if typeof(record) == "table" and record.Period == period then
		return record.Cleared or 0
	end
	return 0
end

function TowerBossRules.rewardFor(from: number, to: number): number
	local total = 0
	for index = from + 1, to do
		total += TowerBossConfig.Difficulties[index].VaultBonus
	end
	return total
end

return TowerBossRules
]=]
SOURCES["src/shared/Brainrot/TowerRules.luau"] = [=[
--[[
	TowerRules — contas da Torre, iguais no servidor (que luta) e no cliente (que mostra o andar).

		TowerRules.enemies(floor, rebirths?)    → inimigos do andar, na ordem da fila (1 = frente; Tanks na frente por Vida,
	                                          como os robôs do PvP: BotFormation.line); rebirths do jogador
		                                          (o Inferno fica mais forte a cada um: TowerConfig.extraStats;
		                                          chefes mutados: TowerConfig.bossMutation; comuns: commonMutation;
		                                          3★ por rebirth: TowerConfig.starsByRebirth)
		TowerRules.power(floor, rebirths?)      → Poder do andar (soma do Poder dos inimigos)
		TowerRules.chance(myPower, floorPower)  → "Good" | "Even" | "Hard"
		TowerRules.killAura(nível, tipo?)       → Aura que um inimigo desse nível dá ao cair (tipo "MiniBoss"/"Boss")
		TowerRules.auraGapShare(meu, inimigo)   → parte dessa Aura que um brainrot do nível `meu` ganha (1, 0.3 ou 0.08)

	Os inimigos são brainrots "de mentira" (nada é salvo). Regras do usuário (24/11/2026; a Torre antiga, com Poder-alvo
	calibrado, foi descartada): nível = número do andar (Inferno 200), talento de Talent.From a Talent.To da dificuldade, quantos
	pelo EnemyCount. Andar comum: cada inimigo sorteia raridade (Rarities), estrelas (StarWeights; reta final FinalStarWeights) e tamanho (Sizes ±
	SizeJitter) pelo andar dentro da dificuldade, com a semente do andar (mesmo resultado em qualquer servidor e na
	tela); artefatos pelo ArtifactCount/ArtifactRarities, tipo pelo papel da espécie como os robôs do PvP (BattleTagConfig),
	em todas as dificuldades. Reta final (andares 25–29): Vida e
	Ataque × 1,25. Mini chefe / chefe: o brainrot normal que ele é com o tamanho e os multiplicadores de
	TowerConfig.MiniBossScaling / TowerConfig.BossScaling (Inferno: o time do chefe com os do mini chefe, AsMiniBoss).
]]

local Shared = script.Parent.Parent
local BrainrotConfig = require(Shared.Config.BrainrotConfig)
local TowerConfig = require(Shared.Config.TowerConfig)
local SizeConfig = require(Shared.Config.SizeConfig)
local ArtifactConfig = require(Shared.Config.ArtifactConfig)
local BattleTagConfig = require(Shared.Config.BattleTagConfig)
local BotFormation = require(Shared.Arena.BotFormation)
local SpeciesConfig = require(Shared.Config.SpeciesConfig)
local BrainrotStats = require(script.Parent.BrainrotStats)
local Types = require(Shared.Types)

export type Enemy = {
	Brainrot: Types.BrainrotData,
	Stats: BrainrotStats.Stats, -- já com o tamanho e os multiplicadores (chefe, reta final, rebirth)
	BossName: string?,
	Kind: string?, -- "MiniBoss" | "Boss" (nil = inimigo comum)
	Scale: number, -- tamanho do modelo na luta
	Size: number, -- % de tamanho (balão de stats da luta)
	-- Efeitos a mais na luta (UnitSpec.ExtraEffects): escudo de início (TowerConfig.startShield)
	ExtraEffects: { any }?,
}

local TowerRules = {}

-- Quantos inimigos o andar tem (EnemyCount; andar de chefe = 1, o chefe sozinho, ou o time dele)
function TowerRules.enemyCount(number: number): number
	local floor = TowerConfig.floor(number)
	if floor and floor.Boss then
		return if floor.Boss.Team then #floor.Boss.Team else 1 -- chefe em time (Inferno)
	end
	for _, band in TowerConfig.EnemyCount do
		if number <= band.UpTo then
			return band.Count
		end
	end
	return TowerConfig.MaxEnemies
end

-- Andar dentro da dificuldade (1–30)
local function inStageOf(number: number): number
	return (number - 1) % TowerConfig.FloorsPerStage + 1
end

-- 0 no 1º andar da dificuldade, 1 no último antes do chefe (29º)
local function progressOf(number: number): number
	local last = TowerConfig.FloorsPerStage - 1
	return math.clamp((inStageOf(number) - 1) / (last - 1), 0, 1)
end

-- Peso de um item (From no 1º andar, To no 29º, em linha reta)
local function weightAt(entry: TowerConfig.Weight, t: number): number
	return math.max(0, entry.From + (entry.To - entry.From) * t)
end

-- Talento (%) dos inimigos do andar: Talent.From no 1º andar da dificuldade, Talent.To no 29º e no chefe
local function talentFor(number: number): number
	local range = TowerConfig.Stages[TowerConfig.stageOf(number)].Talent
	return math.floor(range.From + (range.To - range.From) * progressOf(number) + 0.5)
end

-- Um item da lista de pesos, sorteado com rng
local function weighted(list: { TowerConfig.Weight }, t: number, rng: Random): TowerConfig.Weight
	local total = 0
	for _, entry in list do
		total += weightAt(entry, t)
	end
	local roll = rng:NextNumber() * total
	for _, entry in list do
		local weight = weightAt(entry, t)
		if roll < weight then
			return entry
		end
		roll -= weight
	end
	return list[#list]
end

-- Espécie do inimigo nº index, de raridade `rarity` (sempre a mesma no andar; não repete no andar)
local function pickSpecies(number: number, index: number, rarity: string, used: { [string]: boolean }): string
	local pool = TowerConfig.poolOf(TowerConfig.stageOf(number), rarity)
	if #pool == 0 then
		return "BobriniCococosini"
	end
	local start = Random.new(number * 104729 + index * 7919 + #rarity):NextInteger(1, #pool)
	for step = 0, #pool - 1 do
		local candidate = pool[(start + step - 1) % #pool + 1]
		if not used[candidate] then
			used[candidate] = true
			return candidate
		end
	end
	return pool[start]
end

-- Artefatos que fazem algo na luta, por raridade (o Olho só dá Aura); como o ArtifactConfig.equipRandom
local usefulByRarity: { [string]: { any } } = {}
local function usefulOf(rarity: string): { any }
	local cached = usefulByRarity[rarity]
	if cached then
		return cached
	end
	local list = {}
	for _, artifact in ArtifactConfig.List do
		if artifact.Rarity == rarity and (artifact.Stats ~= nil or (artifact.Effects and #artifact.Effects > 0)) then
			table.insert(list, artifact)
		end
	end
	usefulByRarity[rarity] = list
	return list
end

-- Artefatos sorteados de um inimigo pela dificuldade (ArtifactCount, ArtifactRarities; tipos diferentes); tipo pelo
-- papel da espécie, com os pesos dos robôs do PvP (BattleTagConfig.artifactWeights; 28/11/2026, pedido do usuário: nada
-- de artefato de tanque em quem só dá dano). Ordem fixa pelo Id, para a semente dar o mesmo em qualquer lugar.
-- Fixos da espécie primeiro (BattleTagConfig.fixedArtifacts: MultiHit = Jakalopita, 28/11/2026, pedido do usuário).
-- `count` artefatos de tipos diferentes, tipo pelo papel da espécie (pesos dos robôs do PvP), fixos primeiro;
-- rarityOf() dá a raridade de cada um (chamada no começo de cada lugar). Também no Abismo (AbyssRules) e na Masmorra
-- (DungeonRules)
function TowerRules.pickArtifacts(count: number, rarityOf: () -> string, speciesId: string, rng: Random): { string }
	local roleWeights = BattleTagConfig.artifactWeights(speciesId)
	local fixed = BattleTagConfig.fixedArtifacts(speciesId)
	local ids, bases = {}, {}
	-- Fragrância de Luana: chance própria (BattleTagConfig.perfumeChance) no último lugar; fora do peso e do "qualquer um"
	bases.Perfume = true
	local slots = math.min(count, #ArtifactConfig.SlotFields)
	-- Nunca no lugar de um artefato fixo (100%) da espécie
	local perfume = slots > #fixed and rng:NextNumber() < BattleTagConfig.perfumeChance(speciesId)
	for slot = 1, slots do
		local rarity = rarityOf()
		if perfume and slot == slots and ArtifactConfig.get(`Perfume_{rarity}`) then
			table.insert(ids, `Perfume_{rarity}`)
			continue
		end
		local fixedId = fixed[slot] and `{fixed[slot]}_{rarity}`
		if fixedId and ArtifactConfig.get(fixedId) then
			bases[fixed[slot]] = true
			table.insert(ids, fixedId)
			continue
		end
		local options, byRole, total = {}, {}, 0
		for _, artifact in usefulOf(rarity) do
			if not bases[artifact.Base] then
				table.insert(options, artifact)
				local weight = roleWeights[artifact.Base] or 0
				if weight > 0 then
					table.insert(byRole, { Artifact = artifact, Weight = weight })
					total += weight
				end
			end
		end
		local artifact
		if total > 0 then
			table.sort(byRole, function(a, b)
				return a.Artifact.Id < b.Artifact.Id
			end)
			local roll = rng:NextNumber() * total
			for _, entry in byRole do
				artifact = entry.Artifact
				roll -= entry.Weight
				if roll <= 0 then
					break
				end
			end
		elseif #options > 0 then
			-- Nenhum tipo do papel nessa raridade: qualquer um que faça algo na luta
			artifact = options[rng:NextInteger(1, #options)]
		end
		if artifact then
			bases[artifact.Base] = true
			table.insert(ids, artifact.Id)
		end
	end
	return ids
end

local function rollArtifacts(stage: TowerConfig.Stage, speciesId: string, rng: Random): { string }
	local count = math.min(stage.ArtifactCount or 0, #ArtifactConfig.SlotFields)
	if count <= 0 then
		return {}
	end
	local rarities = stage.ArtifactRarities or { "Common" }
	return TowerRules.pickArtifacts(count, function()
		return rarities[rng:NextInteger(1, #rarities)]
	end, speciesId, rng)
end

-- O brainrot "de mentira" do inimigo nº index do andar
local function enemyBrainrot(
	number: number,
	index: number,
	speciesId: string,
	stars: number,
	size: number,
	artifacts: { string }
): Types.BrainrotData
	local stage = TowerConfig.Stages[TowerConfig.stageOf(number)]
	local talent = talentFor(number)
	local brainrot: Types.BrainrotData = {
		Id = `t{number}e{index}`,
		Species = speciesId,
		Level = math.clamp(stage.Level or number, 1, BrainrotConfig.MaxLevel), -- Inferno: 200 em todos
		Aura = 0,
		Talents = { Hp = talent, Atk = talent, Spd = talent },
		TalentMax = { Hp = talent, Atk = talent, Spd = talent },
		Stars = stars,
		Passive = speciesId,
		Locked = false,
		Slot = 0,
		HatchedAt = 0,
	}
	(brainrot :: any).Size = size -- até SizeConfig.NpcMax (chefe 500%)
	for slot, id in artifacts do
		local field = ArtifactConfig.SlotFields[slot]
		if field and ArtifactConfig.get(id) then
			(brainrot :: any)[field] = id
		end
	end
	return brainrot
end

-- Um inimigo do plano do andar
type Slot = { Species: string, Stars: number, Size: number, Artifacts: { string }, Name: string? }
type Plan = {
	Slots: { Slot },
	Factor: number, -- Vida e Ataque
	SpeedFactor: number, -- Velocidade
}
local plans: { [number]: Plan } = {}

-- Andar da dificuldade onde entra o Guest (um só, sorteado pela dificuldade)
local function guestFloorOf(stageIndex: number, guest: { Species: string, Floors: { number } }): number
	return Random.new(stageIndex * 4441 + 7):NextInteger(guest.Floors[1], guest.Floors[2] or guest.Floors[1])
end

-- Estrelas de um chefe com o TowerConfig.StarCap (Pesadelo para trás: chefe Prismático com 1★)
local function capStars(stageIndex: number, speciesId: string, stars: number): number
	local cap = TowerConfig.StarCap
	local species = SpeciesConfig.get(speciesId)
	if cap and stageIndex <= cap.UpToStage and species and species.Rarity == cap.Rarity then
		return math.min(stars, cap.Stars)
	end
	return stars
end

-- Andar comum: raridade, estrelas, tamanho e artefatos sorteados por inimigo; reta final com o bônus
local function commonPlan(number: number): Plan
	local stageIndex = TowerConfig.stageOf(number)
	local stage = TowerConfig.Stages[stageIndex]
	local count = TowerRules.enemyCount(number)
	local t = progressOf(number)
	local rng = Random.new(number * 104729 + 31337)
	local used = {}
	local sizes = stage.Sizes
	local slots: { Slot } = {}
	-- Reta final (andares 25–29): estrelas próprias (FinalStarWeights), de From no 25º a To no 29º
	local stretch = TowerConfig.FinalStretch
	local final = inStageOf(number) >= TowerConfig.FloorsPerStage - stretch.Floors
	local starList, starT = stage.StarWeights, t
	-- Com FinalThreeStars (Pesadelo) a reta final sorteia pelo StarWeights (as 1★ ficam) e os 3★ vêm da lista fixa
	if final and stage.FinalStarWeights and not stage.FinalThreeStars then
		starList = stage.FinalStarWeights
		starT = math.clamp(
			(inStageOf(number) - (TowerConfig.FloorsPerStage - stretch.Floors)) / math.max(1, stretch.Floors - 1),
			0,
			1
		)
	end
	for index = 1, count do
		local rarity = weighted(stage.Rarities, t, rng).Rarity :: string
		local species = pickSpecies(number, index, rarity, used)
		local stars = weighted(starList, starT, rng).Stars :: number
		local middle = sizes.From + (sizes.To - sizes.From) * t
		local jitter = (rng:NextNumber() * 2 - 1) * TowerConfig.SizeJitter * (sizes.To - sizes.From)
		local size = math.floor(math.clamp(middle + jitter, sizes.From, sizes.To) + 0.5)
		table.insert(slots, { Species = species, Stars = stars, Size = size, Artifacts = {} })
	end
	-- Quantos 3★ fixos por andar da reta final (FinalThreeStars, Pesadelo, 02/12/2026): sem o sorteio, que podia dar
	-- três 3★ num andar e nenhum no seguinte. Quem ganha é sorteado num Random à parte (o resto do andar fica igual)
	local fixedThree = if final then stage.FinalThreeStars else nil
	if fixedThree then
		local wanted = fixedThree[inStageOf(number) - (TowerConfig.FloorsPerStage - stretch.Floors) + 1] or 0
		-- Quem tirou menos que 2★ (Pesadelo: 1★) fica assim; o resto vira 2★ e os 3★ saem dele
		local order = {}
		for index, slot in slots do
			if slot.Stars >= 2 then
				table.insert(order, index)
				slot.Stars = 2
			end
		end
		local pick = Random.new(number * 6007 + 17)
		for index = 1, math.min(wanted, #order) do
			local chosen = pick:NextInteger(index, #order)
			order[index], order[chosen] = order[chosen], order[index]
			slots[order[index]].Stars = 3
		end
	end
	-- Raridade com estrelas demais (TowerConfig.StarCap; Pesadelo para trás: Prismático só com 1★): sorteia a
	-- raridade de novo entre as outras da dificuldade, num Random à parte (o resto do andar fica igual)
	local cap = TowerConfig.StarCap
	if cap and stageIndex <= cap.UpToStage then
		local others = {}
		for _, entry in stage.Rarities do
			if entry.Rarity ~= cap.Rarity then
				table.insert(others, entry)
			end
		end
		for index, slot in slots do
			local species = SpeciesConfig.get(slot.Species)
			if species and species.Rarity == cap.Rarity and slot.Stars > cap.Stars and #others > 0 then
				local reroll = Random.new(number * 3571 + index * 613 + 5)
				slot.Species = pickSpecies(number, index, weighted(others, t, reroll).Rarity :: string, used)
			end
		end
	end
	-- Guest (Pesadelo: a Giraffa Celeste num andar da reta final), no lugar de um deles
	local guest = stage.Guest
	if guest and inStageOf(number) == guestFloorOf(stageIndex, guest) and #slots > 0 then
		slots[rng:NextInteger(1, #slots)].Species = guest.Species
	end
	-- Andar com lista de 3★ (ThreeStarsFrom, Inferno 205–209): os brainrots são os da lista, nunca os do sorteio. Com o
	-- sorteio, espécie nova no jogo trocava quem caía aqui e os nomes da lista sumiam: 4 de 15 com 3★ no 9º rebirth, em vez
	-- de 14 (16/12/2026)
	local listed = stage.ThreeStarsFrom and stage.ThreeStarsFrom[number]
	if listed then
		local names = {}
		for species in listed do
			table.insert(names, species)
		end
		table.sort(names)
		for index, slot in slots do
			slot.Species = names[index] or slot.Species
		end
	end
	for _, slot in slots do
		slot.Artifacts = rollArtifacts(stage, slot.Species, rng)
	end
	-- FinalBonus da dificuldade no lugar do TowerConfig.FinalStretch.Bonus (Inferno, 26/11/2026)
	local bonus = if stage.FinalBonus ~= nil then stage.FinalBonus else stretch.Bonus
	return { Slots = slots, Factor = if final then 1 + bonus else 1, SpeedFactor = 1 }
end

-- Mini chefe / chefe: o brainrot normal (nível do andar, BossStars, talento, artefatos fixos ou da dificuldade) com o
-- tamanho e os multiplicadores de TowerConfig.MiniBossScaling / TowerConfig.BossScaling (AsMiniBoss: os do mini chefe)
local function bossPlan(number: number, boss: TowerConfig.Boss): Plan
	local stageIndex = TowerConfig.stageOf(number)
	local stage = TowerConfig.Stages[stageIndex]
	local numbers = if boss.Kind == "Boss" and not boss.AsMiniBoss
		then TowerConfig.BossScaling
		else TowerConfig.MiniBossScaling
	local members: { TowerConfig.BossMember } = boss.Team
		or { { Species = boss.Species, Name = boss.Name, Artifacts = boss.Artifacts } }
	local rng = Random.new(number * 7727 + 131)
	local slots: { Slot } = {}
	for _, member in members do
		table.insert(slots, {
			Species = member.Species,
			Stars = capStars(
				stageIndex,
				member.Species,
				if boss.Kind == "MiniBoss" then stage.MiniBossStars or stage.BossStars or 0 else stage.BossStars or 0
			),
			Size = numbers.Size,
			Artifacts = if member.Artifacts
				then table.clone(member.Artifacts)
				else rollArtifacts(stage, member.Species, rng),
			Name = member.Name,
		})
	end
	-- BossStats / MiniBossStats da dificuldade: Vida e Ataque a mais (ou a menos) nos chefes dela (26/11/2026)
	-- (mini chefe com Stats próprio: × isto também; Inferno, 26/11/2026)
	local own = if boss.Kind == "Boss" then stage.BossStats else stage.MiniBossStats
	local single = if boss.Kind == "MiniBoss" then boss.Stats else nil
	local speed = if boss.Kind == "Boss" then stage.BossSpeed else nil
	return { Slots = slots, Factor = numbers.Stats * (own or 1) * (single or 1), SpeedFactor = speed or numbers.Speed }
end

local function planOf(number: number): Plan
	local cached = plans[number]
	if cached then
		return cached
	end
	local boss = TowerConfig.bossOf(number)
	local plan = if boss then bossPlan(number, boss) else commonPlan(number)
	plans[number] = plan
	return plan
end

-- Inimigos do andar (tabelas novas a cada chamada)
-- rebirths: do jogador (multiplicador a mais do Inferno, TowerConfig.extraStats); nil = 0
function TowerRules.enemies(number: number, rebirths: number?): { Enemy }
	if not TowerConfig.floor(number) then
		return {}
	end
	local plan = planOf(number)
	local boss = TowerConfig.bossOf(number)
	local stageIndex = TowerConfig.stageOf(number)
	local extra = TowerConfig.extraStats(stageIndex, rebirths)
	local shield = TowerConfig.startShield(stageIndex, boss ~= nil, rebirths)
	-- Sem rebirth, estrelas cortadas por raridade (Inferno: Prismático no máximo 2★, chefes também; 02/12/2026)
	local starCap = if math.floor(tonumber(rebirths) or 0) <= 0
		then TowerConfig.Stages[stageIndex].NoRebirthMaxStars
		else nil
	local factor = plan.Factor * extra
	local speedFactor = plan.SpeedFactor * extra
	local result = {}
	for index, slot in plan.Slots do
		-- 3★ pelos rebirths (Inferno: TowerConfig.ThreeStarsFrom; 04/12/2026)
		local stars = TowerConfig.starsByRebirth(stageIndex, number, slot.Species, rebirths) or slot.Stars
		-- Andar comum sem lista: 3★ aos poucos (Inferno 181–204 do 11º ao 15º; 16/12/2026)
		local listed = TowerConfig.Stages[stageIndex].ThreeStarsFrom
		if not boss and not (listed and listed[number]) then
			if TowerConfig.commonThreeStars(stageIndex, number, index, rebirths) then
				stars = math.max(stars, 3)
			end
		end
		local species = starCap and SpeciesConfig.get(slot.Species)
		local maxStars = species and (starCap :: any)[species.Rarity]
		if maxStars then
			stars = math.min(stars, maxStars)
		end
		local brainrot = enemyBrainrot(number, index, slot.Species, stars, slot.Size, slot.Artifacts)
		-- Chefes mutados pelos rebirths (Inferno: TowerConfig.bossMutation, um por vez no time do chefe); a mutação soma
		-- nos stats como num brainrot
		-- Comuns mutados aos poucos pelos rebirths (Inferno: TowerConfig.commonMutation; 04/12/2026)
		local mutation = if boss
			then TowerConfig.bossMutation(stageIndex, boss.Kind, rebirths, index)
			else TowerConfig.commonMutation(stageIndex, number, index, rebirths)
		if mutation then
			brainrot.Mutation = mutation
		end
		local stats = BrainrotStats.get(brainrot)
		if factor ~= 1 or speedFactor ~= 1 then
			stats = {
				Hp = math.floor(stats.Hp * factor + 0.5),
				Atk = math.floor(stats.Atk * factor + 0.5),
				Spd = math.floor(stats.Spd * speedFactor + 0.5),
			}
		end
		table.insert(result, {
			Brainrot = brainrot,
			Stats = stats,
			BossName = slot.Name or (if boss then boss.Name else nil),
			Kind = if boss then boss.Kind else nil,
			Scale = SizeConfig.battleModelScale(slot.Size),
			Size = slot.Size, -- % mostrado no balão de stats da luta
			ExtraEffects = if shield > 0
				then {
					{
						Type = "Shield",
						Percent = shield,
						Silent = true,
						Name = if boss then "Escudo do chefe" else "Escudo",
					},
				}
				else nil,
		})
	end
	-- Fila igual à dos robôs do PvP (28/11/2026, pedido do usuário): Tanks na frente por Vida, mais frágil atrás
	BotFormation.line(result, function(enemy: Enemy): (string, number)
		return enemy.Brainrot.Species, enemy.Stats.Hp
	end)
	return result
end

local function powerOfList(list: { Enemy }): number
	local total = 0
	for _, enemy in list do
		total += BrainrotStats.powerOf(enemy.Stats)
	end
	return total
end

function TowerRules.power(number: number, rebirths: number?): number
	return powerOfList(TowerRules.enemies(number, rebirths))
end

function TowerRules.chance(myPower: number, floorPower: number): string
	local ratio = if floorPower > 0 then myPower / floorPower else math.huge
	if ratio >= TowerConfig.ChanceGood then
		return "Good"
	elseif ratio >= TowerConfig.ChanceEven then
		return "Even"
	end
	return "Hard"
end

-- Aura que um inimigo de nível `level` dá a cada brainrot do time quando cai (13/11/2026, pedido do usuário):
-- TowerConfig.killAuraShare(nível) do XP para ir do nível dele ao seguinte, × MiniBossAura / BossAura nos chefes
function TowerRules.killAura(level: number, kind: string?): number
	local multiplier = if kind == "Boss"
		then TowerConfig.BossAura
		elseif kind == "MiniBoss" then TowerConfig.MiniBossAura
		else 1
	return math.floor(
		TowerConfig.killAuraShare(level)
				* TowerConfig.highLevelAuraShare(level)
				* BrainrotStats.xpCurve(level)
				* multiplier
				* TowerConfig.AuraGain
			+ 0.5
	)
end

-- Parte da Aura de um inimigo de nível `enemyLevel` que vai para um brainrot de nível `myLevel` (13/11/2026, pedido
-- do usuário): com muitos níveis a menos que o inimigo, ganha só TowerConfig.AuraLevelGap[i].Share
function TowerRules.auraGapShare(myLevel: number, enemyLevel: number): number
	local gap = enemyLevel - myLevel
	for _, step in TowerConfig.AuraLevelGap do
		if gap >= step.Gap then
			return step.Share
		end
	end
	return 1
end

return TowerRules
]=]
SOURCES["src/shared/Config/ArenaBattleConfig.luau"] = [=[
--[[
	ArenaBattleConfig — o evento "Arena" do Coliseu (08/11/2026, pedido do usuário; nota notas/Arena (evento).md).

	4 jogadores, cada um com o time dele (até 3 brainrots), cada um por si:
	  1. DOIS círculos verdes no centro (Rings: Arena 1 e Arena 2; 12/11/2026, pedido do usuário) por LobbyTime (o evento
	     é anunciado 1 min antes, como os outros). Quem estiver dentro quando acabar entra (os MaxPlayers primeiros de cada
	     círculo; quem chegou depois espera vaga). Somando os dois círculos até MaxPlayers jogadores: uma luta só, com
	     todos. Mais que isso: uma luta por círculo, AO MESMO TEMPO (quem entrou junto sempre luta junto; vaga que sobra
	     vira robô). Cada um só vê a própria luta; quem ficou de fora vê a da Arena 1.
	  2. Cada jogador vai para a arquibancada de uma cor, parado em pé, com a câmera fixa atrás dele; os brainrots
	     ficam na frente da arquibancada. Vaga que sobrou vira robô (nível médio dos jogadores; tamanho do
	     time e raridades de um jogador sorteado; avatar padrão do Roblox). PrepTime para arrumar a formação: os outros só veem a formação de quando
	     chegaram.
	  3. Acaba a preparação: todos veem a formação de verdade, contagem de CountdownTime e a luta.

	Formação (cada time olhando para o centro): 1 = esquerda, 2 = meio, 3 = direita. No começo da luta cada um tem o
	alvo marcado: a esquerda luta com a direita do time da esquerda (na frente do portão entre os dois) e o meio luta
	com o meio do time da frente, no centro (os 4 do meio ficam perto: golpe em área pega mais de um). Cada par anda
	até o meio do caminho. Quando o alvo cai: inimigo colado (AttackRange) → bate nele sem andar; senão vai para a vaga
	livre mais perto que fica colada no inimigo mais perto (a vaga fica marcada assim que ele decide). Regras de golpe
	iguais às da Torre (Server/Combat/BattleEngine), com tempo em segundos (Server/Combat/ArenaEngine).
	Distâncias em studs a partir do centro do Coliseu; tempos em segundos.
]]

local ArenaBattleConfig = {
	MaxPlayers = 4,
	-- Todo brainrot da Arena luta no nível FixedLevel (12/11/2026, pedido do usuário): o que muda a força é o resto
	-- (estrelas, talento, tamanho, artefato e a árvore de skills); os robôs também
	FixedLevel = 50,
	-- Arena equalizada (16/11/2026, pedido do usuário): todos (jogadores e robôs) sem estrelas, com este tamanho (%) e este
	-- talento atual em Vida, Ataque e Velocidade. Artefatos e árvore de skills continuam valendo
	FixedStars = 0,
	FixedSize = 50,
	FixedTalent = 50,
	LobbyTime = 20, -- círculos verdes no centro (12/11/2026, pedido do usuário: era 60)
	PrepTime = 10, -- arrumar a formação (16/11/2026, pedido do usuário: era 15)
	CountdownTime = 3, -- contagem com a formação de verdade (16/11/2026, pedido do usuário: era 5)
	EndHold = 6, -- depois do último golpe: faixa do vencedor, antes dos prêmios e de soltar todo mundo
	-- 13/11/2026 (Coliseu 50% maior, pedido do usuário): TODAS as medidas da Arena × 1,5 (círculos, lugares, alcances,
	-- arquibancada, câmera, velocidade de andar e o tamanho dos brainrots, UnitScale), para a luta ficar igual na tela.
	-- Os números antigos estão no fim de cada linha
	-- Círculo da entrada (o mesmo efeito da Máquina de Vendas e do Cofre: Client/AreaRingController). O tapete fica com
	-- o topo um pouco acima do emblema do centro (5,17): o disco desenhado não fica no mesmo plano de nada
	-- WallHeight/WallBottom (18/11/2026): parede de luz levantada igual à da área do Vulcão (EventConfig Volcano.Zone)
	Ring = { Radius = 18, Color = Color3.fromRGB(85, 222, 120), PadTop = 5.33, WallHeight = 5, WallBottom = 0.35 }, -- 12 e 3,55
	-- Os dois círculos (12/11/2026): deslocamento do centro do Coliseu (x, z); a Arena 1 fica à esquerda de quem entra
	-- pela porta norte (olhando para o sul, +Z: a esquerda é +X). Label = placa em cima do círculo
	Rings = {
		{ Offset = Vector3.new(21, 0, 0), Label = "ARENA 1" }, -- 14
		{ Offset = Vector3.new(-21, 0, 0), Label = "ARENA 2" },
	},
	RingLabelHeight = 10.5, -- placa "ARENA N" acima do círculo (7)
	BusyTextHeight = 9, -- "Batalha da arena N em andamento", acima do chão no meio do Coliseu (6)

	-- Times = as 4 arquibancadas coloridas (ângulo de bússola do meio dela, visto do centro: 0 = norte, 90 = leste)
	Teams = {
		{ Side = "A", Angle = 45, Name = "Verde", Color = Color3.fromRGB(120, 215, 120) },
		{ Side = "B", Angle = 135, Name = "Vermelho", Color = Color3.fromRGB(240, 105, 85) },
		{ Side = "C", Angle = 225, Name = "Azul", Color = Color3.fromRGB(100, 170, 240) },
		{ Side = "D", Angle = 315, Name = "Amarelo", Color = Color3.fromRGB(245, 200, 70) },
	},

	-- Lugares no piso
	-- a fila de cada time, na frente da arquibancada (08/11/2026: 25,5 → 22 e 7 → 6, pedido do usuário: os das pontas
	-- ficavam atrás das pilastras dos cantos do Coliseu)
	FormationRadius = 33, -- 22
	FormationSpacing = 9, -- entre os 3 da fila (6)
	CornerGap = 9, -- distância entre os dois do par do portão (6)
	CornerSpotInward = 8.25, -- vaga do lado de cada um do par do portão, para o lado do centro (5,5)
	CenterRadius = 5.25, -- os 4 do meio, do centro até cada um (3,5)
	CenterSpotRadius = 9.3, -- as 4 vagas do centro (na direção dos portões), cada uma colada em 2 do meio (6,2)
	AttackRange = 11.25, -- colado: dá para bater sem andar (7,5)
	AreaRadius = 12.75, -- golpe em área pega os inimigos até aqui de quem bate (8,5)
	ShotLane = 4, -- pedra do Indo Ali: quem está a até isto da linha até o alvo conta como "entre" (16/12/2026)
	ShotAim = 0.95, -- o 1º tiro dele acerta no mínimo isto depois do começo da luta (mirar + pedra no ar)
	-- O Indo Ali luta parado no lugar da formação (16/12/2026, pedido do usuário): as vagas em volta dele para quem vem
	-- bater (graus a partir da direção do centro; MinGap = distância mínima até quem já está em volta)
	GuardSpots = { Radius = 9.5, Angles = { 23, -23, 69, -69 }, MinGap = 6.5 },
	UnitScale = 1.5, -- tamanho dos brainrots na Arena (1)
	FloorLift = 0.05, -- o anel do time fica isto acima do chão de verdade (nada no mesmo plano)

	-- Arquibancada: o avatar fica em pé na fileira colorida da frente (Row2); a câmera fica atrás e acima dele (pela
	-- foto de referência do usuário: o avatar embaixo no meio, os 3 brainrots dele logo acima, a arquibancada da frente
	-- em cima). Distance/LookRadius = do centro do Coliseu, na direção da arquibancada
	Stand = { Radius = 53.25, FeetY = 8.46 }, -- 35,5 e 5,64 (medido no Studio: topo da Row2)
	-- (a parede de fora fica em 73,5–75,75 do centro, até 43,5 de altura: a câmera fica na frente dela)
	-- 08/11/2026: a câmera que o usuário deixou no Studio (mais alta: 44,2 do centro, 31,6 de altura, 39° para baixo);
	-- 13/11/2026 × 1,5 (era Distance 44,2, Height 31,6, LookRadius 9,3, LookHeight 3)
	Camera = { Distance = 66.3, Height = 47.4, LookRadius = 13.95, LookHeight = 4.5, Fov = 70 },
	QuickLobbyTime = 10, -- botão DEV "Arena rápida": círculo curto para testar

	-- Ritmo da luta
	-- Vida de todos na Arena × isto (igual para todos: não muda quem é mais forte; com a Vida da Torre a luta acabava em
	-- ~15 s e quase não dava para ver ninguém trocar de lugar). Escudos e curas em % da Vida crescem junto
	HpMultiplier = 2,
	-- Ritmo dos ataques: CombatConfig.RealtimeAttack (500 de Velocidade = 1/s, 2500 = 1,8/s; igual na briga do Coliseu)
	WalkSpeed = 21, -- studs/s andando entre os lugares (14)
	SettleTime = 0.15, -- chegou num lugar: espera isto antes de bater
	ReactionTime = 0.45, -- o alvo caiu: decide para onde ir depois disto
	-- Trocar de alvo (15/11/2026, pedido do usuário): alguém de fora bateu SwitchAfterHits golpes neste brainrot e tem
	-- menos Vida atual que o alvo dele → passa a bater em quem está batendo nele (ArenaEngine provoke)
	SwitchAfterHits = 2,
	RetryTime = 0.6, -- sem vaga livre perto de ninguém: tenta de novo depois disto
	RecoverTime = 0.5, -- do último golpe do turno até poder começar o próximo
	-- Depois de um combo (Tung): o próximo golpe espera a animação da última pancada acabar + isto (a andada até o
	-- alvo do cliente, APPROACH 0,18 do ArenaBattleController); 25/11/2026, bug do usuário
	ComboSettle = 0.18,
	-- ...mas a animação da última pancada fica no máximo isto depois dela; aí é cortada e a do próximo golpe começa
	-- (25/11/2026, pedido do usuário)
	ComboLinger = 0.3,
	-- Entre um golpe e o próximo do mesmo turno (a pancada 2 e 3 do Tung seguem as animações: Shared/Brainrot/ComboTiming)
	StrikeGap = { Attack = 0.45, Blow = 0.32, Extra = 0.45, Counter = 0.3 },
	-- Za Warudo: o tempo do mundo para; os golpes dele saem dentro desta parada
	-- 13/11/2026 (pedido do usuário): 0,5 s parado, 4 golpes a cada 0,25 s e acaba em 1,5 s (era 1,1 / 0,45 / 0,5)
	TimeStop = { Intro = 0.5, Gap = 0.2, Outro = 0.25 }, -- Intro de volta a 0,5 em 25/11/2026 (24/11 foi 0,25); Gap 0,25 >> 0,2 em 14/12/2026
	MaxSeconds = 150, -- tempo máximo da luta (do mundo); chegou nele, vence o time com mais % de Vida
	-- "1 turno" das habilidades = isto em segundos na Arena (13/11/2026, pedido do usuário): atordoamento, lentidão,
	-- fraqueza e arrancada duram turnos × TurnSeconds; queimadura, cura por turno e fúria batem a cada TurnSeconds
	TurnSeconds = 2.5, -- 13/11/2026 (pedido do usuário): era 4
	-- Morte súbita (13/11/2026, pedido do usuário): aos Start s o dano de todos sobe Bonus (+300%), e a cada Every s
	-- depois sobe mais Bonus (32 s = +300%, 42 s = +600%...); a tela mostra Text toda vez. 14/11/2026 (pedido do
	-- usuário): Start 8 s mais cedo (era 40)
	Overtime = { Start = 32, Every = 10, Bonus = 3, ShowSeconds = 2.5 },
	EndTail = 1.2, -- depois do último evento do roteiro

	-- Robôs nas vagas que sobram
	Bots = {
		Name = "Robô",
		-- Cores do avatar padrão clássico (cabeça e braços amarelos, tronco azul, pernas verdes)
		HeadColor = Color3.fromRGB(245, 205, 48),
		TorsoColor = Color3.fromRGB(13, 105, 172),
		LegColor = Color3.fromRGB(164, 189, 71),
	},

	-- Prêmios (12/11/2026, no molde do Rei da Colina): o 1º lugar ganha diamantes de DiamondsMin a DiamondsMax (pelo
	-- nível do brainrot mais alto do jogador, 1 a 200; Server/Events/Reward.byTopLevel) + VaultShare do limite do Cofre
	-- em moedas (com o multiplicador). Os outros lugares ganham a fração PlaceShares disso. Robôs não ganham nada.
	-- 12/11/2026 (pedido do usuário): 250–1.500 💎 e 300% do Cofre para o 1º; 2º 40%, 3º 25%, 4º 10% disso
	-- 13/11/2026 (pedido do usuário): 250–700 💎 (era 250–1.500), Cofre igual
	-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 250–700; vale também no Caos)
	Reward = { DiamondsMin = 500, DiamondsMax = 1400, VaultShare = 3 },
	PlaceShares = { 1, 0.4, 0.25, 0.1 } :: { number },
	-- 14/11/2026 (pedido do usuário): o Reward acima é o de 1 jogador contra 3 robôs; cada jogador de verdade a mais na
	-- MESMA luta soma +40% no prêmio de todos (2 jogadores = 1,4x, 3 = 1,8x, 4 = 2,2x)
	PerExtraPlayer = 0.4,
}

return ArenaBattleConfig
]=]
SOURCES["src/shared/Config/ArtifactConfig.luau"] = [=[
--[[
	ArtifactConfig — artefatos: itens que o jogador equipa nos brainrots (08/11/2026, pedido do usuário). Desde 14/11/2026
	DOIS por brainrot: campos Artifact e Artifact2 (SlotFields); somar sempre pelos *Of(brainrot) (effectsOf, statBonusOf,
	xpBonusOf, equipped), nunca pelo brainrot.Artifact direto.

	Cada artefato existe em uma versão por raridade (id = "<Base>_<Raridade>", ex.: "GoldenApple_Mythic").
	  Stats   = +% no total de um stat, antes da árvore de skills: { Spd = 0.2 } = +20% de Velocidade (BrainrotStats)
	  Effects = efeitos de luta no mesmo formato das passivas (SpeciesConfig), com Silent = true e Name = o que aparece
	            na tela. Crit/Lifesteal/DamageReduction/Dodge/Reflect já entram na lista de stats (Client/UI/FullStats)

	Imagens: pixel art do usuário, separada em camadas por tools/paint_artifacts.py (assets/ui/artifacts).
	O slot é montado em camadas (Client/UI/ArtifactSlot): moldura limpa + risco (branco, tingido pela raridade) + ícone.
	O ícone é igual em todas as raridades (pedido do usuário); no Prismático o risco e o ícone animam em arco-íris pela
	engine (RarityPaint, como os nomes dos brainrots), sem imagem a mais.
]]

local RarityConfig = require(script.Parent.RarityConfig)

export type Artifact = {
	Id: string,
	Base: string,
	Rarity: string,
	Name: string,
	Image: string,
	BorderCell: number?, -- célula da borda na folha (ArtifactConfig.BorderSheet; nil = fica a borda preta do ícone)
	Description: string,
	ValueText: string?, -- o número em texto ("6%")
	Note: string?, -- adendo, em itálico numa linha à parte (ArtifactConfig.fullDescription)
	Stats: { [string]: number }?,
	XpBonus: number?, -- +% da Aura no fim da luta (Olho de Ha'gna)
	Effects: { [string]: any },
}

local ArtifactConfig = {}

-- Ids do Roblox
ArtifactConfig.Images = {
	Slot = "rbxassetid://124377206860872",
	Scribble = "rbxassetid://74432485849668",
	-- 19/11/2026: todos sem o contorno preto (pedido do usuário)
	Apple = "rbxassetid://137339861808120",
	-- 13/11/2026: pixel arts 16x16 do usuário, pelo tools/paint_artifacts.py (mesmo processo da maçã)
	Heart = "rbxassetid://88930339527818",
	Arrow = "rbxassetid://131027699291232",
	Dagger = "rbxassetid://111077002478596",
	Trident = "rbxassetid://71976401893824",
	Boots = "rbxassetid://85642606988403",
	Eye = "rbxassetid://127890104191348",
	Chestplate = "rbxassetid://88197389377392",
	Scythe = "rbxassetid://71338390619864", -- Lâmina de Dante (13/11/2026)
	Crystal = "rbxassetid://104910863032523", -- Jakalopita (13/11/2026)
	Judgment = "rbxassetid://134101292701161", -- Julgamento de Eyros (14/11/2026)
	Wine = "rbxassetid://94777987850343", -- Vinho de Pedro (14/11/2026)
	Cactus = "rbxassetid://121734954284664", -- Cacto (14/11/2026)
	Torch = "rbxassetid://114037802639182", -- Chamas de Goes (15/11/2026; desenho novo do usuário, antes 119822677756433)
	-- Fragrância de Luana (14/12/2026): pixel art do usuário (assets/ui/artifacts/Perfume.png),
	Perfume = "rbxassetid://108200365422906",
	-- Bordas dos ícones numa folha só (BorderSheet.png, tools/paint_artifacts.py; 13/11/2026: o Roblox travou 7 das 8
	-- imagens separadas na análise). Cada artefato usa a célula dele (ArtifactConfig.BorderSheet)
	-- 14/11/2026: 4x4, com a borda do Cacto (antes 132770647789649, 4x3; e 104589689347536)
	-- 15/11/2026: com a borda das Chamas de Goes, célula 13 (antes 81886088491597)
	BorderSheet = "rbxassetid://101563479881128",
}

-- Os mesmos ícones COM o contorno preto (os de antes de 19/11/2026): só na mochila/artefatos no modo escuro
-- (Client/UI/DarkMode troca a imagem)
ArtifactConfig.OutlinedImages = {
	Apple = "rbxassetid://72063993901111",
	Heart = "rbxassetid://77299843576037",
	Arrow = "rbxassetid://122215941966098",
	Dagger = "rbxassetid://125865603236393",
	Trident = "rbxassetid://112096163602178",
	Boots = "rbxassetid://109725939089540",
	Eye = "rbxassetid://114918513561219",
	Chestplate = "rbxassetid://91315538358891",
	Scythe = "rbxassetid://85893180211905",
	Crystal = "rbxassetid://79282823538369",
	Judgment = "rbxassetid://106642617706351",
	Wine = "rbxassetid://136574126135459",
	Cactus = "rbxassetid://100732426473437",
	Torch = "rbxassetid://79441340168884",
	Perfume = "rbxassetid://75531379489809", -- PerfumeOutlined.png (14/12/2026)
}

-- Folha das bordas: 4 colunas, células de 160 pixels (20 pixels da arte x 8), na ordem do tools/paint_artifacts.py
-- Cobrir o contorno preto do ícone com a folha de bordas na cor do fundo (desligado em 18/11/2026: virava borda branca)
ArtifactConfig.CoverIconOutline = false

ArtifactConfig.BorderSheet = {
	Columns = 4,
	Cell = 160,
	Cells = {
		Apple = 0,
		Heart = 1,
		Arrow = 2,
		Dagger = 3,
		Trident = 4,
		Boots = 5,
		Eye = 6,
		Chestplate = 7,
		Scythe = 8,
		Crystal = 9,
		Judgment = 10,
		Wine = 11,
		Cactus = 12,
		Torch = 13,
		Perfume = 14,
	},
}

-- O usuário ainda não decidiu se o slot vazio tem o risco no fundo: false = usa a moldura limpa
ArtifactConfig.ShowEmptyScribble = true
ArtifactConfig.EmptyScribbleColor = Color3.fromRGB(15, 16, 15)
-- Cor do número flutuante do dano extra da Jakalopita (MaxHpHit), igual em toda tela: luta, Arena e briga (13/11/2026)
ArtifactConfig.MaxHpHitColor = Color3.fromRGB(196, 96, 255)
-- Jakalopita contra o Chefão do rodízio (TowerBossConfig; 15/11/2026, pedido do usuário): só esta fração do dano extra
-- (TowerService põe MaxHpHitShare no chefe). Os chefes da Torre levam o dano inteiro
ArtifactConfig.MaxHpHitBossShare = 0.4 -- 20/11/2026 (pedido do usuário): 60% menos; era 0.5
-- Jakalopita na Piñata (16/11/2026, pedido do usuário): Percent × isto do dano de cada golpe, à parte (1% → +7%;
-- 08/12/2026: 10, era 5; 7 no mesmo dia, pedido do usuário: 7% de dano a cada 1% da Jakalopita)
ArtifactConfig.MaxHpHitPinataMultiplier = 7
-- Cor do número do dano extra do Julgamento de Eyros (FirstStrike; 14/11/2026, pedido do usuário: amarelo)
ArtifactConfig.FirstStrikeColor = Color3.fromRGB(255, 225, 40)
-- Cor do número do dano dos espinhos (Cacto e passivas Reflect; 15/11/2026, pedido do usuário): branco com 🌵 do lado,
-- igual em toda luta (Torre/PvP, Arena e briga do Coliseu)
ArtifactConfig.ThornsColor = Color3.fromRGB(255, 255, 255)
-- Julgamento (14/11/2026, pedido do usuário): vale no 1º turno inteiro; golpe de habilidade ou em área ganha só esta
-- fração do extra (o ataque básico num alvo, o extra inteiro; BattleEngine/BrawlSkills strike)
ArtifactConfig.FirstStrikeAreaShare = 0.33
-- Transparência do ícone no slot enquanto o mouse está em cima de um artefato (prévia)
ArtifactConfig.PreviewTransparency = 0.45

-- Cor do risco do slot por raridade (o Mítico é a cor exata da imagem do usuário; o Prismático anima, ver RarityPaint)
ArtifactConfig.ScribbleColors = {
	Common = Color3.fromRGB(143, 143, 143),
	Uncommon = Color3.fromRGB(67, 168, 76),
	Rare = Color3.fromRGB(50, 118, 214),
	Epic = Color3.fromRGB(143, 67, 193),
	Legendary = Color3.fromRGB(214, 143, 25),
	Mythic = Color3.fromRGB(215, 44, 44),
}

local APPLE_NAME = "Maçã Dourada"
local APPLE_HITS = 5 -- 11/12/2026 (pedido do usuário): a cada 5 ataques (era 4; antes 3)
-- Cura de cada raridade. 14/11/2026 (pedido do usuário): Prismático 7% (era 10%) e as outras na mesma proporção
-- (× 0,7, de meio em meio; eram 2/3/4/5/6,5/8%)
-- 15/11/2026 (pedido do usuário): passo de 0,75 de Comum a Mítico e o dobro (1,5) do Mítico para o Prismático
-- 11/12/2026 (pedido do usuário): Prismático 11% (era 7%) e as outras subindo junto (× ~1,6): passo de 1,25 de
-- Comum a Mítico e +2 do Mítico para o Prismático (eram 1,75/2,5/3,25/4/4,75/5,5/7%)
local APPLE_HEAL = {
	Common = 0.0275,
	Uncommon = 0.04,
	Rare = 0.0525,
	Epic = 0.065,
	Legendary = 0.0775,
	Mythic = 0.09,
	Secret = 0.11,
}

local list: { Artifact } = {}
local byId: { [string]: Artifact } = {}

for _, rarity in RarityConfig.List do
	local heal = APPLE_HEAL[rarity.Id]
	if heal then
		-- "1,75", "2,5" ou "4" (com vírgula, sem zero à toa no fim)
		local percent = math.floor(heal * 10000 + 0.5) / 100
		local percentText = if percent % 1 == 0
			then string.format("%d", percent)
			else (string.format("%.2f", percent):gsub("0+$", ""):gsub("%.", ","))
		local artifact: Artifact = {
			Id = `GoldenApple_{rarity.Id}`,
			Base = "GoldenApple",
			Rarity = rarity.Id,
			Name = APPLE_NAME,
			Image = ArtifactConfig.Images.Apple,
			BorderCell = ArtifactConfig.BorderSheet.Cells.Apple,
			Description = `Cura {percentText}% da Vida a cada {APPLE_HITS} ataques causados ou recebidos.`,
			Effects = {
				{ Type = "HealEveryHits", Percent = heal, Every = APPLE_HITS, Name = APPLE_NAME, Silent = true },
			},
		}
		table.insert(list, artifact)
		byId[artifact.Id] = artifact
	end
end

-- Artefatos de stat (13/11/2026, pedido do usuário): de Comum a Prismático, em linha reta e arredondado.
--   Stat   = +% no total do stat (Hp/Atk/Spd, campo Stats)
--   Effect = efeito de luta (Silent) com o valor em Field: crítico e esquiva = Chance (o crítico usa o multiplicador
--            base); escudo = Percent da Vida máxima no começo da luta
--   Xp     = +% da Aura que o brainrot ganha no fim da luta (campo XpBonus; Server/Services/TowerService)
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
local STAT_STEPS =
	{ Common = 0.06, Uncommon = 0.08, Rare = 0.1, Epic = 0.12, Legendary = 0.14, Mythic = 0.16, Secret = 0.2 }
-- Tridente (Ataque; 14/11/2026, pedido do usuário): Prismático 16% (era 20%, o STAT_STEPS) e os outros mais baixos junto
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
-- 20/11/2026 (pedido do usuário): Prismático 24%, mesma regra; passo 3 (Comum 3%). Era 2/4/6/8/10/12/16
-- 20/11/2026 (pedido do usuário, o Comum tinha ficado baixo demais): Comum 8% e Prismático 22%, mesma regra; passo 2.
-- Era 3/6/9/12/15/18/24
local ATTACK_STEPS =
	{ Common = 0.08, Uncommon = 0.1, Rare = 0.12, Epic = 0.14, Legendary = 0.16, Mythic = 0.18, Secret = 0.22 }
-- Esquiva (Bambu): 3% (Comum) a 15% (Prismático), de 2 em 2 (13/11/2026, pedido do usuário; era 2% a 10%)
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
-- 20/11/2026 (pedido do usuário): Prismático 18%, mesma regra; passo 2 (Comum 4%). Era 4,5/6/7,5/9/10,5/12/15
local DODGE_STEPS =
	{ Common = 0.04, Uncommon = 0.06, Rare = 0.08, Epic = 0.1, Legendary = 0.12, Mythic = 0.14, Secret = 0.18 }
-- Sapatos do Fred (Velocidade; 20/11/2026, pedido do usuário): Prismático 24%, mesma regra; passo 2,5 (Comum 6,5%).
-- Era o STAT_STEPS (6 a 20%)
-- 20/11/2026 (pedido do usuário): Comum 9%, Prismático 24% igual; passo 2 e salto 5 (o exato daria 2,14). Era 6,5 a 24
local SPEED_STEPS =
	{ Common = 0.09, Uncommon = 0.11, Rare = 0.13, Epic = 0.15, Legendary = 0.17, Mythic = 0.19, Secret = 0.24 }
-- Flecha Certeira (crítico; 20/11/2026, pedido do usuário): Prismático 28%, mesma regra; passo 3 (Comum 7%).
-- Era o STAT_STEPS (6 a 20%)
-- 20/11/2026 (pedido do usuário): Comum 10%, Prismático 28% igual; passo 2,5 e salto 5,5 (o exato daria 2,57). Era 7 a 28
local CRIT_STEPS =
	{ Common = 0.1, Uncommon = 0.125, Rare = 0.15, Epic = 0.175, Legendary = 0.2, Mythic = 0.225, Secret = 0.28 }
-- Escudo: linha reta de 2% (Comum) a 10% (Mítico) e um pulo para 12% no Prismático (pedido do usuário)
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
local SHIELD_STEPS =
	{ Common = 0.015, Uncommon = 0.03, Rare = 0.045, Epic = 0.06, Legendary = 0.075, Mythic = 0.09, Secret = 0.12 }
-- Roubo de vida (Lâmina de Dante; 13/11/2026, pedido do usuário): 2% (Comum) a 19% (Prismático, 25/11/2026)
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
-- 25/11/2026 (pedido do usuário): Prismático 16% → 19%, Comum fica 2%; o meio de 2,5 em 2,5 (de meio em meio, regra do
-- usuário) e o salto do Mítico para o Prismático 4,5 (era 2/4/6/8/10/12/16)
local LIFESTEAL_STEPS = {
	Common = 0.02,
	Uncommon = 0.045,
	Rare = 0.07,
	Epic = 0.095,
	Legendary = 0.12,
	Mythic = 0.145,
	Secret = 0.19,
}
-- Jakalopita (13/11/2026, pedido do usuário: 0,5% no Comum e 4% no Prismático; o meio é escolha minha, crescendo
-- devagar no começo): % da Vida MÁXIMA do alvo de dano extra em todo golpe que acerta (efeito MaxHpHit; motor da luta,
-- Arena e briga; número roxo à parte, ArtifactConfig.MaxHpHitColor)
-- 15/11/2026 (pedido do usuário): Prismático 4% → 3% e o meio refeito (era 0,75/1/1,5/2/3)
-- 15/11/2026 (pedido do usuário): passo de 0,25 (com 0,5 o Comum ficaria abaixo de zero) e o dobro no Prismático
-- 12/12/2026 (pedido do usuário): Prismático 3% → 4% e todas as outras na mesma proporção (× 4/3; era 1,25/1,5/1,75/2/
-- 2,25/2,5/3); quebrados acabando em 5 (1,65/2,35/2,65/3,35)
local MAX_HP_HIT_STEPS =
	{ Common = 0.0165, Uncommon = 0.02, Rare = 0.0235, Epic = 0.0265, Legendary = 0.03, Mythic = 0.0335, Secret = 0.04 }
-- Julgamento de Eyros (14/11/2026, pedido do usuário; só de Épico para cima): o PRIMEIRO golpe do brainrot na luta
-- dá um dano extra à parte = Percent × o Ataque dele (efeito FirstStrike; não aumenta o golpe; número amarelo,
-- ArtifactConfig.FirstStrikeColor)
-- 20/11/2026 (pedido do usuário): em todas as raridades, 50% (Comum) a 200% (Prismático), mesmo passo de Comum a Mítico
-- e o dobro do Mítico para o Prismático. A conta exata dá passo de 21,43; de meio em meio: passo 21,5 e salto de 42,5.
-- Era só Épico 100 / Lendário 150 / Mítico 200 / Prismático 300
-- 20/11/2026 (pedido do usuário): sem Comum (era 50%); raridade sem número aqui não existe
-- 20/11/2026 (pedido do usuário): de novo só de Épico para cima, 80/120/160/225 (era Incomum 71,5 a Prismático 200)
local FIRST_STRIKE_STEPS = {
	Epic = 0.8,
	Legendary = 1.2,
	Mythic = 1.6,
	Secret = 2.25,
}
-- Vinho de Pedro (14/11/2026, pedido do usuário): redução de dano de 3% (Comum) a 12% (Prismático), em linha reta
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
-- 20/11/2026 (pedido do usuário): Prismático 18%, mesma regra; passo 2 (Comum 4%). Era 1,5/3/4,5/6/7,5/9/12
-- 20/11/2026 (pedido do usuário): Comum 8%, Prismático 18% igual; passo 1,5 e salto 2,5 (o exato daria 1,43). Era 4 a 18
local REDUCTION_STEPS =
	{ Common = 0.08, Uncommon = 0.095, Rare = 0.11, Epic = 0.125, Legendary = 0.14, Mythic = 0.155, Secret = 0.18 }
-- Cacto (14/11/2026, pedido do usuário): espinhos de 6% (Comum) a 30% (Prismático), de 4 em 4 (efeito Reflect: do dano
-- recebido volta em quem bateu). 15/11/2026 (pedido do usuário): Prismático 50% e depois de volta a 30%
-- 15/11/2026 (pedido do usuário): mesmo passo de Comum a Mítico e o dobro do Mítico para o Prismático, de meio em meio
-- 20/11/2026 (pedido do usuário): 8% (Comum) a 24% (Prismático), mesma regra. A conta exata dá passo de 2,29; de 0,25 em
-- 0,25 (de meio em meio não fecha): passo 2,25 e salto de 4,75. Era 9/12/15/18/21/24/30
local THORNS_STEPS = {
	Common = 0.08,
	Uncommon = 0.1025,
	Rare = 0.125,
	Epic = 0.1475,
	Legendary = 0.17,
	Mythic = 0.1925,
	Secret = 0.24,
}
-- Chamas de Goes (15/11/2026, pedido do usuário: 10% no Comum e 65% no Prismático; o meio é escolha minha, quase em
-- linha reta): penetração de escudo E de redução de dano, o mesmo número nas duas (efeito Pierce, BattleEngine/BrawlSkills)
--   escudo: esta fração do golpe vai direto na Vida, o resto no escudo (16/11/2026: 40% = 40% na Vida, 60% no escudo)
--   redução: tira esta fração da redução de dano do alvo (10% de redução e 40% de penetração = 6%)
-- 16/11/2026 (pedido do usuário): 15% no Comum e 40% no Prismático; o meio é escolha minha, de 4 em 4
-- 18/11/2026 (pedido do usuário): a de ESCUDO é só 2/3 desse número, arredondado para o % inteiro mais perto
-- (PIERCE_SHIELD_SCALE + scaled; 40% → 27%)
local PIERCE_STEPS =
	{ Common = 0.15, Uncommon = 0.19, Rare = 0.23, Epic = 0.27, Legendary = 0.31, Mythic = 0.35, Secret = 0.4 }
local PIERCE_SHIELD_SCALE = 2 / 3

-- value × scale arredondado para o % inteiro mais perto (0,1533 → 0,15)
-- Fragrância de Luana (14/12/2026, pedido do usuário: 50% no Prismático; efeito HealCut): ataques e habilidades cortam
-- as curas recebidas pelo alvo por 2 turnos. Mesma regra dos outros: passo igual de Comum a Mítico (4) e o dobro no
-- Prismático (8)
local HEAL_CUT_STEPS =
	{ Common = 0.22, Uncommon = 0.26, Rare = 0.3, Epic = 0.34, Legendary = 0.38, Mythic = 0.42, Secret = 0.5 }
local HEAL_CUT_TURNS = 2

local function scaled(value: number, scale: number): number
	return math.floor(value * scale * 100 + 0.5) / 100
end
-- Aura: mesmo passo de Comum a Mítico e um salto maior no Prismático (15/11/2026, pedido do usuário)
-- 22/11/2026 (pedido do usuário): Comum 20% e Prismático 60% (eram 9% e 30%), de 6 em 6 até o Mítico
local XP_STEPS =
	{ Common = 0.2, Uncommon = 0.26, Rare = 0.32, Epic = 0.38, Legendary = 0.44, Mythic = 0.5, Secret = 0.6 }
local STAT_ARTIFACTS = {
	-- 13/11/2026 (pedido do usuário): a Vida passou da Carapaça para o Peitoral; a Carapaça dá escudo (o id continua Heart)
	{ Base = "Chestplate", Name = "Peitoral de Gripp", Image = "Chestplate", Stat = "Hp", Text = "de Vida" },
	{
		Base = "Heart",
		Name = "Carapaça de Dziga",
		Image = "Heart",
		Effect = "Shield",
		Field = "Percent",
		Steps = SHIELD_STEPS,
		Text = "da Vida de escudo no começo da luta",
	},
	{
		Base = "Arrow",
		Name = "Flecha Certeira",
		Image = "Arrow",
		Effect = "Crit",
		Steps = CRIT_STEPS,
		Text = "de chance de crítico",
	},
	{
		Base = "Dagger",
		Name = "Bambu", -- 13/11/2026 (pedido do usuário): era "Adaga Esquiva" (o id continua Dagger)
		Image = "Dagger",
		Effect = "Dodge",
		Steps = DODGE_STEPS,
		Text = "de chance de esquivar",
	},
	{
		Base = "Trident",
		Name = "Tridente Feroz",
		Image = "Trident",
		Stat = "Atk",
		Steps = ATTACK_STEPS,
		Text = "de Ataque",
	},
	-- 14/11/2026 (pedido do usuário): era "Botas Ligeiras" (o id continua Boots)
	{
		Base = "Boots",
		Name = "Sapatos do Fred",
		Image = "Boots",
		Stat = "Spd",
		Steps = SPEED_STEPS,
		Text = "de Velocidade",
	},
	{
		Base = "Eye",
		Name = "Olho de Ha'gna",
		Image = "Eye",
		Xp = true,
		Steps = XP_STEPS,
		Text = "de Aura no fim de cada luta",
	},
	{
		Base = "Scythe",
		Name = "Lâmina de Dante",
		Image = "Scythe",
		Effect = "Lifesteal",
		Field = "Percent",
		Steps = LIFESTEAL_STEPS,
		Text = "do dano causado vira Vida",
	},
	{
		Base = "Crystal",
		Name = "Jakalopita",
		Image = "Crystal",
		Effect = "MaxHpHit",
		Field = "Percent",
		Steps = MAX_HP_HIT_STEPS,
		-- 14/11/2026 (pedido do usuário): deixar claro que vale em ataques E habilidades
		Text = "da Vida máxima do alvo de dano extra a cada golpe, em ataques e habilidades",
		-- 08/12/2026 (pedido do usuário): ignora redução de dano, não escudo. O motor já fazia assim (o extra vai pelo
		-- hurt/damage, que só olha escudo; a redução fica no cálculo do golpe): agora o texto diz
		Note = "Ignora redução de dano, mas não escudos.\nTem 40% de eficácia contra super chefões.",
	},
	{
		Base = "Judgment",
		Name = "Julgamento de Eyros",
		Image = "Judgment",
		Effect = "FirstStrike",
		Field = "Percent",
		Steps = FIRST_STRIKE_STEPS,
		Describe = function(text: string): string
			return `Durante seu primeiro turno, seus danos causam um extra de {text}% do seu Ataque. Habilidades e dano em área têm 33% de eficácia.`
		end,
	},
	{
		Base = "Wine",
		Name = "Vinho de Pedro",
		Image = "Wine",
		Effect = "DamageReduction",
		Field = "Percent",
		Steps = REDUCTION_STEPS,
		Text = "de redução de dano",
	},
	{
		Base = "Cactus",
		Name = "Cacto",
		Image = "Cactus",
		Effect = "Reflect",
		Field = "Percent",
		Steps = THORNS_STEPS,
		Text = "de espinhos",
		Describe = function(text: string): string
			-- 18/11/2026 (pedido do usuário): duas linhas
			return `+{text}% de espinhos\n{text}% do golpe que você leva volta para o atacante` -- 19/11/2026: sem a linha da redução de dano (pedido do usuário)
		end,
	},
	{
		Base = "Torch",
		Name = "Chamas de Goes",
		Image = "Torch",
		Effect = "Pierce",
		Fields = { "ShieldPierce", "ReductionPierce" },
		FieldScale = { ShieldPierce = PIERCE_SHIELD_SCALE },
		Steps = PIERCE_STEPS,
		-- format(número) = o texto de um número ("27"), para os campos com FieldScale
		Describe = function(text: string, value: number, format: (number) -> string): string
			-- 15/11/2026 (pedido do usuário): só as duas linhas
			return `+{format(scaled(value, PIERCE_SHIELD_SCALE))}% penetração de escudo\n+{text}% penetração de redução de dano`
		end,
	},
	{
		Base = "Perfume",
		Name = "Fragrância de Luana",
		Image = "Perfume",
		Effect = "HealCut",
		Field = "Percent",
		Extra = { Turns = HEAL_CUT_TURNS },
		Steps = HEAL_CUT_STEPS,
		Describe = function(text: string): string
			return `Seus ataques e habilidades reduzem as curas recebidas do alvo em {text}% por {HEAL_CUT_TURNS} turnos.`
		end,
	},
}

-- "4", "0,5" ou "0,75" (com vírgula, sem zero à toa no fim)
local function percentText(value: number): string
	local percent = math.floor(value * 10000 + 0.5) / 100
	if percent % 1 == 0 then
		return string.format("%d", percent)
	end
	local text = string.format("%.2f", percent):gsub("0+$", "")
	return (text:gsub("%.", ","))
end

-- Efeito de luta de um artefato: o número vai em Field (ou Chance); com Fields, o mesmo número em todos, × FieldScale
-- do campo arredondado para o % inteiro (Chamas de Goes: escudo = 2/3 da redução)
local function effectOf(kind: any, value: number): any
	local effect: any = { Type = kind.Effect, Name = kind.Name, Silent = true }
	for _, field in kind.Fields or { kind.Field or "Chance" } do
		local scale = (kind.FieldScale or {})[field]
		effect[field] = if scale then scaled(value, scale) else value
	end
	for key, extra in kind.Extra or {} do
		effect[key] = extra
	end
	return effect
end

for _, kind: any in STAT_ARTIFACTS do
	for _, rarity in RarityConfig.List do
		local value = (kind.Steps or STAT_STEPS)[rarity.Id]
		if value then
			local artifact: Artifact = {
				Id = `{kind.Base}_{rarity.Id}`,
				Base = kind.Base,
				Rarity = rarity.Id,
				Name = kind.Name,
				Image = (ArtifactConfig.Images :: any)[kind.Image],
				BorderCell = ArtifactConfig.BorderSheet.Cells[kind.Image],
				Description = if kind.Describe
					then kind.Describe(percentText(value), value, percentText)
					else `+{percentText(value)}% {kind.Text}.`,
				-- O número do artefato em texto ("6%"), para a tabela por raridade no cartão (15/11/2026)
				ValueText = `{percentText(value)}%`,
				Note = kind.Note,
				Stats = if kind.Stat then { [kind.Stat] = value } else nil,
				XpBonus = if kind.Xp then value else nil,
				Effects = if kind.Effect then { effectOf(kind, value) } else {},
			}
			table.insert(list, artifact)
			byId[artifact.Id] = artifact
		end
	end
end

ArtifactConfig.List = list

function ArtifactConfig.get(id: string?): Artifact?
	return if id then byId[id] else nil
end

-- Descrição com o adendo (Note) numa linha à parte, em itálico: só em texto com RichText ligado
function ArtifactConfig.fullDescription(artifact: Artifact): string
	return if artifact.Note then `{artifact.Description}\n\n<i>{artifact.Note}</i>` else artifact.Description
end

-- Efeitos de luta do artefato (lista vazia se não tiver)
function ArtifactConfig.effects(id: string?): { [string]: any }
	local artifact = ArtifactConfig.get(id)
	return if artifact then artifact.Effects else {}
end

-- +% de Aura que o artefato dá no fim da luta (0 sem)
function ArtifactConfig.xpBonus(id: string?): number
	local artifact = ArtifactConfig.get(id)
	return if artifact then artifact.XpBonus or 0 else 0
end

-- +% do artefato num stat ("Hp", "Atk", "Spd")
function ArtifactConfig.statBonus(id: string?, key: string): number
	local artifact = ArtifactConfig.get(id)
	return if artifact and artifact.Stats then artifact.Stats[key] or 0 else 0
end

-- Dois artefatos por brainrot (14/11/2026, pedido do usuário): campo do brainrot de cada lugar. O 1º continua sendo o
-- "Artifact" de sempre (saves antigos valem sem migração)
ArtifactConfig.SlotFields = { "Artifact", "Artifact2" }

-- Campo do lugar `slot` (1 ou 2; qualquer outra coisa = 1)
function ArtifactConfig.slotField(slot: any): string
	return ArtifactConfig.SlotFields[if slot == 2 then 2 else 1]
end

-- Ids dos artefatos que o brainrot está usando, na ordem dos lugares (sem os vazios)
function ArtifactConfig.equipped(brainrot: any): { string }
	local ids = {}
	if brainrot then
		for _, field in ArtifactConfig.SlotFields do
			local id = brainrot[field]
			if ArtifactConfig.get(id) then
				table.insert(ids, id)
			end
		end
	end
	return ids
end

-- Artefatos em RichText para balões (16/11/2026, pedido do usuário: luta 1x1 e chefes da Torre): uma linha por
-- artefato, "🔮 Nome" na cor da raridade e o que ele faz; sem nenhum, `empty` (ou "")
function ArtifactConfig.richList(ids: { string }, empty: string?): string
	local lines = {}
	for _, id in ids do
		local artifact = ArtifactConfig.get(id)
		if artifact then
			table.insert(
				lines,
				`🔮 <b>{RarityConfig.richName(artifact.Rarity, artifact.Name)}</b>: {artifact.Description}`
			)
		end
	end
	return if #lines > 0 then table.concat(lines, "\n") else empty or ""
end

-- Efeitos de luta dos dois artefatos do brainrot juntos (lista nova)
function ArtifactConfig.effectsOf(brainrot: any): { [string]: any }
	local all = {}
	for _, id in ArtifactConfig.equipped(brainrot) do
		for _, effect in ArtifactConfig.effects(id) do
			table.insert(all, effect)
		end
	end
	return all
end

-- +% de Aura dos dois artefatos somados
function ArtifactConfig.xpBonusOf(brainrot: any): number
	local total = 0
	for _, id in ArtifactConfig.equipped(brainrot) do
		total += ArtifactConfig.xpBonus(id)
	end
	return total
end

-- +% dos dois artefatos somados num stat
function ArtifactConfig.statBonusOf(brainrot: any, key: string): number
	local total = 0
	for _, id in ArtifactConfig.equipped(brainrot) do
		total += ArtifactConfig.statBonus(id, key)
	end
	return total
end

-- Artefatos de um inimigo (robôs do PvP e inimigos da Torre; 15/11/2026): `count` (até 2) sorteados na raridade dada,
-- tipos diferentes, só os que fazem algo na luta (o Olho só dá Aura). `rng` = Random (sorteio igual no servidor e no
-- cliente); sem ele, math.random. Põe direto nos campos do brainrot.
function ArtifactConfig.equipRandom(brainrot: any, rarityId: string, count: number, rng: Random?)
	local pool = {}
	for _, artifact in list do
		local useful = artifact.Stats ~= nil or (artifact.Effects ~= nil and #artifact.Effects > 0)
		-- Fragrância de Luana só pela chance própria (BattleTagConfig.perfumeChance)
		if artifact.Rarity == rarityId and useful and artifact.Base ~= "Perfume" then
			table.insert(pool, artifact)
		end
	end
	local slot, bases = 0, {}
	while slot < math.min(count, #ArtifactConfig.SlotFields) and #pool > 0 do
		local index = if rng then rng:NextInteger(1, #pool) else math.random(#pool)
		local artifact = table.remove(pool, index) :: Artifact
		if not bases[artifact.Base] then
			bases[artifact.Base] = true
			slot += 1
			brainrot[ArtifactConfig.SlotFields[slot]] = artifact.Id
		end
	end
end

return ArtifactConfig
]=]
SOURCES["src/shared/Config/BattleFxConfig.luau"] = [=[
--[[
	BattleFxConfig — cores, tempos e tamanhos dos efeitos visuais da luta e da briga.
	Tempos em segundos na velocidade 1x (o BattleController divide no 2x).
]]

local BattleFxConfig = {
	-- "+N Aura" de quem caiu e "NÍVEL N!" de quem subiu no meio da luta (15/11/2026, pedido do usuário): sobe devagar
	-- e reto, por cima de todos os números. Width = largura em studs (maior que os números de dano), Above = studs acima
	-- da cabeça, Rise = quanto sobe em Seconds, Fade = segundos do fim em que some
	-- FeetAbove = studs acima do pé (o "+N Aura" sai no pé de quem caiu; 16/11/2026, pedido do usuário)
	-- Aura = o "+N Aura" dura × Aura do tempo (sobe e some 40% mais rápido; 16/11/2026, pedido do usuário)
	RisePopup = {
		Width = 10,
		Above = 1.5,
		FeetAbove = 0.5,
		Rise = 2.5,
		Seconds = 2,
		Fade = 0.5,
		Aura = 0.6,
		AuraSize = 0.6, -- tamanho do "+N Aura" (10/12/2026, pedido do usuário: 40% menor)
		Stagger = 2.5,
	},
	-- Texto das habilidades (16/11/2026, pedido do usuário: "🌳 RAÍZES!" e outros estavam enormes): todos do tamanho do
	-- "🍎 Maçã Dourada" de cada tela; só o 3º TUNG do Tung fica grande. Height = altura em studs do texto, Pixels =
	-- mínimo em pixels de longe (Arena). BattleFx.bigText usa o do visual (skillTextHeight/skillTextPixels)
	SkillText = {
		Battle = { Height = 1.3 }, -- Torre/PvP: o mesmo dos números e do nome da passiva (popup 5 x 1,3)
		Arena = { Height = 0.754, Pixels = 24 }, -- Arena (evento): popup 2,9 x 0,754 com mínimo de 24 px
		Brawl = { Height = 1.35 }, -- briga do Coliseu: skillText 4,5 x 1,35 (o da maçã)
	},
	-- Pulo na Cabeça do Chimpanzini (13/11/2026, pedido do usuário): sem animação, só a posição: Hops pulos em Seconds,
	-- cada um em arco de HopHeight studs, caindo em cima da cabeça do alvo (o dano sai em cada aterrissagem).
	-- BrawlLift = altura da cabeça do alvo de evento na briga (Patapim, piñata), que não tem modelo de brainrot
	-- Animation (13/11/2026, modelo do Chimpanzini do usuário): o começo do pulo, tocado a cada pulo (do chão e da cabeça
	-- do alvo) e solto quando ele volta para o lugar; modelo sem ela só pula
	HeadJump = { Hops = 3, Seconds = 1, HopHeight = 2.5, ReturnTime = 0.25, BrawlLift = 6, Animation = "power" },
	-- Esmagão do Morangofanto (Fx "Thump"; 16/12/2026, pedido do usuário; Client/UI/ThumpFx): tempos da coreografia, os
	-- mesmos da animação "thump" do modelo (tools/modelgen/species/extra.py): agacha até Crouch, chega no alto em Apex já
	-- de pernas abertas, cai de FallAt até Hit (a pancada: dano, alvo afundando, balão), fica em cima até Stay e volta em
	-- Home. Alturas em studs do chão; SinkShare = quanto do modelo do alvo entra no chão
	Thump = {
		Animation = "thump",
		Crouch = 0.34,
		Apex = 0.72,
		FallAt = 1,
		Hit = 1.2,
		PressTime = 0.09, -- empurra o alvo para dentro do chão
		Stay = 1.75,
		Home = 2.15,
		JumpHeight = 9.5,
		MinDrop = 4, -- alvo alto: o pulo passa pelo menos isto por cima dele
		Hang = 0.5, -- sobe mais um pouquinho parado no alto
		ReturnArc = 2.5,
		Belly = 1.13, -- da sola do pé até a barriga, no tamanho normal
		MinFloor = 0.35, -- a barriga nunca entra no chão
		FaceCamera = 0.85, -- no alto vira para a câmera (as pernas abertas aparecem de frente)
		SinkShare = 0.4,
		RiseTime = 0.45, -- sai do chão quando o atordoamento acaba
		PopBack = 0.4, -- quem não ficou atordoado (imune) sai do chão depois disto
		DodgeLeap = 4, -- esquivou: pula isto para o lado antes de ele cair
		Reach = 12,
		RingColor = Color3.fromRGB(255, 205, 60),
		Rubble = 9,
		RubbleColors = {
			Color3.fromRGB(150, 138, 122),
			Color3.fromRGB(128, 117, 104),
			Color3.fromRGB(171, 159, 141),
		},
		Shake = { Strength = 1, Seconds = 0.45 },
		BrawlScale = 0.8,
		-- Balão de onomatopeia: Image = folha com a estrela e a palavra (assets/fx/Thump.png, tools/paint_thump.py); vazia =
		-- o desenho em código. WordShare = largura da palavra na estrela
		Balloon = {
			Image = "rbxassetid://111754569783984",
			StarRect = { Vector2.new(0, 0), Vector2.new(1024, 600) },
			WordRect = { Vector2.new(0, 600), Vector2.new(1024, 424) },
			WordShare = 0.78,
			Text = "THUMP!",
			Seconds = 1.2,
			InTime = 0.6,
			OutTime = 0.16,
			WordDelay = 0.05,
			Studs = 10,
			MinPixels = 40,
			-- 16/12/2026 (pedido do usuário): nasce perto do centro do esmagado, Above studs mais para cima e Aside para o
			-- lado da tela, e sobe Rise studs enquanto aparece
			Above = 1.2,
			Aside = 1,
			Rise = 3,
			Tilt = 7,
			Ink = Color3.fromRGB(20, 14, 18),
			StarColor = Color3.fromRGB(255, 205, 40),
			CoreColor = Color3.fromRGB(255, 240, 150),
			TextColor = Color3.fromRGB(240, 45, 45),
		},
		-- Apito do pulo (16/12/2026, pedido do usuário): 1 segundo do áudio, quando a animação começa. Sempre 1 s,
		-- também no 2x; fade curto para o segundo inteiro aparecer. Saía tarde (pedido do usuário): At = segundos da
		-- coreografia em que toca, StartAt = pula o começo do arquivo (Duration conta desde o 0 do arquivo)
		JumpSound = {
			Id = "rbxassetid://9113041590",
			Volume = 0.5,
			At = 0, -- junto com o começo da animação (16/12/2026, pedido do usuário)
			StartAt = 0.3,
			Duration = 1.3,
			FadeOutLast = 0.12,
		},
		-- Sons da pancada, juntos (no lugar do de levar golpe)
		HitSounds = {
			{ Id = "rbxassetid://109797577915198", Volume = 0.5, Pitch = 0.75 },
			{ Id = "rbxassetid://72888024559971", Volume = 0.3, Pitch = 0.7, Duration = 1.2, FadeOutLast = 0.4 },
		},
	},
	-- Explosão do golpe final do Tung (07/11/2026, sprite sheet do usuário: assets/fx/Explosion.png, 8 quadros de 70 px
	-- numa fileira). Duration = o total; Size em studs (luta / briga).
	Explosion = {
		Image = "rbxassetid://111103520057697",
		Frames = 8,
		FrameSize = 70,
		Duration = 0.4, -- 07/11/2026: era 0.6 (pedido do usuário)
		-- Quadros que a explosão começa antes da pancada (era 2, para o clarão do 3º quadro cair na hora dela; 08/11/2026:
		-- 0, o usuário via a explosão um pouco antes do dano e da paulada)
		LeadFrames = 0,
		GroundLift = 1, -- studs acima do chão embaixo do alvo (08/11/2026, pedido do usuário)
		Size = 12,
		BrawlSize = 10,
		BombSize = 14, -- bomba do Bombardiro (luta e briga)
	},
	Textures = {
		Sparkle = "rbxasset://textures/particles/sparkles_main.dds",
		Fire = "rbxasset://textures/particles/fire_main.dds",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
	},
	Ring = { Start = 1, End = 9, Time = 0.35, Thickness = 0.2 },
	-- Onda de choque do golpe final do Tung (13/11/2026, pedido do usuário: no lugar da explosão; BattleFx.shockwave):
	-- clarão no chão, 2 anéis abrindo, parede de poeira correndo para fora e pedrinhas voando
	Shockwave = {
		Reach = 11, -- raio (studs) que a onda alcança na luta
		BrawlReach = 9, -- na briga e na Arena
		FlashTime = 0.16,
		RingTime = 0.45,
		RingGap = 0.09, -- o 2º anel sai depois disto
		RingThickness = 0.14,
		Segments = 18, -- placas da parede de poeira
		WallHeight = 2.4,
		WallTime = 0.55,
		DustColor = Color3.fromRGB(214, 190, 150),
		Rocks = 9,
		RockColor = Color3.fromRGB(125, 98, 72),
		RockTime = 0.5,
		RockHeight = 2.5,
	},
	CameraShake = { Amplitude = 0.35, Step = 0.03 },
	TimeStop = {
		Shout = "ZA WARUDO!",
		-- Animação do modelo do Lirilì (14/11/2026, arquivo do usuário): tocada por cima do idle no grito; o relógio
		-- ataca de 0,55 a 1 s, junto com os 4 golpes (0,5 s + 4 × 0,2). Quem não tem a animação fica igual
		Animation = "za_warudo",
		SphereSize = 70,
		SphereTime = 0.45,
		GrayTime = 0.25,
		Saturation = -1,
		Contrast = 0.25,
		Tint = Color3.fromRGB(225, 255, 225),
		ResumeTime = 0.2,
		KnifeFlyTime = 0.12,
		PopupStagger = 0.05,
		-- Sons (04/12/2026, pedido do usuário; Client/UI/TimeStopSound): StartSound no grito, 30% mais rápido (Pitch 1,3),
		-- volume das habilidades (entre a explosão e o revide do Cappuccino), fade out em FadeOutLast. Torre, Chefão, Duelo,
		-- Arena e briga do Coliseu. O som do fim (tempo voltando, 77041878337625) saiu em 04/12/2026 (pedido do usuário)
		-- 04/12/2026 (pedido do usuário): volume 0,27 >> 0,216 (-20%) e fade out 0,75 >> 1,25 s
		StartSound = { Id = "rbxassetid://119688469417636", Volume = 0.216, Pitch = 1.3, FadeOutLast = 1.25 },
	},
	Freeze = { Color = Color3.fromRGB(150, 220, 255), Transparency = 0.4, Shards = 8 },
	Bombs = { PlaneHeight = 12, PlaneTime = 0.4, DropTime = 0.25 },
	-- Pneu da Boneca Ambalabu (Fx "TireRoll"): vira pneu ("power_in", que para no último quadro), rola por
	-- cima de todos os inimigos girando o osso "Tire" e volta rolando. SpinSign inverte o giro se rolar ao contrário.
	TireRoll = {
		Animation = "power_in",
		Bone = "Tire",
		RadiusStuds = 1.02, -- raio do pneu em studs com o modelo no tamanho normal (8 unidades × 0.128)
		SpinSign = -1,
		TransformTime = 0.45,
		TravelTime = 0.75,
		PastTarget = 3, -- studs depois do último inimigo
		ReturnTime = 0.6,
		Text = "🚗 ATROPELOU!", -- 25/11/2026: era 🛞, que não existe na fonte de emoji do Roblox
		Color = Color3.fromRGB(70, 70, 80),
		BrawlTime = 1.2, -- na briga: quanto tempo fica de pneu girando
		-- Som ao virar pneu: BattleFxConfig.RushSounds (27/11/2026)
	},
	Bonk = { HitTime = 0.18, RingGrow = 1.4 },
	Execute = { Text = "EXECUÇÃO!", Color = Color3.fromRGB(255, 60, 60), DarkTime = 0.2 },
	-- Corte da Execução (12/12/2026, animação do usuário assets/fx/ExecuteSlash.gif → tools/gif_to_sheet.py --scale 4):
	-- toca no centro de quem leva o golpe de Execução (carta da Masmorra), FrameTime por quadro na velocidade 1x (o 2x
	-- corta pela metade pelo ctx.scaled). Size = tamanho FIXO do quadro em studs, igual para todo brainrot (pedido do
	-- usuário; pelo print dele: o corte em si fica com uns 55% do quadro). Image vazia = não toca (falta subir)
	-- Impacto dos golpes sem arma de corte nem mordida (12/12/2026, animação do usuário assets/fx/BluntHit.gif →
	-- tools/gif_to_sheet.py --scale 4 --drop-empty --square --mirror-row: 5 quadros, 2ª fileira espelhada): toca em todo
	-- golpe que acerta (com dano) de quem NÃO está em Exclude, perto do centro de quem leva, fixo no mundo (não segue o
	-- brainrot). Jitter = studs de variação para os lados e para cima/baixo (na tela); 50% de chance de espelhar
	-- (MirrorChance). FrameTime = o tempo do GIF (30 ms), igual no 1x e no 2x (12/12/2026, pedido do usuário: não
	-- acelera); Size = studs fixos (7 desde 12/12/2026, pedido do usuário: o dobro). Image vazia = não toca
	BluntHit = {
		Image = "rbxassetid://128477793576355",
		Frames = 5,
		FrameSize = 196,
		FrameTime = 0.03,
		Size = 5.25, -- 12/12/2026 (pedido do usuário): metade (era 10,5; antes 7, antes 3,5)
		Jitter = 2, -- 12/12/2026 (pedido do usuário): variação maior (era 0,6, depois 1,5)
		-- Altura do impacto (12/12/2026, pedido do usuário: um pouco mais alto, mais variação para cima, nunca fora do
		-- brainrot): sorteada entre estas frações da altura de quem leva, de baixo (era o meio ± 45%, no mínimo Jitter)
		Band = { 0.35, 0.95 },
		SideShare = 0.3, -- para os lados no máximo esta fração da altura dele (e no máximo Jitter)
		OverPopups = true, -- por cima dos números de dano (SpriteBurst; 12/12/2026, pedido do usuário)
		MirrorChance = 0.5,
		-- Chefão Patapim do evento (12/12/2026, pedido do usuário: nascia baixo demais): altura do impacto sorteada entre
		-- estas frações da altura dele, de baixo (0,25 = pernas, 0,85 = cara)
		BossHeight = { 0.25, 0.85 },
		-- Outras animações do mesmo impacto (12/12/2026, pedido do usuário: "é apenas outro efeito"): cada golpe sorteia
		-- uma, com a mesma chance, entre a de cima e estas. Mesmo pixel (folha × 4, quadro de 49 px do GIF = Size), mesmas
		-- regras (quem, lugar, tempo, espelho). assets/fx/BluntHit2.gif → tools/gif_to_sheet.py --scale 4 --drop-empty
		-- --square --mirror-row (5 quadros com pixel). Image vazia = fica de fora (falta subir)
		Variants = {
			{ Image = "rbxassetid://96456641458487", Frames = 5, FrameSize = 196, FrameTime = 0.03 },
		} :: { { [string]: any } },
		-- Quem bate com corte (espada, lâmina, ponta) ou mordida (bico também)
		Exclude = {
			CappuccinoAssassino = true, -- espadas
			BrriBrriBicusDicusBombicus = true, -- espada romana
			PotHotspot = true, -- corte
			Pakrahmatmamat = true, -- ponta afiada
			GlorboFruttodrillo = true, -- mordida
			TralaleroTralala = true, -- mordida
			OrcaleroOrcala = true, -- mordida
			SpioniroGolubiro = true, -- bicada
			Morbura = true, -- garras (Claws)
		} :: { [string]: boolean },
	},
	-- Impacto das HABILIDADES (12/12/2026, animação do usuário assets/fx/SkillHit.gif → tools/gif_to_sheet.py --scale 4
	-- --drop-empty --square: 5 quadros de 40 px): toca em todo dano de habilidade (golpe que não é o ataque básico:
	-- onda do Tralalero, Za Warudo, revide, rajada, bolha...) no lugar do BluntHit, perto do centro de quem leva, com a
	-- mesma variação, fixo no mundo. Habilidade de explosão (ExcludeFx) e mordida não tocam (ficam como antes).
	-- FrameTime = o tempo do GIF (40 ms), igual no 1x e no 2x. Size: o pixel do BluntHit (10,5 studs / 49 px) × 40 px.
	-- Image vazia = não toca (falta subir; volta para o BluntHit)
	SkillHit = {
		-- 12/12/2026 (pedido do usuário): desenho novo assets/fx/SkillHit2.gif (era o SkillHit.gif, 138179782540021)
		Image = "rbxassetid://88531324417787",
		Frames = 5,
		FrameSize = 160,
		FrameTime = 0.04,
		Size = 40 * 10.5 / 49, -- pixel do BluntHit de 10,5 studs (o BluntHit encolheu para 5,25 depois; este ficou)
		Jitter = 2, -- como o BluntHit
		Band = { 0.35, 0.95 }, -- como o BluntHit
		SideShare = 0.3,
		OverPopups = true,
		ExcludeFx = {
			Bombs = true, -- TNT do Bombardiro
			Napalm = true, -- Napalm do Bombombini
		} :: { [string]: boolean },
		-- Habilidades de golpe corpo a corpo (12/12/2026, pedido do usuário): tocam o impacto do ataque básico
		-- (BluntHit; corte/mordida seguem o Exclude dele), nunca este
		MeleeFx = {
			Tung = true, -- Tung! Tung! Tung!
			HeadJump = true, -- Chimpanzini
			TireRoll = true, -- Boneca Ambalabu
			Pirouette = true, -- Ballerina
			Coffee = true, -- Espressona (golpe a mais)
			SweetSalty = true, -- Garamararam
			Whistle = true, -- Ta Ta Ta Sahur
			Scan = true, -- Spioniro (bicada)
			Splash = true, -- Bananita (revide)
			Ninja = true, -- Cappuccino (revide)
			Rage = true, -- Odin
			Gallop = true, -- Zibra
			Dash = true, -- Tracotucotulu
			Pierce = true, -- Pakrahmatmamat
			Glitch = true, -- Pot Hotspot
			Thump = true, -- Morangofanto (16/12/2026)
		} :: { [string]: boolean },
	},
	-- Mordida (12/12/2026, animação do usuário assets/fx/Bite.gif → tools/gif_to_sheet.py --scale 2 --drop-empty: 8
	-- quadros): começa Lead s antes da pancada de quem morde, no centro de quem leva, fixa no mundo. FrameTime = o tempo do
	-- GIF (40 ms), igual no 1x e no 2x; Size = studs fixos. Species: "All" = todo golpe e habilidade dele morde (Glorbo);
	-- "Attack" = só o golpe sem habilidade (Tralalero: a habilidade é a onda). Image vazia = não toca (falta subir)
	Bite = {
		Image = "rbxassetid://122040514692427",
		Frames = 8,
		FrameSize = 100,
		FrameTime = 0.04,
		Size = 7,
		OverPopups = true, -- por cima dos números de dano (12/12/2026)
		Lead = 0.1,
		Species = {
			GlorboFruttodrillo = "All",
			TralaleroTralala = "Attack",
			OrcaleroOrcala = "Attack",
		} :: { [string]: string },
	},
	-- Garrada dupla da Morbura (23/12/2026, pedido do usuário; desenho nosso, tools/paint_morbura_claws.py →
	-- assets/fx/MorburaClaws.png): 3 cortes de cada mão nascem pequenos, se cruzam no 1º dano e somem para baixo. Uma por
	-- ataque, no centro do alvo, no lugar do BluntHit. Começa Lead s antes do 1º dano (= os LeadFrames), tempo igual no 1x e
	-- no 2x. Exact = quadros pelo relógio, para o cruzamento cair em cima do dano
	Claws = {
		Image = "rbxassetid://95572932176042",
		Frames = 9, -- entra devagar, fica grande UM quadro no dano e sai depressa, sempre andando (pedido do usuário)
		Columns = 5, -- quadros por fileira da folha
		FrameSize = 124,
		FrameTime = 1 / 30,
		LeadFrames = 3,
		Lead = 0.1,
		Size = 10.4, -- studs (com a folga em volta; o X tem uns 7,5)
		Exact = true,
		OverPopups = true,
		Species = { Morbura = true } :: { [string]: boolean },
	},
	ExecuteSlash = {
		Image = "rbxassetid://74897290326485",
		Frames = 6,
		FrameSize = 128,
		FrameTime = 0.1,
		Size = 9, -- 12/12/2026 (pedido do usuário): o dobro (era 4,5)
		OverPopups = true, -- por cima dos números de dano e de todo texto flutuante da luta (12/12/2026)
	},
	-- Bolha (efeito Bubble, 26/11/2026, pedido do usuário; Client/UI/BubbleTrap): bolha de sabão em volta do brainrot preso,
	-- do tamanho dele; ele sobe um pouco do chão. Estoura no 1º golpe que levar (gotinhas + "POP!" + o extra em dano
	-- verdadeiro num número rosa à parte)
	-- Veneno do Pa Pa Pim Pa Pa Pum (Cheiro de problema, 06/12/2026, pedido do usuário). Color = números do veneno e o
	-- "ENVENENADO"; First = 1º acúmulo num alvo (Client/UI/PoisonFx): ícone grande no centro de cima do brainrot com
	-- "ENVENENADO" embaixo, sobe Rise studs em Seconds e some (Fade s) a partir de FadeAt; Studs = largura do ícone (Arena:
	-- ArenaStuds + mínimo Pixels); FirstSound = som do 1º acúmulo; HitSound = som de quem leva a gororoba (no lugar do de
	-- levar golpe; Client/UI/HitSound); Gororoba = a bola verde que voa da colher até o alvo
	Poison = {
		Color = Color3.fromRGB(150, 230, 70),
		First = { Rise = 2.5, Seconds = 1.2, FadeAt = 0.75, Fade = 0.45, Studs = 3.2, ArenaStuds = 1.8, Pixels = 46 },
		FirstSound = { Id = "rbxassetid://100763130591139", Volume = 0.45 },
		HitSound = { Id = "rbxassetid://127599335301017", Volume = 0.45 },
		Gororoba = {
			Color = Color3.fromRGB(125, 190, 55),
			Size = 0.9, -- studs (× escala da luta)
			ArcHeight = 2.5,
			Seconds = 0.3,
			Drops = 6, -- respingos no alvo
		},
	},
	Bubble = {
		-- Diâmetro = o maior entre o maior lado da caixa do modelo × Fit e a diagonal × Diagonal (cantos quase dentro)
		Fit = 1.1,
		Diagonal = 0.92,
		FloorGap = 0.35, -- studs entre o fundo da bolha e o chão
		MinLift = 0.15, -- sobe no mínimo esta fração da altura do modelo
		GrowTime = 0.55, -- bolha crescendo e ele subindo
		Wobble = 0.03, -- quanto a bolha balança (fração do tamanho)
		WobbleSpeed = 3.2,
		JiggleTime = 0.5, -- "Na bolha": tentou sair e a bolha balançou
		Color = Color3.fromRGB(200, 240, 255),
		Transparency = 0.8,
		Reflectance = 0.2,
		-- Película de brilho em volta (ForceField: listras coloridas como as da bolha de sabão)
		ShimmerColor = Color3.fromRGB(255, 175, 245),
		ShineColor = Color3.new(1, 1, 1), -- reflexo branco do lado da câmera
		-- Estouro
		PopTime = 0.12, -- a película estica e some
		PopStretch = 1.2,
		DropTime = 0.35, -- ele cai de volta no chão
		Drops = 14, -- gotinhas
		DropSpeed = { 5, 10 }, -- studs/s para fora (× o raio da bolha / 2)
		DropUp = 4,
		DropGravity = 35,
		DropLife = { 0.35, 0.6 },
		DropSize = { 0.08, 0.14 }, -- fração do raio
		Text = "POP!",
		TextColor = Color3.fromRGB(140, 225, 255),
		EnterText = "💧 NA BOLHA!",
		HoldText = "💧 Na bolha",
		-- Som de lançar a bolha (27/11/2026, pedido do usuário): toca quando o Prr Prr Aquapim começa a habilidade, 40%
		-- mais grave (Pitch 0,6 = PlaybackSpeed). Torre, Chefão, Duelo e Arena
		CastSound = { Id = "rbxassetid://87546087923285", Volume = 0.36, Pitch = 0.6 }, -- 0,45 >> 0,36 (27/11/2026, -20%)
		-- Som da bolha estourando (27/11/2026, pedido do usuário; Client/UI/BubbleTrap.pop): golpe, fim do tempo na
		-- Arena, bolha nova por cima e morte dentro dela
		PopSound = { Id = "rbxassetid://97444321740640", Volume = 0.56 }, -- 0,45 >> 0,56 (27/11/2026, +25%)
	},
	Colors = {
		Ink = Color3.fromRGB(120, 60, 200),
		Zap = Color3.fromRGB(255, 240, 80),
		Thorns = Color3.fromRGB(90, 200, 90),
		Fire = Color3.fromRGB(255, 120, 40),
		Gold = Color3.fromRGB(255, 210, 80),
		Wave = Color3.fromRGB(70, 160, 255),
		Banana = Color3.fromRGB(255, 225, 60),
		Rose = Color3.fromRGB(255, 150, 200),
	},
	-- Efeito de cada habilidade: Color, Text (some se nil) e Shots (projéteis do dono até o alvo)
	Presets = {
		Zap = { Color = Color3.fromRGB(255, 240, 80), Text = "⚡ ZAP!", Shots = 2 },
		Gallop = { Color = Color3.fromRGB(235, 235, 235), Text = "🦓 GALOPE!" },
		Shell = { Color = Color3.fromRGB(170, 120, 70) },
		CocoShell = { Color = Color3.fromRGB(170, 120, 70) }, -- Casca de Coco nova do Burbaloni (19/11/2026), a mesma cor
		Bubble = { Color = Color3.fromRGB(140, 225, 255) }, -- Bolha do Prr Prr Aquapim (26/11/2026)
		-- Gororoba do Pa Pa Pim Pa Pa Pum (06/12/2026): a bola voando é do BattleFx.gororoba
		Gororoba = { Color = Color3.fromRGB(125, 190, 55), Text = "GOROROBA!", Icon = "Poison" }, -- Icon = StatusConfig.List (07/12/2026)
		Bite = { Color = Color3.fromRGB(250, 245, 225), Text = "🦷 NHAC!" },
		Dash = { Color = Color3.fromRGB(90, 190, 255), Text = "⚡ ARRANCADA!" },
		Glitch = { Color = Color3.fromRGB(80, 255, 220), Text = "📵 SEM SINAL!" },
		Ice = { Color = Color3.fromRGB(170, 230, 255), Text = "🧊 GELOU!", Shots = 4 },
		Pierce = { Color = Color3.fromRGB(255, 225, 90), Text = "✏️ NA PONTA!", Shots = 1 },
		Whistle = { Color = Color3.fromRGB(255, 225, 70), Text = "PRIIII!" },
		Coffee = { Color = Color3.fromRGB(120, 72, 40), Text = "☕ DOPPIO!" },
		Block = { Color = Color3.fromRGB(220, 60, 60), Text = "🛡️ BLOQUEOU!" },
		Scan = { Color = Color3.fromRGB(255, 50, 50), Text = "🎯 ALVO!" },
		Stink = { Color = Color3.fromRGB(130, 190, 60), Text = "🤢 CHULÉ!", Shots = 3 },
		SweetSalty = { Color = Color3.fromRGB(255, 190, 215) },
		Splash = { Color = Color3.fromRGB(80, 180, 255), Text = "🐬 SPLASH!" },
		Float = { Color = Color3.fromRGB(190, 210, 255), Text = "🌌 FLUTUOU!" },
		Coconut = { Color = Color3.fromRGB(245, 245, 235) },
		Fire = { Color = Color3.fromRGB(255, 120, 40), Text = "🔥 QUEIMOU!", Shots = 2 },
		Gunshot = { Color = Color3.fromRGB(255, 225, 90), Text = "RATATÁ!", Shots = 5 },
		Gravity = { Color = Color3.fromRGB(190, 150, 255), Text = "🪐 GRAVIDADE!" },
		Dive = { Color = Color3.fromRGB(255, 255, 255), Text = "✈️ RASANTE!" },
		Rage = { Color = Color3.fromRGB(255, 70, 50), Text = "💪 FÚRIA!" },
		Chomp = { Color = Color3.fromRGB(110, 230, 110), Text = "🍉 NHAC!" },
		Swim = { Color = Color3.fromRGB(190, 225, 255), Text = "🐟 ESCAPOU!" },
		FishHeal = { Color = Color3.fromRGB(110, 240, 160), Text = "🐟 CUROU!" }, -- Trulimero (14/11/2026)
		StarHeal = { Color = Color3.fromRGB(150, 230, 255), Text = "🌌 CUROU!" }, -- Giraffa Celeste (17/11/2026)
		Roots = { Color = Color3.fromRGB(125, 85, 45), Text = "🌳 RAÍZES!" },
		Thump = { Color = Color3.fromRGB(255, 90, 90) }, -- Morangofanto: sem texto (o balão THUMP é do Client/UI/ThumpFx)
		Phoenix = { Color = Color3.fromRGB(255, 200, 70), Text = "✨ SETE VIDAS!" },
		Pirouette = { Color = Color3.fromRGB(255, 150, 200), Text = "🩰 PIRUETA!" },
		Banana = { Color = Color3.fromRGB(255, 225, 60), Text = "🍌 ESCORREGOU!" },
		ShieldPop = { Color = Color3.fromRGB(255, 210, 80), Text = "💥 ESTOUROU!" },
		TireBlast = { Color = Color3.fromRGB(255, 120, 40), Text = "💥 PNEU!" },
		-- Bobrito (15/11/2026): uma bala por golpe da rajada (a luta por turnos desenha à parte, BattleController)
		Burst = { Color = Color3.fromRGB(255, 225, 90), Text = "RATATÁ!", Shots = 1 },
		-- Bombombini (15/11/2026): napalm no inimigo com menos Vida (luta por turnos: BattleController napalmRun)
		Napalm = { Color = Color3.fromRGB(255, 110, 30), Text = "🔥 NAPALM!" },
	},
	-- Rajada do Bobrito na luta por turnos: tiros do lugar dele (sem andar), uma bala por golpe
	-- EndHold (05/12/2026, pedido do usuário): depois da última bala, espera o dano aparecer no alvo antes de passar a vez
	Burst = { Color = Color3.fromRGB(255, 225, 90), Text = "RATATÁ!", BulletSize = 0.35, EndHold = 0.45 },
	-- Estilingue do Indo Ali (Fx "Slingshot"; 16/12/2026, pedido do usuário; Client/UI/SlingStone): a pedra sai em Release
	-- (segundo da animação), fica Flight no ar e o dano sai na chegada. ArenaFlight = na Arena; Brawl = na Piñata
	-- (animação Rate × mais rápida, porque lá o dano sai na hora do golpe). MissShare = até onde ela segue quando o alvo
	-- esquiva. Aims (16/12/2026, pedido do usuário) = quantos graus ele mira para cima com 0, 1, 2, 3 e 4+ brainrots no
	-- caminho, uma animação para cada (attack, attack1 ... attack4; os mesmos AIMS de tools/modelgen/indo_ali_anims.py). A
	-- pedra sai nessa direção; com alguém no caminho o arco tem pelo menos ArcClear studs (senão ela atravessa quem está perto)
	Slingshot = {
		Release = 0.5,
		Aims = { 5, 20, 30, 38, 45 },
		Flight = 0.45,
		ArenaFlight = 0.4,
		Brawl = { Rate = 2.5, Flight = 0.15, Aim = Vector3.new(0, 4, 0) }, -- Aim: dos cascos ao corpo do burro
		Size = 0.9,
		Color = Color3.fromRGB(142, 146, 160),
		Spin = 14, -- rad/s
		HeldScale = 1.6, -- a pedra no couro, na hora de soltar (STONE da animação): a que voa nasce desse tamanho...
		GrowShare = 0.3, -- ...e chega ao Size nesta parte do caminho
		ArcMin = 0.2,
		ArcClear = 2.2,
		-- Sons (16/12/2026, pedidos do usuário): pedra lançada, 20% mais grave; pedra acertando, JUNTO com o som normal de
		-- levar golpe (Client/UI/HitSound)
		ShotSound = { Id = "rbxassetid://82398084015744", Volume = 0.3, Pitch = 0.8 },
		ImpactSound = { Id = "rbxassetid://9113660941", Volume = 0.3 },
		MissShare = 1.12,
		Chips = 5,
		ChipTime = 0.5,
	},
	-- Som de cada tiro da rajada (04/12/2026, pedido do usuário): um dos dois sorteado, tom 20% mais grave a 20% mais agudo,
	-- volume 0,25 (04/12/2026: 0,4 era alto demais). Luta por turnos (BattleController), Arena e briga (preset Burst)
	BurstShotSound = {
		Ids = { "rbxassetid://129282221886898", "rbxassetid://7161124928" },
		Volume = 0.25,
		PitchMin = 0.8,
		PitchMax = 1.2,
	},
	-- Segundo som de cada tiro (04/12/2026, pedido do usuário): Delay depois do disparo, um dos cinco sorteado, no máximo
	-- Duration segundos com FadeOutLast de fade out
	BurstAfterSound = {
		Ids = {
			"rbxassetid://9113630798",
			"rbxassetid://9113630796",
			"rbxassetid://9113630931",
			"rbxassetid://9113630934",
			"rbxassetid://9113630797",
		},
		Volume = 0.1, -- 04/12/2026: era 0,25 (-60%, pedido do usuário)
		Delay = 0.4,
		Duration = 2.5,
		FadeOutLast = 0.5,
	},
	-- Napalm do Bombombini: voa até ficar em cima do alvo, solta a bomba (bola laranja) e volta; fogo no chão depois
	Napalm = {
		Color = Color3.fromRGB(255, 110, 30),
		Text = "🔥 NAPALM!",
		FlyHeight = 7,
		FlyTime = 0.5,
		DropHeight = 6,
		DropTime = 0.3,
		BombSize = 1.1,
		FireTime = 0.8, -- quanto tempo o fogo fica no chão embaixo do alvo
		DodgeLeap = 3.2, -- esquivou: pula isto para o lado enquanto a bomba cai (11/12/2026, pedido do usuário)
	},
	Shot = { Size = 0.6, Time = 0.22, Stagger = 0.04 },
	-- Briga no Coliseu (Parte D)
	Brawl = { RingEnd = 6, RingTime = 0.3, TextTime = 0.7, MaxPerSecond = 6 },
	-- Linha do tempo da luta: espécies cujo retrato mira no osso "head" do modelo (Viewport HeadBone) em vez de 78% da
	-- altura (14/11/2026, pedido do usuário: o relógio do Lirilì fica bem acima e a cabeça não aparecia)
	-- GlorboFruttodrillo também (14/11/2026: crocodilo comprido, a cabeça fica baixa e na frente)
	TimelineHeadBone = { LiriliLarila = true, GlorboFruttodrillo = true, TralaleroTralala = true } :: { [string]: boolean },
	-- Som no golpe da habilidade (16/11/2026, pedido do usuário): espécie → som tocado quando o golpe COM a passiva
	-- acerta (Glorbo: a mordida que agarra). Torre, Chefão, Duelo e, desde 27/11/2026, Arena (Client/UI/HitSound; no lugar
	-- do som de levar golpe)
	-- Som das pancadas da habilidade do Tung (Fx "Tung"; 04/12/2026, pedido do usuário): o som de acertar o taco
	-- (KnockConfig.HitSound), no volume das habilidades; o tom de cada pancada em Pitches (1ª normal, 2ª 25% mais aguda,
	-- 3ª 50%) e a última toca junto o FinalLayer. No lugar do som de levar golpe. Torre, Chefão, Duelo, Arena e briga
	TungHitSounds = {
		Id = "rbxassetid://126657623386649",
		Volume = 0.45,
		Pitches = { 1, 1.25, 1.5 },
		FinalLayer = { Id = "rbxassetid://109797577915198", Volume = 0.45 },
	},
	PassiveHitSounds = {
		GlorboFruttodrillo = { Id = "rbxassetid://115878657073501", Volume = 0.45 }, -- era 0.9 (20/11/2026, -50%)
	} :: { [string]: { Id: string, Volume: number } },
	-- Som do revide (27/11/2026, pedido do usuário): espécie → som tocado quando o revide (evento Counter) acerta.
	-- Torre, Chefão, Duelo e Arena. Volume das habilidades de luta ≈ o da mordida do Glorbo (0,45; pedido do usuário)
	CounterSounds = {
		-- 0,45 >> 0,34 >> 0,255 >> 0,23 (27/11/2026, -25% duas vezes e -10%, pedidos do usuário)
		CappuccinoAssassino = { Id = "rbxassetid://105543594509038", Volume = 0.23 },
		-- Tentáculos do Blueberrini (04/12/2026, pedido do usuário): os dois sons ao mesmo tempo (Layers), no volume do
		-- revide do Cappuccino
		BlueberriniOctopussini = {
			Layers = {
				{ Id = "rbxassetid://127438224839678", Volume = 0.23 },
				{ Id = "rbxassetid://124864876262909", Volume = 0.23 },
			},
		},
	} :: { [string]: any },
	-- Som do golpe básico (27/11/2026, pedido do usuário): espécie → sons de quem BATE (a espada do Cappuccino), um
	-- sorteado por golpe, na hora da pancada (acertando ou não). Golpe básico e som de levar golpe ficam mais baixos que
	-- os de habilidade (0,2 contra 0,45). Torre, Chefão, Duelo e Arena
	-- Default (27/11/2026, pedido do usuário) = de todas as espécies sem linha própria, até ele pedir outros
	AttackSounds = {
		Default = {
			Ids = { "rbxassetid://101467914599270", "rbxassetid://106465952871873", "rbxassetid://121616358851209" },
			Volume = 0.2,
		},
		CappuccinoAssassino = {
			Ids = {
				"rbxassetid://88452555672150",
				"rbxassetid://115938057980190",
				"rbxassetid://99180154348841",
				"rbxassetid://135315310485417", -- 27/11/2026
			},
			Volume = 0.24, -- 0,2 >> 0,24 (27/11/2026, +20%)
		},
		-- Tralalero: usava a mordida do Glorbo de 27/11 a 28/11/2026; voltou ao Default (pedido do usuário)
	} :: { [string]: { Ids: { string }, Volume: number } },
	-- Som de começar o pneu da Boneca Ambalabu e a Arrancada do Tracotucotulu Delapeladustuz (27/11/2026, pedido do
	-- usuário): um dos dois sorteado; o 1º corta em 1,25 s com 0,4 s de fade out. Volume 0,45 >> 0,315 (-30%). Os
	-- atropelados tocam o som de levar golpe normal. Torre, Chefão, Duelo e Arena
	RushSounds = {
		Ids = {
			{ Id = "rbxassetid://92064318020143", Duration = 1.25, FadeOutLast = 0.4 },
			"rbxassetid://131556057993846",
		},
		Volume = 0.315,
	},
	-- Arena (evento, Ranqueada e Duelo amistoso): todos os sons de luta × isto (27/11/2026, pedido do usuário: 35% mais
	-- baixos; UiSound.setScale durante a luta, o clique dos botões fica igual)
	ArenaVolume = 0.65,
	-- Evento da Arena no Coliseu (05/12/2026, pedido do usuário: ouvia-se a luta da Torre): quem só assiste ouve inteiro
	-- até Full studs do centro do Coliseu (na horizontal) e o som some até Silent; longe disso, nada. Lutadores,
	-- Ranqueada e Duelo amistoso ficam de fora (ArenaBattleController)
	ArenaHearing = { Full = 100, Silent = 150 },
	-- Som de receber cura (27/11/2026, pedido do usuário): Maçã Dourada e habilidades de cura (Giraffa Celeste, cura do
	-- mini chefe...), na altura do som de levar golpe; roubo de vida não toca. Cura de vários juntos = um som só
	-- (UiSound.playOnce, OnceGap s). Torre, Chefão, Duelo e Arena
	-- Tom (10/12/2026, pedido do usuário): base 1,3 (+30%) e cada toque sorteia ±20% em volta dela
	-- Efeito de cura (12/12/2026, pedido do usuário; desenhos do usuário em assets/fx/heal → Client/UI/HealSprites, sem
	-- upload; tela em Client/UI/HealFx): 2–3 cruzes sobem do peito, brilho verde claro e o GIF que sobe do pé.
	-- PixelStuds = o MESMO tamanho de pixel nos três desenhos. Tempos em segundos no 1x
	HealFx = {
		MinShare = 0.05, -- cruzes só com cura acima de 5% da Vida máxima; abaixo, os riscos na quantidade mínima (13/12/2026)
		PixelStuds = 0.18, -- 12/12/2026: 50% maior (era 0,12)
		Crosses = { 2, 3 }, -- quantas cruzes por cura
		CrossLife = 0.7,
		CrossFade = 0.3, -- fade nos últimos
		CrossStart = 0.1, -- acima do centro, × a altura do brainrot
		CrossJitterY = 0.25, -- variação da altura de nascer, × a altura (12/12/2026: era 0,08)
		CrossRise = 0.45, -- quanto sobe, × a altura
		CrossSpread = 0.7, -- até onde vai para o lado, × a meia largura (12/12/2026: era 1, depois 0,8)
		CrossGap = 0.06, -- uma cruz nasce depois da outra
		CrossGapX = 0.4, -- no lado, uma cruz longe das outras pelo menos 40% da largura dela (13/12/2026)
		-- Crescer de desenho animado (12/12/2026): { segundos no 1x, tamanho }: 50% → passa de 120% → volta a 90% → 100%
		CrossPop = { { 0, 0.5 }, { 0.1, 1.2 }, { 0.17, 0.9 }, { 0.23, 1 } },
		BigCrossAt = 0.18, -- cura de pelo menos 18% da Vida máxima num tick = uma das cruzes é a grande (e só assim)
		Glow = Color3.fromRGB(170, 255, 170),
		GlowStart = 0.15, -- FillTransparency no começo (igual ao clarão branco de apanhar)
		GlowTime = 0.675, -- sumindo aos poucos (12/12/2026: 50% mais; era 0,45)
		Rises = { 3, 12 }, -- quantos riscos: de 3 (cura 0%) a 12 (cura de 30%+ da Vida máxima); 13/12/2026 (era 8 a 15, antes 5 a 10)
		RiseFull = 0.3,
		RiseTop = 1.3, -- o GIF sobe do pé até 30% acima da altura do brainrot
		RiseJitterY = 0.08, -- variação da altura de nascer, × a altura
		RiseFrameScale = 1.5, -- cada quadro do GIF 50% mais longo e a subida junto, mais devagar (12/12/2026)
		RiseSpread = 0.7, -- até onde vai para o lado, × a meia largura (12/12/2026: era 1, igual às cruzes)
		RiseGapPixels = 2, -- no eixo X, um GIF longe do outro pelo menos isso (pixels do GIF)
	},
	HealSound = {
		Id = "rbxassetid://132889570462667",
		Volume = 0.105 * 1.15, -- 12/12/2026: +15%
		OnceGap = 0.1,
		PitchMin = 1.3 * 0.8,
		PitchMax = 1.3 * 1.2,
	},
	-- Estilhaços (raio da Masmorra; 10/12/2026, pedido do usuário): um dos 3 sorteado, perto do volume da cura; o 3º é
	-- bem mais baixo no arquivo, então toca × 2
	SplashSounds = {
		Ids = {
			"rbxassetid://126094693086466",
			"rbxassetid://88254490992405",
			{ Id = "rbxassetid://90808623060870", VolumeScale = 2 },
		},
		Volume = 0.0546, -- 10/12/2026: 35% mais baixo de novo (era 0,084; antes 0,12; pedido do usuário)
		Duration = 1, -- no máximo 1 s, com fade out de 0,25 s (10/12/2026, pedido do usuário)
		FadeOutLast = 0.25,
		OnceGap = 0.08,
	},
	-- Som de reviver (Sete Vidas do Trippi Troppi, evento Revive; 27/11/2026, pedido do usuário): 30% mais rápido e agudo
	-- (Pitch 1,3), no volume das habilidades. Torre, Chefão, Duelo e Arena
	ReviveSound = { Id = "rbxassetid://112485797063762", Volume = 0.45, Pitch = 1.3 },
	-- Easter egg do Chupa-cabra (18/12/2026, pedido do usuário; Client/UI/ChupaCabraFx): brainrot SEU que cai na
	-- masmorra com Chupa-cabra = a luta congela, branco 50% → 0 em FlashTime, "CHUPA-CABRA" tremendo com raios e
	-- brilhos, confetes das laterais e, depois de Hold s, tudo some de uma vez e volta o revive normal
	ChupaCabra = {
		Hold = 3, -- s do branco até sumir tudo
		FlashTime = 0.25,
		FlashStart = 0.5, -- transparência do branco quando bate
		Colors = { Color3.fromRGB(255, 92, 190), Color3.fromRGB(255, 222, 60), Color3.fromRGB(70, 170, 255) },
		Confetti = 220,
		ConfettiSize = { 0.028, 0.048 }, -- largura de cada confete, em altura da tela
		-- Texto: nasce pequeno, explode até Peak em Time s e quica até 1; tremor só nos primeiros ShakeTime s
		TextBurst = { Time = 0.16, Peak = 1.75, Damping = 5, Bounce = 16 },
		ShakeTime = 0.8, -- peças, metade de cada lado
		-- Sons: At = segundos depois do branco; Count/Over = spam (Count toques espalhados em Over s)
		Sounds = {
			{ Id = "rbxassetid://111050438392103", Volume = 0.6, At = 0, Duration = 0.5, FadeOutLast = 0.25 },
			{ Id = "rbxassetid://132844961288199", Volume = 0.6, At = 0.2 },
			{ Id = "rbxassetid://133030775976421", Volume = 0.6, At = 0.3 },
			{ Id = "rbxassetid://121351852050830", Volume = 0.45, At = 0.3, Count = 15, Over = 1.25 },
		},
	},
	-- Som da onda do Tralalero e do Orcalero (Fx "Wave"; 27/11/2026, pedido do usuário): começa com a onda e, quando ela
	-- acaba, todas as camadas somem em FadeOut s. Torre, Chefão, Duelo e Arena; os atingidos tocam também o som de levar
	-- golpe (Client/UI/HitSound). 2ª camada (27/11/2026, pedido do usuário) 30% mais baixa que a 1ª
	WaveSound = {
		Layers = {
			-- 27/11/2026 (pedido do usuário): as duas 15% mais baixas (eram 0,45 e 0,315)
			{ Id = "rbxassetid://9120610956", Volume = 0.3825 },
			{ Id = "rbxassetid://9126142717", Volume = 0.268 },
		},
		FadeOut = 0.4,
	},
	-- Som de explosão (27/11/2026, pedido do usuário): toda explosão (bombas do Bombardiro, Napalm e explosão ao cair do
	-- Bombombini; Client/UI/ExplosionSound), um sorteado, no volume do revide do Cappuccino, no máximo 1,5 s com 0,4 s de
	-- fade out. Na briga do Coliseu é 3D (MinDistance/MaxDistance), senão só para quem vê a luta
	ExplosionSounds = {
		Ids = {
			"rbxassetid://78626595631946",
			"rbxassetid://18245316227",
			"rbxassetid://72888024559971",
			{ Id = "rbxassetid://139771888058836", VolumeScale = 0.85 }, -- 27/11/2026: 15% mais baixo que os outros
		},
		Volume = 0.3, -- 0,34 >> 0,3 (27/11/2026, -12%)
		Duration = 1.5,
		FadeOutLast = 0.4,
		MinDistance = 30,
		MaxDistance = 120, -- era 220 (05/12/2026, igual ao BrawlSound)
	},
	-- Sons das habilidades na briga do Coliseu (04/12/2026, pedido do usuário; Client/UI/BrawlSound): os mesmos da luta
	-- por turnos, 3D no lugar do brainrot; inteiro até MinDistance, some até MaxDistance
	-- 05/12/2026: MaxDistance 220 → 120 (pedido do usuário: só dentro do Coliseu e um pouco do lado de fora)
	BrawlSound = { MinDistance = 30, MaxDistance = 120 },
	-- Som de LEVAR o golpe básico (27/11/2026, pedido do usuário): espécie de quem BATE → sons do alvo sendo acertado,
	-- um sorteado por golpe que acerta (esquiva = sem som). Default = soco (todos menos o Cappuccino, que bate de espada
	-- e por enquanto não tem). Torre, Chefão, Duelo e Arena
	-- 27/11/2026 (pedido do usuário): volume 0,15 >> 0,105 (-30%), o 83603409008455 sempre 30% mais baixo que os outros
	-- (VolumeScale) e tom sorteado de 25% mais grave a 10% mais agudo (PitchMin/PitchMax, Client/UI/UiSound)
	-- 28/11/2026 (reclamação do usuário: às vezes o golpe saía sem som): medidos no Studio (AudioAnalyzer, pico do RMS),
	-- os socos dão 0,57–0,75 e o 73017895912404 só 0,28, e curto (0,4 s): o fade out de 0,5 s pegava o som inteiro e ele
	-- quase não aparecia. VolumeScale iguala o volume (alvo ≈ 0,53 = 0,75 × 0,7) e FadeMaxShare 0,5 = o fade out pega no
	-- máximo a 2ª metade do som (Client/UI/SoundPool), a pancada do começo sai inteira
	HitSounds = {
		Default = {
			Ids = {
				{ Id = "rbxassetid://83603409008455", VolumeScale = 0.7 },
				"rbxassetid://139691026616274",
				"rbxassetid://9117969878",
				{ Id = "rbxassetid://73017895912404", VolumeScale = 1.85 }, -- 28/11/2026: era o mais baixo (RMS 0,28)
				{ Id = "rbxassetid://109316755832781", VolumeScale = 0.7 }, -- 27/11/2026: mesma altura do 83603409008455
			},
			Volume = 0.105,
			PitchMin = 0.75,
			PitchMax = 1.1,
			FadeMaxShare = 0.5,
		},
		-- Espada do Cappuccino (27/11/2026, pedido do usuário): mesmo volume e variação de tom do soco
		CappuccinoAssassino = {
			-- 28/11/2026: o 128993939721018 era bem mais baixo que o outro (RMS 0,17 contra 0,38): × 2,15
			Ids = { { Id = "rbxassetid://128993939721018", VolumeScale = 2.15 }, "rbxassetid://104212131439216" },
			Volume = 0.126, -- 0,105 >> 0,126 (27/11/2026, +20%)
			PitchMin = 0.75,
			PitchMax = 1.1,
			FadeMaxShare = 0.5,
		},
		-- Mordida (12/12/2026, pedido do usuário): ataque básico de quem morde (BattleFxConfig.Bite.Species; habilidade
		-- não), no lugar do soco, na mesma altura e variação de tom
		Bite = {
			Ids = { "rbxassetid://9125466463", "rbxassetid://9125467298" },
			Volume = 0.105,
			PitchMin = 0.75,
			PitchMax = 1.1,
			FadeMaxShare = 0.5,
		},
	} :: {
		[string]: { Ids: { any }, Volume: number, PitchMin: number?, PitchMax: number?, FadeMaxShare: number? },
	},
	-- Som de bater em metal (02/12/2026, pedido do usuário; Client/UI/HitSound): um sorteado por golpe que acerta
	-- ESCUDO (Absorbed no evento) = toca junto com o som de levar golpe; no Frigo Camelo (geladeira) toca sempre, com ou
	-- sem escudo, NO LUGAR do som de levar golpe. Mesmo volume e variação de tom do soco. Torre, Chefão, Duelo e Arena
	ShieldHitSounds = {
		Ids = {
			"rbxassetid://83740975910780",
			"rbxassetid://9113133597",
			{ Id = "rbxassetid://9119072674", VolumeScale = 0.7 }, -- 30% mais baixo que os outros (pedido do usuário)
		},
		Volume = 0.144375, -- 0,105 >> 0,13125 >> 0,144375 (02/12/2026, +25% e +10%, pedidos do usuário)
		PitchMin = 0.75,
		PitchMax = 1.1,
		FadeMaxShare = 0.5,
		-- Espécies de metal: só este som, sem o de levar golpe
		MetalSpecies = { FrigoCamelo = true } :: { [string]: boolean },
	},
	-- Tung batendo em escudo (08/12/2026, pedido do usuário): um destes, sorteado, JUNTO com o som de metal acima, 25%
	-- mais baixo que ele (golpe dele com escudo absorvendo ou quebrado pelo Quebra-escudo; Client/UI/HitSound)
	TungShieldHitSounds = {
		Ids = { "rbxassetid://89744679041745", "rbxassetid://128763165071133" },
		Volume = 0.144375 * 0.75 * 0.75 * 1.4, -- 10/12/2026: −25%; 11/12/2026: +40% (pedidos do usuário)
		StartAt = 0.2, -- o arquivo começa mudo: pula o silêncio (10/12/2026, pedido do usuário)
		PitchMin = 0.75,
		PitchMax = 1.1,
		FadeMaxShare = 0.5,
		Species = { TungTungTungSahur = true } :: { [string]: boolean },
	},
	-- Som de bater no coco (02/12/2026, pedido do usuário; Client/UI/HitSound): golpe no Burbaloni DENTRO do coco (Casca
	-- de Coco, Client/UI/CocoShell) toca um destes, sorteado, NO LUGAR do som de levar golpe. Mesmo volume e variação de
	-- tom do soco. Torre, Chefão, Duelo e Arena
	CocoHitSounds = {
		Ids = { "rbxassetid://9120888980", "rbxassetid://9120888847", "rbxassetid://9120888730" },
		Volume = 0.105,
		PitchMin = 0.75,
		PitchMax = 1.1,
		FadeMaxShare = 0.5,
	},
} -- Soco de sangue (24/11/2026, efeito "Blood-Punch-01" do usuário, copiado do Studio): toca em quem leva o revide das -- espécies de `Species` (Cappuccino), na hora da pancada, na luta por turnos, na Arena e na briga do Coliseu -- (Client/UI/BloodPunch). Duas folhas de quadros 4x4 que tocam uma vez, viradas para a câmera. -- Tamanho: o do usuário num brainrot de RefHeight studs de altura; cresce com a altura do alvo (MinScale a MaxScale)
(BattleFxConfig :: any).BloodPunch = {
	Species = { CappuccinoAssassino = true },
	RefHeight = 4,
	MinScale = 0.6,
	MaxScale = 3,
	-- Sobe tanto da altura do alvo a partir do chão dele (0,5 = no meio)
	HeightShare = 0.55,
	-- Puxa o efeito para a câmera (studs × escala), para não ficar dentro do modelo
	TowardCamera = 1.5,
	-- [tempo, transparência] (igual nas duas)
	Transparency = { { 0, 0 }, { 0.105985, 0 }, { 0.502494, 0 }, { 1, 1 } },
	Emitters = {
		{
			Name = "Blood1",
			Texture = "rbxassetid://16668936898",
			Lifetime = 0.5,
			Sizes = { { 0, 2.1875 }, { 1, 3.5625 } },
			ZOffset = 0.5,
			Color = Color3.fromRGB(59, 0, 0), -- vermelho bem escuro (24/11/2026, cor nova do usuário)
			Count = 1,
		},
		{
			Name = "Blood2",
			Texture = "rbxassetid://16669046762",
			Lifetime = 0.75,
			Sizes = { { 0, 3.25 }, { 1, 4.3125 } },
			ZOffset = 1,
			Color = Color3.fromRGB(255, 255, 0), -- amarelo (24/11/2026, cor nova do usuário)
			Count = 1,
		},
	},
}

-- Quebra-escudo do Tung (ShieldBreak, 08/12/2026, pedido do usuário): número "-N" em itálico + estilhaços de vidro
-- (Client/UI/SlantText e Client/UI/GlassShards; BattleController e ArenaBattleController)
-- Fragrância de Luana (14/12/2026, pedido do usuário): degradê roxo ondulado passando de cima para baixo no brainrot
-- que acabou de levar o corta-cura, sumindo em FadeSeconds (Client/UI/HealCutFx). Imagens por
-- tools/paint_healcut_stripes.py (assets/ui/mutations/HealCutSum/Diff.png); vazias = sem efeito
BattleFxConfig.HealCut = {
	Sum = "rbxassetid://134538937861747", -- assets/ui/mutations/HealCutSum.png
	Diff = "rbxassetid://106432344893017", -- assets/ui/mutations/HealCutDiff.png
	Direction = Vector3.new(0, 1, 0),
	Spread = 0.8,
	Transparency = 0.35, -- começa assim e vai a 1
	FadeSeconds = 1.25,
	Speed = 1.2, -- voltas da imagem por segundo, descendo
}

-- Pele de metal (carta do Tanque na Masmorra; 16/12/2026, pedido do usuário): degradê de aço azulado andando pelo corpo
-- como o do Arco-íris, um pouco mais forte (o arco-íris usa Transparency 0,55), enquanto a carta está pronta
-- (Client/UI/MetalSkinFx); quebra na pancada com os cacos do ShieldBreak e o BreakSound. Imagens por tools/paint_metal_stripes.py (assets/ui/mutations/MetalSum/Diff.png); vazias =
-- sem efeito
BattleFxConfig.MetalSkin = {
	Sum = "rbxassetid://131638095754458", -- assets/ui/mutations/MetalSum.png
	Diff = "rbxassetid://124402531462447", -- assets/ui/mutations/MetalDiff.png
	Direction = Vector3.new(1, 1, 0.5),
	Spread = 1,
	Transparency = 0.28,
	Speed = 0.35, -- voltas da imagem por segundo
	Every = 1 / 20, -- s entre os passos do degradê
	FadeIn = 0.35,
	BreakSound = table.clone(BattleFxConfig.ShieldHitSounds),
}
-- O som de bater em escudo, 40% mais alto (pedido do usuário)
BattleFxConfig.MetalSkin.BreakSound.Volume *= 1.4

-- Garras da Morbura (23/12/2026, pedido do usuário): os mesmos sons de corte da espada do Cappuccino, o de bater (um por
-- ataque) e o de levar (um em cada um dos 2 golpes)
BattleFxConfig.AttackSounds.Morbura = BattleFxConfig.AttackSounds.CappuccinoAssassino
BattleFxConfig.HitSounds.Morbura = BattleFxConfig.HitSounds.CappuccinoAssassino

BattleFxConfig.ShieldBreak = {
	Side = 0.3, -- o número anda esta fração da largura dele para a direita (um pouco mais para o lado que os outros)
	Shards = {
		-- 08/12/2026 (pedido do usuário: "pouco visíveis"): maiores, mais cacos, mais devagar e somem mais tarde (eram
		-- 12–16, Pixel 3, 520–820 px/s, vida 0,28–0,38 s, FadeFrom 0,55)
		Count = { 18, 24 },
		Lifetime = { 0.36, 0.46 }, -- segundos
		Speed = { 380, 620 }, -- px/s na referência de 720 de altura
		Gravity = 700, -- px/s² (só um pouco: a velocidade de saída é bem maior)
		Drag = 2.2, -- freada por segundo
		Pixel = 5, -- px de tela por pixel do desenho (7x7), na referência de 720
		Spin = 900, -- graus/s no máximo
		StartRadius = 8, -- px: nascem um pouco espalhados em volta do ponto
		FadeFrom = 0.75, -- fração da vida em que começam a sumir
	},
}

-- Onda de choque das explosões (12/12/2026, pedido do usuário): a mesma bolha do Za Warudo (ForceField que cresce do
-- centro e some), sem o cinza. BattleFx.shockSphere; Size = diâmetro final padrão
BattleFxConfig.ShockSphere = {
	Size = 50, -- 12/12/2026, pedido do usuário (era 22, ficava escondida atrás do desenho da explosão)
	Time = 0.45, -- igual ao Za Warudo (SphereTime)
	Color = Color3.fromRGB(220, 255, 140),
	Transparency = 0.3,
}

return BattleFxConfig
]=]
SOURCES["src/shared/Config/BattleTagConfig.luau"] = [=[
--[[
	BattleTagConfig — etiquetas de papel de luta de cada espécie (26/11/2026, pedido do usuário). Usado pelos robôs do
	PvP (Shared/Arena/BotFormation e Shared/Arena/ArenaBots) e pelos artefatos dos inimigos da Torre (Shared/Brainrot/
	TowerRules, 28/11/2026); o jogador não vê.

		Tank         → aguenta pancada (muita Vida, redução, escudo, espinhos, cura)
		AoE          → dano em área (acerta vários inimigos)
		SingleTarget → dano forte num alvo só
		MultiHit     → bate várias vezes num ataque (rajada, pulos, Za Warudo); mais chance de Jakalopita (o dano extra dela
		               sai em cada golpe; 28/11/2026, pedido do usuário). Lirilì e Bobrito: Jakalopita sempre (FixedArtifacts)
		Ranged       → atira de longe (16/12/2026, pedido do usuário): SEMPRE o último da fila (BotFormation.line, inimigos da
		               Masmorra, "Equipar melhores"; na Arena, nunca no meio) e só artefato de dano (Artifacts.Ranged no lugar
		               das outras tabelas, nunca a Fragrância de Luana)

	Uma espécie pode ter mais de uma (Tralalero = AoE + SingleTarget; Boneca Ambalabu = Tank + AoE) ou nenhuma.
	Espécie nova: uma linha em Species (sem linha = sem etiqueta).

		BattleTagConfig.has(espécie, etiqueta) → boolean
		BattleTagConfig.of(espécie)            → { etiqueta } (lista vazia se não tiver)
		BattleTagConfig.artifactWeights(espécie) → tipo de artefato → peso (sorteio dos que não são fixos)
		BattleTagConfig.fixedArtifacts(espécie)  → { tipo } que a espécie sempre leva, na ordem (antes do sorteio)
]]

local BattleTagConfig = {}

BattleTagConfig.Species = {
	-- Comuns
	PenguinoCocosino = { "Tank" },
	BobriniCococosini = { "Tank" },
	PotHotspot = { "SingleTarget" },
	Pakrahmatmamat = { "SingleTarget" },
	-- Incomuns
	OrangutiniAnanassini = { "Tank" },
	BallerinoLololo = { "Tank" },
	BrriBrriBicusDicusBombicus = { "Tank" },
	EspressonaSignora = { "SingleTarget", "MultiHit" }, -- bate de novo até 2 vezes
	SpioniroGolubiro = { "SingleTarget" },
	OrcaleroOrcala = { "AoE" },
	-- Raros
	IlCactoHipopotamo = { "Tank" },
	CocofantoElefanto = { "Tank" },
	RhinoToasterino = { "SingleTarget" },
	-- Épicos
	BlueberriniOctopussini = { "Tank" },
	LaVacaSaturnoSaturnita = { "Tank" },
	-- Lendários
	BobritoBandito = { "SingleTarget", "MultiHit" }, -- rajada de 5 balas
	OdinDinDinDun = { "SingleTarget" },
	GlorboFruttodrillo = { "SingleTarget" },
	ChimpanziniBananini = { "SingleTarget", "MultiHit" }, -- 3 pulos na cabeça
	-- Míticos
	BurbaloniLuliloli = { "Tank" },
	BonecaAmbalabu = { "Tank", "AoE" },
	FrigoCamelo = { "Tank" },
	LiriliLarila = { "AoE", "MultiHit" }, -- Za Warudo: 4 golpes em todos
	BallerinaCappuccina = { "SingleTarget" },
	IndoAli = { "SingleTarget", "Ranged" }, -- estilingue no último da fila; fica sempre atrás
	BombombiniGusini = { "SingleTarget" },
	-- Prismáticos
	BrrBrrPatapim = { "Tank" },
	PrrPrrAquapim = { "Tank" },
	PaPaPimPaPaPum = { "SingleTarget" }, -- veneno + gororoba no 1º alvo
	Morbura = { "SingleTarget", "MultiHit" }, -- ataque duplo com veneno: artefatos por golpe saem duas vezes
	Morangofanto2 = { "Tank" }, -- versão de teste (DEV)
	Morangofanto = { "Tank" }, -- THUMP: 13% da própria Vida máxima
	BombardiroCrocodilo = { "AoE" },
	TralaleroTralala = { "AoE", "SingleTarget" },
	TungTungTungSahur = { "SingleTarget", "MultiHit" }, -- 3 pancadas
	CappuccinoAssassino = { "SingleTarget" },
} :: { [string]: { string } }

-- Artefatos dos robôs do PvP e dos inimigos da Torre por etiqueta: tipo (Base do ArtifactConfig) → peso. Espécie com mais de uma etiqueta soma
-- as tabelas; sem etiqueta usa None. O sorteio é na raridade do brainrot, sem repetir tipo (ArenaBots)
BattleTagConfig.Artifacts = {
	Tank = { Chestplate = 4, Heart = 4, Wine = 4, Cactus = 3, GoldenApple = 3, Scythe = 1 },
	SingleTarget = { Trident = 4, Arrow = 4, Torch = 3, Crystal = 3, Judgment = 2, Scythe = 2, Boots = 1 },
	-- Julgamento e Chamas de Goes valem em CADA alvo da área (o Julgamento a 33%, mas em até 9 alvos), Jakalopita em cada golpe
	AoE = { Judgment = 4, Torch = 4, Crystal = 4, Trident = 3, Arrow = 2, Scythe = 2, Boots = 1 },
	-- Só dano (16/12/2026, pedido do usuário): sem a Lâmina de Dante (roubo de vida), que não serve para quem está atrás
	Ranged = { Trident = 4, Arrow = 4, Torch = 3, Crystal = 3, Judgment = 2, Boots = 1 },
	MultiHit = { Crystal = 4 }, -- soma nas outras etiquetas: Jakalopita em cada golpe
	None = { Trident = 3, Chestplate = 3, Scythe = 3, Arrow = 2, Dagger = 2, Boots = 2, GoldenApple = 2 },
} :: { [string]: { [string]: number } }

-- Fragrância de Luana (Perfume; 14/12/2026, pedido do usuário): fora do sorteio por peso. Chance própria por brainrot,
-- tirada ANTES do sorteio dos outros: AoE 12% (o teto), qualquer outro que não seja Tank 6%, Tank nunca. No máximo uma
-- por brainrot (o sorteio já não repete tipo)
BattleTagConfig.PerfumeChance = { AoE = 0.12, Other = 0.06 }
-- Chance própria da espécie, por cima da regra das etiquetas (Boneca = Tank + AoE: a única Tank que pode ter, com a
-- chance de AoE; 15/12/2026, pedido do usuário)
BattleTagConfig.PerfumeSpecies = { BonecaAmbalabu = 0.12 } :: { [string]: number }

function BattleTagConfig.perfumeChance(speciesId: string?): number
	local own = if speciesId then BattleTagConfig.PerfumeSpecies[speciesId] else nil
	if own then
		return own
	end
	if BattleTagConfig.has(speciesId, "Tank") or BattleTagConfig.has(speciesId, "Ranged") then
		return 0
	end
	if BattleTagConfig.has(speciesId, "AoE") then
		return BattleTagConfig.PerfumeChance.AoE
	end
	return BattleTagConfig.PerfumeChance.Other
end

-- Artefatos que a espécie sempre leva (tipo, na raridade do brainrot), nos primeiros lugares, antes do sorteio dos outros
-- (28/11/2026, pedido do usuário: só os desta lista garantidos; os outros MultiHit só têm mais chance)
BattleTagConfig.FixedArtifacts = {
	LiriliLarila = { "Crystal" }, -- Jakalopita
	BobritoBandito = { "Crystal" }, -- Jakalopita
	BurbaloniLuliloli = { "Cactus" }, -- Cacto (15/12/2026, pedido do usuário)
	FrigoCamelo = { "Chestplate" }, -- Peitoral de Gripp (15/12/2026, pedido do usuário)
	Morangofanto = { "Chestplate" }, -- Peitoral de Gripp (16/12/2026, pedido do usuário): o THUMP bate pela Vida máxima
	Morangofanto2 = { "Chestplate" }, -- versão de teste (DEV)
} :: { [string]: { string } }

-- Peso a mais por espécie, quando a habilidade combina com um artefato (soma em cima da tabela da etiqueta)
BattleTagConfig.SpeciesArtifacts = {
	BombardiroCrocodilo = { Judgment = 4, Torch = 3 }, -- NUKE no 1º ataque em todos os inimigos
	Morbura = { Judgment = 3 }, -- Julgamento inteiro nos dois golpes (23/12/2026)
	LiriliLarila = { Judgment = 2, Torch = 2 }, -- Za Warudo no 1º ataque em todos
	CappuccinoAssassino = { Dagger = 5 }, -- esquiva e revida
	BananitaDolphinita = { Dagger = 4 }, -- contra-ataque ao esquivar
	ZibraZubraZibralini = { Dagger = 4 }, -- bônus depois de esquivar
	IlCactoHipopotamo = { Cactus = 4 }, -- espinhos
	OrangutiniAnanassini = { Cactus = 3 }, -- espinhos
	BallerinoLololo = { Heart = 3 }, -- escudo
} :: { [string]: { [string]: number } }

local EMPTY: { string } = {}

function BattleTagConfig.of(speciesId: string?): { string }
	return if speciesId then BattleTagConfig.Species[speciesId] or EMPTY else EMPTY
end

function BattleTagConfig.has(speciesId: string?, tag: string): boolean
	return table.find(BattleTagConfig.of(speciesId), tag) ~= nil
end

-- Pesos de artefato da espécie (tipo → peso)
function BattleTagConfig.artifactWeights(speciesId: string?): { [string]: number }
	local weights = {}
	local tags = BattleTagConfig.of(speciesId)
	local weighted = {}
	-- Ranged vale no lugar das outras etiquetas (só artefato de dano)
	local ranged = table.find(tags, "Ranged") ~= nil
	for _, tag in if ranged then { "Ranged" } else tags do
		if BattleTagConfig.Artifacts[tag] and tag ~= "MultiHit" then
			table.insert(weighted, tag)
		end
	end
	if #weighted == 0 then
		table.insert(weighted, "None")
	end
	-- MultiHit só soma em cima das outras (sozinha = None + ela)
	if table.find(tags, "MultiHit") then
		table.insert(weighted, "MultiHit")
	end
	for _, tag in weighted do
		for base, weight in BattleTagConfig.Artifacts[tag] do
			weights[base] = (weights[base] or 0) + weight
		end
	end
	for base, weight in (if speciesId then BattleTagConfig.SpeciesArtifacts[speciesId] else nil) or {} do
		weights[base] = (weights[base] or 0) + weight
	end
	return weights
end

-- Tipos fixos da espécie (FixedArtifacts), na ordem
function BattleTagConfig.fixedArtifacts(speciesId: string?): { string }
	return if speciesId then BattleTagConfig.FixedArtifacts[speciesId] or EMPTY else EMPTY
end

return BattleTagConfig
]=]
SOURCES["src/shared/Config/BlockAnimConfig.luau"] = [=[
--[[
	BlockAnimConfig — como cada modelo do Blockbench usa as suas animações no jogo. Esta tabela é a dos modelos
	feitos à mão; os gerados por tools/modelgen ficam em Config/BlockAnimGenerated.

	  Attacks  → golpes na luta: Name = animação, Hit = segundo em que acerta. O normal usa o 1º;
	             a habilidade com Fx usa um por pancada.
	  Reach    → distância (studs) do alvo em que ele para para bater
	  Showcase → animação de parado na vitrine
	  Brawl    → animação de golpe na briga do Coliseu (padrão: a do 1º Attacks)
	  WalkSequence → no lugar do walk/run: estas animações em fila ("hold" no fim), uma depois da outra enquanto anda;
	                 parou = a que está tocando vai até o fim e fica no último quadro (Chimpanzini, 14/11/2026)
	  RunSequence → com WalkSequence: a fila de correr (mesmo tamanho), usada a partir da velocidade de correr; a
	                 próxima da fila sai dela na mesma posição. Desacelerando, a próxima da fila não começa
	  IdleExtras → animações de parado que tocam de vez em quando por cima do idle: Names, Every = { mín, máx } segundos;
	               Alone = têm a pose inteira e tocam no lugar do idle (Morbura, 23/12/2026)
	  Layers   → animações em loop que tocam SEMPRE por cima de todas (idle/walk/run/golpe): Names; PausedBy = animações
	             tocadas pelo Play que tiram a camada enquanto tocam (some e volta junto com elas)
	  Charge   → habilidade que carrega na luta: Bones ficam escondidos na luta e aparecem quando carrega (com
	             Animation); somem no ataque que gasta a carga (BlockAnimController:SetCharged; eventos Charge/Discharge)
	  Parry    → esquivou e vai revidar (luta por turnos): toca Animation no lugar do golpe; Block = segundo da animação em
	             que o golpe de quem bateu chega (a esquiva), Hit = segundo em que o revide acerta. Quem bateu fica parado
	             (Freeze) de Block até Hit (Cappuccino, 14/11/2026). Também vale para o revide SEM esquiva (Blueberrini,
	             18/11/2026: apanhou, Block 0 = a animação começa na pancada, quem bateu congela até o revide)
	  IdleWhileWalking → o idle toca sempre, até andando; o "walk" só soma por cima enquanto anda (sem "run")
	  IdleAlways → o idle é a base SEMPRE, na força toda, e nunca volta ao começo: o tempo dele corre direto, sem dar a
	             volta no fim (contas do arquivo que não fecham no tamanho da animação não pulam). Walk, run, golpes e
	             habilidades (até as "exclusivas") somam por cima dele (Cappuccino, 14/11/2026, pedido do usuário)
	  HorizontalSpeed → walk/run só pela velocidade no chão: subir e descer (pulo, queda) não liga o andar (Cappuccino)
	  Rates    → velocidade de cada animação de parado/andar (idle/walk/run), 1 = normal (Kaiju, 07/12/2026)
	  Gait     → regra própria de andar e correr (Morbura, 23/12/2026, pedido do usuário). RunAt = corre a partir desta
	             parte da velocidade base do jogador (WalkSpeed × OutsideArenaSpeed), abaixo anda; acima dela a animação
	             acelera na mesma medida (+10% de velocidade = 10% mais rápida). Sempre começa andando, por MinWalk
	             segundos ou mais. RunHold = só larga o correr depois deste tempo abaixo da linha (o time que segue
	             perde velocidade por até 0,8 s em cada curva)
	  Cast     → lançar uma habilidade que não é golpe (Bolha): toca Animation e a habilidade sai em Hit segundos
]]

local Generated = require(script.Parent.BlockAnimGenerated) :: { [string]: any }

-- End: quando o golpe termina (padrão: fim da animação). Fx (06/12/2026): golpe só da habilidade com esse Fx (Gororoba
-- do Pa Pa Pim Pa Pa Pum); o golpe normal nunca usa
-- Alone (16/12/2026): a animação tem a pose inteira, com os braços já no lugar (Indo Ali): toca sempre sozinha, nunca
-- somada ao idle, também na academia e na galeria (na luta os golpes já tocam sozinhos)
export type Attack = { Name: string, Hit: number, End: number?, Fx: string?, Alone: boolean? }
export type Entry = {
	Attacks: { Attack }?,
	Reach: number?,
	Showcase: string?,
	Brawl: string?,
	IdleExtras: { Names: { string }, Every: { number }, Alone: boolean? }?,
	WalkSequence: { string }?,
	RunSequence: { string }?,
	Charge: { Animation: string?, Bones: { string } }?,
	Layers: { Names: { string }, PausedBy: { string }? }?,
	Parry: { Animation: string, Block: number, Hit: number }?,
	IdleWhileWalking: boolean?,
	IdleAlways: boolean?,
	HorizontalSpeed: boolean?,
	NoRunToWalk: boolean?, -- do run só sai para o idle (parando), nunca para o walk
	Rates: { [string]: number }?,
	Gait: { RunAt: number, MinWalk: number, RunHold: number }?,
	-- Animação de lançar a habilidade que não é golpe (Bolha do Prr Prr Aquapim, 26/11/2026): Hit = quando ela sai
	Cast: { Animation: string, Hit: number }?,
}

local SPECIES: { [string]: Entry } = {
	-- Modelo do usuário, sem animação "attack": golpe normal com o "interact" (o bote para a frente, no auge em 0,2 s).
	-- Reach 5: o nariz vai 3,6 studs à frente do centro dele. O Bombardeio (Fx "Bombs") e a briga usam o "power".
	BombardiroCrocodilo = { Attacks = { { Name = "interact", Hit = 0.2 } }, Reach = 5, Brawl = "power" },
	-- Modelo do usuário (05/11/2026): sem animação "attack"; golpe normal com o "interact" (bote com a cabeça).
	-- A habilidade (Fx "TireRoll") usa "power_in" e o osso "Tire" girando: ver BattleController/BrawlController.
	BonecaAmbalabu = { Attacks = { { Name = "interact", Hit = 0.18 } }, Reach = 3.6 },
	-- Modelo do usuário (13/11/2026): sem "attack"; golpe com o "interact" (braço para a frente, no auge em 0,15 s).
	-- O "idle_2" toca de vez em quando parada. Pirueta (HurtCharge): na luta a xícara cheia ("cafeCheio") fica
	-- escondida; quando carrega toca o "parry" e ela aparece; some no ataque que gasta a carga.
	BallerinaCappuccina = {
		Attacks = { { Name = "interact", Hit = 0.15 } },
		Reach = 4,
		IdleExtras = { Names = { "idle_2" }, Every = { 6, 14 } },
		Charge = { Animation = "parry", Bones = { "cafeCheio" } },
	},
	-- Modelo do usuário (14/11/2026; saiu do tools/modelgen): golpe com o "attack" (a tromba chicoteia, no alto em
	-- 0,3 s). O relógio flutua sempre ("clock_idle" por cima de tudo), menos no Za Warudo (Fx "TimeStop"), que toca o
	-- "za_warudo" (BattleFxConfig.TimeStop.Animation) somado ao idle, que nunca para
	LiriliLarila = {
		Attacks = { { Name = "attack", Hit = 0.3 } },
		Reach = 4.4,
		Layers = { Names = { "clock_idle" }, PausedBy = { "za_warudo" } },
	},
	-- Modelo do usuário (14/11/2026; saiu do tools/modelgen): golpe com o "attack" (a katana estica em 0,3 s). Esquivou
	-- e revida (Golpe Ninja): "parry", a esquiva em 0,2 s e o revide em 0,45 s (quem bateu fica 0,25 s parado). "walk"
	-- e "run" feitos por nós no arquivo de animação da cópia (assets/models/CappuccinoAssassino): pés virados para a
	-- frente como na referência do usuário; correndo, inclinado com os braços para trás
	-- 14/11/2026 (pedido do usuário): o idle fica sempre ligado por baixo e o resto soma nele (IdleAlways)
	CappuccinoAssassino = {
		Attacks = { { Name = "attack", Hit = 0.3 } },
		Reach = 4.2,
		Parry = { Animation = "parry", Block = 0.2, Hit = 0.45 },
		IdleAlways = true,
		HorizontalSpeed = true, -- 14/11/2026 (pedido do usuário): velocidade vertical não liga walk nem run
		NoRunToWalk = true, -- 17/11/2026 (pedido do usuário): do run nunca volta para o walk, só para o idle ao parar
	},
	-- Modelo do usuário (14/11/2026; saiu do tools/modelgen): golpe com o "attack" (a boca fecha e ele dá o bote em
	-- 0,3 s); "idle_2" (olha para os lados) de vez em quando. "bite", "attack_grab", "grab_backwards_walk", "crouch" e
	-- "interact" do arquivo ainda sem uso
	GlorboFruttodrillo = {
		Attacks = { { Name = "attack", Hit = 0.3 } },
		Reach = 4.4,
		IdleExtras = { Names = { "idle_2" }, Every = { 6, 14 } },
	},
	-- Modelo do usuário (18/11/2026; saiu do tools/modelgen): ataque básico com o "attack" (a cabeça desce em 0,25 s);
	-- idle sempre ligado por baixo. Guarda do 1º golpe (uma vez por luta): apanhou → "spell" na hora, no lugar, como o
	-- parry do Cappuccino (Parry com Block 0), e o revide acerta em 0,25 s
	BlueberriniOctopussini = {
		Attacks = { { Name = "attack", Hit = 0.25 } },
		Reach = 3.8,
		IdleAlways = true,
		Parry = { Animation = "spell", Block = 0, Hit = 0.25 },
	},
	-- Modelo do usuário (19/11/2026): "attack" = cabeçada com o corpo todo (feita por nós, pancada em 0,35 s). A Casca de
	-- Coco toca o "power" (entra no coco) e fica no "power_idle" enquanto dura (BattleFxConfig.CocoShell)
	BurbaloniLuliloli = { Attacks = { { Name = "attack", Hit = 0.35 } }, Reach = 4.4 },
	BrrBrrPatapim = { Attacks = { { Name = "attack", Hit = 0.36 } }, Reach = 3.8, Showcase = "tap" },
	-- Modelo do usuário (26/11/2026): "walk" e "run" = o "swim" dele (cópias no arquivo de animação de
	-- assets/models/PrrPrrAquapim), só pela velocidade no chão como o Cappuccino (abaixo de 1 stud/s volta ao idle);
	-- golpe com o "attack" (pancada em 0,3 s). Bolha: "ability", a bolha sai das mãos em 0,5 s (Cast)
	PrrPrrAquapim = {
		Attacks = { { Name = "attack", Hit = 0.3 } },
		Reach = 3.8,
		HorizontalSpeed = true,
		Cast = { Animation = "ability", Hit = 0.5 },
	},
	-- Zumbi do Caos (07/12/2026, modelo do usuário; animações de tools/modelgen/zombie.py): saindo do chão não anda
	Zombie = { Attacks = { { Name = "attack", Hit = 0.36 } }, Reach = 4, HorizontalSpeed = true },
	-- Caos (07/12/2026); walk 20% mais devagar (pedido do usuário)
	Kaiju = { Attacks = { { Name = "attack", Hit = 0.6 } }, Reach = 14, HorizontalSpeed = true, Rates = { walk = 0.8 } },
	-- Modelo do usuário (13/11/2026): golpe com o "attack" (cabeçada, a cabeça desce em 0,1–0,15 s). O Pulo na Cabeça
	-- (Fx "HeadJump") toca o "power" a cada pulo (BattleFxConfig.HeadJump.Animation)
	ChimpanziniBananini = {
		Attacks = { { Name = "attack", Hit = 0.12 } },
		Reach = 3.6,
		-- 14/11/2026 (pedido do usuário): andar = dois pulos em fila; o "run" do arquivo não é usado
		WalkSequence = { "walk_one", "walk_two" },
		-- Correndo: run_one/run_two do arquivo do usuário (14/11/2026; antes eram os de andar × 1,4)
		RunSequence = { "run_one", "run_two" },
	},
	FrigoCamelo = {
		Attacks = { { Name = "attack", Hit = 0.15, End = 0.6 } },
		Reach = 4,
	},
	-- Modelo do usuário (16/12/2026; saiu do tools/modelgen), sem joelho: idle dele, walk/run/attack/surf/dance nossos
	-- (tools/modelgen/tralalero_anims.py). Golpe = mordida, a boca fecha em 0,26 s; "surf" = a onda
	TralaleroTralala = {
		Attacks = { { Name = "attack", Hit = 0.26 } },
		Reach = 4.8,
		Showcase = "dance",
		HorizontalSpeed = true,
	},
	-- Outra versão do Morangofanto (16/12/2026), só de DEV: modelo do usuário, animações nossas nos ossos dele
	-- (tools/modelgen/morangofanto_anims.py), com os mesmos tempos do outro (BlockAnimGenerated)
	Morangofanto2 = {
		Attacks = { { Name = "attack", Hit = 0.28 }, { Name = "thump", Hit = 1.2, Fx = "Thump" } },
		Reach = 4.8,
		Showcase = "bounce",
	},
	-- Modelo nosso (16/12/2026; tools/modelgen/indo_ali.py e indo_ali_anims.py): "attack" = estica o estilingue e solta a
	-- pedra em 0,5 s (Hit; o dano só sai quando ela chega, BattleFxConfig.Slingshot). Nunca anda até o alvo.
	-- attack1 ... attack4 = a mesma, mirando mais para cima (Client/UI/SlingStone.animation)
	IndoAli = {
		Attacks = { { Name = "attack", Hit = 0.5, Alone = true } },
		Reach = 4,
		Showcase = "twirl",
		HorizontalSpeed = true,
	},
	-- Personagem do usuário (23/12/2026; tools/modelgen/morbura.py e morbura_anims.py): toda animação tem a pose inteira.
	-- "attack" = garrada dupla em X, as garras chegam em 0,32 s; o 2º golpe do ataque duplo sai na mesma animação
	-- (CombatConfig.TwinStrike). Parada: ameaça (aponta e passa a garra no pescoço), joga o cabelo ou manda. Os rostos trocam dentro das animações
	Morbura = {
		Attacks = { { Name = "attack", Hit = 0.32, Alone = true } },
		Reach = 3.8,
		IdleExtras = { Names = { "idle_threat", "idle_hair", "idle_order" }, Every = { 7, 14 }, Alone = true },
		Showcase = "idle",
		HorizontalSpeed = true,
		-- +15% = as Botas velozes completas
		Gait = { RunAt = 1.15, MinWalk = 0.75, RunHold = 0.85 },
	},
	-- Trulimero novo (23/12/2026): rabada; toda animação tem a pose inteira. Parado, de vez em quando se espreguiça.
	-- Gerado por tools/modelgen (golpe também em BlockAnimGenerated: esta linha vale por cima)
	TrulimeroTrulichina = {
		Attacks = { { Name = "attack", Hit = 0.32, Alone = true } },
		Reach = 5.6,
		IdleExtras = { Names = { "idle_stretch" }, Every = { 8, 16 }, Alone = true },
		HorizontalSpeed = true,
	},
	TungTungTungSahur = {
		Attacks = {
			{ Name = "attack", Hit = 0.25 },
			{ Name = "attack2", Hit = 0.3 },
			{ Name = "attack3", Hit = 0.3 },
		},
		Reach = 3.5,
		Showcase = "aura",
	},
}

return {
	get = function(speciesId: string): Entry?
		return SPECIES[speciesId] or Generated[speciesId]
	end,
	-- Golpe de um evento da luta: Tung = a pancada N (hit); Fx com golpe próprio (Attack.Fx) = esse; senão o 1º
	attackFor = function(entry: Entry?, fx: string?, hit: number?): Attack?
		local attacks = entry and entry.Attacks
		if not attacks then
			return nil
		end
		if fx == "Tung" then
			return attacks[hit or 1]
		end
		if fx then
			for _, attack in attacks do
				if attack.Fx == fx then
					return attack
				end
			end
		end
		return attacks[1]
	end,
}
]=]
SOURCES["src/shared/Config/BlockAnimGenerated.luau"] = [=[
-- Gerado por tools/modelgen/build.py (nao editar a mao): golpes, alcance e vitrine dos modelos gerados.
-- O formato e o de Config/BlockAnimConfig, que junta esta tabela com a dos modelos feitos a mao.
return {
	BallerinoLololo = { Attacks = { { Name = "attack", Hit = 0.32 } }, Reach = 3.8, Showcase = "curl" },
	BananitaDolphinita = { Attacks = { { Name = "attack", Hit = 0.34 } }, Reach = 3.8, Showcase = "hop" },
	BobriniCococosini = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.4 },
	BobritoBandito = { Attacks = { { Name = "attack", Hit = 0.24 } }, Reach = 3.6, Showcase = "guard" },
	BombombiniGusini = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.6 },
	BrrEsTehPatipum = { Attacks = { { Name = "attack", Hit = 0.36 } }, Reach = 3.6 },
	BrriBrriBicusDicusBombicus = { Attacks = { { Name = "attack", Hit = 0.24 } }, Reach = 3.8, Showcase = "salute" },
	BurbaloniLuliloli = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.4 },
	CocofantoElefanto = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 4.2, Showcase = "trumpet" },
	EspressonaSignora = { Attacks = { { Name = "attack", Hit = 0.22 } }, Reach = 3.2, Showcase = "elegant" },
	GangsterFootera = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 3.4, Showcase = "swag" },
	Garamararamararaman = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 3.8 },
	GiraffaCeleste = { Attacks = { { Name = "attack", Hit = 0.32 } }, Reach = 4.4 },
	GraipussiMedussi = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 3.8, Showcase = "float" },
	IlCactoHipopotamo = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.2 },
	LaVacaSaturnoSaturnita = { Attacks = { { Name = "attack", Hit = 0.36 } }, Reach = 4.2, Showcase = "orbit" },
	Morangofanto = {
		Attacks = { { Name = "attack", Hit = 0.28 }, { Name = "thump", Hit = 1.2, Fx = "Thump" } },
		Reach = 4.8,
		Showcase = "bounce",
	},
	OdinDinDinDun = { Attacks = { { Name = "attack", Hit = 0.24 } }, Reach = 4, Showcase = "flex" },
	OrangutiniAnanassini = { Attacks = { { Name = "attack", Hit = 0.32 } }, Reach = 3.6, Showcase = "chest" },
	OrcaleroOrcala = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 4.4, Showcase = "dance" },
	PaPaPimPaPaPum = {
		Attacks = { { Name = "attack", Hit = 0.3 }, { Name = "gororoba", Hit = 0.46, Fx = "Gororoba" } },
		Reach = 4.2,
		Showcase = "drum",
	},
	Pakrahmatmamat = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.8 },
	PenguinoCocosino = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 3.8, Showcase = "wobble" },
	PotHotspot = { Attacks = { { Name = "attack", Hit = 0.24 } }, Reach = 3.4 },
	RhinoToasterino = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.6, Showcase = "toast" },
	SpioniroGolubiro = { Attacks = { { Name = "attack", Hit = 0.2 } }, Reach = 3.4, Showcase = "spy" },
	TaTaTaSahur = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 4.2, Showcase = "whistle" },
	TracotucotuluDelapeladustuz = { Attacks = { { Name = "attack", Hit = 0.26 } }, Reach = 4.4 },
	TrippiTroppi = { Attacks = { { Name = "attack", Hit = 0.3 } }, Reach = 4.6, Showcase = "confused" },
	TrulimeroTrulichina = { Attacks = { { Name = "attack", Hit = 0.32 } }, Reach = 5.6 },
	ZibraZubraZibralini = { Attacks = { { Name = "attack", Hit = 0.34 } }, Reach = 4.2 },
}
]=]
SOURCES["src/shared/Config/BrainrotConfig.luau"] = [=[
--[[
	BrainrotConfig — regras gerais dos brainrots (talentos, estrelas, nível, inventário, venda).
	Decisões em docs/game-design.md.
]]

local BrainrotConfig = {
	-- Talentos (05/11/2026, pedido do usuário): cada stat (Vida, Ataque, Velocidade) tem um talento em %.
	-- Ao chocar, o MÁXIMO de cada um é sorteado entre TalentMaxMin e TalentMaxMax e o ATUAL entre 0 e
	-- TalentStartShare × máximo. Stat = base × (1 + atual / 100): base 300 com talento 40 = 300 + 40% = 420.
	-- O atual sobe até o máximo treinando (mecânica futura).
	TalentMaxMin = 20,
	TalentMaxMax = 100,
	TalentStartShare = 0.5,
	-- Sorteio do máximo em faixas (pedido do usuário, 06/11/2026), menos nos ovos com MinTalent (Cósmico: de 60 a 100,
	-- sorteio igual). Primeiro sorteia a faixa pela Chance; dentro dela, todo número tem a mesma chance, menos com Decay:
	-- aí cada ponto vale e^(−Decay) do anterior (o 100 fica com 0,5%).
	-- 12/11/2026 (pedido do usuário): os 3 stats com teto 65+ num brainrot = 6% → cada stat 65+ = 39,1% (0,391³ ≈ 6%);
	-- as duas faixas de baixo dividem o resto na mesma proporção de antes (eram 25/50/25%)
	--   20–39: 20,3%   40–64: 40,6%   65–100: 39,1% (caindo aos poucos: 65 ≈ 1,45%, 100 ≈ 0,78%)
	TalentBands = {
		{ From = 20, To = 39, Chance = 0.203 },
		{ From = 40, To = 64, Chance = 0.406 },
		{ From = 65, To = 100, Chance = 0.391, Decay = 0.0178 },
	},
	-- Teto de qualquer talento, em % (para conferir dados que chegam de fora)
	MaxTalent = 100,

	-- Estrelas (Máquina de Fusão): bônus acumulado nos stats em cada estrela
	-- Pedido do usuário (05/11/2026): máximo 3 estrelas; a 1ª e a 2ª dão +25% cada e a última dá +50%
	StarBonus = { 0.25, 0.5, 1 },
	MaxStars = 3,
	-- Selo de estrela no canto do cartão da mochila (pixel art do usuário em assets/ui/stars, ampliada 16x)
	StarIcons = {
		"rbxassetid://83394221768582", -- 1 estrela
		"rbxassetid://109469035514528", -- 2 estrelas
		"rbxassetid://112513791614149", -- 3 estrelas
	},
	-- Tamanho em pixels de cada desenho original (assets/ui/stars/original): o selo usa o mesmo tamanho de
	-- pixel nos três e um número inteiro de pixels da tela por pixel do desenho (senão aparece "mixel")
	StarIconSizes = { { 14, 13 }, { 21, 13 }, { 21, 19 } },
	-- Fusão de estrelas (pedido do usuário, 05/11/2026): o alvo + StarFuseCopies cópias da mesma espécie
	-- com as MESMAS estrelas dele → o alvo ganha 1 estrela e fica com os talentos dele
	StarFuseCopies = 2,

	-- Diamantes (pedido do usuário, 05/11/2026; regras em Shared/Brainrot/Diamonds): a base de cada raridade
	-- 12/11/2026 (pedido do usuário): o dobro (eram 10/20/40/80/150/200/350) e SEM sorteio: todo brainrot da raridade
	-- vem com este valor × o tamanho (SizeConfig.statMultiplier: até 3x com 400%). A curva continua só para as moedas/s
	-- 13/11/2026 (pedido do usuário): 30/60/150/300/500/800/1600 (eram 20/40/80/160/300/400/700; migração 11 ajusta os salvos)
	DiamondMin = {
		Common = 30,
		Uncommon = 60,
		Rare = 150,
		Epic = 300,
		Legendary = 500,
		Mythic = 800,
		Secret = 1600,
	},
	DiamondCurve = { K = 0.712, P = 0.913 },

	-- Moedas por segundo na vitrine (pedido do usuário, 07/11/2026; regras em Shared/Brainrot/Gold): o mínimo de
	-- cada raridade; o máximo é GoldMaxMultiplier × o mínimo (mesma curva dos diamantes). Nunca acaba.
	-- 12/11/2026 (pedido do usuário): tudo pela metade, porque o tamanho agora soma até +200% (Gold.perSecond); depois
	-- (mesmo dia) +50% e arredondado para cima, sem número quebrado (eram 0,5 / 1,5 / 3 / 7,5 / 15 / 35 / 125)
	-- 23/11/2026 (pedido do usuário): tudo dobrado (eram 1/3/5/12/23/53/188); os já chocados dobram pela migração 15
	-- (Gold.upgrade, marca GoldVersion)
	GoldMin = {
		Common = 2,
		Uncommon = 6,
		Rare = 10,
		Epic = 24,
		Legendary = 46,
		Mythic = 106,
		Secret = 376, -- Prismático
	},
	GoldVersion = 2,
	-- Máximo = 4x o mínimo (12/11/2026, pedido do usuário; era 10x). O sorteio é a mesma curva dos diamantes até
	-- GoldCurveTop, comprimida para 1x–GoldMaxMultiplier (o 4x continua tão raro quanto era o 10x). Sai um número inteiro
	GoldMaxMultiplier = 4,
	GoldCurveTop = 10,

	-- Cada nível acima do 1 soma esta fração da base nos três stats (pedido do usuário, 05/11/2026; o Growth
	-- de SpeciesConfig ficou sem uso)
	LevelStatBonus = 0.02,

	-- Nível máximo: 200 (pedido do usuário, 03/11/2026; era 30). A Torre foi calibrada até o nível 30.
	MaxLevel = 200,
	-- Aura (XP) para passar do nível N para o N+1 (06/11/2026, pedido do usuário):
	--   floor(XpBase + XpScale × (N − 1)^XpExponent)
	-- Ajustada com a Aura da Torre (TowerConfig.auraFor): um brainrot que não cai chega a ~nível 60 no andar 100 e
	-- ~nível 110 no andar 200 (andar 10 ≈ nível 9, 50 ≈ 33, 150 ≈ 85, 300 ≈ 157, 400 = 200). O 1 → 2 custa 20.
	-- Ex.: 10 → 11 = 2.314; 50 → 51 = 126.259; 100 → 101 = 666.109; 199 → 200 = 3.431.201. Do 1 ao 200: ~204M.
	XpBase = 20,
	XpScale = 12.706259,
	XpExponent = 2.3649185,
	-- Renda exposta: +2% por nível acima do 1
	IncomePerLevel = 0.02,

	-- Espaço no inventário de um jogador novo
	StartingCapacity = 150,

	-- Time: quantos brainrots seguem o jogador (e lutam, na ordem da fila)
	-- O Poder de cada um é √(Vida × Ataque × Velocidade) (BrainrotStats.power); o do time é a soma.
	TeamSize = 3,
	-- Presets do time (abas 1/2/3 do lado da mochila; 15/11/2026, pedido do usuário)
	TeamPresets = 3,
	TeamPresetNameMax = 20, -- letras do nome de um preset (lápis da mochila; 16/11/2026)
}

return BrainrotConfig
]=]
SOURCES["src/shared/Config/BrawlConfig.luau"] = [=[
--[[
	BrawlConfig — a briga dos brainrots no Coliseu (etapa 9; design em docs/design-etapa-9-arena.md, A.3).

	Dentro do Coliseu, o time de cada jogador briga sozinho com os times dos outros: cada brainrot vai
	atrás do brainrot inimigo mais perto em QUALQUER lugar do Coliseu; sem nenhum para bater, vai atrás
	do jogador inimigo que está lá dentro e o empurra (pedido do usuário, 03/11/2026; no design eram
	9 studs de alcance e coleira de 14 studs do dono, e só brigavam com os donos colados).
	Não usa a Vida de verdade: cada brainrot tem Vida de briga pelo papel, e a força vem do Poder
	comparado com o do alvo. As habilidades valem aqui (Server/Events/BrawlSkills, pedido do usuário,
	04/11/2026). O jogador nunca perde Vida: o golpe de um brainrot o manda para o próprio terreno.

	A Vida de briga fica guardada (sair e entrar no Coliseu não cura). Nocauteado fica fora até o dono
	passar ReviveOutsideSeconds FORA do Coliseu; aí volta com ReviveHp da Vida. Para encher a Vida,
	só no terreno do dono (onde fica a vitrine de Aura): de 0 a cheio em HomeHealSeconds. Brainrot
	exposto na vitrine também cura (pedido do usuário, 03/11/2026; no design, o nocaute durava 6 s e
	a Vida voltava sozinha).

	dano = Damage(papel) × F × variação × crítico,  F = limita((Poder ÷ Poder do alvo) ^ PowerExponent)
]]

local BrawlConfig = {
	-- Brainrots batem nos brainrots e empurram os jogadores dos outros? (06/11/2026: desligado, pedido do usuário;
	-- 10/11/2026: as habilidades de área também não acham mais os brainrots dos outros)
	PvP = false,
	Tick = 0.1, -- s (10 vezes por segundo no servidor)
	HitRange = 4,
	UnitSpeed = 30, -- studs/s (o jogador anda a 24)
	FloorApothem = 40.5, -- o chão útil do Coliseu (13/11/2026: era 27; Coliseu 50% maior)

	-- Vida de briga × dano por segundo ≈ 1.300 nos quatro papéis: nenhum é melhor com o mesmo Poder
	Roles = {
		Tank = { Hp = 180, Damage = 9, Interval = 1.25, Push = 1.3 },
		Fighter = { Hp = 130, Damage = 10, Interval = 1, Push = 1 },
		Attacker = { Hp = 110, Damage = 13, Interval = 1.1, Push = 1.1 },
		Speedy = { Hp = 117, Damage = 8, Interval = 0.72, Push = 0.75 },
	},

	-- 0.33 com o Poder √(Vida × Ataque × Vel) (era 0.5 com a fórmula antiga)
	PowerExponent = 0.33,
	PowerMin = 0.4,
	PowerMax = 2.5,
	Variation = { 0.9, 1.1 },
	CritChance = 0.1, -- igual à luta: 10% de crítico base
	CritMultiplier = 1.75, -- igual à luta (11/12/2026, pedido do usuário; era 1,5)

	-- Sem brainrot inimigo para bater: o golpe no jogador inimigo o manda para o próprio terreno
	PlayerHitCooldown = 1.2,
	PlayerHomeFront = 6, -- studs da entrada do terreno até onde ele aparece
	PlayerHomeHeight = 5,

	-- Habilidades na briga (Server/Events/BrawlSkills)
	Skills = {
		TurnSeconds = 1.25, -- "1 turno" das passivas em segundos
		-- Habilidades "de início da luta" (escudo, Arrancada, NUKE...) valem ao chegar e de novo a cada isto (13/11/2026)
		RestartSeconds = 10,
		ComboGap = 0.3, -- entre os golpes de uma sequência (as 3 pancadas do Tung)
		AreaRadius = 12, -- alcance dos golpes em todos os inimigos (Bombardeio)
		StunImmuneSeconds = 1.5, -- depois de um atordoamento, não pode levar outro (ninguém fica preso)
		MinStatFactor = 0.4, -- enfraquecimentos não baixam Ataque nem Velocidade além disto
	},

	PushStuds = 3, -- empurrão no brainrot atingido (× F, limitado; dobra no crítico)
	PushMin = 0.7,
	PushMax = 1.5,
	PushTime = 0.2,

	ReviveOutsideSeconds = 10, -- nocauteado volta quando o dono fica isto FORA do Coliseu...
	ReviveHp = 0.25, -- ...com esta fração da Vida de briga
	HomeHealSeconds = 30, -- no terreno do dono (ou exposto na vitrine), de 0 a Vida cheia
	HomeMargin = 2, -- studs de folga em volta do terreno
	ArrivalShield = 0, -- imunidade ao entrar no Coliseu (0 = sem bolha, pedido do usuário)
	ArrivalAfterOutside = 30, -- ...se estava fora havia pelo menos isto

	-- Prêmio de nocaute: 2 s de R (mínimo 10) para quem deu o golpe final, se a vítima não for fraca
	-- demais (Poder do time ≥ 50% do seu) e o mesmo par não passou de 3 prêmios em 5 min
	KoRewardSeconds = 2,
	KoRewardMin = 10,
	KoMinPowerRatio = 0.5,
	KoPairLimit = 3,
	KoPairWindow = 300,
}

return BrawlConfig
]=]
SOURCES["src/shared/Config/CombatConfig.luau"] = [=[
--[[
	CombatConfig — regras da luta por turnos (Torre, duelos e Arena usam o mesmo motor).
	Regras completas em docs/design-etapas-6-8.md, parte 3.

	Linha do tempo: cada brainrot age a cada ActionTime / Velocidade (tempo da luta, não segundos),
	então quem tem o dobro de Velocidade age duas vezes mais. O servidor calcula a luta inteira e
	manda o "roteiro" (lista de eventos); o cliente só anima, com os tempos de EventTime.
]]

local CombatConfig = {
	-- Intervalo entre dois turnos de um brainrot = ActionTime / Velocidade
	ActionTime = 100,
	-- Morte súbita nas lutas de 2 times (Torre, Chefão, PvP; 14/11/2026, pedido do usuário: no lugar de acabar o tempo e
	-- vencer quem tinha mais Vida). No turno StartTurn (somando os dois lados) o dano de todos sobe Bonus (+300%), e mais
	-- Bonus a cada Every turnos depois (30 = +300%, 35 = +600%...). Igual à da Arena (ArenaBattleConfig.Overtime)
	SuddenDeath = { StartTurn = 30, Every = 5, Bonus = 3 },
	-- Só segurança (cura/escudo sem fim): chegou nele, vence quem tem mais % de Vida. Com a morte súbita não chega
	MaxTurns = 200, -- era 60 (o limite de tempo da luta até 14/11/2026)
	-- Dano do golpe: sorteado entre DamageMin e DamageMax vezes o Ataque (08/11/2026, pedido do usuário: 100 de Ataque
	-- = 80 a 100 de dano), antes de crítico, habilidades e redução. A Vida das espécies subiu 8x para compensar.
	DamageMin = 0.8,
	DamageMax = 1,
	-- Crítico que todo brainrot tem (a passiva Crit sorteia à parte; vale o maior multiplicador)
	-- Modos de luta com o 2x salvo (17/12/2026, pedido do usuário; Client/UI/BattleSpeed, data.BattleSpeed). Duelo e Arena
	-- amistosa não têm 2x. "Ranked" = Arena Ranqueada (ArenaBattleController); os outros = context.Mode (Abismo à parte)
	SpeedModes = { "Tower", "Abyss", "TowerBoss", "Arena", "Dungeon", "Training", "Ranked" },
	BaseCritChance = 0.1, -- todo brainrot tem 10% de crítico base (pedido do usuário, 05/11/2026)
	BaseCritMultiplier = 1.75, -- 11/12/2026, pedido do usuário (era 1,5)
	-- Crítico acima de 100% vira dano crítico (11/12/2026, pedido do usuário): cada 1% a mais = +0,5% no multiplicador
	-- (120% de chance = sempre crita, 1,75x + 0,1 = 1,85x). BattleEngine.rollCrit e BrawlSkills; CombatConfig.critOverflow
	CritOverflowDamage = 0.5,
	-- Esquiva e Espinhos (stats novos, pedido do usuário, 07/11/2026; aparecem no "i" da mochila): o que todo brainrot
	-- tem, somado ao da passiva e ao da árvore de skills. Esquiva = chance de não levar o golpe; Espinhos = fração do
	-- dano recebido que volta em quem bateu.
	BaseDodgeChance = 0,
	BaseThornsPercent = 0,
	-- Enfraquecimentos nunca deixam Ataque e Velocidade abaixo dessa fração do original
	MinStatFactor = 0.5,
	-- Diferença de tempo que conta como empate na linha do tempo
	TieEpsilon = 0.000001,

	-- Za Warudo na briga do Coliseu (13/11/2026): o 1º golpe Delay s depois do "ZA WARUDO!" e os outros a cada Gap s
	-- Ataque duplo (efeito TwinStrike, Garras de Rainha da Morbura; 23/12/2026, pedido do usuário): o 2º golpe acerta Gap s
	-- depois do 1º, em toda luta
	TwinStrike = { Gap = 0.12 },
	TimeStopHits = { Delay = 0.5, Gap = 0.2 }, -- 1º golpe aos 0,5 s (25/11/2026, pedido do usuário: voltou; 24/11 foi 0,25); Gap 0,25 >> 0,2 em 14/12/2026

	-- Quanto tempo (s, na velocidade 1x) a tela gasta em cada evento do roteiro.
	-- Eventos que não estão aqui aparecem junto do anterior (não gastam tempo).
	EventTime = {
		Start = 1, -- entrada dos times
		Attack = 0.6,
		Extra = 0.45,
		-- Za Warudo (13/11/2026, pedido do usuário): o tempo para; 0,5 s depois os alvos levam um golpe a cada 0,2 s (era 0,25 até 14/12/2026)
		-- (4 golpes) e acaba: 1,3 s no total. Briga do Coliseu: CombatConfig.TimeStopHits; Arena: ArenaBattleConfig.TimeStop
		TimeStop = 0.5, -- "ZA WARUDO!" até o 1º golpe (25/11/2026, pedido do usuário: voltou para 0,5; 24/11 foi 0,25, antes 1,1)
		TimeStopHit = 0.2, -- cada golpe com o tempo parado (todos os alvos do golpe juntos); 14/12/2026 (pedido do usuário): era 0,25
		TimeResume = 0, -- o tempo volta (era 0,5; o cinza some sozinho)
		ShieldBreak = 0.35,
		Blow = 0.2, -- cada golpe a mais do padrão (Tung)
		Counter = 0.35,
		Skip = 0.45, -- perdeu o turno (atordoado)
		-- Casca de Coco (Burbaloni, 19/11/2026): entra no coco (animação "power"), fica parado, sai
		Shell = 0.8,
		ShellHold = 0.45,
		ShellOut = 0.3,
		-- Bolha (Bubble, 26/11/2026): fecha em volta do alvo (sobe e a bolha cresce); preso perde a vez
		Bubble = 1.1, -- com a animação de lançar ("ability" do Prr Prr Aquapim, a bolha sai em 0,5 s)
		BubbleHold = 0.45,
		Burn = 0.3,
		Heal = 0.25,
		Buff = 0.15,
		Reflect = 0.2,
		Debuff = 0.3, -- lentidão no início (Gravidade)
		Death = 0.5,
		Overtime = 1.2, -- "🔥 MORTE SÚBITA! DANO +300%" no meio da tela (14/11/2026)
		Revive = 0.9,
		Rush = 0.4, -- Sem Sinal do Pot Hotspot: "TURNO EXTRA!"
		Charge = 0.15, -- Pirueta da Ballerina: "PRÓXIMO 2x!"
		-- Mordida do Glorbo (13/11/2026): arrasta o alvo na boca até o lugar dele e os aliados se viram. Na tela o tempo
		-- é o do próprio handler (BattleController); aqui é só a conta da duração da luta no servidor
		Grab = 1.4,
		Release = 1.8, -- ...espera as habilidades acabarem e o alvo volta andando para o lugar
		LetGo = 0.6, -- ...ou, quase sozinho (SoloFinish, 28/11/2026), ele solta a mordida antes do ataque básico dele
	},
	-- Abertura da luta (15/12/2026, pedido do usuário): estes eventos do começo do roteiro (antes do 1º golpe) já estão na
	-- tela quando os brainrots entram, antes do "LUTA!": cargas, escudos, espinhos, redução, acúmulos, lentidão...
	-- (true = só o estado; "Announce" = também tem texto/efeito, que sai AnnounceAfter s depois, com o time já no chão)
	Opening = {
		AnnounceAfter = 0.5,
		Events = {
			Charges = true,
			Charge = true,
			Status = true,
			Expire = true,
			Slows = true,
			Shield = "Announce",
			Initiative = "Announce",
			Debuff = "Announce",
		} :: { [string]: any },
	},
	-- Banner de vitória/derrota no fim (fora da conta da duração)
	ResultBannerTime = 2,
	-- Luta pulada (Auto ou Pular; 14/12/2026, pedido do usuário): faixa mais curta, 0,25 s com os derrotados + isto = 1,4 s
	SkippedBannerTime = 1.15,

	-- Anti-pressa: o próximo "Lutar" do mesmo jogador só vale depois de duração × este fator
	-- (0.5 = a duração da luta no 2x)
	RetryCooldownFactor = 0.5,
	-- Quando o cliente fecha a tela da luta (acabou ou pulou), a próxima pode começar depois disto (s)
	SkipRetry = 0.3,
	-- Subida da Torre com a luta pulada (Pular ou Auto): pausa antes de pedir o próximo andar (s), um pouco maior que o
	-- SkipRetry (o servidor recusaria antes). O pedido sai com o "VITÓRIA!" ainda na tela e o próximo andar começa
	-- quando ele some (14/11/2026, pedido do usuário)
	AutoSkipGap = 0.35,
	-- Sem aviso do cliente, a luta é dada como fechada depois de duração + esta folga (s)
	ViewTimeoutSlack = 15,

	-- Nenhum enfraquecimento dura para sempre (12/11/2026, pedido do usuário): dura pelo menos isto (o motor e a briga
	-- trocam Turns ausente ou 0 por este valor)
	MinDebuffTurns = 1,

	-- Habilidades crescem com as estrelas (13/11/2026, pedido do usuário; Shared/Brainrot/PassivePower): +50% por
	-- estrela, somando (3★ = 2,5x) nas chances, no dano e em espinhos/redução/roubo de vida/escudo/cura
	PassiveStarBonus = 0.5,
	PassiveMaxChance = 1, -- chance nunca passa de 100%
	PassiveMaxReduction = 0.9, -- redução de dano e enfraquecimento crescidos param em 90%
	-- Teto UNIVERSAL da redução de dano (15/11/2026, pedido do usuário): somando tudo (passiva, árvore, artefato, Fúria
	-- sem fim do Chefão), um golpe nunca perde mais que 90% (BattleEngine.rollDamage e BrawlSkills)
	MaxDamageReduction = 0.9,
	-- Espinhos (🌵: Cacto, cartas, passivas) em quem bate com habilidade em área (16/12/2026, pedido do usuário): só 33%
	ThornsAreaShare = 0.33,
	-- Dano verdadeiro (17/11/2026, pedido do usuário): atravessa redução e escudo; número rosa choque
	TrueDamageColor = Color3.fromRGB(230, 30, 140),

	-- Lutas em tempo real (Arena e briga do Coliseu: Patapim, Piñata...; 13/11/2026, pedido do usuário): ataques por
	-- segundo em linha reta pela Velocidade ATUAL (lentidão e SpdUp mudam a Velocidade), pelos dois pontos:
	-- ataques/s = (1500 + Velocidade) / 2000 → 0 = 0,75/s, 500 = 1/s, 1000 = 1,25/s, 2000 = 1,75/s, 2500 = 2/s
	-- (20/11/2026, pedido do usuário: +0,25/s a cada 500 de Velocidade, de volta; no mesmo dia tinha ido a +0,20;
	-- antes +0,33). A luta por turnos (Torre) não usa isto.
	RealtimeAttack = {
		Low = { Spd = 500, PerSecond = 1 },
		High = { Spd = 2500, PerSecond = 2 },
		MinPerSecond = 0.25, -- piso de segurança
		-- Poder das lutas em tempo real (BrainrotStats.arenaPowerOf, 06/12/2026): nessa Velocidade (1 ataque/s) ele é
		-- igual ao Poder de sempre
		PowerSpeed = 500,
	},
}

-- Segundos entre dois ataques numa luta em tempo real, pela Velocidade atual (CombatConfig.RealtimeAttack)
function CombatConfig.attackInterval(speed: number): number
	local config = CombatConfig.RealtimeAttack
	local slope = (config.High.PerSecond - config.Low.PerSecond) / (config.High.Spd - config.Low.Spd)
	local perSecond = config.Low.PerSecond + (speed - config.Low.Spd) * slope
	return 1 / math.max(config.MinPerSecond, perSecond)
end

-- Velocidade das animações de habilidade nas lutas em tempo real (Arena, briga e Piñata; 18/12/2026, pedido do usuário:
-- com muita Velocidade o Tralalero mordia várias vezes enquanto surfava). A animação anda PerSecond × ataques por
-- segundo, entre Min e Max vezes a original (a onda de 1,7 s fica entre 1 s e 0,4 s).
-- O brainrot só ataca de novo quando ela acaba. Seconds = duração da animação inteira na velocidade 1 (o tempo de espera depois do 1º golpe dela);
-- 0 = anda nesse ritmo, mas a espera já vem das animações (combo do Tung, ComboTiming). Habilidade nova com animação
-- longa = uma linha aqui
CombatConfig.SkillPace = {
	PerSecond = 1.4,
	Min = 1.7,
	Max = 4.25,
	Seconds = {
		Wave = 1.7, -- onda (Tralalero, Orcalero): sobe, passa, desce e volta
		Bombs = 1.28, -- NUKE (Bombardiro): voa, solta a TNT e volta
		TireRoll = 1.2, -- Pneu (Boneca Ambalabu): vira pneu e atropela (BattleFxConfig.TireRoll.BrawlTime)
		Thump = 2.3, -- Esmagão (Morangofanto): pulo, queda e volta
		HeadJump = 1.25, -- Pulo na Cabeça (Chimpanzini): 3 pulos e a volta
		Slingshot = 1.1, -- Pedrada (Indo Ali)
		Gororoba = 1, -- Gororoba (Pa Pa Pim)
		Tung = 0, -- 3 pancadas do Tung
	},
}

-- Quantas vezes mais rápida que a original a animação de habilidade anda, pelos ataques por segundo
function CombatConfig.skillPace(perSecond: number): number
	local config = CombatConfig.SkillPace
	return math.clamp(config.PerSecond * perSecond, config.Min, config.Max)
end

-- A habilidade deste Fx anda no ritmo acima?
function CombatConfig.isPacedSkill(fx: string?): boolean
	return fx ~= nil and CombatConfig.SkillPace.Seconds[fx] ~= nil
end

-- Segundos da animação da habilidade (0 se a espera vem de outro lugar; nil se o Fx não está na lista)
function CombatConfig.skillSeconds(fx: string?, perSecond: number): number?
	local seconds = fx and CombatConfig.SkillPace.Seconds[fx]
	if not seconds then
		return nil
	end
	return seconds / CombatConfig.skillPace(perSecond)
end

-- Golpes em área que passam por um alvo de cada vez (onda, pneu): para a Maçã Dourada (e o Trulimero) cada alvo
-- conta um golpe de quem bateu; explosões e o resto da área contam um só (11/12/2026, pedido do usuário)
CombatConfig.SequentialAreaFx = { Wave = true, TireRoll = true }

-- Dano crítico a mais pela chance de crítico acima de 100% (CritOverflowDamage; 11/12/2026, pedido do usuário)
function CombatConfig.critOverflow(chance: number): number
	return math.max(0, chance - 1) * CombatConfig.CritOverflowDamage
end

return CombatConfig
]=]
SOURCES["src/shared/Config/CutoutPlates.luau"] = [=[
-- Peças só de textura recortadas em retângulos cheios (gerado por tools/cut_plates.py; não editar à mão)
-- Espécie → número do cubo → face → { x, y, largura, altura, escuro? } em fração da face (Both = o verso é o espelho: a mesma plaquinha). Uso: BlockModel.solidify
-- stylua: ignore start
return {
	BallerinaCappuccina = {
		[8] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[9] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[10] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[11] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[14] = {
			Top = { { 0.555556, 0.277778, 0.277778, 0.111111 }, { 0, 0.333333, 0.166667, 0.166667 }, { 0.888889, 0.222222, 0.111111, 0.222222 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
	},
	BlueberriniOctopussini = {
		[3] = {
			Right = { { 0.2, 0.5, 0.6, 0.5 } },
			Both = true,
		},
		[4] = {
			Front = { { 0.2, 0.5, 0.6, 0.5 } },
			Both = true,
		},
		[6] = {
			Front = { { 0.2, 0.5, 0.6, 0.5 } },
			Both = true,
		},
		[7] = {
			Right = { { 0.2, 0.5, 0.6, 0.5 } },
			Both = true,
		},
		[13] = {
			Front = { { 0, 0, 1, 0.444444 }, { 0, 0.777778, 1, 0.222222 }, { 0.4, 0.444444, 0.2, 0.333333 }, { 0, 0.444444, 0.1, 0.333333 }, { 0.9, 0.444444, 0.1, 0.333333 } },
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
	},
	BombardiroCrocodilo = {
		[3] = {
			Front = { { 0.357143, 0, 0.285714, 0.285714 }, { 0, 0.357143, 0.285714, 0.285714 }, { 0.714286, 0.357143, 0.285714, 0.285714 }, { 0.357143, 0.714286, 0.285714, 0.285714 }, { 0.428571, 0.285714, 0.142857, 0.142857 }, { 0.285714, 0.428571, 0.142857, 0.142857 }, { 0.571429, 0.428571, 0.142857, 0.142857 }, { 0.428571, 0.571429, 0.142857, 0.142857 } },
			Both = true,
		},
		[7] = {
			Front = { { 0.357143, 0, 0.285714, 0.285714 }, { 0, 0.357143, 0.285714, 0.285714 }, { 0.714286, 0.357143, 0.285714, 0.285714 }, { 0.357143, 0.714286, 0.285714, 0.285714 }, { 0.428571, 0.285714, 0.142857, 0.142857 }, { 0.285714, 0.428571, 0.142857, 0.142857 }, { 0.571429, 0.428571, 0.142857, 0.142857 }, { 0.428571, 0.571429, 0.142857, 0.142857 } },
			Both = true,
		},
		[11] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[14] = {
			Right = { { 0, 0, 0.909091, 1 } },
			Both = true,
		},
		[15] = {
			Top = { { 0.177778, 0, 0.644444, 0.818182 }, { 0.444444, 0.818182, 0.111111, 0.181818 } },
			Both = true,
		},
		[17] = {
			Right = { { 0, 0, 0.833333, 0.8 }, { 0.833333, 0, 0.166667, 0.6 }, { 0, 0.8, 0.5, 0.2 } },
			Left = { { 0.166667, 0, 0.833333, 0.8 }, { 0, 0, 0.166667, 0.6 }, { 0.5, 0.8, 0.5, 0.2 } },
			Top = { { 0, 0.166667, 0.125, 0.833333 }, { 0.875, 0.166667, 0.125, 0.833333 }, { 0.125, 0, 0.75, 1, 1 }, { 0, 0, 0.125, 0.166667, 1 }, { 0.875, 0, 0.125, 0.166667, 1 } },
		},
		[18] = {
			Right = { { 0, 0, 0.166667, 1 }, { 0.833333, 0, 0.166667, 1 }, { 0.166667, 0, 0.333333, 1, 1 } },
			Left = { { 0, 0, 0.166667, 1 }, { 0.833333, 0, 0.166667, 1 }, { 0.5, 0, 0.333333, 1, 1 } },
		},
		[20] = {
			Front = { { 0.25, 0, 0.125, 1 }, { 0.625, 0, 0.125, 1 } },
			Right = { { 0.153846, 0, 0.076923, 1 }, { 0.307692, 0, 0.076923, 1 }, { 0.538462, 0, 0.076923, 1 }, { 0.769231, 0, 0.076923, 1 } },
			Left = { { 0.153846, 0, 0.076923, 1 }, { 0.384615, 0, 0.076923, 1 }, { 0.615385, 0, 0.076923, 1 }, { 0.769231, 0, 0.076923, 1 } },
		},
		[28] = {
			Front = { { 0.125, 0, 0.125, 1 }, { 0.75, 0, 0.125, 1 } },
			Right = { { 0, 0, 0.1, 0.5 }, { 0.2, 0, 0.1, 0.5 }, { 0.4, 0, 0.1, 0.5 }, { 0.6, 0, 0.1, 0.5 }, { 0.8, 0, 0.1, 0.5 } },
			Left = { { 0.1, 0, 0.1, 0.5 }, { 0.3, 0, 0.1, 0.5 }, { 0.5, 0, 0.1, 0.5 }, { 0.7, 0, 0.1, 0.5 }, { 0.9, 0, 0.1, 0.5 } },
		},
		[29] = {
			Right = { { 0, 0.333333, 1, 0.666667 }, { 0.375, 0, 0.625, 0.333333 } },
			Left = { { 0, 0.333333, 1, 0.666667 }, { 0, 0, 0.625, 0.333333 } },
			Bottom = { { 0, 0, 0.125, 1 }, { 0.875, 0, 0.125, 1 }, { 0.125, 0, 0.75, 1, 1 } },
		},
		[30] = {
			Right = { { 0.5, 0, 0.125, 0.5 }, { 0.75, 0, 0.125, 0.5 }, { 0, 0, 0.375, 1, 1 } },
			Left = { { 0.125, 0, 0.125, 0.5 }, { 0.375, 0, 0.125, 0.5 }, { 0.625, 0, 0.375, 1, 1 } },
		},
	},
	BombombiniGusini = {
		[7] = {
			Right = { { 0.25, 0.142857, 0.5, 0.714286 }, { 0.125, 0.285714, 0.125, 0.428571 }, { 0.75, 0.285714, 0.125, 0.428571 }, { 0.375, 0, 0.25, 0.142857 }, { 0.375, 0.857143, 0.25, 0.142857 }, { 0, 0.428571, 0.125, 0.142857 }, { 0.875, 0.428571, 0.125, 0.142857 } },
			Both = true,
		},
	},
	BrrBrrPatapim = {
		[7] = {
			Front = { { 0.5, 0.175, 0.320312, 0.625 }, { 0.179688, 0, 0.195312, 0.6 }, { 0, 0.4, 0.179688, 0.6 }, { 0.820312, 0, 0.125, 0.6 }, { 0.625, 0.8, 0.195312, 0.2 }, { 0.625, 0, 0.195312, 0.175 }, { 0, 0.175, 0.117188, 0.225 }, { 0.375, 0.8, 0.0625, 0.2 }, { 0.054688, 0, 0.0625, 0.175 } },
			Both = true,
		},
		[8] = {
			Front = { { 0.179688, 0.175, 0.320312, 0.625 }, { 0.625, 0, 0.195312, 0.6 }, { 0.820312, 0.4, 0.179688, 0.6 }, { 0.054688, 0, 0.125, 0.6 }, { 0.179688, 0.8, 0.195312, 0.2 }, { 0.179688, 0, 0.195312, 0.175 }, { 0.882812, 0.175, 0.117188, 0.225 }, { 0.5625, 0.8, 0.0625, 0.2 }, { 0.882812, 0, 0.0625, 0.175 } },
			Both = true,
		},
		[9] = {
			Front = { { 0.25, 0, 0.3125, 0.6 }, { 0.75, 0, 0.195312, 0.6 }, { 0, 0, 0.179688, 0.6 }, { 0.25, 0.6, 0.1875, 0.2 }, { 0.625, 0.4, 0.0625, 0.2 } },
			Both = true,
		},
		[13] = {
			Front = { { 0.125, 0, 0.446429, 0.666667 }, { 0.571429, 0, 0.142857, 0.5 }, { 0.285714, 0.666667, 0.142857, 0.1875 } },
			Both = true,
		},
		[14] = {
			Front = { { 0.428571, 0, 0.446429, 0.666667 }, { 0.285714, 0, 0.142857, 0.5 }, { 0.571429, 0.666667, 0.142857, 0.1875 } },
			Both = true,
		},
		[16] = {
			Front = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.236111 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.130682, 0, 0.142045, 0.333333 }, { 0.727273, 0, 0.142045, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.902778, 0.181818, 0.097222 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Back = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.236111 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.130682, 0, 0.142045, 0.333333 }, { 0.727273, 0, 0.142045, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.902778, 0.181818, 0.097222 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Right = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.236111 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.130682, 0, 0.142045, 0.333333 }, { 0.727273, 0, 0.142045, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.902778, 0.181818, 0.097222 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Left = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.236111 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.130682, 0, 0.142045, 0.333333 }, { 0.727273, 0, 0.142045, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.902778, 0.181818, 0.097222 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Top = { { 0.363636, 0.318182, 0.272727, 0.363636 }, { 0.318182, 0, 0.363636, 0.176136 }, { 0, 0.318182, 0.176136, 0.363636 }, { 0.823864, 0.318182, 0.176136, 0.363636 }, { 0.318182, 0.823864, 0.363636, 0.176136 }, { 0.130682, 0, 0.096591, 0.227273 }, { 0.772727, 0, 0.096591, 0.227273 }, { 0, 0.772727, 0.227273, 0.096591 }, { 0.772727, 0.772727, 0.227273, 0.096591 }, { 0, 0.130682, 0.130682, 0.142045 }, { 0.869318, 0.130682, 0.130682, 0.142045 }, { 0.130682, 0.869318, 0.142045, 0.130682 }, { 0.727273, 0.869318, 0.142045, 0.130682 }, { 0.272727, 0.409091, 0.090909, 0.181818 }, { 0.636364, 0.409091, 0.090909, 0.181818 }, { 0.363636, 0.176136, 0.272727, 0.051136 }, { 0.176136, 0.363636, 0.051136, 0.272727 }, { 0.772727, 0.363636, 0.051136, 0.272727 }, { 0.363636, 0.772727, 0.272727, 0.051136 }, { 0.409091, 0.272727, 0.181818, 0.045455 }, { 0.409091, 0.681818, 0.181818, 0.045455 }, { 0.227273, 0, 0.045455, 0.130682 }, { 0.727273, 0, 0.045455, 0.130682 }, { 0, 0.727273, 0.130682, 0.045455 }, { 0.869318, 0.727273, 0.130682, 0.045455 }, { 0.085227, 0.085227, 0.045455, 0.045455 }, { 0.869318, 0.085227, 0.045455, 0.045455 }, { 0.318182, 0.363636, 0.045455, 0.045455 }, { 0.636364, 0.363636, 0.045455, 0.045455 }, { 0.318182, 0.590909, 0.045455, 0.045455 }, { 0.636364, 0.590909, 0.045455, 0.045455 }, { 0.085227, 0.869318, 0.045455, 0.045455 }, { 0.869318, 0.869318, 0.045455, 0.045455 } },
		},
		[31] = {
			Right = { { 0.375, 0.145833, 0.375, 0.520833 } },
			Both = true,
		},
		[32] = {
			Right = { { 0, 0.145833, 0.375, 0.520833 }, { 0, 0, 0.25, 0.145833 } },
			Both = true,
		},
		[39] = {
			Right = { { 0.375, 0.145833, 0.375, 0.520833 } },
			Both = true,
		},
		[40] = {
			Right = { { 0, 0.145833, 0.375, 0.520833 }, { 0, 0, 0.25, 0.145833 } },
			Both = true,
		},
	},
	BurbaloniLuliloli = {
		[2] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[3] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[4] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[6] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[7] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[9] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[10] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[12] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[18] = {
			Front = { { 0.25, 0, 0.5, 0.333333 } },
			Both = true,
		},
		[19] = {
			Front = { { 0.1875, 0.571429, 0.125, 0.142857 }, { 0.6875, 0.571429, 0.125, 0.142857 } },
			Back = { { 0.4375, 0.285714, 0.125, 0.142857 } },
		},
		[23] = {
			Top = { { 0.214286, 0.7, 0.071429, 0.3 }, { 0.714286, 0.7, 0.071429, 0.3 }, { 0.071429, 0.8, 0.071429, 0.2 }, { 0.857143, 0.8, 0.071429, 0.2 } },
			Both = true,
		},
		[24] = {
			Top = { { 0.214286, 0.733333, 0.071429, 0.133333 }, { 0.714286, 0.733333, 0.071429, 0.133333 }, { 0.142857, 0.866667, 0.071429, 0.133333 }, { 0.357143, 0.866667, 0.071429, 0.133333 }, { 0.571429, 0.866667, 0.071429, 0.133333 }, { 0.785714, 0.866667, 0.071429, 0.133333 } },
			Both = true,
		},
		[25] = {
			Top = { { 0.214286, 0.733333, 0.071429, 0.133333 }, { 0.714286, 0.733333, 0.071429, 0.133333 }, { 0.142857, 0.866667, 0.071429, 0.133333 }, { 0.357143, 0.866667, 0.071429, 0.133333 }, { 0.571429, 0.866667, 0.071429, 0.133333 }, { 0.785714, 0.866667, 0.071429, 0.133333 } },
			Both = true,
		},
		[26] = {
			Top = { { 0.214286, 0.7, 0.071429, 0.3 }, { 0.714286, 0.7, 0.071429, 0.3 }, { 0.071429, 0.8, 0.071429, 0.2 }, { 0.857143, 0.8, 0.071429, 0.2 } },
			Both = true,
		},
		[27] = {
			Right = { { 0.8, 0.357143, 0.2, 0.071429 }, { 0.8, 0.785714, 0.2, 0.071429 }, { 0.866667, 0.142857, 0.133333, 0.071429 } },
			Both = true,
		},
		[28] = {
			Right = { { 0.733333, 0.357143, 0.266667, 0.071429 }, { 0.8, 0.214286, 0.2, 0.071429 }, { 0.8, 0.714286, 0.2, 0.071429 } },
			Both = true,
		},
		[29] = {
			Right = { { 0.8, 0.357143, 0.2, 0.071429 }, { 0.8, 0.785714, 0.2, 0.071429 }, { 0.866667, 0.142857, 0.133333, 0.071429 } },
			Both = true,
		},
		[30] = {
			Right = { { 0.733333, 0.357143, 0.266667, 0.071429 }, { 0.8, 0.214286, 0.2, 0.071429 }, { 0.8, 0.714286, 0.2, 0.071429 } },
			Both = true,
		},
	},
	CappuccinoAssassino = {
		[2] = {
			Front = { { 0.047619, 0.35, 0.428571, 0.1 }, { 0.619048, 0.65, 0.285714, 0.1 }, { 0.428571, 0.45, 0.142857, 0.1 }, { 0.142857, 0.3, 0.190476, 0.05 }, { 0, 0.45, 0.190476, 0.05 }, { 0.571429, 0.5, 0.047619, 0.2 }, { 0.857143, 0.55, 0.095238, 0.1 }, { 0.666667, 0.75, 0.190476, 0.05 }, { 0.952381, 0.5, 0.047619, 0.1 }, { 0.47619, 0.55, 0.095238, 0.05 }, { 0.619048, 0.6, 0.095238, 0.05 }, { 0, 0.4, 0.047619, 0.05 }, { 0.47619, 0.4, 0.047619, 0.05 }, { 0.380952, 0.45, 0.047619, 0.05 }, { 0.52381, 0.6, 0.047619, 0.05 }, { 0.809524, 0.6, 0.047619, 0.05 } },
			Both = true,
		},
		[3] = {
			Front = { { 0.571429, 0.25, 0.339286, 0.15 }, { 0.041667, 0.45, 0.291667, 0.1 }, { 0.333333, 0.35, 0.142857, 0.1 }, { 0.910714, 0.35, 0.089286, 0.1 }, { 0.089286, 0.55, 0.14881, 0.05 }, { 0.428571, 0.3, 0.142857, 0.05 }, { 0.238095, 0.4, 0.095238, 0.05 }, { 0, 0.4, 0.089286, 0.05 }, { 0.958333, 0.45, 0.041667, 0.1 }, { 0.52381, 0.25, 0.047619, 0.05 }, { 0.910714, 0.3, 0.047619, 0.05 }, { 0.47619, 0.35, 0.047619, 0.05 }, { 0.333333, 0.45, 0.047619, 0.05 }, { 0, 0.45, 0.041667, 0.05 } },
			Both = true,
		},
		[11] = {
			Right = { { 0, 0.428571, 0.878906, 0.446429 }, { 0.878906, 0.428571, 0.0625, 0.285714 }, { 0.941406, 0.428571, 0.058594, 0.142857 } },
			Both = true,
		},
		[17] = {
			Right = { { 0, 0.428571, 0.878906, 0.446429 }, { 0.878906, 0.428571, 0.0625, 0.285714 }, { 0.941406, 0.428571, 0.058594, 0.142857 } },
			Both = true,
		},
		[28] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0, 0.5, 0.175, 0.5 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[31] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0.825, 0.5, 0.175, 0.5 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
	},
	ChimpanziniBananini = {
		[7] = {
			Front = { { 0.05, 0.263158, 0.2, 0.263158 }, { 0.75, 0.263158, 0.2, 0.263158 } },
			Both = true,
		},
		[13] = {
			Front = { { 0, 0, 1, 0.736842 }, { 0.153846, 0.736842, 0.692308, 0.105263 }, { 0.076923, 0.736842, 0.076923, 0.052632 }, { 0.846154, 0.736842, 0.076923, 0.052632 } },
			Both = true,
		},
		[14] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[15] = {
			Front = { { 0, 0, 1, 0.736842 }, { 0.153846, 0.736842, 0.692308, 0.105263 }, { 0.076923, 0.736842, 0.076923, 0.052632 }, { 0.846154, 0.736842, 0.076923, 0.052632 } },
			Both = true,
		},
		[16] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[17] = {
			Right = { { 0, 0, 1, 0.368421 }, { 0.153846, 0.368421, 0.701923, 0.105263 }, { 0.076923, 0.368421, 0.076923, 0.052632 }, { 0.855769, 0.368421, 0.076923, 0.052632 } },
			Both = true,
		},
		[18] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[19] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[20] = {
			Right = { { 0, 0, 1, 0.736842 }, { 0.153846, 0.736842, 0.692308, 0.105263 }, { 0.076923, 0.736842, 0.076923, 0.052632 }, { 0.846154, 0.736842, 0.076923, 0.052632 } },
			Both = true,
		},
	},
	FrigoCamelo = {
		[1] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[2] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
	},
	GiraffaCeleste = {
		[13] = {
			Front = { { 0, 0, 0.076923, 1 }, { 0.923077, 0, 0.076923, 1 }, { 0.076923, 0, 0.846154, 0.066667 }, { 0.076923, 0.933333, 0.846154, 0.066667 }, { 0.153846, 0.133333, 0.307692, 0.066667 }, { 0.153846, 0.2, 0.076923, 0.2 } },
			Back = { { 0, 0, 0.076923, 1 }, { 0.923077, 0, 0.076923, 1 }, { 0.076923, 0, 0.846154, 0.066667 }, { 0.076923, 0.933333, 0.846154, 0.066667 }, { 0.153846, 0.133333, 0.307692, 0.066667 }, { 0.153846, 0.2, 0.076923, 0.2 } },
			Right = { { 0, 0, 1, 0.066667 }, { 0, 0.933333, 1, 0.066667 }, { 0, 0.066667, 0.052632, 0.866667 }, { 0.947368, 0.066667, 0.052632, 0.866667 }, { 0.105263, 0.133333, 0.210526, 0.066667 }, { 0.105263, 0.2, 0.052632, 0.2 } },
			Left = { { 0, 0, 1, 0.066667 }, { 0, 0.933333, 1, 0.066667 }, { 0, 0.066667, 0.052632, 0.866667 }, { 0.947368, 0.066667, 0.052632, 0.866667 }, { 0.105263, 0.133333, 0.210526, 0.066667 }, { 0.105263, 0.2, 0.052632, 0.2 } },
			Top = { { 0, 0, 0.076923, 1 }, { 0.923077, 0, 0.076923, 1 }, { 0.076923, 0, 0.846154, 0.052632 }, { 0.076923, 0.947368, 0.846154, 0.052632 }, { 0.769231, 0.684211, 0.076923, 0.210526 }, { 0.538462, 0.842105, 0.230769, 0.052632 } },
		},
	},
	GlorboFruttodrillo = {
		[1] = {
			Top = { { 0, 0.666667, 1, 0.333333 } },
			Both = true,
		},
		[3] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[4] = {
			Top = { { 0, 0.666667, 1, 0.333333 } },
			Both = true,
		},
		[6] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[7] = {
			Top = { { 0, 0.666667, 1, 0.333333 } },
			Both = true,
		},
		[9] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[10] = {
			Top = { { 0, 0.666667, 1, 0.333333 } },
			Both = true,
		},
		[12] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[16] = {
			Front = { { 0.125, 0.5, 0.160714, 0.5 }, { 0.714286, 0.5, 0.160714, 0.5 } },
			Right = { { 0.25, 0.5, 0.125, 0.5 }, { 0.5, 0.5, 0.125, 0.5 }, { 0.890625, 0.5, 0.109375, 0.5 } },
			Left = { { 0.375, 0.5, 0.125, 0.5 }, { 0.625, 0.5, 0.125, 0.5 }, { 0, 0.5, 0.109375, 0.5 } },
		},
		[21] = {
			Front = { { 0.125, 0, 0.125, 0.333333 }, { 0.75, 0, 0.125, 0.333333 } },
			Right = { { 0.333333, 0, 0.083333, 0.333333 }, { 0.5, 0, 0.083333, 0.333333 }, { 0.666667, 0, 0.083333, 0.333333 }, { 0.833333, 0, 0.083333, 0.333333 } },
			Left = { { 0.083333, 0, 0.083333, 0.333333 }, { 0.25, 0, 0.083333, 0.333333 }, { 0.416667, 0, 0.083333, 0.333333 }, { 0.583333, 0, 0.083333, 0.333333 } },
		},
	},
	GraipussiMedussi = {
		[15] = {
			Right = { { 0.181818, 0.166667, 0.545455, 0.833333 }, { 0.727273, 0.333333, 0.181818, 0.5 }, { 0.181818, 0, 0.363636, 0.166667 }, { 0.090909, 0.166667, 0.090909, 0.666667 }, { 0, 0.333333, 0.090909, 0.333333 }, { 0.909091, 0.5, 0.090909, 0.166667 } },
			Both = true,
		},
	},
	IndoAli = {
		[8] = {
			Front = { { 0, 0, 1, 0.6 }, { 0.214286, 0.6, 0.142857, 0.4 }, { 0.5, 0.6, 0.142857, 0.4 }, { 0.785714, 0.6, 0.142857, 0.4 }, { 0, 0.6, 0.142857, 0.2 }, { 0.357143, 0.6, 0.071429, 0.2 }, { 0.642857, 0.6, 0.071429, 0.2 }, { 0.928571, 0.6, 0.071429, 0.2 }, { 0, 0.8, 0.071429, 0.2 } },
			Back = { { 0, 0, 1, 0.6 }, { 0.214286, 0.6, 0.142857, 0.4 }, { 0.5, 0.6, 0.142857, 0.4 }, { 0.785714, 0.6, 0.142857, 0.4 }, { 0, 0.6, 0.142857, 0.2 }, { 0.357143, 0.6, 0.071429, 0.2 }, { 0.642857, 0.6, 0.071429, 0.2 }, { 0.928571, 0.6, 0.071429, 0.2 }, { 0, 0.8, 0.071429, 0.2 } },
			Right = { { 0, 0, 1, 0.6 }, { 0.3, 0.6, 0.2, 0.4 }, { 0.7, 0.6, 0.2, 0.4 }, { 0, 0.6, 0.2, 0.2 }, { 0.5, 0.6, 0.1, 0.2 }, { 0.9, 0.6, 0.1, 0.2 }, { 0, 0.8, 0.1, 0.2 } },
			Left = { { 0, 0, 1, 0.6 }, { 0.3, 0.6, 0.2, 0.4 }, { 0.7, 0.6, 0.2, 0.4 }, { 0, 0.6, 0.2, 0.2 }, { 0.5, 0.6, 0.1, 0.2 }, { 0.9, 0.6, 0.1, 0.2 }, { 0, 0.8, 0.1, 0.2 } },
		},
		[18] = {
			Front = { { 0, 0.5, 1, 0.166667 }, { 0.428571, 0.166667, 0.571429, 0.166667 }, { 0.428571, 0.833333, 0.571429, 0.166667 }, { 0, 0, 0.428571, 0.166667 } },
			Both = true,
		},
		[21] = {
			Front = { { 0, 0.5, 1, 0.166667 }, { 0, 0.166667, 0.571429, 0.166667 }, { 0, 0.833333, 0.571429, 0.166667 }, { 0.571429, 0, 0.428571, 0.166667 } },
			Both = true,
		},
	},
	LaVacaSaturnoSaturnita = {
		[14] = {
			Top = { { 0.270833, 0.041667, 0.458333, 0.145833 }, { 0.041667, 0.270833, 0.145833, 0.458333 }, { 0.8125, 0.270833, 0.145833, 0.458333 }, { 0.270833, 0.8125, 0.458333, 0.145833 }, { 0.1875, 0.104167, 0.083333, 0.1875 }, { 0.729167, 0.104167, 0.083333, 0.1875 }, { 0.1875, 0.708333, 0.083333, 0.1875 }, { 0.729167, 0.708333, 0.083333, 0.1875 }, { 0.395833, 0, 0.208333, 0.041667 }, { 0, 0.395833, 0.041667, 0.208333 }, { 0.958333, 0.395833, 0.041667, 0.208333 }, { 0.395833, 0.958333, 0.208333, 0.041667 }, { 0.104167, 0.1875, 0.083333, 0.083333 }, { 0.8125, 0.1875, 0.083333, 0.083333 }, { 0.104167, 0.729167, 0.083333, 0.083333 }, { 0.8125, 0.729167, 0.083333, 0.083333 }, { 0.270833, 0.1875, 0.125, 0.020833 }, { 0.604167, 0.1875, 0.125, 0.020833 }, { 0.270833, 0.75, 0.041667, 0.0625 }, { 0.6875, 0.75, 0.041667, 0.0625 }, { 0.1875, 0.291667, 0.020833, 0.104167 }, { 0.791667, 0.291667, 0.020833, 0.104167 }, { 0.1875, 0.604167, 0.020833, 0.104167 }, { 0.791667, 0.604167, 0.020833, 0.104167 }, { 0.145833, 0.145833, 0.041667, 0.041667 }, { 0.8125, 0.145833, 0.041667, 0.041667 }, { 0.270833, 0.208333, 0.041667, 0.041667 }, { 0.6875, 0.208333, 0.041667, 0.041667 }, { 0.3125, 0.791667, 0.083333, 0.020833 }, { 0.604167, 0.791667, 0.083333, 0.020833 }, { 0.145833, 0.8125, 0.041667, 0.041667 }, { 0.8125, 0.8125, 0.041667, 0.041667 }, { 0.333333, 0.020833, 0.0625, 0.020833 }, { 0.604167, 0.020833, 0.0625, 0.020833 }, { 0.208333, 0.083333, 0.0625, 0.020833 }, { 0.729167, 0.083333, 0.0625, 0.020833 }, { 0.083333, 0.208333, 0.020833, 0.0625 }, { 0.895833, 0.208333, 0.020833, 0.0625 }, { 0.020833, 0.333333, 0.020833, 0.0625 }, { 0.958333, 0.333333, 0.020833, 0.0625 }, { 0.020833, 0.604167, 0.020833, 0.0625 }, { 0.958333, 0.604167, 0.020833, 0.0625 }, { 0.083333, 0.729167, 0.020833, 0.0625 }, { 0.895833, 0.729167, 0.020833, 0.0625 }, { 0.208333, 0.895833, 0.0625, 0.020833 }, { 0.729167, 0.895833, 0.0625, 0.020833 }, { 0.333333, 0.958333, 0.0625, 0.020833 }, { 0.604167, 0.958333, 0.0625, 0.020833 }, { 0.208333, 0.291667, 0.041667, 0.020833 }, { 0.75, 0.291667, 0.041667, 0.020833 }, { 0.208333, 0.666667, 0.020833, 0.041667 }, { 0.770833, 0.666667, 0.020833, 0.041667 }, { 0.25, 0.0625, 0.020833, 0.020833 }, { 0.729167, 0.0625, 0.020833, 0.020833 }, { 0.166667, 0.125, 0.020833, 0.020833 }, { 0.8125, 0.125, 0.020833, 0.020833 }, { 0.125, 0.166667, 0.020833, 0.020833 }, { 0.854167, 0.166667, 0.020833, 0.020833 }, { 0.3125, 0.208333, 0.020833, 0.020833 }, { 0.666667, 0.208333, 0.020833, 0.020833 }, { 0.0625, 0.25, 0.020833, 0.020833 }, { 0.270833, 0.25, 0.020833, 0.020833 }, { 0.708333, 0.25, 0.020833, 0.020833 }, { 0.916667, 0.25, 0.020833, 0.020833 }, { 0.208333, 0.3125, 0.020833, 0.020833 }, { 0.770833, 0.3125, 0.020833, 0.020833 }, { 0.229167, 0.6875, 0.020833, 0.020833 }, { 0.75, 0.6875, 0.020833, 0.020833 }, { 0.0625, 0.729167, 0.020833, 0.020833 }, { 0.270833, 0.729167, 0.020833, 0.020833 }, { 0.708333, 0.729167, 0.020833, 0.020833 }, { 0.916667, 0.729167, 0.020833, 0.020833 }, { 0.3125, 0.770833, 0.020833, 0.020833 }, { 0.666667, 0.770833, 0.020833, 0.020833 }, { 0.125, 0.8125, 0.020833, 0.020833 }, { 0.854167, 0.8125, 0.020833, 0.020833 }, { 0.166667, 0.854167, 0.020833, 0.020833 }, { 0.8125, 0.854167, 0.020833, 0.020833 }, { 0.25, 0.916667, 0.020833, 0.020833 }, { 0.729167, 0.916667, 0.020833, 0.020833 } },
			Both = true,
		},
	},
	LiriliLarila = {
		[4] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[5] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[6] = {
			Front = { { 0.125, 0, 0.75, 0.2 }, { 0.125, 0.2, 0.125, 0.8 }, { 0.75, 0.2, 0.125, 0.8 } },
			Both = true,
		},
		[10] = {
			Front = { { 0.117647, 0.153846, 0.705882, 0.423077 }, { 0, 0.576923, 0.588235, 0.153846 }, { 0, 0.230769, 0.117647, 0.346154 }, { 0.823529, 0.192308, 0.058824, 0.346154 }, { 0.588235, 0.576923, 0.058824, 0.115385 }, { 0.058824, 0.192308, 0.058824, 0.038462 } },
			Both = true,
		},
		[11] = {
			Front = { { 0.176471, 0.153846, 0.705882, 0.423077 }, { 0.411765, 0.576923, 0.588235, 0.153846 }, { 0.882353, 0.230769, 0.117647, 0.346154 }, { 0.117647, 0.192308, 0.058824, 0.346154 }, { 0.352941, 0.576923, 0.058824, 0.115385 }, { 0.882353, 0.192308, 0.058824, 0.038462 } },
			Both = true,
		},
		[18] = {
			Front = { { 0.363636, 0, 0.045455, 0.1 }, { 0.590909, 0, 0.045455, 0.1 }, { 0, 0.45, 0.090909, 0.05 }, { 0.909091, 0.45, 0.090909, 0.05 } },
			Both = true,
		},
		[19] = {
			Front = { { 0.363636, 0, 0.045455, 0.1 }, { 0.590909, 0, 0.045455, 0.1 }, { 0, 0.45, 0.090909, 0.05 }, { 0.909091, 0.45, 0.090909, 0.05 } },
			Both = true,
		},
		[20] = {
			Front = { { 0.363636, 0, 0.045455, 0.1 }, { 0.590909, 0, 0.045455, 0.1 }, { 0, 0.45, 0.090909, 0.05 }, { 0.909091, 0.45, 0.090909, 0.05 } },
			Both = true,
		},
		[21] = {
			Front = { { 0.227273, 0, 0.045455, 0.1 }, { 0.772727, 0, 0.045455, 0.1 }, { 0.909091, 0.35, 0.090909, 0.05 }, { 0.909091, 0.75, 0.090909, 0.05 }, { 0.045455, 0.35, 0.045455, 0.05 }, { 0.045455, 0.75, 0.045455, 0.05 } },
			Both = true,
		},
		[22] = {
			Front = { { 0.181818, 0, 0.045455, 0.1 }, { 0.727273, 0, 0.045455, 0.1 }, { 0, 0.35, 0.090909, 0.05 }, { 0, 0.75, 0.090909, 0.05 }, { 0.909091, 0.35, 0.045455, 0.05 }, { 0.909091, 0.75, 0.045455, 0.05 } },
			Both = true,
		},
		[25] = {
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 0.846154, 1 }, { 0.846154, 0, 0.153846, 0.666667 } },
			Left = { { 0.153846, 0, 0.846154, 1 }, { 0, 0, 0.153846, 0.666667 } },
		},
		[27] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0.1, 0.2, 0.1, 0.3 }, { 0.8, 0.2, 0.1, 0.3 } },
		},
		[29] = {
			Front = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[30] = {
			Front = { { 0, 0.5625, 0.142857, 0.0625 }, { 0.857143, 0.5625, 0.142857, 0.0625 } },
			Both = true,
		},
		[31] = {
			Right = { { 0, 0.5625, 0.142857, 0.0625 }, { 0.857143, 0.5625, 0.142857, 0.0625 } },
			Both = true,
		},
		[32] = {
			Front = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[33] = {
			Right = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[34] = {
			Right = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[36] = {
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 0.846154, 1 }, { 0.846154, 0, 0.153846, 0.666667 } },
			Left = { { 0.153846, 0, 0.846154, 1 }, { 0, 0, 0.153846, 0.666667 } },
		},
		[38] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0.1, 0.2, 0.1, 0.3 }, { 0.8, 0.2, 0.1, 0.3 } },
		},
		[40] = {
			Front = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[41] = {
			Front = { { 0, 0.5625, 0.142857, 0.0625 }, { 0.857143, 0.5625, 0.142857, 0.0625 } },
			Both = true,
		},
		[42] = {
			Right = { { 0, 0.5625, 0.142857, 0.0625 }, { 0.857143, 0.5625, 0.142857, 0.0625 } },
			Both = true,
		},
		[43] = {
			Front = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[44] = {
			Right = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
		[45] = {
			Right = { { 0.071429, 0.1875, 0.071429, 0.0625 }, { 0.857143, 0.1875, 0.071429, 0.0625 } },
			Both = true,
		},
	},
	Morangofanto2 = {
		[12] = {
			Front = { { 0, 0, 1, 0.333333 }, { 0.285714, 0.333333, 0.214286, 0.166667 }, { 0.642857, 0.333333, 0.214286, 0.166667 }, { 0.071429, 0.333333, 0.071429, 0.166667 }, { 0.357143, 0.5, 0.071429, 0.166667 }, { 0.714286, 0.5, 0.071429, 0.166667 } },
			Back = { { 0, 0, 1, 0.333333 }, { 0.142857, 0.333333, 0.214286, 0.166667 }, { 0.5, 0.333333, 0.214286, 0.166667 }, { 0.857143, 0.333333, 0.071429, 0.166667 }, { 0.214286, 0.5, 0.071429, 0.166667 }, { 0.571429, 0.5, 0.071429, 0.166667 } },
			Right = { { 0, 0, 1, 0.333333 }, { 0.083333, 0.333333, 0.25, 0.166667 }, { 0.416667, 0.333333, 0.25, 0.166667 }, { 0.75, 0.333333, 0.166667, 0.166667 }, { 0.166667, 0.5, 0.083333, 0.166667 }, { 0.5, 0.5, 0.083333, 0.166667 }, { 0.833333, 0.5, 0.083333, 0.166667 } },
			Top = { { 0, 0, 1, 1 } },
		},
		[13] = {
			Front = { { 0, 0, 1, 0.333333 }, { 0.142857, 0.333333, 0.214286, 0.166667 }, { 0.5, 0.333333, 0.214286, 0.166667 }, { 0.857143, 0.333333, 0.071429, 0.166667 }, { 0.214286, 0.5, 0.071429, 0.166667 }, { 0.571429, 0.5, 0.071429, 0.166667 } },
			Back = { { 0, 0, 1, 0.333333 }, { 0.285714, 0.333333, 0.214286, 0.166667 }, { 0.642857, 0.333333, 0.214286, 0.166667 }, { 0.071429, 0.333333, 0.071429, 0.166667 }, { 0.357143, 0.5, 0.071429, 0.166667 }, { 0.714286, 0.5, 0.071429, 0.166667 } },
			Left = { { 0, 0, 1, 0.333333 }, { 0.333333, 0.333333, 0.25, 0.166667 }, { 0.666667, 0.333333, 0.25, 0.166667 }, { 0.083333, 0.333333, 0.166667, 0.166667 }, { 0.083333, 0.5, 0.083333, 0.166667 }, { 0.416667, 0.5, 0.083333, 0.166667 }, { 0.75, 0.5, 0.083333, 0.166667 } },
			Top = { { 0, 0, 1, 1 } },
		},
		[14] = {
			Front = { { 0, 0, 1, 0.333333 }, { 0.285714, 0.333333, 0.214286, 0.166667 }, { 0.642857, 0.333333, 0.214286, 0.166667 }, { 0.071429, 0.333333, 0.071429, 0.166667 }, { 0.357143, 0.5, 0.071429, 0.166667 }, { 0.714286, 0.5, 0.071429, 0.166667 } },
			Back = { { 0, 0, 1, 0.333333 }, { 0.142857, 0.333333, 0.214286, 0.166667 }, { 0.5, 0.333333, 0.214286, 0.166667 }, { 0.857143, 0.333333, 0.071429, 0.166667 }, { 0.214286, 0.5, 0.071429, 0.166667 }, { 0.571429, 0.5, 0.071429, 0.166667 } },
			Right = { { 0, 0, 1, 0.333333 }, { 0.333333, 0.333333, 0.25, 0.166667 }, { 0.666667, 0.333333, 0.25, 0.166667 }, { 0.083333, 0.333333, 0.166667, 0.166667 }, { 0.083333, 0.5, 0.083333, 0.166667 }, { 0.416667, 0.5, 0.083333, 0.166667 }, { 0.75, 0.5, 0.083333, 0.166667 } },
			Top = { { 0, 0, 1, 1 } },
		},
		[15] = {
			Front = { { 0, 0, 1, 0.333333 }, { 0.142857, 0.333333, 0.214286, 0.166667 }, { 0.5, 0.333333, 0.214286, 0.166667 }, { 0.857143, 0.333333, 0.071429, 0.166667 }, { 0.214286, 0.5, 0.071429, 0.166667 }, { 0.571429, 0.5, 0.071429, 0.166667 } },
			Back = { { 0, 0, 1, 0.333333 }, { 0.285714, 0.333333, 0.214286, 0.166667 }, { 0.642857, 0.333333, 0.214286, 0.166667 }, { 0.071429, 0.333333, 0.071429, 0.166667 }, { 0.357143, 0.5, 0.071429, 0.166667 }, { 0.714286, 0.5, 0.071429, 0.166667 } },
			Left = { { 0, 0, 1, 0.333333 }, { 0.083333, 0.333333, 0.25, 0.166667 }, { 0.416667, 0.333333, 0.25, 0.166667 }, { 0.75, 0.333333, 0.166667, 0.166667 }, { 0.166667, 0.5, 0.083333, 0.166667 }, { 0.5, 0.5, 0.083333, 0.166667 }, { 0.833333, 0.5, 0.083333, 0.166667 } },
			Top = { { 0, 0, 1, 1 } },
		},
		[17] = {
			Top = { { 0.388889, 0.214286, 0.611111, 0.571429 }, { 0.111111, 0.357143, 0.277778, 0.285714 }, { 0.555556, 0.142857, 0.444444, 0.071429 }, { 0.555556, 0.785714, 0.444444, 0.071429 }, { 0.833333, 0.071429, 0.166667, 0.071429 }, { 0.222222, 0.285714, 0.166667, 0.071429 }, { 0.222222, 0.642857, 0.166667, 0.071429 }, { 0.833333, 0.857143, 0.166667, 0.071429 }, { 0.055556, 0.428571, 0.055556, 0.142857 } },
			Both = true,
		},
		[18] = {
			Top = { { 0, 0.214286, 0.611111, 0.571429 }, { 0.611111, 0.357143, 0.277778, 0.285714 }, { 0, 0.142857, 0.444444, 0.071429 }, { 0, 0.785714, 0.444444, 0.071429 }, { 0, 0.071429, 0.166667, 0.071429 }, { 0.611111, 0.285714, 0.166667, 0.071429 }, { 0.611111, 0.642857, 0.166667, 0.071429 }, { 0, 0.857143, 0.166667, 0.071429 }, { 0.888889, 0.428571, 0.055556, 0.142857 } },
			Both = true,
		},
		[19] = {
			Top = { { 0.388889, 0.214286, 0.611111, 0.571429 }, { 0.111111, 0.357143, 0.277778, 0.285714 }, { 0.555556, 0.142857, 0.444444, 0.071429 }, { 0.555556, 0.785714, 0.444444, 0.071429 }, { 0.833333, 0.071429, 0.166667, 0.071429 }, { 0.222222, 0.285714, 0.166667, 0.071429 }, { 0.222222, 0.642857, 0.166667, 0.071429 }, { 0.833333, 0.857143, 0.166667, 0.071429 }, { 0.055556, 0.428571, 0.055556, 0.142857 } },
			Both = true,
		},
		[20] = {
			Top = { { 0, 0.214286, 0.611111, 0.571429 }, { 0.611111, 0.357143, 0.277778, 0.285714 }, { 0, 0.142857, 0.444444, 0.071429 }, { 0, 0.785714, 0.444444, 0.071429 }, { 0, 0.071429, 0.166667, 0.071429 }, { 0.611111, 0.285714, 0.166667, 0.071429 }, { 0.611111, 0.642857, 0.166667, 0.071429 }, { 0, 0.857143, 0.166667, 0.071429 }, { 0.888889, 0.428571, 0.055556, 0.142857 } },
			Both = true,
		},
		[23] = {
			Front = { { 0.25, 0, 0.5, 1 }, { 0, 0.428571, 0.25, 0.285714 }, { 0.75, 0.428571, 0.25, 0.285714 }, { 0, 0, 0.25, 0.142857 }, { 0.75, 0, 0.25, 0.142857 } },
			Both = true,
		},
		[24] = {
			Front = { { 0.25, 0, 0.5, 1 }, { 0, 0.428571, 0.25, 0.285714 }, { 0.75, 0.428571, 0.25, 0.285714 }, { 0, 0, 0.25, 0.142857 }, { 0.75, 0, 0.25, 0.142857 } },
			Both = true,
		},
	},
	Morbura = {
		[2] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[4] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[11] = {
			Front = { { 0, 0, 1, 0.214286 }, { 0, 0.214286, 0.285714, 0.142857 }, { 0.714286, 0.214286, 0.285714, 0.142857 }, { 0.285714, 0.214286, 0.142857, 0.071429 }, { 0.571429, 0.214286, 0.142857, 0.071429 }, { 0, 0.357143, 0.142857, 0.071429 }, { 0.857143, 0.357143, 0.142857, 0.071429 }, { 0, 0.428571, 0.071429, 0.071429 }, { 0.928571, 0.428571, 0.071429, 0.071429 } },
			Back = { { 0, 0, 1, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
		},
		[12] = {
			Front = { { 0.6, 0.714286, 0.4, 0.285714 }, { 0.2, 0.571429, 0.466667, 0.142857 }, { 0.133333, 0.285714, 0.133333, 0.285714 }, { 0.4, 0.714286, 0.2, 0.142857 }, { 0, 0, 0.066667, 0.285714 }, { 0.066667, 0.142857, 0.066667, 0.285714 }, { 0.266667, 0.428571, 0.133333, 0.142857 } },
			Both = true,
		},
		[13] = {
			Front = { { 0, 0.714286, 0.4, 0.285714 }, { 0.333333, 0.571429, 0.466667, 0.142857 }, { 0.733333, 0.285714, 0.133333, 0.285714 }, { 0.4, 0.714286, 0.2, 0.142857 }, { 0.933333, 0, 0.066667, 0.285714 }, { 0.866667, 0.142857, 0.066667, 0.285714 }, { 0.6, 0.428571, 0.133333, 0.142857 } },
			Both = true,
		},
		[30] = {
			Front = { { 0, 0.3, 0.666667, 0.7 }, { 0.666667, 0.6, 0.333333, 0.4 }, { 0, 0, 0.333333, 0.3 } },
			Both = true,
		},
		[31] = {
			Front = { { 0.125, 0.352941, 0.25, 0.235294 }, { 0.375, 0.588235, 0.25, 0.235294 }, { 0, 0, 0.125, 0.352941 }, { 0.625, 0.705882, 0.125, 0.235294 }, { 0.75, 0.882353, 0.25, 0.117647 }, { 0.125, 0.176471, 0.125, 0.176471 }, { 0.375, 0.470588, 0.125, 0.117647 }, { 0.25, 0.588235, 0.125, 0.117647 }, { 0.5, 0.823529, 0.125, 0.058824 }, { 0.75, 0.823529, 0.125, 0.058824 } },
			Both = true,
		},
		[33] = {
			Front = { { 0, 0.2, 0.153846, 0.4 }, { 0.615385, 0.866667, 0.384615, 0.133333 }, { 0.153846, 0.4, 0.076923, 0.4 }, { 0.230769, 0.666667, 0.153846, 0.2 }, { 0.384615, 0.8, 0.230769, 0.133333 }, { 0, 0, 0.076923, 0.2 }, { 0.076923, 0.6, 0.076923, 0.133333 }, { 0.230769, 0.6, 0.076923, 0.066667 }, { 0.384615, 0.733333, 0.076923, 0.066667 }, { 0.615385, 0.8, 0.076923, 0.066667 } },
			Both = true,
		},
		[42] = {
			Front = { { 0.333333, 0.3, 0.666667, 0.7 }, { 0, 0.6, 0.333333, 0.4 }, { 0.666667, 0, 0.333333, 0.3 } },
			Both = true,
		},
		[43] = {
			Front = { { 0.625, 0.352941, 0.25, 0.235294 }, { 0.375, 0.588235, 0.25, 0.235294 }, { 0.875, 0, 0.125, 0.352941 }, { 0.25, 0.705882, 0.125, 0.235294 }, { 0, 0.882353, 0.25, 0.117647 }, { 0.75, 0.176471, 0.125, 0.176471 }, { 0.5, 0.470588, 0.125, 0.117647 }, { 0.625, 0.588235, 0.125, 0.117647 }, { 0.125, 0.823529, 0.125, 0.058824 }, { 0.375, 0.823529, 0.125, 0.058824 } },
			Both = true,
		},
		[45] = {
			Front = { { 0.846154, 0.2, 0.153846, 0.4 }, { 0, 0.866667, 0.384615, 0.133333 }, { 0.769231, 0.4, 0.076923, 0.4 }, { 0.615385, 0.666667, 0.153846, 0.2 }, { 0.384615, 0.8, 0.230769, 0.133333 }, { 0.923077, 0, 0.076923, 0.2 }, { 0.846154, 0.6, 0.076923, 0.133333 }, { 0.692308, 0.6, 0.076923, 0.066667 }, { 0.538462, 0.733333, 0.076923, 0.066667 }, { 0.307692, 0.8, 0.076923, 0.066667 } },
			Both = true,
		},
		[53] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[54] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[55] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[56] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[57] = {
			Front = { { 0, 0, 1, 1 } },
			Both = true,
		},
		[58] = {
			Right = { { 0, 0, 1, 1 } },
			Both = true,
		},
	},
	OdinDinDinDun = {
		[7] = {
			Top = { { 0.133333, 0.142857, 0.733333, 0.714286 }, { 0.266667, 0, 0.466667, 0.142857 }, { 0.266667, 0.857143, 0.466667, 0.142857 }, { 0.066667, 0.285714, 0.066667, 0.428571 }, { 0.866667, 0.285714, 0.066667, 0.428571 }, { 0, 0.428571, 0.066667, 0.142857 }, { 0.933333, 0.428571, 0.066667, 0.142857 } },
			Both = true,
		},
	},
	OrangutiniAnanassini = {
		[5] = {
			Front = { { 0.25, 0.2, 0.375, 0.8 }, { 0.125, 0.3, 0.125, 0.5 }, { 0.625, 0.4, 0.125, 0.4 }, { 0, 0.6, 0.125, 0.3 }, { 0.75, 0.6, 0.125, 0.3 }, { 0.375, 0, 0.125, 0.2 }, { 0.25, 0.1, 0.125, 0.1 }, { 0.875, 0.8, 0.125, 0.1 } },
			Both = true,
		},
		[6] = {
			Right = { { 0.25, 0.2, 0.375, 0.8 }, { 0.125, 0.3, 0.125, 0.5 }, { 0.625, 0.4, 0.125, 0.4 }, { 0, 0.6, 0.125, 0.3 }, { 0.75, 0.6, 0.125, 0.3 }, { 0.375, 0, 0.125, 0.2 }, { 0.25, 0.1, 0.125, 0.1 }, { 0.875, 0.8, 0.125, 0.1 } },
			Both = true,
		},
	},
	OrcaleroOrcala = {
		[8] = {
			Front = { { 0, 0, 1, 0.5 }, { 0, 0.5, 0.090909, 0.5 }, { 0.181818, 0.5, 0.090909, 0.5 }, { 0.363636, 0.5, 0.090909, 0.5 }, { 0.545455, 0.5, 0.090909, 0.5 }, { 0.727273, 0.5, 0.090909, 0.5 }, { 0.909091, 0.5, 0.090909, 0.5 } },
			Both = true,
		},
		[14] = {
			Top = { { 0.285714, 0.142857, 0.428571, 0.428571 }, { 0.142857, 0.428571, 0.142857, 0.571429 }, { 0.714286, 0.428571, 0.142857, 0.571429 }, { 0.357143, 0, 0.285714, 0.142857 }, { 0.285714, 0.571429, 0.142857, 0.142857 }, { 0.571429, 0.571429, 0.142857, 0.142857 }, { 0.214286, 0.285714, 0.071429, 0.142857 }, { 0.714286, 0.285714, 0.071429, 0.142857 }, { 0.285714, 0.714286, 0.071429, 0.142857 }, { 0.642857, 0.714286, 0.071429, 0.142857 } },
			Both = true,
		},
	},
	PaPaPimPaPaPum = {
		[7] = {
			Top = { { 0, 0, 1, 1 } },
			Both = true,
		},
	},
	PrrPrrAquapim = {
		[7] = {
			Front = { { 0.625, 0, 0.321429, 0.6 }, { 0.1875, 0, 0.1875, 0.6 }, { 0, 0.4, 0.1875, 0.6 }, { 0.5, 0.2, 0.125, 0.6 }, { 0.625, 0.6, 0.1875, 0.4 }, { 0.053571, 0, 0.0625, 0.4 }, { 0.375, 0.8, 0.0625, 0.2 }, { 0, 0.2, 0.053571, 0.2 } },
			Both = true,
		},
		[8] = {
			Front = { { 0.053571, 0, 0.321429, 0.6 }, { 0.625, 0, 0.1875, 0.6 }, { 0.8125, 0.4, 0.1875, 0.6 }, { 0.375, 0.2, 0.125, 0.6 }, { 0.1875, 0.6, 0.1875, 0.4 }, { 0.883929, 0, 0.0625, 0.4 }, { 0.5625, 0.8, 0.0625, 0.2 }, { 0.946429, 0.2, 0.053571, 0.2 } },
			Both = true,
		},
		[9] = {
			Front = { { 0.25, 0, 0.3125, 0.6 }, { 0, 0, 0.1875, 0.6 }, { 0.116071, 0.8, 0.446429, 0.2 }, { 0.75, 0, 0.133929, 0.6 }, { 0.75, 0.8, 0.196429, 0.2 }, { 0.25, 0.6, 0.1875, 0.2 }, { 0.625, 0.2, 0.125, 0.2 }, { 0.116071, 0.6, 0.071429, 0.2 }, { 0.883929, 0, 0.0625, 0.2 }, { 0.1875, 0.4, 0.0625, 0.2 }, { 0.625, 0.4, 0.0625, 0.2 }, { 0.5, 0.6, 0.0625, 0.2 }, { 0.75, 0.6, 0.0625, 0.2 }, { 0.883929, 0.6, 0.0625, 0.2 } },
			Both = true,
		},
		[13] = {
			Front = { { 0.122449, 0, 0.44898, 0.666667 }, { 0.571429, 0, 0.142857, 0.5 }, { 0.285714, 0.666667, 0.142857, 0.166667 } },
			Both = true,
		},
		[14] = {
			Front = { { 0.428571, 0, 0.44898, 0.666667 }, { 0.285714, 0, 0.142857, 0.5 }, { 0.571429, 0.666667, 0.142857, 0.166667 } },
			Both = true,
		},
		[16] = {
			Front = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.238095 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.12987, 0, 0.142857, 0.333333 }, { 0.727273, 0, 0.142857, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.904762, 0.181818, 0.095238 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Back = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.238095 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.12987, 0, 0.142857, 0.333333 }, { 0.727273, 0, 0.142857, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.904762, 0.181818, 0.095238 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Right = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.238095 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.12987, 0, 0.142857, 0.333333 }, { 0.727273, 0, 0.142857, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.904762, 0.181818, 0.095238 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Left = { { 0.318182, 0, 0.363636, 0.333333 }, { 0.318182, 0.666667, 0.363636, 0.238095 }, { 0, 0.333333, 0.227273, 0.333333 }, { 0.772727, 0.333333, 0.227273, 0.333333 }, { 0.12987, 0, 0.142857, 0.333333 }, { 0.727273, 0, 0.142857, 0.333333 }, { 0.409091, 0.333333, 0.181818, 0.111111 }, { 0.409091, 0.904762, 0.181818, 0.095238 }, { 0.318182, 0.555556, 0.090909, 0.111111 }, { 0.590909, 0.555556, 0.090909, 0.111111 }, { 0.227273, 0.333333, 0.045455, 0.111111 }, { 0.727273, 0.333333, 0.045455, 0.111111 } },
			Top = { { 0.363636, 0.318182, 0.272727, 0.363636 }, { 0.318182, 0, 0.363636, 0.181818 }, { 0, 0.318182, 0.181818, 0.363636 }, { 0.818182, 0.318182, 0.181818, 0.363636 }, { 0.318182, 0.818182, 0.363636, 0.181818 }, { 0.12987, 0, 0.097403, 0.227273 }, { 0.772727, 0, 0.097403, 0.227273 }, { 0, 0.772727, 0.227273, 0.097403 }, { 0.772727, 0.772727, 0.227273, 0.097403 }, { 0, 0.12987, 0.12987, 0.142857 }, { 0.87013, 0.12987, 0.12987, 0.142857 }, { 0.12987, 0.87013, 0.142857, 0.12987 }, { 0.727273, 0.87013, 0.142857, 0.12987 }, { 0.272727, 0.409091, 0.090909, 0.181818 }, { 0.636364, 0.409091, 0.090909, 0.181818 }, { 0.363636, 0.181818, 0.272727, 0.045455 }, { 0.181818, 0.363636, 0.045455, 0.272727 }, { 0.772727, 0.363636, 0.045455, 0.272727 }, { 0.363636, 0.772727, 0.272727, 0.045455 }, { 0.409091, 0.272727, 0.181818, 0.045455 }, { 0.409091, 0.681818, 0.181818, 0.045455 }, { 0.227273, 0, 0.045455, 0.12987 }, { 0.727273, 0, 0.045455, 0.12987 }, { 0, 0.727273, 0.12987, 0.045455 }, { 0.87013, 0.727273, 0.12987, 0.045455 }, { 0.084416, 0.084416, 0.045455, 0.045455 }, { 0.87013, 0.084416, 0.045455, 0.045455 }, { 0.318182, 0.363636, 0.045455, 0.045455 }, { 0.636364, 0.363636, 0.045455, 0.045455 }, { 0.318182, 0.590909, 0.045455, 0.045455 }, { 0.636364, 0.590909, 0.045455, 0.045455 }, { 0.084416, 0.87013, 0.045455, 0.045455 }, { 0.87013, 0.87013, 0.045455, 0.045455 } },
		},
		[31] = {
			Right = { { 0.375, 0.166667, 0.375, 0.5 } },
			Both = true,
		},
		[32] = {
			Right = { { 0, 0.166667, 0.375, 0.5 }, { 0, 0, 0.25, 0.166667 } },
			Both = true,
		},
		[39] = {
			Right = { { 0.375, 0.166667, 0.375, 0.5 } },
			Both = true,
		},
		[40] = {
			Right = { { 0, 0.166667, 0.375, 0.5 }, { 0, 0, 0.25, 0.166667 } },
			Both = true,
		},
		[42] = {
			Right = { { 0.548387, 0.266667, 0.16129, 0.466667 }, { 0.709677, 0.433333, 0.290323, 0.133333 }, { 0.516129, 0.4, 0.032258, 0.2 }, { 0.709677, 0.333333, 0.032258, 0.1 }, { 0.709677, 0.566667, 0.032258, 0.1 }, { 0.516129, 0.266667, 0.032258, 0.066667 }, { 0.516129, 0.666667, 0.032258, 0.066667 } },
			Both = true,
		},
	},
	TaTaTaSahur = {
		[14] = {
			Front = { { 0.166667, 0.166667, 0.666667, 0.5 }, { 0.333333, 0, 0.333333, 0.166667 }, { 0.333333, 0.666667, 0.333333, 0.166667 }, { 0.166667, 0.833333, 0.333333, 0.166667 }, { 0, 0.333333, 0.166667, 0.166667 }, { 0.833333, 0.333333, 0.166667, 0.166667 }, { 0.833333, 0.666667, 0.166667, 0.166667 } },
			Both = true,
		},
	},
	TralaleroTralala = {
		[2] = {
			Front = { { 0.111111, 0, 0.222222, 1 }, { 0.666667, 0, 0.222222, 1 } },
			Right = { { 0.153846, 0, 0.153846, 0.5 }, { 0.461538, 0, 0.153846, 0.5 }, { 0.769231, 0, 0.153846, 0.5 } },
			Left = { { 0.076923, 0, 0.153846, 0.5 }, { 0.384615, 0, 0.153846, 0.5 }, { 0.692308, 0, 0.153846, 0.5 } },
		},
		[8] = {
			Front = { { 0, 0.5, 0.222222, 0.5 }, { 0.777778, 0.5, 0.222222, 0.5 } },
			Right = { { 0.1, 0.5, 0.2, 0.5 }, { 0.6, 0.5, 0.2, 0.5 } },
			Left = { { 0.2, 0.5, 0.2, 0.5 }, { 0.7, 0.5, 0.2, 0.5 } },
		},
		[12] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0, 0, 0.285714, 1 }, { 0.714286, 0, 0.285714, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[15] = {
			Right = { { 0.461538, 0.047619, 0.461538, 0.857143 }, { 0, 0, 0.461538, 0.285714 }, { 0.923077, 0.142857, 0.076923, 0.571429 }, { 0.153846, 0.809524, 0.307692, 0.142857 }, { 0.461538, 0, 0.384615, 0.047619 }, { 0.076923, 0.285714, 0.384615, 0.047619 }, { 0.461538, 0.904762, 0.384615, 0.047619 }, { 0.384615, 0.333333, 0.076923, 0.047619 }, { 0.384615, 0.761905, 0.076923, 0.047619 } },
			Both = true,
		},
		[17] = {
			Right = { { 0, 0.666667, 0.714286, 0.222222 }, { 0.142857, 0, 0.428571, 0.222222 }, { 0, 0.888889, 0.571429, 0.055556 }, { 0.571429, 0.055556, 0.142857, 0.166667 }, { 0.285714, 0.222222, 0.285714, 0.055556 }, { 0, 0.944444, 0.285714, 0.055556 } },
			Left = { { 0.285714, 0.055556, 0.571429, 0.833333 }, { 0, 0.333333, 0.285714, 0.333333 }, { 0.857143, 0.333333, 0.142857, 0.666667 }, { 0.428571, 0, 0.428571, 0.055556 }, { 0.428571, 0.888889, 0.428571, 0.055556 }, { 0.714286, 0.944444, 0.142857, 0.055556 } },
		},
		[19] = {
			Right = { { 0.3, 0.272727, 0.4, 0.727273 }, { 0.1, 0.181818, 0.2, 0.272727 }, { 0.3, 0.181818, 0.35, 0.090909 }, { 0.7, 0.454545, 0.05, 0.545455 }, { 0.2, 0.454545, 0.1, 0.181818 }, { 0.15, 0.454545, 0.05, 0.090909 } },
			Both = true,
		},
		[22] = {
			Front = { { 0, 0.5, 1, 0.5 } },
			Back = { { 0, 0.5, 1, 0.5 } },
			Right = { { 0, 0.5, 1, 0.5 } },
			Left = { { 0, 0.5, 1, 0.5 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[23] = {
			Right = { { 0, 0.4, 0.666667, 0.2 }, { 0.5, 0.2, 0.166667, 0.2 } },
			Both = true,
		},
		[27] = {
			Front = { { 0, 0.5, 1, 0.5 } },
			Back = { { 0, 0.5, 1, 0.5 } },
			Right = { { 0, 0.5, 1, 0.5 } },
			Left = { { 0, 0.5, 1, 0.5 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[28] = {
			Right = { { 0, 0.4, 0.666667, 0.2 }, { 0.5, 0.2, 0.166667, 0.2 } },
			Both = true,
		},
		[32] = {
			Front = { { 0, 0.5, 1, 0.5 } },
			Back = { { 0, 0.5, 1, 0.5 } },
			Right = { { 0, 0.5, 1, 0.5 } },
			Left = { { 0, 0.5, 1, 0.5 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[33] = {
			Right = { { 0, 0.4, 0.666667, 0.2 }, { 0.5, 0.2, 0.166667, 0.2 } },
			Both = true,
		},
	},
	TrippiTroppi = {
		[8] = {
			Front = { { 0.2, 0.333333, 0.6, 0.666667 }, { 0.8, 0.5, 0.2, 0.5 }, { 0.4, 0, 0.2, 0.333333 }, { 0, 0.666667, 0.2, 0.333333 }, { 0.6, 0.166667, 0.2, 0.166667 } },
			Both = true,
		},
		[9] = {
			Front = { { 0.2, 0.333333, 0.6, 0.666667 }, { 0.8, 0.5, 0.2, 0.5 }, { 0.4, 0, 0.2, 0.333333 }, { 0, 0.666667, 0.2, 0.333333 }, { 0.6, 0.166667, 0.2, 0.166667 } },
			Both = true,
		},
		[10] = {
			Front = { { 0, 0, 0.214286, 0.25 }, { 0.785714, 0, 0.214286, 0.25 }, { 0, 0.75, 0.214286, 0.25 }, { 0.785714, 0.75, 0.214286, 0.25 } },
			Both = true,
		},
		[18] = {
			Top = { { 0.1, 0, 0.8, 0.8 }, { 0.3, 0.8, 0.4, 0.2 }, { 0, 0.2, 0.1, 0.4 }, { 0.9, 0.2, 0.1, 0.4 } },
			Both = true,
		},
	},
	TrulimeroTrulichina = {
		[6] = {
			Front = { { 0, 0.333333, 0.714286, 0.666667 }, { 0.142857, 0, 0.285714, 0.333333 }, { 0.714286, 0.666667, 0.285714, 0.333333 }, { 0.428571, 0.166667, 0.142857, 0.166667 }, { 0.714286, 0.5, 0.142857, 0.166667 } },
			Both = true,
		},
		[7] = {
			Front = { { 0.333333, 0.2, 0.666667, 0.2 }, { 0.333333, 0.6, 0.666667, 0.2 }, { 0, 0, 0.333333, 0.2 }, { 0, 0.8, 0.333333, 0.2 } },
			Both = true,
		},
		[8] = {
			Front = { { 0.285714, 0.333333, 0.714286, 0.666667 }, { 0.571429, 0, 0.285714, 0.333333 }, { 0, 0.666667, 0.285714, 0.333333 }, { 0.428571, 0.166667, 0.142857, 0.166667 }, { 0.142857, 0.5, 0.142857, 0.166667 } },
			Both = true,
		},
		[9] = {
			Front = { { 0, 0.2, 0.666667, 0.2 }, { 0, 0.6, 0.666667, 0.2 }, { 0.666667, 0, 0.333333, 0.2 }, { 0.666667, 0.8, 0.333333, 0.2 } },
			Both = true,
		},
		[12] = {
			Right = { { 0.166667, 0.214286, 0.583333, 0.571429 }, { 0.75, 0.285714, 0.166667, 0.428571 }, { 0.083333, 0.071429, 0.416667, 0.142857 }, { 0.083333, 0.785714, 0.416667, 0.142857 }, { 0, 0, 0.333333, 0.071429 }, { 0.916667, 0.357143, 0.083333, 0.285714 }, { 0, 0.928571, 0.333333, 0.071429 }, { 0.083333, 0.214286, 0.083333, 0.214286 }, { 0.083333, 0.571429, 0.083333, 0.214286 }, { 0, 0.071429, 0.083333, 0.071429 }, { 0.5, 0.142857, 0.083333, 0.071429 }, { 0.5, 0.785714, 0.083333, 0.071429 }, { 0, 0.857143, 0.083333, 0.071429 } },
			Both = true,
		},
		[13] = {
			Right = { { 0.076923, 0.428571, 0.769231, 0.571429 }, { 0.307692, 0.142857, 0.384615, 0.285714 }, { 0.846154, 0.714286, 0.153846, 0.285714 }, { 0, 0.571429, 0.076923, 0.428571 }, { 0.384615, 0, 0.153846, 0.142857 }, { 0.076923, 0.285714, 0.153846, 0.142857 }, { 0.692308, 0.285714, 0.076923, 0.142857 }, { 0.846154, 0.571429, 0.076923, 0.142857 } },
			Both = true,
		},
		[14] = {
			Right = { { 0.111111, 0.333333, 0.666667, 0.5 }, { 0.666667, 0, 0.333333, 0.333333 }, { 0, 0.833333, 0.555556, 0.166667 }, { 0.333333, 0.166667, 0.333333, 0.166667 }, { 0.777778, 0.333333, 0.111111, 0.333333 }, { 0, 0.5, 0.111111, 0.333333 } },
			Both = true,
		},
		[15] = {
			Right = { { 0.111111, 0.333333, 0.666667, 0.5 }, { 0.666667, 0, 0.333333, 0.333333 }, { 0, 0.833333, 0.555556, 0.166667 }, { 0.333333, 0.166667, 0.333333, 0.166667 }, { 0.777778, 0.333333, 0.111111, 0.333333 }, { 0, 0.5, 0.111111, 0.333333 } },
			Both = true,
		},
	},
	TungTungTungSahur = {
		[10] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0.75, 0, 0.25, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
		[11] = {
			Front = { { 0, 0, 1, 1 } },
			Back = { { 0, 0, 0.25, 1 } },
			Right = { { 0, 0, 1, 1 } },
			Left = { { 0, 0, 1, 1 } },
			Top = { { 0, 0, 1, 1 } },
			Bottom = { { 0, 0, 1, 1 } },
		},
	},
}
-- stylua: ignore end
]=]
SOURCES["src/shared/Config/DungeonConfig.luau"] = [=[
--[[
	DungeonConfig — o Portal da Masmorra (09/12/2026, pedido do usuário; nota notas/Portal da Masmorra.md). Portal ao
	lado da Torre (Map/Portal); lutas 3x3 por turnos num palco de masmorra (Map/DungeonStage), sala depois de sala,
	até o time cair. Contas em Shared/Dungeon/DungeonRules; servidor Server/Services/DungeonService; telas
	Client/Controllers/DungeonController (dificuldade, formação, cartas) e o modo "Dungeon" do BattleController.

	Regras do usuário:
	  - 3 dificuldades (Fácil, Médio, Difícil), cada uma com o "Poder recomendado" = Poder médio de um time inteiro de
	    Lendários 1★ nível 100 / Míticos 1★ nível 150 / Prismáticos 1★ nível 200 (Reference; DungeonRules.recommended).
	  - Cada sala mais difícil (Rooms); a cada 5 salas os inimigos ganham uma bênção nova (Blessings, acumulam).
	  - Quem sobrevive cura HealPerRoom (15%) da Vida máxima por sala vencida; quem cai fica caído até a masmorra acabar.
	  - Sala 5, 10, 15... = chefe (Boss). Vencer o chefe = 3 cartas de vantagem ("Escolha sua vantagem"), que valem até
	    o fim desta masmorra. Raridades Comum, Raro, Lendário e Prismático (CardRarities); cartas que somam acumulam para sempre
	    (Cap = teto, quando faz sentido). Sorte de vantagens (carta Luck) puxa para as raridades maiores.
	  - Formação no começo: frente = Tanque, meio = Lutador, trás = Assassino (Roles). Cartas de posição valem só para o
	    brainrot daquela posição e são mais fortes que as do time.
	  - Rara saiu (ReviveRarity; era Lendária até 11/12/2026): 80% de chance de ser a de reviver (ReviveChance), se alguém caiu.
	  - Último golpe no chefe: diamantes e moedas explodem e 1 s de câmera lenta (BossFinish).
	  - Sem Auto e sem Pular nesta tela; 2x pode.
	  - Prêmios (10/12/2026): baú que enche a cada Guardião (Chest; abrir gasta chave, Keys), estilhaços (Shards) e a
	    loja do portal (Shop).
]]

local DungeonConfig = {}

DungeonConfig.Color = Color3.fromRGB(170, 90, 255) -- roxo do portal (botões, títulos)

-- Dificuldades. Reference = o time do Poder recomendado (3 iguais, talento 0, sem tamanho, sem mutação). Enemies =
-- inimigos sorteados entre TODAS as espécies da MinRarity para cima (09/12/2026, pedido do usuário: 100% aleatórios),
-- com esse nível e estrelas; o chefe com BossStars
-- MaxRarity (10/12/2026, pedido do usuário): teto da raridade dos inimigos (Guardiões também); da sala RarityRise.From
-- em diante sobe uma raridade, e mais uma a cada RarityRise.Every salas (Fácil: Épico na 25, Lendário na 35...). Sem
-- MaxRarity = teto no Prismático desde a sala 1 (Difícil: só as de baixo vão saindo, desde a RarityRise.From)
DungeonConfig.RarityRise = { From = 25, Every = 10 }

-- Teto do efeito somado num brainrot, todas as cartas juntas (10/12/2026, pedido do usuário: Raio em cadeia + Golpe
-- largo no Lutador = no máximo 100%)
DungeonConfig.EffectCaps = { Splash = 1 }

-- Texto no peito de quem está na masmorra (10/12/2026, pedido do usuário; MenuLabelController)
DungeonConfig.RoomLabel = { Title = "MASMORRA", Line = "Andar {room}", Color = Color3.fromRGB(170, 110, 255) }
DungeonConfig.RoomLabelEvery = 0.25 -- s entre duas conferências do atributo DungeonRoom
-- Junto com cada raridade nova sai a mais comum de baixo (a faixa anda inteira); o teto para aqui (Prismático)
DungeonConfig.TopRarityOrder = 7
-- Teto no Prismático: as de baixo continuam saindo, uma a cada RarityRise.Every salas, até sobrarem estas de cima
-- (16/12/2026, pedido do usuário: o Mítico nunca deixa de vir = Mítico e Prismático; era 4, Épico a Prismático)
DungeonConfig.KeepTopRarities = 2

DungeonConfig.Difficulties = {
	{
		Id = "Easy",
		Name = "Fácil",
		Color = Color3.fromRGB(90, 210, 110),
		Reference = { Rarity = "Legendary", Level = 100, Stars = 1 },
		Enemies = { MinRarity = "Common", MaxRarity = "Rare", Level = 100, Stars = 1 }, -- Comum a Raro (10/12/2026)
		RarityRiseFrom = 35, -- raridade dos inimigos começa a subir na sala 35 (11/12/2026, pedido do usuário; era 25)
		BossStars = 2,
		ArtifactRarity = "Rare", -- os dois artefatos na sala 1 (EnemyArtifacts)
	},
	{
		Id = "Medium",
		Name = "Médio",
		Color = Color3.fromRGB(255, 170, 50),
		Reference = { Rarity = "Mythic", Level = 150, Stars = 1 },
		Enemies = { MinRarity = "Uncommon", MaxRarity = "Epic", Level = 150, Stars = 1 }, -- Incomum a Épico (10/12/2026)
		RarityRiseFrom = 30, -- raridade dos inimigos começa a subir na sala 30 (11/12/2026, pedido do usuário; era 25)
		BossStars = 2,
		ArtifactRarity = "Legendary",
	},
	{
		Id = "Hard",
		Name = "Difícil",
		Color = Color3.fromRGB(255, 70, 80),
		Reference = { Rarity = "Secret", Level = 200, Stars = 1 },
		Enemies = { MinRarity = "Epic", Level = 200, Stars = 1 }, -- só Épico para cima (pedido do usuário)
		BossRarityFrom = { Secret = 15 }, -- Guardião Prismático só da sala 15 em diante (10/12/2026, pedido do usuário)
		BossStars = 2,
		ArtifactRarity = "Mythic", -- Míticos; sala 10 um Prismático, sala 20 os dois (pedido do usuário, 10/12/2026)
	},
}

-- Poder dos inimigos (10/12/2026, pedido do usuário: "o poder não é para ser inventado"): os stats são os do próprio
-- brainrot (espécie, nível, estrelas, talento, tamanho, mutação e artefatos, BrainrotStats.get) + as bênçãos. Nada de
-- Poder-alvo. O recomendado (DungeonRules.recommended) só aparece na tela e conta com o talento e o tamanho da sala
-- ReferenceRoom
DungeonConfig.Rooms = {
	EnemyCount = 3,
	ReferenceRoom = 10,
}

-- Chefe a cada Every salas: um brainrot sozinho, Vida e Ataque × StatMultiplier e tamanho Size (10/12/2026, pedido do
-- usuário). Depois da sala Late.After, cada Late.Every salas somam Late.Percent nos stats (Late.Stats) ANTES do × 3,
-- somados e não multiplicados: sala 45 = +7,5%, 50 = +15%... (4000 de Ataque vira 4300, depois 4600, e então × 3)
DungeonConfig.Boss = {
	Every = 5,
	-- Ataque × 1,5 no 1º Guardião (10/12/2026; era × 3); Velocidade +10% no 1º (10/12/2026, pedido do usuário)
	StatMultiplier = { Hp = 3, Atk = 1.5, Spd = 1.1 },
	-- Somado no multiplicador a cada Guardião depois do 1º: Ataque 1,5 → 1,6 → 1,7... (10/12/2026, pedido do usuário;
	-- era +0,25), Velocidade 1,1 → 1,13 → 1,16... (+0,03 desde 11/12/2026, pedido do usuário; era +0,04)
	StatPerGuardian = { Atk = 0.1, Spd = 0.03 },
	Size = 500,
	-- 10/12/2026: depois da 40 (era 50); +7,5% a cada 5 salas desde 11/12/2026 (pedido do usuário; era +10%)
	-- 12/12/2026 (pedido do usuário): Velocidade só +2% a cada 5 salas (PercentByStat; Vida e Ataque seguem 7,5%)
	-- 13/12/2026 (pedido do usuário): 1,5% em Vida, Ataque e Velocidade (era 7,5% e Velocidade 2%)
	Late = { After = 40, Every = 5, Percent = 0.015, PercentByStat = {}, Stats = { "Hp", "Atk", "Spd" } },
	Name = "Guardião do Portal",
	-- Espécies que nunca são Guardião (o Cappuccino voltou em 10/12/2026, pedido do usuário)
	Exclude = {},
	-- Espécies que nunca são Guardião SOZINHO (10/12/2026, pedido do usuário); em dupla ou trio podem
	SoloExclude = { "GiraffaCeleste" },
	-- Espécies que vão sempre no FIM da fila dos inimigos, Guardiões ou não (10/12/2026, pedido do usuário: a Girafa só
	-- cura os aliados e não pode ficar na frente)
	BackLine = { "GiraffaCeleste" },
	-- Quantos Guardiões juntos da sala From em diante (10/12/2026, pedido do usuário): dupla na 75, trio na 95 (desde
	-- 11/12/2026, pedido do usuário; era 65 e 85); cada um com os mesmos multiplicadores do Guardião sozinho e, no fim
	-- de tudo, cada stat × StatScale (11/12/2026, pedido do usuário: Vida e Ataque 30% menores; Velocidade 30% menor desde
	-- 12/12/2026, pedido do usuário; era 10%)
	Groups = {
		{ From = 75, Count = 2, StatScale = { Hp = 0.7, Atk = 0.7, Spd = 0.7 } },
		{ From = 95, Count = 3, StatScale = { Hp = 0.7, Atk = 0.7, Spd = 0.7 } },
	},
}

-- Quantos Guardiões na sala de chefe
function DungeonConfig.bossCount(room: number): number
	local count = 1
	for _, group in DungeonConfig.Boss.Groups do
		if room >= group.From then
			count = group.Count
		end
	end
	return count
end

-- Multiplicador final de um stat de cada Guardião da sala (1 = sozinho; dupla/trio = o StatScale do grupo)
function DungeonConfig.bossGroupScale(room: number, stat: string): number
	local scale = 1
	for _, group in DungeonConfig.Boss.Groups do
		if room >= group.From then
			local scales = (group :: any).StatScale
			scale = if scales then scales[stat] or 1 else 1
		end
	end
	return scale
end

-- Inimigos comuns mais fortes lá para a frente (10/12/2026, pedido do usuário): da sala From de cada stat em diante,
-- +Percent nele a cada Every salas, somando. Desde 11/12/2026 (pedido do usuário): Vida e Ataque +2% da sala 35
-- (35 = +2%, 40 = +4%...; era +7% da 30, depois +4%) e Velocidade +1,25% da sala 65 (era +3% da 30, depois +1,5%).
-- O Guardião não usa (tem o Boss.Late)
DungeonConfig.EnemyLate = {
	Every = 5,
	Stats = {
		Hp = { From = 35, Percent = 0.02 },
		Atk = { From = 35, Percent = 0.02 },
		Spd = { From = 65, Percent = 0.0125 },
	},
}

function DungeonConfig.enemyLateBonus(room: number, stat: string): number
	local late = DungeonConfig.EnemyLate
	local entry = (late.Stats :: any)[stat]
	if not entry or room < entry.From then
		return 0
	end
	return (math.floor((room - entry.From) / late.Every) + 1) * entry.Percent
end

-- Quanto a mais o chefe da sala ganha num stat (0 até a Late.After; PercentByStat troca o Percent de um stat)
function DungeonConfig.bossLateBonus(room: number, stat: string?): number
	local late = DungeonConfig.Boss.Late
	if room <= late.After then
		return 0
	end
	local percent = if stat then (late.PercentByStat :: any)[stat] or late.Percent else late.Percent
	return math.floor((room - late.After) / late.Every) * percent
end

-- Talento e tamanho de TODOS os inimigos (09/12/2026, pedido do usuário): talento atual (e teto) Talent nos 3 stats;
-- tamanho (%) From na sala 1 subindo em linha reta até To na sala ToRoom, e To dali em diante (o chefe tem o Boss.Size)
DungeonConfig.EnemyTalent = 100
-- Nível dos inimigos (09/12/2026, pedido do usuário): o Enemies.Level da dificuldade na sala 1 e + EnemyLevelPerRoom a
-- cada sala, até o BrainrotConfig.MaxLevel (200)
DungeonConfig.EnemyLevelPerRoom = 5
DungeonConfig.EnemySize = { From = 250, To = 400, ToRoom = 20 }

-- Artefatos dos inimigos (10/12/2026, pedido do usuário): dois em cada um, tipo pelo papel da espécie como na Torre,
-- no Abismo e nos robôs do PvP (TowerRules.pickArtifacts). Raridade: a ArtifactRarity da dificuldade na sala 1; a cada
-- UpgradeEvery salas um dos dois sobe uma raridade (o 1º, depois o 2º, alternando) até Prismático.
DungeonConfig.EnemyArtifacts = { Count = 2, UpgradeEvery = 10 }

-- Estrelas e mutações dos inimigos (10/12/2026, pedido do usuário: subir aos poucos). Cada inimigo sorteia (pela
-- semente da sala): chance de 0 na sala From até 100% na sala To de ter o degrau. Estrelas: +1 (Plus2) e +2 (Plus3)
-- em cima das da dificuldade (até 3★); mutação: Dourado, depois Arco-íris no lugar dele. O Guardião usa as salas
-- Boss* (ele já começa com BossStars). Estrelas e mutação entram nos stats
DungeonConfig.EnemyGrowth = {
	Plus2 = { From = 11, To = 25 },
	Plus3 = { From = 26, To = 40 },
	Golden = { From = 31, To = 50 },
	Rainbow = { From = 51, To = 70 },
	BossPlus3 = { From = 15, To = 15 }, -- Guardião 3★ da sala 15 em diante
	BossGolden = { From = 25, To = 25 },
	BossRainbow = { From = 55, To = 55 }, -- 10/12/2026 (pedido do usuário): Guardião da 50 nunca Arco-íris
}

-- Chance (0 a 1) de um degrau de EnemyGrowth na sala
function DungeonConfig.growthChance(range: { From: number, To: number }, room: number): number
	if room < range.From then
		return 0
	end
	if range.To <= range.From then
		return 1
	end
	return math.clamp((room - range.From + 1) / (range.To - range.From + 1), 0, 1)
end

DungeonConfig.HealPerRoom = 0.15 -- fração da Vida máxima curada em quem sobreviveu, por sala vencida

-- Bênçãos dos inimigos (09/12/2026, pedido do usuário: 100% aleatórias): uma nova a cada BlessingEvery salas (salas
-- 6–10 têm 1, 11–15 têm 2...), sorteada da lista pela semente da masmorra; a mesma pode sair de novo e soma.
-- Stat = % no stat; Effect = efeito do motor (Value no campo Field); Cap = teto da soma (chegou = não sai mais)
-- Raridade (10/12/2026, pedido do usuário): Rarity = só sai nessa raridade; Once = só uma vez na masmorra; Flat = o
-- valor não cresce com a raridade; Extra = campos a mais no efeito
DungeonConfig.BlessingEvery = 5
-- Raridade da bênção nova pela sala em que ela chega (a 1ª de cada degrau: 6, 11...): da From em diante valem os
-- Weights (chances somando 1); antes da primeira linha, sempre Comum
DungeonConfig.BlessingRarities = {
	{ From = 30, Weights = { { Rarity = "Common", Chance = 0.3 }, { Rarity = "Rare", Chance = 0.7 } } },
	{ From = 50, Weights = { { Rarity = "Rare", Chance = 0.3 }, { Rarity = "Legendary", Chance = 0.7 } } },
}
-- Quanto o valor da bênção vale em cada raridade (Rara +50%, Lendária +150%)
DungeonConfig.BlessingRarityBonus = { Common = 1, Rare = 1.5, Legendary = 2.5 }
DungeonConfig.Blessings = {
	{ Id = "Atk", Name = "Fúria", Emoji = "⚔️", Text = "Ataque", Stat = "Atk", Value = 0.12 },
	{
		Id = "Shield",
		Name = "Couraça",
		Emoji = "🛡️",
		Text = "Escudo inicial",
		Effect = "Shield",
		Field = "Percent",
		Value = 0.12,
	},
	{
		Id = "Lifesteal",
		Name = "Sanguessuga",
		Emoji = "🩸",
		Text = "Roubo de vida",
		Effect = "Lifesteal",
		Field = "Percent",
		Value = 0.1,
	},
	{
		Id = "Thorns",
		Name = "Espinhos",
		Emoji = "🌵",
		Text = "Espinhos",
		Effect = "Reflect",
		Field = "Percent",
		Value = 0.12,
		Cap = 0.35, -- 11/12/2026 (pedido do usuário): no máximo 35% somado; chegou, não sai mais
	},
	{
		Id = "Crit",
		Name = "Olhar afiado",
		Emoji = "🎯",
		Text = "Crítico",
		Effect = "Crit",
		Field = "Chance",
		Value = 0.12,
	},
	{ Id = "Hp", Name = "Vigor", Emoji = "❤️", Text = "Vida", Stat = "Hp", Value = 0.15 },
	{
		Id = "Dodge",
		Name = "Agilidade",
		Emoji = "💨",
		Text = "Esquiva",
		Effect = "Dodge",
		Field = "Chance",
		Value = 0.06,
		Cap = 0.12, -- 10/12/2026 (pedido do usuário): no máximo 12%; depois disso não sai mais
	},
	{ Id = "Spd", Name = "Pressa", Emoji = "⚡", Text = "Velocidade", Stat = "Spd", Value = 0.1 },
	{
		Id = "Armor",
		Name = "Pele grossa",
		Emoji = "🐢",
		Text = "Redução de dano",
		Effect = "DamageReduction",
		Field = "Percent",
		Value = 0.1,
		-- 12/12/2026 (pedido do usuário): sem Comum (só sai em degrau Raro ou Lendário), Rara 10%, Lendária 18%
		Values = { Rare = 0.1, Legendary = 0.18 },
	},
	{
		Id = "Regen",
		Name = "Regeneração",
		Emoji = "🌿",
		Text = "Cura por turno",
		Effect = "HealPerTurn",
		Field = "Percent",
		Value = 0.03,
		Cap = 0.4, -- 10/12/2026 (pedido do usuário): no máximo 40% somado; chegou, não sai mais
	},
	-- 10/12/2026 (pedido do usuário): a carta Mártir explosivo dos inimigos vale metade da do jogador (Comum 20% -> 10%),
	-- mas soma igual quando sai de novo
	{
		Id = "DeathBurst",
		Name = "Mártir explosivo",
		Emoji = "💣",
		Text = "Explosão ao cair dos inimigos comuns",
		Effect = "DeathBurst",
		NoBoss = true, -- 13/12/2026 (pedido do usuário): Guardião não explode, só os inimigos comuns
		Field = "Percent",
		Value = 0.04,
		-- 11/12/2026 (pedido do usuário): valor próprio por raridade (era 10% × o bônus da raridade: 10/15/25%).
		-- 12/12/2026 (pedido do usuário): Comum 5%, Rara 10%, Lendária 18% (eram 7/15/25%)
		-- 18/12/2026 (pedido do usuário): Comum 4%, Rara 8%, Lendária 16%
		Values = { Common = 0.04, Rare = 0.08, Legendary = 0.16 },
		-- 13/12/2026 (pedido do usuário): no máximo 20% somado (era 60%; a que passa do teto conta só o
		-- que falta) e, chegou, não sai mais. Só da sala em que os inimigos começam a ganhar bênção Rara (BlessingRarities)
		Cap = 0.2,
		MinRoom = DungeonConfig.BlessingRarities[1].From,
	},
	-- 10/12/2026 (pedido do usuário): só Lendária e uma vez na masmorra; todo inimigo levanta uma vez por luta com
	-- Value da Vida máxima (o Trippi Troppi, duas: esta e a dele). 11/12/2026 (pedido do usuário): 20% (era 50%) e
	-- nunca antes da sala 50 (MinRoom). 11/12/2026 (pedido do usuário, de novo): 50% da Vida e só o PRIMEIRO inimigo que
	-- cair em cada luta levanta (carga dividida pelo time, Pool no motor, como a Segunda chance)
	{
		Id = "Revive",
		Name = "Ressurreição",
		Emoji = "✨",
		Text = "O primeiro inimigo que cair revive com 50% da Vida",
		Effect = "Revive",
		Field = "Percent",
		Value = 0.5,
		Rarity = "Legendary",
		MinRoom = 50,
		Once = true,
		Flat = true,
		Extra = { Uses = 1, Name = "Ressurreição", Pool = "EnemyRevive", PoolUses = 1 },
	},
	-- 11/12/2026 (pedido do usuário): a Brasa viva dos inimigos, uma vez só na masmorra: todo golpe deles põe 1 acúmulo
	-- de queimadura (8% do Ataque de quem queimou por acúmulo, a cada turno de qualquer um; Scorch no BattleEngine).
	-- Só Rara (11/12/2026, pedido do usuário; saía como Comum): por isso só aparece da sala 30 (BlessingRarities)
	{
		Id = "Scorch",
		Name = "Brasa viva",
		Emoji = "🔥",
		Text = "Golpes queimam: 8% do Ataque por acúmulo, a cada turno global",
		Effect = "Scorch",
		Field = "Stacks",
		Value = 1,
		Rarity = "Rare",
		Once = true,
		Flat = true,
		Extra = { Percent = 0.08 },
	},
}

-- Posições da formação (1 = frente). Tags = etiquetas do BattleTagConfig que contam como essa função (Untagged = a
-- espécie sem etiqueta também conta)
DungeonConfig.Roles = {
	{ Id = "Tank", Name = "Tanque", Emoji = "🛡️", Color = Color3.fromRGB(90, 170, 255), Tags = { "Tank" } },
	{
		Id = "Fighter",
		Name = "Lutador",
		Emoji = "⚔️",
		Color = Color3.fromRGB(255, 160, 60),
		Tags = { "AoE" },
		Untagged = true,
	},
	{
		Id = "Assassin",
		Name = "Assassino",
		Emoji = "🗡️",
		Color = Color3.fromRGB(235, 80, 110),
		Tags = { "SingleTarget", "MultiHit" },
	},
}

-- Cartas de vantagem -----------------------------------------------------------------------------------------------

DungeonConfig.CardCount = 3
-- Cartas na escolha com as cartas "Mais opções" (ExtraCard) pegas
function DungeonConfig.cardCount(cards: { [string]: number }?): number
	local extra = if cards then cards.ExtraCard or 0 else 0
	return DungeonConfig.CardCount + math.floor(extra + 0.5)
end
-- Cartas que dá para pegar em cada escolha (1 + a Prismática "Escolha dupla"; 11/12/2026)
function DungeonConfig.pickCount(cards: { [string]: number }?): number
	local extra = if cards then cards.DoublePick or 0 else 0
	return 1 + math.floor(extra + 0.5)
end
-- Pesos somam 100 = chance sem sorte (74% Comum, 20% Raro, 5% Lendário, 1% Prismático; 11/12/2026, pedido do usuário)
DungeonConfig.CardRarities = {
	{ Id = "Common", Name = "Comum", Weight = 74, LuckFactor = 0, Color = Color3.fromRGB(190, 195, 205) },
	-- Rara pelo peso × (1 + sorte × 1,5) contra o Comum (11/12/2026, pedido do usuário: a sorte sobe bem a Rara; era 1):
	-- +100% de sorte = 20% → 35%, +200% = 43%
	{ Id = "Rare", Name = "Raro", Weight = 20, LuckFactor = 1.5, Color = Color3.fromRGB(70, 150, 255) },
	-- Exact (10/12/2026, pedido do usuário): a chance é a do peso × (1 + sorte) DE VERDADE (+100% = o dobro, +200% = o
	-- triplo); o resto divide pelos pesos das outras. As Exact são sorteadas da mais rara para a mais comum
	{
		Id = "Legendary",
		Name = "Lendário",
		Weight = 5,
		LuckFactor = 1,
		Exact = true,
		Color = Color3.fromRGB(255, 190, 40),
	},
	-- Prismático (11/12/2026, pedido do usuário): cartas próprias, só desta raridade; Paint = a raridade do jogo que pinta
	-- a carta em arco-íris (RarityPaint). Sem carta Prismática disponível (todas já pegas), sorteia de novo
	{
		Id = "Prismatic",
		Name = "Prismático",
		Weight = 1,
		LuckFactor = 1,
		Exact = true,
		Paint = "Secret",
		Color = Color3.fromRGB(255, 120, 230),
	},
}
-- Raridade do Renascer (11/12/2026, pedido do usuário: Rara; era Lendária)
DungeonConfig.ReviveRarity = "Rare"
DungeonConfig.ReviveChance = 0.8 -- carta da ReviveRarity sorteada com alguém caído: chance de ser o Renascer (sem ninguém caído não vale)
-- Vida de quem volta, fração da Vida máxima (Renascer e Segunda chance; 11/12/2026, pedido do usuário: 25%, era 50%)
DungeonConfig.RevivePercent = 0.25
-- Segundas chances guardadas ao mesmo tempo, no máximo (11/12/2026, pedido do usuário); cheio = a carta não aparece
DungeonConfig.SecondChanceMax = 2

--[[
	Card:
	  Id, Name, Emoji
	  Target = "Team" (todos) | "Tank" | "Fighter" | "Assassin" (só o da posição) | "Run" (a masmorra)
	  Text = o que a carta melhora, curto e sem dizer quem (09/12/2026, pedido do usuário: quem recebe vai na linha
	         "Só para o Assassino"; com números, o Text fica numa caixinha logo em cima do "+0% >>> +8%")
	  Kind   = "Stat" (Stat = Hp/Atk/Spd, % no stat) | "Effect" (Effect + Field do motor; Extra = campos fixos) |
	           "Heal" (cura por sala) | "Luck" (sorte de vantagens) | "Revive" | "FullHeal" (cura agora)
	  Values = valor por raridade (só as raridades em que a carta existe)
	  Text   = o que a carta mexe (linha do meio da carta); Base = valor de antes de qualquer carta (só a cura)
	  Cap    = teto da soma (sem Cap = acumula para sempre); Extra = campos fixos do efeito
	  Again  = valor de cada cópia depois da primeira, em qualquer raridade (DungeonRules.cardValue; Idade da pedra)
	  Note   = explicação no meio da carta com números (e na mochila da luta)
	  Footnote = letra pequena e cinza embaixo do Text, uma linha pulada (só em carta com números; 16/12/2026)
]]
-- Sons das cartas (10/12/2026, pedido do usuário): passar o mouse = o clique dos menus (Client/UI/ClickSound); pegar = Pick
DungeonConfig.CardSounds = {
	Pick = { Id = "rbxassetid://9126073001", Volume = 0.5 },
}

DungeonConfig.Cards = {
	-- Do time (mais fracas, valem nos três)
	{
		Id = "Heal",
		Name = "Fôlego",
		Emoji = "💚",
		Target = "Run",
		Kind = "Heal",
		Text = "Cura por sala",
		Values = { Common = 0.14, Rare = 0.28, Legendary = 0.5 }, -- 10/12/2026 (pedido do usuário: × 2; era 7/14/25%)
		Cap = 1,
		HideFrom = 0.9, -- cura por sala (com a base) já em 90% ou mais = não aparece mais (10/12/2026, pedido do usuário)
	},
	{
		Id = "TeamAtk",
		Name = "Força do grupo",
		Emoji = "⚔️",
		Target = "Team",
		Kind = "Stat",
		Stat = "Atk",
		Text = "Ataque",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
	},
	{
		Id = "TeamHp",
		Name = "Pele de pedra",
		Emoji = "❤️",
		Target = "Team",
		Kind = "Stat",
		Stat = "Hp",
		Text = "Vida máxima",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
	},
	{
		Id = "TeamSpd",
		Name = "Pés ligeiros",
		Emoji = "💨",
		Target = "Team",
		Kind = "Stat",
		Stat = "Spd",
		Text = "Velocidade",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
	},
	{
		Id = "TeamLifesteal",
		Name = "Vampirismo",
		Emoji = "🩸",
		Target = "Team",
		Kind = "Effect",
		Effect = "Lifesteal",
		Field = "Percent",
		Text = "Roubo de vida",
		Values = { Common = 0.06, Rare = 0.12, Legendary = 0.24 }, -- 10/12/2026 (pedido do usuário: × 2; era 3/6/12%)
	},
	{
		Id = "TeamCrit",
		Name = "Olho de águia",
		Emoji = "🎯",
		Target = "Team",
		Kind = "Effect",
		Effect = "Crit",
		Field = "Chance",
		Text = "Crítico",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
		-- sem teto desde 10/12/2026 (pedido do usuário; era 60%)
	},
	-- 11/12/2026 (pedido do usuário): dano do crítico a mais (CritDamage no BattleEngine.rollCrit: soma no 1,75x;
	-- Lendária 1,75x + 0,8 = 2,55x). O texto continua "+80%" (pedido do usuário: mais fácil de entender)
	{
		Id = "TeamCritDamage",
		Name = "Golpe certeiro",
		Emoji = "💥",
		Target = "Team",
		Kind = "Effect",
		Effect = "CritDamage",
		Field = "Bonus",
		Text = "Dano crítico",
		Values = { Rare = 0.4, Legendary = 0.8 },
	},
	{
		Id = "TeamThorns",
		Name = "Espinheiro",
		Emoji = "🌵",
		Target = "Team",
		Kind = "Effect",
		Effect = "Reflect",
		Field = "Percent",
		Text = "Espinhos",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
	},
	{
		Id = "TeamShield",
		Name = "Escudo inicial",
		Emoji = "🛡️",
		Target = "Team",
		Kind = "Effect",
		Effect = "Shield",
		Field = "Percent",
		Text = "Escudo no começo da luta",
		Values = { Common = 0.1, Rare = 0.2, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário: × 2; era 5/10/20%)
	},
	{
		Id = "Splash",
		Name = "Raio em cadeia", -- era "Estilhaços" (10/12/2026, pedido do usuário: agora sai um raio)
		Emoji = "⚡",
		Target = "Team",
		Kind = "Effect",
		Effect = "Splash",
		Field = "Percent",
		Text = "Dano que espalha nos outros inimigos",
		Values = { Common = 0.12, Rare = 0.25, Legendary = 0.4 }, -- 10/12/2026 (pedido do usuário; era 12/24/50%)
		Cap = 1, -- teto 100%
	},
	{
		Id = "DeathBurst",
		Name = "Mártir explosivo",
		Emoji = "💣",
		Target = "Team",
		Kind = "Effect",
		Effect = "DeathBurst",
		Field = "Percent",
		Text = "Explode em todos os inimigos ao cair",
		-- 10/12/2026 (pedido do usuário): −30% e arredondado de 5 em 5 (era 30/60/120%); o dos inimigos é a bênção
		-- "Mártir explosivo" (DungeonConfig.Blessings), sempre metade do Comum
		Values = { Common = 0.2, Rare = 0.4, Legendary = 0.85 },
	},
	{
		Id = "Regen",
		Name = "Regeneração",
		Emoji = "🌿",
		Target = "Team",
		Kind = "Effect",
		Effect = "HealPerTurn",
		Field = "Percent",
		Text = "Cura no início do seu turno",
		Values = { Common = 0.04, Rare = 0.08, Legendary = 0.16 }, -- 10/12/2026 (pedido do usuário: × 2; era 2/4/8%)
		Cap = 0.35, -- 10/12/2026 (pedido do usuário): teto 35% (era 20%); chegou, não aparece mais
	},
	{
		Id = "Luck",
		Name = "Sorte de vantagens",
		Emoji = "🍀",
		Target = "Run",
		Kind = "Luck",
		Text = "Chance de cartas melhores",
		Values = { Common = 0.5, Rare = 1, Legendary = 2 }, -- 10/12/2026 (pedido do usuário: × 2; era 25/50/100%)
	},
	{
		Id = "FullHeal",
		Name = "Fonte sagrada",
		Emoji = "⛲",
		Target = "Run",
		Kind = "FullHeal",
		Text = "Cura agora quem está de pé",
		Values = { Common = 0.6 }, -- 10/12/2026 (pedido do usuário): só Comum, 60% (era Comum 30% e Rara 75%)
	},
	-- Só rara (10/12/2026, pedido do usuário): +1 carta na escolha das vantagens; no máximo 2 (Cap, o texto não diz)
	{
		Id = "ExtraCard",
		Name = "Mais opções",
		Emoji = "🃏",
		Target = "Run",
		Kind = "Cards",
		Text = "Cartas para escolher",
		Values = { Rare = 1 },
		Cap = 2,
	},

	-- Tanque (frente)
	{
		Id = "TankHp",
		Name = "Muralha",
		Emoji = "🧱",
		Target = "Tank",
		Kind = "Stat",
		Stat = "Hp",
		Text = "Vida máxima",
		Values = { Common = 0.24, Rare = 0.5, Legendary = 1 }, -- 10/12/2026 (pedido do usuário: × 2; era 12/25/50%)
	},
	{
		Id = "TankArmor",
		Name = "Casco duro",
		Emoji = "🐢",
		Target = "Tank",
		Kind = "Effect",
		Effect = "DamageReduction",
		Field = "Percent",
		Extra = { Chance = 1 },
		Text = "Redução de dano",
		Values = { Common = 0.08, Rare = 0.18, Legendary = 0.3 }, -- 12/12/2026 (pedido do usuário; era 12/24/44%), -- 10/12/2026 (pedido do usuário: × 2; era 6/12/22%); sem teto próprio, vale o do jogo
	},
	{
		Id = "TankThorns",
		Name = "Ouriço",
		Emoji = "🦔",
		Target = "Tank",
		Kind = "Effect",
		Effect = "Reflect",
		Field = "Percent",
		Text = "Espinhos",
		Values = { Common = 0.16, Rare = 0.32, Legendary = 0.64 }, -- 10/12/2026: × 2 (era 12/25/50%); 12/12/2026 (pedido do usuário): era 24/50/100%
	},
	{
		Id = "TankShield",
		Name = "Bastião",
		Emoji = "🏰",
		Target = "Tank",
		Kind = "Effect",
		Effect = "Shield",
		Field = "Percent",
		Text = "Escudo no começo da luta",
		Values = { Common = 0.12, Rare = 0.24, Legendary = 0.48 }, -- 10/12/2026 (pedido do usuário: × 2; era 6/12/24%)
	},
	-- Só lendária (10/12/2026, pedido do usuário): o Tanque não pode ser envenenado (efeito PoisonImmune no
	-- BattleEngine); sem número, sai uma vez só (Cap)
	{
		Id = "TankPoisonImmune",
		Name = "Antídoto",
		Emoji = "🧪",
		Target = "Tank",
		Kind = "Effect",
		Effect = "PoisonImmune",
		Field = "Chance",
		Flag = true,
		Text = "Imune a veneno",
		Values = { Legendary = 1 },
		Cap = 1,
	},
	-- Só lendária (16/12/2026, pedido do usuário; no lugar da Inabalável, o teto de 20% da Vida por golpe): já
	-- começa ligada e volta Every turnos gerais depois de gasta; o próximo ataque que ele levar tem o dano FINAL cortado
	-- em Percent (MetalSkin no BattleEngine; corpo de metal na tela enquanto está pronta, Client/UI/MetalSkinFx); sai uma
	-- vez só (Cap)
	{
		Id = "TankMetalSkin",
		Name = "Pele de metal",
		Emoji = "🦾",
		Target = "Tank",
		Kind = "Effect",
		Effect = "MetalSkin",
		Field = "Percent",
		Extra = { Every = 3 },
		Flag = true,
		Text = "Começa a luta ativa: o próximo ataque que você tomar causa 90% menos dano. Volta depois de 3 turnos",
		Values = { Legendary = 0.9 },
		Cap = 0.9,
	},
	-- 11/12/2026 (pedido do usuário): quem bate no Tanque com ataque básico tem Chance de ficar congelado Turns turnos
	-- (efeito Trap do BattleEngine, atordoado; Ice = bloco de gelo com vapor na tela, Client/UI/IceBlock)
	{
		Id = "TankFreeze",
		Name = "Congelamento",
		Emoji = "🧊",
		Target = "Tank",
		Kind = "Effect",
		Effect = "Trap",
		Field = "Chance",
		Extra = { Turns = 3, Ice = true, Name = "Congelamento" },
		Text = "Chance de congelar por 3 turnos quem te ataca com ataque básico",
		Footnote = "Inimigos congelados têm suas melhorias desligadas",
		Values = { Legendary = 0.4 }, -- 11/12/2026 (pedido do usuário): 40% (era 25%)
		Cap = 0.4,
	},
	-- 10/12/2026 (pedido do usuário): o ataque básico do Tanque tira mais Percent da Vida MÁXIMA dele (OwnHpHit no
	-- BattleEngine.rollDamage; passa pela redução de dano como o resto do golpe, sem crítico). Soma sem teto
	{
		Id = "TankHeavyHands",
		Name = "Mãos pesadas",
		Emoji = "👊",
		Target = "Tank",
		Kind = "Effect",
		Effect = "OwnHpHit",
		Field = "Percent",
		Text = "Ataque básico causa dano extra da sua Vida máxima",
		Values = { Common = 0.04, Rare = 0.08, Legendary = 0.16 },
	},
	-- Só lendária (10/12/2026, pedido do usuário): o Lutador que ia cair fica de pé, rouba o próximo turno e dá Hits
	-- golpes seguidos; depois cai (LastStand no BattleEngine). Venceu nesse meio tempo = fica de pé com 1 de Vida
	{
		Id = "FighterBerserk",
		Name = "Fúria berserk",
		Emoji = "😡",
		Target = "Fighter",
		Kind = "Effect",
		Effect = "LastStand",
		Field = "Hits",
		Extra = { Name = "Fúria berserk" },
		Flag = true,
		Text = "Ao ser abatido, se recusará a morrer e atacará 4x seguidas; se a luta terminar nesse período, sobrevive",
		Values = { Legendary = 4 }, -- 10/12/2026 (pedido do usuário; eram 3 golpes)
		Cap = 4,
	},
	-- Só lendária (14/12/2026, pedido do usuário): o Lutador perde a habilidade (nem usa nem carrega; sem as bolinhas
	-- de carga) e o multiplicador de Vida, Ataque e Velocidade de todas as cartas (de antes e de depois) × (1 + Value)
	-- (DungeonRules.unitBonuses): 1000 +20% = 1200 → 2040 com +70%; outra +20% = 1400 → 2380.
	-- 14/12/2026 (pedido do usuário): 70% (era 40%) e sai de novo sem teto; cada cópia depois da primeira soma Again
	-- (+30%) no mesmo bônus (DungeonRules.cardValue): 1 = +70%, 2 = +100%, 3 = +130%
	{
		Id = "FighterStoneAge",
		Name = "Idade da pedra",
		Emoji = "🗿",
		Target = "Fighter",
		Kind = "StoneAge",
		Note = "Perde a habilidade",
		Text = "Vida, Ataque e Velocidade",
		Values = { Legendary = 0.7 },
		Again = 0.3,
	},
	-- Só lendária (14/12/2026, pedido do usuário): cada golpe final do Assassino (qualquer dano: golpe, queimadura,
	-- veneno, explosão...) = +1 acúmulo: Percent de Velocidade por acúmulo POR CIMA de tudo (BattleEngine speedOf) e
	-- o modelo Scale vezes menor na tela, até MinScale do tamanho do começo da luta (só visual; stats de tamanho não mudam). Acúmulos ficam na descida
	-- (Cards.ShrinkStacks); caiu de verdade = perde todos (era metade; reviveu na luta = não perde; DungeonRules.shrinkAfterFight).
	-- 14/12/2026 (pedido do usuário): +DodgePerStack de esquiva por acúmulo, a esquiva total (todas as fontes) até DodgeCap
	-- (o mesmo teto do Passo fantasma). 14/12/2026 (pedido do usuário): Velocidade 5% por acúmulo, -AtkPerStack do Ataque
	-- (dano) por acúmulo (attackOf) e no máximo MaxStacks acúmulos, fixo. Depois (mesmo dia): esquiva 2%, dano -2% e caiu
	-- de verdade = perde TODOS (DungeonRules.shrinkAfterFight)
	{
		Id = "AssassinShrink",
		Name = "Máquina de encolhimento",
		Emoji = "🔬",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Shrink",
		Field = "Percent",
		Extra = {
			Name = "Máquina de encolhimento",
			Scale = 0.95,
			MinScale = 0.05,
			DodgePerStack = 0.02,
			DodgeCap = 0.6,
			AtkPerStack = 0.02,
			MaxStacks = 20,
		},
		Flag = true,
		Stacks = "ShrinkStacks", -- acúmulos guardados em Cards[Stacks] (mochila mostra "xN")
		-- Text = a linha da mochila; Details = o texto da carta, em partes (15/12/2026, texto do usuário): Good em verde,
		-- Bad em vermelho
		Text = "Cada golpe final dá um acúmulo: +5% de velocidade total, +2% de esquiva e -2% de dano",
		Details = {
			Intro = "Ao dar o golpe final em um brainrot você ganhará um acúmulo.",
			Title = "Cada acúmulo te dará:",
			Good = { "+5% de velocidade total", "+2% de esquiva" },
			Bad = { "-2% de dano" },
		},
		Values = { Legendary = 0.05 },
		Cap = 0.05,
	},
	-- Só rara (10/12/2026, pedido do usuário): o Assassino esquiva de tudo até acabar o 5º turno GLOBAL (OpeningDodge;
	-- 17/12/2026, pedido do usuário: era o 3º turno dele, e brainrot lento esquivava por muito tempo)
	{
		Id = "AssassinShadow",
		Name = "Assassino das sombras",
		Emoji = "🌑",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "OpeningDodge",
		Field = "Turns",
		Extra = { Name = "Assassino das sombras" },
		Flag = true,
		Text = "100% de esquiva nos 5 primeiros turnos globais",
		Values = { Rare = 5 },
		Cap = 5,
	},

	-- Lutador (meio)
	{
		Id = "FighterAtk",
		Name = "Fúria",
		Emoji = "🔥",
		Target = "Fighter",
		Kind = "Stat",
		Stat = "Atk",
		Text = "Ataque",
		-- 11/12/2026 (pedido do usuário): os números da Lâmina afiada do Assassino (apagada); era 20/40/80%
		Values = { Common = 0.24, Rare = 0.5, Legendary = 1 },
	},
	{
		Id = "FighterSplash",
		Name = "Golpe largo",
		Emoji = "🌊",
		Target = "Fighter",
		Kind = "Effect",
		Effect = "Splash",
		Field = "Percent",
		Text = "Dano que espalha nos outros inimigos",
		Values = { Common = 0.25, Rare = 0.5, Legendary = 1 }, -- 10/12/2026 (pedido do usuário; era 30/60/120%)
		Cap = 1,
		-- Soma com o Raio em cadeia no Lutador: os dois juntos chegando em 100% = esta não sai mais (o Raio continua
		-- saindo, para os outros); o Lutador nunca passa de 100% (EffectCaps)
		CombinedWith = "Splash",
	},
	-- 11/12/2026 (pedido do usuário): todo golpe do Lutador (ataque e habilidade) põe Stacks acúmulos de queimadura;
	-- cada acúmulo tira 8% do Ataque dele a cada turno de QUALQUER um do queimado, até o fim da luta (Scorch no BattleEngine). Só rara;
	-- cada carta pega soma +1 acúmulo por golpe
	{
		Id = "FighterScorch",
		Name = "Brasa viva",
		Emoji = "🔥",
		Target = "Fighter",
		Kind = "Effect",
		Effect = "Scorch",
		Field = "Stacks",
		Extra = { Percent = 0.08 }, -- 11/12/2026: volta a 8%, mas bate a cada turno de qualquer um
		Count = true, -- número inteiro na carta ("0 >> 1")
		Text = "Acúmulos de queimadura por dano (8% do Ataque por acúmulo, a cada turno global)",
		Values = { Rare = 1 },
	},
	{
		Id = "FighterLifesteal",
		Name = "Sede de sangue",
		Emoji = "🍷",
		Target = "Fighter",
		Kind = "Effect",
		Effect = "Lifesteal",
		Field = "Percent",
		Text = "Roubo de vida",
		Values = { Common = 0.16, Rare = 0.32, Legendary = 0.6 }, -- 10/12/2026 (pedido do usuário: × 2; era 8/16/30%)
	},
	-- Só lendária (14/12/2026, pedido do usuário): roubo de vida que dá escudo em vez de Vida (ShieldSteal no
	-- BattleEngine.stealLife: só dano de ataque básico e habilidade, 14/12/2026). Soma sem teto
	{
		Id = "FighterShieldSteal",
		Name = "Escudo de sangue",
		Emoji = "🛡️",
		Target = "Fighter",
		Kind = "Effect",
		Effect = "ShieldSteal",
		Field = "Percent",
		Text = "Dano de ataques básicos e habilidades vira escudo",
		Values = { Legendary = 0.05 },
	},
	{
		Id = "FighterHp",
		Name = "Couro de batalha",
		Emoji = "💪",
		Target = "Fighter",
		Kind = "Stat",
		Stat = "Hp",
		Text = "Vida máxima",
		Values = { Common = 0.2, Rare = 0.4, Legendary = 0.8 }, -- 10/12/2026 (pedido do usuário: × 2; era 10/20/40%)
	},

	-- Assassino (trás)
	-- 11/12/2026 (pedido do usuário; no lugar da Lâmina afiada): o Assassino age antes de todos no 1º turno e o golpe
	-- (ataque ou habilidade) desse turno causa Percent a mais; soma sem teto (efeito Ambush do BattleEngine)
	{
		Id = "AssassinAmbush",
		Name = "Golpe sorrateiro",
		Emoji = "🐍", -- era 🥷 (a fonte do Roblox não tem; 11/12/2026)
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Ambush",
		Field = "Percent",
		Text = "Sempre atacará primeiro, causando dano extra",
		Values = { Rare = 0.4 },
	},
	{
		Id = "AssassinCrit",
		Name = "Golpe mortal",
		Emoji = "🎯",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Crit",
		Field = "Chance",
		Text = "Crítico",
		Values = { Common = 0.2, Rare = 0.4, Legendary = 0.7 }, -- 10/12/2026 (pedido do usuário: × 2; era 10/20/35%)
		-- sem teto desde 10/12/2026 (pedido do usuário; era 90%)
	},
	{
		Id = "AssassinSpd",
		Name = "Sombra veloz",
		Emoji = "🌑",
		Target = "Assassin",
		Kind = "Stat",
		Stat = "Spd",
		Text = "Velocidade",
		Values = { Common = 0.2, Rare = 0.4, Legendary = 0.8 }, -- 10/12/2026 (pedido do usuário: × 2; era 10/20/40%)
	},
	{
		Id = "AssassinDodge",
		Name = "Passo fantasma",
		Emoji = "👻",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Dodge",
		Field = "Chance",
		Text = "Esquiva",
		Values = { Common = 0.11, Rare = 0.23, Legendary = 0.38 }, -- 10/12/2026 (pedido do usuário: × 1,5; era 7/15/25%)
		Cap = 0.6, -- chegou nos 60%, a carta não sai mais (DungeonRules `available`)
	},
	{
		Id = "AssassinExecute",
		Name = "Execução",
		Emoji = "💀",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Execute",
		Field = "Bonus",
		Text = "Dano em quem tem menos de 35% de Vida",
		Values = { Common = 0.4, Rare = 0.8, Legendary = 1.6 }, -- 10/12/2026 (pedido do usuário)
	},
	-- 11/12/2026 (pedido do usuário): penetração do Assassino (efeito Pierce, o mesmo das Chamas de Goes; soma com elas,
	-- até 100%). Só rara: tira 50% da redução de dano do alvo. Só lendária: todo o dano dele passa direto pelo escudo
	{
		Id = "AssassinPierce",
		Name = "Lâmina perfurante",
		Emoji = "🔪",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Pierce",
		Field = "ReductionPierce",
		Flag = true,
		Text = "Ignora 50% da redução de dano do inimigo",
		Values = { Rare = 0.5 },
		Cap = 0.5,
	},
	{
		Id = "AssassinShieldPierce",
		Name = "Golpe fantasma",
		Emoji = "👻",
		Target = "Assassin",
		Kind = "Effect",
		Effect = "Pierce",
		Field = "ShieldPierce",
		Flag = true,
		Text = "Seus danos atravessam todo o escudo",
		Values = { Legendary = 1 },
		Cap = 1,
	},

	-- Com alguém caído, ReviveChance das cartas Raras (ReviveRarity) = Renascer (levanta o caído); sem ninguém caído é
	-- uma Rara qualquer, a "Segunda chance": o próximo que cair nesta masmorra levanta com RevivePercent da Vida
	-- (até SecondChanceMax guardadas). Carta toda Rara desde 11/12/2026 (pedido do usuário; só a Ressurreição dos
	-- inimigos é Lendária)
	{
		Id = "Revive",
		Name = "Renascer",
		Emoji = "👼",
		Target = "Run",
		Kind = "Revive",
		Text = "Revive um aliado caído",
		Values = { Rare = 1 },
	},
	-- Só lendária (11/12/2026, pedido do usuário): o Espantalho (DungeonConfig.Scarecrow) fica na frente do Tanque em
	-- todas as lutas seguintes desta masmorra. Nasce novo a cada luta, nunca joga e não ganha nada das outras cartas
	{
		Id = "Scarecrow",
		Name = "Espantalho",
		Emoji = "🎃",
		Target = "Run",
		Kind = "Dummy",
		Flag = true,
		Text = "Um boneco de treino com muita Vida e escudo fica na frente do seu Tanque em todas as lutas",
		Values = { Legendary = 1 },
		Cap = 1,
	},

	-- Prismáticas (11/12/2026, pedido do usuário) ----------------------------------------------------------------------
	-- Escolha dupla: da PRÓXIMA escolha em diante (12/12/2026; antes já valia na escolha em que foi pega) dá para pegar 2 cartas em toda escolha de vantagem
	-- (DungeonConfig.pickCount). Única: sai uma vez só (Cap)
	{
		Id = "DoublePick",
		Name = "Escolha dupla",
		Emoji = "✌️",
		Target = "Run",
		Kind = "Picks",
		Flag = true,
		Text = "Pegue 2 cartas em toda escolha de vantagem",
		Values = { Prismatic = 1 },
		Cap = 1,
	},
}

-- Boneco de treino da carta Espantalho (11/12/2026, pedido do usuário): BattleEngine options.Dummy ("A0", na frente da
-- fila). Speed 0 = nunca é a vez dele; nada das cartas, da árvore de skills nem dos aliados vale nele. Modelo do usuário
-- (Config/BlockModels/Scarecrow); Yaw = graus a mais virando ele para a câmera na luta (BattleController layoutSide)
DungeonConfig.Scarecrow = {
	Species = "Scarecrow",
	Name = "Espantalho",
	-- Vida e escudo por dificuldade (Fácil, Médio, Difícil; 11/12/2026, pedido do usuário)
	Stats = {
		{ Hp = 2500, Shield = 1000 },
		{ Hp = 5000, Shield = 2500 },
		{ Hp = 10000, Shield = 5000 },
	},
	Scale = 2, -- dobro do modelo (11/12/2026, pedido do usuário)
	Yaw = -35, -- 20° para o inimigo (a fila vira 55°): os braços abertos aparecem
	-- Lugar na tela (BattleController layoutSide): Spacing = studs entre ele e o Tanque (a fila normal usa 5,5 + 1,5);
	-- a folga que ele ocupa vai EnemyShare para os inimigos recuarem para a direita e o resto para o seu time recuar
	-- para a esquerda (11/12/2026, pedido do usuário: só os inimigos andando ficava muito para a direita)
	Spacing = 4.5,
	EnemyShare = 0.5, -- 0,7 encostava os inimigos na parede da direita (11/12/2026)
}

DungeonConfig.ExecuteThreshold = 0.35 -- carta Execução: abaixo disto da Vida máxima (10/12/2026; era 25%)

-- Último golpe no chefe (Client/UI/DungeonBattle.bossFinish): câmera lenta de Seconds, o corpo tomba devagar e a câmera
-- chega perto (Zoom = fração do caminho até ele). Acabou a câmera lenta: o prêmio sai do corpo voando para o baú
-- (Client/UI/DungeonChest; 10/12/2026, no lugar das moedas que explodiam e caíam no chão)
DungeonConfig.BossFinish = {
	Seconds = 1.1,
	Zoom = 0.3,
	FlashColor = Color3.fromRGB(255, 240, 200),
	-- Som do golpe final (10/12/2026, pedido do usuário; no lugar da explosão)
	Sound = { Id = "rbxassetid://118315466257318", Volume = 0.6 },
}

-- Luz na tela enquanto a luta é na masmorra (como a mina; o resto volta ao sair)
DungeonConfig.Lighting = {
	Ambient = Color3.fromRGB(150, 130, 170),
	OutdoorAmbient = Color3.fromRGB(120, 105, 140),
	Brightness = 0.6,
	-- 12/12/2026 (pedido do usuário): sala inteira 15% mais escura = log2(0,85) ≈ −0,23 na exposição (era 0,3)
	ExposureCompensation = 0.07,
}

DungeonConfig.MaxDistance = 24 -- do portal (studs) para começar
DungeonConfig.PromptDistance = 12

-- Prêmios (10/12/2026, pedido do usuário) --------------------------------------------------------------------------

-- Baú da masmorra (o "saque que você leva para casa"): cada Guardião vencido enche o baú da masmorra com diamantes e
-- moedas (voam do corpo dele para o baú). Depois de cada Guardião: ABRIR (gasta 1 chave, leva tudo e a masmorra acaba)
-- ou CONTINUAR (o baú segue enchendo). Caiu ou saiu no meio: o baú não aberto fica para trás (10/12/2026; era metade).
-- Prêmio do N-ésimo Guardião = Base da dificuldade × Growth^(N − 1): quanto mais fundo, mais (exponencial), e FIXO: não
-- olha o Cofre nem o multiplicador de moedas (pedido do usuário)
DungeonConfig.Chest = {
	Image = "rbxassetid://97563688782997", -- baú do usuário (assets/ui/dungeon/Bau.png)
	Growth = 1.25, -- 10/12/2026 (pedido do usuário; era 1,5)
	-- Crescimento só dos 💎 por dificuldade (sem linha = Growth). Difícil 16/12/2026 (pedido do usuário): o
	-- teto de 20K 💎 chega no Guardião da sala 90 (1,25 = sala 80; de 14 a 16/12 era 1,1721 = sala 100)
	DiamondGrowth = { Hard = 1.2038 } :: { [string]: number },
	-- Moedas: o Guardião põe base × crescimento × o multiplicador de moedas do jogador (11/12/2026, pedido do usuário:
	-- base −45%, eram 100K/300K/1M, e o multiplicador passou a valer); o baú mostra e o teto (Cap) conta já multiplicado
	Base = {
		Easy = { Diamonds = 30, Coins = 55000 },
		Medium = { Diamonds = 60, Coins = 165000 },
		Hard = { Diamonds = 150, Coins = 1100000 }, -- 11/12/2026 (pedido do usuário): moedas o dobro (eram 550K) -- 11/12/2026 (pedido do usuário): 💎 era 120
	},
	-- Teto do baú por dificuldade (10/12/2026, pedido do usuário): time forte demais no Fácil não pode render mais que o
	-- Difícil. Chegou no teto = aquele prêmio para de crescer ("MÁX" no baú). Difícil desde 10/12/2026 (pedido do
	-- usuário: nenhum baú dá mais que 20K 💎 e 2B 💰)
	Cap = {
		Easy = { Diamonds = 2500, Coins = 25000000 },
		Medium = { Diamonds = 5000, Coins = 50000000 },
		Hard = { Diamonds = 20000, Coins = 2000000000 }, -- 10/12/2026: 20K 💎 (era 50K)
	},
}

-- Chaves do baú: +PerRefill a cada RefillSeconds (conta fora do jogo), até Max guardadas. Conta nova começa cheia
DungeonConfig.Keys = {
	Image = "rbxassetid://72219295331840", -- chave do usuário (assets/ui/dungeon/Chave.png)
	Max = 6,
	PerRefill = 2,
	RefillSeconds = 3 * 60 * 60,
}

-- Estilhaços verdes (moeda da masmorra): todo Guardião vencido dá na hora, sem chave. N-ésimo Guardião = Base da
-- dificuldade × Growth^(N − 1) (GrowthBy da dificuldade, se tiver), arredondado. Gastos na loja do portal (Shop)
DungeonConfig.Shards = {
	Image = "rbxassetid://101418582242779", -- estilhaço do usuário (assets/ui/dungeon/Estilhaco.png)
	Name = "Estilhaços",
	Color = Color3.fromRGB(90, 235, 80),
	Growth = 1.25,
	-- 12/12/2026 (pedido do usuário): o teto da descida (Cap) só chega no Guardião da sala 80 (era 2/5/10; antes 4/8/16)
	-- GrowthBy = crescimento próprio de uma dificuldade (sem linha = Growth). 16/12/2026 (pedido do usuário): o Difícil
	-- voltou aos 1000 no Guardião da sala 80 (de 14 a 16/12 era 1,1755 = sala 100)
	GrowthBy = {} :: { [string]: number },
	Base = { Easy = 1.1, Medium = 2.2, Hard = 7.25 },
	-- Teto por descida (10/12/2026, pedido do usuário, como o do baú): passou = os Guardiões seguintes dão só o After.
	-- 10/12/2026: o Difícil também tem (era Fácil 70, Médio 140, Difícil sem)
	Cap = { Easy = 150, Medium = 300, Hard = 1000 },
	-- Depois do teto (14/12/2026, pedido do usuário): Guardião de sala acima de Room dá Shards fixos, sem teto.
	-- Room = a sala do teto (16/12/2026: 80; era 100). Fácil e Médio também desde 16/12/2026 (pedido do usuário)
	After = {
		Easy = { Room = 80, Shards = 8 },
		Medium = { Room = 80, Shards = 20 },
		Hard = { Room = 80, Shards = 50 },
	},
}

-- Loja da masmorra (painel à direita da janela do portal, tudo à mostra, sem rolar): item da ShopConfig → preço em
-- estilhaços. Sem estoque e sem limite. Vai para a mochila (aba Itens)
DungeonConfig.Shop = {
	{ Item = "BaitBox", Price = 150 }, -- 10/12/2026 (pedido do usuário): era 90
	{ Item = "RareCandy", Price = 400 },
	{ Item = "GiantMushroom", Price = 900 },
	{ Item = "MutationDust", Price = 1200 },
	{ Item = "GoldenSpray", Price = 3000 }, -- 11/12/2026 (pedido do usuário): era 2000
	{ Item = "RainbowSpray", Price = 7000 }, -- 11/12/2026 (pedido do usuário): era 5000
}

-- Animação do prêmio na tela (Client/UI/DungeonChest). Px na referência 1280x720 (crescem com a tela)
DungeonConfig.ChestFx = {
	IconSize = 96, -- o baú no alto da tela enquanto enche
	PromptSize = 230, -- o baú no meio da tela na pergunta
	Diamonds = 10, -- 💎 voando para o baú
	Coins = 10, -- moedas 3D voando para o baú
	Shards = 8, -- estilhaços voando para o contador deles
	Burst = { 260, 520 }, -- px/s da saída (para os lados e para cima)
	BurstTime = { 0.25, 0.4 }, -- s soltas antes de ir para o alvo
	FlyTime = { 0.45, 0.65 }, -- s até chegar
	Spread = 0.5, -- s entre a 1ª e a última peça sair
	ShardHold = 1, -- s que o contador de estilhaços fica depois da última chegar
	HitSound = { Id = "rbxassetid://71333979410024", Volume = 0.12 }, -- cada peça que entra (o das moedas do Cofre)
	OpenSound = { Id = "rbxassetid://119804136935260", Volume = 0.5 }, -- abriu o baú (o da vitória)
}

-- Atalhos ------------------------------------------------------------------------------------------------------------

-- Tamanho (%) dos inimigos de uma sala (EnemySize)
function DungeonConfig.enemySize(room: number): number
	local size = DungeonConfig.EnemySize
	local t = math.clamp((room - 1) / math.max(size.ToRoom - 1, 1), 0, 1)
	return math.floor(size.From + (size.To - size.From) * t + 0.5)
end

local cardById: { [string]: any } = {}
for _, card in DungeonConfig.Cards do
	cardById[card.Id] = card
end
local rarityById: { [string]: any } = {}
for _, rarity in DungeonConfig.CardRarities do
	rarityById[rarity.Id] = rarity
end
local roleIndex: { [string]: number } = {}
for index, role in DungeonConfig.Roles do
	roleIndex[role.Id] = index
end

function DungeonConfig.card(id: string): any
	return cardById[id]
end

function DungeonConfig.cardRarity(id: string): any
	return rarityById[id]
end

-- Posição (1 = frente) da função ("Tank", "Fighter", "Assassin")
function DungeonConfig.roleIndex(id: string): number?
	return roleIndex[id]
end

function DungeonConfig.isBossRoom(room: number): boolean
	return room > 0 and room % DungeonConfig.Boss.Every == 0
end

-- Mochilas da tela da luta (10/12/2026, pedido do usuário; Client/UI/DungeonBags): a sua (borda preta) e a dos inimigos
-- (borda vermelha). Vazio = mochila em emoji num quadrado com a borda da cor do lado
DungeonConfig.Bags = { MineImage = "rbxassetid://71257761658982", EnemyImage = "rbxassetid://78132471802292" }

return DungeonConfig
]=]
SOURCES["src/shared/Config/EventConfig.luau"] = [=[
--[[
	EventConfig — os eventos do Coliseu (etapa 9; design em docs/design-etapa-9-arena.md, parte A).

	"Entrou, já está jogando": sem inscrição nem fila. Participa quem está DENTRO do Coliseu.
	Agenda GLOBAL desde 10/11/2026 (pedido do usuário; Shared/Events/EventSchedule): ciclo de 12 min (era 20 até 12/11/2026), igual em todos os
	servidores; Coliseu no minuto 3, evento da ilha no minuto 9, a Máquina de Vendas troca nos minutos 0 e 6. O
	evento de cada ciclo sai do peso em Rotation/IslandRotation, nunca um dos 2 anteriores da mesma lista.

	Prêmios em "segundos de R": R = renda da vitrine por segundo + JunkIncomeEstimate × multiplicador da
	Trituradora. Assim o prêmio vale o mesmo no minuto 10 e na hora 20 (passa pelo multiplicador de moedas).
]]

local EventConfig = {
	-- Agenda global (Shared/Events/EventSchedule). Epoch = 10/11/2026 00:00 UTC (múltiplo do ciclo e das rodadas de
	-- 6 min da Máquina de Vendas, para os minutos 0 e 6 do ciclo serem as trocas dela)
	Schedule = {
		Epoch = 1794268800,
		-- Uma coisa a cada 3 min (12/11/2026, pedido do usuário; era de 5 em 5): ciclo de 12 min, loja/ovos do campo nos
		-- minutos 0 e 6 (ShopConfig.RotationSeconds), Coliseu no 3, ilha no 9
		Cycle = 12 * 60,
		ColiseumAt = 3 * 60, -- começo do evento do Coliseu, contado do começo do ciclo
		IslandAt = 9 * 60, -- começo do evento da ilha (Bombardiro: a hora em que ele aparece no céu)
		NoRepeat = 2, -- o evento não pode ser nenhum destes últimos da mesma lista
		Seed = 20261110,
	},
	-- Peso de cada evento do Coliseu no sorteio do ciclo (o Ovo Cósmico sai o dobro)
	Rotation = { CosmicEgg = 2, Pinata = 1, KingOfTheRing = 1, PatapimBoss = 1, Ufo = 1, ArenaBattle = 1 },
	-- Eventos da ilha (fora do Coliseu): "Airdrop" = Bombardiro (AirdropService); os outros rodam pelo EventService
	-- (14/11/2026: entrou a Caça aos Ovos; 15/11/2026: o Balão)
	-- 23/11/2026: entrou o Hexágono
	-- 06/12/2026: entrou o Chão é Lava
	IslandRotation = { Airdrop = 1, GoldenFrigo = 1, EggHunt = 1, Balloon = 1, Volcano = 1, Hexagon = 1, LavaFloor = 1 },

	AnnounceBefore = 60, -- faixa no topo de todas as telas
	ToastBefore = 30, -- aviso para quem está fora do Coliseu
	CountdownBefore = 10, -- contagem 10…1 e param de cair tralhas
	-- Eventos da ilha (Bombardiro, Frigo Dourado; 12/11/2026, pedido do usuário): faltando tanto para começar, os
	-- brainrots que seguem os jogadores somem para todo mundo e só voltam quando o evento acaba. Atributo
	-- "IslandTeamsHidden" no Workspace (AirdropService/EventService) → Client/FollowController
	IslandHideTeamsBefore = 10,
	CountdownRadius = 150, -- contagem grande na tela de quem está até aqui do centro (13/11/2026: era 120; Coliseu 50% maior)
	ResultsTime = 8, -- quanto tempo o telão mostra o vencedor

	-- R = vitrine + isto (renda das tralhas estimada, moedas por segundo)
	JunkIncomeEstimate = 13,
	-- Parte do Cofre pelo nível (21/11/2026, pedido do usuário): o VaultShare dos eventos que usam Reward.vaultByLevel é o
	-- do brainrot mais alto no nível 200; no nível 1 vale esta fração dele (metade), em linha reta no meio
	VaultLevelOne = 0.5,
	-- Quem "participou" (ganha a consolação): tempo dentro do Coliseu e passos dados durante o evento
	Participation = { MinSeconds = 30, MinStuds = 30 },
	Tick = 0.1,

	Events = {
		-- Arena (08/11/2026, pedido do usuário; Server/Events/ArenaBattle): 4 jogadores, 3 brainrots cada, cada um por si.
		-- Fases, tempos e regras da luta em Config/ArenaBattleConfig
		ArenaBattle = {
			Name = "Arena",
			Title = "ARENA",
			Icon = "⚔️",
			Goal = "Entre num círculo verde e lute!\nQuanto melhor o lugar, mais 💎 e moedas!",
			Brawl = false,
			-- 14/11/2026 (pedido do usuário): o time de quem não está lutando some dentro do Coliseu (a briga não desenha;
			-- o FollowController esconde até a porta, arenaEventHides). Os lutadores são desenhados pelo ArenaBattleController
			HideTeams = true,
			KeepWhenDrawn = true,
		},
		Pinata = {
			Name = "Piñata Absurda",
			Title = "PIÑATA ABSURDA",
			Icon = "🎊", -- 25/11/2026: era 🪅, que não existe na fonte de emoji do Roblox
			Goal = "Seus brainrots batem na piñata!\nA cada 20K de dano: 💎 e moedas!", -- 14/11/2026: mais direto
			Brawl = false,
			Duration = 45, -- 16/11/2026 (pedido do usuário): era 75
			-- Veneno na piñata (07/12/2026, pedido do usuário; Pa Pa Pim Pa Pa Pum, efeito Poison com OnHit): cada golpe
			-- dele soma um acúmulo (até o MaxStacks do efeito) e a cada Every s o burro leva AtkShare do Ataque dele por
			-- acúmulo como dano verdadeiro (sem a redução do burro)
			Poison = { AtkShare = 0.4, Every = 2.5 }, -- AtkShare 0.4 desde 08/12/2026 (era 0.2)
			-- um marco a cada tanto de dano do servidor (soma do dano de cada golpe, 80% a 100% do Ataque); 12/11/2026
			-- (pedido do usuário): era 76.500
			GoalDamage = 20000,
			VaultShare = 0.5, -- do total do Cofre, a cada GoalDamage do PRÓPRIO jogador, pago no fim (13/11/2026: era 75%; antes 15%)
			DamageReduction = 0.3, -- 16/11/2026 (pedido do usuário): 30% a menos em todo golpe; Chamas de Goes furam
			DiamondsPerGoal = 40, -- e mais estes diamantes por marco (12/11/2026, pedido do usuário; 28/11/2026: era 50)
			HitRange = 7,
			HudEvery = 0.25,
			-- Roda em volta da piñata (26/11/2026, pedido do usuário): Count lugares num círculo de Radius studs; cada dono
			-- fica com PerOwner lugares vizinhos (um por brainrot do time) e só bate parado no lugar dele (BrawlService)
			Spots = { Count = 24, PerOwner = 3, Radius = 10 },
			-- Piñata pendurada (26/11/2026, pedido do usuário; modelo de blocos tools/modelgen/pinata.py, desenhada no
			-- Client/Controllers/PinataController): cascos Height studs acima do chão, corda de RopeLength que some no ar
			-- (um pedaço por número de RopeFade, de baixo para cima: transparência de cada um)
			Hang = {
				Height = 3,
				NumberHeight = 0.45, -- números de dano nesta fração da altura do burro (acima dos cascos)
				RopeLength = 40,
				RopeWidth = 0.35,
				RopeColor = Color3.fromRGB(201, 162, 107),
				RopeFade = { 0, 0, 0, 0, 0.3, 0.55, 0.75, 0.9 },
				SpinSeconds = 26, -- uma volta inteira na corda, parada (0 = não gira)
			},
			-- Balanço (só na tela de cada um): a cada marco SEU (GoalDamage; 26/11/2026, pedido do usuário: era a cada 6
			-- golpes), pisca branco e leva um tranco para um lado (o próximo para o outro). Angle = inclinação no nó (graus),
			-- RopeShare = quanto disso a corda inclina, Attack = segundos até o pico (o tranco), depois volta balançando
			-- com Period e some no ritmo Decay
			Swing = {
				Angle = 14,
				RopeShare = 0.15,
				Attack = 0.05,
				Period = 0.75,
				Decay = 3.5,
				Duration = 2,
				FlashSeconds = 0.12,
				-- Som do tranco (26/11/2026, pedido do usuário): só na tela de quem bateu (cada um ouve o seu), 3D no burro.
				-- Tom sorteado a cada toque entre PitchMin e PitchMax (0,6–1,25 = de 40% mais grave a 25% mais fino;
				-- 26/11/2026, pedido do usuário: era 50% a 5% mais grave); não muito alto, mas ouve de longe
				Sound = {
					Id = "rbxassetid://119803404503059",
					Volume = 0.216, -- 26/11/2026 (pedido do usuário): 20% mais baixo (era 0,27; antes 0,45)
					MinDistance = 40,
					MaxDistance = 400,
					PitchMin = 0.6,
					PitchMax = 1.25,
				},
			},
			-- Moedas e diamantes que caem do burro a cada marco SEU, junto com o tranco (26/11/2026, pedido do usuário;
			-- Client/UI/PinataLootFx, só na sua tela): moedas 3D (a moeda do Cofre) e diamantes 💎 de tela (BillboardGui).
			-- Saem para cima e para os lados (Speed para fora, Up para cima), caem com Gravity, quicam Bounces vezes
			-- perdendo Bounce da velocidade e somem depois de Linger s no chão (Fade s apagando). Gráficos Baixo = metade
			Loot = {
				Coins = 16,
				Diamonds = 10,
				Speed = { 7, 17 },
				Up = { 22, 34 },
				Gravity = 75,
				Bounce = 0.45, -- fração da velocidade que sobra a cada quique
				Slide = 0.65, -- fração da velocidade para os lados que sobra a cada quique
				Bounces = 2,
				Linger = 0.55,
				Fade = 0.35,
				MaxLife = 3.5,
				CoinDiameter = 1.3,
				DiamondSize = 1.6, -- studs do 💎
				BurstScale = 1.6, -- clarão dourado no burro (VaultCoinFx.burstAt)
				-- Som de coletar o Cofre junto (26/11/2026, pedido do usuário; as camadas do SoundConfig.VaultCollect, 3D no
				-- burro): a camada mais alta toca em Volume, as outras na mesma proporção de antes; tom sorteado entre
				-- PitchMin e PitchMax (20% mais grave a 20% mais agudo), o mesmo para todas as camadas
				CollectSound = { Volume = 0.18, PitchMin = 0.8, PitchMax = 1.2 },
			},
		},
		-- Invasão OVNI (06/11/2026, pedido do usuário; Server/Events/Ufo): nave zanzando e raio que dá talento e diamantes
		Ufo = {
			Name = "Invasão OVNI",
			Title = "INVASÃO OVNI",
			Icon = "🛸",
			Goal = "Aumenta talentos e recupera os diamantes dos brainrots equipados!", -- texto do usuário (14/11/2026)
			Brawl = false,
			-- MinPlayers saiu em 07/11/2026 (pedido do usuário): todo evento acontece com qualquer número de jogadores
			KeepWhenDrawn = true, -- sorteado, acontece mesmo se sair gente depois (pedido do usuário)
			Duration = 75,
			-- Segunda nave (13/11/2026, pedido do usuário): com ExtraShipPlayers ou mais jogadores no servidor quando começa
			ExtraShipPlayers = 5, -- (velho: desde 14/11/2026 vale o ShipsByPlayers)
			-- 14/11/2026 (pedido do usuário): naves pelo número de jogadores no SERVIDOR (do maior para o menor): 3 a partir de
			-- 7, 2 a partir de 3, senão 1. Entrou gente no meio do evento: nascem as que faltam (nunca some nenhuma)
			ShipsByPlayers = { { Players = 7, Ships = 3 }, { Players = 3, Ships = 2 } },
			MaxShips = 3,
			Height = 19, -- altura da nave acima do piso (06/11/2026: +20%; o raio cresce junto)
			Speed = 24.75, -- studs/s zanzando (06/11/2026: era 9; 13/11/2026: era 11, × 1,5 com o Coliseu; 14/11/2026: +50%, era 16,5)
			MaxDistance = 37.5, -- até onde ela vai, do centro do Coliseu (06/11/2026: era 18; 13/11/2026: era 25; o Coliseu tem 45)
			WanderTime = { 2, 2 }, -- segundos zanzando antes de parar (14/11/2026, pedido do usuário: 2 s; era 3 a 6)
			BeamTime = 5, -- segundos com o raio ligado
			BeamRadius = 5, -- raio do desenho do feixe
			BeamHitScale = 1.2, -- raio de quem ganha = BeamRadius × isto (10/11/2026: +20% só na hitbox, o visual fica igual)
			TalentPerSecond = 4, -- 21/11/2026 (pedido do usuário): era 2. Por segundo, num talento ATUAL sorteado de cada um dos 3 do time (até o teto)
			DiamondsPerSecond = 0.035, -- do DiamondMax de cada um dos 3 do time (06/11/2026: era 5%; 10/11/2026: 10% → 7%; 07/12/2026: metade, 3,5%)
			HudEvery = 0.25,
		},
		PatapimBoss = {
			Name = "Brr Brr Patapim",
			Title = "CHEFÃO: BRR BRR PATAPIM",
			Icon = "🌳",
			Goal = "Bata no chefão com o taco!\nFuja do vermelho e PULE quando ele mandar!",
			Brawl = false,
			-- 07/12/2026 (pedido do usuário): a luta é com o taco, não com os brainrots; os times somem no Coliseu
			HideTeams = true,
			-- MinPlayers saiu em 07/11/2026 (pedido do usuário): todo evento acontece com qualquer número de jogadores
			Duration = 90,
			Species = "BrrBrrPatapim",
			Scale = 2.5,
			ArenaRadius = 36, -- onde os círculos aleatórios caem, em volta do centro (13/11/2026: era 24; Coliseu 50% maior)
			-- Vida tirada do jogador em cada ataque (fixo; o jogador tem 100 + a árvore de skills). 07/12/2026: era 40
			PlayerDamage = 49,
			-- Taco (07/12/2026, pedido do usuário; AirdropConfig.PatapimBat, só pega nele): cada tacada tira uma das
			-- frações da Vida máxima dele em BatDamage, sorteada pelo peso (2% e 3% com 40%, 4% com 20%; era 3% a 4%).
			-- BodyShare = o "corpo" que o taco acerta, um cilindro desta fração da metade da largura do modelo
			BatDamage = {
				{ Share = 0.02, Weight = 40 },
				{ Share = 0.03, Weight = 40 },
				{ Share = 0.04, Weight = 20 },
			},
			BodyShare = 0.6,
			-- Som da tacada nele: o de acertar o taco num jogador (KnockConfig.HitSound) + um dos de bater no coco do
			-- Burbaloni (BattleFxConfig.CocoHitSounds.Ids), sorteado, juntos; 3D, como o do taco
			CocoHitVolume = 1,
			-- Andar (07/12/2026, pedido do usuário): entre os ataques ele anda pela arena a WalkSpeed studs/s, indo para
			-- perto de um jogador sorteado (ou um ponto qualquer), a pelo menos WallMargin da parede; troca de destino ao
			-- chegar ou a cada Retarget s. Para durante os ataques
			WalkSpeed = 18, -- 07/12/2026 (pedido do usuário): +100% (era 9)
			WallMargin = 8,
			Retarget = 3,
			-- Fração da Vida dele que o jogador precisa ter tirado para ganhar o prêmio (07/12/2026: 12%; era 10%)
			EggShare = 0.12,
			Egg = "NatureEgg",
			-- Ovos de cada ganhador, cada um com o seu tamanho (16/12/2026, pedido do usuário): EggCount com EggShare da Vida
			-- tirada; BigEggCount com BigEggShare ou mais
			EggCount = 1,
			BigEggShare = 0.3,
			BigEggCount = 2,
			-- Se ele morrer, quem ganhou o ovo leva também VaultShare do limite do Cofre em moedas (12/11/2026, pedido do
			-- usuário; passa pelo multiplicador, como a Piñata)
			-- 21/11/2026 (pedido do usuário): 200% do Cofre e 200 💎 no nível 200, metade no nível 1 (era 150% fixo, sem 💎)
			VaultShare = 2,
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 100–200)
			DiamondsMin = 200,
			DiamondsMax = 400,
			-- segundos de espera depois de um ataque terminar (05/11/2026: -1 s; 07/11/2026: -0,75 s, pedidos do usuário)
			-- 07/12/2026: ele anda nesse tempo (era 0,25 a 1,75; com 1,5 a 3 dá para andar até alguém)
			-- 07/12/2026 (pedido do usuário): máximo pela metade (era 1,5 a 3)
			AttackGap = { 0.75, 1.5 },
			RepeatChance = 0.25, -- chance de repetir o mesmo ataque
			-- 07/12/2026 (pedido do usuário; nada disso aparece na tela): no máximo MaxRepeat vezes seguidas o mesmo
			-- ataque; cada ataque tem Charges cargas (usar gasta uma) e, sem carga, nem entra no sorteio; depois de RechargeAfter
			-- ataques DIFERENTES (o mesmo repetido conta 1), as cargas dele voltam cheias
			MaxRepeat = 2,
			Charges = 2,
			RechargeAfter = 3,
			-- Telegraph 0,5 s mais rápido nos dois ataques (07/11/2026, pedido do usuário: 1.2 → 0.7 e 1.5 → 1)
			-- 13/11/2026 (pedido do usuário): +1 linha reta a cada PlayersPerExtraLine jogadores batendo nele (brainrots que
			-- acertaram nos últimos HitterWindow s), até MaxLines de uma vez; linhas a pelo menos MinLineAngle graus uma da outra
			-- 14/11/2026 (pedido do usuário): SEMPRE Lines linhas (3), a pelo menos MinLineAngle graus (15) uma da outra,
			-- cada uma mirando um jogador diferente (o mais perto primeiro); faltando jogador, espalhadas em volta. Sem
			-- Lines, volta a regra de 13/11 (1 + 1 a cada PlayersPerExtraLine batendo nele, até MaxLines)
			Slam = {
				Telegraph = 0.7,
				Length = 45, -- 13/11/2026 (pedido do usuário): +50% de alcance (era 30)
				Width = 15, -- 13/11/2026 (pedido do usuário): +25% de largura (era 12)
				Travel = 0.45,
				WaveHeight = 6,
				Lines = 3,
				PlayersPerExtraLine = 3,
				MaxLines = 3,
				HitterWindow = 5,
				MinLineAngle = 15, -- era 40
			},
			-- Telegraph: tempo até o círculo vermelho encher e as raízes saírem (05/11/2026: 2 → 1.5, pedido do usuário).
			-- StompAt: segundo da animação "summon" em que ele pisa; ela toca mais rápido para pisar na hora certa.
			-- RandomCircles: círculos sorteados, fora o de cada jogador (14/11/2026, pedido do usuário: era 5)
			Roots = { Telegraph = 1, StompAt = 2, RandomCircles = 7, Radius = 6, RootSeconds = 3 },
			-- Floresta (14/11/2026, pedido do usuário): o chão INTEIRO fica marcado de vermelho, enchendo do centro até a
			-- borda em Telegraph (50% mais que as Roots), menos SafeZones círculos verdes (efeito de área, como o do Cofre) de
			-- SafeRadius; cheio, espinhos sobem no chão todo e prendem (RootSeconds das Roots) e machucam quem ficou fora
			-- dos verdes. FloorRadius = até onde vai (o apótema do Coliseu); os verdes nascem a até SafeSpread do centro,
			-- a pelo menos SafeGap um do outro; SpikeSpacing = distância entre os espinhos do desenho
			Forest = {
				Telegraph = 1.62, -- 14/11/2026 (pedido do usuário): -10% (era 1,8; antes 1,5)
				-- Espinhos ficam SpikeSeconds no chão e prendem esse mesmo tempo (14/11/2026, pedido do usuário: 1,25 → 1 s;
				-- 07/12/2026, pedido do usuário: +0,4 s)
				SpikeSeconds = 1.4,
				-- Enquanto carrega, a borda do Coliseu (o LED, MapConfig.Octagon.Apothem) vira parede: ninguém entra nem sai
				WallHeight = 40,
				WallThickness = 2,
				StompAt = 2,
				SafeZones = 2,
				SafeRadius = 7,
				SafeSpread = 30,
				SafeGap = 18,
				-- 07/12/2026 (pedido do usuário): o vermelho enche a partir DELE (não do centro), cortado na parede, raio
				-- +50% (era 45, o apótema); os verdes nascem a até SafeSpread dele, sempre inteiros dentro do Coliseu
				FloorRadius = 67.5,
				SpikeSpacing = 5,
			},
			-- Pulo (07/12/2026, pedido do usuário; 4º ataque, EventFx BossJump): como a Floresta (o chão todo enche de
			-- vermelho do centro até a borda, paredes na borda), mas sem círculo verde e com "PULE!" na cabeça dele até
			-- encher. Quem está no ar nessa hora não leva nada; a conferência é na tela de cada um (remote PatapimJumpHit,
			-- aceito até ReportWindow s depois). Pego = dano e preso SpikeSeconds
			-- 07/12/2026 (pedido do usuário): o vermelho enche a partir DELE (não do centro), cortado na parede, e na hora
			-- saem Waves.Count ondas de choque do 3º golpe do Tung (BattleFx.shockwave) com raio Waves.Reach, uma a cada
			-- Waves.Gap s (ficam um pouco longe uma da outra), no lugar dos espinhos
			Jump = {
				Telegraph = 1.62,
				SpikeSeconds = 1,
				StompAt = 2,
				WallHeight = 40,
				WallThickness = 2,
				FloorRadius = 67.5, -- 07/12/2026 (pedido do usuário): até onde o vermelho vai a partir dele (+50% de 45); fora = salvo
				-- 07/12/2026 (pedido do usuário: estava pequena): cada onda anda o vermelho inteiro (FloorRadius) em
				-- TimeScale × os tempos do Tung, com a poeira mais alta e mais pedrinhas (WallHeight/Segments/Rocks/RockHeight
				-- trocam os do BattleFxConfig.Shockwave)
				Waves = {
					Count = 3,
					Gap = 0.1, -- 07/12/2026 (pedido do usuário): era 0,2
					TimeScale = 1.8,
					WallHeight = 4,
					Segments = 48,
					Rocks = 30,
					RockHeight = 4,
					-- 07/12/2026 (pedido do usuário: o clarão durava muito): clarão branco (só na 1ª onda) e anéis em s,
					-- sem o TimeScale (antes 0,16 × 1,8 = 0,29 s e 0,45 × 1,8 = 0,81 s)
					FlashTime = 0.1,
					RingTime = 0.25,
				},
				ReportWindow = 1.5,
				Damage = 99, -- 16/12/2026 (pedido do usuário): dano de quem não pulou (era o PlayerDamage, 40)
				Label = "PULE!",
				LabelColor = Color3.fromRGB(255, 70, 70),
			},
			-- Investida (07/12/2026, pedido do usuário; 5º ataque, PatapimBoss startCharge): levanta as mãos como um gorila
			-- comemorando (animação "roar") por AimSeconds girando para um jogador sorteado do Coliseu, que ganha a borda
			-- vermelha (atributo AimTarget no modelo dele); depois corre nele com a velocidade × SpeedMultiplier até ficar a
			-- StopDistance studs ou passar MaxRunSeconds (não chegou = acaba). Chegou: círculo vermelho de Radius (40% maior
			-- que o do meteoro do Caos, 6) embaixo do jogador, enche em Telegraph s e ele bate as duas mãos no chão
			-- ("hammer"): quem está no círculo leva dano e fica preso SinkSeconds; o modelo dele afunda SinkShare da altura
			-- (só o desenho, atributo PatapimSinkUntil no personagem → Client/Controllers/PatapimController)
			Charge = {
				AimSeconds = 1.2,
				SpeedMultiplier = 3,
				StopDistance = 10,
				MaxRunSeconds = 2,
				Radius = 13.65, -- 08/12/2026 (pedido do usuário): +30% (era 10,5; 07/12/2026 era 8,4)
				-- Pés a SafeHeight studs ou mais do chão na hora = pulou por cima (conferido na tela de cada um, como o Pulo:
				-- remote PatapimHammerHit, aceito até ReportWindow s depois)
				SafeHeight = 5, -- 08/12/2026 (pedido do usuário): era 6
				ReportWindow = 1.5,
				Telegraph = 0.3, -- 08/12/2026 (pedido do usuário): era 0,4 (07/12/2026: 0,6); a animação "hammer" acelera junto
				-- Atropelar (07/12/2026, pedido do usuário): correndo, quem NÃO é o alvo e está numa caixa na frente dele
				-- (largura do corpo, Depth studs além do corpo, do chão até TorsoShare da altura dele) leva Damage e é
				-- empurrado Push studs para trás (para longe dele), uma vez por Investida
				Ram = { Damage = 20, Push = 10, Depth = 5, TorsoShare = 0.6 },
				SinkSeconds = 1,
				SinkShare = 0.5,
				OutlineColor = Color3.fromRGB(255, 40, 40),
			},
			-- 08/12/2026 (pedido do usuário): onda, raízes, Floresta e atropelo conferidos na tela de cada um (remote
			-- PatapimHit); o aviso vale até HitReportWindow s depois do fim do ataque (ping alto)
			HitReportWindow = 1.5,
			HudEvery = 0.25,
		},
		-- Rei da Colina (refeito em 05/11/2026, pedido do usuário): um círculo no piso fica parado HoldTime s e pula
		-- bruscamente (MoveTime s) para outro lugar, por Duration s. Ganha quem ficou mais tempo dentro dele.
		-- 1º: diamantes de DiamondsMin a DiamondsMax (pelo nível do maior brainrot, 1 a 200) + VaultShare do limite
		-- do Cofre em moedas; 2º: SecondShare disso; os outros nada.
		KingOfTheRing = {
			Name = "Rei da Colina",
			Title = "REI DA COLINA",
			Icon = "👑",
			Goal = "Fique no círculo o maior tempo!\nGanha muitos 💎 e moedas!",
			Brawl = false,
			-- MinPlayers saiu em 07/11/2026 (pedido do usuário): todo evento acontece com qualquer número de jogadores
			Duration = 45, -- 07/12/2026, pedido do usuário (era 60)
			Radius = 9, -- raio do círculo (studs; 13/11/2026: era 6, +50% a pedido do usuário)
			-- Quantos círculos ao mesmo tempo (13/11/2026, pedido do usuário); os destinos nunca se sobrepõem: centros a
			-- pelo menos 2 × Radius + CircleGap
			Circles = 2,
			CircleGap = 1,
			-- Visual: cilindro que some em degradê subindo (placas com SurfaceGui + UIGradient)
			WallHeight = 6,
			WallSides = 24,
			WallBottomTransparency = 0.45,
			DiscTop = 0.06, -- o topo do disco fica tanto acima do piso, e ele afunda o resto (nada no mesmo plano do chão)
			HoldTime = 2, -- parado
			MoveTime = 0.35, -- pulando para o próximo lugar
			-- 13/11/2026: × 1,5 com o Coliseu (eram 19 e 12)
			MaxDistance = 28.5, -- o centro do círculo fica até aqui do centro do Coliseu
			MinJump = 18, -- distância mínima de um lugar para o próximo
			-- 12/11/2026 (pedido do usuário): 100–500 💎 e 150% do Cofre (eram 50–200 e 50%)
			-- 13/11/2026 (pedido do usuário): máximo 400 💎 e 200% do Cofre
			-- 14/11/2026 (pedido do usuário): o dobro (eram 100–400 💎 e 200% do Cofre)
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 200–800)
			DiamondsMin = 400,
			DiamondsMax = 1600,
			-- 21/11/2026 (pedido do usuário): 400% do Cofre no nível 200, metade no nível 1 (era 400% fixo)
			VaultShare = 4,
			SecondShare = 0.5,
			HudEvery = 0.25,
			-- Quem está dentro do círculo: contorno amarelo + tinta leve, como no raio do OVNI (09/11/2026, pedido do usuário)
			GlowColor = Color3.fromRGB(255, 215, 60),
			GlowFillTransparency = 0.7,
			GlowOutlineTransparency = 0.15,
		},
		-- Frigo Dourado (nome provisório; Server/Events/GoldenFrigo; 08/11/2026, pedido do usuário). Evento da ilha
		-- (IslandRotation) desde 10/11/2026
		GoldenFrigo = {
			Name = "Frigo Dourado",
			Title = "FRIGO DOURADO",
			Icon = "🐫",
			Goal = "Encoste no Frigo Dourado primeiro!\nGanha 💎 e moedas!",
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			-- 18/11/2026 (pedido do usuário): do IslandHideTeamsBefore até o fim, os times seguem em tamanho 0% (sem o
			-- Tamanho do brainrot), na formação normal; Workspace "IslandTeamsZeroSize" → Client/FollowController
			TeamsZeroSize = true,
			-- Passos (17/11/2026, pedido do usuário): um dos dois sorteado a cada StepEvery s enquanto ele anda
			StepEvery = 0.4, -- (era 0,25; volume 1 → 0,6 em 17/11/2026)
			StepSounds = {
				{ Id = "rbxassetid://135037154891351", Volume = 0.6, MinDistance = 30, MaxDistance = 240 },
				{ Id = "rbxassetid://110522236020035", Volume = 0.6, MinDistance = 30, MaxDistance = 240 },
			},
			-- Prêmio de quem encostar (12/11/2026, no molde do Bombardiro e do Rei da Colina): diamantes de DiamondsMin a
			-- DiamondsMax pelo nível do brainrot mais alto + VaultShare do limite do Cofre em moedas (é dourado: moedas)
			-- 13/11/2026 (pedido do usuário): 250–700 💎 (era 150–1.500)
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 250–700)
			DiamondsMin = 500,
			DiamondsMax = 1400,
			-- 21/11/2026 (pedido do usuário): 500% do Cofre no nível 200, metade no nível 1 (era 100% fixo)
			VaultShare = 5,
			-- Perseguição (12/11/2026, pedido do usuário): cada segundo a até ChaseRange studs do Frigo vale ChasePerSecond
			-- (8%; 13/11/2026, pedido do usuário: era 6%, antes 2,5% e 1%) do prêmio de quem pega, pago no fim (até 100%). Quem pegou o Frigo
			-- não ganha isto (só o prêmio inteiro)
			ChaseRange = 60, -- 14/11/2026 (pedido do usuário): +50% (era 40; antes 30)
			ChasePerSecond = 0.08,
			Duration = 60,
			Species = "FrigoCamelo",
			Scale = 1.5, -- 50% maior que um Frigo normal
			SpeedFactor = 2, -- em relação a um jogador correndo fora do Coliseu
			InvulnerableSeconds = 5, -- ao nascer, ninguém pega
			BounceMinTurn = 30, -- ao bater, a nova direção fica pelo menos tantos graus longe da atual
			BounceClearStuds = 100, -- 16/11/2026, pedido do usuário (era 60) -- ao bater, a nova direção precisa ter isso livre à frente
			BounceTestStep = 5, -- de quantos em quantos graus testa as direções
			-- 13/11/2026 (pedido do usuário): era 1.5. Muda de direção a cada ForceTurnEvery s...
			ForceTurnEvery = 0.75,
			ForceTurnMin = 40, -- ...em pelo menos tantos graus, sempre para um lado livre até a próxima troca...
			TurnClearExtra = 0.3, -- ...com esta folga a mais (30% do trecho; sem lugar livre aceita a metade)
			-- Pegar (22/12/2026, pedido do usuário): quem vê o toque é a tela do jogador (Client/GoldenFrigoController), no
			-- Frigo desenhado nela. O servidor só confere: nos últimos TouchRewind s ele esteve a até TouchServerRadius
			-- studs do Frigo de verdade, e ninguém pegou antes (vale a ordem em que os avisos chegam no servidor)
			TouchRadius = 3, -- studs no chão para contar como encostar, na tela do jogador
			TouchHeight = 12, -- diferença de altura que ainda conta (tela e servidor)
			TouchServerRadius = 6,
			TouchRewind = 0.3,
			TouchRetry = 0.3, -- s: o servidor recusou; a tela só tenta de novo depois disto
			AfterHitBoost = 0.5, -- ao voltar a andar depois de bater, corre tanto a mais (2x do jogador vira 3x)...
			AfterHitBoostSeconds = 0.3, -- ...por este tempo, contado de quando ele volta a andar
			HitStopSeconds = 0.05, -- bateu: fica parado este tempo antes de seguir
			IconHeight = 14,
			IconPixels = 44, -- tamanho máximo do escudo na tela; de longe para na metade disso
			NameHeight = 11, -- nome em cima da cabeça
			NameStuds = Vector2.new(12, 3), -- tamanho no mundo...
			NameMinPixels = Vector2.new(130, 26), -- ...mais este mínimo: de longe ele para de diminuir aqui
			-- Paredes só dele
			-- 21/11/2026 (canal mais largo e ilha maior): + 41 (era 85, 126 e 330)
			CanalApothem = 126, -- volta de fora do canal (fecha as 4 pontes)
			PlotMargin = 1.5, -- folga em volta do piso de cada terreno
			-- 22/12/2026 (terrenos maiores): vão entre dois terrenos vizinhos menor que isto fica fechado na frente, senão ele
			-- entrava num corredor estreito sem saída
			PlotGapClose = 36,
			RingFrom = 167, -- anel: procura a partir daqui (depois da rua de fora)...
			RingTo = 371,
			RingStep = 4,
			RingSamples = 96,
			RingMaxGround = 3, -- ...até o chão passar desta altura (montanha) ou virar água
			RingMargin = 8, -- recua tanto do ponto achado
			-- Obstáculos e chão
			ProbeHeight = 3.5, -- altura do centro da esfera que testa o caminho
			ProbeRadius = 2.5,
			TurnLookAhead = 0.15, -- s à frente que precisam estar livres para virar
			GroundProbeUp = 5, -- acima disso pegaria a copa das árvores como se fosse chão
			GroundProbeDown = 40,
			SpawnClearance = 12, -- nasce pelo menos esse tanto longe das paredes
			SpawnTries = 80,
		},
		-- Caça aos Ovos (14/11/2026, pedido do usuário; Server/Events/EggHunt + Client/Controllers/EggHuntController).
		-- Evento da ilha: nascem Count Ovos de Páscoa (EggConfig.Extra.EasterEgg) em lugares sorteados de
		-- Config/EggHuntPoints. Segurar E por HoldDuration pega o ovo e paga na hora: diamantes de DiamondsMin a DiamondsMax
		-- e VaultShare do limite do Cofre em moedas (Reward.vaultByLevel), pelo nível do brainrot mais alto (1 a 200;
		-- com o bônus da Torre). Acaba quando pegam todos ou o tempo acaba
		EggHunt = {
			Name = "Caça aos Ovos",
			Title = "CAÇA AOS OVOS",
			Icon = "🐣",
			Goal = "Ache os ovos de Páscoa pela ilha!\nCada ovo: 💎 e moedas na hora!",
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			Duration = 60,
			Count = 10,
			Egg = "EasterEgg", -- EggConfig.Extra
			-- 14/11/2026 (pedido do usuário): 50–175 💎 e 75–225 s de renda (eram 50–125 💎 e 50–175 s)
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 50–175)
			DiamondsMin = 100,
			DiamondsMax = 350,
			-- 21/11/2026 (pedido do usuário): 60% do Cofre por ovo no nível 200, metade no nível 1 (era 75–225 s de renda)
			VaultShare = 0.6,
			HoldDuration = 0.5, -- segurar E
			-- 14/11/2026 (pedido do usuário): durante o evento todo mundo fora do Coliseu fica com o Taco Dourado
			-- (AirdropConfig.Bat) na mão e todos correm SpeedBonus a mais (+40%)
			GoldenBat = true,
			SpeedBonus = 0.4,
			-- 19/11/2026 (pedido do usuário): os times seguem no tamanho 0% (sem o Tamanho do brainrot), como no Frigo
			-- Dourado; Workspace "IslandTeamsZeroSize" → Client/FollowController (de 17 a 19/11 era o tamanho normal,
			-- TeamsNormalSize)
			TeamsZeroSize = true,
			PromptDistance = 10,
			PickSlack = 6, -- folga a mais na distância conferida no servidor (atraso da rede)
			-- Desenho (só no cliente): altura do ovo, quanto sobe e desce, giro e brilhinhos para achar de longe
			EggHeight = 2.8,
			BobHeight = 0.3,
			BobPeriod = 2.2,
			SpinSpeed = 45, -- graus por segundo
			SparkleRate = 3,
			SparkleColor = Color3.fromRGB(255, 236, 150),
		},
		-- Evento Vulcão (16/11/2026, pedido do usuário; Server/Events/Volcano + Client/Controllers/VolcanoController; ilha em
		-- MapConfig.VolcanoIsland). No último minuto antes (Announce) aparece a área verde na faixa bege da praça (Zone);
		-- quem estiver nela quando começar vai para a ilha. Tela treme, o fogo do vulcão acende e bolas de fogo saem dele e
		-- caem em círculos vermelhos (Radius; enchem em Warn s e matam com um golpe). A cada WaveEvery s caem mais e mais
		-- rápido. Morreu ou caiu da ilha: câmera fixa (SpectateCamera) até o fim. Quem sobrevive ao Duration ganha
		Volcano = {
			Name = "Vulcão",
			Title = "ERUPÇÃO DO VULCÃO",
			Icon = "🌋",
			Goal = "Vá para a praça para participar.",
			-- Som da explosão no chão (16/11/2026, pedido do usuário): UM por leva de bolas, sorteado entre estes
			ImpactSounds = { "rbxassetid://74149238738530", "rbxassetid://91288569991875" },
			ImpactVolume = 0.288, -- 18/11/2026: -40% (era 0,48); 17/11/2026: -20% (era 0,8) e depois -25% (era 0,64)
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			Duration = 45, -- era 60 (16/11/2026)
			-- Área verde: a praça inteira (MapConfig.Spawn.Center) até a borda de fora da faixa bege (Outer = apótema);
			-- WallHeight = altura da parede de luz da borda. PlazaZone = área verde da praça (Shared/Events/PlazaZone; o
			-- Hexágono usa a mesma)
			PlazaZone = true,
			Zone = { Outer = 43.5, WallHeight = 5, Color = Color3.fromRGB(90, 230, 110) },
			Radius = 8.1, -- studs de cada círculo vermelho (era 6; +35% em 16/11/2026)
			Warn = 1.3, -- s do círculo aparecer até a bola cair (enche e mata)
			Flight = 1.3, -- s de voo da bola, contados até a queda (ela sai do vulcão e chega junto com o círculo cheio)
			FallBelow = 12, -- caiu mais que isso abaixo do chão da ilha = fora
			-- Dificuldade: a cada WaveEvery s, uma onda nova; cada rajada tem Volley + VolleyGrow × onda círculos, e entre
			-- rajadas Interval × IntervalDecay ^ onda s (mínimo MinInterval). AimShare = parte que mira em quem está vivo
			WaveEvery = 5, -- era 6 (16/11/2026)
			Volley = 2,
			VolleyGrow = 1,
			Interval = 1.6,
			IntervalDecay = 0.85,
			MinInterval = 0.35,
			AimShare = 0.5,
			AimSpread = 4, -- studs de erro da mira
			SpawnRadius = 28, -- até onde a ilha espalha quem chega
			ShakeSeconds = 2.5,
			ShakeAngle = 1.6, -- graus
			-- Câmera de quem morreu: relativa ao centro do chão da ilha
			SpectateCamera = { Offset = Vector3.new(0, 55, 70), LookAt = Vector3.new(0, 0, 0) },
			-- Prêmio de quem sobrevive até o fim (pelo nível do brainrot mais alto, com o bônus de eventos): diamantes e
			-- VaultShare × limite do Cofre em moedas (4 = 400%). Quem foi e não chegou ao fim: participação
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 100–800)
			DiamondsMin = 200,
			DiamondsMax = 1600,
			-- 21/11/2026 (pedido do usuário): 600% no nível 200, metade no nível 1 (era 240%–840%; 17/11/2026: 400%–1.400%)
			VaultShare = 6,
			-- Participação: de ParticipationMin a ParticipationMax do prêmio, pelo tempo que ficou vivo na ilha
			ParticipationMin = 0.1,
			ParticipationMax = 0.5,
			-- Taco do centro (EggFieldConfig.Bat) derruba só isso durante o evento (normal: 2 s)
			BatDownSeconds = 0.6, -- 16/11/2026, pedido do usuário (era 0,3)
			FireballColor = Color3.fromRGB(255, 120, 30),
		},
		-- Hexágono (23/11/2026, pedido do usuário, como o do Fall Guys; Server/Events/Hexagon + Client/Controllers/HexagonController).
		-- Entrada igual à do Vulcão: área verde da praça no anúncio (PlazaZone + Zone); quem estiver nela quando começar vai
		-- para a camada de cima. Camadas de pisos hexagonais em cima do campo de ovos (EggFieldConfig.Center), a de baixo
		-- BottomHeight studs acima do chão. Pisou num piso: ele fica SteppedColor por FallDelay s e some. Caiu da camada de
		-- baixo = fora (cai no campo). O último que sobra ganha (no fim do Duration, todos os vivos ganham).
		-- Bots (Bots): com menos de 4 jogadores no evento entram bots sem taco, que andam de piso em piso
		Hexagon = {
			Name = "Hexágono",
			Title = "HEXÁGONO",
			Icon = "🔷",
			Goal = "Vá para a praça para participar.",
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			PlazaZone = true,
			Zone = { Outer = 43.5, WallHeight = 5, Color = Color3.fromRGB(90, 230, 110) },
			-- Tempo máximo (23/11/2026, pedido do usuário: 1 min 30 s; era 180, depois 150): acabou, todos os vivos ganham. NÃO aparece em
			-- lugar nenhum (sem cronômetro no cartão nem no telão; o Hexagon não chama ctx.setTimer)
			Duration = 90, -- s (23/11/2026, pedido do usuário: 1 min 30 s, era 150)
			StartDelay = 3, -- s depois de chegar em cima: os pisos ainda não caem (contagem "Prepare-se")
			-- Ninguém leva tacada da contagem até BatImmuneSeconds depois do VAI! (26/11/2026, pedido do usuário; Bat.isImmune)
			BatImmuneSeconds = 3,
			-- Contagem 3, 2, 1, VAI! (23/11/2026, pedido do usuário): o som de começo de evento (SoundConfig.EventStart /
			-- EventStartDefault) toca no 3 (começo do evento), de novo no 2 e no 1, e no VAI! com o tom × GoPitch
			GoPitch = 1.3,
			-- Pisos: hexágono de lado "pontudo" para os lados (flat-top), TileRadius = raio até a ponta; Rings = anéis em
			-- volta do piso do meio (4 → 61 pisos por camada); TileGap = fresta entre dois pisos
			-- 23/11/2026 (pedido do usuário): sem o anel de fora (era 5) e 3 camadas (eram 4)
			Rings = 4,
			TileRadius = 5.5,
			TileGap = 0.35,
			TileThickness = 1.2,
			Layers = 3,
			BottomHeight = 100, -- studs do chão do campo até o topo da camada de baixo
			LayerGap = 62, -- studs entre o topo de uma camada e o da de cima (23/11/2026, pedido do usuário: +40, era 22)
			-- Cor de cada camada, de cima para baixo (como na foto do usuário); ShadeJitter = variação de tom por piso
			LayerColors = {
				Color3.fromRGB(255, 186, 72),
				Color3.fromRGB(186, 86, 232),
				Color3.fromRGB(64, 214, 204),
			},
			ShadeJitter = 0.1,
			SteppedColor = Color3.fromRGB(255, 250, 205),
			-- 23/11/2026 (pedido do usuário): nos últimos DarkenSeconds antes de sumir, o piso pisado vai do SteppedColor
			-- até DarkColor; chegou na cor = some na hora, sem cair (nesta tela, sem colisão); só no cliente (HexagonController)
			DarkenSeconds = 0.4, -- 23/11/2026 (pedido do usuário): era 0,5
			DarkColor = Color3.fromRGB(230, 30, 30), -- 24/11/2026 (pedido do usuário): vermelho, era preto
			-- Pisou: na hora (na sua tela, sem esperar o servidor) o desenho do piso afunda SinkStuds em SinkSeconds; só o
			-- desenho, a colisão fica no lugar (23/11/2026, pedido do usuário; Client/Controllers/HexagonController)
			SinkStuds = 1.5, -- 23/11/2026 (pedido do usuário): era 3
			SinkSeconds = 0.08,
			FallDelay = 1, -- s de piso pisado até sumir
			FallBelow = 12, -- caiu tanto abaixo do topo da camada de baixo = fora (morre e assiste, como no Vulcão)
			-- Quem caiu assiste até o fim (23/11/2026, pedido do usuário; atributo "HexagonSpectate" no Player): câmera de
			-- lado, olhando para Direction, Distance studs do ponto seguido e Pitch graus para baixo; segue um vivo só na
			-- horizontal da tela e na altura (a profundidade fica fixa); Smooth = rapidez do seguir; clicar/tocar troca
			-- Giro (17/12/2026, pedido do usuário; igual ao Caos): botão direito segurado gira em volta de quem você
			-- assiste, graus por pixel (TurnSpeed); Pitch preso entre MinPitch e MaxPitch; no dedo, arrastar mais de
			-- TouchDragPixels gira e tocar sem arrastar troca
			Spectate = {
				Direction = Vector3.new(0, 0, -1),
				Distance = 110,
				Pitch = 12,
				Smooth = 4,
				TurnSpeed = 0.35,
				MinPitch = 0,
				MaxPitch = 80,
				TouchDragPixels = 12,
				TouchSpeedScale = 1,
			},
			SpawnRings = 3, -- a camada de cima espalha quem chega até este anel
			-- Velocidade e pulo de quem está nos pisos (e dos bots). Nos pisos as skills de velocidade e pulo (Botas
			-- velozes, Pulo alto, pulo duplo) e as Sandálias do Vento não valem: todo mundo igual
			-- (CharacterService:SetUpgradesOff). Velocidade = a de fora do Coliseu × SpeedFactor (23/11/2026, pedido do
			-- usuário: +20%, era 0,6); pulo = o normal × JumpFactor (+15%)
			SpeedFactor = 0.72,
			JumpFactor = 1.15,
			-- Bots: quantos entram por número de jogadores no evento (4 ou mais = nenhum)
			Bots = { [1] = 2, [2] = 2, [3] = 1 } :: { [number]: number },
			BotPauseChance = 0.06, -- a cada piso, chance de parar um pouco (erra como gente)
			BotPause = { 0.4, 1.1 }, -- s parado
			BotMistakeChance = 0.08, -- a cada piso, chance de ir para um vizinho sorteado (até um buraco)
			-- Taco (23/11/2026, pedido do usuário: igual ao do Vulcão): o taco do centro (EggFieldConfig.Bat) fica na mão nos
			-- pisos (estão em cima do campo) e derruba só isso durante o evento (normal: 2 s)
			BatDownSeconds = 0.6,
			-- Prêmio (como o Vulcão): vencedor leva diamantes pelo maior nível e VaultShare do Cofre (Reward.vaultByLevel);
			-- quem caiu leva de ParticipationMin a ParticipationMax disso pela colocação
			-- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 100–800)
			DiamondsMin = 200,
			DiamondsMax = 1600,
			VaultShare = 6,
			ParticipationMin = 0.1,
			ParticipationMax = 0.5,
		},
		-- Caos (06/12/2026, pedido do usuário; era "O Chão é Lava", o id no código continua LavaFloor como o Octagon/Coliseu;
		-- Server/Events/LavaFloor + Client/Controllers/LavaFloorController e ChaosController, lava em
		-- Shared/Events/LavaTide, plano em Shared/Events/ChaosRules, arena em MapConfig.LavaArena; nota notas/Caos.md).
		-- Entrada igual à do Vulcão e do Hexágono (área verde da praça). Na arena, a cada Chaos.Every s acontece um
		-- perigo: a faixa de cima diz qual vem em Every s ("🌪️ TORNADO EM 5"), ele acontece e já anuncia o próximo.
		-- Perigos: tornado (suga, gira e arremessa para outro lugar da arena), chuva de meteoros (círculo vermelho e bola
		-- de fogo) e a lava subindo. Morreu = assiste até o fim. Acabou o Duration, quem está vivo ganha
		LavaFloor = {
			Name = "Caos",
			Title = "CAOS",
			Icon = "🌪️",
			Goal = "Vá para a praça para participar.",
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			PlazaZone = true,
			Zone = { Outer = 43.5, WallHeight = 5, Color = Color3.fromRGB(90, 230, 110) },
			-- Tempo do evento (06/12/2026, pedido do usuário: no máximo 1 min 20 s, contado da chegada na arena; não aparece
			-- em lugar nenhum). Acabou: todos os vivos ganham
			Duration = 120, -- 2 min (06/12/2026, pedido do usuário; era 80)
			-- Fim (06/12/2026, pedido do usuário): "X é o ganhador" na tela por tanto tempo; a ilha volta a aparecer e só
			-- depois todo mundo volta para a praça
			WinnerSeconds = 2,
			StartDelay = 3, -- s depois de chegar na arena: contagem 3, 2, 1, VAI! (como no Hexágono)
			GoPitch = 1.3,
			BatImmuneSeconds = 3, -- ninguém leva tacada da chegada até tanto depois do VAI!
			-- Níveis da lava: Height = studs acima do chão da arena (o mapa tem lugares seguros de uns 5, 10,8 e 16,6 de
			-- altura; conferir com lune run tools/lava_arena/build). Desde 06/12/2026 quem manda são as folhas coloridas
			-- Map/Evento Lava/LavaLevels (Low/Medium/High, mexer no Studio); Height só vale sem a folha
			Levels = {
				Low = { Name = "BAIXA", Height = 3, Color = Color3.fromRGB(255, 214, 90) },
				Medium = { Name = "MÉDIA", Height = 9, Color = Color3.fromRGB(255, 140, 40) },
				High = { Name = "ALTA", Height = 15, Color = Color3.fromRGB(255, 60, 40) },
				-- 06/12/2026, pedido do usuário: folha "Very High" (espaços no nome da folha não contam)
				VeryHigh = { Name = "MUITO ALTA", Height = 22, Color = Color3.fromRGB(200, 30, 90) },
			} :: { [string]: { Name: string, Height: number, Color: Color3 } },
			RestHeight = -2.6, -- lava parada, logo embaixo do chão
			RiseSpeed = 6, -- studs/s subindo
			DrainSpeed = 8, -- studs/s descendo
			Hold = 1, -- s parada no nível (06/12/2026, pedido do usuário: era 4)
			-- Perigos do Caos (06/12/2026, pedido do usuário). A cada Every s um perigo; o 1º sai Every s depois do VAI! e o
			-- último até LastBefore s antes do fim. Weights = chance de cada um (o 1º também é sorteado desde 07/12/2026). Lava só sai
			-- com a anterior já embaixo do chão; tornado só até Tornado.Max vivos (depois nunca mais); meteoros uma vez só
			-- (ficam ligados); nunca o mesmo perigo mais de MaxRepeat vezes seguidas; nada pode sair = pula a vez.
			-- LavaLevels = chance de cada nível (Levels; sem Low desde 06/12/2026, pedido do usuário)
			Chaos = {
				Every = 7, -- 06/12/2026, pedido do usuário (era 5)
				FirstAt = 3, -- s depois do VAI! do 1º perigo (09/12/2026, pedido do usuário; era 5, antes o Every)
				LastBefore = 7,
				MaxRepeat = 2, -- 07/12/2026, pedido do usuário: nunca 3 iguais seguidos, nem se só ele puder sair (pula a vez)
				LavaRepeatDelay = 4, -- lava logo depois de outra lava vem tanto mais tarde (06/12/2026, pedido do usuário)
				LavaGapExtra = 2, -- o perigo depois de uma lava vem tanto mais tarde (07/12/2026, pedido do usuário)
				-- AcidRain = chuva ácida (06/12/2026, pedido do usuário), pode sair de novo (cada uma dura AcidRain.Duration)
				-- Zombies = zumbis (07/12/2026, pedido do usuário), sem limite: pode sair sempre
				-- Kaiju = monstro gigante (07/12/2026, pedido do usuário), sem limite como os zumbis
				Weights = { Tornado = 4, Meteors = 4, Lava = 3, AcidRain = 3, Zombies = 3, Kaiju = 3 } :: { [string]: number },
				-- O 1º perigo é sempre um destes, que ficam até o fim, sorteado pelos Weights (08/12/2026, pedido do usuário)
				Permanent = { Meteors = true, Zombies = true, Kaiju = true } :: { [string]: boolean },
				-- Sem a Muito alta desde 06/12/2026 (pedido do usuário)
				LavaLevels = { Medium = 1, High = 1 } :: { [string]: number },
				-- Textos da faixa: "{Icon} {Soon} EM 5" antes e "{Icon} {Now}" na hora
				Kinds = {
					Tornado = {
						Icon = "🌪️",
						Soon = "TORNADOS",
						Now = "TORNADOS!",
						Color = Color3.fromRGB(170, 220, 255),
					},
					Meteors = {
						Icon = "☄️",
						Soon = "CHUVA DE METEOROS",
						Now = "METEOROS!",
						Color = Color3.fromRGB(255, 150, 60),
					},
					Lava = {
						Icon = "🌋",
						Soon = "A LAVA SUBIRÁ",
						Now = "A LAVA ESTÁ SUBINDO!",
						Color = Color3.fromRGB(255, 110, 40),
					},
					AcidRain = {
						Icon = "🌧️",
						Soon = "CHUVA ÁCIDA",
						Now = "CHUVA ÁCIDA! PROCURE UM TETO!",
						Color = Color3.fromRGB(150, 255, 90),
					},
					Zombies = {
						Icon = "🧟",
						Soon = "ZUMBIS",
						Now = "ZUMBIS!",
						Color = Color3.fromRGB(120, 200, 110),
					},
					Kaiju = {
						Icon = "🦖",
						Soon = "KAIJU",
						Now = "KAIJU!",
						Color = Color3.fromRGB(200, 90, 230),
					},
				} :: { [string]: { Icon: string, Soon: string, Now: string, Color: Color3 } },
			},
			-- Zumbis (07/12/2026, pedido do usuário; Server/Events/ChaosZombies + Client/Controllers/ChaosZombieController,
			-- modelo do usuário em assets/models/Zombie, animações por tools/modelgen/zombie.py). Count nascem por vez, sem
			-- limite, longe de todos (MinSpawnDistance) e saindo do chão (Rise s). Vagam a Speed: uma
			-- direção por WanderSeconds s, depois giram TurnDegrees graus e só escolhem direção com FreeAhead studs livres
			-- para a frente. Viram alguém (até SightRange studs, SightAngle graus de cada lado de onde olham, sem nada no
			-- meio) = perseguem a Speed × ChaseFactor enquanto ele estiver a até SightRange; longe = vão até onde o viram por
			-- último (no caminho, viu outro = persegue esse; ninguém = volta a vagar). A AttackRange studs: golpe, e
			-- AttackHitDelay s depois quem ainda está a AttackRange + AttackReachExtra leva AttackDamage (a cada
			-- AttackCooldown s). Publish: a lista vai para as telas quando muda (no máximo a cada MinGap s; virou mais que
			-- TurnTolerance graus) ou a cada Every s
			Zombies = {
				Count = 3, -- 07/12/2026, pedido do usuário (era 2)
				Speed = 6.5, -- 07/12/2026, pedido do usuário (era 8; antes 11, igual ao tornado)
				ChaseFactor = 1.3,
				SightRange = 150,
				SightAngle = 60,
				EyeHeight = 5.6,
				WaistHeight = 2.6,
				StepUp = 2.2, -- sobe degrau até tanto (mais alto = parede)
				Radius = 1.2, -- meia largura do corpo
				WanderSeconds = { 5, 8 },
				TurnDegrees = { 30, 270 },
				FreeAhead = 100,
				TurnTries = 24,
				ArriveDistance = 4,
				MinSpawnDistance = 40,
				Apart = 6,
				Rise = 1.2,
				AttackRange = 4,
				AttackReachExtra = 7, -- 07/12/2026, pedido do usuário: hitbox dobrada (alcance 5,5 → 11; era 1,5)
				AttackHitHeight = 12, -- diferença de altura que ainda acerta (dobrada junto; era 6 fixo)
				AttackDamage = 60, -- 07/12/2026, pedido do usuário (era 25)
				AttackCooldown = 1.2,
				AttackHitDelay = 0.36, -- a hora em que os braços batem na animação "attack"
				AttackSeconds = 0.75, -- tamanho da animação: parado enquanto golpeia
				BodyHeight = 3, -- meio do corpo (o taco confere a altura por aqui)
				-- Pulo (07/12/2026, pedido do usuário): descida até Drop studs abaixo, pousando a um dos Reach studs à frente;
				-- arco de Seconds s (a animação "jump") subindo Arc acima do mais alto. Up = folga para achar o chão do pouso
				-- Drop 400 = de qualquer altura, eles se jogam (07/12/2026, pedido do usuário; era 14); queda alta demora como
				-- queda livre com Gravity studs/s² (nunca menos que Seconds)
				Jump = { Up = 7, Drop = 400, Reach = { 3, 5, 7 }, Seconds = 0.7, Arc = 2.5, Gravity = 110 },
				-- Escalar (07/12/2026, pedido do usuário): parede com chão em cima até Max studs acima = sobe encostado a Speed
				-- studs/s (animação "climb") e passa Ledge studs para cima dela em Over s
				-- 08/12/2026, pedido do usuário: atravessa o que estiver em cima (beiral, sacada, telhado) e só para quando a
				-- parede acaba (medida subindo de ScanStep em ScanStep studs; EaveSlack sem uso). Alvo no alto sem parede no
				-- caminho: procura de onde escalar em anéis de SpotRings studs em volta dele (de novo a cada SpotRefresh s)
				Climb = {
					Max = 40,
					Speed = 7.5, -- 08/12/2026, pedido do usuário: +50% (era 5)
					ScanStep = 1.5,
					-- 08/12/2026, pedido do usuário: jogador no meio da subida (até GrabRange studs de lado) = sobe até
					-- GrabAbove acima dos pés dele, larga a parede e pula do lado dele em GrabSeconds s (arco GrabArc)
					GrabRange = 8,
					GrabAbove = 1.5,
					GrabSeconds = 0.5,
					GrabArc = 1,
					Over = 0.45,
					Ledge = 2.5,
					EaveSlack = 8,
					SpotRings = { 3, 6, 9, 12, 15, 18 },
					SpotRefresh = 2,
					StuckSeconds = 1,
				},
				TargetFeet = 3, -- pés do alvo = HumanoidRootPart − tanto
				-- Sons (07/12/2026, pedido do usuário; Client/Controllers/ChaosZombieController, presos no zumbi): um dos Groans
				-- sorteado de 0 a FirstWithin s depois de nascer e outro de Every s depois de o anterior acabar; Attack no golpe.
				-- 07/12/2026, pedido do usuário: volume +20% (era 0,8 / 0,9) e distâncias +150% (eram 10 / 120)
				Sounds = {
					Groans = {
						{ Id = "rbxassetid://100949226522885", Volume = 0.96, MinDistance = 25, MaxDistance = 300 },
						{ Id = "rbxassetid://129294628821291", Volume = 0.96, MinDistance = 25, MaxDistance = 300 },
						{ Id = "rbxassetid://130156156621885", Volume = 0.96, MinDistance = 25, MaxDistance = 300 },
					},
					Attack = { Id = "rbxassetid://107170201056097", Volume = 1.08, MinDistance = 25, MaxDistance = 300 },
					-- Tacada no zumbi (07/12/2026, pedido do usuário): o som do taco acertando jogador (KnockConfig.HitSound)
					-- × BatHitVolume + o da gororoba do Pa Pa Pim (BattleFxConfig.Poison.HitSound) no volume cheio do taco, juntos
					BatHitVolume = 0.5,
					FirstWithin = 1,
					Every = { 3, 5 },
				},
				-- Tacada (07/12/2026, pedido do usuário): qualquer taco joga o zumbi Studs para longe num arco de Seconds s
				-- (Height acima), caído Down s; depois vai atrás de quem bateu
				Knock = { Studs = 16, Height = 5, Seconds = 0.6, Down = 1.2 },
				Publish = { MinGap = 0.15, Every = 1, TurnTolerance = 4 },
				Model = "Zombie", -- Config/BlockModels
				Smooth = 10, -- a tela corrige a posição dela para a do servidor nessa rapidez (por s)
				DrawDistance = 600, -- câmera mais longe que isso não desenha
			},
			-- Kaiju (07/12/2026, pedido do usuário; Server/Events/ChaosKaiju + Client/Controllers/ChaosKaijuController, modelo
			-- do usuário em assets/models/Kaiju, "Boss.bbmodel" com as animações walk/attack/idle). Anda como o zumbi (vaga,
			-- vê alguém = vai atrás, longe = vai até onde viu por último), mas vê até SightRange (metade da do zumbi), não
			-- corre mais quando vê ninguém e não escala nem pula (degrau até StepUp). Alguém a até AttackRange studs = tapa
			-- (animação "attack", da direita para a esquerda); HitDelay s depois a hitbox sai: caixa na frente dele de
			-- Hitbox.Forward studs para a frente, Hitbox.Width de largura (metade para cada lado) e Hitbox.Height de altura
			-- (Hitbox.Below abaixo do pé até Height − Below acima). Quem está nela leva Damage e voa (Knock: para a frente e
			-- SideShare para a esquerda DELE). Parado AttackSeconds s (a animação inteira)
			Kaiju = {
				Count = 1,
				Speed = 13.8, -- 08/12/2026, pedido do usuário: +15% (era 12; 07/12 +50%, era 8)
				-- Persegue no máximo ChaseMax s (07/12/2026, pedido do usuário): depois para, vira para um ângulo sorteado,
				-- espera ChasePause s (sorteado) e volta a vagar; por NoLockAfterChase s depois de parar não vê ninguém
				ChaseMax = 5, -- 07/12/2026, pedido do usuário (era 3,5; antes 5)
				-- No fim do ChaseMax, quem ele perseguia ainda a até tanto (studs, no plano) = o tempo recomeça e ele segue
				-- atrás; mais longe = desiste (08/12/2026, pedido do usuário)
				GiveUpDistance = 100,
				ChasePause = { 0, 3 },
				NoLockAfterChase = 1,
				SightRange = 75, -- metade da do zumbi
				SightAngle = 60,
				EyeHeight = 26,
				StepUp = 9, -- anda por cima do que tem até tanto de altura (07/12/2026, pedido do usuário; era 3); mais alto = parede
				Radius = 4, -- meia largura do corpo
				-- Colisão (07/12/2026, pedido do usuário: atravessava a terra flutuante): uma caixa do corpo inteiro (2 × Radius de
				-- largura, de BodyBottom a BodyTop acima do pé) arrastada para a frente; bate em qualquer peça da arena
				BodyBottom = 9.2, -- logo acima do degrau que ele sobe (StepUp): o que é mais baixo ele passa por cima
				BodyTop = 30, -- altura do modelo
				WanderSeconds = { 5, 8 },
				TurnDegrees = { 30, 270 },
				FreeAhead = 60,
				TurnTries = 24,
				ArriveDistance = 6,
				MinSpawnDistance = 50,
				Rise = 2, -- s saindo do chão
				-- Começar o tapa: alguém a até AttackRange no plano e até AttackHeight acima do pé (09/12/2026, pedido do usuário:
				-- +6 para cima; era a altura da Hitbox, 30)
				AttackRange = 14,
				AttackHeight = 36,
				HitDelay = 0.6, -- s da animação "attack" em que a mão passa
				AttackSeconds = 1.35, -- tamanho da animação "attack"
				Damage = 60, -- 07/12/2026, pedido do usuário (era 30)
				Hitbox = { Forward = 24, Width = 20, Height = 30, Below = 5 },
				-- Na hora do tapa (já começou) a caixa é maior que a de começar o tapa (08/12/2026, pedido do usuário):
				-- + Forward para a frente e + Height para cima
				SlapExtra = { Forward = 10, Height = 10 },
				-- Voo de quem leva o tapa (Server/Events/Knock): KnockStuds na horizontal, LaunchUp studs/s para cima
				Launch = {
					SideShare = 0.45, -- quanto vai para a esquerda dele (0 = reto para a frente)
					KnockStuds = 143, -- +30% (07/12/2026, pedido do usuário; era 110)
					LaunchUp = 100, -- mais para cima (07/12/2026; era 70)
					LaunchSpin = 6,
					LimbLag = 0.55,
					DownSeconds = 2,
				},
				TargetFeet = 3,
				Publish = { MinGap = 0.15, Every = 1, TurnTolerance = 4 },
				Model = "Kaiju", -- Config/BlockModels
				Smooth = 10,
				DrawDistance = 900,
			},
			-- Chuva ácida (06/12/2026, pedido do usuário; Server/Events/ChaosHazards + Client/Controllers/ChaosController):
			-- chove Duration s; a cada Every s quem não tem nada da arena em cima (um raio reto para cima da cabeça até Reach
			-- studs; parede invisível não vale) leva Damage, também voando de tacada ou de tornado (08/12/2026, pedido do
			-- usuário). Desenho: gotas verdes em volta da câmera (DropsFx), tela levemente amarelada (Tint) só para quem
			-- está sem teto e borda piscando quando leva dano
			AcidRain = {
				Duration = 5,
				GapAfter = 5, -- o próximo perigo só vem tanto depois de a chuva parar (07/12/2026, pedido do usuário: 5 de novo; foi 3 e 4)
				Hint = "Procure um teto", -- texto pequeno embaixo da faixa enquanto chove (07/12/2026, pedido do usuário)
				Every = 0.7,
				Damage = 35, -- 08/12/2026, pedido do usuário: +5 (era 30; antes 40)
				Reach = 150,
				-- Gotas (06/12/2026, pedido do usuário; Client/UI/AcidRainDrops): a imagem do usuário, uma por coluna de uma
				-- grade de Spacing studs em volta da câmera (Area de lado), sacudida até Jitter: Spacing − 2 × Jitter = 3 studs
				-- no mínimo entre duas. Tocou o chão = a mesma gota volta para cima (Height + até HeightSpread acima da câmera)
				DropsFx = {
					Texture = "rbxassetid://136796042052333",
					Spacing = 4, -- 18 × 18 = 324 gotas
					LowSpacing = 6, -- gráfico Baixo: 12 × 12 = 144
					Jitter = 0.5,
					Area = 72,
					Ahead = 20, -- centro da chuva tanto à frente da câmera
					Speed = 90,
					Length = 3,
					Width = 0.25,
					Height = 45,
					HeightSpread = 15,
					LightEmission = 0.3,
					Transparency = 0.1,
					StopFade = 1.2,
				},
				Color = Color3.fromRGB(215, 240, 95), -- gotas amareladas, levemente verdes (06/12/2026, pedido do usuário)
				Tint = Color3.fromRGB(255, 244, 190), -- tela levemente amarelada, só exposto (06/12/2026, pedido do usuário)
				-- Som da chuva (06/12/2026, pedido do usuário): em loop enquanto chove, FadeIn s no começo e FadeOut s no fim
				Sound = { Id = "rbxassetid://5911952995", Volume = 0.5, FadeIn = 1, FadeOut = 1 },
			},
			-- Bunkers (07/12/2026, pedido do usuário; Server/Events/ChaosBunkers): bots vão para um na chuva ácida (de
			-- ShelterLead s antes até ela parar; depois saem pela porta por ExitSeconds s) e zumbi que persegue alguém
			-- lá dentro entra pela porta mais perto dele. Medidas do bunker, em studs a partir do meio dele: Inner = meia
			-- largura de dentro, Wall = a parede da porta, Outside = o ponto na frente da porta, InsideAt = o lugar lá
			-- dentro, DoorTolerance = quanto de lado da porta ainda entra reto, Height = altura de dentro
			Bunker = {
				Inner = 10,
				Wall = 12,
				Outside = 17,
				InsideAt = 4,
				DoorTolerance = 1.2,
				Height = 9,
				ShelterLead = 6,
				ExitSeconds = 3,
				SpotSpread = 5, -- cada bot fica até tanto de lado lá dentro
				PathFar = 22, -- mais longe que isto da porta = caminho pelo Pathfinding; perto, reto pelos passos
				HitExtra = 2.5, -- zumbi até tanto fora da parede (na porta) ainda acerta quem está dentro
			},
			-- Tornado (06/12/2026, pedido do usuário; modelo cartoon do Blender assets/models/Tornado/make_tornado.py, desenho
			-- no Client/UI/TornadoModel). Nasce num lugar da arena longe de todos (MinSpawnDistance; Grow s crescendo, sem
			-- pegar), anda por Legs pontos sorteados (AimShare deles perto de alguém vivo) a Speed studs/s e NUNCA some
			-- (06/12/2026, pedido do usuário: sem duração máxima; Life = math.huge, fica até o evento acabar, andando em
			-- volta pelos pontos; com um Life de verdade ele encolheria Shrink s antes e sumiria). Pega quem ENCOSTA nele (06/12/2026, pedido do usuário: a forma do funil
			-- do modelo na altura do corpo + TouchMargin, ChaosRules.bodyRadius), até CatchHeight acima do chão: gira Spin s
			-- subindo até SpinHeight e é arremessado num arco de Throw s para um
			-- lugar livre da arena a pelo menos LandMinDistance dele (cai na lava se ela estiver alta). Depois de cair,
			-- Immune s sem ser pego de novo. Até PullRadius studs em volta dele (06/12/2026, pedido do usuário: 8) suga de
			-- leve, sem tirar o controle: de PullMin studs/s na borda a PullMax quase encostando (06/12/2026, pedido do usuário: 5 e 12) (o jogador anda ~16
			-- studs/s); PullSwirl da sucção vira giro em volta
			-- Count por vez (06/12/2026, pedido do usuário: sempre 2), longe um do outro (Apart); nunca mais de Max vivos
			Tornado = {
				Count = 2,
				Apart = 50,
				-- Som constante de cada tornado (07/12/2026, pedido do usuário; Client/UI/TornadoModel): em loop, preso no pé
				-- dele, volume × o quanto ele está crescido; some em FadeOut s quando o tornado vai embora
				Sound = {
					Id = "rbxassetid://93035214379043",
					Volume = 0.7,
					MinDistance = 30,
					MaxDistance = 200, -- ouvido até 200 studs (07/12/2026, pedido do usuário; era 350)
					FadeOut = 0.5,
				},
				-- Grupo de colisão do corpo girando no tornado (07/12/2026, pedido do usuário): não bate em nada até o
				-- arremesso, então o tornado tira a pessoa até de dentro de um abrigo com teto
				GhostGroup = "ChaosTornadoGhost",
				Max = 6, -- 07/12/2026, pedido do usuário (era 4): até 6 vivos ao mesmo tempo
				Life = math.huge,
				Grow = 0.8,
				Shrink = 0.8,
				Speed = 11,
				Legs = 8,
				Margin = 12, -- studs da borda da área da lava
				MinSpawnDistance = 26,
				AimShare = 0.5,
				AimSpread = 10,
				TouchMargin = 3.7, -- metade da largura do corpo + 2,5 (07/12/2026, pedido do usuário: pegava pouco; era 1,2)
				CatchHeight = 90, -- pega até 50 studs acima do topo de antes: quem passa voando por cima (07/12/2026; era 40)
				Spin = 1.4,
				SpinHeight = 26,
				SpinRadius = 7,
				SpinTurns = 2.5,
				Throw = 2.0,
				ThrowFlips = 1.5,
				LandMinDistance = 35,
				LandTries = 24,
				Immune = 2,
				PullRadius = 35, -- 07/12/2026, pedido do usuário (8 → 12 → 18 → 27 → 35)
				-- 07/12/2026, pedido do usuário: de PullMin studs/s na borda (PullRadius) a PullMax a PullFullAt studs do
				-- funil para dentro (era 6 → 16 só encostando)
				PullMin = 8,
				PullMax = 35, -- 07/12/2026, pedido do usuário: +40% (era 25)
				PullFullAt = 10,
				PullSwirl = 0.5,
				-- Dano (06/12/2026, pedido do usuário): PullDamage a cada PullDamageEvery s na área de sucção; CatchDamage na hora
				-- do arremesso (morreu = o corpo voa como boneco de pano)
				PullDamage = 3, -- 07/12/2026, pedido do usuário (era 4)
				PullDamageEvery = 0.5,
				CatchDamage = 50,
				-- Desenho: Scale × o modelo do Blender (~64 studs de altura); Rings rolos, cada um RingGrow × o de baixo,
				-- encaixados a RingStep da altura; Sway = balanço do funil (studs no topo) a SwaySpeed; SpinSpeed = voltas/s
				-- dos rolos de baixo (o de cima gira SpinTop × isso); Debris = pedacinhos girando em volta
				Look = {
					Scale = 0.75,
					Rings = 8,
					RingGrow = 1.2,
					RingStep = 0.78,
					TipLift = 6.2, -- altura do pé do 1º rolo (Blender)
					Sway = 5,
					SwaySpeed = 1.3,
					SpinSpeed = 1.6,
					SpinTop = 0.55,
					WispSpeed = 2.4,
					WispTransparency = 0.35,
					Debris = 10,
				},
				-- Malhas do Import 3D (assets/models/Tornado/Tornado.fbx): nome → { MeshId, MeshSize }; Texture = TextureID
				-- da paleta. Sem id = um tornado simples de esferas achatadas (até o usuário importar)
				Texture = "rbxassetid://77419341654128" :: string?,
				Meshes = {
					TornadoTip = { "rbxassetid://72253868183587", Vector3.new(849.58056640625, 705, 849.58056640625) },
					TornadoRing = {
						"rbxassetid://139368076588459",
						Vector3.new(1003.9239501953125, 400, 1003.9240112304688),
					},
					TornadoWisp = { "rbxassetid://71159797247841", Vector3.new(1328.384765625, 504, 1399.542236328125) },
				} :: { [string]: { any } },
				-- Tamanho no Blender de cada malha (studs; make_tornado.py build())
				BlenderSize = {
					TornadoTip = Vector3.new(8.496, 7.05, 8.496),
					TornadoRing = Vector3.new(10.039, 4, 10.039),
					TornadoWisp = Vector3.new(13.284, 5.04, 13.995),
				} :: { [string]: Vector3 },
			},
			-- Chuva de meteoros (06/12/2026, pedido do usuário): começa na hora do perigo e não para mais até o fim do
			-- evento (sai uma vez só no plano): a cada Every s, Count lugares (+GrowBy a cada leva que já caiu) sorteados da arena (sem mirar em ninguém) ganham
			-- o círculo vermelho no topo do que tem ali (chão, telhado, pedra, pilastra; virado como a superfície) Warn s
			-- antes de cair, um depois do outro a cada Stagger s; mata quem está a Radius do ponto (de KillBelow abaixo a
			-- KillAbove acima). A bola vem de FromHeight acima e FromSide de lado e voa Flight s
			Meteors = {
				Every = 3,
				Count = 10, -- 06/12/2026, pedido do usuário (era 5)
				GrowBy = 10, -- cada leva que cai tem GrowBy meteoros a mais que a anterior: 10, 20, 30... (07/12/2026, pedido do usuário; era +4 a cada 10 s)
				Warn = 1, -- círculo enche e cai em tanto (07/12/2026, pedido do usuário; era 1,25)
				Stagger = 0.18,
				Radius = 6,
				KillBelow = 3,
				KillAbove = 20, -- 08/12/2026, pedido do usuário: +10 de altura (era 10)
				Damage = 90, -- dano de quem está no raio (07/12/2026, pedido do usuário; era 80, antes matava)
				Flight = 0.9, -- menor que o Warn (era 1,1)
				FromHeight = 140,
				FromSide = 60,
				Size = 4,
				Color = Color3.fromRGB(255, 110, 40),
			},
			KillMargin = 0.3, -- pés tanto abaixo da lava = queima
			-- Na lava: LavaDamage de Vida a cada LavaDamageEvery s (07/12/2026, pedido do usuário; era morte na hora)
			LavaDamage = 70, -- 08/12/2026, pedido do usuário: +10 (era 60)
			LavaDamageEvery = 0.5,
			FallBelow = 20, -- caiu tanto abaixo do chão da arena = fora
			-- Quem morreu assiste até o fim (06/12/2026, pedido do usuário: era uma câmera fixa longe): terceira pessoa um
			-- pouco mais longe, de cima para baixo, atrás de um vivo (jogador ou bot); clique/toque passa para o próximo.
			-- Distance = studs do foco (um pouco acima do corpo, FocusLift) até a câmera; Pitch = graus para baixo; Smooth e
			-- Smooth = rapidez de seguir a posição. Sem ninguém vivo: Overview, relativa ao centro do chão
			SpectateCamera = {
				Distance = 32, -- 08/12/2026, pedido do usuário: +8 (era 24)
				Pitch = 32,
				FocusLift = 2,
				Smooth = 8,
				-- Giro só do jogador (08/12/2026, pedido do usuário; era YawSmooth = seguir o giro de quem assiste):
				-- botão direito segurado, graus por pixel; Pitch preso entre MinPitch e MaxPitch; no dedo, arrastar
				-- mais de TouchDragPixels gira (× TouchSpeedScale) e tocar sem arrastar troca de quem assiste
				TurnSpeed = 0.35,
				MinPitch = 5,
				MaxPitch = 80,
				TouchDragPixels = 12,
				TouchSpeedScale = 1,
				Overview = { Offset = Vector3.new(0, 200, 250), LookAt = Vector3.new(0, 0, 16) },
			},
			-- Velocidade e pulo na arena (como no Hexágono; sem skills de velocidade/pulo e Sandálias). Pulo duplo vale
			-- (06/12/2026, pedido do usuário)
			SpeedFactor = 0.936, -- 06/12/2026, pedido do usuário: +30% (era 0,72)
			JumpFactor = 1.15,
			-- Bots (06/12/2026, pedido do usuário; Server/Events/LavaBots): quantos entram por jogadores no evento. Sobem
			-- sempre nos lugares mais altos pulando (com pulo duplo), têm o Taco da Lava e só batem em quem chega a
			-- BotHitRange do meio deles (1 stud entre os corpos); não seguem ninguém
			-- 08/12/2026 (pedido do usuário): sempre 4 até 4 jogadores, e um a menos por jogador a mais (8 = nenhum); era 3/2/1
			Bots = { [1] = 4, [2] = 4, [3] = 4, [4] = 4, [5] = 3, [6] = 2, [7] = 1 } :: { [number]: number },
			BotHitRange = 3,
			BotStartDelay = { 0.2, 1.2 }, -- s depois do VAI! até começar a andar (um diferente do outro)
			-- Lag na contagem (06/12/2026): a arena entra no mundo aos poucos, tantas peças por quadro (~7 mil = ~1 s)
			StreamPerFrame = 120,
			ArenaReadyBefore = 2, -- s antes do começo a arena já fica no lugar (chão e paredes prontos para o teleporte)
			BotNav = {
				Cell = 2, -- studs de cada célula do mapa de alturas
				ScanTop = 200, -- raios começam tanto acima do chão (acima das paredes invisíveis, que vão até ~170: raio que nasce dentro de uma peça não a vê)
				FrameBudget = 0.002, -- s de conta por quadro no servidor (medir e achar o caminho; 06/12/2026, era por número e travava)
				GoalAbove = 1, -- lugar alto = tanto acima da lava Alta
				GoalBelow = 40, -- e abaixo disso (nada de topo de parede invisível)
				WalkStep = 0.9, -- degrau que se sobe andando
				Step = 6.3, -- sobe isso num pulo
				DoubleStep = 11, -- e isso com o pulo duplo
				JumpCost = 0.5, -- células a mais por pulo (prefere andar)
				LookAhead = 4, -- células planas que anda de uma vez
				JumpReach = 3.2, -- pula a tanto da beira
				DoubleJumpDelay = 0.3, -- s no ar até o segundo pulo
				HopEvery = { 1.2, 2.6 }, -- pulinhos andando no plano
				-- Pulo (06/12/2026, pedido do usuário): todo pulo é duplo, segurando para a frente até o ponto da queda
				AirCells = 4, -- ponto da queda = tantas células à frente no caminho
				LandRadius = 0.8, -- solta o direcional a tanto (studs) acima do ponto
				-- Fuga (06/12/2026, pedido do usuário): de PanicBefore s antes de uma lava até ela descer, cada bot vai para o
				-- ponto MAIS ALTO que alcança a até GiveUpDistance studs (nenhum = o mais perto); 2 pontos por lugar alto
				PanicBefore = 7,
				GiveUpDistance = 90,
				SpotsPerPlace = 2,
				SpotMinGap = 3, -- células entre os 2 pontos de um lugar
				Replan = 0.6, -- s entre duas procuras de caminho do mesmo bot
				StuckCheck = 0.7,
				StuckStuds = 1.2,
				-- Teto (07/12/2026, pedido do usuário): antes de pular, olha para cima; peça da arena em cima que o pulo
				-- duplo alcança = sobe nela primeiro, pulando da beira mais perto (até ClimbSearch células)
				ClimbSearch = 6,
				ClimbFloorTolerance = 1.5, -- célula da beira: tanto da altura dos pés
				ClimbTopTolerance = 1, -- célula do topo: tanto da altura dele
				ClimbTimeout = 5, -- s tentando subir antes de desistir
				ClimbRetry = 2, -- s até olhar de novo depois de desistir
				-- Só vale como lugar alto o que se alcança do chão da arena (07/12/2026, pedido do usuário: ficavam embaixo do
				-- telhadinho da varanda); chão = células a até ReachFloor studs da altura do pivô
				ReachFloor = 1.5,
				-- Teto fino (varanda, sacada, telhadinho): ar CoverProbe abaixo do topo e chão CoverRoom abaixo do topo =
				-- a célula vale o chão de baixo
				CoverProbe = 3,
				CoverRoom = 7,
			},
			-- Taco (06/12/2026, pedido do usuário): o do Hexágono (taco do centro, derruba BatDownSeconds) com a recarga ×
			-- BatCooldownFactor; só acerta quem está vivo na arena
			BatCooldownFactor = 1.5,
			BatDownSeconds = 0.85, -- 08/12/2026, pedido do usuário: +0,45 s (era 0,4; antes 0,6)
			-- Caos (06/12/2026, pedido do usuário): quase não joga para cima (BatLaunchUp studs/s; o do centro sobe muito)
			-- e empurra para a frente BatForwardFactor × a velocidade do taco do centro
			BatLaunchUp = 12,
			BatForwardFactor = 1.56, -- 07/12/2026, pedido do usuário: empurra 30% mais longe (era 1,2)
			BatDamageFactor = 0.5, -- Vida tirada × a do taco do centro (40 → 20; 06/12/2026, pedido do usuário: metade)
			BatHitboxFactor = 1.4, -- hitbox para a frente × a do taco do centro; para os lados igual (06/12/2026, pedido do usuário: +40%)
			-- Altura da hitbox (07/12/2026, pedido do usuário: pegava muito para cima): só BatHitHeight studs no total, de
			-- BatHitBelow abaixo da barriga de quem bate até BatHitHeight − BatHitBelow acima (era 17,6, de 5,6 abaixo a 12 acima;
			-- 07/12/2026, pedido do usuário: +4 para baixo, 5 abaixo e 1 acima)
			BatHitHeight = 6,
			BatHitBelow = 5,
			-- Prêmio (06/12/2026, pedido do usuário: igual ao do evento Arena): quem sobrevive leva o do 1º lugar da Arena
			-- (ArenaBattleConfig.Reward: 250–700 💎 pelo maior nível + 300% do Cofre); quem morreu, de ParticipationMin
			-- (o primeiro a morrer, = 4º da Arena) a ParticipationMax (o último, = 2º da Arena) disso pela colocação
			-- (era 100–800 💎 e 600% do Cofre pelo nível; mortos 10% a 50%)
			ParticipationMin = 0.1,
			ParticipationMax = 0.4,
			-- Tudo × PlayerMultiplier[jogadores de verdade no evento]: até 4 igual ao da Arena (+40% por jogador a mais) e,
			-- com 8, o dobro do máximo da Arena (2,2x → 4,4x), +0,55 por jogador do 5º ao 8º
			PlayerMultiplier = { 1, 1.4, 1.8, 2.2, 2.75, 3.3, 3.85, 4.4 } :: { number },
			-- Textura animada da lava (folha de quadros 32x32 em pé, FrameCount quadros a Fps, em Images de FramesPerImage
			-- quadros cada; sem id = material de lava do Roblox). Tile = studs de cada quadro no chão
			Texture = {
				-- assets/lava/lava_1.png e lava_2.png (folha do usuário cortada por tools/lava_arena/split_lava.py; 06/12/2026)
				Images = { "rbxassetid://133777916492502", "rbxassetid://114835972742855" } :: { string },
				FrameCount = 16,
				FramesPerImage = 8,
				Fps = 5,
				Tile = 8,
			},
		},
		-- Balão da Fortuna (15/11/2026, pedido do usuário; Server/Events/Balloon + Client/Controllers/BalloonController, caminho em
		-- Shared/Events/BalloonPath). Evento da ilha: um balão roda a ilha e a cada BurstEvery s joga BurstBase + 1 por
		-- jogador moedas em arco, em volta dele (como largar tralhas, só que longe). Encostar pega. Tipos em Coins (Weight
		-- = chance), todos × Reward.bonus (bônus de evento: Torre e rebirth)
		Balloon = {
			Name = "Balão da Fortuna",
			Title = "BALÃO DA FORTUNA",
			Icon = "🎈",
			Goal = "Siga o balão e pegue as moedas!\n⭐ níveis · ⚔️ talento · 💎 · 💰",
			Brawl = false,
			Outside = true, -- acontece fora do Coliseu
			-- 15/11/2026 (pedido do usuário): do IslandHideTeamsBefore (10 s antes) até o fim, os times ficam pequenos
			-- atrás do dono (em vez de sumir) e o Bombardiro de enfeite sai do céu
			TeamsSmall = true,
			ClearSky = true,
			-- 15/11/2026 (pedido do usuário): todos correm SpeedBonus a mais e quem está fora do Coliseu fica com o Taco do
			-- Balão (AirdropConfig.BalloonBat) na mão
			SpeedBonus = 0.3,
			BalloonBat = true,
			BatAfterEnd = 5, -- 19/11/2026 (pedido do usuário): o taco fica mais 5 s depois do fim
			-- 15/11/2026 (pedido do usuário): todos pulam JumpBonus a mais e têm pulo duplo em qualquer lugar da ilha
			-- (DoubleJump num evento com Outside vale fora do Coliseu também; EventService refreshDoubleJump)
			JumpBonus = 0.2,
			DoubleJump = { SmokeSeconds = 0.75 },
			Duration = 60,
			-- Voo: círculo em volta do centro da ilha (dentro do círculo vermelho do desenho do usuário)
			OrbitCenter = Vector3.new(0, 0, 15),
			OrbitRadius = 191, -- 21/11/2026: + 41 com a ilha maior (era 150)
			OrbitPeriod = 30, -- s para dar uma volta (15/11/2026: era 45, depois 39)
			StartPoints = 6, -- pontos do círculo onde ele pode começar, sorteado a cada evento (16/11/2026, pedido do usuário)
			Height = 45, -- altura do cesto (15/11/2026: 10 mais baixo, era 55)
			BobHeight = 1.5,
			BobPeriod = 4,
			ArriveSeconds = 3, -- desce do céu no começo
			ArriveFrom = 60, -- de quantos studs acima
			-- Rajadas
			BurstEvery = 6,
			FirstBurstAt = 3,
			BurstBase = 6, -- 16/11/2026 (pedido do usuário): era 5 (antes 3)
			BurstPerPlayer = 1,
			LastBurstBefore = 1, -- 25/11/2026 (pedido do usuário): mais uma rajada faltando isto (s) para acabar
			ThrowMin = 45.5, -- distância no chão do ponto embaixo do balão (15/11/2026: +30%, era 35–95)
			ThrowMax = 123.5,
			AngleJitter = 0.6, -- fração do espaço entre duas moedas que o ângulo pode variar
			ThrowTries = 8, -- lugar proibido: sorteia de novo até tanto
			FlightBase = 1.2, -- tempo de voo = FlightBase + distância / FlightSpeed
			FlightSpeed = 70,
			ArcHeight = 18, -- quanto o arco sobe acima da linha reta
			-- Onde pode cair: dentro de LandRadius do centro da ilha, no chão (nem telhado, nem árvore, nem água) e fora dos
			-- rabiscos do usuário: terrenos (Floor + PlotMargin), canal, centro da praça e Fusão
			LandRadius = 266, -- 21/11/2026: era 225
			MaxGroundY = 4,
			PlotMargin = 4,
			Forbidden = {
				-- 21/11/2026 (centro e canal maiores, praça e Fusão 41 ao sul): eram 57–88, z 160 e z 143,04
				{ Center = Vector3.new(0, 0, 0), From = 85.5, To = 129 }, -- canal (Moat 94,5–123)
				{ Center = Vector3.new(0, 0, 201), To = 36 }, -- centro da praça (fonte)
				{ Center = Vector3.new(106.05, 0, 184.04), To = 34 }, -- Fusão
			},
			-- Moedas
			CoinDiameter = 4.8, -- 15/11/2026 (pedido do usuário): moeda e encostar +50% (era 3,2; 0,6; 2; 5; 8)
			CoinThickness = 0.9,
			CoinHover = 3, -- altura do centro da moeda acima do chão (subiu junto, senão a moeda maior entra no chão)
			HaloDiameter = 14, -- brilho no chão em volta da moeda (15/11/2026: 2x, era 7)
			-- Luz de verdade embaixo do cesto apontando para o chão (SpotLight; 15/11/2026, pedido do usuário, no lugar do
			-- brilho desenhado). Range máximo do Roblox = 60 (o cesto fica a ~43 do chão)
			Light = { Color = Color3.fromRGB(255, 215, 90), Brightness = 4, Range = 60, Angle = 70, Shadows = true },
			SpinSpeed = 120, -- graus por segundo
			PickRadius = 8.625, -- encostar (no chão; 15/11/2026: +15% a pedido do usuário, era 7,5)
			PickHeight = 13.8, -- 15/11/2026: +15% junto (era 12)
			-- Todas as moedas somem na mesma hora: CoinsAfterEnd s depois do fim do evento, e piscam nos últimos
			-- BlinkSeconds (21/12/2026, pedido do usuário: cada uma vivia 20 s depois de cair)
			CoinsAfterEnd = 10,
			BlinkSeconds = 3,
			Coins = {
				-- 16/11/2026 (pedido do usuário): 💰 + 💎 = 70% das moedas (eram 65%), ⚔️ + ⭐ = 30%
				-- 17/11/2026 (pedido do usuário): -30% de ouro, era VaultShare 0.6
				-- 21/11/2026 (pedido do usuário): 30% do Cofre por moeda no nível 200, metade no nível 1 (era 42% fixo)
				Gold = { Weight = 37, VaultShare = 0.3, Symbol = "💰", Color = Color3.fromRGB(255, 200, 40) },
				-- 11/12/2026 (pedido do usuário): moeda de 💎 o triplo (era 60)
				Diamond = { Weight = 33, Diamonds = 180, Symbol = "💎", Color = Color3.fromRGB(90, 220, 255) },
				Talent = {
					Weight = 16,
					Talent = 8, -- +8 por moeda (21/11/2026, pedido do usuário; era 16, antes 7, 5 e 3)
					Symbol = "⚔️",
					Color = Color3.fromRGB(120, 170, 255),
				},
				Level = { Weight = 14, Levels = 8, Symbol = "⭐", Color = Color3.fromRGB(255, 240, 120) }, -- +8 (20/11/2026), sem o bônus dos eventos (16/11/2026)
			},
			CoinColor = Color3.fromRGB(245, 190, 40),
			CoinRimColor = Color3.fromRGB(205, 145, 25),
			SayCooldown = 3, -- "equipe um brainrot" no máximo a cada tanto
		},
		CosmicEgg = {
			Name = "Ovo Cósmico",
			Title = "OVO CÓSMICO", -- em maiúsculas (o string.upper do Luau não mexe nos acentos)
			Icon = "🥚",
			Goal = "Segure o ovo até o fim!\nGanha o Ovo Cósmico!",
			Brawl = false, -- briga entre brainrots tirada (BrawlConfig.PvP = false)
			-- Os times dos jogadores não aparecem no Coliseu durante o evento (10/11/2026, pedido do usuário)
			HideTeams = true,
			-- Pulo duplo dentro do Coliseu enquanto vale (Client/DoubleJumpController; pedido do usuário, 06/11/2026):
			-- o 2º pulo tem a altura do 1º; a fumacinha do pé some em SmokeSeconds
			DoubleJump = { SmokeSeconds = 0.75 },

			Visible = 60, -- duração: chegou a zero, quem está com o ovo ganha na hora (08/11/2026, sem o "??")
			Overtime = 10, -- ovo solto no fim: quem pegar primeiro ganha, até este tempo
			FallTime = 2, -- o ovo cai do céu no centro
			FallHeight = 90, -- 13/11/2026: era 60 (o telão do Coliseu maior vai até ~87 de altura: o ovo cai de cima dele)

			EggHeight = 3.2, -- só para pré-carregar a malha (EventStageController); o tamanho de verdade vem do VisualSize
			-- 14/11/2026 (pedido do usuário): o ovo do evento aparece como um ovo do campo de VisualSize% (altura =
			-- EggFieldConfig.EggHeight × SizeConfig.eggScale, igual no chão e na cabeça) e o círculo embaixo dele cresce
			-- na mesma escala (PickRadius × eggScale)
			VisualSize = 250,
			PickRadius = 4, -- encostar no ovo solto (studs, no chão), para um ovo de 0%; o de verdade = × eggScale(VisualSize)
			-- Encostar em quem carrega rouba o ovo na hora (08/11/2026, pedido do usuário). Hitbox afinada em 12/11/2026
			-- (pedido do usuário; era raio 4, compensação 0,3 s e altura sem limite): raio no chão entre as raízes...
			StealRadius = 3.38, -- 14/11/2026 (pedido do usuário): +30% (era 2,6; antes 2)
			-- ...e altura: quem rouba pode estar até StealAbove studs acima de quem carrega (pulando em cima) e até
			-- StealBelow abaixo
			StealAbove = 7,
			StealBelow = 11, -- 14/11/2026 (pedido do usuário): +6 para baixo (era 5; antes 3)
			-- Compensação de atraso: na tela do jogador, quem corre com o ovo aparece um pouco atrás de onde está de verdade no
			-- servidor. Vale também encostar onde ele estava há este tempo (segundos)
			StealLagSeconds = 0.15,
			StealBackLock = 0.5, -- quem perdeu o ovo fica este tempo sem poder pegar de novo
			TakeImmunity = 1.5, -- quem acabou de pegar não pode ser roubado nesse tempo (buff "Invulnerable")
			TakeBoost = 1.3, -- e corre tanto a mais (+130% desde 12/11/2026; era +90%)...
			TakeBoostSeconds = 1.5, -- ...por este tempo
			PlayerBats = false, -- taco dos jogadores desligado por enquanto (08/11/2026, pedido do usuário)
			CarrierSpeed = 0.7, -- quem carrega fica 30% mais lento (jogadores e bots; 06/12/2026, pedido do usuário; era 25%, 15% até 13/11/2026)

			-- Tentou sair com ele ou levou tacada: o ovo cai no chão (08/11/2026, pedido do usuário). Saindo, cai no último lugar
			-- válido, DropInward studs para dentro, na direção do centro; levando tacada, ali mesmo
			-- Área do evento: o Coliseu inteiro, até a parede de fora, com os 4 portões bloqueados (08/11/2026, pedido do usuário)
			-- 13/11/2026: área e portões × 1,5 com o Coliseu (eram 49; portão 50,5 / 3 / 18,2 / 14; LED 48,3 / 17,8 / 0,35)
			ArenaApothem = 73.5,
			Gates = {
				Distance = 75.75, -- do centro até o meio da parede do portão
				Thickness = 4.5,
				Width = 27.3, -- o vão tem 27
				Height = 21, -- até o topo do arco
				OneWay = true, -- só quem está com o ovo bate nos portões; o resto entra e sai (09/12/2026; false = fecha para todos)
				StripDistance = 72.45, -- LED no chão, logo antes do bloqueio
				StripLength = 26.7,
				StripY = 0.525, -- o piso do portão fica em 0,45: o LED fica um pouco acima, sem faces no mesmo plano
				-- grossura e altura do LED (as mesmas do LED em volta da arena, ZoneEdge)
				StripWidth = 1.29,
				StripHeight = 0.75,
			},
			DropInward = 5,
			-- Rede de segurança (08/11/2026, pedido do usuário): a cada SafetyEvery s, ovo fora do Coliseu (mais SafetyMargin studs de
			-- folga) ou acima de SafetyMaxHeight volta para o centro, mesmo na cabeça de alguém
			SafetyEvery = 2,
			SafetyMargin = 9, -- 13/11/2026: era 6 (Coliseu 50% maior)
			SafetyMaxHeight = 120, -- em cima de um poste, com pulo duplo e a árvore de skills, passava de 40 (13/11/2026: era 80)
			DropTime = 0.45, -- o arco até o chão (igual ao de largar tralha)
			DropArc = 1.6, -- studs que sobe no meio do caminho
			DropLock = 0.3, -- e espera antes de poder ser pego
			-- Bots de teste que imitam jogadores (Server/Events/EggDebugBots): botão "+ Bot" do DEV durante o evento
			DebugBots = {
				Tag = "EggDebugBot",
				Max = 8,
				SpawnArea = 0.6, -- fração do raio do Coliseu onde nascem
				EdgeArea = 0.95, -- não passam desta fração da área do evento (ArenaApothem), inclui arquibancada e portões
				DoubleJumpDelay = 0.3, -- segundos depois de pular: o segundo pulo, se precisar
				StepProbeHeight = 1.2, -- altura acima do pé onde procura obstáculo à frente
				StepProbeAhead = 3.5, -- studs à frente: bateu em algo, pula
				JumpMinDistance = 3, -- preso e com o destino mais longe que isso: pula (degraus da arquibancada)
				FleeRadius = 60, -- só fogem de quem está até aqui (13/11/2026: era 40; Coliseu 50% maior)
				FleeStep = 27, -- studs à frente para onde correm (era 18)
				ReactionSeconds = 0.5, -- alguém pegou o ovo: tempo até os bots começarem a seguir (andam a esmo até lá)
				WanderEvery = 3, -- sem o ovo: a cada tantos segundos...
				WanderSeconds = 0.5, -- ...anda este tempo em linha reta numa direção sorteada
			},
			-- Tung Tung Tung Sahur do evento (Server/Events/EggBot; 08/11/2026, pedido do usuário)
			Bot = {
				Tag = "EggBot",
				-- Grupos de colisão: o Tung atravessa jogadores e bots, mas continua pisando no chão
				BodyGroup = "EggBotBody",
				Species = "TungTungTungSahur",
				DisplayName = "Tung Tung Tung Sahur",
				SpeedFactor = 0.46552, -- da velocidade de um jogador (16/11/2026: +15% de novo, era 0,4048; 14/11/2026: +15%, era 0,352; antes 0,32)
				SpawnOffset = Vector3.new(36, 0, 0), -- a partir do centro do Coliseu (13/11/2026: era 24)
				Attacks = { "attack", "attack2" },
				AttackRange = 7, -- studs: começa o golpe (o acerto usa a hitbox do taco)
				-- Sem ninguém com o ovo: não persegue; só bate em quem entrar nesta caixa (studs, em volta dele)
				GuardBox = 5,
				IntroSeconds = 1, -- no começo do evento: ri parado este tempo antes de andar
				LaughSeconds = 0.85, -- depois de acertar: ri parado
				RestSeconds = 3, -- depois de rir: continua parado, sem atacar, e só então volta a perseguir
				IdleExtraEvery = 5, -- sem alvo: "idle_2" por cima da "idle" a cada tantos segundos
				JumpHeight = 15.625, -- 16/11/2026 (pedido do usuário): +25% de novo (era 12,5; 14/11/2026: era 10)
				JumpWhenAbove = 2.5, -- o alvo está tantos studs acima: pula
				JumpRange = 16, -- ... se estiver até esta distância
				StuckCheck = 0.6, -- a cada tantos segundos confere se ficou preso
				StuckStuds = 1.5, -- andou menos que isso: pula
			},

			-- Participantes que precisa ter para o vencedor levar o ovo (com menos, leva NoEggPrizeSeconds de R).
			-- 0 = sempre dá o ovo, até sozinho: decisão do usuário (03/11/2026). O design sugeria 4 para ninguém
			-- farmar sozinho num servidor vazio; rever no balanceamento (etapa 10).
			MinParticipantsForEgg = 0,
			NoEggPrizeSeconds = 135,
			ConsolationSeconds = 45,
			ConsolationMin = 150,
			StealBonusSeconds = 10,
			StealBonusMax = 3,
			-- Prêmio por segurar o ovo (17/11/2026, pedido do usuário; antes só quem mais segurou levava): TODO jogador que
			-- segurou pelo menos MinSeconds leva, subindo em linha reta até MaxSeconds (mais que isso = o máximo):
			-- Diamonds = 💎 × (1 + TopLevelBonus × nível do brainrot mais alto, 1 → 0 e 200 → 1): com nível 200 dobram.
			-- VaultShare = parte do limite do Cofre em moedas NO NÍVEL 200 (Reward.vaultByLevel: metade no nível 1).
			-- Depois, o bônus de eventos (Reward.bonus)
			HoldPrize = {
				MinSeconds = 1,
				MaxSeconds = 25,
				Diamonds = { Min = 20, Max = 400 }, -- 11/12/2026 (pedido do usuário): diamantes dos eventos em dobro (eram 10–200)
				-- 21/11/2026 (pedido do usuário): máximo 350% no nível 200 (era 600%); 1 s continua 20%–40%
				VaultShare = { Min = 0.4, Max = 3.5 },
				TopLevelBonus = 1,
			},
		},
	},

	-- Empurrão em jogador (roubo do ovo, Rei do Ringue): o servidor segura a física por este tempo
	PushTime = 0.25,
	PushLift = 12, -- velocidade para cima no empurrão (sai um pouquinho do chão)
}

-- Config de um evento pelo id
function EventConfig.get(id: string): { [string]: any }?
	return EventConfig.Events[id]
end

return EventConfig
]=]
SOURCES["src/shared/Config/MutationConfig.luau"] = [=[
--[[
	MutationConfig — mutações dos brainrots (19/11/2026, pedido do usuário; começo do sistema de mutações dele).
	O brainrot guarda brainrot.Mutation = id (sem = normal). Igual no servidor e no cliente.
	Uma mutação por brainrot (20/11/2026, pedido do usuário): Dourado e Arco-íris nunca juntos.

	Cada mutação:
	  Name, Color   → texto e cor nos balões ("Dourado")
	  HatchText     → texto que bate na tela ao abrir ovo / na fusão ("DOURADO!")
	  Rainbow       → textos em arco-íris (RarityPaint) em vez da cor Color
	  Order         → mais alto = mais raro (a fusão e o sorteio do ovo tentam do mais raro para o mais comum)
	  Icon          → ícone ao lado das estrelas (Client/UI/PixelIcon, desenho do usuário; Client/UI/MutationIcon)
	  StatBonus     → +% nos atributos, em cima de base + nível + talento + tamanho; o artefato vem DEPOIS e conta em
	                  cima disso (BrainrotStats.breakdown)
	  GoldBonus     → +% nas moedas/s do pedestal (2 = +200% = 3x; Gold.perSecond)
	  DiamondBonus  → +% no máximo de diamantes (2 = +200% = 3x; Diamonds.max; 23/11/2026)
	  Look          → visual do modelo (BrainrotModel.applyMutation):
	      PartColor / Material / Reflectance → a peça de baixo de cada cubo (metal)
	      Tint                → cor que multiplica a textura (Texture.Color3)
	      TextureTransparency → quanto da textura deixa o metal aparecer por baixo (só nos cubos sólidos)
	      Rainbow             → { Spread, Speed, PartSaturation, TintSaturation }: cada cubo com a cor do arco-íris pela
	                            posição na diagonal do modelo (Spread = voltas do arco-íris de um canto ao outro); no
	                            mundo as cores andam (Speed = voltas por segundo; MutationFxController)
	  Fx            → brilhos no mundo (Client/Controllers/MutationFxController):
	      ShineEvery          → s entre as passadas de brilho (faixa clara que atravessa o modelo na diagonal)
	      ShineTime, ShineWidth, ShineColor → duração da passada, largura da faixa (fração do modelo), cor
	      SparkleEvery        → { min, max } s entre as rajadas de brilhinhos
	      SparkleCount, SparkleColors → quantos por rajada e as cores
	      SparkleSize         → tamanho do brilhinho = altura do modelo × isto
	  EggLook       → ovo com esta mutação (ovo Dourado/Arco-íris do campo, 21/11/2026; Shared/Brainrot/EggModel.applyMutation):
	      Tint                → cor que tinge a textura da casca (VertexColor da malha)
	      Color / Material / Reflectance / Transparency / Scale → película por cima da casca ("MutationLayer"), um
	                            tiquinho maior (Scale) e meio transparente: o metal aparece por cima da pintura do ovo
	      Texture             → imagem na película (Arco-íris: o mesmo degradê dos brainrots, Look.Rainbow.Stripes.Sum, posto
	                            no fim do arquivo); com ela, a película gira em volta do ovo a Speed voltas por segundo e
	                            as cores andam (MutationFxController)
	      StripeTexture / StripeTransparency / ShineFade → Dourado: degradê dourado numa 2ª película por cima, girando a
	                            Speed voltas por segundo e sumindo ShineFade no clarão branco
	      BeamColor           → cor do feixe de luz em cima do ovo no campo (Rainbow = feixe em arco-íris)
	      Emoji               → emoji da mutação nos textos do ovo (aviso, mochila)
]]

local MutationConfig = {}

MutationConfig.Mutations = {
	Golden = {
		Name = "Dourado",
		Color = Color3.fromRGB(255, 205, 50),
		HatchText = "DOURADO!",
		Order = 1,
		Icon = "Golden",
		StatBonus = 0.25,
		GoldBonus = 2,
		DiamondBonus = 2, -- +200% de diamantes máximos (23/11/2026, pedido do usuário)
		Look = {
			PartColor = Color3.fromRGB(255, 188, 15), -- 21/11/2026: mais dourado (era 255, 196, 30)
			Material = Enum.Material.Metal,
			Reflectance = 0.6, -- 21/11/2026: mais metálico (era 0.45)
			Tint = Color3.fromRGB(255, 218, 70), -- 21/11/2026 (era 255, 232, 100)
			TextureTransparency = 0.6, -- 21/11/2026: mais metal aparecendo (era 0.5)
			-- Faces só de textura (boca, dentes, folhas): dourado por cima pela máscara (Config/MutationMasks). 0,4 = 60% de
			-- dourado e 40% da textura, a mesma mistura do corpo (TextureTransparency 0,6 por cima do metal). 17/12/2026,
			-- bug do usuário: com 0,25 (13/12/2026) a boca do Bombardiro ficava chapada e mais clara que o corpo
			FaceMaskTransparency = 0.4,
			-- Degradê dourado andando pelo corpo (18/12/2026, pedido do usuário: "a imagem do arco-íris, mas dourada"),
			-- por cima do metal, como as listras do Arco-íris (BrainrotModel.addStripeLayer). Imagens de
			-- tools/paint_rainbow_stripes.py --mutation gold (vazias = sem degradê, só o metal). Colors = as mesmas da
			-- imagem (GOLD do script; faces só de textura). A passada de brilho branco continua: na faixa a camada fica
			-- ShineFade mais transparente e o branco aparece por cima do dourado
			Stripes = {
				Sum = "rbxassetid://126416693285463", -- assets/ui/mutations/GoldSum.png
				Diff = "rbxassetid://111587833293504", -- assets/ui/mutations/GoldDiff.png
				Colors = {
					Color3.fromRGB(150, 88, 10),
					Color3.fromRGB(205, 132, 18),
					Color3.fromRGB(242, 178, 32),
					Color3.fromRGB(255, 212, 66),
					Color3.fromRGB(255, 234, 138),
				},
				Direction = Vector3.new(1, 1, 0.5),
				Spread = 0.8,
				Speed = 0.42, -- igual ao Arco-íris
				Transparency = 0.5,
				ShineFade = 0.85,
			},
		},
		EggLook = {
			Tint = Color3.fromRGB(255, 225, 110),
			Color = Color3.fromRGB(255, 196, 30),
			Material = Enum.Material.Metal,
			Reflectance = 0.3,
			Transparency = 0.5,
			Scale = 1.03,
			BeamColor = Color3.fromRGB(255, 210, 50),
			Emoji = "✨",
			-- película de cima com o degradê dourado (StripeTexture posto no fim do arquivo, 18/12/2026), girando
			StripeTransparency = 0.5,
			StripeScaleExtra = 0.015, -- película do degradê 1,5% maior que a de metal (nunca no mesmo tamanho)
			Speed = 0.42,
			ShineFade = 0.85,
			ShineColorMix = 0.7, -- no clarão a película de metal vai até 70% da Fx.ShineColor
		},
		Fx = {
			ShineEvery = 2, -- 19/11/2026 (pedido do usuário; era 4)
			ShineTime = 0.7,
			ShineWidth = 0.35,
			ShineColor = Color3.fromRGB(255, 255, 235),
			SparkleEvery = { 1.2, 2.4 },
			SparkleCount = 6,
			SparkleSize = 0.18, -- tamanho do brilhinho = altura do modelo × isto (0,6 a 3,5 studs)
			SparkleColors = {
				Color3.fromRGB(255, 252, 64),
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(255, 226, 42),
			},
		},
	},
	-- Arco-íris (20/11/2026, pedido do usuário; ícone desenhado por ele): +50% nos atributos, +500% nas moedas/s,
	-- visual de arco-íris andando pelo corpo, como as coisas Prismáticas
	Rainbow = {
		Name = "Arco-íris",
		Color = Color3.fromRGB(255, 120, 220),
		HatchText = "ARCO-ÍRIS!",
		Rainbow = true,
		Order = 2,
		Icon = "Rainbow",
		StatBonus = 0.5,
		GoldBonus = 5,
		DiamondBonus = 5, -- +500% de diamantes máximos (23/11/2026, pedido do usuário)
		Look = {
			PartColor = Color3.fromRGB(255, 160, 220), -- só de reserva (as cores vêm do Rainbow)
			Material = Enum.Material.SmoothPlastic,
			Reflectance = 0.25,
			Tint = Color3.new(1, 1, 1), -- 21/11/2026: branco (cores do brainrot) por baixo do degradê; era (255, 220, 245)
			-- Textura OPACA, a cor vem só da tinta (20/11/2026, bug do usuário): com textura meio transparente, onde dois cubos
			-- se sobrepõem (peito/barriga do Tung, juntas) as duas texturas ficavam uma por cima da outra e a faixa saía mais
			-- escura/de outra cor, e mudava de lugar com a animação
			TextureTransparency = 0,
			-- Spread 0 (20/11/2026, pedido do usuário): o corpo inteiro na MESMA cor, mudando junto. Força 35% menor no
			-- mesmo dia (pedido do usuário; era 0,75). A tinta agora é a cor toda (a peça fica escondida atrás da textura)
			-- 20/11/2026 (pedido do usuário: fraco e escuro nos brainrots de textura escura, como o Tung): a cor forte vem
			-- de um Highlight por cima do modelo inteiro (MutationFxController; HighlightSaturation/HighlightFill = quanto
			-- cobre, 0 = cor chapada), que não depende da textura nem empilha onde os cubos se sobrepõem. A tinta da
			-- textura fica leve (ela escurece). Speed 50% mais rápido (era 0,35)
			-- 21/11/2026 (pedido do usuário, "como um shader"): listras do arco-íris na diagonal, passando pelo corpo
			-- inteiro (Spread = quantas voltas do arco-íris cabem do pé ao alto), cada face na cor do lugar dela
			-- (BrainrotModel.paintRainbow). Sem o Highlight (ele pinta o modelo inteiro de UMA cor só e apagava as
			-- listras; volta pondo HighlightFill/HighlightSaturation); a cor vem só da tinta, mais forte (era 0,25)
			-- 21/11/2026 (mais tarde, pedido do usuário: "o modelo inteiro como uma coisa só"): Stripes = degradê do
			-- arco-íris numa textura por cima de cada face, com a posição medida no MODELO (BrainrotModel.addStripes):
			-- continua de um cubo para o outro. Imagens de tools/paint_rainbow_stripes.py (Sum/Diff; vazias = volta para a
			-- cor por face acima). Direction = para onde o arco-íris anda (diagonal: subindo e para o lado);
			-- Spread = quantas voltas do pé ao alto; Transparency = quanto do brainrot aparece por baixo
			Rainbow = {
				Spread = 1,
				Speed = 0.42, -- 20% mais lento (20/11/2026, pedido do usuário; era 0,525)
				PartSaturation = 0.49,
				TintSaturation = 0.6,
				Stripes = {
					Sum = "rbxassetid://74014548038025", -- assets/ui/mutations/RainbowSum.png
					Diff = "rbxassetid://108878881853528", -- assets/ui/mutations/RainbowDiff.png
					Direction = Vector3.new(1, 1, 0.5),
					Spread = 0.8,
					-- faces só de textura (boca do Bombardiro): sem MaskTransparency = a mesma força da listra do corpo
					-- (13/12/2026, bug do usuário: com 0,25 a boca ficava mais forte que o resto)
					Transparency = 0.55, -- 21/11/2026: 30% mais fraco (pedido do usuário; era 0,35 = 65% de cor, agora 45%)
				},
			},
		},
		EggLook = {
			Tint = Color3.new(1, 1, 1),
			Color = Color3.fromRGB(255, 160, 220),
			Material = Enum.Material.SmoothPlastic,
			Reflectance = 0,
			Transparency = 0.55, -- igual ao degradê dos brainrots (Look.Rainbow.Stripes.Transparency)
			Scale = 1.03,
			Speed = 0.42, -- igual ao Look.Rainbow.Speed
			-- no clarão: a película fica até ShineClear menos transparente e a imagem até 1 + ShineBrighten mais clara
			ShineClear = 0.5,
			ShineBrighten = 0.6,
			BeamColor = Color3.fromRGB(255, 120, 220), -- só de reserva (o feixe gira pelo arco-íris)
			Emoji = "🌈",
		},
		Fx = {
			ShineEvery = 2.5,
			ShineTime = 0.7,
			ShineWidth = 0.35,
			ShineColor = Color3.fromRGB(255, 255, 255),
			SparkleEvery = { 1, 2 },
			SparkleCount = 8,
			SparkleSize = 0.18,
			-- Cada brilhinho de uma cor qualquer do arco-íris (20/11/2026, pedido do usuário: saíam quase brancos);
			-- SparkleColors fica só de reserva
			SparkleRandomHue = true,
			SparkleColors = {
				Color3.fromRGB(255, 80, 110),
				Color3.fromRGB(120, 255, 120),
				Color3.fromRGB(110, 170, 255),
			},
		},
	},
}

-- Ovo Arco-íris (21/11/2026, pedido do usuário: "aquele efeito novo arco-íris dos brainrots no ovo"): a película leva a
-- mesma imagem do degradê
do
	local rainbow = MutationConfig.Mutations.Rainbow
	rainbow.EggLook.Texture = rainbow.Look.Rainbow.Stripes.Sum
	-- Ovo Dourado (18/12/2026): o degradê dourado numa película por cima do metal (o clarão branco continua)
	local golden = MutationConfig.Mutations.Golden
	golden.EggLook.StripeTexture = golden.Look.Stripes.Sum
end

-- Do mais raro para o mais comum (sorteio do ovo e da fusão)
MutationConfig.ByRarity = { "Rainbow", "Golden" }

-- Chance de cada mutação ao abrir QUALQUER ovo (19/11/2026, pedido do usuário: 2% de Dourado). Sorteio no
-- EggService:Grant; a Sorte não mexe nisto
MutationConfig.EggChance = {
	Golden = 0.02,
	Rainbow = 0.003, -- 0,3% (20/11/2026, pedido do usuário)
}

-- Sorteia a mutação de um brainrot que sai de ovo (nil = normal). `multiplier` = rebirths
-- (RebirthConfig.mutationMultiplier; 20/11/2026)
-- `bonus` (26/11/2026, Pó Mutante da Máquina de Vendas) = id → chance somada DEPOIS do multiplicador
function MutationConfig.rollEgg(rng: Random, multiplier: number?, bonus: { [string]: number }?): string?
	if not bonus then
		return MutationConfig.rollWith(MutationConfig.EggChance, rng, multiplier)
	end
	local chances = {}
	for _, id in MutationConfig.ByRarity do
		chances[id] = (MutationConfig.EggChance[id] or 0) * (multiplier or 1) + (bonus[id] or 0)
	end
	return MutationConfig.rollWith(chances, rng)
end

-- O mesmo sorteio com outra tabela de chances (id → chance; 25/11/2026: brainrot pescado, FishConfig.Brainrot)
function MutationConfig.rollWith(chances: { [string]: number }, rng: Random, multiplier: number?): string?
	local roll = rng:NextNumber()
	for _, id in MutationConfig.ByRarity do
		local chance = (chances[id] or 0) * (multiplier or 1)
		if roll < chance then
			return id
		end
		roll -= chance
	end
	return nil
end

-- Brainrot que sai de um ovo COM mutação (ovo Dourado/Arco-íris do campo, 21/11/2026, pedido do usuário): sempre a
-- mutação do ovo, e as mais raras que ela ainda podem sair na chance normal de todo ovo (EggChance × rebirths): ovo
-- Dourado = 0,3% de Arco-íris; ovo Arco-íris = sempre Arco-íris
function MutationConfig.rollMutatedEgg(
	eggMutation: string,
	rng: Random,
	multiplier: number?,
	bonus: { [string]: number }? -- chance somada (Pó Mutante; 26/11/2026)
): string
	local own = MutationConfig.get(eggMutation)
	if not own then
		return eggMutation
	end
	for _, id in MutationConfig.ByRarity do
		local mutation = MutationConfig.Mutations[id]
		if
			mutation.Order > own.Order
			and rng:NextNumber()
				< (MutationConfig.EggChance[id] or 0) * (multiplier or 1) + ((bonus or {})[id] or 0)
		then
			return id
		end
	end
	return eggMutation
end

function MutationConfig.get(id: any): any?
	return if type(id) == "string" then MutationConfig.Mutations[id] else nil
end

-- " ✨"/" 🌈" depois do nome nas lutas e tabelas (08/12/2026: era sempre ✨, até no Arco-íris); sem mutação = ""
function MutationConfig.suffix(id: any): string
	local mutation = MutationConfig.get(id)
	if not mutation then
		return ""
	end
	local emoji = mutation.EggLook and mutation.EggLook.Emoji
	return " " .. (emoji or "✨")
end

-- Mutação do brainrot (dados salvos), ou nil
function MutationConfig.of(brainrot: any): any?
	return if type(brainrot) == "table" then MutationConfig.get(brainrot.Mutation) else nil
end

-- Cor do arco-íris num ponto (0 a 1 = uma volta inteira), com a saturação dada (Look.Rainbow)
function MutationConfig.rainbowColor(position: number, saturation: number): Color3
	return Color3.fromHSV(position % 1, saturation, 1)
end

-- +% nos atributos do brainrot (0 sem mutação)
function MutationConfig.statBonus(brainrot: any): number
	local mutation = MutationConfig.of(brainrot)
	return if mutation then mutation.StatBonus or 0 else 0
end

-- +% nas moedas/s do brainrot (0 sem mutação)
function MutationConfig.goldBonus(brainrot: any): number
	local mutation = MutationConfig.of(brainrot)
	return if mutation then mutation.GoldBonus or 0 else 0
end

-- +% no máximo de diamantes do brainrot (0 sem mutação; Diamonds.max)
function MutationConfig.diamondBonus(brainrot: any): number
	local mutation = MutationConfig.of(brainrot)
	return if mutation then mutation.DiamondBonus or 0 else 0
end

return MutationConfig
]=]
SOURCES["src/shared/Config/RarityConfig.luau"] = [=[
--[[
	RarityConfig — as 7 raridades dos brainrots (e dos itens da Máquina de Vendas), da mais comum à mais rara.

	A última tem o id interno "Secret" (guardado nos saves e nas configs), mas se chama **Prismático** desde
	06/11/2026 (pedido do usuário): Rainbow = true, os textos e o que tem a cor dela ficam em arco-íris
	(Shared/Util/RarityPaint + Client/Controllers/RainbowController).

	StatMultiplier: sem uso desde 05/11/2026 (a raridade já está nos stats base da espécie).
	Income: moedas por segundo que o brainrot rende exposto no terreno (vão para o Cofre).
]]

export type Rarity = {
	Id: string,
	Name: string,
	Order: number, -- 1 = Comum ... 7 = Prismático
	Color: Color3,
	StatMultiplier: number,
	Income: number,
	Rainbow: boolean?, -- Prismático: cor em arco-íris nas telas e no mundo
}

local LIST: { Rarity } = {
	{
		Id = "Common",
		Name = "Comum",
		Order = 1,
		Color = Color3.fromRGB(170, 170, 170),
		StatMultiplier = 1,
		Income = 1,
	},
	{
		Id = "Uncommon",
		Name = "Incomum",
		Order = 2,
		Color = Color3.fromRGB(80, 200, 90),
		StatMultiplier = 1.3,
		Income = 3,
	},
	{
		Id = "Rare",
		Name = "Raro",
		Order = 3,
		Color = Color3.fromRGB(60, 140, 255),
		StatMultiplier = 1.7,
		Income = 6,
	},
	{
		Id = "Epic",
		Name = "Épico",
		Order = 4,
		Color = Color3.fromRGB(170, 80, 230),
		StatMultiplier = 2.2,
		Income = 15,
	},
	{
		Id = "Legendary",
		Name = "Lendário",
		Order = 5,
		Color = Color3.fromRGB(255, 170, 30),
		StatMultiplier = 3,
		Income = 40,
	},
	{
		Id = "Mythic",
		Name = "Mítico",
		Order = 6,
		Color = Color3.fromRGB(255, 60, 90),
		StatMultiplier = 4,
		Income = 100,
	},
	{
		-- Prismático (era "Secreto", preto): arco-íris; Color é o tom parado de quando não dá para animar
		Id = "Secret",
		Name = "Prismático",
		Order = 7,
		Color = Color3.fromRGB(255, 120, 230),
		Rainbow = true,
		StatMultiplier = 5.5,
		Income = 250,
	},
}

local byId: { [string]: Rarity } = {}
for _, rarity in LIST do
	byId[rarity.Id] = rarity
end

local RarityConfig = {
	List = LIST,
}

function RarityConfig.get(id: string): Rarity
	return byId[id] or LIST[1]
end

-- Cor para texto (o arco-íris do Prismático é posto por cima pelo RarityPaint)
function RarityConfig.textColor(id: string): Color3
	return RarityConfig.get(id).Color
end

-- Nome em RichText (texto com várias cores numa linha só, onde não dá para animar): o Prismático sai com cada
-- letra de uma cor do arco-íris
function RarityConfig.richName(id: string, text: string?): string
	local rarity = RarityConfig.get(id)
	local name = text or rarity.Name
	if not rarity.Rainbow then
		return `<font color="#{rarity.Color:ToHex()}">{name}</font>`
	end
	local letters = {}
	local count = utf8.len(name) or #name
	local index = 0
	for _, code in utf8.codes(name) do
		local hue = (index / math.max(1, count)) * 0.85
		index += 1
		table.insert(letters, `<font color="#{Color3.fromHSV(hue, 0.7, 1):ToHex()}">{utf8.char(code)}</font>`)
	end
	return table.concat(letters)
end

return RarityConfig
]=]
SOURCES["src/shared/Config/SizeConfig.luau"] = [=[
--[[
	SizeConfig — o tamanho dos brainrots (12/11/2026, pedido do usuário).

	Cada brainrot tem brainrot.Size = % a mais de tamanho, de 0 a Max (400 desde 12/11/2026; era 200). Não tem barra nem
	como melhorar: vem do ovo do campo e dos ovos de evento (sorteio por EggBands; os outros ovos dão 0) e a fusão mantém
	o da base.

	  - Força: até StatBonusAtMax (+200%) a mais nos stats, proporcional (Shared/Brainrot/BrainrotStats), e o mesmo nas
	    moedas/s do pedestal (Shared/Brainrot/Gold).
	  - Lutas (Torre, Chefão, PvP, evento Arena): os stats são os mesmos de fora (13/11/2026, pedido do usuário; de 12 a
	    13/11 o tamanho valia a metade); só o modelo fica menor (battleModelScale).
	  - Visual: o modelo fica 1 + Size/100 vezes maior (400% = 5x) no time que segue o jogador e no pedestal; na luta,
	    um sexto (BattleVisualShare, battleModelScale: 400% = 1,67x; 14/11/2026, era um quinto). Inimigos da Torre: tamanho
	    de verdade (vale nos stats; TowerRules, 20/11/2026). O Chefão usa o Size da dificuldade (TowerBossConfig), só no
	    visual (a força continua a do TowerBossConfig).
	  - Nome: pelas faixas de Names (Minúsculo até 30%, Pequeno, Médio, Grande, Muito grande, Enorme, Gigante, Golias, Titã).
	  - Ovo do campo: o ovo aparece maior (EggScaleSteps) e não mostra o número.

		SizeConfig.clamp(size)          → 0..Max
		SizeConfig.name(size)           → "Minúsculo" ... "Titã"
		SizeConfig.statMultiplier(size) → 1 a 3 (stats e moedas/s)
		SizeConfig.modelScale(size)     → 1 a 5 (visual do brainrot)
		SizeConfig.battleModelScale(size) → 1 a 1,67 (visual do brainrot nas lutas)
		SizeConfig.eggScale(size)       → 1 a 9,2 (visual do ovo do campo, do ninho do lugar e do ovo na cabeça)
		SizeConfig.followSpread(maior)  → 1 a 3.3 (afastamento dos lados do time que segue)
		SizeConfig.battleHalfWidth(escala) → 0 a 0,5 stud (largura a mais de cada lado na fila das lutas)
		SizeConfig.followBack(tamanho, frente do corpo, lugar) → studs que o do meio do time que segue recua
		SizeConfig.rollEgg(rng)         → tamanho sorteado de um ovo do campo (inteiro)
		SizeConfig.rollEven(rng, mínimo) → inteiro de mínimo a Max, todos com a mesma chance (ovos de evento)
]]

local SizeConfig = {
	Max = 400,
	-- Só dos NPCs (24/11/2026, pedido do usuário: chefes da Torre com 500%). Nenhum brainrot de jogador passa do Max (todo
	-- tamanho salvo passa pelo clamp); as contas de stats, modelo e nome aceitam até NpcMax, com o nome NpcName acima do Max
	-- 05/12/2026: sem teto de verdade (era 500): os chefes do Abismo passam de 500% (+20% a cada chefe depois do andar
	-- 200, AbyssConfig.SizePerBoss)
	NpcMax = 100000,
	-- Na luta o modelo para de crescer neste tamanho (só visual; os chefes do Abismo com 600%+ cobririam o palco)
	BattleVisualMax = 500,
	NpcName = "Colossal",
	StatBonusAtMax = 2, -- +200% nos stats (e nas moedas/s) com o tamanho máximo (200% de tamanho = +100%, como antes)
	-- nas lutas o modelo cresce um sexto do tamanho (só visual; 13/11/2026 um quinto, 14/11/2026 um sexto: pedido do
	-- usuário, o da ponta da fila saía da tela)
	BattleVisualShare = 1 / 6,
	-- Nome pelo tamanho: o primeiro com UpTo >= tamanho (12/11/2026, faixas do usuário; antes eram 6 nomes de 66,7% cada)
	Names = {
		{ Name = "Minúsculo", UpTo = 30 },
		{ Name = "Pequeno", UpTo = 60 },
		{ Name = "Médio", UpTo = 100 },
		{ Name = "Grande", UpTo = 150 },
		{ Name = "Muito grande", UpTo = 200 },
		{ Name = "Enorme", UpTo = 250 },
		{ Name = "Gigante", UpTo = 300 },
		{ Name = "Golias", UpTo = 350 },
		{ Name = "Titã", UpTo = 400 },
	} :: { { Name: string, UpTo: number } },
	-- Sorteio dos ovos com tamanho: Chance de cair na faixa [From, To), de 25 em 25%, cada faixa mais rara que a de baixo.
	-- 12/11/2026 (pedido do usuário, última versão): 85% dos ovos de 0 a 125%. Até 175% cada faixa é 74% da de baixo;
	-- de 175% em diante a queda forte (~60% da anterior) e 0,1% de 325% em diante. 200%+ = 2,46%, média ~66%
	-- (antes: 78% até 125%, 200%+ = 3,9%, média ~80%)
	-- 21/11/2026 (pedido do usuário): 80% de 0 a 125%, 4% de 200%+, 0,7% de 325%+ (máximo 400%)
	EggBands = {
		{ Chance = 0.2673, From = 0, To = 25 },
		{ Chance = 0.1978, From = 25, To = 50 },
		{ Chance = 0.1464, From = 50, To = 75 },
		{ Chance = 0.1083, From = 75, To = 100 },
		{ Chance = 0.0802, From = 100, To = 125 },
		{ Chance = 0.0804, From = 125, To = 150 },
		{ Chance = 0.0595, From = 150, To = 175 },
		{ Chance = 0.0201, From = 175, To = 200 },
		{ Chance = 0.0144, From = 200, To = 225 },
		{ Chance = 0.0086, From = 225, To = 250 },
		{ Chance = 0.0052, From = 250, To = 275 },
		{ Chance = 0.0031, From = 275, To = 300 },
		{ Chance = 0.0017, From = 300, To = 325 },
		{ Chance = 0.0023, From = 325, To = 350 },
		{ Chance = 0.0023, From = 350, To = 375 },
		{ Chance = 0.0024, From = 375, To = 400 },
	},
	-- Escala visual do ovo (no chão, o ninho do lugar e na cabeça/na mão, que têm o MESMO tamanho; 12/11/2026, pedido do
	-- usuário, versão final do dia): a partir de From% de tamanho, cada 1% a mais de tamanho soma Per à escala, e as
	-- faixas vão somando: 1% até 150%, +0,4 (1,4%) até 200%, +0,6 (2%) até 300%, +1 (3%) até 350% e +2 (5%) até 400%.
	-- Resultado: 150% = 2,5x, 200% = 3,2x, 300% = 5,2x, 350% = 6,7x, 400% = 9,2x. Tamanho em studs = EggFieldConfig.EggHeight × isso
	EggScaleSteps = {
		{ From = 0, Per = 0.01 },
		{ From = 150, Per = 0.014 },
		{ From = 200, Per = 0.02 },
		{ From = 300, Per = 0.03 },
		{ From = 350, Per = 0.05 },
	} :: { { From: number, Per: number } },
	-- Lutas (Torre, Chefão, PvP; Client/BattleController): na fila, cada brainrot ocupa BattleHalfWidth studs a mais de
	-- CADA lado por unidade de escala acima de 1 (400% = 1,8x na luta = +0,6 de cada lado). A fila soma as larguras: os
	-- espaços entre um e outro ficam iguais (13/11/2026, pedido do usuário; antes era +40% na distância de cada um; 2
	-- espalhava demais, o da ponta saía da tela)
	BattleHalfWidth = 0.75,
	-- Espécie comprida demais para a fila (16/12/2026, pedido do usuário: o Tralalero novo ficava dentro dos vizinhos):
	-- studs a mais na frente (focinho) e atrás (cauda) dela, × a escala na luta. Só vale quando há vizinho daquele lado
	BattleRoom = {
		TralaleroTralala = { Front = 0.8, Back = 1 }, -- Back era 2.4 e 1.7 (16/12/2026, pedido do usuário: empurrava demais)
	} :: { [string]: { Front: number, Back: number } },
	-- Time que segue o jogador (Client/FollowController; 12/11/2026, pedido do usuário): com algum brainrot do time de
	-- AtLeast% de tamanho para cima, os lugares da esquerda e da direita se afastam Extra (0.6 = 60% mais longe do meio),
	-- para os grandes não se atravessarem. Vale a maior faixa alcançada
	-- 12/11/2026, depois (pedido do usuário): a partir de 150% +60% (40% + 20%), 200% +80% (+20%), 250% +110% (+30%) e
	-- 300% +130% (+20%); era +40% acima de 150% e +65% acima de 300%
	-- 12/11/2026, de novo: 250% +130% (era +110%) e cada 50% depois +20% a mais: 300% +150%, 350% +170%, 400% +190%
	-- 13/11/2026 (pedido do usuário): de 300% para cima +20% a mais, e de 350% para cima mais +20%
	-- Escala do time que segue o dono (× modelScale do tamanho): um pouco menor que no pedestal, para não tampar a câmera.
	-- O brainrot pescado voa da água nesse mesmo tamanho (Client/UI/FishCatchFx; 26/11/2026, pedido do usuário)
	FollowerScale = 0.75,
	-- O do meio (atrás do dono) recua FollowBack.Studs a cada FollowBack.Every% do tamanho DELE (13/11/2026, pedido do
	-- usuário: 1 stud a cada 100%; antes 2 a cada 50%)
	-- Corpo comprido (16/12/2026, pedido do usuário: o Tralalero de 400% atravessava o dono): recua o bastante para sobrar
	-- Gap studs entre a ponta da frente do corpo e o meio do dono. Só conta o que passaria NELE: peças a menos de
	-- BodyHalfWidth do meio e de BodyHeight do chão (o que fica por cima da cabeça dele não importa)
	FollowBack = { Every = 100, Studs = 1, Gap = 3, BodyHalfWidth = 3, BodyHeight = 6.5 },
	FollowSpread = {
		{ AtLeast = 150, Extra = 0.6 },
		{ AtLeast = 200, Extra = 0.8 },
		{ AtLeast = 250, Extra = 1.3 },
		{ AtLeast = 300, Extra = 1.7 },
		{ AtLeast = 350, Extra = 2.1 },
		{ AtLeast = 400, Extra = 2.3 },
	},
}

function SizeConfig.clamp(size: any): number
	return math.clamp(tonumber(size) or 0, 0, SizeConfig.Max)
end

-- Para as contas (stats, modelo, nome): até NpcMax, para os chefes da Torre (jogador nunca passa do Max)
local function anySize(size: any): number
	return math.clamp(tonumber(size) or 0, 0, SizeConfig.NpcMax)
end

function SizeConfig.name(size: any): string
	if anySize(size) > SizeConfig.Max then
		return SizeConfig.NpcName
	end
	local value = SizeConfig.clamp(size)
	for _, entry in SizeConfig.Names do
		if value <= entry.UpTo then
			return entry.Name
		end
	end
	return SizeConfig.Names[#SizeConfig.Names].Name
end

-- Tamanho Titã (a última faixa do Names: acima do UpTo da penúltima, 350%); conquistas do Index (24/11/2026)
function SizeConfig.isTitan(size: any): boolean
	return SizeConfig.clamp(size) > SizeConfig.Names[#SizeConfig.Names - 1].UpTo
end

-- Parte do bônus de stats (0 a StatBonusAtMax)
function SizeConfig.statShare(size: any): number
	return anySize(size) / SizeConfig.Max * SizeConfig.StatBonusAtMax
end

function SizeConfig.statMultiplier(size: any): number
	return 1 + SizeConfig.statShare(size)
end

function SizeConfig.modelScale(size: any): number
	return 1 + anySize(size) / 100
end

-- Escala do modelo nas lutas por turnos (Torre, Chefão, PvP, evento Arena): cada ponto de tamanho vale BattleVisualShare
-- (400% = 1 + 80% = 1,8x). Só visual: os stats na luta são os de sempre.
-- Barras de vida da luta sobem com o tamanho (17/11/2026, pedido do usuário; refeito em 18/11/2026): com 0% a barra
-- fica BarAboveHead studs acima da cabeça do modelo (altura dele na luta) e sobe em linha reta até BarMaxHeight
-- studs acima da base com BarLiftFullAt% de tamanho; acima disso não muda (antes: 7,2 para todos + até 3,5)
SizeConfig.BarMaxHeight = 10.7
SizeConfig.BarAboveHead = 1
SizeConfig.BarLiftFullAt = 300

-- Altura da barra acima da base do modelo; modelHeight = a altura do modelo na luta (studs, já com a escala)
function SizeConfig.battleBarHeight(size: any, modelHeight: number): number
	local low = math.min(SizeConfig.BarMaxHeight, modelHeight + SizeConfig.BarAboveHead)
	local share = math.min(anySize(size) / SizeConfig.BarLiftFullAt, 1)
	return low + (SizeConfig.BarMaxHeight - low) * share
end

function SizeConfig.battleModelScale(size: any): number
	return 1 + math.min(anySize(size), SizeConfig.BattleVisualMax) * SizeConfig.BattleVisualShare / 100
end

function SizeConfig.eggScale(size: any): number
	local value = SizeConfig.clamp(size)
	local steps = SizeConfig.EggScaleSteps
	local scale = 1
	for index, step in steps do
		local stop = if steps[index + 1] then steps[index + 1].From else math.huge
		if value <= step.From then
			break
		end
		scale += (math.min(value, stop) - step.From) * step.Per
	end
	return scale
end

-- Lutas: quantos studs a mais o brainrot ocupa de cada lado na fila, pela escala do modelo na luta (0 = normal)
function SizeConfig.battleHalfWidth(scale: number): number
	return math.max(0, scale - 1) * SizeConfig.BattleHalfWidth
end

-- Lutas: studs a mais que a espécie pede na frente e atrás dela na fila (BattleRoom; 0, 0 = nenhum)
function SizeConfig.battleRoom(species: string, scale: number): (number, number)
	local room = SizeConfig.BattleRoom[species]
	if not room then
		return 0, 0
	end
	return room.Front * scale, room.Back * scale
end

-- Quantos studs o do meio do time que segue (atrás do dono) recua pelo próprio tamanho (FollowBack). reach = quanto o
-- corpo dele avança para a frente, e place = a distância normal do lugar dele até o dono
function SizeConfig.followBack(size: any, reach: number, place: number): number
	local back = SizeConfig.FollowBack
	return math.max(math.floor(SizeConfig.clamp(size) / back.Every) * back.Studs, reach + back.Gap - place)
end

-- Quanto os lugares dos lados do time que segue se afastam, pelo maior tamanho do time (1 = normal)
function SizeConfig.followSpread(largest: any): number
	local size = SizeConfig.clamp(largest)
	local extra = 0
	for _, step in SizeConfig.FollowSpread do
		if size >= step.AtLeast then
			extra = math.max(extra, step.Extra)
		end
	end
	return 1 + extra
end

-- minimum (opcional; 13/11/2026): só as faixas de minimum para cima, com as mesmas chances entre elas (ex.: 125 =
-- 42% de 125–150%, 31% de 150–175%...). A faixa onde o mínimo cai no meio é cortada nele, com a chance proporcional
-- ao pedaço que sobra (ex.: 80 = 80–100% com 4/5 da chance da faixa 75–100%; Ovo da Natureza)
function SizeConfig.rollEgg(rng: Random, minimum: number?): number
	local bands = {}
	local total = 0
	local floor = minimum or 0
	for _, candidate in SizeConfig.EggBands do
		if candidate.From >= floor then
			table.insert(bands, candidate)
			total += candidate.Chance
		elseif candidate.To > floor then
			local share = (candidate.To - floor) / (candidate.To - candidate.From)
			local cut = { Chance = candidate.Chance * share, From = math.ceil(floor), To = candidate.To }
			table.insert(bands, cut)
			total += cut.Chance
		end
	end
	if #bands == 0 then
		return SizeConfig.clamp(minimum)
	end
	local roll = rng:NextNumber() * total
	local band = bands[#bands]
	for _, candidate in bands do
		if roll < candidate.Chance then
			band = candidate
			break
		end
		roll -= candidate.Chance
	end
	-- Inteiro dentro da faixa (a última inclui o Max)
	local top = if band == bands[#bands] then band.To else band.To - 1
	return rng:NextInteger(band.From, top)
end

-- Tamanho sorteado de 0 a Max levado para floor..Max (16/12/2026, Ovo de Diamante): 0 vira floor, Max fica Max e o
-- meio estica junto, então as faixas e as chances do sorteio são as mesmas, só começando no floor
function SizeConfig.fromFloor(size: number, floor: number?): number
	if not floor or floor <= 0 then
		return size
	end
	local max = SizeConfig.Max
	return math.floor(floor + math.clamp(size, 0, max) * (max - floor) / max + 0.5)
end

-- Ovos de evento/prêmio (14/11/2026, pedido do usuário: "100% aleatório, acima de 80, sem nenhum peso"): qualquer
-- inteiro de `minimum` a Max com a mesma chance (sem as faixas do EggBands)
function SizeConfig.rollEven(rng: Random, minimum: number?): number
	local floor = math.floor(SizeConfig.clamp(minimum))
	return rng:NextInteger(floor, SizeConfig.Max)
end

-- Faixas com peso (06/12/2026, Lixeira): sorteia a faixa pelo Weight e um inteiro de From a To dentro dela, com a
-- mesma chance
function SizeConfig.rollWeighted(rng: Random, bands: { { From: number, To: number, Weight: number } }): number
	local total = 0
	for _, band in bands do
		total += band.Weight
	end
	local pick = rng:NextNumber() * total
	local chosen = bands[#bands]
	for _, band in bands do
		if pick < band.Weight then
			chosen = band
			break
		end
		pick -= band.Weight
	end
	return SizeConfig.clamp(rng:NextInteger(chosen.From, chosen.To))
end

return SizeConfig
]=]
SOURCES["src/shared/Config/SkillConfig.luau"] = [=[
--[[
	SkillConfig — a árvore de skills (pedido do usuário, 05/11/2026; refeita em 06/11/2026; regras em
	Shared/Skills/SkillRules).

	Três árvores, uma por aba (Client/SkillTreeController): o símbolo no centro e as skills em roda, TODAS liberadas
	desde o começo (não há mais linhas de pré-requisito):
	  Economy   (💰) — mochila, valor das tralhas, Cofre e multiplicador de moedas
	  Player    (🏃) — o jogador: Vida, pulo, velocidade, lentidão das tralhas e dos ovos
	  Brainrots (⚔️) — os brainrots na luta: dano, Vida, Velocidade, escudo, crítico, roubo de vida e armadura

	Cada skill:
	  Id, Name, Icon (emoji), Description ("{v}" = o valor somado até o nível, formatado pelo Unit)
	  Unit    → "Percent" (0.4 = +40%), "Reduction" (0.15 = 15%, sem o "+"), "Number" (+20) ou nil (sem número; ex.: teleporte)
	  Effect  → { Type, Value? } (tipos em SkillRules; Value só nos que não somam, como o Teleport)
	  Ranks   → um { custo em 💎, valor, tipo? } por nível (o tipo, quando há, troca o Effect só daquele nível: ex. o
	            nível 4 do Couro grosso é BrainrotArmor; esses valores não entram no "{v}"). Um nível só = skill de um ponto (cristal embaixo);
	            vários = compra várias vezes ("3/10" embaixo). Os valores dos níveis SOMAM.

	Antes (05/11) eram nós repetidos ligados por linhas ("Cofre maior", "Cofre reforçado"...); cada grupo virou uma
	skill com níveis, com os mesmos valores e preços. Os nós finais (Magnata, Lenda do Coliseu) viraram o último nível
	de Moedas e de Ataque/Vida/Velocidade. A migração 7 devolveu os diamantes de quem tinha skills antigas.
]]

export type Node = {
	Id: string,
	Name: string,
	Icon: string,
	Description: string,
	Unit: string?,
	Effect: { Type: string, Value: any? },
	Ranks: { { any } }, -- { custo, valor, tipo? }
	RankText: { [number]: string }?, -- frase a mais na descrição a partir do nível
	-- Skill infinita ligada a uma melhoria do UpgradeConfig (16/12/2026, pedido do usuário: a melhoria do Cofre saiu do
	-- menu do Cofre e veio para cá). Ranks vazio; o nível fica em data.Upgrades[Upgrade] e a compra é "BuyUpgrade".
	-- "{v}" = o que já comprou de base.
	Upgrade: string?,
}
export type Tree = { Id: string, Name: string, Icon: string, Color: Color3, Nodes: { Node } }

local SkillConfig = {
	Currency = "Diamonds",

	Trees = {
		{
			Id = "Economy",
			Name = "Economia",
			Icon = "💰",
			Color = Color3.fromRGB(255, 200, 60),
			Nodes = {
				{
					Id = "Vault",
					Name = "Cofre maior",
					Icon = "💰",
					Description = "O Cofre guarda {v} a mais.",
					Unit = "Percent",
					Effect = { Type = "VaultCapPercent" },
					Ranks = {
						-- 04/12/2026 (pedido do usuário): do nível 2 em diante o preço dobrou (era 50, 80, 110... 4800)
						{ 30, 0.4 },
						{ 100, 0.6 },
						{ 160, 0.8 },
						{ 220, 1 },
						{ 260, 1.2 },
						{ 300, 1.5 },
						{ 400, 2 },
						{ 440, 2.3 },
						{ 520, 2.5 },
						{ 700, 3.5 },
						-- 12/11/2026 (pedido do usuário): +10 níveis; o valor sobe parecido (+0,3 a +0,5 por nível) e o preço
						-- ×1,3 a cada nível (antes subia ~×1,2)
						{ 900, 3.8 },
						{ 1200, 4.1 },
						{ 1500, 4.4 },
						{ 2000, 4.7 },
						{ 2600, 5 },
						{ 3400, 5.3 },
						{ 4400, 5.6 },
						{ 5800, 5.9 },
						{ 7400, 6.2 },
						{ 9600, 7 },
					},
				},
				{
					-- 16/12/2026 (pedido do usuário): a melhoria do Cofre (era no menu do Cofre, E) virou skill infinita aqui,
					-- igual à de antes (mesmos preços e valores do UpgradeConfig "Vault"); só o número do nível embaixo
					Id = "VaultBase",
					Name = "Cofre",
					Icon = "💰",
					Description = "O Cofre guarda {v} moedas a mais.",
					Unit = "Number",
					Effect = { Type = "Upgrade" },
					Upgrade = "Vault",
					Ranks = {},
				},
				{
					Id = "Bag",
					Name = "Mochila maior",
					Icon = "🎒",
					Description = "Carrega {v} tralhas a mais.",
					Unit = "Number",
					Effect = { Type = "BackpackBonus" },
					-- 07/11/2026: preços novos, 4 níveis; 13/11/2026 (pedido do usuário): +2 níveis bem mais caros
					Ranks = { { 50, 1 }, { 150, 1 }, { 500, 2 }, { 1000, 2 }, { 5000, 2 }, { 15000, 3 } },
				},
				{
					Id = "Junk",
					Name = "Tralha valiosa",
					Icon = "🥫",
					-- 07/11/2026 (pedido do usuário): todas as raridades, +10 por nível; 12/11/2026: +60 por nível (+50 em cada);
					-- depois (mesmo dia): cada nível dá 20 a mais que o anterior (60, 80 … 180) e 2 níveis a mais
					-- 13/11/2026: 10 níveis (até +240)
					-- 17/11/2026: o valor cresce com a raridade (JunkConfig.SkillCoinsFactor: Comum ×1 … Lendária ×13,3)
					Description = "Tralhas comuns valem {v} moedas a mais.",
					Unit = "Number",
					NoPlus = true, -- 16/11/2026, pedido do usuário: "valem 60 moedas a mais", sem "+"
					Effect = { Type = "JunkFlatCoins" },
					Ranks = {
						{ 30, 60 },
						{ 60, 80 },
						{ 90, 100 },
						{ 150, 120 },
						{ 220, 140 },
						{ 300, 160 },
						{ 400, 180 },
						-- 13/11/2026 (pedido do usuário): +3 níveis na mesma toada (o preço sobe 20 a mais a cada nível)
						{ 520, 200 },
						{ 660, 220 },
						{ 820, 240 },
						-- 17/11/2026 (pedido do usuário): +5 níveis, do 11 (1.500 💎, +400) ao 15 (10.000 💎, +1000); preço
						-- ~×1,6 por nível e valor +150 por nível
						{ 1500, 400 },
						{ 2400, 550 },
						{ 3900, 700 },
						{ 6200, 850 },
						{ 10000, 1000 },
					},
				},
				{
					Id = "Coins",
					Name = "Moedas",
					Icon = "💰",
					Description = "Ganha {v} a mais de moedas.",
					Unit = "Percent",
					Effect = { Type = "CoinBonus" },
					-- 12/11/2026 (pedido do usuário): preços 75, 250, 800, 2.000, 5.000 (eram 50, 100, 150, 250, 650)
					-- 13/11/2026 (pedido do usuário): +2 níveis bem mais caros (15.000 e 40.000); depois (mesmo dia) níveis 5–7 por
					-- 4.000, 9.000 e 15.000 (eram 5.000, 15.000 e 40.000)
					Ranks = {
						{ 75, 0.5 },
						{ 250, 0.5 },
						{ 800, 1 },
						{ 2000, 1 },
						{ 4000, 1.5 },
						{ 9000, 1.5 },
						{ 15000, 2 },
					},
				},
				{
					Id = "RareJunk",
					Name = "Caçador de raras",
					Icon = "💎",
					-- 07/11/2026 (pedido do usuário): % no valor de todas as tralhas (+20%, +30%, +50%). 12/11/2026: +5 níveis,
					-- cada um +20% a mais que o anterior (70% … 150%); preços refeitos no mesmo dia (pedido do usuário: o
					-- último custa 10K): ~×2,08 a cada nível, de 60 a 10.000
					-- 14/11/2026 (pedido do usuário): 10 níveis até +1000% (eram 8, até +650%), com +170% e +180% nos
					-- novos; os 6 primeiros iguais e daí ~×1,6 por nível até o 10º custar 15K (o 7º era 4.800 e o 8º 10.000)
					Description = "Todas as tralhas valem {v} a mais.",
					Unit = "Percent",
					Effect = { Type = "JunkValuePercent" },
					Ranks = {
						-- 17/11/2026 (pedido do usuário): começa em +30% e chega a +1500% (era +20% … +1000%): cada nível × 1,5
						{ 60, 0.3 },
						{ 125, 0.45 },
						{ 260, 0.75 },
						{ 540, 1.05 },
						{ 1100, 1.35 },
						{ 2300, 1.65 },
						{ 3800, 1.95 },
						{ 6000, 2.25 },
						{ 9500, 2.55 },
						{ 15000, 2.7 },
					},
				},
			},
		},
		{
			Id = "Player",
			Name = "Jogador",
			Icon = "🏃",
			Color = Color3.fromRGB(80, 200, 255),
			Nodes = {
				{
					Id = "Health",
					Name = "Vida",
					Icon = "❤️",
					Description = "Você tem {v} de Vida a mais (começa com 100).",
					Unit = "Number",
					Effect = { Type = "MaxHealthBonus" },
					Ranks = { { 500, 20 }, { 2500, 30 }, { 10000, 50 } }, -- 21/11/2026 (pedido do usuário): eram 40, 80, 150
				},
				{
					Id = "Jump",
					Name = "Pulo alto",
					Icon = "🦘",
					Description = "Pula {v} mais alto.",
					Unit = "Percent",
					Effect = { Type = "JumpBonus" },
					-- 06/12/2026 (pedido do usuário): pulo duplo virou de todo mundo; os 2 níveis são +15% e +20% de ALTURA
					-- (somam: 35% no nível 2; CharacterService converte em força de pulo). Era +25% e pulo duplo
					Ranks = { { 400, 0.15 }, { 5000, 0.2 } },
				},
				{
					Id = "Boots",
					Name = "Botas velozes",
					Icon = "👢",
					-- 12/11/2026 (pedido do usuário): 3 níveis de +5%, valendo também dentro do Coliseu (era 1 nível de +30%
					-- só fora dele)
					Description = "Anda {v} mais rápido, em qualquer lugar (também no Coliseu).",
					Unit = "Percent",
					Effect = { Type = "SpeedBonus" },
					Ranks = { { 1000, 0.05 }, { 7000, 0.05 }, { 25000, 0.05 } },
				},
				{
					Id = "StrongBack",
					Name = "Costas fortes",
					Icon = "💪",
					-- 06/11/2026 (pedido do usuário): % da lentidão total, não mais pontos por tralha
					Description = "Reduz a lentidão causada pelas tralhas em {v}.",
					Unit = "Reduction",
					Effect = { Type = "JunkSlowReduction" },
					Ranks = { { 200, 0.15 }, { 500, 0.15 }, { 2000, 0.2 }, { 5000, 0.2 } }, -- metade do preço (07/11/2026)
				},
				{
					-- 12/11/2026 (pedido do usuário): no lugar do "Teleporte: Ovos". Tira uma % DA lentidão do ovo do campo
					-- (75% de lentidão com 6% a menos = 70,5%, não 69%; EggFieldConfig.carrySlow)
					Id = "EggCarry",
					Name = "Ovo leve",
					Icon = "🥚",
					Description = "Reduz a lentidão causada pelos ovos em {v}.",
					Unit = "Reduction",
					Effect = { Type = "EggSlowReduction" },
					Ranks = { { 1000, 0.06 }, { 8000, 0.06 }, { 20000, 0.06 } }, -- 21/11/2026 (pedido do usuário): eram 500, 2K, 6K
				},
				{
					-- 18/11/2026 (pedido do usuário): +10 lugares de brainrot por nível (SkillRules.inventoryCapacity)
					Id = "BrainrotSpace",
					Name = "Inventário maior",
					Icon = "📦",
					Description = "Cabem {v} brainrots a mais no inventário.",
					Unit = "Number",
					NoPlus = true,
					Effect = { Type = "InventoryBonus" },
					-- 07/12/2026 (pedido do usuário): até o nível 10, o 10 por 500K (6 a 9 subindo ~45% por nível)
					Ranks = {
						{ 1000, 10 },
						{ 7000, 10 },
						{ 20000, 10 },
						{ 40000, 10 },
						{ 80000, 10 },
						{ 120000, 10 },
						{ 170000, 10 },
						{ 240000, 10 },
						{ 350000, 10 },
						{ 500000, 10 },
					},
				},
			},
		},
		{
			Id = "Brainrots",
			Name = "Brainrots",
			Icon = "⚔️",
			Color = Color3.fromRGB(255, 90, 110),
			Nodes = {
				{
					Id = "BrAtk",
					Name = "Garras afiadas",
					Icon = "⚔️",
					Description = "Seus brainrots causam {v} a mais de dano.",
					Unit = "Percent",
					Effect = { Type = "BrainrotAtk" },
					Ranks = { { 150, 0.06 }, { 1500, 0.06 }, { 5000, 0.08 }, { 15000, 0.1 } }, -- 07/11/2026
				},
				{
					Id = "BrHp",
					Name = "Couro grosso",
					Icon = "🛡️",
					-- 07/11/2026: preços novos e o nível 4 = 8% menos dano (era a skill "Armadura", que saiu)
					-- 13/11/2026 (pedido do usuário): a frase do nível 4 só aparece a partir dele (RankText), não em todo nível
					Description = "Seus brainrots têm {v} a mais de Vida.",
					RankText = { [4] = "Também levam 8% menos dano." },
					Unit = "Percent",
					Effect = { Type = "BrainrotHp" },
					Ranks = { { 150, 0.08 }, { 1500, 0.12 }, { 5000, 0.1 }, { 10000, 0.08, "BrainrotArmor" } },
				},
				{
					Id = "BrSpd",
					Name = "Patas ligeiras",
					Icon = "⚡",
					-- 07/11/2026: as mesmas % e preços das Garras afiadas e um nível 5 com arrancada (+20% de Velocidade até o
					-- fim do 1º turno de cada brainrot; ícone StatusConfig.SpdUp)
					-- 13/11/2026 (pedido do usuário): a frase do nível 5 só aparece a partir dele (RankText), não em todo nível
					Description = "Seus brainrots têm {v} a mais de Velocidade.",
					RankText = { [5] = "Começam a luta com +20% de Velocidade até o fim do 1º turno." },
					Unit = "Percent",
					Effect = { Type = "BrainrotSpd" },
					Ranks = {
						{ 150, 0.06 },
						{ 1500, 0.06 },
						{ 5000, 0.08 },
						{ 15000, 0.1 },
						{ 25000, 0.2, "BrainrotRush" },
					},
				},
				{
					Id = "BrShield",
					Name = "Casca dura",
					Icon = "🐢",
					Description = "Seus brainrots começam a luta com um escudo de {v} da Vida.",
					Unit = "Percent",
					Effect = { Type = "BrainrotShield" },
					Ranks = { { 500, 0.02 }, { 8000, 0.08 } }, -- 07/11/2026
				},
				{
					Id = "BrCrit",
					Name = "Olho de águia",
					Icon = "🎯",
					Description = "Seus brainrots têm {v} de chance a mais de golpe crítico.",
					Unit = "Percent",
					Effect = { Type = "BrainrotCrit" },
					Ranks = { { 5000, 0.1 } },
				},
				{
					Id = "BrLife",
					Name = "Mordida vampira",
					Icon = "🦇",
					Description = "Seus brainrots curam {v} do dano que causam.",
					Unit = "Percent",
					Effect = { Type = "BrainrotLifesteal" },
					Ranks = { { 4000, 0.06 } },
				},
				{
					Id = "BrXp",
					Name = "Treino puxado",
					Icon = "📚",
					Description = "Seus brainrots ganham {v} a mais de XP.",
					Unit = "Percent",
					Effect = { Type = "BrainrotXp" },
					Ranks = { { 250, 0.15 }, { 1000, 0.15 }, { 3000, 0.2 }, { 10000, 0.5 } }, -- 13/11/2026 (era 100 e 800 nos 2 primeiros)
				},
			},
		},
	} :: { Tree },
}

local byId: { [string]: Node } = {}
local treeOf: { [string]: Tree } = {}
for _, tree in SkillConfig.Trees do
	for _, node in tree.Nodes do
		byId[node.Id] = node
		treeOf[node.Id] = tree
	end
end

-- Lembrete das Skills (13/11/2026, pedido do usuário; Client/Controllers/SkillNudgeController): depois do tutorial,
-- FirstWait segundos sem comprar nenhuma skill → o ícone "Skills" chacoalha Shakes vezes em ShakeSpan segundos, e de
-- novo a cada Repeat segundos. Abriu a janela e não comprou → espera AfterOpen e volta a cada Repeat. Comprou → para
-- (e conta FirstWait de novo a partir da compra).
SkillConfig.Nudge = {
	FirstWait = 180,
	Repeat = 15,
	AfterOpen = 90,
	Shakes = 3,
	ShakeSpan = 2,
	-- Só chacoalha para quem comprou até esta quantidade de skills diferentes (14/11/2026, pedido do usuário)
	MaxSkillsOwned = 2,
}

function SkillConfig.get(id: string): Node?
	return byId[id]
end

function SkillConfig.treeOf(id: string): Tree?
	return treeOf[id]
end

return SkillConfig
]=]
SOURCES["src/shared/Config/SpeciesConfig.luau"] = [=[
--[[
	SpeciesConfig — as espécies de brainrot (gerado a partir de docs/brainrots-design.md).

	Stat no nível N = (Base + Growth × (N − 1)) × (1 + bônus das estrelas: 25%, 50%, 100%) × (1 + talento %)
	Base = stats no nível 1, já com a raridade (05/11/2026, pedido do usuário: Tung Tung Tung Sahur = Vida 1600, Ataque 300,
	Velocidade 150, o MAIOR Ataque de todos; os outros na mesma proporção). 08/11/2026: Vida × 8 em todas as espécies, junto
	com o dano novo (CombatConfig.DamageMin/DamageMax). "Atk" é o Ataque.
	(conta em Shared/Brainrot/BrainrotStats). Role: Tank, Fighter, Attacker, Speedy.

	Passiva: Name e Description são o texto da tela; Effects é a regra que o motor de luta usa
	(Server/Combat/BattleEngine). Cada efeito é de um dos 15 tipos (Crit, ExtraAttack, AttackPattern,
	Stun, Burn, Debuff, Lifesteal, Dodge, DamageReduction, Reflect, Shield, HealPerTurn, AttackStacking,
	Initiative, Revive); o que cada parâmetro faz está em docs/design-etapas-6-8.md, parte 2.
	Porcentagens em fração (0.15 = 15%). O brainrot usa os Effects da espécie em brainrot.Passive
	(muda na fusão "Transferir habilidade").
]]

-- Um passo do AttackPattern (o ataque nº k usa Pattern[k])
export type PatternStep = {
	Multiplier: number?,
	Hits: number?,
	HealPercent: number?,
	StunTurns: number?,
	Crit: boolean?,
	SameTarget: boolean?, -- Hits: todos no mesmo alvo (se ele cair, os golpes acabam)
	FinalMultiplier: number?, -- Hits: multiplicador do último golpe
	Fx: string?, -- animação especial na luta (ver BattleController)
	AllTargets: boolean?, -- acerta todos os inimigos
	Debuff: { Stat: string, Percent: number, Turns: number }?, -- enfraquece cada alvo que acertou e ficou de pé
	-- Agarra (Glorbo, 13/11/2026): acertou e o alvo ficou de pé → arrasta ele na boca até o próprio lugar e cada aliado
	-- vivo faz o ataque normal do turno nele (com as habilidades que saírem); depois solta. Só na luta por turnos (Torre, Chefão, PvP); na Arena e na briga fica só o golpe
	Grab: boolean?,
	-- Com até SoloFinish aliados vivos no fim da mordida, quem mordeu dá um ataque básico no alvo antes de soltar
	-- (Glorbo, 28/11/2026)
	SoloFinish: number?,
	-- THUMP do Morangofanto (16/12/2026): dano = esta fração da Vida máxima de quem bate, no lugar do Ataque
	OwnHpDamage: number?,
	Bury: boolean?, -- o alvo fica enterrado no chão enquanto durar o atordoamento do passo (só o visual)
	BreakShield: boolean?, -- quebra o escudo inteiro antes do dano, que vai todo na Vida (Morangofanto, 16/12/2026)
}

export type Effect = {
	Type: string,
	Chance: number?,
	Multiplier: number?,
	Turns: number?,
	Percent: number?,
	Stat: string?, -- Debuff: "Atk" ou "Spd"
	AtStart: boolean?, -- Debuff: vale para todos os inimigos no início da luta
	Global: boolean?, -- Debuff: Turns conta os turnos de todos ("turnos globais"), não os do alvo (luta por turnos)
	Replace: boolean?, -- ExtraAttack com Chance: quando sai, é o ataque do turno, no lugar do golpe (Tralalero)
	AllTargets: boolean?, -- ExtraAttack: acerta todos os inimigos
	Falloff: number?, -- ExtraAttack com AllTargets: cada alvo além do primeiro leva essa fração a menos que o anterior
	Fx: string?, -- ExtraAttack: animação especial na luta (ver BattleController)
	Pattern: { PatternStep }?,
	Repeat: boolean?,
	CounterPercent: number?, -- Dodge: contra-ataque com essa fração do Ataque
	NextAttackBonus: number?, -- Dodge: bônus no próximo ataque principal depois de esquivar
	Miss: boolean?, -- Dodge: a tela mostra "ERROU!" em vez de "ESQUIVOU!"
	SpeedBonus: number?,
	PerTurn: number?,
	Max: number?,
	Uses: number?,
	Every: number?, -- TeamHeal e TimeStop: a cada quantos ataques
	Actions: number?, -- TimeStop: golpes com o tempo parado
	Threshold: number?, -- Execute: fração da Vida do alvo
	Chain: number?, -- ExtraAttack: máximo de extras seguidos no turno
	BreakDamage: number?, -- (sem uso desde 16/11/2026)
	BreakHpDamage: number?, -- Shield: fração da Vida máxima de quem tinha o escudo, quando ele estoura
	Vulnerable: number?, -- Stun: dano extra recebido enquanto atordoado
	Fury: number?, -- Revive: +Ataque ao voltar
	Recharges: number?, -- FirstDodge: quantas vezes um crítico recarrega a esquiva na mesma luta
	Limit: number?, -- DodgeRiposte: revides por luta (16/11/2026)
	SuperBossShare: number?, -- DodgeRiposte/Poison: fração do dano do revide/veneno contra Super chefe (18/11/2026)
	ArenaFreeze: number?, -- DodgeRiposte: na Arena, segundos em que quem levou o revide fica congelado (18/11/2026)
	StunTurns: number?, -- DodgeRiposte/FirstHitGuard: turnos de atordoamento em quem levou o revide
	OwnMaxHp: boolean?, -- TeamShield/TeamShieldEvery: escudo pela Vida máxima de CADA aliado (sem isto: a de quem usa)
	-- LowHpRush (Pot Hotspot): Thresholds = marcas de Vida (StarThresholds = as marcas com 1, 2 e 3 estrelas);
	-- HurtCharge (Ballerina): Multiplier no próximo ataque
	Thresholds: { number }?,
	StarThresholds: { { number } }?,
	-- Soma por estrela num número que não cresce com os +50% (PassivePower; Cappuccino: { Recharges = 1 } = +1 recarga por ★)
	StarAdd: { [string]: number }?,
	NoShieldMultiplier: number?, -- ShieldHunter: dano em quem está sem escudo
	ShieldMultiplier: number?, -- ShieldHunter: dano em quem tem escudo
	-- Bubble (Bolha, 26/11/2026): prende o primeiro inimigo numa bolha (atordoado até levar um golpe); PopBonus = fração
	-- do dano do golpe que estoura (contado sem a redução de dano do alvo, 11/12/2026), a mais, em dano verdadeiro
	-- (cresce com as estrelas). Desde 29/11/2026 sai pelas
	-- cargas, igual à Mordida Suculenta (Need abaixo): começa com StartCharges, cada golpe levado dá uma, com Need o
	-- próximo ataque é a bolha e gasta todas
	StartCharges: number?,
	PopBonus: number?,
	-- Arena: a bolha dura ArenaSeconds e só estoura no fim, com PopBonus × todo o dano levado dentro dela (26/11/2026)
	ArenaSeconds: number?,
	-- HitCharge (Mordida Suculenta do Glorbo, 28/11/2026): cada golpe levado dá uma carga, até Need; com Need, o próximo
	-- ataque é o Step (um passo do AttackPattern) e gasta todas. Evento "Charges" = bolinhas em cima do nome na luta
	Need: number?,
	Step: PatternStep?,
	-- TwinStrike (Morbura, 23/12/2026, pedido do usuário): todo ataque básico vira 2 golpes no mesmo alvo, com
	-- CombatConfig.TwinStrike.Gap s entre eles, cada um com HitShare × o Ataque (cresce com as estrelas). Os dois contam como
	-- ataque básico: crítico, veneno, Jakalopita, Julgamento de Eyros inteiro... em cada um
	HitShare: number?,
}

export type Species = {
	Id: string,
	Name: string,
	Rarity: string,
	Role: string,
	Description: string,
	Base: { Hp: number, Atk: number, Spd: number },
	Growth: { Hp: number, Atk: number, Spd: number },
	-- ArenaDescription: o texto da "Versão da arena" na mochila (13/11/2026; turnos viram segundos, PassiveText)
	Passive: { Name: string, Description: string, ArenaDescription: string?, Fx: string?, Effects: { Effect } },
	Shout: string,
	DevOnly: boolean?, -- só pelo botão DEV (DEV_COPIES): fora da List e do Index
	Soon: boolean?, -- ainda sem jeito de pegar: não conta para completar o Index (IndexConfig)
}

local LIST: { Species } = {
	{
		Id = "BlueberriniOctopussini",
		Name = "Blueberrini Octopussini",
		Rarity = "Epic", -- 18/11/2026 (pedido do usuário): era Comum
		Role = "Fighter",
		Description = "Polvo-mirtilo que vive no fundo do mar entre corais e bolhas, e mancha tudo de roxo.",
		-- 18/11/2026 (pedido do usuário; média dos Épicos: Vida 792, Ataque 68, Velocidade 76): Vida 150%, Ataque ~80%
		-- (baixo), Velocidade 50%; o crescimento por nível na mesma proporção. Era Vida 360, Ataque 40, Velocidade 25
		Base = { Hp = 1190, Atk = 55, Spd = 38 },
		Growth = { Hp = 14.7, Atk = 5.3, Spd = 2.3 },
		Passive = {
			Name = "Tentáculos",
			-- 18/11/2026 (pedido do usuário): habilidade nova (era 15% de chance de prender por 1 turno, +15% de dano
			-- preso). FirstHitGuard: BattleEngine (strike, 6b) e BrawlSkills; o revide toca o "spell" (BlockAnimConfig
			-- Counter). StunTurns não cresce com estrela (PassivePower); a redução também não, só o revide
			Description = "Começa a partida com {1.Percent} de redução de dano até levar o primeiro golpe.\n\nO primeiro golpe que levar na partida, revida com {1.Multiplier} do seu ataque e atordoa o atacante por {1.StunTurns} turnos.",
			ArenaDescription = "Começa a partida com {1.Percent} de redução de dano até levar o primeiro golpe.\n\nO primeiro golpe que levar na partida, revida com {1.Multiplier} do seu ataque e atordoa o atacante por {1.StunTurns:s}.",
			-- Sem Fx (18/11/2026, pedido do usuário: o "Ink" roxo era feio); só a animação "spell" no revide
			Effects = {
				-- ArenaFreeze (18/11/2026): na Arena quem bateu fica congelado o tempo do "spell" (0,6 s), como no parry do
				-- Cappuccino, e depois leva o atordoamento
				{ Type = "FirstHitGuard", Percent = 0.5, Multiplier = 1, StunTurns = 2, ArenaFreeze = 0.6 },
			},
		},
		Shout = "Blueberrini octopussini!",
	},
	{
		Id = "GraipussiMedussi",
		Name = "Graipussi Medussi",
		Rarity = "Common",
		Role = "Speedy",
		Description = "Água-viva feita de um cacho de uvas que dá choquinho em quem tenta comer uma.",
		Base = { Hp = 280, Atk = 40, Spd = 40 },
		Growth = { Hp = 3.6, Atk = 3.7, Spd = 2 },
		Passive = {
			Name = "Choque de Uva",
			Description = "{1.Chance} de chance de dar um choque que atordoa o inimigo.",
			ArenaDescription = "{1.Chance} de chance de atordoar o alvo por {1.Turns:s}.",
			Fx = "Zap",
			Effects = {
				{ Type = "Stun", Chance = 0.15, Turns = 1 },
			},
		},
		Shout = "Graipussi medussi!",
	},
	{
		Id = "ZibraZubraZibralini",
		Name = "Zibra Zubra Zibralini",
		Rarity = "Common",
		Role = "Speedy",
		Description = "Zebra com corpo de melancia que galopa pela savana espalhando sementes.",
		Base = { Hp = 280, Atk = 40, Spd = 40 },
		Growth = { Hp = 3.5, Atk = 3.9, Spd = 1.9 },
		Passive = {
			Name = "Galope",
			Description = "{1.Chance} de chance de esquivar. Depois de esquivar, o próximo golpe dá +{1.NextAttackBonus}.",
			Fx = "Gallop",
			Effects = {
				{ Type = "Dodge", Chance = 0.15, NextAttackBonus = 0.2 },
			},
		},
		Shout = "Zibra zubra zibralini!",
	},
	{
		Id = "PenguinoCocosino",
		Name = "Penguino Cocosino",
		Rarity = "Common",
		Role = "Tank",
		Description = "Pinguim que se mudou para dentro de um coco para fugir do frio e agora reclama do calor.",
		Base = { Hp = 440, Atk = 35, Spd = 20 },
		Growth = { Hp = 5.6, Atk = 3.3, Spd = 0.8 },
		Passive = {
			Name = "Casca Dura",
			Description = "Recebe {1.Percent} menos dano.",
			Fx = "Shell",
			Effects = {
				{ Type = "DamageReduction", Percent = 0.1 },
			},
		},
		Shout = "Penguino cocosino!",
	},
	{
		Id = "BobriniCococosini",
		Name = "Bobrini Cococosini",
		Rarity = "Common",
		Role = "Tank",
		Description = "Castor que roeu um coco por dentro e decidiu morar lá mesmo.",
		Base = { Hp = 480, Atk = 35, Spd = 20 },
		Growth = { Hp = 6, Atk = 3.4, Spd = 0.8 },
		Passive = {
			Name = "Dentes de Castor",
			-- 18/11/2026 (pedido do usuário): sem multiplicador próprio (crescia com as estrelas); usa o crítico normal
			Description = "{1.Chance} de chance de crítico com uma mordida.",
			Fx = "Bite",
			Effects = {
				{ Type = "Crit", Chance = 0.2 },
			},
		},
		Shout = "Bobrini cococosini!",
	},
	{
		Id = "TracotucotuluDelapeladustuz",
		Name = "Tracotucotulu Delapeladustuz",
		Rarity = "Common",
		Role = "Speedy",
		Description = "Camelo fundido com um fusquinha que atravessa o deserto buzinando sem parar.",
		Base = { Hp = 280, Atk = 40, Spd = 40 },
		Growth = { Hp = 3.6, Atk = 3.7, Spd = 1.9 },
		Passive = {
			Name = "Arrancada",
			-- 16/11/2026 (pedido do usuário): liga no começo da luta (joga primeiro), não no 1º turno dele
			Description = "No começo da luta, sai na frente e ganha +{1.SpeedBonus} de Velocidade por {1.Turns} turnos.",
			ArenaDescription = "No começo da luta, sai na frente e ganha +{1.SpeedBonus} de Velocidade por {1.Turns:s}.",
			Fx = "Dash",
			Effects = {
				{ Type = "Initiative", Turns = 2, SpeedBonus = 0.3, AtStart = true },
			},
		},
		Shout = "Tracotucotulu!",
	},
	{
		Id = "PotHotspot",
		Name = "Pot Hotspot",
		Rarity = "Common",
		Role = "Attacker",
		Description = "Esqueleto chorão que implora por um roteador de internet com o celular sem sinal na mão.",
		Base = { Hp = 320, Atk = 60, Spd = 25 },
		Growth = { Hp = 3.5, Atk = 5.7, Spd = 1.3 },
		Passive = {
			Name = "Sem Sinal",
			-- 13/11/2026 (pedido do usuário): era 15% dos golpes errarem com revide de 0.25x
			Description = "Quando a Vida dele cai abaixo de {1.Thresholds}, o próximo turno é dele (uma vez em cada marca).",
			ArenaDescription = "Quando a Vida dele cai abaixo de {1.Thresholds}, ataca na hora (uma vez em cada marca).",
			Fx = "Glitch",
			Effects = {
				-- Melhoria própria por estrela (pedido do usuário, no lugar dos +50%): mais marcas de Vida (PassivePower)
				{
					Type = "LowHpRush",
					Thresholds = { 0.5 },
					StarThresholds = { { 0.33, 0.66 }, { 0.25, 0.5, 0.75 }, { 0.2, 0.4, 0.6, 0.8 } },
				},
			},
		},
		Shout = "Hotspot, bro!",
	},
	{
		Id = "BrrEsTehPatipum",
		Name = "Brr Es Teh Patipum",
		Rarity = "Common",
		Role = "Fighter",
		Description = "Copo de chá gelado com pés gigantes descalços que pisa em quem pede sem açúcar.",
		Base = { Hp = 360, Atk = 40, Spd = 25 },
		Growth = { Hp = 4.3, Atk = 4.2, Spd = 1.4 },
		Passive = {
			Name = "Gelo no Copo",
			Description = "{1.Chance} de chance de deixar o inimigo {1.Percent} mais lento por {1.Turns} turnos.",
			ArenaDescription = "{1.Chance} de chance de deixar o alvo {1.Percent} mais lento por {1.Turns:s}.",
			Fx = "Ice",
			Effects = {
				-- 12/11/2026: era até o fim da luta (Turns = 0); nada dura para sempre (CombatConfig.MinDebuffTurns)
				{ Type = "Debuff", Stat = "Spd", Chance = 0.2, Percent = 0.2, Turns = 2 },
			},
		},
		Shout = "Brr es teh patipum!",
	},
	{
		Id = "Pakrahmatmamat",
		Name = "Pakrahmatmamat",
		Rarity = "Common",
		Role = "Attacker",
		Description = "Lápis com pés humanos que corrige a prova de todo mundo, menos a dele.",
		Base = { Hp = 280, Atk = 50, Spd = 25 },
		Growth = { Hp = 3.4, Atk = 5.2, Spd = 1.3 },
		Passive = {
			Name = "Ponta Afiada",
			-- 18/11/2026 (pedido do usuário): sem multiplicador próprio (crescia com as estrelas); usa o crítico normal
			Description = "{1.Chance} de chance de crítico.",
			Fx = "Pierce",
			Effects = {
				{ Type = "Crit", Chance = 0.15 },
			},
		},
		Shout = "Pakrahmatmamat!",
	},
	{
		Id = "TaTaTaSahur",
		Name = "Ta Ta Ta Sahur",
		Rarity = "Common",
		Role = "Fighter",
		Description = "Bule de chá de pernas compridas e olhos azuis arregalados que acorda a vizinhança apitando.",
		Base = { Hp = 360, Atk = 40, Spd = 25 },
		Growth = { Hp = 4.6, Atk = 4.2, Spd = 1.4 },
		Passive = {
			Name = "Apito do Sahur",
			-- 13/11/2026: o texto antigo ("a cada 5 ataques") escondia que o 1º ataque já apita
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será um apito que atordoa o alvo: ele perde o próximo turno.",
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será um apito que atordoa o alvo por {1.Pattern.1.StunTurns:s}.",
			Fx = "Whistle",
			Effects = {
				{ Type = "AttackPattern", Repeat = true, Pattern = { { StunTurns = 1 }, {}, {}, {}, {} } },
			},
		},
		Shout = "Ta ta ta... sahur!",
	},
	{
		Id = "OrangutiniAnanassini",
		Name = "Orangutini Ananassini",
		Rarity = "Uncommon",
		Role = "Fighter",
		Description = "Orangotango com corpo de abacaxi que se recusa a entrar em qualquer salada de frutas.",
		Base = { Hp = 480, Atk = 55, Spd = 35 },
		Growth = { Hp = 5.8, Atk = 5.3, Spd = 1.8 },
		Passive = {
			Name = "Coroa de Folhas",
			Description = "Recebe {1.Percent} menos dano e devolve {2.Percent} do dano que leva.",
			-- Espinhos: o efeito é o mesmo para todos (Client/UI/ThornBurst, branco); o verde "Thorns" saiu (07/11/2026)
			Effects = {
				{ Type = "DamageReduction", Percent = 0.1 },
				{ Type = "Reflect", Percent = 0.12 },
			},
		},
		Shout = "Orangutini ananassini!",
	},
	{
		Id = "EspressonaSignora",
		Name = "Espressona Signora",
		Rarity = "Uncommon",
		Role = "Attacker",
		Description = "A versão de preto da Ballerina Cappuccina: uma dama com xícara de espresso na cabeça, amarga e elegante.",
		Base = { Hp = 400, Atk = 70, Spd = 35 },
		Growth = { Hp = 4.6, Atk = 7.3, Spd = 1.7 },
		Passive = {
			Name = "Dose Dupla",
			Description = "{1.Chance} de chance de bater de novo, até {1.Chain} vezes seguidas.",
			Fx = "Coffee",
			Effects = {
				{ Type = "ExtraAttack", Chance = 0.15, Chain = 2 },
			},
		},
		Shout = "Espressona, signora!",
	},
	{
		Id = "BallerinoLololo",
		Name = "Ballerino Lololo",
		Rarity = "Uncommon",
		Role = "Tank",
		Description = "Copo de frappé marombeiro de tutu e sapatilha que dança balé levantando peso.",
		Base = { Hp = 700, Atk = 80, Spd = 10 }, -- 13/11/2026 (pedido do usuário): era 600/45/25
		Growth = { Hp = 7.3, Atk = 4.3, Spd = 1.1 },
		Passive = {
			Name = "Músculo de Frappé",
			Description = "No começo da luta, ganha escudo de {1.Percent} da Vida. Quando quebra, explode em quem quebrou com dano de {1.BreakHpDamage} da sua Vida máxima.",
			Fx = "ShieldPop",
			Effects = {
				{ Type = "Shield", Percent = 0.15, BreakHpDamage = 0.1 }, -- 16/11/2026: era BreakDamage 0.5 (× Ataque)
			},
		},
		Shout = "Ballerino lololo!",
	},
	{
		Id = "BrriBrriBicusDicusBombicus",
		Name = "Brri Brri Bicus Dicus Bombicus",
		Rarity = "Uncommon",
		Role = "Fighter",
		Description = "Passarinho legionário romano de capacete, capa e espada que se acha o imperador do galinheiro.",
		Base = { Hp = 480, Atk = 55, Spd = 35 },
		Growth = { Hp = 6, Atk = 5.6, Spd = 1.7 },
		Passive = {
			Name = "Escudo Romano",
			Description = "{1.Chance} de chance de bloquear {1.Percent} de um golpe.",
			Fx = "Block",
			Effects = {
				{ Type = "DamageReduction", Chance = 0.2, Percent = 0.5 },
			},
		},
		Shout = "Brri brri bicus dicus!",
	},
	{
		Id = "OrcaleroOrcala",
		Name = "Orcalero Orcala",
		Rarity = "Uncommon",
		Role = "Speedy",
		Description = "Orca de três pernas e tênis branco que jura que não copiou o primo tubarão.",
		Base = { Hp = 360, Atk = 50, Spd = 50 },
		Growth = { Hp = 4.7, Atk = 4.9, Spd = 2.5 },
		Passive = {
			Name = "Onda",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma onda que acerta TODOS os inimigos com {1.Multiplier} do seu ataque.",
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma onda em todos os inimigos perto com {1.Multiplier} do seu ataque.",
			Effects = {
				-- 13/11/2026 (pedido do usuário): era 15% de chance e 0.6x; depois 1x, agora 0.5x
				{ Type = "ExtraAttack", Every = 3, Multiplier = 0.5, AllTargets = true, Fx = "Wave" },
			},
		},
		Shout = "Orcalero orcalà!",
	},
	{
		Id = "SpioniroGolubiro",
		Name = "Spioniro Golubiro",
		Rarity = "Uncommon",
		Role = "Speedy",
		Description = "Pombo espião croata de sobretudo e óculos escuros que fotografa tudo o que você faz.",
		Base = { Hp = 360, Atk = 50, Spd = 50 },
		Growth = { Hp = 4.6, Atk = 5.1, Spd = 2.4 },
		Passive = {
			Name = "Dossiê",
			Description = "O 1º golpe é crítico garantido, com {1.Pattern.1.Multiplier} do seu ataque.",
			Fx = "Scan",
			Effects = {
				{ Type = "AttackPattern", Repeat = false, Pattern = { { Multiplier = 2, Crit = true } } },
			},
		},
		Shout = "Spioniro golubiro!",
	},
	{
		Id = "GangsterFootera",
		Name = "Gangster Footera",
		Rarity = "Uncommon",
		Role = "Attacker",
		Description = "Um pé de chulé lendário vestido de chefão da máfia, com corrente de ouro e óculos aviador.",
		Base = { Hp = 400, Atk = 70, Spd = 35 },
		Growth = { Hp = 4.5, Atk = 7.1, Spd = 1.8 },
		Passive = {
			Name = "Chulé Mafioso",
			Description = "{1.Chance} de chance de deixar o inimigo tonto (−{1.Percent} de Ataque por {1.Turns} turnos).",
			ArenaDescription = "{1.Chance} de chance de tirar {1.Percent} do Ataque do alvo por {1.Turns:s}.",
			Fx = "Stink",
			Effects = {
				{ Type = "Debuff", Stat = "Atk", Chance = 0.2, Percent = 0.2, Turns = 2 },
			},
		},
		Shout = "Footera!",
	},
	{
		Id = "Garamararamararaman",
		Name = "Garamararamararaman dan Madudungdung tak tuntung perkuntung",
		Rarity = "Uncommon",
		Role = "Fighter",
		Description = "Um saleiro e um pote de mel de pernas cabeludas que nunca se separam, nem para lutar.",
		Base = { Hp = 440, Atk = 55, Spd = 35 },
		Growth = { Hp = 5.5, Atk = 5.2, Spd = 1.7 },
		Passive = {
			Name = "Doce e Salgado",
			Description = "Alterna: um golpe cura {1.Pattern.1.HealPercent} da Vida dele, o seguinte dá {1.Pattern.2.Multiplier} do seu ataque.",
			Fx = "SweetSalty",
			Effects = {
				{ Type = "AttackPattern", Repeat = true, Pattern = { { HealPercent = 0.06 }, { Multiplier = 1.25 } } },
			},
		},
		Shout = "Garamararam... madudungdung!",
	},
	{
		Id = "BananitaDolphinita",
		Name = "Bananita Dolphinita",
		Rarity = "Rare",
		Role = "Speedy",
		Description = "Golfinho de banana que salta tão alto que esquece de descascar no caminho.",
		Base = { Hp = 480, Atk = 65, Spd = 65 },
		Growth = { Hp = 6.2, Atk = 6.5, Spd = 3.2 },
		Passive = {
			Name = "Salto",
			Description = "{1.Chance} de chance de esquivar e revidar com {1.CounterPercent} do seu ataque.",
			Fx = "Splash",
			Effects = {
				{ Type = "Dodge", Chance = 0.15, CounterPercent = 0.6 },
			},
		},
		Shout = "Bananita dolphinita!",
	},
	{
		Id = "BurbaloniLuliloli",
		Name = "Burbaloni Luliloli",
		-- 19/11/2026 (pedido do usuário): Mítico, Vida 1700, Ataque 80, Velocidade 100 (era Raro 800/55/30)
		Rarity = "Mythic",
		Role = "Tank",
		Description = "Capivara que mora dentro de um coco e não sai de lá nem para resolver os próprios problemas.",
		Base = { Hp = 2000, Atk = 80, Spd = 100 }, -- Vida 1700 → 2000 (02/12/2026, pedido do usuário)
		Growth = { Hp = 9.9, Atk = 5.6, Spd = 1.4 },
		-- 19/11/2026 (pedido do usuário, modelo novo dele): a cada 4º turno se enfia no coco por 2 turnos, sem atacar, com
		-- 60% de redução de dano e 20% de espinhos (BattleEngine shellTurn; a redução cresce com as estrelas até o teto
		-- CombatConfig.PassiveMaxReduction, e o texto já mostra o valor com o teto). Era 15% de redução sempre
		Passive = {
			Name = "Casca de Coco",
			-- 19/11/2026 (mais tarde, pedido do usuário): entra depois de Every golpes dados OU levados (era a cada 4º turno)
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			-- 08/12/2026 (pedido do usuário): sem espinhos (eram Thorns 0.2); ganha Shield da Vida máxima como escudo e só sai
			-- do coco quando o escudo quebra, no fim do turno em que quebrou (era depois de Turns ataques levados)
			Description = "Ao atacar ou ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, se enfia no coco na hora e ganha {1.Shield} da Vida máxima como escudo: recebe {1.Percent} menos dano, mas não ataca.\n\nSai do coco quando o escudo quebra.",
			Fx = "CocoShell",
			Effects = {
				{ Type = "CocoShell", Every = 3, Percent = 0.4, Shield = 0.02 }, -- Shield 0.02 desde 08/12/2026 (era 0.06, depois 0.035 e 0.04) -- Every 3 desde 19/11/2026 (era 2); Percent 0.4 desde 04/12/2026 (era 0.3; antes 0.6)
			},
		},
		Shout = "Burbaloni luliloli!",
	},
	{
		Id = "IlCactoHipopotamo",
		Name = "Il Cacto Hipopotamo",
		Rarity = "Rare",
		Role = "Tank",
		Description = "Cacto gigante com cabeça de hipopótamo muito sério, de sandálias brilhantes enormes.",
		Base = { Hp = 760, Atk = 55, Spd = 30 },
		Growth = { Hp = 9.7, Atk = 5.8, Spd = 1.4 },
		Passive = {
			Name = "Espinhos",
			Description = "Devolve {1.Percent} do dano que leva.",
			-- Espinhos: o efeito é o mesmo para todos (Client/UI/ThornBurst, branco); o verde "Thorns" saiu (07/11/2026)
			Effects = {
				{ Type = "Reflect", Percent = 0.15 },
			},
		},
		Shout = "Il cacto hipopotamo!",
	},
	{
		Id = "GiraffaCeleste",
		Name = "Giraffa Celeste",
		-- 17/11/2026 (pedido do usuário): Épica (era Rara). Os 3 stats (base e crescimento) × 1,295 para o Poder chegar no
		-- do Glorbo Épico (~2.026; era 1.375) e depois metade do Ataque foi para a Velocidade. Era Base 600/70/45 e
		-- Growth 7,3/7/2,4; × 1,295 = 777/91/58 e 9,45/9,1/3,1. A habilidade era 15% de bater duas vezes e 8% de esquiva
		Rarity = "Epic",
		Role = "Fighter",
		Description = "Girafa-melancia astronauta de botas, sempre voltando de uma viagem pelo espaço.",
		Base = { Hp = 777, Atk = 45, Spd = 104 },
		Growth = { Hp = 9.45, Atk = 4.55, Spd = 7.65 },
		Passive = {
			Name = "Gravidade Zero",
			Description = "No começo de cada turno dela, cura o aliado mais ferido em {1.Percent} da Vida máxima dela. Não cura a si mesma.",
			ArenaDescription = "A cada {turn}, cura o aliado mais ferido em {1.Percent} da Vida máxima dela. Não cura a si mesma.",
			Fx = "StarHeal", -- era "Float" ("FLUTUOU!", da esquiva antiga)
			Effects = {
				-- Engine: começo do turno (BattleEngine, BrawlSkills); a Vida curada conta para ela na tabela de dano
				{ Type = "TurnHealAlly", Percent = 0.15 },
			},
		},
		Shout = "Giraffa celeste!",
	},
	{
		Id = "CocofantoElefanto",
		Name = "Cocofanto Elefanto",
		Rarity = "Rare",
		Role = "Tank",
		Description = "Filhote de elefante com corpo de coco cabeludo que pinga leite de coco quando se emociona.",
		Base = { Hp = 800, Atk = 55, Spd = 30 },
		Growth = { Hp = 10.2, Atk = 5.8, Spd = 1.3 },
		Passive = {
			Name = "Água de Coco",
			Description = "Cura {1.Percent} da Vida por turno.",
			ArenaDescription = "Cura {1.Percent} da Vida a cada {turn}.",
			Fx = "Coconut",
			Effects = {
				{ Type = "HealPerTurn", Percent = 0.04 },
			},
		},
		Shout = "Cocofanto elefanto!",
	},
	{
		Id = "RhinoToasterino",
		Name = "Rhino Toasterino",
		Rarity = "Rare",
		Role = "Attacker",
		Description = "Rinoceronte-torradeira sorridente que serve torrada quentinha antes de dar a chifrada.",
		Base = { Hp = 520, Atk = 95, Spd = 45 },
		Growth = { Hp = 6.2, Atk = 9.2, Spd = 2.4 },
		Passive = {
			Name = "Torrada Quente",
			Description = "{1.Chance} de chance de queimar o inimigo ({1.Percent} da Vida dele por {1.Turns} turnos globais).",
			ArenaDescription = "{1.Chance} de chance de queimar o alvo: ele perde {1.Percent} da Vida a cada {turn}, por {1.Turns:s}.",
			Fx = "Fire",
			Effects = {
				{ Type = "Burn", Chance = 0.25, Percent = 0.05, Turns = 2 },
			},
		},
		Shout = "Rhino toasterino!",
	},
	{
		Id = "BobritoBandito",
		Name = "Bobrito Bandito",
		-- 15/11/2026 (pedido do usuário): Lendário (era Raro). Os 3 stats (base e crescimento) × 1,67, a mesma % em todos,
		-- para o Poder √(Vida×Ataque×Vel) chegar no dos Lendários (~3.300; era 1.530). Era Base 520/100/45 e
		-- Growth 6/9,6/2,2. A habilidade era 25% de chance de bater duas vezes
		Rarity = "Legendary",
		Role = "Attacker",
		Description = "Castor gângster de sobretudo e chapéu que comanda a máfia dos brainrots com uma metralhadora de brinquedo.",
		-- 15/11/2026 (pedido do usuário): Velocidade 75 → 140, Ataque igual e a Vida 870 → 466 para o Poder ficar o mesmo
		-- (√(466×167×140) ≈ 3.301). Depois (pedido do usuário): Ataque 167 → 145 e a Vida 466 → 537 para o mesmo Poder
		-- (√(537×145×140) ≈ 3.302). Growth na mesma proporção (era Hp 10, Atk 16, Spd 3,7)
		Base = { Hp = 537, Atk = 145, Spd = 140 },
		Growth = { Hp = 6.2, Atk = 13.9, Spd = 6.9 },
		Passive = {
			Name = "Rajada",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma rajada de {1.Pattern.3.Hits} balas no inimigo da frente, cada uma com {1.Pattern.3.Multiplier} do seu ataque.",
			ArenaDescription = "Ao atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma rajada de {1.Pattern.3.Hits} balas no alvo, cada uma com {1.Pattern.3.Multiplier} do seu ataque.",
			Fx = "Burst",
			Effects = {
				-- 2 ataques normais e o 3º é a rajada: 5 balas de 0,4x (se o da frente cair, as balas seguem no próximo)
				{
					Type = "AttackPattern",
					Repeat = true,
					Pattern = { {}, {}, { Hits = 5, Multiplier = 0.4, Fx = "Burst" } },
				},
			},
		},
		Shout = "Bobrito bandito!",
	},
	{
		Id = "LaVacaSaturnoSaturnita",
		Name = "La Vaca Saturno Saturnita",
		Rarity = "Epic",
		Role = "Tank",
		Description = "Vaca-planeta com anel de Saturno e pernas humanas, que passeia pelo espaço como se fosse um pasto.",
		Base = { Hp = 1000, Atk = 75, Spd = 40 },
		Growth = { Hp = 12.4, Atk = 7.4, Spd = 1.8 },
		Passive = {
			Name = "Gravidade",
			Description = "Os inimigos começam a luta {1.Percent} mais lentos por {1.Turns} turnos globais (os anéis puxam todo mundo).",
			ArenaDescription = "Os inimigos da sua linha começam a luta {1.Percent} mais lentos por {1.Turns:s}.",
			Fx = "Gravity",
			Effects = {
				-- 12/11/2026: era até o fim da luta (Turns = 0); nada dura para sempre (CombatConfig.MinDebuffTurns)
				-- 16/12/2026 (pedido do usuário): Global = 3 turnos de qualquer um (era 3 turnos de cada inimigo). Arena igual
				{ Type = "Debuff", Stat = "Spd", Percent = 0.25, Turns = 3, AtStart = true, Global = true },
			},
		},
		Shout = "Muuu... Saturnita!",
	},
	{
		Id = "BombombiniGusini",
		Name = "Bombombini Gusini",
		-- 15/11/2026 (pedido do usuário): Mítico (era Épico). Os 3 stats (base e crescimento) × 1,764, a mesma % em todos,
		-- para o Poder chegar no dos Míticos (~4.730; era 2.020). Era Base 600/85/80 e Growth 7,5/7,9/4. A habilidade era
		-- o 1º ataque em todos os inimigos com 1,3x o dano
		Rarity = "Mythic",
		Role = "Speedy",
		Description = "Ganso que virou caça a jato e grasna mais alto que a própria turbina.",
		Base = { Hp = 1060, Atk = 140, Spd = 160 }, -- Ataque 150 → 140, Velocidade 141 → 160 (16/12/2026, pedido do usuário)
		Growth = { Hp = 13.2, Atk = 13.9, Spd = 7.1 },
		Passive = {
			Name = "Napalm",
			Description = "Antes de todos agirem, voa por cima do inimigo com menos Vida e solta um napalm nele: {1.Multiplier} do seu ataque. Ao cair, explode em quem o derrubou: {2.Multiplier} do seu ataque.",
			ArenaDescription = "No começo da luta, solta um napalm no inimigo com menos Vida: {1.Multiplier} do seu ataque. Ao cair, explode em quem o derrubou: {2.Multiplier} do seu ataque.",
			Fx = "Napalm",
			Effects = {
				-- Engine: openingSnipes (BattleEngine). Dois com isso na luta: o mais rápido solta primeiro
				{ Type = "OpeningSnipe", Multiplier = 2.5, Fx = "Napalm" },
				-- 15/11/2026 (pedido do usuário): segunda habilidade. Engine: checkDown (BattleEngine), evento "DeathBlast"
				{ Type = "DeathBlast", Multiplier = 2 },
			},
		},
		Shout = "Bombombini gusini!",
	},
	{
		Id = "OdinDinDinDun",
		Name = "Odin Din Din Dun",
		-- 14/11/2026 (pedido do usuário): Lendário (era Épico). Os 3 stats (base e crescimento) × 1,308, a mesma % em
		-- todos (a distribuição não muda), para o Poder √(Vida×Ataque×Vel) chegar no dos Lendários (~3.310; era 2.213).
		-- Era Base 680/120/60 e Growth 7,9/11,6/3,1
		Rarity = "Legendary",
		Role = "Attacker",
		Description = "Laranja marombeira que vive flexionando os bíceps, também conhecida como Udin Din Din Dun.",
		Base = { Hp = 890, Atk = 157, Spd = 78 },
		Growth = { Hp = 10.3, Atk = 15.2, Spd = 4.1 },
		Passive = {
			Name = "Suco de Ataque",
			Description = "+{1.PerTurn} de Ataque a cada turno (até +{1.Max}).",
			ArenaDescription = "Ganha +{1.PerTurn} de Ataque a cada {turn}, até +{1.Max}.",
			Fx = "Rage",
			Effects = {
				-- 14/11/2026 (pedido do usuário): +2% por turno (era 0,08); o teto continua em 6 turnos (era 0,48)
				{ Type = "AttackStacking", PerTurn = 0.10, Max = 0.60 },
			},
		},
		Shout = "Odin din din dun!",
	},
	{
		Id = "GlorboFruttodrillo",
		Name = "Glorbo Fruttodrillo",
		-- 17/11/2026 (pedido do usuário): Lendário (era Épico). Os 3 stats (base e crescimento) × 1,384, a mesma % em todos,
		-- para o Poder chegar no dos Lendários (~3.300; era 2.026). Era Base 760/90/60 e Growth 9,7/9,4/2,9
		Rarity = "Legendary",
		Role = "Fighter",
		Description = "Crocodilo com corpo de melancia que anda pelo pântano oferecendo fatia a quem passa.",
		Base = { Hp = 1052, Atk = 125, Spd = 83 },
		Growth = { Hp = 13.4, Atk = 13, Spd = 4 },
		-- 13/11/2026 (pedido do usuário): era roubo de vida de 25%. Agora o 3º ataque é uma mordida que agarra o alvo
		-- 28/11/2026 (pedido do usuário): a mordida sai pelas cargas (HitCharge): cada ataque levado (básico ou habilidade)
		-- dá uma carga; com 3, o próximo ataque dele é a mordida e gasta as 3 (era a cada 3 ataques dele, AttackPattern)
		Passive = {
			Name = "Mordida Suculenta",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma mordida com {1.Step.Multiplier} do seu ataque, que atordoa o alvo por {1.Step.StunTurns} turno e puxa ele para o seu time: cada aliado dá um ataque nele.\n\nSe ao morder tiver {1.Step.SoloFinish} aliado vivo ou nenhum, ele solta o alvo e dá um ataque básico nele.",
			ArenaDescription = "Ao ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma mordida com {1.Step.Multiplier} do seu ataque, que atordoa o alvo por {1.Step.StunTurns:s}.",
			Fx = "Chomp",
			Effects = {
				-- SoloFinish 1 (28/11/2026, pedido do usuário): com 1 aliado vivo ou nenhum, ele dá um ataque básico no fim
				{
					Type = "HitCharge",
					Need = 3,
					Step = { Multiplier = 0.75, StunTurns = 1, Grab = true, SoloFinish = 1 },
				},
			},
		},
		Shout = "Glorbo fruttodrillo!",
	},
	{
		Id = "TrulimeroTrulichina",
		Name = "Trulimero Trulichina",
		Rarity = "Epic",
		Role = "Speedy",
		Description = "Peixe azul com cabeça de gato e quatro pernas humanas de tênis que passeia pela praia como se fosse normal.",
		Base = { Hp = 600, Atk = 85, Spd = 85 },
		Growth = { Hp = 7.6, Atk = 8.1, Spd = 4.3 },
		-- 14/11/2026 (pedido do usuário): cura 30% da Vida a cada 3 ataques dele (era esquiva de 20% + 25% no golpe seguinte)
		Passive = {
			Name = "Nadadeiras Rápidas",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque também cura {1.Percent} da Vida.",
			Fx = "FishHeal",
			Effects = {
				{ Type = "HealEveryHits", Percent = 0.3, Every = 3, Dealt = true },
			},
		},
		Shout = "Trulimero trulichina!",
	},
	{
		Id = "BrrBrrPatapim",
		Name = "Brr Brr Patapim",
		Rarity = "Secret", -- só no Ovo da Natureza (chefão do Coliseu)
		Role = "Tank",
		Description = "Macaco-árvore narigudo de pés gigantes, com um chapéu dourado onde o sapinho Slim se esconde.",
		Base = { Hp = 2350, Atk = 160, Spd = 120 }, -- Ataque 210 → 160 em 15/11/2026; Vida 2840 → 2350 em 02/12/2026 (pedidos do usuário)
		Growth = { Hp = 35.4, Atk = 20.8, Spd = 5 },
		Passive = {
			Name = "Raízes Fundas",
			Description = "Recebe {1.Percent} menos dano e quem bate nele com ataque básico fica {2.Percent} mais lento por {2.Turns} turno.",
			ArenaDescription = "Recebe {1.Percent} menos dano. Quem bate nele com ataque básico fica {2.Percent} mais lento por {2.Turns:s}.",
			Fx = "Roots",
			Effects = {
				-- 13/11/2026 (pedido do usuário): a cura de 3% por turno saiu; lentidão por ataque; prender 10% → 25%
				-- 14/11/2026 (pedido do usuário): o prender (Trap, 25% de quem bate nele perder o turno) saiu
				-- 16/12/2026 (pedido do usuário): 20% → 10% no 0★ (cresce +50% por estrela: 10/15/20/25%; era 20/30/40/50%)
				-- 17/12/2026 (pedido do usuário): 10% → 12% no 0★ (12/18/24/30%)
				{ Type = "DamageReduction", Percent = 0.12 },
				-- 14/11/2026 (pedido do usuário): a lentidão era dele atacando; agora é em quem bate nele com ataque básico
				-- (habilidade não conta; RetaliateDebuff no BattleEngine e no BrawlSkills)
				{ Type = "RetaliateDebuff", Stat = "Spd", Percent = 0.25, Turns = 1, Chance = 1 },
			},
		},
		Shout = "Brr brr patapim!",
	},
	-- Modelo do usuário (26/11/2026, pedido do usuário): Prismático com os mesmos stats do Patapim; habilidade Bolha
	-- (efeito Bubble no BattleEngine, visual Client/UI/BubbleTrap; nota notas/Habilidade Bolha.md)
	{
		Id = "PrrPrrAquapim",
		Name = "Prr Prr Aquapim",
		Rarity = "Secret",
		Role = "Tank",
		Description = "Patapim das águas, de barba e braços de nadador, que prende os inimigos em bolhas de sabão.",
		Base = { Hp = 2840, Atk = 160, Spd = 120 }, -- iguais aos do Patapim (pedido do usuário)
		Growth = { Hp = 35.4, Atk = 20.8, Spd = 5 },
		Passive = {
			Name = "Bolha",
			-- 29/11/2026 (pedido do usuário): pelas cargas, igual ao Glorbo (era no 1º ataque e a cada 4 golpes levados)
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma habilidade que prende o primeiro inimigo numa bolha com {1.Multiplier} do seu ataque: ele fica atordoado até ser atacado. O golpe que estourar a bolha causa mais {1.PopBonus} do dano dele, sem contar a redução de dano do alvo, em dano verdadeiro. Bolha em quem já está numa bolha estoura a antiga.",
			-- Arena (26/11/2026, pedido do usuário): atordoa por ArenaSeconds e só estoura no fim, com PopBonus de TODO o
			-- dano que ele levou dentro da bolha
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma habilidade que prende o primeiro inimigo numa bolha com {1.Multiplier} do seu ataque por {1.ArenaSeconds} s: ele fica atordoado. No fim a bolha estoura e causa mais {1.PopBonus} de todo o dano que ele levou dentro dela, sem contar a redução de dano dele, em dano verdadeiro. Bolha em quem já está numa bolha estoura a antiga na hora.",
			Fx = "Bubble",
			Effects = {
				{
					Type = "Bubble",
					StartCharges = 4,
					Need = 4,
					Multiplier = 1,
					PopBonus = 0.4, -- 26/11/2026: era 0.2 (a bolha agora vai em quem já está preso, pedido do usuário)
					ArenaSeconds = 5,
				},
			},
		},
		Shout = "Prr prr aquapim!",
	},
	-- Modelo nosso (06/12/2026, pedido do usuário; tools/modelgen/species/extra.py): gambá dentro da panela. Prismático
	-- fora dos ovos por enquanto (EggConfig.NeverInEggs); stats provisórios. Habilidade e Veneno: notas/Brainrots e ovos.md
	{
		Id = "PaPaPimPaPaPum",
		Name = "Pa Pa Pim Pa Pa Pum",
		Rarity = "Secret",
		Role = "Fighter",
		Description = "Gambá que mora dentro de uma panela de sopa estragada e bate na tampa com a colher no ritmo do nome.",
		Base = { Hp = 2500, Atk = 190, Spd = 100 }, -- 08/12/2026 (pedido do usuário): era Vida 2300, Ataque 200, Velocidade 135 (Vida 2100 antes de 06/12)
		Growth = { Hp = 30, Atk = 22, Spd = 6 },
		Passive = {
			Name = "Cheiro de problema",
			-- <i>...</i> = explicação em itálico e noutra cor (Client/UI/PassiveLabel)
			Description = "Todos os seus ataques e habilidades envenenam.\n\nAo sofrer um ataque básico, envenena o atacante.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, balança sua colher e taca uma gororoba tóxica no primeiro alvo, causando {2.Pattern.3.Multiplier} do seu ataque como dano. Esse ataque envenena.\n\nEm Super chefes, o veneno causa metade do dano.\n\n<i>Veneno: o alvo sofre {1.Percent} da Vida máxima por turno global como dano verdadeiro, podendo acumular até {1.MaxStacks} vezes.</i>",
			ArenaDescription = "Todos os seus ataques e habilidades envenenam.\n\nAo sofrer um ataque básico, envenena o atacante.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, balança sua colher e taca uma gororoba tóxica no primeiro alvo, causando {2.Pattern.3.Multiplier} do seu ataque como dano. Esse ataque envenena.\n\nEm Super chefes, o veneno causa metade do dano.\n\n<i>Veneno: o alvo sofre {1.Percent} da Vida máxima a cada {turn} como dano verdadeiro, podendo acumular até {1.MaxStacks} vezes.</i>",
			Fx = "Gororoba",
			Effects = {
				-- Percent por acúmulo, não cresce com estrelas (só a gororoba cresce); até o fim da luta
				-- SuperBossShare (06/12/2026, pedido do usuário): metade do dano do veneno em Super chefe; um terço desde 07/12/2026
				-- Percent 4% → 3% da Vida máxima por acúmulo em 06/12/2026 (pedido do usuário)
				-- OnHurt só com ataque básico desde 07/12/2026 (pedido do usuário; golpe de habilidade não envenena quem bateu)
				-- Percent 3% → 2,5% em 08/12/2026 (pedido do usuário)
				-- Percent 2,5% → 1,5% e SuperBossShare 1/3 → 1/2 em 11/12/2026 (pedido do usuário)
				{
					Type = "Poison",
					Percent = 0.015,
					MaxStacks = 5,
					OnHit = true,
					OnHurt = true,
					SuperBossShare = 1 / 2,
				},
				{
					Type = "AttackPattern",
					Pattern = { {}, {}, { Multiplier = 2.5, Fx = "Gororoba" } },
					Repeat = true,
				},
			},
		},
		Shout = "Pa pa pim, pa pa pum!",
	},
	-- Modelo nosso (16/12/2026, pedido do usuário com fotos de referência; tools/modelgen/species/extra.py): elefante de
	-- morango. Stats a partir do Prr Prr Aquapim: mesmo Ataque, +400 de Vida e 20 a menos de Velocidade. Só sai no Ovo
	-- da Natureza (EggConfig NATURE_SECRETS). Habilidade: notas/Habilidade Thump.md
	{
		Id = "Morangofanto",
		Name = "Morangofanto",
		Rarity = "Secret",
		Role = "Tank",
		Description = "Elefante de morango que pula feito filhote e esquece que pesa três toneladas de fruta.",
		Base = { Hp = 3390, Atk = 160, Spd = 100 }, -- Vida 3240 → 3340 → 3540 em 16/12/2026, 3390 em 17/12/2026 (pedidos do usuário)
		Growth = { Hp = 40.4, Atk = 20.8, Spd = 4.2 },
		Passive = {
			Name = "Esmagão",
			Description = "Ao ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será um pulo bem alto que esmaga o primeiro inimigo: quebra todo o escudo dele, causa {1.Step.OwnHpDamage} da própria Vida máxima como dano e atordoa o alvo por {1.Step.StunTurns} turno.",
			ArenaDescription = "Ao ser atingido por um ataque ou habilidade, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será um pulo bem alto que esmaga o alvo: quebra todo o escudo dele, causa {1.Step.OwnHpDamage} da própria Vida máxima como dano e atordoa o alvo por {1.Step.StunTurns:s}.",
			Fx = "Thump",
			Effects = {
				{
					Type = "HitCharge",
					Need = 3, -- 17/12/2026 (pedido do usuário): era 2
					-- 16/12/2026 (pedido do usuário): 10% → 13%
					Step = { OwnHpDamage = 0.13, StunTurns = 1, Bury = true, BreakShield = true, Fx = "Thump" },
				},
			},
		},
		Shout = "Morangofanto... THUMP!",
	},
	-- Personagem do usuário (23/12/2026; modelo nosso, tools/modelgen/morbura.py e morbura_anims.py): rainha meio troll e
	-- meio aranha. Stats a partir do Tung (pedido do usuário): mesma Vida, 20% a menos de Ataque (280 → 224) e a Velocidade
	-- que devolve o MESMO Poder: 150 ÷ 0,8 = 187,5 → 188. Tung mudou = refazer a conta. Sai em todo ovo com Prismático, menos no da Natureza
	{
		Id = "Morbura",
		Name = "Morbura",
		Rarity = "Secret",
		Role = "Attacker",
		Description = "Rainha meio troll e meio aranha que manda em todo mundo e só desce do salto para dar garrada.",
		Base = { Hp = 2200, Atk = 224, Spd = 188 },
		Growth = { Hp = 18.9, Atk = 23.4, Spd = 9.8 },
		Passive = {
			Name = "Garras de Rainha",
			Description = "Todos os seus ataques são duplos: dois golpes no mesmo alvo, cada um com {1.HitShare} do seu ataque.\n\nOs dois golpes envenenam.\n\nEm Super chefes, o veneno causa metade do dano.\n\n<i>Veneno: o alvo sofre {2.Percent} da Vida máxima dele a cada turno global em dano verdadeiro até o fim da luta. Acumula até {2.MaxStacks} vezes.</i>",
			ArenaDescription = "Todos os seus ataques são duplos: dois golpes no mesmo alvo, cada um com {1.HitShare} do seu ataque.\n\nOs dois golpes envenenam.\n\n<i>Veneno: o alvo sofre {2.Percent} da Vida máxima dele a cada {turn} em dano verdadeiro até o fim da luta. Acumula até {2.MaxStacks} vezes.</i>",
			Effects = {
				{ Type = "TwinStrike", HitShare = 0.5 },
				-- Os números do veneno do Pa Pa Pim Pa Pa Pum
				{ Type = "Poison", Percent = 0.015, MaxStacks = 5, OnHit = true, SuperBossShare = 1 / 2 },
			},
		},
		Shout = "Ajoelha pra Morbura!",
	},
	{
		Id = "LiriliLarila",
		Name = "Lirilì Larilà",
		Rarity = "Mythic", -- 13/11/2026 (pedido do usuário): era Lendário, stats subiram junto
		Role = "Fighter",
		Description = "Elefante-cacto de sandália que anda pelo deserto acompanhado de um despertador que flutua.",
		Base = { Hp = 1600, Atk = 130, Spd = 105 }, -- 13/11/2026: era 1080/125/80 (Lendário), depois 1400/145
		Growth = { Hp = 13.6, Atk = 12.5, Spd = 4.2 },
		Passive = {
			Name = "Za Warudo",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será o Za Warudo: para o tempo e dá {1.Actions} golpes de {1.Multiplier} do seu ataque em TODOS os inimigos.",
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será o Za Warudo: para o tempo e dá {1.Actions} golpes de {1.Multiplier} do seu ataque em TODOS os inimigos da Arena.",
			Fx = "TimeStop",
			Effects = {
				-- 13/11/2026 (pedido do usuário): era 2 golpes de 0.75x num alvo só
				{ Type = "TimeStop", Multiplier = 0.5, Every = 5, Actions = 4, AllTargets = true, First = true }, -- First: também no 1º ataque (1º, 6º, 11º...)
			},
		},
		Shout = "Lirilì larilà!",
	},
	-- Modelo nosso (16/12/2026, pedido do usuário com foto de referência; tools/modelgen/indo_ali.py): gato azul de chapéu
	-- de cogumelo que atira com estilingue. Stats do usuário. Sai em tudo como os outros Míticos, menos no Ovo da Natureza
	-- BackShot: BattleEngine (targetOf, betweenOf, strike) e ArenaEngine. Nota: notas/Habilidade Pedrada.md
	{
		Id = "IndoAli",
		Name = "Indo Ali",
		Rarity = "Mythic",
		Role = "Speedy",
		Description = "Gato azul de chapéu de cogumelo que está sempre indo ali, com um caracol de carona e o bolso cheio de pedra.",
		Base = { Hp = 1100, Atk = 120, Spd = 170 },
		Growth = { Hp = 10, Atk = 11.5, Spd = 3 },
		Passive = {
			Name = "Pedrada",
			Description = "Sempre atira no último inimigo da fila.\n\nCausa {1.Percent} a mais de dano para cada brainrot entre ele e o alvo.",
			ArenaDescription = "Não sai do lugar e sempre atira no inimigo com menos Vida.\n\nCausa {1.FarPercent} a mais de dano em quem não está perto dele.\n\nCausa mais {1.Percent} para cada brainrot entre ele e o alvo.",
			Fx = "Slingshot",
			Effects = {
				-- FarPercent: só na Arena, em quem está fora do alcance de um golpe comum (AttackRange)
				{ Type = "BackShot", Percent = 0.1, FarPercent = 0.2, Fx = "Slingshot" },
			},
		},
		Shout = "Indo ali... já volto!",
	},
	{
		Id = "TrippiTroppi",
		Name = "Trippi Troppi",
		Rarity = "Legendary",
		Role = "Speedy",
		Description = "Metade camarão, metade gato, cem por cento confuso: mia, nada e ninguém entende como.",
		Base = { Hp = 840, Atk = 115, Spd = 115 },
		Growth = { Hp = 10.6, Atk = 11.8, Spd = 5.6 },
		Passive = {
			Name = "Sete Vidas",
			Description = "Uma vez por luta, ao cair, volta com {1.Percent} da Vida e +{1.Fury} de Ataque.",
			Fx = "Phoenix",
			Effects = {
				{ Type = "Revive", Percent = 0.3, Uses = 1, Fury = 0.3 },
			},
		},
		Shout = "Trippi troppi, troppa trippa!",
	},
	{
		Id = "BonecaAmbalabu",
		Name = "Boneca Ambalabu",
		Rarity = "Mythic", -- 06/11/2026 (pedido do usuário): era Lendário
		Role = "Tank",
		Description = "Sapo de corpo de pneu e pernas humanas que encara todo mundo sem mudar a cara.",
		Base = { Hp = 1850, Atk = 90, Spd = 170 }, -- Vida 1680 → 1850 (02/12/2026, pedido do usuário)
		Growth = { Hp = 16.9, Atk = 10.1, Spd = 2.5 },
		-- Modelo e habilidade do usuário (05/11/2026): vira pneu (animação "power_in") e atropela todos
		Passive = {
			Name = "Pneu Atropelador",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será virar um pneu e atropelar TODOS os inimigos: {1.Pattern.1.Multiplier} do seu ataque em cada um e −{1.Pattern.1.Debuff.Percent} de Velocidade por {1.Pattern.1.Debuff.Turns} turnos.",
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será atropelar todos os inimigos perto: {1.Pattern.1.Multiplier} do seu ataque e −{1.Pattern.1.Debuff.Percent} de Velocidade por {1.Pattern.1.Debuff.Turns:s}.",
			Fx = "TireRoll",
			Effects = {
				{
					Type = "AttackPattern",
					Repeat = true,
					Pattern = {
						{
							AllTargets = true,
							Multiplier = 1,
							Fx = "TireRoll",
							Debuff = { Stat = "Spd", Percent = 0.3, Turns = 2 },
						},
						{},
						{},
						{},
					},
				},
			},
		},
		Shout = "Ambalabu! Ambalabu!",
	},
	{
		Id = "ChimpanziniBananini",
		Name = "Chimpanzini Bananini",
		Rarity = "Legendary",
		Role = "Fighter",
		Description = "Chimpanzé que mora dentro de uma banana descascada e não divide a fruta com ninguém.",
		Base = { Hp = 1080, Atk = 125, Spd = 80 },
		Growth = { Hp = 13.4, Atk = 12.2, Spd = 4.3 },
		Passive = {
			Name = "Pulo na Cabeça",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será pular {1.Pattern.3.Hits} vezes na cabeça do alvo, com {1.Pattern.3.Multiplier} do seu ataque cada.",
			Effects = {
				-- 13/11/2026 (pedido do usuário): no lugar da casca de banana (Trap 20%)
				{
					Type = "AttackPattern",
					Pattern = { {}, {}, { Hits = 3, SameTarget = true, Multiplier = 0.75, Fx = "HeadJump" } },
					Repeat = true,
				},
			},
		},
		Shout = "Chimpanzini bananini, wa-wa-wa!",
	},
	{
		Id = "BallerinaCappuccina",
		Name = "Ballerina Cappuccina",
		Rarity = "Mythic",
		Role = "Speedy",
		Description = "Bailarina de tutu rosa com uma xícara de cappuccino no lugar da cabeça, que nunca derrama uma gota.",
		Base = { Hp = 1600, Atk = 150, Spd = 140 }, -- Vida 1080 → 1600 (16/12/2026, pedido do usuário)
		Growth = { Hp = 13.6, Atk = 14.4, Spd = 7.3 },
		Passive = {
			Name = "Pirueta",
			-- 13/11/2026 (pedido do usuário): era 25% de esquiva com revide de 0.5x e +30% no próximo golpe
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao ser atacada, recebe uma carga.\n\nCom {charges} carga, o seu próximo ataque dá {1.Multiplier} do seu ataque e ainda pode ser crítico.",
			Fx = "Pirouette",
			Effects = {
				{ Type = "HurtCharge", Multiplier = 2.75 }, -- 17/11/2026 (pedido do usuário): era 2x
			},
		},
		Shout = "Ballerina Cappuccina, mi-mi-mi!",
	},
	{
		Id = "CappuccinoAssassino",
		Name = "Cappuccino Assassino",
		Rarity = "Secret", -- 06/11/2026 (pedido do usuário): era Mítico
		Role = "Attacker",
		Description = "Xícara de cappuccino ninja com duas katanas que ataca antes de você terminar o café.",
		Base = { Hp = 1200, Atk = 380, Spd = 160 }, -- Vida 800 → 1200 (18/11/2026, pedido do usuário)
		Growth = { Hp = 14.6, Atk = 22, Spd = 5.5 },
		Passive = {
			Name = "Golpe Ninja",
			-- 06/11/2026 (pedido do usuário): saiu a execução
			-- 16/11/2026 (texto do usuário, exato): esquiva recarrega sem limite; só o revide é até 3 vezes
			Description = "+{1.Chance} de crítico\n\nComeça a partida com 100% de esquiva que dura até se esquivar.\n\nAté 3 vezes na partida, quando esquivar, revida com um golpe de {3.Multiplier} do seu ataque\n\nEm Super chefes, o revide causa metade do dano.\n\nAo causar um crítico, recebe 100% de esquiva que dura até se esquivar.",
			-- Arena (17/11/2026): o atordoamento em segundos
			ArenaDescription = "+{1.Chance} de crítico\n\nComeça a partida com 100% de esquiva que dura até se esquivar.\n\nAté 3 vezes na partida, quando esquivar, revida com um golpe de {3.Multiplier} do seu ataque e congela o inimigo enquanto revida\n\nAo causar um crítico, recebe 100% de esquiva que dura até se esquivar.",
			Fx = "Ninja",
			Effects = {
				{ Type = "Crit", Chance = 0.1 },
				-- 15/11/2026 (pedido do usuário): sempre 3 recargas, com qualquer estrela (o +1 por estrela saiu no mesmo dia)
				-- 16/11/2026 (pedido do usuário): sem limite de recargas (sem Recharges = todo crítico recarrega)
				{ Type = "FirstDodge" },
				-- 15/11/2026 (pedido do usuário): esquivou (de qualquer jeito) → revida com Multiplier × o próprio Ataque
				-- (BattleEngine riposte; pode critar). Antes: o dano do golpe esquivado + 1,5x o Ataque dele
				-- 16/11/2026: o revide sai no máximo Limit vezes na luta
				-- 17/11/2026 (pedido do usuário): StunTurns = o parry paralisa quem levou o revide
				-- 18/11/2026 (pedido do usuário): metade do dano do revide em Super chefe (SuperBossShare)
				-- Arena (18/11/2026, pedido do usuário): sem atordoar; ArenaFreeze = segundos do "parry" em que quem levou fica
				-- congelado (o relógio do próximo ataque dele para; BattleEngine riposte)
				{
					Type = "DodgeRiposte",
					-- 11/12/2026 (pedido do usuário): +50% (era 0.5) e dano normal (era dano verdadeiro)
					-- 14/12/2026 (pedido do usuário): 40% (era 0.75); 16/12/2026 (pedido do usuário): 30%
					Multiplier = 0.3, -- 18/11/2026 (pedido do usuário): era 1.25 (sem estrelas; cada estrela soma +50%)
					Limit = 3,
					-- 18/11/2026 (pedido do usuário): sem StunTurns, nunca atordoa (normal = só congela no visual; Arena = ArenaFreeze)
					SuperBossShare = 0.5,
					ArenaFreeze = 0.85,
				}, -- 15/11/2026: era 3
			},
		},
		Shout = "Cappuccino assassino!",
	},
	{
		Id = "FrigoCamelo",
		Name = "Frigo Camelo",
		Rarity = "Mythic",
		Role = "Tank",
		Description = "Camelo de botas com corpo de geladeira, sempre pronto para atravessar o deserto gelado.",
		Base = { Hp = 1920, Atk = 135, Spd = 75 },
		Growth = { Hp = 23.8, Atk = 13.6, Spd = 3.3 },
		Passive = {
			Name = "Câmara Fria",
			-- 06/11/2026 (pedido do usuário): escudo pela Vida máxima de cada um; a cura virou mais escudo
			-- 17/11/2026 (pedido do usuário): escudo pela Vida máxima DO FRIGO (sem OwnMaxHp); era 12% e 8% pela de cada um
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "No começo da luta, dá a todo o time um escudo de {1.Percent} da Vida máxima do Frigo.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque também dá ao time mais {2.Percent} da Vida máxima dele de escudo.",
			-- 12/12/2026 (pedido do usuário): escudo inicial 8% >> 10%, o das cargas 10% >> 2%
			Effects = {
				{ Type = "TeamShield", Percent = 0.1 },
				{ Type = "TeamShieldEvery", Percent = 0.02, Every = 3 },
			},
		},
		Shout = "Frigo camelo!",
	},
	{
		Id = "TralaleroTralala",
		Name = "Tralalero Tralala",
		Rarity = "Secret",
		Role = "Speedy",
		Description = "Tubarão azul de três pernas que corre pela praia de tênis azul e jura que é o dono da trend.",
		-- 15/12/2026 (pedido do usuário): Vida 1750 (era 1560)
		Base = { Hp = 1750, Atk = 210, Spd = 210 },
		Growth = { Hp = 19.3, Atk = 21.2, Spd = 10.3 },
		Passive = {
			Name = "Surfe Tralalá",
			-- 26/11/2026 (pedido do usuário): cada alvo a mais leva 40% a menos que o anterior
			-- 15/12/2026 (pedido do usuário): 1º alvo 1.75x (0.875x, 0.4375x... desde 18/12/2026) e a onda é o ataque do turno, sem golpe básico depois
			Description = "{1.Chance} de chance de o ataque ser uma onda que acerta TODOS os inimigos: o primeiro leva {1.Multiplier} do seu ataque e cada um a mais leva {1.Falloff} a menos que o anterior.",
			ArenaDescription = "{1.Chance} de chance de o ataque ser uma onda que acerta todos os inimigos perto: o primeiro leva {1.Multiplier} do seu ataque e cada um a mais leva {1.Falloff} a menos que o anterior.",
			Effects = {
				{
					Type = "ExtraAttack",
					Chance = 0.3, -- 19/11/2026 (pedido do usuário): era 0.35
					Multiplier = 1.75, -- 15/12/2026 (pedido do usuário): era 1.5 (antes 1.25 em todos, 1.5, 0.7)
					Falloff = 0.5, -- 18/12/2026 (pedido do usuário): cada alvo a mais leva 50% a menos que o anterior (era 40%: 1.75x → 0.875x → 0.4375x)
					Replace = true, -- 15/12/2026 (pedido do usuário): no lugar do golpe (antes saía antes dele)
					AllTargets = true,
					Fx = "Wave",
				},
			},
		},
		Shout = "Tralalero tralalà!",
	},
	{
		Id = "TungTungTungSahur",
		Name = "Tung Tung Tung Sahur",
		Rarity = "Secret",
		Role = "Attacker",
		Description = "Tronco de madeira de olhos arregalados que bate o taco na porta até você acordar para o sahur.",
		-- 13/11/2026 (pedido do usuário): era 1600/300. 20/11/2026 (pedido do usuário): +100 de Vida e +30 de Ataque (era 2100/250)
		Base = { Hp = 2200, Atk = 280, Spd = 150 },
		Growth = { Hp = 18.9, Atk = 29.3, Spd = 7.8 },
		Passive = {
			Name = "Tung! Tung! Tung!",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Ao atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será {1.Pattern.3.Hits} pancadas no alvo; a última dá {1.Pattern.3.FinalMultiplier} do seu ataque.\n\nTodo ataque destrói {2.Percent} do escudo máximo do alvo antes do dano.",
			Effects = {
				{
					Type = "AttackPattern",
					-- 06/11/2026: última pancada 3x (era 2.5x); 20/11/2026 (pedido do usuário): 3.5x; 08/12/2026 (pedido do usuário): 2.75x
					Pattern = { {}, {}, { Hits = 3, SameTarget = true, FinalMultiplier = 2.75, Fx = "Tung" } },
					Repeat = true,
				},
				-- Quebra-escudo (08/12/2026, pedido do usuário): todo golpe tira Percent do MAIOR escudo que o alvo já teve,
				-- antes do dano; cresce com as estrelas (PassivePower)
				{ Type = "ShieldBreak", Percent = 0.15 },
			},
		},
		Shout = "Tung tung tung... SAHUR!",
	},
	{
		Id = "BombardiroCrocodilo",
		Name = "Bombardiro Crocodilo",
		Rarity = "Secret",
		Role = "Tank",
		Description = "Crocodilo que virou avião bombardeiro e passa o dia sobrevoando a ilha de boca aberta.",
		Base = { Hp = 1600, Atk = 185, Spd = 170 }, -- 13/11/2026 (pedido do usuário): era Vida 2640 e Velocidade 105
		Growth = { Hp = 33, Atk = 18.9, Spd = 4.3 },
		Passive = {
			Name = "NUKE",
			-- 30/11/2026 (pedido do usuário): texto em cargas, igual ao Glorbo (bolinhas embaixo da barra; Shared/Brainrot/ChargeRules)
			Description = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma NUKE em TODOS os inimigos com {1.Multiplier} do seu ataque.",
			ArenaDescription = "Começa o combate com {chargesStart} cargas.\n\nAo atacar, recebe uma carga.\n\nCom {charges} cargas, o seu próximo ataque será uma NUKE em todos os inimigos da Arena com {1.Multiplier} do seu ataque.",
			Effects = {
				-- 13/11/2026 (pedido do usuário): era 35% de chance por turno de bombardear todos com 0.45x
				-- Every: 1º, 5º, 9º ataque... (15/11/2026: a NUKE é o ataque do turno, no lugar do golpe)
				{ Type = "OpeningStrike", Multiplier = 3, Fx = "Bombs", Every = 4 },
			},
		},
		Shout = "Bombardiro crocodilo!",
	},
}

local byId: { [string]: Species } = {}
for _, species in LIST do
	byId[species.Id] = species
end

-- Versões de teste (16/12/2026, pedido do usuário): cópia inteira de uma espécie com outro modelo. Ficam FORA da List, então
-- não saem em ovo, pesca, inimigo, robô nem Index; só o `get` acha (brainrot já criado pelo botão DEV funciona em tudo)
local DEV_COPIES = {
	{ Id = "Morangofanto2", Name = "Morangofanto 2", From = "Morangofanto" }, -- modelo do usuário (Blockbench)
}
for _, entry in DEV_COPIES do
	local copy = table.clone(byId[entry.From])
	copy.Id, copy.Name, copy.DevOnly = entry.Id, entry.Name, true
	byId[entry.Id] = copy
end

local SpeciesConfig = {
	List = LIST,
}

-- Espécie pelo id (nil se não existir)
function SpeciesConfig.get(id: string): Species?
	return byId[id]
end

return SpeciesConfig
]=]
SOURCES["src/shared/Config/TowerBossConfig.luau"] = [=[
--[[
	TowerBossConfig — modo Chefão da Torre (pedido do usuário, 06/11/2026; regras em Shared/Brainrot/TowerBossRules,
	servidor no TowerService, tela no TowerController, aba "👑 Chefão").

	A cada RotationDays dias entra um chefe da lista Bosses (rodízio). Cada chefe é um brainrot com 3 estrelas, com a
	habilidade da espécie e mais uma habilidade só dele (Skill). Tem 4 dificuldades: o nível sobe 50 em cada uma.
	18/11/2026 (pedido do usuário; no jogo "Super chefe"): a lista Bosses agora é de HABILIDADES (a do rodízio sempre
	muda); a espécie é sorteada a cada rodízio entre todos os Prismáticos (Random.new(SpeciesSeed + rodízio), igual em
	todo servidor), e o nome = nome da espécie + Title. Cada habilidade leva os Artifacts dela, na raridade da dificuldade
	(Difficulty.ArtifactRarity: Épico, Lendário, Mítico, Prismático). TowerBossRules.current já devolve o chefe montado.
	Vencer uma dificuldade pela 1ª vez no rodízio aumenta o limite do Cofre PARA SEMPRE (VaultBonus). Vencer uma mais
	difícil conta as mais fáceis como vencidas e paga as recompensas delas também. Cada rodízio novo dá para ganhar de novo.
]]

export type Difficulty = {
	Id: string,
	Name: string,
	Level: number,
	StatBonus: number, -- +% em Vida, Ataque e Velocidade do chefe nesta dificuldade (15/11/2026: 15/30/45/60%, depois 30/60/90/120%; 17/11/2026: 50/100/150/200%, depois 75/150/225/300%)
	Size: number, -- tamanho do chefe (SizeConfig, 0–400; 15/11/2026): só o modelo, como o de um brainrot (SizeConfig.battleModelScale)
	VaultBonus: number,
	Egg: string,
	Color: Color3,
	ArtifactRarity: string, -- raridade dos artefatos do chefe nesta dificuldade (18/11/2026)
}
export type Boss = {
	Id: string,
	Species: string, -- montado pelo TowerBossRules.current (sorteado entre os Prismáticos)
	Name: string, -- montado: nome da espécie + Title
	Title: string,
	Artifacts: { string }, -- Base dos dois artefatos (ArtifactConfig), na raridade da dificuldade
	Stars: number,
	Talent: number, -- % de talento em cada stat
	StatMultiplier: number, -- luta sozinho contra 3: Vida, Ataque e Velocidade × isto (10/11/2026: era só a Vida × 3)
	Skill: { Name: string, Description: string, Effects: { any } },
	Tip: string,
}

local TowerBossConfig = {
	RotationDays = 3,
	-- Começo do 1º rodízio (os.time, UTC): 06/11/2026 00:00. Rodízio N = floor((agora − Epoch) / duração)
	Epoch = 1793923200,
	-- Atributo do Workspace do botão DEV "Mudar chefão" (DevService "CycleTowerBoss"; TowerBossRules.current)
	ShiftAttribute = "TowerBossShift",
	-- 18/11/2026 (pedido do usuário): o "Mudar Super chefe" vale em TODOS os servidores e para sempre. O número fica no
	-- DataStore (ShiftStore/ShiftKey; TowerService lê ao abrir e a cada ShiftPollSeconds) e o aviso vai na hora pelo
	-- MessagingService (ShiftTopic)
	ShiftStore = "TowerBossShift_v1",
	ShiftKey = "Shift",
	ShiftTopic = "TowerBossShift",
	ShiftPollSeconds = 60,
	-- Semente do sorteio da espécie do chefe (TowerBossRules.current; 18/11/2026)
	SpeciesSeed = 52817,
	-- Raridade das espécies que podem ser chefe (Prismático = id Secret)
	SpeciesRarity = "Secret",

	-- 20/11/2026 (pedido do usuário): VaultBonus pela metade (era 2000/4000/8000/20000)
	-- 17/11/2026 (pedido do usuário): VaultBonus dobrado de novo (era 1000/2000/4000/10000)
	-- 13/11/2026 (pedido do usuário): VaultBonus dobrado (era 500/1000/2000/5000) e um ovo garantido (EggConfig.Prizes)
	-- na 1ª vitória do rodízio, como o VaultBonus (vencer uma mais difícil paga os ovos das mais fáceis também)
	-- Parte do StatBonus que vale na Velocidade (21/11/2026, pedido do usuário: 40%; antes 0)
	SpeedBonusShare = 0.4,
	Difficulties = {
		{
			Id = "Easy",
			Name = "Fácil",
			Level = 50,
			Size = 300,
			StatBonus = 0.35, -- 18/11/2026: 35% (era 75%; 25% por um momento, voltou a pedido do usuário)
			VaultBonus = 1000,
			Egg = "EpicEgg",
			Color = Color3.fromRGB(90, 200, 110),
			ArtifactRarity = "Epic",
		},
		{
			Id = "Medium",
			Name = "Médio",
			Level = 100,
			Size = 350,
			StatBonus = 1, -- 26/11/2026 (pedido do usuário): 100% (era 70%). 18/11/2026: 70% (era 150%; 50% por um momento, voltou a pedido do usuário)
			VaultBonus = 2000,
			Egg = "LegendaryEgg",
			Color = Color3.fromRGB(255, 205, 60),
			ArtifactRarity = "Legendary",
		},
		{
			Id = "Hard",
			Name = "Difícil",
			Level = 150,
			Size = 400,
			StatBonus = 1.75, -- 26/11/2026 (pedido do usuário): 175% (era 125%). 18/11/2026: 125% (era 250%, antes 225%; 100% por um momento, voltou a pedido do usuário)
			VaultBonus = 4000,
			Egg = "MythicEgg",
			Color = Color3.fromRGB(255, 130, 50),
			ArtifactRarity = "Mythic",
		},
		{
			Id = "Expert",
			Name = "Expert",
			Level = 200,
			Size = 400,
			StatBonus = 2.25, -- 11/12/2026 (pedido do usuário): 225% (era 250%). 18/11/2026: 250% (era 400%, antes 300%; 200% por um momento, voltou a pedido do usuário)
			VaultBonus = 10000,
			Egg = "SecretEgg",
			Color = Color3.fromRGB(230, 60, 80),
			ArtifactRarity = "Secret",
		},
	} :: { Difficulty },

	Bosses = {
		-- Chefe de teste (06/11/2026): força levar escudo no time
		{
			Id = "ShieldHunter",
			Species = "TralaleroTralala", -- só de reserva: a espécie do rodízio é sorteada (TowerBossRules.current)
			Name = "Tralalero Caçador de Escudos",
			Title = "Caçador de Escudos",
			-- 26/11/2026 (pedido do usuário): Julgamento de Eyros + Chamas de Goes (era Carapaça de Dziga + Julgamento).
			-- A parte das Chamas que passa do escudo para a Vida conta como golpe em quem TEM escudo (ShieldMultiplier):
			-- o BattleEngine decide o Caçador pelo escudo de antes do golpe (rollDamage), nunca pelo que sobrou
			Artifacts = { "Judgment", "Torch" },
			Stars = 3,
			Talent = 50,
			StatMultiplier = 3,
			Skill = {
				Name = "Caçador de Escudos",
				Description = "Causa +225% de dano em quem está SEM escudo e só 25% do dano em quem tem escudo.",
				Effects = { { Type = "ShieldHunter", NoShieldMultiplier = 3.25, ShieldMultiplier = 0.25 } }, -- 17/11/2026: 0.2 de novo (14/11: 0.15), depois 0.25; 21/11/2026: sem escudo +225% (3.25; era 2.5 = +150%)
			},
			Tip = "Leve brainrots com escudo (habilidade ou árvore de skills): sem escudo ele derruba o time.",
		},
		-- 15/11/2026 (pedido do usuário): as mesmas regras do Tralalero (3 estrelas, 50% de talento, stats × 3).
		-- Fúria sem fim: +10% de Ataque (= de dano) a cada turno de QUALQUER um na luta, sem teto (AttackStacking + EveryTurn)
		{
			Id = "EndlessFury",
			Species = "BrrBrrPatapim", -- só de reserva: a espécie do rodízio é sorteada (TowerBossRules.current)
			Name = "Brr Brr Patapim da Fúria Sem Fim",
			Title = "da Fúria Sem Fim",
			-- 18/11/2026 (pedido do usuário): Chamas de Goes + Lâmina de Dante
			Artifacts = { "Torch", "Scythe" },
			Stars = 3,
			Talent = 50,
			StatMultiplier = 3,
			Skill = {
				Name = "Fúria sem fim",
				Description = "Todo turno causa +10% de dano, sem limite, e fica 5% mais tank: recebe 5% menos dano.",
				-- 15/11/2026 (pedido do usuário): +5% de redução de dano por turno (GuardPerTurn), até o teto universal de 90%
				-- (CombatConfig.MaxDamageReduction)
				Effects = {
					{
						Type = "AttackStacking",
						PerTurn = 0.1,
						Max = 1e9,
						EveryTurn = true,
						GuardPerTurn = 0.05,
						GuardMax = 0.9,
					},
				},
			},
			Tip = "Ele fica mais forte a cada turno: leve muito dano e velocidade para derrubar ele rápido.",
		},
	} :: { Boss },
}

return TowerBossConfig
]=]
SOURCES["src/shared/Config/TowerConfig.luau"] = [=[
--[[
	TowerConfig — a Torre de Batalha (13/11/2026, pedido do usuário: virou uma escalada por dificuldades).

	Sete dificuldades (Stages) de FloorsPerStage (30) andares cada: Novato 1–30, Fácil 31–60, Médio 61–90, Difícil
	91–120, Muito difícil 121–150, Pesadelo 151–180 e Inferno 181–210 (24/11/2026; só aparece depois do Pesadelo).
	Cada uma é uma subida: começa no 1º andar dela e, vencendo, sobe sozinho para o próximo, com a Vida que sobrou (+ HealPerFloor). A cada MiniBossEvery (10) andares tem um mini chefe
	(andares 10 e 20 da dificuldade) e no último (30) o chefe. Mini chefe vencido: o time recupera MiniBossHeal (50%) da
	Vida máxima (só quem está de pé). Chefe vencido = dificuldade completa: na 1ª vez paga o Reward dela e libera a
	próxima. Caiu, a subida acaba; recomeça do 1º andar da dificuldade.

	Aura (XP) por inimigo derrotado, na hora em que ele cai (13/11/2026): um inimigo de nível X dá a cada brainrot do
	time KillAuraShare(X) do XP que falta para ir do nível X ao X+1 (Shared/Brainrot/BrainrotStats.xpCurve). A fração
	vai em linha reta entre os pontos de KillAura (nível 1 = 35,28%, 50 = 23,52%, 100 = 15,68%, 150 = 9,8%, 200 = 1,96%). Mini chefe
	vale MiniBossAura (3x) e chefe BossAura (6x). Vale na Torre e no Chefão (PvP e Arena não dão). Brainrot do time com
	15 a 39 níveis a menos que o inimigo ganha 30% disso, com 40 ou mais a menos 8% (AuraLevelGap; eram 50% e 10%).

	Recompensa de cada dificuldade na 1ª vez (Stages[n].Reward): +EventBonusPerStage (15%) em tudo o que os eventos
	pagam (Server/Events/Reward.bonus, pelo data.TowerStages), diamantes, um ovo de prêmio (vai para a mochila) e, no
	Pesadelo, um título.

	Inimigos (24/11/2026, pedido do usuário: a Torre inteira refeita pelas regras dele, sem Poder-alvo nem calibragem):
	  - Nível = número do andar (Inferno: 200 em todos, Level).
	  - Andares comuns: raridade, estrelas e tamanho sorteados por inimigo (igual no servidor e na tela) pelos pesos de
	    cada dificuldade (Rarities / StarWeights: From no 1º andar, To no 29º, em linha reta) e pelo tamanho que sobe de
	    Sizes.From a Sizes.To (com um pouco de sorteio, SizeJitter). Talento de Talent.From a Talent.To (26/11/2026:
    Novato 10→20%, Fácil 20→30, Médio 30→40, Difícil 40→55, Muito difícil 55→70, Pesadelo 70→85, Inferno 85→100).
	  - Artefatos: ArtifactCount por inimigo (Difícil 1, Muito difícil para cima 2) na raridade ArtifactRarities (sorteada
	    por artefato quando são várias), tipo sorteado pela etiqueta da espécie (BattleTagConfig) em todas as dificuldades.
	  - Reta final: os FinalStretch.Floors (5) andares antes do chefe com Vida e Ataque × (1 + FinalStretch.Bonus) (+25%).
	  - Mini chefe (andares 10 e 20; MiniBossScaling): 400% de tamanho, Vida e Ataque × 2,5, Velocidade × 1,1.
	    Chefe (30; BossScaling): 500% (tamanho só dos NPCs, SizeConfig.NpcMax), Vida e Ataque × 3,5, Velocidade × 1,2.
	    Chefe em time (Inferno, AsMiniBoss): três com os números do mini chefe. Estrelas dos chefes: BossStars / MiniBossStars.
	  - 3★ (24/11/2026, pedido do usuário): do Muito difícil ao Inferno só na reta final (FinalStarWeights) e no chefe do
	    30; nenhuma dificuldade tem mais 3★ que o Inferno.
	Conta em Shared/Brainrot/TowerRules; conferir com `lune run tools/battlesim/tower_check`.
]]

local SpeciesConfig = require(script.Parent.SpeciesConfig)

export type Reward = { Egg: string }

-- Um chefe com artefatos fixos (Inferno; ids do ArtifactConfig, ex.: "Cactus_Secret")
-- Stats: Vida e Ataque desse mini chefe × isto, em cima do MiniBossStats da dificuldade (nil = 1; 26/11/2026)
export type BossMember = { Species: string, Name: string, Artifacts: { string }?, Stats: number? }

export type Boss = {
	Name: string,
	Species: string,
	Kind: string, -- "MiniBoss" ou "Boss"
	Artifacts: { string }?, -- artefatos fixos (nil = sorteados pelo ArtifactCount da dificuldade)
	Team: { BossMember }?, -- chefe em time (Inferno): todos lutam juntos, o 1º na frente
	AsMiniBoss: boolean?, -- o chefe (time) luta com os números do mini chefe (TowerConfig.MiniBossScaling)
	Stats: number?, -- mini chefe: Vida e Ataque × isto (BossMember.Stats)
}

export type Floor = {
	Enemies: { { any } },
	Coins: number,
	Boss: Boss?,
}

-- Coins: moedas fixas, sem o multiplicador (14/11/2026, pedido do usuário)
export type StageReward = { Diamonds: number, Coins: number?, Egg: string?, Title: string?, Unlocks: { string }? }

-- Peso de uma raridade (ou de um número de estrelas) no 1º andar (From) e no 29º (To); em linha reta no meio
export type Weight = { Rarity: string?, Stars: number?, From: number, To: number }

export type Stage = {
	Name: string,
	Color: Color3,
	Nightmare: boolean?, -- letra animada de preto e vermelho (Client/TowerController)
	Fire: boolean?, -- letra animada de vermelho, laranja e amarelo (Inferno)
	-- Só aparece na tela depois de completar a dificuldade de antes (Inferno: a janela cresce e ganha a 3ª linha)
	HiddenUntilUnlocked: boolean?,
	Level: number?, -- nível fixo de todos os inimigos (nil = o número do andar)
	CardLabel: string?, -- texto embaixo do quadro (nil = "NV. primeiro-último")
	-- Multiplicador a mais nos 3 stats de todos os inimigos da dificuldade (TowerConfig.extraStats): Base no rebirth 0 e
	-- o PODER sobe PerRebirth do de rebirth 0 a cada rebirth, em linha reta (26/11/2026: 0,2 = +20% do Poder de rebirth
	-- 0 por rebirth; os stats sobem (1 + PerRebirth × rebirths)^(2/3), porque o Poder é √(Vida × Ataque × Velocidade))
	-- (Inferno, 24/11/2026; TowerConfig.extraStats). First (04/12/2026): o 1º rebirth soma First no lugar do PerRebirth
	-- (Inferno: +20% no 1º, +7,5% em cada um depois, para sempre)
	-- Late (16/12/2026): do rebirth From + 1 em diante cada um soma Late.PerRebirth no lugar do PerRebirth
	ExtraStats: {
		Base: number,
		PerRebirth: number,
		First: number?,
		Late: { From: number, PerRebirth: number }?,
	}?,
	-- Mutação dos chefes pelos rebirths do jogador (Inferno, 24/11/2026): a de maior From que ele já tem (From = quantos
	-- rebirths). MiniBoss = os dois mini chefes, Boss = o chefe do 30. Member = só aquele do time do chefe (nº no
	-- Boss.Team; nil = todos; 26/11/2026). Soma nos stats como num brainrot
	BossMutations: {
		MiniBoss: { { From: number, Mutation: string, Member: number? } }?,
		Boss: { { From: number, Mutation: string, Member: number? } }?,
	}?,
	-- Mutação dos inimigos comuns pelos rebirths (Inferno, 04/12/2026): rebirth → fração Dourada e Arco-íris (vale a de
	-- maior rebirth que o jogador já tem). Cada inimigo tem um número fixo de 0 a 1 (TowerConfig.commonMutation): abaixo
	-- de Rainbow = Arco-íris, abaixo de Rainbow + Golden = Dourado; quem mutou nunca desmuta
	CommonMutations: { [number]: { Golden: number?, Rainbow: number? } }?,
	-- 3★ pelos rebirths (Inferno, 04/12/2026): andar → espécie → rebirth em que ela fica 3★ naquele andar (chefes
	-- também); quem não está na lista do andar fica no máximo 2★
	-- Andar comum com lista: os inimigos SÃO os três da lista (TowerRules commonPlan; 16/12/2026)
	ThreeStarsFrom: { [number]: { [string]: number } }?,
	-- 3★ nos andares comuns SEM lista no ThreeStarsFrom (Inferno 181–204, 16/12/2026): rebirth → fração que fica 3★ (vale
	-- a de maior rebirth que o jogador já tem). Número fixo por inimigo: quem virou 3★ continua 3★
	CommonThreeStars: { [number]: number }?,
	CardColors: { Color3 }?, -- fundo do quadro liberado (nil = o azul de sempre)

	-- Inimigos dos andares comuns (24/11/2026, regras do usuário)
	Rarities: { Weight }, -- raridades (pesos)
	StarWeights: { Weight }, -- estrelas (pesos)
	-- Estrelas da reta final (andares 25–29, FinalStretch; nil = StarWeights); From no 25º, To no 29º
	FinalStarWeights: { Weight }?,
	-- Quantos 3★ em cada andar da reta final, do 25º ao 29º (o resto 2★, menos quem tirou menos que 2★ no StarWeights;
	-- no lugar do FinalStarWeights; Pesadelo)
	FinalThreeStars: { number }?,
	-- Sem rebirth, nenhum inimigo da dificuldade (chefes também) passa destas estrelas na raridade dele (Inferno:
	-- Prismático no máximo 2★; 02/12/2026, pedido do usuário)
	NoRebirthMaxStars: { [string]: number }?,
	Sizes: { From: number, To: number }, -- tamanho no 1º andar e no 29º
	-- Talento (%, atual = teto, igual nos 3 stats) no 1º andar e no 29º, em linha reta; mini chefes no meio do caminho,
	-- chefe do 30 com o To (26/11/2026, pedido do usuário)
	Talent: { From: number, To: number },
	-- Uma espécie de fora das Rarities que entra em UM andar sorteado entre os andares Floors (dentro da dificuldade)
	-- no lugar de um dos inimigos (Pesadelo: a Giraffa Celeste, a única Épica, num andar da reta final)
	Guest: { Species: string, Floors: { number } }?,
	ArtifactCount: number, -- artefatos em cada inimigo (andares e chefes; chefe com Artifacts fixos fica com os dele)
	ArtifactRarities: { string }?, -- raridade de cada artefato (várias = sorteada por artefato)
	-- Vida e Ataque do chefe do 30 / dos mini chefes × isto, em cima do BossScaling/MiniBossScaling (nil = 1;
	-- 26/11/2026, rebalanceio do Pesadelo e do Inferno)
	BossStats: number?,
	MiniBossStats: number?,
	BossSpeed: number?, -- Velocidade do chefe do 30 × isto, no lugar da do Scaling (nil = a do Scaling; 16/12/2026)
	-- Escudo de início nos mini chefes e no chefe (fração da Vida máxima de cada um; nil = sem; Inferno 5%, 26/11/2026)
	BossShield: number?,
	-- Escudo de início para quem já tem From rebirths, no lugar do BossShield: Common = inimigos comuns, Boss = mini chefes
	-- e chefe (16/12/2026; TowerConfig.startShield)
	LateShield: { From: number, Common: number, Boss: number }?,
	FinalBonus: number?, -- Vida e Ataque a mais na reta final (nil = TowerConfig.FinalStretch.Bonus)
	BossStars: number, -- estrelas do chefe (e dos mini chefes, sem MiniBossStars)
	MiniBossStars: number?, -- estrelas dos mini chefes (nil = BossStars)

	MiniBosses: { BossMember },
	-- AsMiniBoss: o time do chefe luta com os números do mini chefe (Inferno: três mini chefes)
	Boss: { Species: string, Name: string, Artifacts: { string }?, Team: { BossMember }?, AsMiniBoss: boolean? },
	Reward: StageReward,
}

local TowerConfig = {
	-- Distância máxima (studs) da entrada da Torre para poder lutar
	MaxDistance = 30,

	FloorsPerStage = 30,
	MiniBossEvery = 10, -- andares 10 e 20 de cada dificuldade: mini chefe; o 30: chefe

	-- Aura por inimigo derrotado: fração do XP do nível dele (Level → Share), em linha reta entre os pontos
	KillAura = {
		-- 13/11/2026 (pedido do usuário): tudo 30% menor (era 90/60/40/25/5%), depois mais 20%
		-- (era 63/42/28/17,5/3,5%) e mais 30% (era 50,4/33,6/22,4/14/2,8%)
		{ Level = 1, Share = 0.3528 },
		{ Level = 50, Share = 0.2352 },
		{ Level = 100, Share = 0.1568 },
		{ Level = 150, Share = 0.098 },
		-- 27/11/2026 (pedido do usuário: inimigo de nível maior dá SEMPRE mais Aura que um de nível menor). Era só o ponto
		-- 200 com 0,0196, e a Aura caía do 150 em diante (151: 73K, 180: 58K, 200: 29K). Agora quantos inimigos comuns
		-- sobem um nível continua no ritmo de antes do 150 (100: 15, 150: 24, 175: 29, 200: 35) e a Aura sobe nível a
		-- nível do 1 ao 200 (150: 72,9K, 180: 89,9K, 200: 99,1K)
		{ Level = 175, Share = 0.0811 },
		{ Level = 200, Share = 0.0672 },
	},
	MiniBossAura = 3, -- mini chefe dá 3x a Aura de um inimigo comum do mesmo nível
	BossAura = 6, -- chefe: 6x
	-- Multiplica TODA Aura (XP) ganha no jogo: a dos inimigos que caem na Torre e no Chefão é a única fonte
	-- (TowerRules.killAura). 14/11/2026 (pedido do usuário): -15%
	AuraGain = 0.85,
	-- Inimigo de nível alto dá menos Aura (24/11/2026, pedido do usuário): do nível To em diante × Share (25% a menos);
	-- de From até To cai em linha reta de 1 até Share, para nenhum nível antes do 60 dar mais Aura que o 60
	HighLevelAura = { From = 40, To = 60, Share = 0.75 },
	-- Inimigo do nível To em diante dá Share da Aura, em cima do HighLevelAura (26/11/2026, pedido do usuário: um terço
	-- a menos do nível 50 em diante); de From até To cai em linha reta de 1 até Share. From = 29 é o mais alto em que
	-- nenhum nível dá mais Aura que um nível acima dele
	LevelAuraCut = { From = 29, To = 50, Share = 2 / 3 },
	-- Brainrot do time bem mais fraco que o inimigo que caiu ganha menos (13/11/2026, pedido do usuário): Gap = quantos
	-- níveis a menos que o inimigo, a partir dali ganha Share da Aura (do maior Gap para o menor)
	AuraLevelGap = {
		-- 24/11/2026 (pedido do usuário): era 10% e 50%
		{ Gap = 40, Share = 0.08 },
		{ Gap = 15, Share = 0.3 },
	},

	-- Cada dificuldade completa (1ª vez) soma isto em tudo o que os eventos pagam (6 dificuldades = +150%)
	EventBonusPerStage = 0.15, -- 13/11/2026 (pedido do usuário): era 0.25; vale para quem já completou (a conta é na hora)

	-- Inimigos de cada andar (06/11/2026, pedido do usuário): quantos (EnemyCount: até o andar UpTo; depois 3) e o nível
	-- é o número do andar. As estrelas vêm do StarWeights de cada dificuldade
	EnemyCount = { { UpTo = 3, Count = 1 }, { UpTo = 5, Count = 2 } },
	MaxEnemies = 3,

	-- +20% no valor das tralhas por dificuldade completa (data.TowerStages; JunkService; 21/11/2026, pedido do usuário)
	JunkValuePerStage = 0.2,

	-- Dificuldade que libera o rebirth: o Inferno (24/11/2026, pedido do usuário; era o Pesadelo, 6)
	RebirthStage = 7,
	-- Super chefe, Abismo e Mina abrem ao completar esta dificuldade pela 1ª vez (o Inferno; 16/12/2026, pedido do
	-- usuário; TowerConfig.endgameOpen). Não precisa do rebirth
	EndgameStage = 7,
	EndgameLockedText = "Complete a última dificuldade da Torre para liberar",
	-- Aviso para o servidor de quem completa uma dificuldade: só desta em diante (6 = Pesadelo e Inferno; 05/12/2026,
	-- pedido do usuário)
	AnnounceFromStage = 6,

	HealPerFloor = 0.15, -- fração da Vida máxima que cada brainrot de pé recupera ao subir (02/12/2026, pedido do usuário: era 10%; 26/11/2026: 25% >> 10%; antes de 24/11/2026, 10%)
	-- Tela da Torre: "Poder necessário" = Poder do chefe do último andar da dificuldade × isto (13/11/2026)
	RecommendedPower = 1, -- 14/11/2026 (pedido do usuário): só o Poder do chefe (era 150%; antes 3x)
	MiniBossHeal = 0.5, -- ...depois de vencer um mini chefe (24/11/2026, pedido do usuário: era 40%; quem caiu continua fora)

	-- Talento dos inimigos: Stages[n].Talent (26/11/2026; a tabela antiga por andar, TalentBands, parava no andar 60 e
	-- deixava do 50 ao 210 todos com 30%)

	-- Mini chefe e chefe lutam sozinhos (24/11/2026, regras do usuário): tamanho, Vida e Ataque × Stats e Velocidade ×
	-- Speed, em cima do brainrot normal que eles são (nível, estrelas, talento, tamanho, artefatos). 500% = tamanho só
	-- dos NPCs (SizeConfig.NpcMax)
	MiniBossScaling = { Size = 400, Stats = 2.5, Speed = 1.1 },
	BossScaling = { Size = 500, Stats = 3.5, Speed = 1.2 },
	-- Reta final: os Floors andares antes do chefe (25 a 29) com Vida e Ataque × (1 + Bonus); Velocidade não
	FinalStretch = { Floors = 5, Bonus = 0.25 },
	-- Tamanho dos comuns: em linha reta de Sizes.From a Sizes.To pelos andares, ± isto × (To − From) sorteado
	SizeJitter = 0.15,

	-- Do Novato até a dificuldade UpToStage (Pesadelo), raridade Rarity nunca com mais de Stars estrelas: inimigo comum
	-- troca de raridade (sorteada de novo só entre as outras da dificuldade) e fica com as estrelas; mini chefe e chefe
	-- ficam com Stars estrelas. 02/12/2026 (pedido do usuário: Pesadelo pedia time todo Prismático): Prismático só com 1★
	-- ou menos
	StarCap = { Rarity = "Secret", Stars = 1, UpToStage = 6 },

	-- Cor da chance (seu Poder ÷ Poder do andar)
	ChanceGood = 1.1, -- "Boa chance" a partir daqui
	ChanceEven = 0.95, -- "Disputado" a partir daqui; abaixo, "Difícil"

	-- Dicas quando perde (sorteia uma)
	Tips = {
		"Coloque um Tanque (muita Vida) na frente do time.",
		"Suba o nível dos seus brainrots para ficar mais forte.",
		"Junte cópias iguais para ganhar estrelas na Máquina de Fusão.",
		"Abra ovos melhores: raridade alta = muito mais Poder.",
		"Os mini chefes curam 50% da Vida do seu time: chegue neles com todo mundo de pé.",
	},

	-- As sete dificuldades (13/11/2026; o chefe do Novato é o da foto do usuário). Reward = só na 1ª vez
	Stages = {
		{
			Name = "Novato",
			Color = Color3.fromRGB(140, 225, 70),
			Rarities = { { Rarity = "Common", From = 100, To = 100 } },
			StarWeights = { { Stars = 0, From = 100, To = 100 } },
			Sizes = { From = 25, To = 25 },
			Talent = { From = 10, To = 20 },
			-- Vida, Ataque e Velocidade × 0,75 = 65% do Poder (02/12/2026, pedido do usuário: Pesadelo ficou ~65% do Poder
			-- com as 1★ e o Prismático só com 1★; as de antes baixaram junto para a escada continuar igual)
			ExtraStats = { Base = 0.75, PerRebirth = 0 },
			ArtifactCount = 0,
			BossStars = 0,
			MiniBosses = {
				-- 24/11/2026 (pedido do usuário: raridades certas e sem o Bobrito, que é Lendário): mini chefes Incomuns
				-- (só há 4 Raros e o Fácil usa 3) e o chefe Raro. Eram Cocofanto, Giraffa (Épica) e Dom Bobrito
				{ Species = "OrangutiniAnanassini", Name = "Orangutini, o Rei do Abacaxi" },
				{ Species = "BallerinoLololo", Name = "Ballerino, o Fortão de Frappé" },
			},
			Boss = { Species = "CocofantoElefanto", Name = "Cocofanto, o Elefante de Coco" },
			Reward = { Diamonds = 100, Coins = 60000, Egg = "RareEgg" },
		},
		{
			Name = "Fácil",
			Color = Color3.fromRGB(140, 225, 70),
			-- Comuns e Incomuns, mais Incomuns (e maiores) no fim
			Rarities = { { Rarity = "Common", From = 75, To = 25 }, { Rarity = "Uncommon", From = 25, To = 75 } },
			StarWeights = { { Stars = 0, From = 100, To = 100 } },
			Sizes = { From = 50, To = 75 },
			Talent = { From = 20, To = 30 },
			-- Vida, Ataque e Velocidade × 0,75 = 65% do Poder (02/12/2026, pedido do usuário: Pesadelo ficou ~65% do Poder
			-- com as 1★ e o Prismático só com 1★; as de antes baixaram junto para a escada continuar igual)
			ExtraStats = { Base = 0.75, PerRebirth = 0 },
			ArtifactCount = 0,
			BossStars = 0,
			MiniBosses = {
				{ Species = "IlCactoHipopotamo", Name = "Il Cacto, o Espinhento" },
				{ Species = "BananitaDolphinita", Name = "Bananita, a Golfinha Veloz" },
			},
			Boss = { Species = "RhinoToasterino", Name = "Rhino, a Torradeira de Ferro" },
			Reward = { Diamonds = 300, Coins = 150000, Egg = "EpicEgg" },
		},
		{
			Name = "Médio",
			Color = Color3.fromRGB(140, 225, 70),
			-- Incomuns e Raros com um pouco de Épicos; alguns com 1★
			Rarities = {
				{ Rarity = "Uncommon", From = 65, To = 25 },
				{ Rarity = "Rare", From = 30, To = 55 },
				{ Rarity = "Epic", From = 5, To = 20 },
			},
			StarWeights = { { Stars = 0, From = 85, To = 55 }, { Stars = 1, From = 15, To = 45 } },
			Sizes = { From = 75, To = 125 },
			Talent = { From = 30, To = 40 },
			-- Vida, Ataque e Velocidade × 0,75 = 65% do Poder (02/12/2026, pedido do usuário: Pesadelo ficou ~65% do Poder
			-- com as 1★ e o Prismático só com 1★; as de antes baixaram junto para a escada continuar igual)
			ExtraStats = { Base = 0.75, PerRebirth = 0 },
			ArtifactCount = 0,
			BossStars = 1,
			MiniBosses = {
				-- 14/11/2026: o Odin virou Lendário e foi para os mini chefes do Difícil; aqui entrou o Trulimero
				{ Species = "TrulimeroTrulichina", Name = "Trulimero, o Peixe-Gato" },
				-- 24/11/2026: o Glorbo (Lendário) saiu; a Giraffa (Épica) veio do Novato
				{ Species = "GiraffaCeleste", Name = "Giraffa, a Estrela Cadente" },
			},
			Boss = { Species = "LaVacaSaturnoSaturnita", Name = "Vaca Saturno, a Imperatriz Cósmica" },
			Reward = { Diamonds = 800, Coins = 500000, Egg = "LegendaryEgg" },
		},
		{
			Name = "Difícil",
			Color = Color3.fromRGB(225, 60, 60),
			-- 13/11/2026 (pedido do usuário): o Lirilì virou Mítico e sobraram 2 Lendários; Trippi nos dois mini chefes.
			-- 14/11/2026: o Odin virou Lendário e ficou com o 2º mini chefe
			-- Raros, Épicos e Lendários; bastantes 1★ e um ou outro 2★; um artefato Épico
			Rarities = {
				{ Rarity = "Rare", From = 50, To = 15 },
				{ Rarity = "Epic", From = 35, To = 45 },
				{ Rarity = "Legendary", From = 15, To = 40 },
			},
			StarWeights = {
				{ Stars = 0, From = 50, To = 15 },
				{ Stars = 1, From = 45, To = 70 },
				{ Stars = 2, From = 5, To = 15 },
			},
			Sizes = { From = 125, To = 225 },
			Talent = { From = 40, To = 55 },
			-- Vida, Ataque e Velocidade × 0,75 = 65% do Poder (02/12/2026, pedido do usuário: Pesadelo ficou ~65% do Poder
			-- com as 1★ e o Prismático só com 1★; as de antes baixaram junto para a escada continuar igual)
			ExtraStats = { Base = 0.75, PerRebirth = 0 },
			ArtifactCount = 1,
			ArtifactRarities = { "Epic" },
			BossStars = 2,
			MiniBosses = {
				{ Species = "TrippiTroppi", Name = "Trippi Troppi, o Caçador" },
				{ Species = "OdinDinDinDun", Name = "Odin, o Senhor do Trovão" },
			},
			Boss = { Species = "ChimpanziniBananini", Name = "Chimpanzini, o Rei Bananeiro" },
			-- Unlocks (20/11/2026, pedido do usuário): só textos; quem libera é o DepotService (Config/DepotConfig.UnlockStage):
			-- comprar no Correio (vender já vale antes) e a doação de ovo
			Reward = {
				Diamonds = 2000,
				Coins = 2000000,
				Egg = "MythicEgg",
				Unlocks = { "📮 Libera comprar no Correio", "🤝 Libera a troca de ovos" },
			},
		},
		{
			Name = "Muito difícil",
			Color = Color3.fromRGB(205, 30, 115),
			-- Épicos, Lendários e Míticos; tudo 2★ e alguns poucos 3★ (só na reta final); dois artefatos Míticos
			Rarities = {
				{ Rarity = "Epic", From = 45, To = 10 },
				{ Rarity = "Legendary", From = 40, To = 40 },
				{ Rarity = "Mythic", From = 15, To = 50 },
			},
			StarWeights = { { Stars = 2, From = 100, To = 100 } },
			FinalStarWeights = { { Stars = 2, From = 90, To = 75 }, { Stars = 3, From = 10, To = 25 } },
			Sizes = { From = 225, To = 300 },
			Talent = { From = 55, To = 70 },
			-- Vida, Ataque e Velocidade × 0,75 = 65% do Poder (02/12/2026, pedido do usuário: Pesadelo ficou ~65% do Poder
			-- com as 1★ e o Prismático só com 1★; as de antes baixaram junto para a escada continuar igual)
			ExtraStats = { Base = 0.75, PerRebirth = 0 },
			ArtifactCount = 2,
			ArtifactRarities = { "Mythic" },
			BossStars = 2, -- 24/11/2026 (pedido do usuário: 3★ era forte demais, a Pirueta da Ballerina 3★ = 6,9x)
			MiniBossStars = 2,
			MiniBosses = {
				{ Species = "FrigoCamelo", Name = "Frigo, a Câmara Fria" },
				-- 13/11/2026: o Lirilì (Mítico) entrou no lugar da Boneca Ambalabu
				{ Species = "LiriliLarila", Name = "Lirilì, o Guardião do Tempo" },
			},
			Boss = { Species = "BallerinaCappuccina", Name = "Ballerina, a Prima Donna" },
			Reward = { Diamonds = 5000, Coins = 15000000, Egg = "MasterEgg" },
		},
		{
			Name = "Pesadelo",
			Color = Color3.fromRGB(220, 20, 20),
			Nightmare = true,
			-- Lendários, Míticos e Prismáticos (mais Prismáticos, ainda mais no fim); 2★, com 3★ só na reta final (menos que
			-- no Inferno; 24/11/2026, pedido do usuário: era 40% 2★ e o resto 3★ no Pesadelo inteiro);
			-- a Giraffa Celeste (única Épica) num andar da reta final; artefatos Míticos (02/12/2026, pedido do usuário: eram
			-- Míticos e Prismáticos misturados)
			Rarities = {
				{ Rarity = "Legendary", From = 30, To = 10 },
				{ Rarity = "Mythic", From = 30, To = 20 },
				{ Rarity = "Secret", From = 40, To = 70 },
			},
			-- 20% de 1★ (02/12/2026, pedido do usuário; era tudo 2★), também na reta final. Prismático só sai com 1★
			-- (TowerConfig.StarCap): quem tirou 2★ ou 3★ é Lendário ou Mítico
			StarWeights = { { Stars = 1, From = 20, To = 20 }, { Stars = 2, From = 80, To = 80 } },
			-- 02/12/2026 (pedido do usuário: o sorteio deu três 3★ no 176 e no 179, 1,35M e 1,23M, acima até do Inferno):
			-- quantos 3★ em cada andar da reta final, fixo e escolhido pelo Poder de cada andar (175–179: 794K, 879K, 817K,
			-- 881K, 970K), para a curva subir sem pulo
			FinalThreeStars = { 0, 0, 2, 2, 1 },
			Sizes = { From = 300, To = 350 },
			Talent = { From = 70, To = 85 },
			Guest = { Species = "GiraffaCeleste", Floors = { 25, 29 } },
			ArtifactCount = 2,
			ArtifactRarities = { "Mythic" },
			BossStars = 3,
			MiniBossStars = 2,
			-- Chefe do 30 (Tung) com 45% da Vida e do Ataque do BossScaling (02/12/2026, pedido do usuário: era 0,34, posto
			-- em 26/11/2026 para o Tung ficar abaixo do Trio Infernal; no mesmo dia ficou sem corte e depois 0,45, igual ao Trio)
			-- 0,59 desde 02/12/2026 (pedido do usuário: com o Tung 1★ ficava 518K, abaixo da reta final; 0,59 = 65% do Poder
			-- de antes, como o resto do Pesadelo)
			BossStats = 0.59,
			-- Mini chefes (Prismáticos, 1★ pelo StarCap) com 85% da Vida e do Ataque = 65% do Poder de antes (02/12/2026)
			MiniBossStats = 0.85,
			-- Reta final (andares 25–29) +15% de Vida e Ataque (27/11/2026, pedido do usuário: Pesadelo difícil demais, o muro
			-- era o 179; era o +25% do FinalStretch). O Inferno segue acima (+20%)
			FinalBonus = 0.15,
			MiniBosses = {
				{ Species = "BombardiroCrocodilo", Name = "Bombardiro Imperador" },
				{ Species = "BrrBrrPatapim", Name = "Patapim, a Floresta Viva" },
			},
			Boss = { Species = "TungTungTungSahur", Name = "Tung Tung Tung Sahur, o Pesadelo" },
			-- 27/11/2026 (pedido do usuário): ovo de Mestre (era o Prismático, SecretEgg)
			Reward = { Diamonds = 12000, Coins = 50000000, Egg = "MasterEgg", Title = "Conquistador da Torre" },
		},
		-- Inferno (24/11/2026, pedido do usuário): só aparece depois do Pesadelo (a janela da Torre cresce e ele entra
		-- numa 3ª linha). Todos os inimigos no nível 200. Chefes com artefatos escolhidos pelo usuário, todos Prismáticos; o
		-- chefe do 30 são três mini chefes Prismáticos juntos (AsMiniBoss)
		{
			Name = "Inferno",
			Color = Color3.fromRGB(255, 120, 30),
			Fire = true,
			HiddenUntilUnlocked = true,
			Level = 200,
			CardLabel = "NV. 200",
			-- +20% do Poder de rebirth 0 a cada rebirth, sem juros (26/11/2026, pedido do usuário: 969K → 1,16M → 1,36M...;
			-- era +15% nos stats, que somava ~30% de Poder por rebirth; antes +10%; aviso na janela do rebirth). Base 0,75
			-- desde 26/11/2026 (rebalanceio, pedido do usuário: era 1, impossível sem tudo 3★; calibrado para o time
			-- Patapim/Tung/Cappuccino 2★ 300% teto 80 nível 200 com a árvore de combate passar ~60% com 0 rebirth:
			-- `lune run tools/battlesim/tower_team`). 0,8 desde 26/11/2026 (pedido do usuário: fácil demais com as skills
			-- no máximo; ~+10% de Poder no rebirth 0, stats × 1,1^(2/3))
			-- 04/12/2026 (pedido do usuário): Poder +20% do de rebirth 0 no 1º rebirth e +7,5% em cada um depois, para
			-- sempre (era +20% em todos); as 3★ e mutações por rebirth vêm por cima (ThreeStarsFrom, CommonMutations)
			-- 16/12/2026 (pedido do usuário: do 10º ao 15º subia só ~3% cada, porque as 3★ e mutações acabavam no 10º):
			-- +8% em cada um do 11º em diante (Late), junto com as 3★ dos andares 181–204 (CommonThreeStars). Com +10%
			-- e todos 3★, nenhum dos 455 trios perfeitos passava o 15º
			ExtraStats = { Base = 0.8, PerRebirth = 0.055, First = 0.2, Late = { From = 10, PerRebirth = 0.08 } },
			-- O Trio Infernal segue o mesmo Late (16/12/2026, pedido do usuário: saiu o aumento próprio dele, +12% e depois +16%)
			-- Sem rebirth, Prismático no máximo 2★, chefes também (02/12/2026, pedido do usuário: Inferno impossível no
			-- rebirth 0); do 1º rebirth em diante, 3★ como antes
			NoRebirthMaxStars = { Secret = 2 },
			-- 26/11/2026 (rebalanceio): reta final sem o +25% (as 3★ já sobem) e o Trio Infernal com 36% da Vida e do
			-- Ataque do mini chefe (era a parede: 0% mesmo com a Vida cheia). Reta final +20% desde 26/11/2026 (pedido do
			-- usuário: acima da do Pesadelo; com 0 ficava ~929K contra ~1,09M, agora ~1,12M)
			-- 0 desde 16/12/2026 (pedido do usuário: recalibrar depois de consertar as 3★ do 205 ao 209, que sozinhas já
			-- deixam a reta final acima do Pesadelo; com 0,2 o melhor time perfeito passava 13% no 9º rebirth)
			FinalBonus = 0,
			-- 0,315 desde 26/11/2026 (talento novo 85→100%: o Trio ficou no Poder de antes, ~1,07M; era 0,36). 0,45 desde
			-- 02/12/2026 (pedido do usuário)
			-- 0,5 desde 16/12/2026 (recalibragem: o time chega mais inteiro no Trio). Time perfeito: ~45% no 9º rebirth
			-- 0,8 desde 16/12/2026, mais tarde (pedido do usuário): Trio com 2x de Vida e Ataque (2,5 do mini chefe × 0,8; era
			-- 1,25x) e 1,3x de Velocidade (BossSpeed; era 1,1x)
			BossStats = 0.8,
			BossSpeed = 1.3,
			-- Mini chefes e os três do Trio Infernal começam com escudo de 5% da Vida máxima (26/11/2026, pedido do usuário)
			BossShield = 0.05,
			-- Do 10º rebirth em diante (16/12/2026, pedido do usuário): todos os comuns 5%, mini chefes e Trio 15%
			LateShield = { From = 10, Common = 0.05, Boss = 0.15 },
			-- Mutações (04/12/2026, pedido do usuário: Dourado desde o 2º rebirth, Arco-íris desde o 5º, tudo Arco-íris
			-- no 9º). Mini chefes Dourados no 2º e Arco-íris no 5º (era 4º). Trio Infernal um por vez: Dourado no 2º
			-- (Tralalero), 3º (Tung) e 4º (Patapim); Arco-íris no 5º, 7º e 9º, na mesma ordem (era Dourado 4/5/6 e
			-- Arco-íris 7/8/9)
			BossMutations = {
				MiniBoss = { { From = 2, Mutation = "Golden" }, { From = 5, Mutation = "Rainbow" } },
				Boss = {
					{ From = 2, Mutation = "Golden", Member = 3 },
					{ From = 3, Mutation = "Golden", Member = 2 },
					{ From = 4, Mutation = "Golden", Member = 1 },
					{ From = 5, Mutation = "Rainbow", Member = 3 },
					{ From = 7, Mutation = "Rainbow", Member = 2 },
					{ From = 9, Mutation = "Rainbow", Member = 1 },
				},
			},
			-- Inimigos comuns: Dourados aos poucos do 2º rebirth, Arco-íris do 5º, todos Arco-íris no 9º
			CommonMutations = {
				[2] = { Golden = 0.2 },
				[3] = { Golden = 0.4 },
				[4] = { Golden = 0.6 },
				[5] = { Golden = 0.7, Rainbow = 0.1 },
				[6] = { Golden = 0.6, Rainbow = 0.3 },
				[7] = { Golden = 0.5, Rainbow = 0.5 },
				[8] = { Golden = 0.25, Rainbow = 0.75 },
				[9] = { Rainbow = 1 },
			},
			CardColors = { Color3.fromRGB(255, 190, 90), Color3.fromRGB(215, 70, 20) },
			-- Só Míticos e Prismáticos com dois artefatos Prismáticos (tipo pela etiqueta da espécie); 2★, e 3★ só nos 5
			-- andares antes do chefe e no chefe (24/11/2026, pedido do usuário: era 3★ em tudo). Reta final de 50% 3★ no
			-- 25º a 100% no 29º (26/11/2026; era 100% em todos; continua mais 3★ que o Pesadelo, 50% → 80%)
			Rarities = { { Rarity = "Mythic", From = 40, To = 25 }, { Rarity = "Secret", From = 60, To = 75 } },
			-- 2★; as 3★ vêm do ThreeStarsFrom (04/12/2026; era o sorteio FinalStarWeights da reta final, 50% → 100%)
			StarWeights = { { Stars = 2, From = 100, To = 100 } },
			-- 3★ aos poucos (04/12/2026, pedido do usuário: o 1º rebirth com 3★ só no Patapim do 205, Bombardiro do 207,
			-- Tung do 208 e o 209 inteiro; +1 a 2 por rebirth; chefes 3★ até o 9º; reta final toda 3★ no 10º). Quem não
			-- está aqui fica 2★. Os andares comuns 181–204: CommonThreeStars
			ThreeStarsFrom = {
				[190] = { BurbaloniLuliloli = 3 }, -- mini chefe
				[200] = { BombardiroCrocodilo = 7 }, -- mini chefe
				[205] = { BrrBrrPatapim = 1, PrrPrrAquapim = 3, TralaleroTralala = 7 },
				[206] = { BallerinaCappuccina = 2, PrrPrrAquapim = 5, BrrBrrPatapim = 9 },
				[207] = { BombardiroCrocodilo = 1, PrrPrrAquapim = 4, CappuccinoAssassino = 8 },
				[208] = { TungTungTungSahur = 1, CappuccinoAssassino = 6, BrrBrrPatapim = 10 },
				[209] = { BonecaAmbalabu = 0, BombombiniGusini = 0, TralaleroTralala = 1 },
				[210] = { TralaleroTralala = 4, TungTungTungSahur = 6, BrrBrrPatapim = 8 }, -- Trio Infernal
			},
			-- Andares 181–204: 3★ aos poucos do 11º ao 15º rebirth (16/12/2026, pedido do usuário; eram 2★ para sempre)
			CommonThreeStars = { [11] = 0.1, [12] = 0.2, [13] = 0.3, [14] = 0.4, [15] = 0.5 },
			Sizes = { From = 350, To = 400 },
			Talent = { From = 85, To = 100 },
			ArtifactCount = 2,
			ArtifactRarities = { "Secret" },
			-- 2★ desde 04/12/2026 (pedido do usuário; era 3); as 3★ deles pelo ThreeStarsFrom
			BossStars = 2,
			MiniBossStars = 2,
			MiniBosses = {
				{
					Species = "BurbaloniLuliloli",
					Name = "Burbaloni, a Casca de Lava",
					-- 27/11/2026 (pedido do usuário): um Cacto virou Lâmina de Dante (eram dois Cactos)
					-- 08/12/2026 (pedido do usuário): dois Cactos de novo (a Casca de Coco perdeu os espinhos); no mesmo dia
					-- (pedido do usuário) um Cacto virou Lâmina de Dante de novo
					Artifacts = { "Cactus_Secret", "Scythe_Secret" },
					-- Mais forte que os mini chefes do Pesadelo (26/11/2026, pedido do usuário): ~56K de dano no time de teste
					-- contra ~41K deles. O Poder (~366K) engana: espinhos dobrados e a Casca de Coco não entram nele; × 2,7
					-- (Poder 759K) virava parede
					Stats = 1.3,
				},
				{
					Species = "BombardiroCrocodilo",
					Name = "Bombardiro, o Bombardeiro do Inferno",
					Artifacts = { "Torch_Secret", "Judgment_Secret" },
					-- Mais forte que os mini chefes do Pesadelo (26/11/2026, pedido do usuário): ~57K de dano contra ~41K
					Stats = 1.2,
				},
			},
			Boss = {
				Species = "TungTungTungSahur", -- foto do quadro (o do meio)
				Name = "Trio Infernal",
				AsMiniBoss = true, -- três mini chefes (400%, × 2,5, Velocidade × 1,1), não três chefes
				Team = {
					{
						Species = "BrrBrrPatapim",
						Name = "Patapim, a Raiz do Inferno",
						Artifacts = { "Cactus_Secret", "Heart_Secret" },
					},
					{
						Species = "TungTungTungSahur",
						Name = "Tung Tung Tung Sahur, o Carrasco",
						Artifacts = { "Boots_Secret", "Trident_Secret" },
					},
					{
						Species = "TralaleroTralala",
						Name = "Tralalero, o Tubarão das Cinzas",
						Artifacts = { "Boots_Secret", "Judgment_Secret" },
					},
				},
			},
			Reward = {
				Diamonds = 30000,
				Coins = 150000000,
				Egg = "SecretEgg",
				Title = "Senhor do Inferno",
				Unlocks = { "🔓 Libera o Super chefe, o Abismo e a Mina" },
			},
		},
	} :: { Stage },
}

TowerConfig.MaxFloor = #TowerConfig.Stages * TowerConfig.FloorsPerStage

-- Já completou o Inferno alguma vez? Libera o Super chefe, o Abismo e a Mina (16/12/2026, pedido do usuário). O rebirth
-- zera o TowerStages, mas só dá rebirth quem completou o Inferno: com 1 ou mais continua liberado para sempre.
-- Precisa de TowerStages e Rebirths nos dados
function TowerConfig.endgameOpen(data: any): boolean
	if typeof(data) ~= "table" then
		return false
	end
	return (tonumber(data.TowerStages) or 0) >= TowerConfig.EndgameStage or (tonumber(data.Rebirths) or 0) >= 1
end

local generated: { [number]: Floor } = {}
local pools: { [string]: { string } } = {} -- "dificuldade:raridade" → espécies, embaralhadas por dificuldade

-- Espécies de uma raridade, numa ordem sorteada por dificuldade (cada dificuldade tem a sua ordem)
function TowerConfig.poolOf(stage: number, rarity: string): { string }
	local key = `{stage}:{rarity}`
	local pool = pools[key]
	if pool then
		return pool
	end
	pool = {}
	for _, species in SpeciesConfig.List do
		if species.Rarity == rarity then
			table.insert(pool, species.Id)
		end
	end
	local rng = Random.new(stage * 7919 + #rarity)
	for index = #pool, 2, -1 do
		local other = rng:NextInteger(1, index)
		pool[index], pool[other] = pool[other], pool[index]
	end
	pools[key] = pool
	return pool
end

-- Andar comum: os inimigos saem do sorteio da dificuldade (Shared/Brainrot/TowerRules), não daqui
local function generate(_number: number): Floor
	return { Coins = 0, Enemies = {} }
end

-- Dificuldade do andar (1..#Stages)
function TowerConfig.stageOf(number: number): number
	return math.clamp(math.ceil(number / TowerConfig.FloorsPerStage), 1, #TowerConfig.Stages)
end

-- Primeiro e último andar de uma dificuldade
function TowerConfig.stageRange(stage: number): (number, number)
	local last = stage * TowerConfig.FloorsPerStage
	return last - TowerConfig.FloorsPerStage + 1, last
end

-- O mini chefe ou o chefe do andar (nil = andar comum)
function TowerConfig.bossOf(number: number): Boss?
	local inStage = (number - 1) % TowerConfig.FloorsPerStage + 1
	if inStage % TowerConfig.MiniBossEvery ~= 0 then
		return nil
	end
	local stage = TowerConfig.Stages[TowerConfig.stageOf(number)]
	if inStage == TowerConfig.FloorsPerStage then
		local boss = stage.Boss
		return {
			Name = boss.Name,
			Species = boss.Species,
			Kind = "Boss",
			Artifacts = boss.Artifacts,
			Team = boss.Team,
			AsMiniBoss = boss.AsMiniBoss,
		}
	end
	local mini = stage.MiniBosses[inStage // TowerConfig.MiniBossEvery]
	return if mini
		then {
			Name = mini.Name,
			Species = mini.Species,
			Kind = "MiniBoss",
			Artifacts = mini.Artifacts,
			Stats = mini.Stats,
		}
		else nil
end

-- Andar pelo número (nil fora de 1..MaxFloor)
function TowerConfig.floor(number: number): Floor?
	if number < 1 or number > TowerConfig.MaxFloor then
		return nil
	end
	local cached = generated[number]
	if cached then
		return cached
	end
	local boss = TowerConfig.bossOf(number)
	local floor: Floor = if boss
		then { Coins = 0, Enemies = { { boss.Species, number } }, Boss = boss } -- (time: TowerRules.enemies)
		else generate(number)
	generated[number] = floor
	return floor
end

-- Fração do XP do nível que um inimigo comum desse nível dá (em linha reta entre os pontos de KillAura)
-- Multiplicador secreto a mais da dificuldade (Stages[n].ExtraStats) para quem tem `rebirths` rebirths; 1 = nenhum
function TowerConfig.extraStats(stageIndex: number, rebirths: number?): number
	local stage = TowerConfig.Stages[stageIndex]
	local extra = stage and stage.ExtraStats
	if not extra then
		return 1
	end
	local count = math.max(0, math.floor(tonumber(rebirths) or 0))
	-- Poder = √(Vida × Ataque × Velocidade): stats × f dá Poder × f^1,5; para o Poder subir em linha reta, f = alvo^(2/3)
	-- First: o 1º rebirth soma ele; os outros, PerRebirth cada (nil = PerRebirth em todos)
	-- Late: os rebirths depois do From somam Late.PerRebirth
	local late = if extra.Late then math.max(0, count - extra.Late.From) else 0
	local normal = count - late
	local grow = if normal <= 0
		then 0
		elseif extra.First then extra.First + extra.PerRebirth * (normal - 1)
		else extra.PerRebirth * normal
	if extra.Late then
		grow += extra.Late.PerRebirth * late
	end
	return extra.Base * (1 + grow) ^ (2 / 3)
end

-- Escudo com que o inimigo começa a luta (fração da Vida máxima dele; 0 = sem). isBoss = mini chefe ou chefe do 30
function TowerConfig.startShield(stageIndex: number, isBoss: boolean, rebirths: number?): number
	local stage = TowerConfig.Stages[stageIndex]
	if not stage then
		return 0
	end
	local late = stage.LateShield
	if late and math.floor(tonumber(rebirths) or 0) >= late.From then
		return if isBoss then late.Boss else late.Common
	end
	return if isBoss then stage.BossShield or 0 else 0
end

-- 3★ pelo ThreeStarsFrom da dificuldade: nil = o andar não tem lista (estrelas de sempre); senão 3 ou 2
function TowerConfig.starsByRebirth(stageIndex: number, floor: number, species: string, rebirths: number?): number?
	local stage = TowerConfig.Stages[stageIndex]
	local list = stage and stage.ThreeStarsFrom and stage.ThreeStarsFrom[floor]
	if not list then
		return nil
	end
	local count = math.max(0, math.floor(tonumber(rebirths) or 0))
	local from = list[species]
	return if from and count >= from then 3 else 2
end

-- Este inimigo comum (andar `floor`, nº `index`) já ficou 3★ pelo CommonThreeStars?
function TowerConfig.commonThreeStars(stageIndex: number, floor: number, index: number, rebirths: number?): boolean
	local stage = TowerConfig.Stages[stageIndex]
	local shares = stage and stage.CommonThreeStars
	if not shares then
		return false
	end
	local count = math.max(0, math.floor(tonumber(rebirths) or 0))
	local best, share = -1, 0
	for n, value in shares do
		if n <= count and n > best then
			best, share = n, value
		end
	end
	-- Número fixo do inimigo, diferente do da mutação
	return share > 0 and Random.new(floor * 6271 + index * 197 + 11):NextNumber() < share
end

-- Mutação de um inimigo comum (andar `floor`, nº `index` no andar) pelo CommonMutations; nil = nenhuma
function TowerConfig.commonMutation(stageIndex: number, floor: number, index: number, rebirths: number?): string?
	local stage = TowerConfig.Stages[stageIndex]
	local table_ = stage and stage.CommonMutations
	if not table_ then
		return nil
	end
	local count = math.max(0, math.floor(tonumber(rebirths) or 0))
	local best = -1
	for n in table_ do
		if n <= count and n > best then
			best = n
		end
	end
	local shares = table_[best]
	if not shares then
		return nil
	end
	-- Número fixo do inimigo (o mesmo em todo rebirth: quem mutou continua mutado e só melhora)
	local roll = Random.new(floor * 9173 + index * 131 + 3):NextNumber()
	local rainbow = shares.Rainbow or 0
	if roll < rainbow then
		return "Rainbow"
	elseif roll < rainbow + (shares.Golden or 0) then
		return "Golden"
	end
	return nil
end

-- Mutação do chefe (kind "MiniBoss"/"Boss") da dificuldade para quem tem `rebirths` rebirths; nil = nenhuma.
-- member = nº do brainrot no time do chefe (Boss.Team; nil = o 1º): regra com Member vale só para ele
function TowerConfig.bossMutation(stageIndex: number, kind: string?, rebirths: number?, member: number?): string?
	local stage = TowerConfig.Stages[stageIndex]
	local rules = stage and stage.BossMutations and kind and (stage.BossMutations :: any)[kind]
	local count = math.max(0, math.floor(tonumber(rebirths) or 0))
	local who = member or 1
	local best, bestFrom = nil, -1
	for _, rule in rules or {} do
		if count >= rule.From and rule.From > bestFrom and (rule.Member == nil or rule.Member == who) then
			best, bestFrom = rule.Mutation, rule.From
		end
	end
	return best
end

-- Parte da Aura que sobra pelo nível do inimigo (HighLevelAura: 1 até From, Share do To em diante, reta no meio;
-- × LevelAuraCut, que tem a rampa dele)
function TowerConfig.highLevelAuraShare(level: number): number
	local cut = TowerConfig.HighLevelAura
	local flat = TowerConfig.LevelAuraCut
	local extra = if level <= flat.From
		then 1
		elseif level >= flat.To then flat.Share
		else 1 + (flat.Share - 1) * (level - flat.From) / (flat.To - flat.From)
	if level <= cut.From then
		return extra
	elseif level >= cut.To then
		return cut.Share * extra
	end
	return (1 + (cut.Share - 1) * (level - cut.From) / (cut.To - cut.From)) * extra
end

function TowerConfig.killAuraShare(level: number): number
	local points = TowerConfig.KillAura
	if level <= points[1].Level then
		return points[1].Share
	end
	for index = 2, #points do
		local low, high = points[index - 1], points[index]
		if level <= high.Level then
			local t = (level - low.Level) / (high.Level - low.Level)
			return low.Share + (high.Share - low.Share) * t
		end
	end
	return points[#points].Share
end

return TowerConfig
]=]
SOURCES["src/shared/Dungeon/DungeonRules.luau"] = [=[
--[[
	DungeonRules — contas do Portal da Masmorra (09/12/2026, pedido do usuário; números em Config/DungeonConfig, nota
	notas/Portal da Masmorra.md). Iguais no servidor (DungeonService) e na tela (DungeonController, BattleController).

	  DungeonRules.recommended(dificuldade)        → Poder recomendado (3 × o Poder médio da Reference)
	  DungeonRules.roleOf(espécie)                 → { [funçãoId] = true } (Tanque, Lutador, Assassino)
	  DungeonRules.enemies(dificuldade, sala, semente) → inimigos da sala (formato de TowerRules.Enemy)
	  DungeonRules.blessings(sala, semente)        → { { Blessing, Count } } bênçãos sorteadas que os inimigos têm
	  DungeonRules.unitBonuses(cartas, função)     → multiplicadores de stat e efeitos das cartas para a posição
	  DungeonRules.rollOffer(rng, estado)          → 3 cartas { { Id, Rarity, Revive? } }
	  DungeonRules.describe(oferta, cartas, nomes?) → textos da carta (título, linha, antes >> depois)
	  DungeonRules.chestLoot(dificuldade, sala)    → { Diamonds, Coins } que o Guardião da sala põe no baú (10/12/2026)
	  DungeonRules.chestCap(dificuldade)           → teto do baú { Diamonds, Coins } ou nil (sem limite)
	  DungeonRules.chestAdd(dificuldade, baú, prêmio) → baú novo com o teto e o que entrou de verdade
	  DungeonRules.shardsFor(dificuldade, sala)    → estilhaços que o Guardião da sala dá
	  DungeonRules.shardsAdd(dificuldade, já ganhos, estilhaços, sala?) → quantos entram com o teto por descida
	  DungeonRules.keys(estado, agora)             → chaves do baú agora e a hora das próximas (data.DungeonKeys)
	  DungeonRules.spendKey(estado, agora)         → estado novo depois de gastar uma (nil = sem chave)

	cartas = id da carta → soma dos valores pegos nesta masmorra (+ "Guardian" = cargas da Segunda chance).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ArtifactConfig = require(Shared.Config.ArtifactConfig)
local BattleTagConfig = require(Shared.Config.BattleTagConfig)
local BrainrotConfig = require(Shared.Config.BrainrotConfig)
local DungeonConfig = require(Shared.Config.DungeonConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local SizeConfig = require(Shared.Config.SizeConfig)
local SpeciesConfig = require(Shared.Config.SpeciesConfig)
local BrainrotStats = require(Shared.Brainrot.BrainrotStats)
local TowerRules = require(Shared.Brainrot.TowerRules)
local Types = require(Shared.Types)

local DungeonRules = {}

local STATS = { "Hp", "Atk", "Spd" }

-- Brainrot "de mentira" (inimigo ou time de referência): sem mutação; talento e tamanho só se pedir (inimigos)
local function fakeBrainrot(
	id: string,
	speciesId: string,
	level: number,
	stars: number,
	talent: number?,
	size: number?
): Types.BrainrotData
	local t = talent or 0
	return {
		Id = id,
		Species = speciesId,
		Level = math.clamp(level, 1, BrainrotConfig.MaxLevel),
		Aura = 0,
		Talents = { Hp = t, Atk = t, Spd = t },
		TalentMax = { Hp = t, Atk = t, Spd = t },
		Size = size,
		Stars = stars,
		Passive = speciesId,
		Locked = false,
		Slot = 0,
		HatchedAt = 0,
		Diamonds = 0,
		DiamondMax = 0,
		Gold = 0,
	} :: any
end

local pools: { [string]: { string } } = {}
-- Espécies de uma raridade; upward = dela para cima (inimigos: todas as espécies, NeverInEggs também)
local function poolOf(rarity: string, upward: boolean?): { string }
	local key = if upward then `{rarity}+` else rarity
	local pool = pools[key]
	if not pool then
		pool = {}
		local floor = RarityConfig.get(rarity).Order
		for _, species in SpeciesConfig.List do
			local order = RarityConfig.get(species.Rarity).Order
			local fits = if upward then order >= floor else species.Rarity == rarity
			if fits then
				table.insert(pool, species.Id)
			end
		end
		table.sort(pool)
		pools[key] = pool
	end
	return pool
end

local recommendedCache: { [number]: number } = {}
function DungeonRules.recommended(difficulty: number): number
	local cached = recommendedCache[difficulty]
	if cached then
		return cached
	end
	local entry = DungeonConfig.Difficulties[difficulty]
	if not entry then
		return 0
	end
	-- Com o talento e o tamanho que os inimigos têm na sala de referência (ReferenceRoom): eles deixam os
	-- inimigos mais fortes e o recomendado sobe junto (09/12/2026, pedido do usuário)
	local reference = entry.Reference
	local pool = poolOf(reference.Rarity)
	local size = DungeonConfig.enemySize(DungeonConfig.Rooms.ReferenceRoom)
	local total = 0
	for _, speciesId in pool do
		local brainrot =
			fakeBrainrot("ref", speciesId, reference.Level, reference.Stars, DungeonConfig.EnemyTalent, size)
		total += BrainrotStats.power(brainrot)
	end
	local average = if #pool > 0 then total / #pool else 0
	local value = math.floor(average * DungeonConfig.Rooms.EnemyCount + 0.5)
	recommendedCache[difficulty] = value
	return value
end

-- Funções que a espécie cumpre (pelas etiquetas do BattleTagConfig; sem etiqueta = Lutador)
function DungeonRules.roleOf(speciesId: string?): { [string]: boolean }
	local tags = BattleTagConfig.of(speciesId)
	local result = {}
	for _, role in DungeonConfig.Roles do
		if role.Untagged and #tags == 0 then
			result[role.Id] = true
		end
		for _, tag in role.Tags do
			if table.find(tags, tag) then
				result[role.Id] = true
			end
		end
	end
	return result
end

-- Bônus somados de uma lista de entradas { Stat?, Effect?, Field?, Value, Extra? }: multiplicadores de stat e efeitos
-- do motor (Silent: sem nome de habilidade na tela)
local function accumulate(entries: { any }): ({ [string]: number }, { any })
	local mult = { Hp = 1, Atk = 1, Spd = 1 }
	local byType: { [string]: any } = {}
	local order: { string } = {}
	for _, entry in entries do
		if entry.Stat then
			mult[entry.Stat] += entry.Value
		elseif entry.Effect then
			local effect = byType[entry.Effect]
			if not effect then
				effect = { Type = entry.Effect, Silent = true }
				for key, value in entry.Extra or {} do
					effect[key] = value
				end
				byType[entry.Effect] = effect
				table.insert(order, entry.Effect)
			end
			effect[entry.Field] = (effect[entry.Field] or 0) + entry.Value
		end
	end
	local effects = {}
	for _, kind in order do
		local effect = byType[kind]
		local cap = DungeonConfig.EffectCaps[kind]
		if cap then
			for field, value in effect do
				if typeof(value) == "number" then
					effect[field] = math.min(cap, value)
				end
			end
		end
		if kind == "Execute" then
			-- Execução: Bonus somado vira o multiplicador do golpe em quem está abaixo do limite
			effect.Multiplier = 1 + (effect.Bonus or 0)
			effect.Threshold = DungeonConfig.ExecuteThreshold
			effect.Bonus = nil
		end
		table.insert(effects, effect)
	end
	return mult, effects
end

-- Raridade da bênção do degrau `tier` (10/12/2026, pedido do usuário): pela sala em que ela chega (6, 11, 16...) e
-- DungeonConfig.BlessingRarities; antes da primeira linha, Comum
local function blessingRarity(tier: number, seed: number): string
	local room = tier * DungeonConfig.BlessingEvery + 1
	local chosen = nil
	for _, step in DungeonConfig.BlessingRarities do
		if room >= step.From then
			chosen = step
		end
	end
	if not chosen then
		return "Common"
	end
	local roll = Random.new(seed + tier * 7919):NextNumber()
	for _, weight in chosen.Weights do
		roll -= weight.Chance
		if roll < 0 then
			return weight.Rarity
		end
	end
	return chosen.Weights[#chosen.Weights].Rarity
end

-- Valor de uma bênção na raridade (Flat = não cresce; Values = valor próprio por raridade, 11/12/2026)
function DungeonRules.blessingValue(blessing: any, rarity: string): number
	if blessing.Values and blessing.Values[rarity] then
		return blessing.Values[rarity]
	end
	if blessing.Flat then
		return blessing.Value
	end
	return blessing.Value * (DungeonConfig.BlessingRarityBonus[rarity] or 1)
end

-- Todas as bênçãos sorteadas até o degrau `tiers`, na ordem: { Blessing, Rarity, Value }. Sai do sorteio: a com Cap
-- que já chegou no teto (esquiva até 12%), a Once que já saiu, a com Rarity diferente da raridade do degrau (ou com
-- Values sem ela) e a com
-- MinRoom maior que a sala em que o degrau chega (11/12/2026)
local function rollTiers(tiers: number, seed: number): { { Blessing: any, Rarity: string, Value: number } }
	local sums: { [string]: number } = {}
	local result = {}
	for step = 1, tiers do
		local rarity = blessingRarity(step, seed)
		local room = step * DungeonConfig.BlessingEvery + 1
		local available = {}
		for _, blessing in DungeonConfig.Blessings do
			local cap = blessing.Cap
			-- Values sem a raridade do degrau = não sai nela (12/12/2026: Pele grossa sem Comum)
			local ok = (not blessing.Rarity or blessing.Rarity == rarity)
				and (not blessing.Values or blessing.Values[rarity] ~= nil)
				and not (blessing.Once and sums[blessing.Id])
				and not (blessing.MinRoom and room < blessing.MinRoom)
				and (not cap or (sums[blessing.Id] or 0) < cap - 1e-9)
			if ok then
				table.insert(available, blessing)
			end
		end
		local picked = available[Random.new(seed + step * 31337):NextInteger(1, #available)]
		local value = DungeonRules.blessingValue(picked, rarity)
		sums[picked.Id] = (sums[picked.Id] or 0) + value
		table.insert(result, { Blessing = picked, Rarity = rarity, Value = value })
	end
	return result
end

-- A bênção sorteada no degrau `tier` (1 = a das salas 6–10), a raridade e o valor dela
function DungeonRules.blessingOfTier(tier: number, seed: number): (any, string, number)
	local last = rollTiers(tier, seed)[tier]
	return last.Blessing, last.Rarity, last.Value
end

-- A bênção que os inimigos GANHAM ao chegar na sala (1ª sala de um degrau: 6, 11, 16...), com o total dela somado;
-- nil se a sala não traz bênção nova (10/12/2026: janela "Inimigos agora receberam" depois da carta)
function DungeonRules.newBlessing(room: number, seed: number): any?
	local every = DungeonConfig.BlessingEvery
	if room <= 1 or (room - 1) % every ~= 0 then
		return nil
	end
	local blessing, rarity, value = DungeonRules.blessingOfTier((room - 1) // every, seed)
	local count, total = 1, value
	for _, item in DungeonRules.blessings(room, seed) do
		if item.Blessing.Id == blessing.Id then
			count = item.Count
			total = item.Value
		end
	end
	-- Bateu no teto (Cap): a janela mostra só o que entrou de verdade (38% + 20% com teto 40% = +2%)
	local before = 0
	for _, item in DungeonRules.blessings(room - 1, seed) do
		if item.Blessing.Id == blessing.Id then
			before = item.Value
		end
	end
	value = math.min(value, math.max(0, total - before))
	return {
		Name = blessing.Name,
		Emoji = blessing.Emoji,
		Text = blessing.Text,
		Value = value,
		Total = total,
		Count = count,
		Rarity = rarity,
		Flat = blessing.Flat,
	}
end

-- Bênçãos dos inimigos numa sala: uma sorteada a cada BlessingEvery salas (pela semente da masmorra: a mesma masmorra
-- tem sempre as mesmas); a mesma pode sair de novo e soma. Volta { Blessing, Count, Value (soma, até o Cap) } na
-- ordem da 1ª vez que saiu
function DungeonRules.blessings(room: number, seed: number): { { Blessing: any, Count: number, Value: number } }
	local tiers = math.max(0, math.floor((room - 1) / DungeonConfig.BlessingEvery))
	local result = {}
	local byId: { [string]: any } = {}
	for _, rolled in rollTiers(tiers, seed) do
		local blessing = rolled.Blessing
		local item = byId[blessing.Id]
		if item then
			item.Count += 1
			item.Value += rolled.Value
		else
			item = { Blessing = blessing, Count = 1, Value = rolled.Value }
			byId[blessing.Id] = item
			table.insert(result, item)
		end
		if blessing.Cap then
			item.Value = math.min(item.Value, blessing.Cap)
		end
	end
	return result
end

-- boss = Guardião: as bênçãos com NoBoss (Mártir explosivo, 13/12/2026, pedido do usuário) ficam só nos comuns
local function blessingBonuses(room: number, seed: number, boss: boolean?): ({ [string]: number }, { any })
	local entries = {}
	for _, item in DungeonRules.blessings(room, seed) do
		local blessing = item.Blessing
		if boss and blessing.NoBoss then
			continue
		end
		table.insert(entries, {
			Stat = blessing.Stat,
			Effect = blessing.Effect,
			Field = blessing.Field,
			Value = item.Value,
			Extra = blessing.Extra,
		})
	end
	return accumulate(entries)
end

-- Raridades dos artefatos de um inimigo na sala (DungeonConfig.EnemyArtifacts): a da dificuldade e, a cada
-- UpgradeEvery salas, um dos lugares sobe uma (1º, 2º, 1º...) até Prismático
function DungeonRules.artifactRarities(difficulty: number, room: number): { string }
	local entry = DungeonConfig.Difficulties[difficulty] or DungeonConfig.Difficulties[1]
	local setting = DungeonConfig.EnemyArtifacts
	local base = RarityConfig.get(entry.ArtifactRarity).Order
	local top = #RarityConfig.List
	local steps = math.floor(room / setting.UpgradeEvery)
	local result = {}
	for slot = 1, setting.Count do
		-- lugar 1 sobe nos degraus 1, 3, 5...; lugar 2 nos 2, 4, 6...
		local ups = math.floor((steps + (setting.Count - slot)) / setting.Count)
		result[slot] = RarityConfig.List[math.min(top, base + ups)].Id
	end
	return result
end

local function artifactsFor(difficulty: number, room: number, speciesId: string, rng: Random): { string }
	local rarities = DungeonRules.artifactRarities(difficulty, room)
	local slot = 0
	return TowerRules.pickArtifacts(#rarities, function()
		slot += 1
		return rarities[slot]
	end, speciesId, rng)
end

-- Estrelas e mutação de um inimigo pela sala (DungeonConfig.EnemyGrowth), sorteio pelo rng da sala
local function growthOf(baseStars: number, boss: boolean, room: number, rng: Random): (number, string?)
	local growth = DungeonConfig.EnemyGrowth
	local chance = DungeonConfig.growthChance
	local stars = baseStars
	local mutation = nil
	if boss then
		if rng:NextNumber() < chance(growth.BossPlus3, room) then
			stars = 3
		end
		if rng:NextNumber() < chance(growth.BossRainbow, room) then
			mutation = "Rainbow"
		elseif rng:NextNumber() < chance(growth.BossGolden, room) then
			mutation = "Golden"
		end
	else
		if rng:NextNumber() < chance(growth.Plus3, room) then
			stars += 2
		elseif rng:NextNumber() < chance(growth.Plus2, room) then
			stars += 1
		end
		if rng:NextNumber() < chance(growth.Rainbow, room) then
			mutation = "Rainbow"
		elseif rng:NextNumber() < chance(growth.Golden, room) then
			mutation = "Golden"
		end
	end
	return math.min(stars, BrainrotConfig.MaxStars), mutation
end

-- Inimigos de uma sala (sorteio pela semente da masmorra + sala: a mesma masmorra dá sempre os mesmos). Stats = os do
-- próprio brainrot (BrainrotStats.get: nível, estrelas, talento, tamanho, mutação, artefatos) × as bênçãos; o chefe
-- com o bônus de depois da sala 50 e Vida e Ataque × 3 (DungeonConfig.Boss; 10/12/2026, pedido do usuário)
function DungeonRules.enemies(difficulty: number, room: number, seed: number): { any }
	local entry = DungeonConfig.Difficulties[difficulty] or DungeonConfig.Difficulties[1]
	local rng = Random.new(seed + room * 7919)
	local boss = DungeonConfig.isBossRoom(room)
	local count = if boss then DungeonConfig.bossCount(room) else DungeonConfig.Rooms.EnemyCount
	local function freshPool(): { string }
		local list = table.clone(poolOf(entry.Enemies.MinRarity, true))
		-- Faixa de raridades que sobe com as salas (DungeonConfig.RarityRise; 10/12/2026): cada raridade nova de cima tira
		-- a mais comum de baixo. Teto no Prismático: as de baixo continuam saindo até sobrarem as KeepTopRarities de
		-- cima (16/12/2026, pedido do usuário). Sem MaxRarity (Difícil) = teto no Prismático desde a sala 1
		local maxRarity = (entry.Enemies :: any).MaxRarity
		local topOrder = DungeonConfig.TopRarityOrder
		local rise = DungeonConfig.RarityRise
		-- Sala de começo por dificuldade (RarityRiseFrom; 11/12/2026), senão a geral
		local riseFrom = (entry :: any).RarityRiseFrom or rise.From
		local steps = if room >= riseFrom then 1 + math.floor((room - riseFrom) / rise.Every) else 0
		local top = math.min((if maxRarity then RarityConfig.get(maxRarity).Order else topOrder) + steps, topOrder)
		local bottom = math.min(
			RarityConfig.get(entry.Enemies.MinRarity).Order + steps,
			topOrder - DungeonConfig.KeepTopRarities + 1
		)
		for index = #list, 1, -1 do
			local order = RarityConfig.get((SpeciesConfig.get(list[index]) :: any).Rarity).Order
			if order > top or order < bottom then
				table.remove(list, index)
			end
		end
		if boss then
			for index = #list, 1, -1 do
				local id = list[index]
				local from = ((entry :: any).BossRarityFrom or {})[(SpeciesConfig.get(id) :: any).Rarity]
				if
					table.find(DungeonConfig.Boss.Exclude, id)
					or (count == 1 and table.find(DungeonConfig.Boss.SoloExclude, id))
					or (from and room < from)
				then
					table.remove(list, index)
				end
			end
		end
		return list
	end
	local pool = freshPool()
	local mult, effects = blessingBonuses(room, seed, boss)
	local size = if boss then DungeonConfig.Boss.Size else DungeonConfig.enemySize(room)
	local level = entry.Enemies.Level + DungeonConfig.EnemyLevelPerRoom * (room - 1) -- fakeBrainrot corta no máximo
	local bossMult = { Hp = 1, Atk = 1, Spd = 1 }
	if boss then
		-- Dupla/trio: no fim, cada stat × o StatScale do grupo (11/12/2026, pedido do usuário)
		for _, stat in STATS do
			local grow = if table.find(DungeonConfig.Boss.Late.Stats, stat)
				then DungeonConfig.bossLateBonus(room, stat)
				else 0
			local per = (DungeonConfig.Boss.StatPerGuardian :: any)[stat] or 0
			local guardians = math.max(1, math.floor(room / DungeonConfig.Boss.Every))
			bossMult[stat] = (1 + grow)
				* (DungeonConfig.Boss.StatMultiplier[stat] + per * (guardians - 1))
				* DungeonConfig.bossGroupScale(room, stat)
		end
	else
		for _, stat in STATS do
			bossMult[stat] = 1 + DungeonConfig.enemyLateBonus(room, stat)
		end
	end
	local list = {}
	for index = 1, count do
		if #pool == 0 then
			pool = freshPool()
		end
		local speciesId = table.remove(pool, rng:NextInteger(1, #pool))
		local baseStars = if boss then entry.BossStars else entry.Enemies.Stars
		local stars, mutation = growthOf(baseStars, boss, room, rng)
		local brainrot = fakeBrainrot(`d{room}e{index}`, speciesId, level, stars, DungeonConfig.EnemyTalent, size)
		if mutation then
			(brainrot :: any).Mutation = mutation
		end
		for slot, id in artifactsFor(difficulty, room, speciesId, rng) do
			local field = ArtifactConfig.SlotFields[slot]
			if field then
				(brainrot :: any)[field] = id
			end
		end
		local natural = BrainrotStats.get(brainrot)
		local stats = {}
		for _, stat in STATS do
			stats[stat] = math.max(1, math.floor(natural[stat] * bossMult[stat] * mult[stat] + 0.5))
		end
		local extra = {}
		for _, effect in effects do
			table.insert(extra, table.clone(effect))
		end
		table.insert(list, {
			Brainrot = brainrot,
			Stats = stats,
			BossName = if boss then DungeonConfig.Boss.Name else nil,
			Kind = if boss then "Boss" else nil,
			Scale = SizeConfig.battleModelScale(size),
			Size = size,
			ExtraEffects = extra,
		})
	end
	-- Fila igual à do jogador (10/12/2026, pedido do usuário): Tanque na frente, Lutador no meio, Assassino atrás
	-- (DungeonConfig.Roles pelas etiquetas; quem cumpre mais de uma fica na mais da frente); empate = mais Vida na frente. Ranged (Indo Ali) é sempre o
	-- último, até atrás da Girafa (BackLine; 16/12/2026, pedido do usuário)
	local function rank(enemy: any): number
		if BattleTagConfig.has(enemy.Brainrot.Species, "Ranged") then
			return #DungeonConfig.Roles + 3
		end
		if table.find(DungeonConfig.Boss.BackLine, enemy.Brainrot.Species) then
			return #DungeonConfig.Roles + 2
		end
		local roles = DungeonRules.roleOf(enemy.Brainrot.Species)
		for index, role in DungeonConfig.Roles do
			if roles[role.Id] then
				return index
			end
		end
		return #DungeonConfig.Roles + 1
	end
	table.sort(list, function(a, b)
		local ra, rb = rank(a), rank(b)
		if ra ~= rb then
			return ra < rb
		end
		return a.Stats.Hp > b.Stats.Hp
	end)
	return list
end

-- Poder dos inimigos de uma sala (tela: "Poder da próxima sala")
function DungeonRules.roomPower(difficulty: number, room: number, seed: number): number
	local total = 0
	for _, enemy in DungeonRules.enemies(difficulty, room, seed) do
		total += BrainrotStats.powerOf(enemy.Stats)
	end
	return total
end

-- Bônus das cartas para o brainrot de uma posição (função "Tank" | "Fighter" | "Assassin")
-- 3º retorno: true = a posição perdeu a habilidade (Idade da pedra, 14/12/2026)
function DungeonRules.unitBonuses(cards: { [string]: number }, roleId: string): ({ [string]: number }, { any }, boolean)
	local entries = {}
	local noSkill = false
	local stoneAge = 1
	for _, card in DungeonConfig.Cards do
		local total = cards[card.Id]
		if card.Kind == "StoneAge" and total and total > 0 and (card.Target == "Team" or card.Target == roleId) then
			noSkill = true
			stoneAge *= 1 + total
		end
	end
	local mult, effects = DungeonRules.accumulateCards(cards, roleId, entries)
	-- Máquina de encolhimento: acúmulos das salas de antes entram no efeito
	for _, effect in effects do
		if effect.Type == "Shrink" then
			effect.Stacks = cards.ShrinkStacks or 0
		end
	end
	-- Idade da pedra: × (1 + Value) por cima do total de todas as cartas, as de antes e as de depois
	for stat in mult do
		mult[stat] *= stoneAge
	end
	return mult, effects, noSkill
end

function DungeonRules.accumulateCards(
	cards: { [string]: number },
	roleId: string,
	entries: { any }
): ({ [string]: number }, { any })
	for _, card in DungeonConfig.Cards do
		local total = cards[card.Id]
		if total and total > 0 and (card.Target == "Team" or card.Target == roleId) then
			if card.Kind == "Stat" or card.Kind == "Effect" then
				table.insert(entries, {
					Stat = if card.Kind == "Stat" then card.Stat else nil,
					Effect = if card.Kind == "Effect" then card.Effect else nil,
					Field = card.Field,
					Value = total,
					Extra = card.Extra,
				})
			end
		end
	end
	return accumulate(entries)
end

-- Máquina de encolhimento depois de uma luta (14/12/2026): os acúmulos do fim da luta (último evento "Shrink" de quem
-- tem a carta, chave `key`) e, se ele caiu de verdade (evento "Death"; levantar na luta não conta), perde todos
-- (14/12/2026, pedido do usuário; era metade)
function DungeonRules.shrinkAfterFight(cards: { [string]: number }, events: { any }, key: string?)
	if not key or (cards.AssassinShrink or 0) <= 0 then
		return
	end
	local stacks = cards.ShrinkStacks or 0
	for _, event in events do
		if event.U == key then
			if event.T == "Shrink" then
				stacks = event.Stacks or stacks
			elseif event.T == "Death" then
				stacks = 0
			end
		end
	end
	cards.ShrinkStacks = stacks
end

-- Cura por sala com as cartas
function DungeonRules.healPerRoom(cards: { [string]: number }): number
	return math.min(1, DungeonConfig.HealPerRoom + (cards.Heal or 0))
end

-- Raridade de uma carta com a sorte de vantagens (peso × (1 + sorte × LuckFactor))
local function rollRarity(rng: Random, luck: number): string
	-- Raridades "Exact" primeiro, da mais rara (fim da lista) para a mais comum: chance = peso / soma dos pesos ×
	-- (1 + sorte × LuckFactor); a Prismática primeiro para a Lendária com muita sorte nunca tomar a vez dela
	local list = DungeonConfig.CardRarities
	local base = 0
	for _, rarity in list do
		base += rarity.Weight
	end
	local exactRoll = rng:NextNumber()
	for index = #list, 1, -1 do
		local rarity = list[index]
		if rarity.Exact then
			local chance = rarity.Weight / base * (1 + luck * rarity.LuckFactor)
			if exactRoll < chance then
				return rarity.Id
			end
			exactRoll -= chance
		end
	end
	local total = 0
	local weights = {}
	for _, rarity in DungeonConfig.CardRarities do
		local weight = if rarity.Exact then 0 else rarity.Weight * (1 + luck * rarity.LuckFactor)
		weights[rarity.Id] = weight
		total += weight
	end
	local roll = rng:NextNumber() * total
	for _, rarity in DungeonConfig.CardRarities do
		roll -= weights[rarity.Id]
		if roll <= 0 then
			return rarity.Id
		end
	end
	return DungeonConfig.CardRarities[1].Id
end

export type OfferState = {
	Cards: { [string]: number },
	RoleAlive: { [string]: boolean }, -- função → o brainrot dessa posição está de pé
	Fallen: string?, -- id do brainrot caído que o Renascer traz de volta (o mais forte); nil = ninguém caído
}

local function available(card: any, rarity: string, state: OfferState): boolean
	if not card.Values[rarity] then
		return false
	end
	if card.Kind == "Revive" then
		-- com alguém caído o Renascer vem pelo ReviveChance; sem ninguém, a Segunda chance é uma Rara qualquer, até
		-- SecondChanceMax guardadas (11/12/2026)
		return state.Fallen == nil and (state.Cards.Guardian or 0) < DungeonConfig.SecondChanceMax
	end
	if card.Target ~= "Team" and card.Target ~= "Run" and not state.RoleAlive[card.Target] then
		return false -- carta da posição de quem caiu (ou da posição vazia)
	end
	if card.Cap and (state.Cards[card.Id] or 0) >= card.Cap - 1e-6 then
		return false
	end
	-- Somada com outra carta (Golpe largo + Raio em cadeia): os duas juntas no teto = esta não sai mais
	if card.CombinedWith then
		local cap = DungeonConfig.EffectCaps[card.Effect] or card.Cap or math.huge
		if (state.Cards[card.Id] or 0) + (state.Cards[card.CombinedWith] or 0) >= cap - 1e-6 then
			return false
		end
	end
	if card.HideFrom and DungeonConfig.HealPerRoom + (state.Cards[card.Id] or 0) >= card.HideFrom - 1e-6 then
		return false
	end
	return true
end

-- As 3 cartas depois de um chefe: raridade de cada uma pela sorte, sem carta repetida; com alguém caído, a carta da
-- ReviveRarity (Rara desde 11/12/2026) tem ReviveChance de ser o Renascer (10/12/2026, pedido do usuário: sem ninguém caído não há esse peso)
function DungeonRules.rollOffer(rng: Random, state: OfferState): { any }
	local luck = state.Cards.Luck or 0
	local offer = {}
	local used: { [string]: boolean } = {}
	for _ = 1, DungeonConfig.cardCount(state.Cards) do
		for _ = 1, 25 do
			local rarity = rollRarity(rng, luck)
			if
				rarity == DungeonConfig.ReviveRarity
				and state.Fallen
				and not used.Revive
				and rng:NextNumber() < DungeonConfig.ReviveChance
			then
				used.Revive = true
				table.insert(offer, { Id = "Revive", Rarity = rarity, Revive = state.Fallen })
				break
			end
			local options = {}
			for _, card in DungeonConfig.Cards do
				if not used[card.Id] and available(card, rarity, state) then
					table.insert(options, card)
				end
			end
			if #options > 0 then
				local card = options[rng:NextInteger(1, #options)]
				used[card.Id] = true
				table.insert(offer, { Id = card.Id, Rarity = rarity })
				break
			end
		end
	end
	return offer
end

-- Quanto uma carta soma ao ser pega: o da raridade; com Again e já pega antes, Again (Idade da pedra: +70% na 1ª e
-- +30% em cada uma depois, 14/12/2026, pedido do usuário)
function DungeonRules.cardValue(card: any, rarity: string, cards: { [string]: number }): number
	if card.Again and (cards[card.Id] or 0) > 0 then
		return card.Again
	end
	return card.Values[rarity] or 0
end

local function percent(value: number): string
	local scaled = value * 100
	local rounded = math.floor(scaled + 0.5)
	if math.abs(scaled - rounded) > 0.05 then
		return string.format("%.1f%%", scaled)
	end
	return `{rounded}%`
end

-- Textos de uma carta oferecida. names = id do brainrot → nome (Renascer mostra quem volta)
function DungeonRules.describe(
	entry: { Id: string, Rarity: string, Revive: string? },
	cards: { [string]: number },
	names: { [string]: string }?
): {
	Name: string,
	Emoji: string,
	Text: string,
	Note: string?,
	Footnote: string?, -- letra pequena embaixo do Text
	From: string?,
	To: string?,
	Target: string,
	Details: any?, -- texto em partes (Intro, Title, Good, Bad), no lugar do Text na carta
}
	local card = DungeonConfig.card(entry.Id)
	if not card then
		return { Name = entry.Id, Emoji = "❔", Text = "", Target = "Run" }
	end
	local value = DungeonRules.cardValue(card, entry.Rarity, cards)
	local current = cards[card.Id] or 0
	local result = {
		Name = card.Name,
		Emoji = card.Emoji,
		Text = card.Text,
		Target = card.Target,
		Note = card.Note,
		Footnote = card.Footnote,
		Details = card.Details,
	}
	if card.Kind == "Revive" then
		if entry.Revive then
			local name = names and names[entry.Revive] or "um aliado"
			result.Text = `{name} volta com {percent(DungeonConfig.RevivePercent)} da Vida`
		else
			result.Name = "Chupa-cabra"
			result.Text = "Chupa-cabras"
			result.Note = `O próximo que cair levanta com {percent(DungeonConfig.RevivePercent)} da Vida`
			local charges = cards.Guardian or 0
			result.From, result.To = tostring(charges), tostring(charges + 1)
		end
		return result
	end
	if card.Flag then
		return result -- carta sem número (Antídoto): só o texto
	end
	if card.Kind == "FullHeal" then
		result.Text = `Cura {percent(value)} da Vida de quem está de pé`
		return result
	end
	if card.Kind == "Cards" then
		local now = DungeonConfig.cardCount(cards)
		result.From, result.To = tostring(now), tostring(now + value)
		return result
	end
	if card.Kind == "Heal" then
		result.From = percent(DungeonConfig.HealPerRoom + current)
		result.To = percent(math.min(card.Cap or math.huge, DungeonConfig.HealPerRoom + current + value))
		return result
	end
	local after = current + value
	if card.Cap then
		after = math.min(card.Cap, after)
	end
	-- Count (Brasa viva; 11/12/2026): número inteiro, não porcentagem ("0 >> 1")
	if card.Count then
		result.From, result.To = tostring(current), tostring(after)
		return result
	end
	result.From, result.To = `+{percent(current)}`, `+{percent(after)}`
	return result
end

-- Linhas das bênçãos dos inimigos ("⚔️ Fúria +24% de Ataque")
function DungeonRules.blessingLines(room: number, seed: number): { string }
	local lines = {}
	for _, item in DungeonRules.blessings(room, seed) do
		local blessing = item.Blessing
		if blessing.Flat then
			table.insert(lines, `{blessing.Emoji} {blessing.Name}: {blessing.Text}`)
		else
			table.insert(lines, `{blessing.Emoji} {blessing.Name}: +{percent(item.Value)} {blessing.Text}`)
		end
	end
	return lines
end

---------------------------------------------------------------- prêmios (10/12/2026, pedido do usuário)

-- Qual Guardião é o da sala (sala 5 = 1º, 10 = 2º...)
function DungeonRules.guardianNumber(room: number): number
	return math.max(1, math.floor(room / DungeonConfig.Boss.Every))
end

-- O que o Guardião da sala põe no baú: { Diamonds, Coins }, fixo pela dificuldade e pela profundidade
function DungeonRules.chestLoot(difficulty: number, room: number): { Diamonds: number, Coins: number }
	local entry = DungeonConfig.Difficulties[difficulty] or DungeonConfig.Difficulties[1]
	local base = DungeonConfig.Chest.Base[entry.Id] or { Diamonds = 0, Coins = 0 }
	local steps = DungeonRules.guardianNumber(room) - 1
	local scale = DungeonConfig.Chest.Growth ^ steps
	local diamondGrowth = DungeonConfig.Chest.DiamondGrowth[entry.Id] or DungeonConfig.Chest.Growth
	return {
		Diamonds = math.floor(base.Diamonds * diamondGrowth ^ steps + 0.5),
		Coins = math.floor(base.Coins * scale + 0.5),
	}
end

-- Teto do baú na dificuldade ({ Diamonds, Coins }), ou nil = sem limite (10/12/2026)
function DungeonRules.chestCap(difficulty: number?): { Diamonds: number, Coins: number }?
	local entry = DungeonConfig.Difficulties[difficulty or 1] or DungeonConfig.Difficulties[1]
	return DungeonConfig.Chest.Cap[entry.Id]
end

-- Põe o prêmio do Guardião no baú respeitando o teto: devolve o baú novo e o que entrou de verdade
function DungeonRules.chestAdd(
	difficulty: number,
	chest: { Diamonds: number, Coins: number },
	loot: { Diamonds: number, Coins: number }
): ({ Diamonds: number, Coins: number }, { Diamonds: number, Coins: number })
	local cap = DungeonRules.chestCap(difficulty)
	local diamonds = chest.Diamonds + loot.Diamonds
	local coins = chest.Coins + loot.Coins
	if cap then
		diamonds = math.max(chest.Diamonds, math.min(diamonds, cap.Diamonds))
		coins = math.max(chest.Coins, math.min(coins, cap.Coins))
	end
	return { Diamonds = diamonds, Coins = coins }, { Diamonds = diamonds - chest.Diamonds, Coins = coins - chest.Coins }
end

-- Estilhaços que o Guardião da sala dá na hora
function DungeonRules.shardsFor(difficulty: number, room: number): number
	local entry = DungeonConfig.Difficulties[difficulty] or DungeonConfig.Difficulties[1]
	local after = DungeonConfig.Shards.After[entry.Id]
	if after and room > after.Room then
		return after.Shards -- passou da sala do teto: fixo
	end
	local base = DungeonConfig.Shards.Base[entry.Id] or 0
	local growth = DungeonConfig.Shards.GrowthBy[entry.Id] or DungeonConfig.Shards.Growth
	return math.max(1, math.floor(base * growth ^ (DungeonRules.guardianNumber(room) - 1) + 0.5))
end

-- Estilhaços que entram de verdade com o teto por descida da dificuldade (Shards.Cap; sem linha = sem limite)
-- room (opcional): acima de Shards.After.Room o teto não vale mais
function DungeonRules.shardsAdd(difficulty: number, earned: number, shards: number, room: number?): number
	local entry = DungeonConfig.Difficulties[difficulty] or DungeonConfig.Difficulties[1]
	local after = DungeonConfig.Shards.After[entry.Id]
	if after and room and room > after.Room then
		return shards
	end
	local cap = DungeonConfig.Shards.Cap[entry.Id]
	if not cap then
		return shards
	end
	return math.clamp(cap - earned, 0, shards)
end

-- Chaves agora. state = data.DungeonKeys { Count, At }: Count guardadas na hora At (s, hora do servidor); a cada
-- RefillSeconds desde At ganha PerRefill, até Max. Cheio = o relógio fica parado (At é empurrado para agora quando
-- gasta). Devolve (chaves, hora das próximas ou nil se está cheio)
function DungeonRules.keys(state: any, now: number): (number, number?)
	local config = DungeonConfig.Keys
	local count = if typeof(state) == "table" then tonumber(state.Count) or config.Max else config.Max
	local at = if typeof(state) == "table" then tonumber(state.At) or 0 else 0
	if count >= config.Max then
		return config.Max, nil
	end
	local refills = math.max(0, math.floor((now - at) / config.RefillSeconds))
	count = math.min(config.Max, count + refills * config.PerRefill)
	if count >= config.Max then
		return config.Max, nil
	end
	return count, at + (refills + 1) * config.RefillSeconds
end

-- Gasta uma chave: o estado novo, ou nil sem chave
function DungeonRules.spendKey(state: any, now: number): { Count: number, At: number }?
	local config = DungeonConfig.Keys
	local count, nextAt = DungeonRules.keys(state, now)
	if count < 1 then
		return nil
	end
	-- Estava cheio: o relógio começa agora; senão continua de onde estava (a próxima leva conta o tempo já passado)
	local at = if nextAt then nextAt - config.RefillSeconds else now
	return { Count = count - 1, At = at }
end

DungeonRules.percent = percent
DungeonRules.Stats = STATS

---------------------------------------------------------------- mochilas da luta (10/12/2026, pedido do usuário)

-- Linha da mochila: { Emoji, Name, Value ("+20%" ou ""), Text, Count? }; grupo do total: { Title, Lines = { texto } }
export type BagLine = { Emoji: string, Name: string, Value: string, Text: string, Count: number? }
export type BagGroup = { Title: string, Lines: { string } }
export type Bag = { List: { BagLine }, Totals: { BagGroup } }

local function targetTitle(target: string): string
	if target == "Team" then
		return "Time todo"
	elseif target == "Run" then
		return "Masmorra"
	end
	local index = DungeonConfig.roleIndex(target)
	local role = index and DungeonConfig.Roles[index]
	return if role then `{role.Emoji} {role.Name}` else target
end

-- Soma das entradas com o mesmo stat/efeito numa lista de textos ("+30% Ataque"), na ordem em que aparecem
local function sumLines(entries: { any }): { string }
	local order: { string } = {}
	local byKey: { [string]: any } = {}
	for _, entry in entries do
		local key = entry.Stat or `{entry.Effect}.{entry.Field}`
		local item = byKey[key]
		if not item then
			item = { Value = 0, Text = entry.Text, Flag = entry.Flag, Count = entry.Count }
			byKey[key] = item
			table.insert(order, key)
		end
		item.Value += entry.Value
	end
	local lines = {}
	for _, key in order do
		local item = byKey[key]
		table.insert(
			lines,
			if item.Flag
				then item.Text
				elseif item.Count then `{item.Value} {item.Text}`
				else `+{percent(item.Value)} {item.Text}`
		)
	end
	return lines
end

-- Mochila do jogador: as cartas pegas (soma de cada uma) e o total por posição (Time todo + a da posição)
function DungeonRules.cardBag(cards: { [string]: number }): Bag
	local list: { BagLine } = {}
	local run: { string } = {}
	for _, card in DungeonConfig.Cards do
		local total = cards[card.Id] or 0
		if card.Kind == "Revive" then
			local charges = cards.Guardian or 0
			if charges > 0 then
				table.insert(
					list,
					{ Emoji = card.Emoji, Name = "Chupa-cabra", Value = `x{charges}`, Text = "Masmorra" }
				)
				table.insert(run, `{charges}x Chupa-cabra`)
			end
		elseif total > 0 and card.Kind ~= "FullHeal" then
			local value = if card.Stacks
				then `x{cards[card.Stacks] or 0}`
				elseif card.Flag then ""
				elseif card.Count then `+{total}`
				else `+{percent(total)}`
			if card.Kind == "Heal" then
				value = percent(DungeonRules.healPerRoom(cards))
				table.insert(run, `{value} Cura por sala`)
			elseif card.Kind == "Luck" then
				table.insert(run, `{value} {card.Text}`)
			elseif card.Kind == "Cards" then
				value = `+{math.floor(total + 0.5)}`
				table.insert(run, `{DungeonConfig.cardCount(cards)} {card.Text}`)
			elseif card.Kind == "Picks" then
				table.insert(run, `{DungeonConfig.pickCount(cards)} cartas por escolha`)
			end
			table.insert(list, {
				Emoji = card.Emoji,
				Name = card.Name,
				Value = value,
				Text = if card.Note
					then `{card.Text} · {card.Note} · {targetTitle(card.Target)}`
					else `{card.Text} · {targetTitle(card.Target)}`,
			})
		end
	end
	-- 10/12/2026 (pedido do usuário): o que vale para o time todo fica só em "Geral"; cada posição mostra só as dela
	local totals: { BagGroup } = {}
	local groups = { { Id = "Team", Title = "🌐 Geral" } }
	for _, role in DungeonConfig.Roles do
		table.insert(groups, { Id = role.Id, Title = targetTitle(role.Id) })
	end
	for _, role in groups do
		local entries = {}
		for _, card in DungeonConfig.Cards do
			local total = cards[card.Id] or 0
			local mine = card.Target == role.Id
			if total > 0 and mine and (card.Kind == "Stat" or card.Kind == "Effect" or card.Kind == "StoneAge") then
				table.insert(entries, {
					Stat = if card.Kind == "Stat" then card.Stat else nil,
					Effect = card.Effect or card.Kind,
					Field = card.Field,
					Value = total,
					Text = if card.Note then `{card.Text} · {card.Note}` else card.Text,
					Flag = card.Flag,
					Count = card.Count,
				})
			end
		end
		if #entries > 0 then
			table.insert(totals, { Title = role.Title, Lines = sumLines(entries) })
		end
	end
	if #run > 0 then
		table.insert(totals, { Title = targetTitle("Run"), Lines = run })
	end
	return { List = list, Totals = totals }
end

-- Mochila dos inimigos: as bênçãos da sala (soma de cada uma) e o total que cada inimigo recebe
function DungeonRules.blessingBag(room: number, seed: number): Bag
	local list: { BagLine } = {}
	local entries = {}
	for _, item in DungeonRules.blessings(room, seed) do
		local blessing = item.Blessing
		table.insert(list, {
			Emoji = blessing.Emoji,
			Name = blessing.Name,
			Value = if blessing.Flat then "" else `+{percent(item.Value)}`,
			Text = blessing.Text,
			Count = item.Count,
		})
		table.insert(entries, {
			Stat = blessing.Stat,
			Effect = blessing.Effect or blessing.Id,
			Field = blessing.Field,
			Value = item.Value,
			Text = blessing.Text,
			Flag = blessing.Flat,
		})
	end
	local totals: { BagGroup } = {}
	if #entries > 0 then
		table.insert(totals, { Title = "Cada inimigo", Lines = sumLines(entries) })
	end
	return { List = list, Totals = totals }
end

return DungeonRules
]=]
SOURCES["src/shared/Events/ArenaBattleLayout.luau"] = [=[
--[[
	ArenaBattleLayout — os lugares do evento Arena no piso do Coliseu (iguais no servidor e no cliente; números em
	Config/ArenaBattleConfig). Tudo relativo ao centro do Coliseu, sem a altura do piso (Y = 0), menos a arquibancada.

		Layout.Sides                   → { "A", "B", "C", "D" } (a ordem do ArenaBattleConfig.Teams)
		Layout.team(side)              → a entrada do time no config (Name, Color, Angle)
		Layout.direction(side)         → do centro para a arquibancada dele
		Layout.right(side)             → a direita de quem está na arquibancada olhando para o centro
		Layout.formation(side, slot)   → onde o brainrot do slot fica antes da luta (1 = esquerda, 2 = meio, 3 = direita)
		Layout.Points                  → os 24 lugares de luta: 1–12 onde cada par se encontra, 13–24 as vagas do lado
		                                 25 em diante: as vagas em volta de cada lugar da formação, só para bater em quem luta
		                                 parado nele (Indo Ali; 16/12/2026)
		Layout.BasePoints              → 24
		Layout.guardPoints(side, slot) → índices em Points das vagas em volta do lugar da formação
		Layout.fightPoint(side, slot)  → índice em Points de onde o slot luta no começo
		Layout.opponent(side, slot)    → side, slot do alvo marcado no começo
		Layout.neighbor(side, offset)  → o time da direita (−1), da esquerda (+1) ou da frente (2)
		Layout.standCFrame(side)       → pivô do avatar em pé na arquibancada, olhando para o centro (com altura)
		Layout.cameraCFrame(side)      → câmera de quem luta (com altura)

	Pares do começo (cada time olhando para o centro): esquerda ↔ direita do time da esquerda (os dois se encontram na
	frente do portão entre as arquibancadas), meio ↔ meio do time da frente (no centro, os 4 do meio em losango).
	Vagas: uma do lado de cada um do par do portão (para o lado do centro) e 4 no centro (na direção dos portões), cada
	uma colada em 2 dos 4 do meio.
]]

local ArenaBattleConfig = require(script.Parent.Parent.Config.ArenaBattleConfig)

local config = ArenaBattleConfig

local Layout = {}

local sides: { string } = {}
local indexOf: { [string]: number } = {}
local teams: { [string]: { [string]: any } } = {}
for index, team in config.Teams do
	sides[index] = team.Side
	indexOf[team.Side] = index
	teams[team.Side] = team
end
Layout.Sides = sides

-- Direção de um ângulo de bússola (0 = norte = −Z, 90 = leste = +X)
local function compass(degrees: number): Vector3
	local angle = math.rad(degrees)
	return Vector3.new(math.sin(angle), 0, -math.cos(angle))
end

function Layout.team(side: string): { [string]: any }
	return teams[side]
end

function Layout.direction(side: string): Vector3
	return compass(teams[side].Angle)
end

-- Olhando para o centro (ângulo + 180), a direita fica 90° no sentido horário: ângulo − 90
function Layout.right(side: string): Vector3
	return compass(teams[side].Angle - 90)
end

-- O time da direita (offset −1: está no ângulo − 90), da esquerda (+1) ou da frente (2)
function Layout.neighbor(side: string, offset: number): string
	local count = #sides
	return sides[((indexOf[side] - 1 + offset) % count) + 1]
end

function Layout.formation(side: string, slot: number): Vector3
	return Layout.direction(side) * config.FormationRadius + Layout.right(side) * ((slot - 2) * config.FormationSpacing)
end

function Layout.opponent(side: string, slot: number): (string, number)
	if slot == 1 then
		return Layout.neighbor(side, 1), 3
	elseif slot == 3 then
		return Layout.neighbor(side, -1), 1
	end
	return Layout.neighbor(side, 2), 2
end

local function fightIndex(side: string, slot: number): number
	return (indexOf[side] - 1) * 3 + slot
end

function Layout.fightPoint(side: string, slot: number): number
	return fightIndex(side, slot)
end

-- Os 24 lugares
local points: { Vector3 } = {}
local cornerSpot = #sides * 3
for _, side in sides do
	-- Par do portão da direita: o 3 deste time com o 1 do time da direita
	local rightSide = Layout.neighbor(side, -1)
	local mine, theirs = Layout.formation(side, 3), Layout.formation(rightSide, 1)
	local middle = (mine + theirs) / 2
	local along = (theirs - mine).Unit
	local inward = -Vector3.new(middle.X, 0, middle.Z).Unit
	points[fightIndex(side, 3)] = middle - along * (config.CornerGap / 2)
	points[fightIndex(rightSide, 1)] = middle + along * (config.CornerGap / 2)
	points[cornerSpot + 1] = points[fightIndex(side, 3)] + inward * config.CornerSpotInward
	points[cornerSpot + 2] = points[fightIndex(rightSide, 1)] + inward * config.CornerSpotInward
	cornerSpot += 2
	-- Meio: perto do centro, do lado da arquibancada dele
	points[fightIndex(side, 2)] = Layout.direction(side) * config.CenterRadius
end
for _, degrees in { 0, 90, 180, 270 } do
	cornerSpot += 1
	points[cornerSpot] = compass(degrees) * config.CenterSpotRadius
end
-- Lista em ordem (as chaves foram preenchidas fora de ordem; assim a ordem de percorrer é sempre a mesma)
local ordered: { Vector3 } = {}
for index = 1, cornerSpot do
	ordered[index] = points[index]
end
Layout.BasePoints = cornerSpot
-- Vagas em volta de cada lugar da formação, viradas para o centro
local guards: { [string]: { number } } = {}
for _, side in sides do
	for slot = 1, 3 do
		local spot = Layout.formation(side, slot)
		local inward = -Vector3.new(spot.X, 0, spot.Z).Unit
		local list = {}
		for _, degrees in config.GuardSpots.Angles do
			local angle = math.rad(degrees)
			local cos, sin = math.cos(angle), math.sin(angle)
			local way = Vector3.new(inward.X * cos - inward.Z * sin, 0, inward.X * sin + inward.Z * cos)
			table.insert(ordered, spot + way * config.GuardSpots.Radius)
			table.insert(list, #ordered)
		end
		guards[side .. slot] = list
	end
end
Layout.Points = ordered

function Layout.guardPoints(side: string, slot: number): { number }
	return guards[side .. slot] or {}
end

function Layout.standCFrame(side: string): CFrame
	local stand = config.Stand
	local position = Layout.direction(side) * stand.Radius + Vector3.new(0, stand.FeetY + 3, 0)
	return CFrame.lookAt(position, Vector3.new(0, position.Y, 0))
end

function Layout.cameraCFrame(side: string): CFrame
	local camera = config.Camera
	local direction = Layout.direction(side)
	local eye = direction * camera.Distance + Vector3.new(0, camera.Height, 0)
	local focus = direction * camera.LookRadius + Vector3.new(0, camera.LookHeight, 0)
	return CFrame.lookAt(eye, focus)
end

return Layout
]=]
SOURCES["src/shared/Skills/SkillRules.luau"] = [=[
--[[
	SkillRules — regras da árvore de skills, iguais no servidor (que decide) e no cliente (que mostra).

		SkillRules.rank(skills, id)           → quantos níveis comprou (0 = nenhum)
		SkillRules.owned(skills, id)          → comprou pelo menos um?
		SkillRules.maxRank(id)                → quantos níveis a skill tem
		SkillRules.nextCost(skills, id)       → preço do próximo nível (nil = já está no máximo)
		SkillRules.valueAt(id, rank)          → valor somado até esse nível
		SkillRules.describe(id, rank)         → a Description com o "{v}" do valor somado até esse nível
		SkillRules.available(skills, id)      → (pode comprar mais um nível?, motivo?) — não olha os diamantes
		SkillRules.totals(skills)             → soma dos efeitos de tudo que comprou (tabela abaixo)

	skills = data.Skills (id da skill → nível comprado; antes de 06/11/2026 era id → true, ver Migrations[7]).
	Efeitos (SkillConfig, Effect.Type):
	  BackpackBonus      +tralhas na mochila
	  VaultCapPercent    +% no limite do Cofre          CoinBonus          +% de moedas (soma no multiplicador)
	  JunkSlowReduction  −% da lentidão das tralhas     SpeedBonus         +% de velocidade (também no Coliseu)
	  EggSlowReduction   −% da lentidão do ovo do campo (uma % DA lentidão, não pontos)
	  JumpBonus          +% de pulo                     Teleport           libera um teleporte ("Eggs")
	  BrainrotHp/Atk/Spd +% no stat dos seus brainrots na luta (BrainrotAll = os três)
	  DiamondRate        +% de diamantes por minuto na vitrine
	  MaxHealthBonus     +Vida máxima do jogador (começa com GameConfig.PlayerMaxHealth = 100)
	  BrainrotShield     escudo de X da Vida no começo da luta  BrainrotCrit     +chance de crítico
	  BrainrotLifesteal  cura X do dano causado                 BrainrotArmor    −X do dano recebido
	  JunkFlatCoins      +moedas em toda tralha         JunkValuePercent +% no valor de toda tralha
	  BrainrotXp         +% de XP (Aura) dos brainrots  BrainrotRush     +Velocidade no 1º turno da luta
	  BrainrotDodge      +chance de esquiva                     BrainrotThorns   +X do dano recebido volta (espinhos)
]]

local Shared = script.Parent.Parent
local SkillConfig = require(Shared.Config.SkillConfig)

export type Totals = {
	BackpackBonus: number,
	VaultCapPercent: number,
	CoinBonus: number,
	JunkSlowReduction: number,
	EggSlowReduction: number,
	SpeedBonus: number,
	JumpBonus: number,
	Teleports: { [string]: boolean },
	BrainrotHp: number,
	BrainrotAtk: number,
	BrainrotSpd: number,
	DiamondRate: number,
	MaxHealthBonus: number,
	BrainrotShield: number,
	BrainrotCrit: number,
	BrainrotLifesteal: number,
	BrainrotArmor: number,
	BrainrotDodge: number,
	BrainrotThorns: number,
	JunkFlatCoins: number,
	JunkValuePercent: number,
	BrainrotXp: number,
	BrainrotRush: number,
	InventoryBonus: number,
}

local SkillRules = {}

function SkillRules.maxRank(id: string): number
	local node = SkillConfig.get(id)
	return if node then #node.Ranks else 0
end

function SkillRules.rank(skills: { [string]: any }?, id: string): number
	local value = skills and skills[id]
	if typeof(value) == "number" then
		return math.clamp(math.floor(value), 0, SkillRules.maxRank(id))
	end
	return 0
end

function SkillRules.owned(skills: { [string]: any }?, id: string): boolean
	return SkillRules.rank(skills, id) > 0
end

function SkillRules.nextCost(skills: { [string]: any }?, id: string): number?
	local node = SkillConfig.get(id)
	local nextRank = node and node.Ranks[SkillRules.rank(skills, id) + 1]
	return nextRank and nextRank[1]
end

function SkillRules.valueAt(id: string, rank: number): number
	local node = SkillConfig.get(id)
	local total = 0
	for index = 1, math.min(rank, if node then #node.Ranks else 0) do
		local entry = (node :: SkillConfig.Node).Ranks[index]
		if entry[3] == nil then -- nível com outro efeito (3º campo) não entra no "{v}"
			total += entry[2] or 0
		end
	end
	return total
end

local function formatValue(node: SkillConfig.Node, value: number): string
	if node.Unit == "Percent" then
		local percent = math.floor(value * 1000 + 0.5) / 10
		return `+{if percent % 1 == 0 then string.format("%d", percent) else tostring(percent)}%`
	end
	if node.Unit == "Reduction" then
		local percent = math.floor(value * 1000 + 0.5) / 10
		return `{if percent % 1 == 0 then string.format("%d", percent) else tostring(percent)}%`
	end
	if node.Unit == "Number" then
		-- NoPlus (16/11/2026, pedido do usuário): sem o "+" na frente (ex.: Tralha valiosa)
		return `{if (node :: any).NoPlus then "" else "+"}{if value % 1 == 0
			then string.format("%d", value)
			else tostring(value)}`
	end
	return ""
end

function SkillRules.describe(id: string, rank: number): string
	local node = SkillConfig.get(id)
	if not node then
		return ""
	end
	-- Troca por função: no texto de troca do gsub o "%" é especial (e "+40%" tem um)
	local value = formatValue(node, SkillRules.valueAt(id, rank))
	local text = node.Description:gsub("{v}", function()
		return value
	end)
	-- Frases a mais dos níveis já alcançados (RankText)
	for level = 1, rank do
		local extra = node.RankText and node.RankText[level]
		if extra then
			text ..= " " .. extra
		end
	end
	return text
end

function SkillRules.available(skills: { [string]: any }?, id: string): (boolean, string?)
	local node = SkillConfig.get(id)
	if not node then
		return false, "Essa skill não existe."
	end
	if SkillRules.rank(skills, id) >= #node.Ranks then
		return false, if #node.Ranks > 1 then "Essa skill já está no máximo." else "Você já tem essa skill."
	end
	return true -- desde 06/11/2026 todas as skills ficam liberadas desde o começo
end

function SkillRules.totals(skills: { [string]: any }?): Totals
	local totals: Totals = {
		BackpackBonus = 0,
		VaultCapPercent = 0,
		CoinBonus = 0,
		JunkSlowReduction = 0,
		EggSlowReduction = 0,
		SpeedBonus = 0,
		JumpBonus = 0,
		Teleports = {},
		BrainrotHp = 0,
		BrainrotAtk = 0,
		BrainrotSpd = 0,
		DiamondRate = 0,
		MaxHealthBonus = 0,
		BrainrotShield = 0,
		BrainrotCrit = 0,
		BrainrotLifesteal = 0,
		BrainrotArmor = 0,
		BrainrotDodge = 0,
		BrainrotThorns = 0,
		JunkFlatCoins = 0,
		JunkValuePercent = 0,
		BrainrotXp = 0,
		BrainrotRush = 0,
		InventoryBonus = 0,
	}
	for id in skills or {} do
		local node = SkillConfig.get(id)
		local rank = SkillRules.rank(skills, id)
		local effect = node and node.Effect
		if effect and rank > 0 then
			if effect.Type == "Teleport" then
				totals.Teleports[effect.Value] = true
			end
			-- Soma nível a nível: um nível pode ter outro tipo (3º campo do Ranks)
			for index = 1, rank do
				local entry = (node :: SkillConfig.Node).Ranks[index]
				local kind = entry[3] or effect.Type
				local value = entry[2] or 0
				if kind == "BrainrotAll" then
					totals.BrainrotHp += value
					totals.BrainrotAtk += value
					totals.BrainrotSpd += value
				elseif kind ~= "Teleport" and (totals :: any)[kind] ~= nil then
					(totals :: any)[kind] += value
				end
			end
		end
	end
	return totals
end

-- Espaço de brainrots: o salvo (data.InventoryCapacity) + a skill "Inventário maior" (18/11/2026)
function SkillRules.inventoryCapacity(base: number, skills: { [string]: any }?): number
	return base + SkillRules.totals(skills).InventoryBonus
end

return SkillRules
]=]
SOURCES["src/shared/Types.luau"] = [=[
--[[
	Types — formato dos dados do jogo (só tipos, para documentar e ajudar o autocomplete).
]]

export type Talents = {
	Hp: number,
	Atk: number,
	Spd: number,
}

export type BrainrotData = {
	Id: string, -- identificador único deste brainrot (ex.: "b12")
	Species: string, -- id da espécie (ver Config/SpeciesConfig)
	Level: number,
	Aura: number, -- XP juntado; só vira nível quando o jogador aperta "subir" na mochila (paga moedas)
	Talents: Talents, -- talento ATUAL de cada stat, em % (soma isso à base do stat)
	TalentMax: Talents, -- até onde o talento de cada stat pode chegar treinando (20 a 100, sorteado ao chocar)
	Stars: number, -- 0 a 3 (fusão de estrelas)
	Passive: string, -- espécie de onde vem a passiva (começa a própria; muda na fusão)
	Locked: boolean, -- travado = não pode ser vendido nem usado em fusão
	Slot: number, -- lugar da vitrine do terreno (0 = guardado no inventário)
	HatchedAt: number, -- os.time() de quando chocou
	Diamonds: number, -- diamantes que ainda tem para gerar na vitrine (gasta até 0)
	DiamondMax: number, -- quantos veio (sorteado ao chocar; não muda; o máximo com as estrelas = Diamonds.max)
	Gold: number, -- moedas por segundo exposto na vitrine (sorteado ao chocar; nunca acaba; Shared/Brainrot/Gold)
	GoldVersion: number?, -- 2 = já no ouro dobrado de 23/11/2026 (Gold.upgrade)
	Artifact: string?, -- id do artefato equipado no 1º lugar (ArtifactConfig)
	Artifact2: string?, -- id do artefato do 2º lugar (14/11/2026)
	Mutation: string?, -- mutação (Config/MutationConfig: "Golden" = Dourado; sem = normal), 19/11/2026
	Size: number?, -- % a mais de tamanho, 0 a 400 (Config/SizeConfig; vem dos ovos do campo e de evento; sem = 0)
	OriginalOwner: string?, -- nome de quem abriu o ovo (20/11/2026; Correio troca de dono, este fica)
	OriginalOwnerId: number?,
}

export type ArenaData = {
	Season: string,
	Trophies: number,
	MaxTrophies: number,
	Floor: number,
	Division: number,
	Wins: number,
	Losses: number,
	Streak: number,
	Fights: number,
	DayKey: number,
	DayDefLoss: number,
	DayDefWin: number,
	DayFoes: { [string]: number },
	Recent: { number },
	Log: { { N: string, W: boolean, D: number, At: number } },
	Titles: { string },
	BoostUntil: number,
	Best: { Season: string, Max: number },
	ResetVersion: number,
	LadderEpoch: number?,
}

export type PlayerData = {
	DataVersion: number,
	Coins: number,
	Diamonds: number, -- moeda nova (05/11/2026): gerada pelos brainrots expostos na vitrine
	DevCombat: { Dodge: number, Thorns: number, Bubble: boolean? }, -- esquiva/espinhos extras do painel DEV (07/11/2026); Bubble = Bolha em todos (26/11/2026)
	Wins: number,
	TowerMaxFloor: number, -- maior andar da Torre vencido (0 = nenhum)
	TowerResumeFloor: number, -- sem uso desde 13/11/2026
	TowerStages: number, -- dificuldades da Torre completas (TowerConfig.Stages)
	Rebirths: number, -- rebirths feitos (Config/RebirthConfig; temporário, 15/11/2026)
	RebirthRollback: { From: number?, To: number?, Diamonds: number? }, -- aviso da volta única ao rebirth 10 (16/12/2026)
	TowerBoss: { Period: number, Cleared: number }, -- Chefão da Torre: rodízio e maior dificuldade vencida
	Abyss: { -- Abismo (05/12/2026; AbyssService)
		Record: number,
		Week: number,
		WeekBest: number,
		WeekBestAt: number,
		LastFloor: number,
		Pending: { [string]: number },
		TitleUntil: number,
	},
	Dungeon: { Formation: { string }, Difficulty: number, Best: { [string]: number } }, -- Portal da Masmorra (09/12/2026)
	DungeonKeys: { Count: number, At: number }, -- chaves do baú da masmorra (10/12/2026)
	DungeonShards: number, -- estilhaços verdes, moeda da loja do portal (10/12/2026)
	VaultBonus: number, -- limite do Cofre a mais, para sempre (Chefão da Torre)
	Settings: { [string]: number }, -- Configurações do jogador (SettingsConfig.Options: id → valor de 0 a 1)
	ShopPurchases: { Rotation: number, Bought: { [string]: number } }, -- Máquina de Vendas: compras da rodada atual
	Cosmetics: { [string]: boolean }, -- Loja de Cosméticos (16/12/2026): trilhas e auras compradas
	CosmeticTrail: string, -- trilha equipada ("" = nenhuma)
	CosmeticAura: string, -- aura equipada ("" = nenhuma)
	CosmeticBorder: string, -- borda da foto do terreno ("" = aro amarelo)
	HouseCosmetics: { [string]: number }, -- decorações da casa (22/12/2026, escondido): id → quantas tem
	HouseStyle: { [string]: string }, -- parte da casa/terreno → decoração em uso
	CratePurchases: { Rotation: number, Bought: { [string]: number } }, -- Loja de Caixas: compras da rodada atual
	Brainrots: { [string]: BrainrotData },
	NextBrainrotId: number, -- contador para os ids únicos
	InventoryCapacity: number,
	Index: { [string]: number }, -- espécies já descobertas → os.time() da primeira vez
	IndexClaimed: { [string]: boolean }, -- prêmios do Index já pegos (raridade → true; Shared/Config/IndexConfig)
	Eggs: { [string]: number }, -- ovos guardados na mochila: id do ovo → quantos
	EggSizes: { [string]: { number } }, -- tamanho de cada ovo guardado que tem tamanho (ovos do campo): id → lista
	Depot: { [string]: number }, -- Depósito: ovos guardados (Config/DepotConfig); voltam para a mochila pelo botão
	DepotSizes: { [string]: { number } },
	DepotBrainrots: { [string]: BrainrotData }, -- brainrots do Depósito (mochila cheia; voltam quando houver espaço)
	DepotItems: { [string]: number }?, -- itens do Depósito (21/11/2026)
	DepotFlushed: boolean?, -- Depósito já esvaziado na mochila ao entrar (04/12/2026, uma vez só)
	TradeUnlocked: boolean, -- pode comprar no Correio e doar/receber ovos
	MarketListings: { [string]: any }, -- anúncios meus no Correio (MarketService): id → registro com o que foi anunciado
	MarketPending: { [string]: any }, -- compras no meio do caminho: id do anúncio → { Price, At }
	MarketHistory: { any }, -- últimas vendas e compras no Correio (para a aba "Meus anúncios")
	Items: { [string]: number }, -- itens da Máquina de Vendas guardados (id → quantos)
	Fish: { [string]: number }, -- peixes pescados para vender ao peixeiro (id → quantos; Config/FishConfig, 25/11/2026)
	FishLog: { [string]: number },
	FishSizes: { [string]: { number } }, -- tamanho de cada peixe guardado (id → lista; FishConfig.Size, 25/11/2026)
	FishBest: { [string]: number }, -- maior tamanho já pescado de cada peixe (Index; o rebirth não zera)
	ChestLog: { [string]: number }, -- baús abertos na vida (id → quantos; aba Baús do Index, 02/12/2026)
	NextEggStacks: { [string]: number }, -- itens do próximo ovo usados (id → quantos; Server/Data/ItemStacks)
	FishingBaits: { [string]: number }, -- iscas usadas do jeito antigo (voltam para os Items ao entrar; BaitService)
	FishWheel: { Spins: number, CycleAt: number, Online: number }, -- Roleta da Lapa (09/12/2026)
	FishShopMet: boolean, -- já falou com o Anafaldo (09/12/2026)
	ActiveBaits: { [string]: boolean }, -- iscas da pesca ativas (09/12/2026; BaitService) -- quantos de cada peixe já pescou na vida (o "NOVO!" do cartão da pesca)
	NextEggTalentBoosts: { [string]: number }, -- id do item (Tônico/Elixir) → fração; somam, um de cada (14/11/2026)
	NextEggTalentBoost: number, -- Tônico/Elixir do Talento: fração do teto somada ao talento do próximo ovo (13/11/2026)
	Vault: number, -- moedas esperando no Cofre do terreno
	Team: { string }, -- ids dos brainrots que seguem o jogador (até BrainrotConfig.TeamSize)
	UnlockedSlots: number, -- lugares liberados na vitrine do terreno
	GymBrainrots: { [string]: string }, -- academia do terreno: máquina (GymConfig) → id do brainrot que treina nela
	MineCarts: { [string]: string }, -- mina: carrinho ("1".."3", MineConfig) → id do brainrot dentro dele
	MineExpedition: { [string]: any }, -- expedição da mina (MineService): {} = nenhuma
	MineFragments: { [string]: number }, -- fragmentos de mapa da mina: raridade → quantos (MineConfig.FragmentsToUnlock)
	MineDepth: number, -- profundidade da última expedição da mina
	HouseLevel: number, -- nível da casa do terreno (HouseConfig; 1 a 10) = nível das 3 máquinas da academia
	BattleSpeed: { [string]: boolean }?, -- 2x salvo por modo de luta (17/12/2026)
	PatchSeen: number, -- último patch das notas de atualização já aberto (05/12/2026; bolinha até abrir o mais novo)
	PlotName: string, -- nome do terreno escolhido pelo dono ("" = "Terreno de <nick>"; HouseService)
	PlotLikes: number, -- likes que o terreno recebeu (PlotLikeService)
	LikedPlots: { [string]: boolean }, -- UserId (texto) dos donos que este jogador já apreciou
	SlotLevels: { [string]: number }, -- nível de cada lugar da vitrine ("3" → 2); sem entrada = nível 1
	ShowcaseLevel: number, -- nível da antiga Vitrine de Aura (sem uso desde 05/11/2026)
	LastOnlineAt: number, -- os.time() da última vez online (saída, ou a marca de minuto do OfflineService)
	OfflineRate: number, -- Moedas/s (com o multiplicador) na saída: base do ganho de quando estava fora
	Restored: { [string]: boolean },
	GiftsOut: { [string]: { Egg: string, Size: number, To: number, At: number, Delivered: boolean? } }, -- doações de ovo no meio do caminho -- backups já devolvidos (DataConfig.Restores)
	OfflineDiamondRates: { [string]: number }, -- id do exposto → 💎/s na saída (diamantes de quando estava fora)
	OfflinePending: { Coins: number?, Diamonds: number?, Seconds: number?, Capped: boolean? }, -- esperando o "Coletar" do popup
	Upgrades: { [string]: number }, -- melhoria (ver UpgradeConfig) → nível (1 = de graça)
	Skills: { [string]: number }, -- skills compradas (SkillConfig): id → nível (desde 06/11/2026)
	RedeemedCodes: { [string]: number }, -- código → os.time() do resgate
	EventStats: { Events: number, CosmicEggs: number, Steals: number, Kos: number },
	Arena: ArenaData,
	ArenaRanked: ArenaData, -- Arena Ranqueada de 4 times (16/11/2026)
	Tutorial: { [string]: any }, -- tutorial (Shared/Brainrot/Tutorial): marcas dos passos, ReachedStep (nome do passo mais longe; Reached = número antigo), Skipped (DEV)
	-- Missões depois do tutorial (21/11/2026; Shared/Missions/MissionRules): prêmios pegos, ponto de partida do contador
	-- da missão BaseId e a missão que já ficou feita (Ready)
	Missions: { Claimed: { [string]: boolean }, BaseId: string, Base: number, Ready: string },
	MissionsClosed: boolean, -- painel de missões fechado pelo jogador (22/12/2026)
	Statistics: {
		JoinCount: number,
		FirstJoinAt: number,
		LastJoinAt: number,
		PlayTime: number,
		EggsOpened: number,
		Fusions: number,
		JunkSold: number,
		TowerWins: number,
		ShopBuys: number, -- compras na Máquina de Vendas (21/11/2026, missões)
		CratesOpened: number, -- caixas abertas (Loja de Caixas)
		Expeditions: number, -- expedições da mina começadas
	},
}

return {}
]=]
SOURCES["tools/json"] = [=[
--[[
	json — JSON em Luau puro (o site não tem o serde do Lune). encode(valor) → texto; decode(texto) → valor.
	Tabela com 1..n sem buracos vira lista; o resto vira objeto (chaves em texto).
]]

local Json = {}

local ESCAPES =
	{ ['"'] = '\\"', ["\\"] = "\\\\", ["\b"] = "\\b", ["\f"] = "\\f", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }

local function encodeString(text: string): string
	return '"'
		.. text:gsub('[%c"\\]', function(char)
			return ESCAPES[char] or string.format("\\u%04x", string.byte(char))
		end)
		.. '"'
end

local function isList(value: { [any]: any }): boolean
	local count = 0
	for key in value do
		if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then
			return false
		end
		count += 1
	end
	return count == #value
end

local function encode(value: any, out: { string })
	local kind = type(value)
	if value == nil then
		table.insert(out, "null")
	elseif kind == "boolean" then
		table.insert(out, if value then "true" else "false")
	elseif kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			table.insert(out, "null")
		elseif value % 1 == 0 and math.abs(value) < 2 ^ 53 then
			table.insert(out, string.format("%d", value))
		else
			table.insert(out, string.format("%.14g", value))
		end
	elseif kind == "string" then
		table.insert(out, encodeString(value))
	elseif kind == "table" then
		if next(value) ~= nil and isList(value) then
			table.insert(out, "[")
			for index, item in ipairs(value) do
				if index > 1 then
					table.insert(out, ",")
				end
				encode(item, out)
			end
			table.insert(out, "]")
		else
			table.insert(out, "{")
			local first = true
			local keys = {}
			for key in value do
				if type(key) == "string" or type(key) == "number" then
					table.insert(keys, key)
				end
			end
			table.sort(keys, function(a, b)
				return tostring(a) < tostring(b)
			end)
			for _, key in keys do
				local item = value[key]
				if type(item) ~= "function" then
					if not first then
						table.insert(out, ",")
					end
					first = false
					table.insert(out, encodeString(tostring(key)))
					table.insert(out, ":")
					encode(item, out)
				end
			end
			table.insert(out, "}")
		end
	else
		table.insert(out, "null")
	end
end

function Json.encode(value: any): string
	local out = {}
	encode(value, out)
	return table.concat(out)
end

function Json.decode(text: string): any
	local index = 1
	local function skip()
		index = string.find(text, "[^ \t\r\n]", index) or #text + 1
	end
	local parseValue
	local function parseString(): string
		index += 1 -- abre aspas
		local parts = {}
		while true do
			local char = string.sub(text, index, index)
			if char == "" then
				error("JSON: texto sem fim")
			elseif char == '"' then
				index += 1
				break
			elseif char == "\\" then
				local nextChar = string.sub(text, index + 1, index + 1)
				local map =
					{ b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }
				if nextChar == "u" then
					local code = tonumber(string.sub(text, index + 2, index + 5), 16) or 63
					table.insert(parts, utf8.char(code))
					index += 6
				else
					table.insert(parts, map[nextChar] or nextChar)
					index += 2
				end
			else
				local stop = string.find(text, '["\\]', index) or #text + 1
				table.insert(parts, string.sub(text, index, stop - 1))
				index = stop
			end
		end
		return table.concat(parts)
	end
	function parseValue(): any
		skip()
		local char = string.sub(text, index, index)
		if char == "{" then
			index += 1
			local result = {}
			skip()
			if string.sub(text, index, index) == "}" then
				index += 1
				return result
			end
			while true do
				skip()
				local key = parseString()
				skip()
				index += 1 -- dois-pontos
				result[key] = parseValue()
				skip()
				local sep = string.sub(text, index, index)
				index += 1
				if sep == "}" then
					return result
				end
			end
		elseif char == "[" then
			index += 1
			local result = {}
			skip()
			if string.sub(text, index, index) == "]" then
				index += 1
				return result
			end
			while true do
				table.insert(result, parseValue())
				skip()
				local sep = string.sub(text, index, index)
				index += 1
				if sep == "]" then
					return result
				end
			end
		elseif char == '"' then
			return parseString()
		elseif string.sub(text, index, index + 3) == "true" then
			index += 4
			return true
		elseif string.sub(text, index, index + 4) == "false" then
			index += 5
			return false
		elseif string.sub(text, index, index + 3) == "null" then
			index += 4
			return nil
		end
		local number = string.match(text, "^-?%d+%.?%d*[eE]?[-+]?%d*", index)
		if not number or number == "" then
			error(`JSON inválido perto de {index}`)
		end
		index += #number
		return tonumber(number)
	end
	return parseValue()
end

return Json
]=]
SOURCES["tools/polyfill"] = [=[
--[[
	polyfill — o pouco do Roblox que o motor de luta e as configs usam, em Luau puro (para o site; no Lune vale o
	@lune/roblox). Vector3 (contas, Magnitude, Unit), CFrame.lookAt (só guarda a posição e a direção), Color3 (fromRGB,
	fromHSV, R/G/B, ToHex), Enum (qualquer Enum.X.Y vira um texto). Faltou algo: o erro diz o nome; pôr aqui.
]]

local Vector3 = {}
local V = {}

local function vec(x: number, y: number, z: number)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end

V.__index = function(self, key)
	if key == "Magnitude" then
		return math.sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z)
	elseif key == "Unit" then
		local m = math.sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z)
		if m == 0 then
			return vec(0, 0, 0)
		end
		return vec(self.X / m, self.Y / m, self.Z / m)
	end
	return rawget(V, key)
end
function V.__add(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
function V.__sub(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
function V.__mul(a, b)
	if type(a) == "number" then
		return vec(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return vec(a.X * b, a.Y * b, a.Z * b)
	end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
function V.__div(a, b)
	if type(b) == "number" then
		return vec(a.X / b, a.Y / b, a.Z / b)
	end
	return vec(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
function V.__unm(a)
	return vec(-a.X, -a.Y, -a.Z)
end
function V.__eq(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
function V.__tostring(a)
	return `{a.X}, {a.Y}, {a.Z}`
end
function V.Dot(a, b)
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end
function V.Cross(a, b)
	return vec(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
end
function V.Lerp(a, b, t)
	return a + (b - a) * t
end
function V.FuzzyEq(a, b, epsilon)
	return (a - b).Magnitude <= (epsilon or 1e-5)
end

function Vector3.new(x: number?, y: number?, z: number?)
	return vec(x or 0, y or 0, z or 0)
end
Vector3.zero = vec(0, 0, 0)
Vector3.one = vec(1, 1, 1)
Vector3.xAxis = vec(1, 0, 0)
Vector3.yAxis = vec(0, 1, 0)
Vector3.zAxis = vec(0, 0, 1)

-- CFrame: só o que a Arena usa (a posição de quem assiste); sem rotação de verdade
local CFrame = {}
local C = {}
C.__index = C
function CFrame.new(x: any, y: number?, z: number?)
	local position = if type(x) == "table" then x else vec(x or 0, y or 0, z or 0)
	return setmetatable({ Position = position, LookVector = vec(0, 0, -1) }, C)
end
function CFrame.lookAt(at: any, target: any)
	return setmetatable({ Position = at, LookVector = (target - at).Unit }, C)
end
function C.__add(a, b)
	return setmetatable({ Position = a.Position + b, LookVector = a.LookVector }, C)
end
function C.__mul(a, b)
	if getmetatable(b) == V then
		return a.Position + b
	end
	return setmetatable({ Position = a.Position + b.Position, LookVector = a.LookVector }, C)
end
CFrame.identity = CFrame.new()

local Color3 = {}
local K = {}
K.__index = K
local function color(r: number, g: number, b: number)
	return setmetatable({ R = r, G = g, B = b }, K)
end
function Color3.new(r: number?, g: number?, b: number?)
	return color(r or 0, g or 0, b or 0)
end
function Color3.fromRGB(r: number?, g: number?, b: number?)
	return color((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
function Color3.fromHSV(h: number, s: number, v: number)
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
	local k = i % 6
	if k == 0 then
		return color(v, t, p)
	elseif k == 1 then
		return color(q, v, p)
	elseif k == 2 then
		return color(p, v, t)
	elseif k == 3 then
		return color(p, q, v)
	elseif k == 4 then
		return color(t, p, v)
	end
	return color(v, p, q)
end
function Color3.fromHex(hex: string)
	hex = hex:gsub("#", "")
	return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end
function K.ToHex(self)
	return string.format(
		"%02X%02X%02X",
		math.floor(self.R * 255 + 0.5),
		math.floor(self.G * 255 + 0.5),
		math.floor(self.B * 255 + 0.5)
	)
end
function K.Lerp(a, b, t)
	return color(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

-- Enum.Material.Metal → "Enum.Material.Metal" (as configs só guardam)
local Enum = setmetatable({}, {
	__index = function(_, group)
		return setmetatable({}, {
			__index = function(_, item)
				return `Enum.{group}.{item}`
			end,
		})
	end,
})

-- Tipos de dados que só aparecem em configs de visual: qualquer construtor devolve uma tabela
local function opaque(name: string)
	return setmetatable({}, {
		__index = function(_, key)
			return function(...)
				return { __type = name, __ctor = key, ... }
			end
		end,
	})
end

local typeNames = { [V] = "Vector3", [C] = "CFrame", [K] = "Color3" }

return {
	Vector3 = Vector3,
	CFrame = CFrame,
	Color3 = Color3,
	Enum = Enum,
	UDim2 = opaque("UDim2"),
	UDim = opaque("UDim"),
	Vector2 = opaque("Vector2"),
	ColorSequence = opaque("ColorSequence"),
	ColorSequenceKeypoint = opaque("ColorSequenceKeypoint"),
	NumberSequence = opaque("NumberSequence"),
	NumberSequenceKeypoint = opaque("NumberSequenceKeypoint"),
	NumberRange = opaque("NumberRange"),
	BrickColor = opaque("BrickColor"),
	Font = opaque("Font"),
	typeof = function(value: any): string
		local meta = type(value) == "table" and getmetatable(value)
		return (meta and typeNames[meta]) or typeof(value)
	end,
}
]=]
SOURCES["tools/runtime"] = [=[
--[[
	runtime — roda módulos do jogo (src/) fora do Roblox. Luau puro: serve no Lune (loader.luau) e no site (engine.luau).

	Runtime.new(host) → { require = function("shared/Config/SpeciesConfig"), clock = relógio de mentira (makeClock) }
	host = {
		files = { ["src/shared/Config/X.luau"] = true, ... },    -- arquivos que existem
		dirs = { ["src/shared/Config"] = { "X.luau", ... }, ... }, -- pastas e o que tem dentro
		read = function(path) → texto,
		load = function(texto, nome, ambiente) → função,
		globals = { Vector3 = ..., Color3 = ..., ... },         -- o que falta do Roblox (Lune: @lune/roblox; site: polyfill)
		onLoad = function(path)?,                                  -- avisa cada arquivo carregado (build do site)
	}
	Monta um "game" de mentira: ReplicatedStorage.Shared = src/shared, ServerScriptService.Server = src/server. Cada
	módulo ganha o próprio `script` (script.Parent funciona) e um `require` que lê o arquivo.
]]

local ROOT = "src"

local Runtime = {}

---------------------------------------------------------------- Random (o do Roblox não existe fora dele)

-- xorshift32: não é o gerador do Roblox, a mesma semente dá outra luta (a média é a mesma)
local RandomClass = {}
RandomClass.__index = RandomClass

local function makeRandom(seed: number?)
	local s = math.floor(seed or (os.clock() * 1e6 + math.random(1, 1e6))) % 4294967296
	if s == 0 then
		s = 2463534242
	end
	return setmetatable({ _s = s }, RandomClass)
end

function RandomClass:_next(): number
	local x = self._s
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self._s = x
	return x / 4294967296
end

function RandomClass:NextNumber(min: number?, max: number?): number
	local low, high = min or 0, max or 1
	return low + (high - low) * self:_next()
end

function RandomClass:NextInteger(min: number, max: number): number
	return math.floor(min + (max - min + 1) * self:_next())
end

function RandomClass:Shuffle(list: { any })
	for i = #list, 2, -1 do
		local j = self:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end

function RandomClass:Clone()
	return setmetatable({ _s = self._s }, RandomClass)
end

Runtime.Random = { new = makeRandom }

-- O Random do Roblox de verdade (16/12/2026; morava no game_random.luau). O math.random do Luau usa o mesmo gerador
-- (PCG32): conferido no Studio, mesma semente = mesmos números. Cada Random refaz a sequência dele desde a semente, então é
-- lento para muitos sorteios: só no que é fixo por semente (inimigos dos andares da Torre), não nas lutas
local GameRandom = {}
GameRandom.__index = GameRandom

-- Volta ao ponto da sequência em que este Random estava
function GameRandom:_resume(draws: number)
	math.randomseed(self._seed)
	for _ = 1, self._used do
		math.random(1, 2) -- gasta um número de 32 bits
	end
	self._used += draws
end

function GameRandom:NextNumber(min: number?, max: number?): number
	self:_resume(2) -- dois de 32 bits
	local low, high = min or 0, max or 1
	return low + (high - low) * math.random()
end

function GameRandom:NextInteger(min: number, max: number): number
	self:_resume(1)
	return math.random(min, max)
end

function GameRandom:Clone()
	return setmetatable({ _seed = self._seed, _used = self._used }, GameRandom)
end

local function makeGameRandom(seed: number)
	return setmetatable({ _seed = math.floor(seed), _used = 0 }, GameRandom)
end

-- Roda fn com o Random.new dos módulos do jogo = o de verdade e devolve o resultado
function Runtime.withGameRandom<T>(fn: () -> T): T
	local old = Runtime.Random.new
	Runtime.Random.new = makeGameRandom :: any
	local ok, result = pcall(fn)
	Runtime.Random.new = old
	math.randomseed(math.floor(os.clock() * 1e6) % 2147483647) -- o math.random não fica preso na última semente
	if not ok then
		error(result, 0)
	end
	return result
end

-- task: o motor de luta não espera nada; só o básico para nenhum módulo quebrar
Runtime.task = {
	spawn = function(fn, ...)
		return coroutine.wrap(fn)(...)
	end,
	defer = function(fn, ...)
		return coroutine.wrap(fn)(...)
	end,
	delay = function() end,
	wait = function()
		return 0
	end,
	cancel = function() end,
}

-- Relógio de mentira (luta da Piñata, em tempo real): com clock.now posto, os.clock() dos módulos dá essa hora e o
-- task.delay vai para clock.pending (o simcore roda na hora certa). Sem ele, os.clock é o de verdade e o delay não faz nada
local function makeClock()
	local clock = { now = nil :: number?, pending = nil :: { any }?, Random = Runtime.Random }
	clock.withGameRandom = Runtime.withGameRandom
	local fakeOs = setmetatable({
		clock = function()
			return clock.now or os.clock()
		end,
	}, { __index = os })
	local fakeTask = table.clone(Runtime.task)
	fakeTask.delay = function(seconds: number?, fn: (...any) -> (), ...)
		if clock.pending and clock.now then
			table.insert(clock.pending, { At = clock.now + (seconds or 0), Fn = fn, Args = table.pack(...) })
		end
	end
	return clock, fakeOs, fakeTask
end

function Runtime.new(host: any)
	local files, dirs = host.files, host.dirs
	local clock, fakeOs, fakeTask = makeClock()
	local nodes: { [string]: any } = {}
	local cache: { [string]: any } = {}

	local function isFile(path: string): boolean
		return files[path] == true
	end
	local function isDir(path: string): boolean
		return dirs[path] ~= nil
	end

	local Node = {}
	local function node(path: string, name: string, parent: any?)
		local found = nodes[path]
		if found then
			return found
		end
		local self = setmetatable({ __path = path, __name = name, __parent = parent }, Node)
		nodes[path] = self
		return self
	end

	local function child(self: any, key: string): any?
		local sub = `{rawget(self, "__path")}/{key}`
		if isFile(sub .. ".luau") or isFile(sub .. ".lua") or isDir(sub) then
			return node(sub, key, self)
		end
		return nil
	end

	local methods = {}
	function methods.FindFirstChild(self: any, key: string)
		return child(self, key)
	end
	function methods.WaitForChild(self: any, key: string)
		local found = child(self, key)
		assert(found, `WaitForChild: {key} não existe em {rawget(self, "__path")}`)
		return found
	end
	function methods.GetChildren(self: any)
		local path = rawget(self, "__path")
		local list = {}
		for _, entry in dirs[path] or {} do
			local name = entry:gsub("%.luau$", ""):gsub("%.lua$", "")
			if name ~= "init" then
				table.insert(list, node(`{path}/{name}`, name, self))
			end
		end
		table.sort(list, function(a, b)
			return rawget(a, "__name") < rawget(b, "__name")
		end)
		return list
	end
	function methods.IsA(self: any, class: string)
		local path = rawget(self, "__path")
		if class == "ModuleScript" or class == "LuaSourceContainer" then
			return isFile(path .. ".luau") or isFile(path .. ".lua")
		end
		return class == "Folder" or class == "Instance"
	end
	function methods.GetFullName(self: any)
		return rawget(self, "__path")
	end
	function methods.GetAttribute()
		return nil
	end

	Node.__index = function(self, key)
		if key == "Parent" then
			return rawget(self, "__parent")
		elseif key == "Name" then
			return rawget(self, "__name")
		elseif key == "ClassName" then
			return if methods.IsA(self, "ModuleScript") then "ModuleScript" else "Folder"
		elseif methods[key] then
			return methods[key]
		end
		return child(self, key)
	end
	Node.__tostring = function(self)
		return rawget(self, "__name")
	end

	local function serviceWith(name: string, path: string)
		return setmetatable({}, {
			__index = function(_, key)
				if key == name then
					return node(path, name, nil)
				end
				return nil
			end,
		})
	end
	local services = {
		ReplicatedStorage = serviceWith("Shared", `{ROOT}/shared`),
		ServerScriptService = serviceWith("Server", `{ROOT}/server`),
	}
	local empty = setmetatable({}, {
		__index = function()
			return function() end
		end,
	})
	local game = {
		GetService = function(_, name: string)
			return services[name] or empty
		end,
	}

	local base: { [string]: any } = {}
	for key, value in host.globals or {} do
		base[key] = value
	end
	base.Random = base.Random or Runtime.Random
	base.task = fakeTask
	base.os = fakeOs
	base.game = game
	base.workspace = empty
	base.warn = function(...)
		print("[aviso]", ...)
	end

	local requireModule
	local function sourcePath(target: any): string
		local path = rawget(target, "__path")
		for _, candidate in { path .. ".luau", path .. ".lua", path .. "/init.luau", path .. "/init.lua" } do
			if isFile(candidate) then
				return candidate
			end
		end
		error(`módulo não achado: {path}`)
	end

	function requireModule(target: any): any
		local file = sourcePath(target)
		if cache[file] ~= nil then
			return cache[file]
		end
		if host.onLoad then
			host.onLoad(file)
		end
		-- Ambiente numa tabela só (o Lune não olha o __index do ambiente)
		local env = table.clone(base)
		env.script = target
		env.require = requireModule
		local result = host.load(host.read(file), file, env)()
		cache[file] = result
		return result
	end

	return {
		clock = clock,
		require = function(path: string): any
			local parts = string.split(path, "/")
			local current = node(`{ROOT}/{parts[1]}`, parts[1], nil)
			for i = 2, #parts do
				current = child(current, parts[i])
				assert(current, `não existe: {path}`)
			end
			return requireModule(current)
		end,
	}
end

return Runtime
]=]
SOURCES["tools/simcore"] = [=[
--[[
	simcore — o simulador em si (Luau puro: serve no Lune e no site).

	local Sim = require(simcore)(requireGame)   -- requireGame("shared/Config/X") = o módulo do jogo (runtime.luau)
	Sim.data() → espécies (Épico para cima), artefatos de luta, raridades, mutações, limites
	Sim.run({ Runs, Teams = { A = { ["1"] = brainrot, ... }, B = {...} } }) → vitórias, tempo e dano por brainrot
	Sim.run({ Mode = "Pinata", Runs, Teams = { A = {...} } }) → dano do time A na Piñata Absurda (BrawlSkills de verdade)
	Sim.run({ Mode = "Tower", Rebirths, Runs?, Skills?, Teams = { A = {...} } }) → subida do Inferno (andar onde caiu, dano)
	Sim.run({ Mode = "Super", Boss, Species, Difficulty, Runs?, Skills?, Teams = { A = {...} } }) → lutas contra o Super chefe
	brainrot = { Species, Level, Stars, Mutation?, Artifact?, Artifact2?, Talent? (% nos três stats), Size? (0–400%) }
	Monta o brainrot como o BattleService:SpecFromBrainrot + bônus de base (sem a árvore de skills do dono) e roda o
	motor de verdade do PvP (src/server/Combat/ArenaEngine).
]]

return function(requireGame: (string) -> any, clock: any?)
	local SpeciesConfig = requireGame("shared/Config/SpeciesConfig")
	local RarityConfig = requireGame("shared/Config/RarityConfig")
	local ArtifactConfig = requireGame("shared/Config/ArtifactConfig")
	local BrainrotConfig = requireGame("shared/Config/BrainrotConfig")
	local CombatConfig = requireGame("shared/Config/CombatConfig")
	local MutationConfig = requireGame("shared/Config/MutationConfig")
	local BattleTagConfig = requireGame("shared/Config/BattleTagConfig")
	local BrainrotStats = requireGame("shared/Brainrot/BrainrotStats")
	local BattleDamage = requireGame("shared/Brainrot/BattleDamage")
	local PassiveText = requireGame("shared/Brainrot/PassiveText")
	local PassivePower = requireGame("shared/Brainrot/PassivePower")
	local ArenaEngine = requireGame("server/Combat/ArenaEngine")

	local MIN_RARITY = "Epic"

	-- Etiquetas de papel de luta (BattleTagConfig), para a API e a lista do site (16/12/2026, pedido do usuário): "só com
	-- tanks" = Tags com "Tank". O Role do SpeciesConfig é antigo e não bate com elas (Bombardiro, Blueberrini)
	local TAGS = {
		{
			Id = "Tank",
			Name = "Tanque",
			Description = "Aguenta pancada: muita Vida, redução de dano, escudo, espinhos ou cura.",
		},
		{ Id = "AoE", Name = "Área", Description = "Dano em área: acerta vários inimigos." },
		{ Id = "SingleTarget", Name = "Alvo único", Description = "Dano forte num alvo só." },
		{
			Id = "MultiHit",
			Name = "Vários golpes",
			Description = "Bate várias vezes num ataque; combina com a Jakalopita.",
		},
		{
			Id = "Ranged",
			Name = "À distância",
			Description = "Atira de longe: fica no último lugar do time (3) e só usa artefato de dano.",
		},
		{ Id = "None", Name = "Sem papel", Description = "Nenhum papel definido." },
	}

	local function hex(color: any): string
		return string.format(
			"#%02x%02x%02x",
			math.floor(color.R * 255 + 0.5),
			math.floor(color.G * 255 + 0.5),
			math.floor(color.B * 255 + 0.5)
		)
	end

	local function rarityIndex(id: string): number
		for index, rarity in RarityConfig.List do
			if rarity.Id == id then
				return index
			end
		end
		return 0
	end

	local function speciesList(): { any }
		local list = {}
		for _, species in SpeciesConfig.List do
			if rarityIndex(species.Rarity) >= rarityIndex(MIN_RARITY) then
				-- Texto da habilidade em cada número de estrelas (PassivePower: cresce com elas), no PvP (Arena) e na briga
				-- do Coliseu (Piñata); antes ia só o de 0 estrelas
				local arena, brawl = {}, {}
				for stars = 0, BrainrotConfig.MaxStars do
					local passive = PassivePower.passive(species, stars)
					local okArena, arenaText = pcall(PassiveText.describe, passive, true)
					local okBrawl, brawlText = pcall(PassiveText.describe, passive, false)
					arena[stars + 1] = if okArena then arenaText else ""
					brawl[stars + 1] = if okBrawl then brawlText else ""
				end
				local ok, text = true, arena[1]
				-- Sem etiqueta = { "None" }: lista vazia viraria {} no JSON e quebraria o Tags.includes de quem usa a API
				local tags = BattleTagConfig.of(species.Id)
				table.insert(list, {
					Id = species.Id,
					Name = species.Name,
					Rarity = species.Rarity,
					Tags = if #tags > 0 then tags else { "None" },
					Role = species.Role,
					Base = species.Base,
					Passive = if ok then text else nil,
					PassiveByStars = arena,
					BrawlPassiveByStars = brawl,
				})
			end
		end
		table.sort(list, function(a, b)
			local ra, rb = rarityIndex(a.Rarity), rarityIndex(b.Rarity)
			if ra ~= rb then
				return ra > rb
			end
			return a.Name < b.Name
		end)
		return list
	end

	---------------------------------------------------------------- Super chefe (dados)

	local function superBoss(bossId: string?, speciesId: string?): (any, any)
		local TowerBossConfig = requireGame("shared/Config/TowerBossConfig")
		local skill = TowerBossConfig.Bosses[1]
		for _, entry in TowerBossConfig.Bosses do
			if entry.Id == bossId then
				skill = entry
			end
		end
		local species = SpeciesConfig.get(speciesId or "")
		if not species or species.Rarity ~= TowerBossConfig.SpeciesRarity then
			species = SpeciesConfig.get(skill.Species)
		end
		-- Igual ao TowerBossRules.current: a habilidade numa espécie Prismática, nome = espécie + Title
		local boss = table.clone(skill)
		boss.Species = species.Id
		boss.Name = `{species.Name} {skill.Title}`
		return boss, TowerBossConfig
	end

	local function superData()
		local TowerBossConfig = requireGame("shared/Config/TowerBossConfig")
		local TowerBossRules = requireGame("shared/Brainrot/TowerBossRules")
		local skills, species, difficulties, powers = {}, {}, {}, {}
		for _, entry in TowerBossConfig.Bosses do
			local names = {}
			for _, base in entry.Artifacts or {} do
				local artifact = ArtifactConfig.get(`{base}_Epic`)
				table.insert(names, if artifact then artifact.Name else base)
			end
			table.insert(skills, {
				Id = entry.Id,
				Title = entry.Title,
				Name = entry.Skill.Name,
				Description = entry.Skill.Description,
				Tip = entry.Tip,
				Artifacts = names,
				Stars = entry.Stars,
			})
		end
		for _, entry in SpeciesConfig.List do
			if entry.Rarity == TowerBossConfig.SpeciesRarity then
				table.insert(species, { Id = entry.Id, Name = entry.Name })
				local boss = superBoss(TowerBossConfig.Bosses[1].Id, entry.Id)
				local list = {}
				for index in TowerBossConfig.Difficulties do
					list[index] = BrainrotStats.powerOf(TowerBossRules.stats(boss, index))
				end
				powers[entry.Id] = list
			end
		end
		table.sort(species, function(a, b)
			return a.Name < b.Name
		end)
		for index, entry in TowerBossConfig.Difficulties do
			local rarity = RarityConfig.get(entry.ArtifactRarity)
			table.insert(difficulties, {
				Index = index,
				Id = entry.Id,
				Name = entry.Name,
				Level = entry.Level,
				Color = hex(entry.Color),
				ArtifactRarity = if rarity then rarity.Name else entry.ArtifactRarity,
			})
		end
		return { Skills = skills, Species = species, Difficulties = difficulties, Powers = powers }
	end

	local function dumpData()
		local rarities = {}
		for _, rarity in RarityConfig.List do
			table.insert(rarities, {
				Id = rarity.Id,
				Name = rarity.Name,
				Color = hex(rarity.Color),
				Rainbow = rarity.Rainbow == true,
			})
		end
		local artifacts = {}
		for _, artifact in ArtifactConfig.List do
			local combat = artifact.Stats ~= nil or (artifact.Effects ~= nil and #artifact.Effects > 0)
			if combat then
				table.insert(artifacts, {
					Id = artifact.Id,
					Name = artifact.Name,
					Rarity = artifact.Rarity,
					Value = artifact.ValueText,
					Description = artifact.Description,
				})
			end
		end
		local mutations = {}
		for _, id in MutationConfig.ByRarity do
			local mutation = MutationConfig.get(id)
			if mutation then
				table.insert(mutations, { Id = id, Name = mutation.Name, Bonus = mutation.StatBonus })
			end
		end
		return {
			Species = speciesList(),
			Tags = TAGS,
			Mutations = mutations,
			Artifacts = artifacts,
			Rarities = rarities,
			MaxLevel = BrainrotConfig.MaxLevel,
			MaxStars = BrainrotConfig.MaxStars,
			MaxTalent = BrainrotConfig.MaxTalent,
			-- Portal da Masmorra (11/12/2026): dificuldades e posições da formação
			Dungeon = (function()
				local DungeonConfig = requireGame("shared/Config/DungeonConfig")
				local DungeonRules = requireGame("shared/Dungeon/DungeonRules")
				local difficulties, roles = {}, {}
				for index, entry in DungeonConfig.Difficulties do
					table.insert(difficulties, {
						Index = index,
						Id = entry.Id,
						Name = entry.Name,
						Color = hex(entry.Color),
						Recommended = DungeonRules.recommended(index),
					})
				end
				for _, role in DungeonConfig.Roles do
					table.insert(roles, { Id = role.Id, Name = role.Name, Emoji = role.Emoji, Color = hex(role.Color) })
				end
				return {
					Difficulties = difficulties,
					Roles = roles,
					Fights = 5000,
					BossEvery = DungeonConfig.Boss.Every,
				}
			end)(),
			-- Super chefe da Torre (11/12/2026): habilidades, espécies que podem ser o chefe e as 4 dificuldades. O jogo
			-- sorteia a espécie pelo Random do Roblox (o site não repete) e o DEV pode pular o rodízio: aqui se escolhe
			Super = superData(),
			Pinata = (function()
				local config = requireGame("shared/Config/EventConfig").Events.Pinata
				return { Duration = config.Duration, Reduction = config.DamageReduction or 0, Goal = config.GoalDamage }
			end)(),
		}
	end

	---------------------------------------------------------------- lutas

	local function brainrotOf(entry: any): any
		local talent = math.clamp(tonumber(entry.Talent) or 0, 0, BrainrotConfig.MaxTalent)
		return {
			Id = "sim",
			Species = entry.Species,
			Passive = entry.Species,
			Level = math.clamp(math.floor(tonumber(entry.Level) or 1), 1, BrainrotConfig.MaxLevel),
			Stars = math.clamp(math.floor(tonumber(entry.Stars) or 0), 0, BrainrotConfig.MaxStars),
			Mutation = if entry.Mutation and entry.Mutation ~= "" then entry.Mutation else nil,
			Talents = { Hp = talent, Atk = talent, Spd = talent },
			TalentMax = { Hp = 100, Atk = 100, Spd = 100 },
			Artifact = if entry.Artifact and entry.Artifact ~= "" then entry.Artifact else nil,
			Artifact2 = if entry.Artifact2 and entry.Artifact2 ~= "" then entry.Artifact2 else nil,
			-- Tamanho (08/12/2026): +% nos stats como no jogo (BrainrotStats; SizeConfig até 400%)
			Size = math.clamp(math.floor(tonumber(entry.Size) or 0), 0, 400),
		}
	end

	-- Igual ao BattleService:SpecFromBrainrot + ApplyBonuses (só os bônus de base do CombatConfig, sem árvore de skills)
	local function specOf(entry: any): any
		local brainrot = brainrotOf(entry)
		local stats = BrainrotStats.get(brainrot)
		local extras = {}
		if CombatConfig.BaseDodgeChance > 0 then
			table.insert(extras, { Type = "Dodge", Chance = CombatConfig.BaseDodgeChance, Silent = true })
		end
		if CombatConfig.BaseThornsPercent > 0 then
			table.insert(extras, { Type = "Reflect", Percent = CombatConfig.BaseThornsPercent, Silent = true })
		end
		return {
			Species = brainrot.Species,
			Passive = brainrot.Passive,
			Level = brainrot.Level,
			Stars = brainrot.Stars,
			Mutation = brainrot.Mutation,
			Stats = {
				Hp = math.floor(stats.Hp + 0.5),
				Atk = math.floor(stats.Atk + 0.5),
				Spd = math.floor(stats.Spd + 0.5),
			},
			SpdTalent = brainrot.Talents.Spd,
			ArtifactEffects = ArtifactConfig.effectsOf(brainrot),
			Artifacts = ArtifactConfig.equipped(brainrot),
			Scale = 1,
			Size = brainrot.Size,
		}
	end

	local function runFights(input: any)
		local runs = math.clamp(math.floor(tonumber(input.Runs) or 100), 1, 2000)
		local teams, specs = {}, {}
		for _, side in { "A", "B" } do
			local slots = {}
			specs[side] = {}
			for key, entry in input.Teams[side] or {} do
				local slot = tonumber(key) -- o JSON traz "1", "2", "3"
				if slot and entry and entry.Species and SpeciesConfig.get(entry.Species) then
					slots[slot] = specOf(entry)
					specs[side][slot] = slots[slot]
				end
			end
			table.insert(teams, { Side = side, Slots = slots })
		end
		if next(specs.A) == nil or next(specs.B) == nil then
			return { Error = "Ponha pelo menos um brainrot em cada time." }
		end

		local wins = { A = 0, B = 0 }
		local durationSum = 0
		local perUnit: { [string]: any } = {}
		local reasons = {}
		local sample = nil
		local failures = 0
		for index = 1, runs do
			local ok, script = pcall(ArenaEngine.run, teams, { Seed = index * 7919 + 13 })
			if not ok then
				failures += 1
				if failures == 1 then
					sample = { Error = tostring(script) }
				end
				continue
			end
			local winner = script.Result.Winner
			if winner then
				wins[winner] = (wins[winner] or 0) + 1
			end
			reasons[script.Result.Reason or "?"] = (reasons[script.Result.Reason or "?"] or 0) + 1
			durationSum += script.Result.WorldTime or 0
			local tally = BattleDamage.tally(script)
			for key, unitInfo in script.Units do
				local row = perUnit[key]
				if not row then
					row = {
						Key = key,
						Side = unitInfo.Side,
						Slot = unitInfo.Slot,
						Species = unitInfo.Species,
						MaxHp = unitInfo.MaxHp,
						Atk = unitInfo.Atk,
						Spd = unitInfo.Spd,
						Dealt = 0,
						Taken = 0,
						Healed = 0,
						Survived = 0,
					}
					perUnit[key] = row
				end
				row.Dealt += tally.Dealt[key] or 0
				row.Taken += tally.Taken[key] or 0
				row.Healed += tally.Healed[key] or 0
				if (script.Result.FinalHp[key] or 0) > 0 then
					row.Survived += 1
				end
			end
			if index == 1 then
				sample = { Duration = script.Result.WorldTime, Winner = winner, Events = #script.Events }
			end
		end
		local done = runs - failures
		local units = {}
		for _, row in perUnit do
			row.Dealt = math.floor(row.Dealt / math.max(1, done) + 0.5)
			row.Taken = math.floor(row.Taken / math.max(1, done) + 0.5)
			row.Healed = math.floor(row.Healed / math.max(1, done) + 0.5)
			row.Survived = row.Survived / math.max(1, done)
			table.insert(units, row)
		end
		table.sort(units, function(a, b)
			if a.Side ~= b.Side then
				return a.Side < b.Side
			end
			return a.Slot < b.Slot
		end)
		return {
			Runs = done,
			Failures = failures,
			Wins = wins,
			Draws = done - (wins.A or 0) - (wins.B or 0),
			AvgSeconds = math.floor(durationSum / math.max(1, done) * 10 + 0.5) / 10,
			Reasons = reasons,
			Units = units,
			Sample = sample,
		}
	end

	---------------------------------------------------------------- Piñata Absurda

	-- A briga do Coliseu em tempo real (src/server/Events/BrawlSkills, o mesmo do jogo) contra o burro parado:
	-- o laço do BrawlService (updateUnit) e o golpe do Pinata.onHit (redução, Chamas de Goes, Jakalopita) refeitos aqui,
	-- com relógio de mentira (runtime clock). Os brainrots já começam colados no burro (no jogo eles andam até ele).
	local function runPinata(input: any)
		assert(clock, "relógio de mentira faltando (runtime.clock)")
		local BrawlSkills = requireGame("server/Events/BrawlSkills")
		local BrawlConfig = requireGame("shared/Config/BrawlConfig")
		local EventConfig = requireGame("shared/Config/EventConfig")
		local config = EventConfig.Events.Pinata
		local runs = math.clamp(math.floor(tonumber(input.Runs) or 100), 1, 500)
		local duration = tonumber(input.Duration) or config.Duration
		local reduction = if input.Reduction ~= nil
			then tonumber(input.Reduction) or 0
			else (config.DamageReduction or 0)

		local entries = {}
		for key, entry in (input.Teams and input.Teams.A) or {} do
			local slot = tonumber(key)
			if slot and entry and entry.Species and SpeciesConfig.get(entry.Species) then
				table.insert(entries, { Slot = slot, Entry = entry })
			end
		end
		table.sort(entries, function(a, b)
			return a.Slot < b.Slot
		end)
		if #entries == 0 then
			return { Error = "Ponha pelo menos um brainrot no Time A." }
		end

		local perUnit = {}
		for _, item in entries do
			local brainrot = brainrotOf(item.Entry)
			local stats = BrainrotStats.get(brainrot)
			perUnit[item.Slot] = {
				Side = "A",
				Slot = item.Slot,
				Species = brainrot.Species,
				Atk = stats.Atk,
				Spd = stats.Spd,
				Hp = stats.Hp,
				Total = 0,
				Basic = 0,
				Skill = 0,
				Goes = 0,
				Jakalopita = 0,
				Poison = 0,
				Hits = 0,
			}
		end

		local totalSum, best, worst = 0, 0, math.huge
		local failures, firstError = 0, nil
		for index = 1, runs do
			local ok, err = pcall(function()
				local rng = clock.Random.new(index * 7919 + 13)
				local owner = { UserId = 1, Name = "Sim" }
				local units = {}
				local runDamage = 0
				local function add(row: any, source: string, amount: number)
					row[source] += amount
					row.Total += amount
					runDamage += amount
				end
				local poisons = {} -- lugar → { Stacks, NextAt } (veneno do Pa Pa Pim, igual ao Pinata.onHit/tickPoison)
				local function onHit(unit: any, multiplier: number, basic: boolean?)
					local row = perUnit[unit.Index]
					local variation = rng:NextNumber(CombatConfig.DamageMin, CombatConfig.DamageMax)
					local amount = row.Atk * variation * multiplier
					local pierce = 0
					for _, effect in unit.Effects.Pierce or {} do
						pierce += effect.ReductionPierce or 0
					end
					local pierced = amount * reduction * math.min(1, pierce)
					amount *= 1 - reduction * (1 - math.min(1, pierce))
					row.Hits += 1
					add(row, if basic then "Basic" else "Skill", amount - pierced)
					if pierced > 0 then
						add(row, "Goes", pierced)
					end
					local share = 0
					for _, effect in unit.Effects.MaxHpHit or {} do
						share += effect.Percent or 0
					end
					if share > 0 then
						add(row, "Jakalopita", amount * share * ArtifactConfig.MaxHpHitPinataMultiplier)
					end
					for _, effect in unit.Effects.Poison or {} do
						if effect.OnHit then
							local entry = poisons[unit.Index]
							if not entry then
								entry = { Stacks = 0, NextAt = clock.now + config.Poison.Every }
								poisons[unit.Index] = entry
							end
							entry.Stacks = math.min(effect.MaxStacks or 1, entry.Stacks + 1)
						end
					end
				end
				local ground = { X = 0, Y = 0, Z = 0 }
				local ctx = {
					rng = rng,
					enemiesNear = function()
						return {}
					end,
					allies = function()
						return units
					end,
					emit = function() end,
					bagGround = function()
						return ground
					end,
					hitBag = function(unit: any, multiplier: number)
						onHit(unit, multiplier)
					end,
					changed = function() end,
					onKo = function() end,
					onRevive = function() end,
				}
				for _, item in entries do
					local brainrot = brainrotOf(item.Entry)
					local species = SpeciesConfig.get(brainrot.Species)
					local role = if BrawlConfig.Roles[species.Role] then species.Role else "Fighter"
					local maxHp = BrawlConfig.Roles[role].Hp
					local unit = {
						Owner = owner,
						Index = item.Slot,
						BrainrotId = "sim" .. item.Slot,
						Role = role,
						MaxHp = maxHp,
						Hp = maxHp,
						Cooldown = 0,
						Ko = false,
						Species = brainrot.Species,
						Spd = BrainrotStats.get(brainrot).Spd,
					}
					BrawlSkills.attach(unit, brainrot.Passive, 0, ArtifactConfig.effectsOf(brainrot), brainrot.Stars)
					table.insert(units, unit)
				end

				local pending = {}
				clock.pending = pending
				clock.now = 0
				BrawlSkills.onArrive(ctx, units)
				local dt = BrawlConfig.Tick
				local tickAt = 0
				while true do
					-- Próxima coisa: um task.delay (golpes seguidos, Za Warudo) ou o próximo tick de 0,1 s
					local nextIndex, nextAt = nil, tickAt
					for i, job in pending do
						if job.At < nextAt then
							nextIndex, nextAt = i, job.At
						end
					end
					if nextAt >= duration then
						break
					end
					clock.now = nextAt
					if nextIndex then
						local job = table.remove(pending, nextIndex)
						job.Fn(table.unpack(job.Args, 1, job.Args.n))
					else
						local now = tickAt
						for slot, entry in poisons do
							if now >= entry.NextAt then
								entry.NextAt += config.Poison.Every
								local row = perUnit[slot]
								add(row, "Poison", row.Atk * config.Poison.AtkShare * entry.Stacks)
							end
						end
						for _, unit in units do
							unit.Hitting = false
							unit.Cooldown -= dt
							BrawlSkills.tick(ctx, unit, dt, now)
							if not unit.Ko and not BrawlSkills.isStunned(unit, now) and unit.Cooldown <= 0 then
								BrawlSkills.bagAttack(ctx, unit, now, function(multiplier: number, basic: boolean)
									onHit(unit, multiplier, basic)
								end)
							end
						end
						tickAt += dt
					end
				end
				BrawlSkills.forget(owner)
				totalSum += runDamage
				best = math.max(best, runDamage)
				worst = math.min(worst, runDamage)
			end)
			clock.now, clock.pending = nil, nil
			if not ok then
				failures += 1
				firstError = firstError or tostring(err)
			end
		end

		local done = runs - failures
		local units = {}
		for _, item in entries do
			local row = perUnit[item.Slot]
			for _, field in { "Total", "Basic", "Skill", "Goes", "Jakalopita", "Poison", "Hits" } do
				row[field] = math.floor(row[field] / math.max(1, done) + 0.5)
			end
			row.Dps = math.floor(row.Total / duration + 0.5)
			table.insert(units, row)
		end
		local average = totalSum / math.max(1, done)
		return {
			Mode = "Pinata",
			Runs = done,
			Failures = failures,
			Error = if done == 0 then firstError else nil,
			Sample = if firstError then { Error = firstError } else nil,
			Duration = duration,
			Reduction = reduction,
			Total = math.floor(average + 0.5),
			Best = math.floor(best + 0.5),
			Worst = if done > 0 then math.floor(worst + 0.5) else 0,
			Dps = math.floor(average / duration + 0.5),
			Goal = config.GoalDamage,
			Goals = math.floor(average / config.GoalDamage),
			Units = units,
		}
	end

	---------------------------------------------------------------- Torre (Inferno)

	-- Subida da Torre como o TowerService (08/12/2026, pedido do usuário): motor por turnos (BattleEngine), a Vida passa
	-- de um andar para o outro, quem caiu fica fora, vitória cura TowerConfig.HealPerFloor (mini chefe: MiniBossHeal).
	-- Inimigos de TowerRules.enemies(andar, rebirths). Skills = árvore "Brainrots" inteira (os bônus do dono do
	-- BattleService:OwnerBonuses). Sem subir de nível no meio.
	local function ownerBonuses(full: boolean)
		local SkillConfig = requireGame("shared/Config/SkillConfig")
		local SkillRules = requireGame("shared/Skills/SkillRules")
		local skills = {}
		if full then
			for _, tree in SkillConfig.Trees do
				if tree.Id == "Brainrots" then
					for _, node in tree.Nodes do
						skills[node.Id] = SkillRules.maxRank(node.Id)
					end
				end
			end
		end
		local t = SkillRules.totals(skills)
		local extras = {}
		if t.BrainrotShield > 0 then
			table.insert(extras, { Type = "Shield", Percent = t.BrainrotShield, Silent = true })
		end
		if t.BrainrotCrit > 0 then
			table.insert(extras, { Type = "Crit", Chance = t.BrainrotCrit, Silent = true })
		end
		if t.BrainrotLifesteal > 0 then
			table.insert(extras, { Type = "Lifesteal", Percent = t.BrainrotLifesteal, Silent = true })
		end
		if t.BrainrotArmor > 0 then
			table.insert(extras, { Type = "DamageReduction", Percent = t.BrainrotArmor, Chance = 1, Silent = true })
		end
		local dodge = CombatConfig.BaseDodgeChance + t.BrainrotDodge
		if dodge > 0 then
			table.insert(extras, { Type = "Dodge", Chance = dodge, Silent = true })
		end
		local thorns = CombatConfig.BaseThornsPercent + t.BrainrotThorns
		if thorns > 0 then
			table.insert(extras, { Type = "Reflect", Percent = thorns, Silent = true })
		end
		if t.BrainrotRush > 0 then
			table.insert(extras, { Type = "Initiative", Turns = 1, SpeedBonus = t.BrainrotRush, Silent = true })
		end
		return { Hp = t.BrainrotHp, Atk = t.BrainrotAtk, Spd = t.BrainrotSpd, Extras = extras }
	end

	local function runTower(input: any)
		local TowerConfig = requireGame("shared/Config/TowerConfig")
		local TowerRules = requireGame("shared/Brainrot/TowerRules")
		local BattleEngine = requireGame("server/Combat/BattleEngine")
		local stageIndex = math.clamp(math.floor(tonumber(input.Stage) or #TowerConfig.Stages), 1, #TowerConfig.Stages)
		local rebirths = math.clamp(math.floor(tonumber(input.Rebirths) or 0), 0, 15)
		local runs = math.clamp(math.floor(tonumber(input.Runs) or 1), 1, 50)
		local bonuses = ownerBonuses(input.Skills ~= false)

		local entries = {}
		for key, entry in (input.Teams and input.Teams.A) or {} do
			local slot = tonumber(key)
			if slot and entry and entry.Species and SpeciesConfig.get(entry.Species) then
				table.insert(entries, { Slot = slot, Entry = entry })
			end
		end
		table.sort(entries, function(a, b)
			return a.Slot < b.Slot
		end)
		if #entries == 0 then
			return { Error = "Ponha pelo menos um brainrot no time." }
		end
		local specs = {}
		for _, item in entries do
			local spec = specOf(item.Entry)
			spec.Size = (brainrotOf(item.Entry) :: any).Size
			spec.Stats = {
				Hp = math.floor(spec.Stats.Hp * (1 + bonuses.Hp) + 0.5),
				Atk = math.floor(spec.Stats.Atk * (1 + bonuses.Atk) + 0.5),
				Spd = math.floor(spec.Stats.Spd * (1 + bonuses.Spd) + 0.5),
			}
			spec.Slot = item.Slot
			table.insert(specs, spec)
		end

		-- Inimigos de cada andar (iguais em todas as subidas)
		local enemyCache = {}
		local function enemiesOf(floor: number)
			local cached = enemyCache[floor]
			if not cached then
				cached = {}
				-- Com o Random do Roblox de verdade: os mesmos inimigos do jogo (16/12/2026; antes eram outros parecidos)
				local enemies = clock.withGameRandom(function()
					return TowerRules.enemies(floor, rebirths)
				end)
				for _, enemy in enemies do
					local b = enemy.Brainrot
					table.insert(cached, {
						Species = b.Species,
						Passive = b.Passive,
						Level = b.Level,
						Stars = b.Stars,
						Mutation = b.Mutation,
						Stats = enemy.Stats,
						SpdTalent = b.Talents.Spd,
						ArtifactEffects = ArtifactConfig.effectsOf(b),
						Artifacts = ArtifactConfig.equipped(b),
						ExtraEffects = enemy.ExtraEffects,
						BossName = enemy.BossName,
						Scale = enemy.Scale,
						Size = enemy.Size,
					})
				end
				enemyCache[floor] = cached
			end
			local out = {}
			for _, spec in cached do
				local copy = table.clone(spec)
				copy.Stats = table.clone(spec.Stats)
				table.insert(out, copy)
			end
			return out
		end

		local first, last = TowerConfig.stageRange(stageIndex)
		-- Uma subida; detail = guarda andar a andar, dano dos seus e dos inimigos
		local function climb(seed: number, detail: boolean)
			local hp = {}
			local mine = {}
			for i, spec in specs do
				mine[i] = {
					Slot = spec.Slot,
					Species = spec.Species,
					Stars = spec.Stars,
					Mutation = spec.Mutation,
					MaxHp = spec.Stats.Hp,
					Atk = spec.Stats.Atk,
					Spd = spec.Stats.Spd,
					Dealt = 0,
					Taken = 0,
					Healed = 0,
					FellAt = nil,
				}
			end
			local enemies, floors = {}, {}
			for floor = first, last do
				local alive, index = {}, {}
				for i, spec in specs do
					if hp[i] ~= 0 then
						local copy = table.clone(spec)
						copy.StartHp = hp[i]
						local extras = {}
						for _, effect in bonuses.Extras do
							table.insert(extras, table.clone(effect))
						end
						copy.ExtraEffects = extras
						table.insert(alive, copy)
						table.insert(index, i)
					end
				end
				if #alive == 0 then
					return floor, mine, enemies, floors
				end
				local foes = enemiesOf(floor)
				local script = BattleEngine.run(alive, foes, { Mode = "Tower", Floor = floor, Seed = seed + floor })
				local won = script.Result.Winner == "A"
				if detail then
					local tally = BattleDamage.tally(script)
					for slot, i in index do
						local key = `A{slot}`
						mine[i].Dealt += tally.Dealt[key] or 0
						mine[i].Taken += tally.Taken[key] or 0
						mine[i].Healed += tally.Healed[key] or 0
					end
					for slot, foe in foes do
						local dealt = tally.Dealt[`B{slot}`] or 0
						if dealt > 0 then
							table.insert(enemies, {
								Floor = floor,
								Species = foe.Species,
								Name = foe.BossName,
								Stars = foe.Stars,
								Mutation = foe.Mutation,
								Dealt = math.floor(dealt + 0.5),
							})
						end
					end
				end
				local boss = TowerConfig.bossOf(floor)
				local heal = if boss and boss.Kind == "MiniBoss"
					then TowerConfig.MiniBossHeal
					else TowerConfig.HealPerFloor
				local row = { Floor = floor, Won = won, Boss = boss and boss.Kind or nil, Hp = {} }
				for slot, i in index do
					local left = script.Result.FinalHp[`A{slot}`] or 0
					if left > 0 and won then
						local top = alive[slot].Stats.Hp
						left = math.min(top, left + top * heal)
					elseif not won then
						left = 0
					end
					if left <= 0 and mine[i].FellAt == nil then
						mine[i].FellAt = floor
					end
					hp[i] = left
					row.Hp[tostring(mine[i].Slot)] = left / alive[slot].Stats.Hp
				end
				table.insert(floors, row)
				if not won then
					return floor, mine, enemies, floors
				end
			end
			return nil, mine, enemies, floors
		end

		local wins, stops = 0, {}
		local detail = nil
		for index = 1, runs do
			local seed = math.floor(tonumber(input.Seed) or 0) + index * 7919 + 900000
			local ok, stop, mine, enemies, floors = pcall(climb, seed, index == 1)
			if not ok then
				return { Error = tostring(stop) }
			end
			if stop then
				stops[tostring(stop)] = (stops[tostring(stop)] or 0) + 1
			else
				wins += 1
			end
			if index == 1 then
				for _, unit in mine do
					unit.Dealt = math.floor(unit.Dealt + 0.5)
					unit.Taken = math.floor(unit.Taken + 0.5)
					unit.Healed = math.floor(unit.Healed + 0.5)
				end
				table.sort(enemies, function(a, b)
					return a.Dealt > b.Dealt
				end)
				local top = {}
				for i = 1, math.min(10, #enemies) do
					top[i] = enemies[i]
				end
				detail = { StoppedAt = stop, Units = mine, TopEnemies = top, Floors = floors }
			end
		end
		return {
			Mode = "Tower",
			Stage = TowerConfig.Stages[stageIndex].Name,
			First = first,
			Last = last,
			Rebirths = rebirths,
			Skills = input.Skills ~= false,
			Runs = runs,
			Wins = wins,
			Stops = stops,
			Climb = detail,
		}
	end

	---------------------------------------------------------------- Super chefe

	-- Luta contra o Super chefe como o TowerService:FightBoss (11/12/2026, pedido do usuário): seu time (com a árvore de
	-- skills, como o BattleService:TeamSpecs) contra o chefe sozinho, motor por turnos, Mode "TowerBoss". Habilidade,
	-- espécie e dificuldade escolhidas (o jogo sorteia a espécie pelo Random do Roblox)
	local function runSuper(input: any)
		local TowerBossRules = requireGame("shared/Brainrot/TowerBossRules")
		local SizeConfig = requireGame("shared/Config/SizeConfig")
		local BattleEngine = requireGame("server/Combat/BattleEngine")
		local boss, TowerBossConfig = superBoss(input.Boss, input.Species)
		local difficulty = math.clamp(math.floor(tonumber(input.Difficulty) or 1), 1, #TowerBossConfig.Difficulties)
		local setting = TowerBossConfig.Difficulties[difficulty]
		local runs = math.clamp(math.floor(tonumber(input.Runs) or 100), 1, 1000)
		local bonuses = ownerBonuses(input.Skills ~= false)

		local entries = {}
		for key, entry in (input.Teams and input.Teams.A) or {} do
			local slot = tonumber(key)
			if slot and entry and entry.Species and SpeciesConfig.get(entry.Species) then
				table.insert(entries, { Slot = slot, Entry = entry })
			end
		end
		table.sort(entries, function(a, b)
			return a.Slot < b.Slot
		end)
		if #entries == 0 then
			return { Error = "Ponha pelo menos um brainrot no time." }
		end
		local specs, myPower = {}, 0
		for _, item in entries do
			local spec = specOf(item.Entry)
			myPower += BrainrotStats.powerOf(BrainrotStats.get(brainrotOf(item.Entry)))
			spec.Stats = {
				Hp = math.floor(spec.Stats.Hp * (1 + bonuses.Hp) + 0.5),
				Atk = math.floor(spec.Stats.Atk * (1 + bonuses.Atk) + 0.5),
				Spd = math.floor(spec.Stats.Spd * (1 + bonuses.Spd) + 0.5),
			}
			spec.Slot = item.Slot
			table.insert(specs, spec)
		end

		-- O chefe igual ao bossSpec do TowerService:FightBoss
		local extras = {}
		for _, effect in boss.Skill.Effects do
			local copy = table.clone(effect)
			copy.Name = boss.Skill.Name
			table.insert(extras, copy)
		end
		local artifactIds = TowerBossRules.artifacts(boss, difficulty)
		local bossStats = TowerBossRules.stats(boss, difficulty)
		local function bossSpec()
			local artifactEffects = {}
			for _, id in artifactIds do
				for _, effect in ArtifactConfig.effects(id) do
					table.insert(artifactEffects, table.clone(effect))
				end
			end
			local effects = {}
			for _, effect in extras do
				table.insert(effects, table.clone(effect))
			end
			return {
				Species = boss.Species,
				Passive = boss.Species,
				Level = setting.Level,
				Stars = boss.Stars,
				Mutation = boss.Mutation,
				Stats = table.clone(bossStats),
				SpdTalent = boss.Talent,
				BossName = boss.Name,
				Scale = SizeConfig.battleModelScale(setting.Size),
				Size = setting.Size,
				ExtraEffects = effects,
				ArtifactEffects = artifactEffects,
				Artifacts = artifactIds,
				MaxHpHitShare = ArtifactConfig.MaxHpHitBossShare,
				SuperBoss = true,
			}
		end

		local units = {}
		for i, spec in specs do
			units[i] = {
				Slot = spec.Slot,
				Species = spec.Species,
				Stars = spec.Stars,
				Mutation = spec.Mutation,
				MaxHp = spec.Stats.Hp,
				Atk = spec.Stats.Atk,
				Spd = spec.Stats.Spd,
				Dealt = 0,
				Taken = 0,
				Healed = 0,
				Survived = 0,
			}
		end
		local wins, seconds, turns, failures = 0, 0, 0, 0
		local bossDealt, bossLeft, losses = 0, 0, 0
		local fastest, slowest = nil, nil
		for index = 1, runs do
			local team = {}
			for _, spec in specs do
				local copy = table.clone(spec)
				copy.Stats = table.clone(spec.Stats)
				local effects = {}
				for _, effect in bonuses.Extras do
					table.insert(effects, table.clone(effect))
				end
				copy.ExtraEffects = effects
				table.insert(team, copy)
			end
			local seed = math.floor(tonumber(input.Seed) or 0) + index * 7919 + 500000
			local ok, script = pcall(BattleEngine.run, team, { bossSpec() }, { Mode = "TowerBoss", Seed = seed })
			if not ok then
				failures += 1
				if failures == 1 and index == runs then
					return { Error = tostring(script) }
				end
				continue
			end
			local result = script.Result
			local won = result.Winner == "A"
			seconds += result.Duration or 0
			turns += result.Turns or 0
			if won then
				wins += 1
				fastest = math.min(fastest or math.huge, result.Turns or 0)
				slowest = math.max(slowest or 0, result.Turns or 0)
			else
				losses += 1
				bossLeft += math.clamp((result.FinalHp.B1 or 0) / bossStats.Hp, 0, 1)
			end
			local tally = BattleDamage.tally(script)
			bossDealt += tally.Dealt.B1 or 0
			for slot, unit in units do
				local key = `A{slot}`
				unit.Dealt += tally.Dealt[key] or 0
				unit.Taken += tally.Taken[key] or 0
				unit.Healed += tally.Healed[key] or 0
				if (result.FinalHp[key] or 0) > 0 then
					unit.Survived += 1
				end
			end
		end
		local done = math.max(1, runs - failures)
		for _, unit in units do
			unit.Dealt = math.floor(unit.Dealt / done + 0.5)
			unit.Taken = math.floor(unit.Taken / done + 0.5)
			unit.Healed = math.floor(unit.Healed / done + 0.5)
			unit.Survived /= done
		end
		local artifactNames = {}
		for _, id in artifactIds do
			local artifact = ArtifactConfig.get(id)
			table.insert(artifactNames, if artifact then artifact.Name else id)
		end
		return {
			Mode = "Super",
			Boss = {
				Name = boss.Name,
				Species = boss.Species,
				Stars = boss.Stars,
				Skill = boss.Skill.Name,
				Level = setting.Level,
				Stats = bossStats,
				Power = BrainrotStats.powerOf(bossStats),
				Artifacts = artifactNames,
			},
			Difficulty = setting.Name,
			MyPower = myPower,
			Skills = input.Skills ~= false,
			Runs = runs,
			Failures = failures,
			Wins = wins,
			AvgSeconds = math.floor(seconds / done * 10 + 0.5) / 10,
			AvgTurns = math.floor(turns / done * 10 + 0.5) / 10,
			FastestWin = fastest,
			SlowestWin = slowest,
			BossDealt = math.floor(bossDealt / done + 0.5),
			BossHpLeft = if losses > 0 then bossLeft / losses else nil,
			Units = units,
		}
	end

	---------------------------------------------------------------- Portal da Masmorra

	-- Descidas da masmorra como o DungeonService (11/12/2026, pedido do usuário): sempre Fights lutas no total (5000),
	-- descida atrás de descida; formação 1 = Tanque, 2 = Lutador, 3 = Assassino; Vida passa de sala em sala, quem cai
	-- fica caído, vitória cura a cura por sala; depois de cada Guardião as cartas do jogo (DungeonRules.rollOffer) e o
	-- simulador escolhe como um jogador (chooseCard). Sem subir de nível no meio.
	-- Cartas: quão longe foram as descidas que pegaram cada uma (média e máximo) e quantas salas a mais que as descidas
	-- que chegaram no mesmo Guardião sem ela (dungeonReport).
	-- Session (site): cada chamada luta até Step lutas e guarda o resto aqui; a última devolve o relatório
	local dungeonSessions: { [string]: any } = {}
	local DUNGEON_MIN_RUNS = 5 -- descidas com a carta (e comparáveis) para ela entrar no ranking

	local function dungeonCardInfo(key: string)
		local DungeonConfig = requireGame("shared/Config/DungeonConfig")
		if key == "SecondChance" then
			return {
				Id = key,
				Name = "Chupa-cabra",
				Emoji = "👼",
				Target = "Run",
				Text = "O próximo que cair levanta",
			}
		end
		local card = DungeonConfig.card(key)
		if not card then
			return { Id = key, Name = key, Emoji = "❔", Target = "Run", Text = "" }
		end
		return { Id = key, Name = card.Name, Emoji = card.Emoji, Target = card.Target, Text = card.Text }
	end

	local function newDungeon(input: any)
		local DungeonConfig = requireGame("shared/Config/DungeonConfig")
		local difficulty = math.clamp(math.floor(tonumber(input.Difficulty) or 1), 1, #DungeonConfig.Difficulties)
		local bonuses = ownerBonuses(input.Skills ~= false)
		local members = {}
		for key, entry in (input.Teams and input.Teams.A) or {} do
			local slot = tonumber(key)
			if slot and slot >= 1 and slot <= #DungeonConfig.Roles and entry and entry.Species then
				if SpeciesConfig.get(entry.Species) then
					local spec = specOf(entry)
					spec.Size = (brainrotOf(entry) :: any).Size
					spec.Stats = {
						Hp = math.floor(spec.Stats.Hp * (1 + bonuses.Hp) + 0.5),
						Atk = math.floor(spec.Stats.Atk * (1 + bonuses.Atk) + 0.5),
						Spd = math.floor(spec.Stats.Spd * (1 + bonuses.Spd) + 0.5),
					}
					table.insert(members, {
						Slot = slot,
						Role = DungeonConfig.Roles[slot].Id,
						Spec = spec,
						Power = BrainrotStats.powerOf(spec.Stats),
						Row = {
							Slot = slot,
							Role = DungeonConfig.Roles[slot].Id,
							Species = spec.Species,
							Stars = spec.Stars,
							Mutation = spec.Mutation,
							MaxHp = spec.Stats.Hp,
							Atk = spec.Stats.Atk,
							Spd = spec.Stats.Spd,
							Fights = 0,
							Dealt = 0,
							Taken = 0,
							Healed = 0,
							Falls = 0,
						},
					})
				end
			end
		end
		table.sort(members, function(a, b)
			return a.Slot < b.Slot
		end)
		if #members == 0 then
			return nil, "Ponha pelo menos um brainrot na formação."
		end
		return {
			Difficulty = difficulty,
			Bonuses = bonuses,
			Members = members,
			Total = math.clamp(math.floor(tonumber(input.Fights) or 5000), 1, 100000),
			Seed = math.floor(tonumber(input.Seed) or 0),
			Rng = clock.Random.new(math.floor(tonumber(input.Seed) or 0) + 4242),
			Done = 0,
			Wins = 0,
			Descent = nil,
			Descents = 0,
			Deaths = {}, -- sala onde caiu → quantas descidas
			Finished = {}, -- descidas que caíram: { Depth = sala, Picks = carta → sala em que pegou }
			DepthSum = 0,
			Best = 0,
			Guardians = 0,
			RoomStats = {}, -- sala → { N, W }
			Cards = {}, -- chave → { Picks, Rarities = {} }
			Enemies = {}, -- espécie(+G) → linha
		}
	end

	-- Escolha da carta como um jogador faria (11/12/2026, pedido do usuário), em vez de ao acaso:
	-- 1) maior raridade primeiro (a raridade pesa mais que tudo abaixo);
	-- 2) Fonte sagrada nunca com a Vida média do time acima de 80% (caído conta 0);
	-- 3) Mãos pesadas combina com Vida (do time ou do Tanque) e vice-versa; Golpe certeiro só vale com crítico já pego;
	-- 4) aumento de stat antes do Mártir explosivo; entre stats da mesma raridade, Ataque > Velocidade > Vida.
	local RARITY_SCORE = { Common = 100, Rare = 200, Legendary = 300, Prismatic = 400 }
	local STAT_SCORE = { Atk = 30, Spd = 20, Hp = 10 }
	local function chooseCard(offer: { any }, descent: any, state: any, rng: any): any
		local DungeonConfig = requireGame("shared/Config/DungeonConfig")
		local cards = descent.Cards
		local hpSum = 0
		for i in state.Members do
			hpSum += descent.Hp[i] or 1
		end
		local hpAverage = hpSum / math.max(1, #state.Members)
		local hasCrit = (cards.TeamCrit or 0) > 0 or (cards.AssassinCrit or 0) > 0
		local hasHeavy = (cards.TankHeavyHands or 0) > 0
		local hasHp = (cards.TeamHp or 0) > 0 or (cards.TankHp or 0) > 0
		local best, bestScore = nil, -math.huge
		for _, entry in offer do
			local card = DungeonConfig.card(entry.Id)
			local score = RARITY_SCORE[entry.Rarity] or 0
			if card then
				if card.Kind == "FullHeal" and hpAverage > 0.8 then
					score -= 1000
				end
				if card.Kind == "Stat" then
					score += 20 + (STAT_SCORE[card.Stat] or 0)
				end
				if card.Id == "DeathBurst" then
					score -= 40
				end
				if card.Kind == "Revive" and entry.Revive then
					score += 60 -- levantar um caído vale mais que um bônus da mesma raridade
				end
				if card.Id == "TankHeavyHands" and hasHp then
					score += 50
				end
				if (card.Id == "TeamHp" or card.Id == "TankHp") and hasHeavy then
					score += 50
				end
				if card.Id == "TeamCritDamage" then
					score += if hasCrit then 50 else -60
				end
			end
			score += rng:NextNumber() -- empate = ao acaso
			if score > bestScore then
				best, bestScore = entry, score
			end
		end
		return best
	end

	local function dungeonStep(state: any, budget: number)
		local DungeonConfig = requireGame("shared/Config/DungeonConfig")
		local DungeonRules = requireGame("shared/Dungeon/DungeonRules")
		local BattleEngine = requireGame("server/Combat/BattleEngine")
		local difficulty = state.Difficulty
		local fought = 0
		while fought < budget and state.Done < state.Total do
			local descent = state.Descent
			if not descent then
				state.Descents += 1
				descent = {
					Room = 1,
					Hp = {}, -- índice do membro → fração (nil = cheia; 0 = caiu)
					Cards = {},
					Held = {}, -- chave da carta → sala do Guardião em que pegou a 1ª vez
					Seed = state.Seed + state.Descents * 104729 + 17,
				}
				state.Descent = descent
			end
			local room = descent.Room

			-- Seu time: quem está de pé, com as cartas (como o DungeonService.fightRoom)
			local specs, index = {}, {}
			for i, member in state.Members do
				if descent.Hp[i] ~= 0 then
					local spec = table.clone(member.Spec)
					local mult, effects, noSkill = DungeonRules.unitBonuses(descent.Cards, member.Role)
					if noSkill then
						spec.NoPassive = true -- Idade da pedra
						spec.Passive = ""
					end
					spec.Stats = {
						Hp = math.max(1, math.floor(member.Spec.Stats.Hp * mult.Hp + 0.5)),
						Atk = math.max(1, math.floor(member.Spec.Stats.Atk * mult.Atk + 0.5)),
						Spd = math.max(1, math.floor(member.Spec.Stats.Spd * mult.Spd + 0.5)),
					}
					local extras = {}
					for _, effect in state.Bonuses.Extras do
						table.insert(extras, table.clone(effect))
					end
					for _, effect in effects do
						table.insert(extras, effect)
					end
					local guardian = descent.Cards.Guardian or 0
					if guardian > 0 then
						table.insert(extras, {
							Type = "Revive",
							Percent = DungeonConfig.RevivePercent,
							Pool = "Guardian",
							PoolUses = guardian,
							Name = "Chupa-cabra",
							Silent = true,
						})
					end
					spec.ExtraEffects = extras
					local share = descent.Hp[i]
					if share then
						spec.StartHp = math.max(1, math.floor(share * spec.Stats.Hp + 0.5))
					end
					spec.Role = member.Role
					table.insert(specs, spec)
					table.insert(index, i)
				end
			end

			local enemies = DungeonRules.enemies(difficulty, room, descent.Seed)
			local foes = {}
			for _, enemy in enemies do
				local b = enemy.Brainrot
				table.insert(foes, {
					Species = b.Species,
					Passive = b.Passive,
					Level = b.Level,
					Stars = b.Stars,
					Mutation = b.Mutation,
					Stats = enemy.Stats,
					SpdTalent = b.Talents.Spd,
					ArtifactEffects = ArtifactConfig.effectsOf(b),
					Artifacts = ArtifactConfig.equipped(b),
					ExtraEffects = enemy.ExtraEffects,
					BossName = enemy.BossName,
					Scale = enemy.Scale,
					Size = enemy.Size,
				})
			end
			local options: { [string]: any } =
				{ Mode = "Dungeon", Floor = room, Seed = descent.Seed + room * 7 + state.Done }
			if (descent.Cards.Scarecrow or 0) > 0 then
				local dummy = DungeonConfig.Scarecrow
				local stats = dummy.Stats[difficulty] or dummy.Stats[#dummy.Stats]
				options.Dummy = {
					Species = dummy.Species,
					Passive = "",
					Level = 1,
					Stars = 0,
					Stats = { Hp = stats.Hp, Atk = 0, Spd = 0 },
					SpdTalent = 0,
					Scale = dummy.Scale,
					Shield = stats.Shield,
				}
			end
			local script = BattleEngine.run(specs, foes, options)
			local won = script.Result.Winner == "A"
			if won then
				-- Morreram juntos = derrota (igual ao jogo)
				local anyAlive = false
				for slot = 1, #specs do
					anyAlive = anyAlive or (script.Result.FinalHp[`A{slot}`] or 0) > 0
				end
				won = anyAlive
			end
			fought += 1
			state.Done += 1
			if won then
				state.Wins += 1
			end

			-- Contas: sala, cartas que tinha, dano de cada um
			local roomRow = state.RoomStats[room]
			if not roomRow then
				roomRow = { N = 0, W = 0 }
				state.RoomStats[room] = roomRow
			end
			roomRow.N += 1
			roomRow.W += if won then 1 else 0
			local tally = BattleDamage.tally(script)
			for slot, i in index do
				local row = state.Members[i].Row
				local key = `A{slot}`
				row.Fights += 1
				row.Dealt += tally.Dealt[key] or 0
				row.Taken += tally.Taken[key] or 0
				row.Healed += tally.Healed[key] or 0
			end
			local boss = DungeonConfig.isBossRoom(room)
			for slot, foe in foes do
				local key = if boss then `{foe.Species}#G` else foe.Species
				local row = state.Enemies[key]
				if not row then
					local species = SpeciesConfig.get(foe.Species)
					row = {
						Species = foe.Species,
						Name = species and species.Name or foe.Species,
						Rarity = species and species.Rarity or "",
						Guardian = boss,
						Fights = 0,
						Dealt = 0,
						Best = 0,
					}
					state.Enemies[key] = row
				end
				local dealt = tally.Dealt[`B{slot}`] or 0
				row.Fights += 1
				row.Dealt += dealt
				row.Best = math.max(row.Best, dealt)
			end

			-- Segunda chance gasta nesta luta
			local used = 0
			for _, event in script.Events do
				if event.T == "Revive" and event.Pool == "Guardian" and string.sub(event.U, 1, 1) == "A" then
					used += 1
				end
			end
			if used > 0 then
				descent.Cards.Guardian = math.max(0, (descent.Cards.Guardian or 0) - used)
			end
			-- Máquina de encolhimento: acúmulos do fim da luta (caiu = perde todos)
			local assassinKey = nil
			for slot, i in index do
				if state.Members[i].Role == "Assassin" then
					assassinKey = `A{slot}`
				end
			end
			DungeonRules.shrinkAfterFight(descent.Cards, script.Events, assassinKey)

			-- Vida depois da luta
			local heal = DungeonRules.healPerRoom(descent.Cards)
			for slot, i in index do
				local hp = script.Result.FinalHp[`A{slot}`] or 0
				local share = if hp > 0 then math.clamp(hp / math.max(1, specs[slot].Stats.Hp), 0, 1) else 0
				if won and share > 0 then
					share = math.min(1, share + heal)
				end
				if share <= 0 then
					share = 0
					state.Members[i].Row.Falls += 1
				end
				descent.Hp[i] = share
			end

			if not won then
				state.Deaths[room] = (state.Deaths[room] or 0) + 1
				state.DepthSum += room
				state.Best = math.max(state.Best, room)
				table.insert(state.Finished, { Depth = room, Picks = descent.Held })
				state.Descent = nil
			else
				descent.Room = room + 1
				state.Best = math.max(state.Best, room + 1)
				if boss then
					state.Guardians += 1
					-- Cartas do jogo e a escolhida pelo chooseCard (como um jogador)
					local alive, fallen, fallenPower = {}, nil, -1
					for i, member in state.Members do
						if descent.Hp[i] == 0 then
							if member.Power > fallenPower then
								fallen, fallenPower = i, member.Power
							end
						else
							alive[member.Role] = true
						end
					end
					local rng = state.Rng
					local offer = DungeonRules.rollOffer(
						clock.Random.new(descent.Seed + room * 104729),
						{ Cards = descent.Cards, RoleAlive = alive, Fallen = fallen and tostring(fallen) or nil }
					)
					-- Escolha dupla (Prismática): pickCount cartas da mesma escolha, a pega sai da lista
					local pool = table.clone(offer)
					local took = 0
					local offerHeal = 0 -- Fonte sagrada pega nesta escolha: cura também quem reviver depois
					local picks = DungeonConfig.pickCount(descent.Cards) -- pega agora só vale na próxima escolha
					while #pool > 0 and took < picks do
						local entry = chooseCard(pool, descent, state, rng)
						table.remove(pool, table.find(pool, entry))
						took += 1
						local card = DungeonConfig.card(entry.Id)
						local key = entry.Id
						if card then
							local value = DungeonRules.cardValue(card, entry.Rarity, descent.Cards)
							if card.Kind == "Revive" then
								local target = entry.Revive and tonumber(entry.Revive)
								if target and descent.Hp[target] == 0 then
									descent.Hp[target] = math.min(
										1,
										DungeonConfig.RevivePercent
											+ DungeonRules.healPerRoom(descent.Cards)
											+ offerHeal
									)
								else
									key = "SecondChance"
									descent.Cards.Guardian =
										math.min(DungeonConfig.SecondChanceMax, (descent.Cards.Guardian or 0) + 1)
								end
							elseif card.Kind == "FullHeal" then
								offerHeal += value
								for i in state.Members do
									if descent.Hp[i] ~= 0 then
										descent.Hp[i] = math.min(1, (descent.Hp[i] or 1) + value)
									end
								end
							else
								local total = (descent.Cards[card.Id] or 0) + value
								descent.Cards[card.Id] = if card.Cap then math.min(card.Cap, total) else total
							end
							local cardRow = state.Cards[key]
							if not cardRow then
								cardRow = { Picks = 0, Rarities = {} }
								state.Cards[key] = cardRow
							end
							cardRow.Picks += 1
							cardRow.Rarities[entry.Rarity] = (cardRow.Rarities[entry.Rarity] or 0) + 1
							descent.Held[key] = descent.Held[key] or room
						end
					end
				end
			end
		end
	end

	local function dungeonReport(state: any)
		local DungeonConfig = requireGame("shared/Config/DungeonConfig")
		local done = math.max(1, state.Done)
		local finished = state.Descents - (if state.Descent then 1 else 0)
		local cards = {}
		-- Quão longe cada carta te levou (11/12/2026, pedido do usuário): sala em que caíram as descidas que pegaram ela
		-- (média e máximo). "Salas a mais" = cada descida com ela comparada com as que TAMBÉM venceram o Guardião em que
		-- ela foi pega e não tinham ela até ali (carta pega tarde só existe em descida que já foi longe; sem isso ela
		-- pareceria melhor do que é)
		local baselineCache: { [string]: number | false } = {}
		local function baseline(key: string, room: number): number?
			local cacheKey = `{key}@{room}`
			local cached = baselineCache[cacheKey]
			if cached == nil then
				local sum, n = 0, 0
				for _, other in state.Finished do
					local at = other.Picks[key]
					if other.Depth > room and (at == nil or at > room) then
						sum += other.Depth
						n += 1
					end
				end
				cached = if n > 0 then sum / n else false
				baselineCache[cacheKey] = cached
			end
			return if cached then cached :: number else nil
		end
		for key, row in state.Cards do
			local runs, depthSum, maxDepth = 0, 0, 0
			local compared, gain, without = 0, 0, 0
			for _, finishedRun in state.Finished do
				local at = finishedRun.Picks[key]
				if at then
					runs += 1
					depthSum += finishedRun.Depth
					maxDepth = math.max(maxDepth, finishedRun.Depth)
					local base = baseline(key, at)
					if base then
						compared += 1
						gain += finishedRun.Depth - base
						without += base
					end
				end
			end
			local info = dungeonCardInfo(key)
			info.Picks = row.Picks
			info.Rarities = row.Rarities
			info.Runs = runs -- descidas que caíram tendo pego a carta
			info.AvgDepth = if runs > 0 then depthSum / runs else nil
			info.MaxDepth = if runs > 0 then maxDepth else nil
			info.Gain = if compared > 0 then gain / compared else nil -- salas a mais que quem chegou ali sem ela
			info.Without = if compared > 0 then without / compared else nil -- sala média de quem chegou ali sem ela
			info.Compared = compared
			info.Enough = compared >= DUNGEON_MIN_RUNS
			table.insert(cards, info)
		end
		-- Cartas que nenhuma descida pegou (14/12/2026, pedido do usuário: a Máquina de encolhimento "às vezes não
		-- aparece"): carta rara oferecida poucas vezes; mais lutas = mais descidas = aparecem
		local missing = {}
		for _, card in DungeonConfig.Cards do
			if card.Kind ~= "Revive" and not state.Cards[card.Id] then
				table.insert(missing, { Id = card.Id, Name = card.Name, Emoji = card.Emoji, Target = card.Target })
			end
		end
		-- Ranking: as com descidas o bastante, pelas salas a mais; depois as com poucas descidas
		table.sort(cards, function(a, b)
			if a.Enough ~= b.Enough then
				return a.Enough
			end
			if a.Enough then
				return (a.Gain or 0) > (b.Gain or 0)
			end
			return a.Runs > b.Runs
		end)
		local enemies = {}
		for _, row in state.Enemies do
			row.Avg = math.floor(row.Dealt / math.max(1, row.Fights) + 0.5)
			row.Dealt = math.floor(row.Dealt + 0.5)
			row.Best = math.floor(row.Best + 0.5)
			table.insert(enemies, row)
		end
		table.sort(enemies, function(a, b)
			return a.Dealt > b.Dealt
		end)
		local team = {}
		for _, member in state.Members do
			local row = table.clone(member.Row)
			row.Dealt = math.floor(row.Dealt + 0.5)
			row.Taken = math.floor(row.Taken + 0.5)
			row.Healed = math.floor(row.Healed + 0.5)
			table.insert(team, row)
		end
		local deaths = {}
		for room, count in state.Deaths do
			table.insert(deaths, { Room = room, Count = count })
		end
		table.sort(deaths, function(a, b)
			return a.Room < b.Room
		end)
		local rooms = {}
		for room, row in state.RoomStats do
			table.insert(rooms, { Room = room, Fights = row.N, Wins = row.W })
		end
		table.sort(rooms, function(a, b)
			return a.Room < b.Room
		end)
		local entry = DungeonConfig.Difficulties[state.Difficulty]
		return {
			Mode = "Dungeon",
			Done = true,
			Difficulty = state.Difficulty,
			DifficultyName = entry.Name,
			Fights = state.Done,
			Wins = state.Wins,
			WinRate = state.Wins / done,
			Descents = finished,
			Unfinished = state.Descent and state.Descent.Room or nil, -- a última descida ainda de pé quando as lutas acabaram
			AvgDepth = if finished > 0 then state.DepthSum / finished else nil,
			Best = state.Best,
			Guardians = state.Guardians,
			Deaths = deaths,
			Rooms = rooms,
			Cards = cards,
			MissingCards = missing,
			Enemies = enemies,
			Team = team,
		}
	end

	local function runDungeon(input: any)
		assert(clock, "relógio de mentira faltando (runtime.clock)")
		local session = if type(input.Session) == "string" then input.Session else nil
		local state = session and dungeonSessions[session]
		if not state then
			local made, problem = newDungeon(input)
			if not made then
				return { Error = problem }
			end
			state = made
			if session then
				dungeonSessions[session] = state
			end
		end
		local step = if session then math.clamp(math.floor(tonumber(input.Step) or 100), 1, 5000) else state.Total
		local ok, err = pcall(dungeonStep, state, step)
		if not ok then
			if session then
				dungeonSessions[session] = nil
			end
			return { Error = tostring(err) }
		end
		if state.Done < state.Total then
			return { Mode = "Dungeon", Done = false, Fights = state.Done, Total = state.Total }
		end
		if session then
			dungeonSessions[session] = nil
		end
		return dungeonReport(state)
	end

	local function run(input: any)
		if input.Mode == "Pinata" then
			return runPinata(input)
		elseif input.Mode == "Tower" then
			return runTower(input)
		elseif input.Mode == "Dungeon" then
			return runDungeon(input)
		elseif input.Mode == "Super" then
			return runSuper(input)
		end
		return runFights(input)
	end

	return { data = dumpData, run = run }
end
]=]
local hostLoad = ...
local function load(source, name, env)
	if hostLoad then
		return hostLoad(source, name, env)
	end
	-- No navegador o luau-web não tem loadstring: a página passa o compilador dele como __compile
	local compile = __compile or loadstring
	local fn, err = compile(source, name)
	if not fn then
		error(err)
	end
	setfenv(fn, setmetatable(env, { __index = getfenv(1) }))
	return fn
end
local function tool(name)
	return load(SOURCES["tools/" .. name], name, {})()
end

local Runtime = tool("runtime")
local Polyfill = tool("polyfill")
local Json = tool("json")
local makeSim = tool("simcore")

local files, dirs = {}, {}
for path in SOURCES do
	if string.sub(path, 1, 4) == "src/" then
		files[path] = true
		local dir, name = string.match(path, "^(.*)/([^/]+)$")
		while dir do
			local list = dirs[dir]
			if not list then
				list = {}
				dirs[dir] = list
			end
			if not table.find(list, name) then
				table.insert(list, name)
			end
			name = string.match(dir, "([^/]+)$")
			dir = string.match(dir, "^(.*)/[^/]+$")
		end
	end
end

local globals = {}
for key, value in Polyfill do
	globals[key] = value
end
local runtime = Runtime.new({
	files = files,
	dirs = dirs,
	read = function(path)
		return SOURCES[path]
	end,
	load = load,
	globals = globals,
})
local Sim = makeSim(runtime.require, runtime.clock)

-- call("data") / call("run", textoJSON) → texto JSON (erro vira { Error = ... })
return function(command, text)
	local ok, result = pcall(function()
		if command == "data" then
			return Sim.data()
		elseif command == "run" then
			return Sim.run(Json.decode(text))
		end
		return { Error = "comando desconhecido: " .. tostring(command) }
	end)
	if not ok then
		return Json.encode({ Error = tostring(result) })
	end
	return Json.encode(result)
end