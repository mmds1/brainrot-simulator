--[[
	cli.luau — roda o simulador no terminal com o Lune (https://lune-org.github.io/docs), sem navegador.
	Baixe engine.luau e cli.luau para a mesma pasta e, NELA:

		lune run cli.luau data                    → espécies, artefatos, raridades... (JSON)
		lune run cli.luau run '{"Runs":100,"Teams":{...}}'
		lune run cli.luau run pedido.json         → o pedido num arquivo

	Formato do pedido e da resposta: API.md.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local command = process.args[1] or "data"
local text = process.args[2] or ""
if command == "run" and string.sub(text, 1, 1) ~= "{" and fs.isFile(text) then
	text = fs.readFile(text)
end

local engine = luau.load(fs.readFile("engine.luau"), { debugName = "engine" })
local call = engine(function(source: string, name: string, env: { [string]: any })
	return luau.load(source, { debugName = name, environment = env })
end)
print(call(command, text))
