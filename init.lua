local waywall = require("waywall")
local helpers = require("waywall.helpers")
local scene = require("waywork.scene").SceneManager.new(waywall)
local modes = require("waywork.modes").ModeManager.new(waywall)
--local requests = require("lib.requests")
local json = require("lib.dkjson")

local user = "jootw"
local path = "/home/" .. user .. "/.config/waywall/"
local bot_jar = "bot/bot.jar"

local config = {
	input = {
		layout = "us, ru",
		repeat_rate = 30,
		repeat_delay = 300,
		options = "grp:win_space_toggle, caps:none",

		remaps = {
			["m5"] = "RightShift",
			["m4"] = "F3",

			["1"] = "y",
			["2"] = "u",
			["3"] = "i",
			["4"] = "o",
			["5"] = "p",

			["kp1"] = "1",
			["kp2"] = "2",
			["kp3"] = "3",
			["kp4"] = "4",
			["kp5"] = "5",
			["kp6"] = "6",
			["kp7"] = "7",
			["kp8"] = "8",
			["kp9"] = "9",
			["kp0"] = "0",

			["grave"] = "0",
			["delete"] = "1",
			["end"] = "2",
			["pagedown"] = "3",
			["insert"] = "4",
			["home"] = "5",
			["pageup"] = "6",
		},

		sensitivity = 4.0,
		confine_pointer = false,
	},
	theme = {
		background = "#000000",--"#28181cff"
		ninb_anchor = "right",
	},
}

local function exec(cmd)
	local handle = io.popen(cmd)
	local result = handle:read("*l")
	handle:close()
	return result
end

local scene_nil = {
	kind = "mirror",
	options = {
		src = { x = 0, y = 0, w = 0, h = 0 },
		dst = { x = 0, y = 0, w = 0, h = 0 },
	},
	groups = { "wide", "thin", "tall" },
}

-- BOT --
local function bot_running()
	return exec("pgrep -f '.*" .. bot_jar .. ".*'") ~= nil
end

local function run_bot()
	waywall.exec("java -Dawt.useSystemAAFontSettings=on -jar " .. path .. bot_jar)
	--update_overlay()
end
-- END --

-- UNUSED --
local function request_bot_api()
	local sh_raw = requests.get("http://localhost:52533/api/v1/stronghold")
    local blind_raw = requests.get("http://localhost:52533/api/v1/blind")
    local boat_raw = requests.get("http://localhost:52533/api/v1/boat")

    -- Prefer the library’s decoder
    local sh_ok, sh_parsed = pcall(sh.json)
    local blind_ok, blind_parsed = pcall(blind.json)
    local boat_ok, boat_parsed = pcall(boat.json)

    sh_info = sh_ok and sh_parsed or nil
    blind_info = blind_ok and blind_parsed or nil
    boat_info = boat_ok and boat_parsed or nil
end

local function update_overlay()
	scene:enable_group("bot", false)
	scene:enable_group("bot", true)
end

scene:register("bot.bg", {
	kind = "image",
	path = path .. "bot/bg.png",
	options = {

	}
})
-- END --

-- WIDE --
modes:define("wide", {
	width = 2560,
	height = 400,
	on_enter = function()
	end,
	on_exit = function()
	end,
})
-- END --

-- THIN --
scene:register("thin.e", {
	kind = "mirror",
	options = {
		src = { x = 0, y = 37, w = 80, h = 9 },
		dst = { x = 1580, y = 200, w = (80 * 11), h = (9 * 11) },
		color_key = { input = "#dddddd", output = "#dddddd" },
	},
	groups = { "thin" },
})

scene:register("thin.pie", {
	kind = "mirror",
	options = {
		src = { x = 60, y = 1180, w = 340, h = 248 },
		dst = { x = 1500, y = 350, w = (340 * 2), h = (248 * 2) },
	},
	groups = { "thin" },
})

modes:define("thin", {
	width = 400,
	height = 1600,
	on_enter = function()
		scene:enable_group("thin", true)
	end,
	on_exit = function()
		scene:enable_group("thin", false)
	end,
})
-- END --

-- TALL --
scene:register("tall.zoom", {
	kind = "mirror",
	options = {
		src = { x = (384 - 34) / 2, y = (16384 - 34) / 2, w = 34, h = 34 },
		dst = { x = 0, y = (1600 - (34 * 32)) / 2, w = (34 * 32), h = (34 * 32) },
	},
	groups = { "tall" },
})

scene:register("tall.overlay", {
	kind = "image",
	path = path .. "assets/tall/overlay.png",
	options = {
		dst = { x = ((2560 - 384) / 2 - 1024) / 2, y = (1600 - 1080) / 2, w = 1024, h = 1080 },
	},
	groups = { "tall" },
})

modes:define("tall", {
	width = 384,
	height = 16384,
	on_enter = function()
		scene:enable_group("tall", true)
		waywall.set_sensitivity(0.04)
		waywall.show_floating(true)
	end,
	on_exit = function()
		scene:enable_group("tall", false)
		waywall.set_sensitivity(0)
		waywall.show_floating(false)
	end,
})
-- END --

config.actions = {
	["*-C"] = function()
		if not waywall.get_key("F3") then
			return false
		end
		waywall.press_key("C")
	end,

	["Ctrl-R"] = function()
		modes:toggle("wide")
	end,

	["Ctrl-F"] = function()
		modes:toggle("thin")
	end,

	["Ctrl-T"] = function()
		modes:toggle("tall")
		if not bot_running() then
			run_bot()
		end
	end,

	["*-m1"] = function()
		if waywall.get_key("RightShift") then
			waywall.press_key("F3")
		else
			return false
		end
	end,
}

last_state = nil
waywall.listen("state", function()
    local temp = last_state
    last_state = waywall.state()
    if temp.screen == "inworld" then
        return
    end
    if last_state.screen ~= "inworld" then
        return
    end
	if not bot_running() then
		run_bot()
		--update_overlay()
	end
end);

return config
