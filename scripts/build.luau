local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local module = roblox.Instance.new("ModuleScript")
module.Name = "ChromaCues"
module.Source = fs.readFile("src/ChromaCues.luau")
fs.writeFile("ChromaCues.rbxm", roblox.serializeModel({ module }))

local pluginScript = roblox.Instance.new("Script")
pluginScript.Name = "ChromaCuesPlugin"
pluginScript.Source = fs.readFile("src/ChromaCues.plugin.luau")
module.Parent = pluginScript

local client = roblox.Instance.new("LocalScript")
client.Name = "ChromaCuesClient"
client.Source = fs.readFile("src/ChromaCuesClient.client.luau")
client.Disabled = true
client.Parent = pluginScript
fs.writeFile("ChromaCuesPlugin.rbxm", roblox.serializeModel({ pluginScript }))
