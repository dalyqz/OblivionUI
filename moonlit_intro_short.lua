---Moonlit intro (short). Run this file to play it, double click skips it.
---The pictures are taken from moonlit_intro_short.pack in the executor's workspace folder, or downloaded once from the repo.
---Moonlit can pass options in getgenv().MoonlitIntro: Music (true or false), MusicVolume and IsReady.
local MoonlitIntro = { playing = false }

-- Constants.
local PACK_FILE = "moonlit_intro_short.pack"
local REPO_URL = "https://raw.githubusercontent.com/dalyqz/OblivionUI/main/"
local MUSIC_FILE = "Shadow_Wizard_Money_Gang_english_us.mp3"
local PACK_URL = REPO_URL .. PACK_FILE
local PACK_MAGIC = "MOONLIT4"
local CACHE_FOLDER = "Moonlit/intro_short_v4"
local FOCAL = 869.04
local STAR_COUNT = 360
local SHUTTER = 0.55 / 30
local PRELOAD_TIME = 1.6
local READY_TIMEOUT = 12
local MAX_STEP = 1 / 24
local LOAD_TIMEOUT = 20
local STALL_TIMEOUT = 8
local MUSIC_TIMEOUT = 15
local MUSIC_FOLDER = "Moonlit/music"
local DOUBLE_CLICK_TIME = 0.4
local DOUBLE_CLICK_RANGE = 45

-- Services.
local httpService = game:GetService("HttpService")
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local userInputService = game:GetService("UserInputService")

local floor, sqrt, exp, clamp, min, max = math.floor, math.sqrt, math.exp, math.clamp, math.min, math.max
local cos, sin, ceil = math.cos, math.sin, math.ceil
local WHITE = Color3.new(1, 1, 1)
local DISC_FILL = 0.97

-- Where the drawing sits inside the small pictures: x, y, width, height. Around it is an empty border.
local GLOW = { 48, 48, 160, 160 }
local STREAK = { 64, 16, 128, 32 }
local METEOR = { 8, 3, 1008, 90 }

---Load the manifest (tracks and file list), unpacking the layers the first time.
---@param isCancelled function
---@param onProgress function
---@return table?, string?
local function getManifest(isCancelled, onProgress)
	local manifestPath = CACHE_FOLDER .. "/manifest.json"
	local pack = isfile(PACK_FILE) and readfile(PACK_FILE) or nil
	if pack and pack:sub(1, 8) ~= PACK_MAGIC then
		pack = nil
	end
	if isfile(manifestPath) then
		local text = readfile(manifestPath)
		-- A newer pack in the workspace folder replaces what was unpacked before.
		if not pack or pack:sub(13, 12 + #text) == text then
			return httpService:JSONDecode(text)
		end
	end

	if not pack then
		local response = request({ Url = PACK_URL .. "?v=" .. os.time(), Method = "GET" })
		pack = response.Body
		if response.StatusCode ~= 200 or pack:sub(1, 8) ~= PACK_MAGIC then
			return nil, PACK_FILE .. " is not in the workspace folder or the repo (HTTP " .. tostring(response.StatusCode) .. ")"
		end
	end

	local folder = ""
	for part in CACHE_FOLDER:gmatch("[^/]+") do
		folder = folder == "" and part or folder .. "/" .. part
		if not isfolder(folder) then
			makefolder(folder)
		end
	end

	local length = string.unpack("<I4", pack, 9)
	local text = pack:sub(13, 12 + length)
	local manifest, offset = httpService:JSONDecode(text), 13 + length
	for index, file in ipairs(manifest.files) do
		if isCancelled() then
			return nil
		end
		if offset + file[2] - 1 > #pack then
			return nil, PACK_FILE .. " is incomplete, download it again"
		end
		writefile(CACHE_FOLDER .. "/" .. file[1], pack:sub(offset, offset + file[2] - 1))
		offset += file[2]
		if index % 6 == 0 then
			onProgress(index / #manifest.files)
			task.wait()
		end
	end
	-- Written last, so an interrupted unpack starts over next time.
	writefile(manifestPath, text)
	return manifest
end

local function smooth(from, to, value)
	local t = clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

---Create an instance with properties, the parent goes last.
---@param className string
---@param parent Instance
---@param properties table
---@return Instance
local function create(className, parent, properties)
	local object = Instance.new(className)
	for key, value in pairs(properties) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

---Build the scene. Coordinates are in a 1280 x 720 picture, scaled to the screen while drawing.
---@param root Instance
---@param manifest table
---@return table
local function createScene(root, manifest)
	local tracks = manifest.tracks
	local scene = {}
	local scale, centerX, centerY, screenX, screenY = 1, 0, 0, 0, 0
	local rng = Random.new(21)

	-- Layers are only kept in memory around the time they are on screen.
	local loader = create("Frame", root, { BackgroundTransparency = 1, Size = UDim2.fromOffset(8, 8), ZIndex = -5 })
	create("Frame", root, { BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = -4 })
	local files, assets = {}, {}
	for _, file in ipairs(manifest.files) do
		files[file[1]:match("^[^.]+")] = { path = CACHE_FOLDER .. "/" .. file[1], from = file[3], to = file[4] }
	end

	local function asset(name)
		if not assets[name] then
			assets[name] = getcustomasset(files[name].path)
		end
		return assets[name]
	end

	local function image(name, zIndex, properties)
		local object = create("ImageLabel", root, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = name and asset(name) or "",
			ImageTransparency = 1,
			Visible = false,
			ZIndex = zIndex,
		})
		for key, value in pairs(properties or {}) do
			object[key] = value
		end
		return object
	end

	local function show(object, alpha)
		local visible = alpha > 0.004
		if object.Visible ~= visible then
			object.Visible = visible
		end
		if visible then
			object.ImageTransparency = 1 - min(alpha, 1)
		end
		return visible
	end

	-- Roblox rounds positions and sizes to whole pixels, which makes slow things step. So the label sits on whole
	-- pixels with some room around it, and the picture inside it is moved by the fraction that is left.
	local function place(object, x, y, width, height, area, angle)
		local px, py = centerX + (x - 640) * scale, centerY + (y - 360) * scale
		local w, h = max(width * scale, 4), max(height * scale, 2)
		local labelWidth, labelHeight = ceil(w / 2) * 2 + 4, ceil(h / 2) * 2 + 2
		local cx, cy = floor(px + 0.5), floor(py + 0.5)
		local dx, dy = px - cx, py - cy
		if angle then
			local c, n = cos(angle), sin(angle)
			dx, dy = dx * c + dy * n, dy * c - dx * n
			object.Rotation = math.deg(angle)
		end
		local unitX, unitY = area[3] / w, area[4] / h
		object.Position, object.Size = UDim2.fromOffset(cx, cy), UDim2.fromOffset(labelWidth, labelHeight)
		object.ImageRectSize = Vector2.new(labelWidth * unitX, labelHeight * unitY)
		object.ImageRectOffset = Vector2.new(area[1] + area[3] / 2 - (labelWidth / 2 + dx) * unitX, area[2] + area[4] / 2 - (labelHeight / 2 + dy) * unitY)
	end

	-- The same for big pictures, which are also cut off at the edges of the screen.
	local function placeExact(object, left, top, width, height, sheetX, sheetY, sheetWidth, sheetHeight)
		local x0, y0 = centerX + (left - 640) * scale, centerY + (top - 360) * scale
		local w, h = width * scale, height * scale
		local x1, y1 = clamp(floor(x0 + 0.5), 0, screenX), clamp(floor(y0 + 0.5), 0, screenY)
		local x2, y2 = clamp(floor(x0 + w + 0.5), 0, screenX), clamp(floor(y0 + h + 0.5), 0, screenY)
		if x2 - x1 < 1 or y2 - y1 < 1 then
			object.Visible = false
			return
		end
		object.Position, object.Size = UDim2.fromOffset(x1, y1), UDim2.fromOffset(x2 - x1, y2 - y1)
		object.ImageRectOffset = Vector2.new(sheetX + clamp((x1 - x0) / w, 0, 1) * sheetWidth, sheetY + clamp((y1 - y0) / h, 0, 1) * sheetHeight)
		object.ImageRectSize = Vector2.new(min((x2 - x1) / w, 1) * sheetWidth, min((y2 - y1) / h, 1) * sheetHeight)
	end

	-- A light streak between two points.
	local function streak(object, x1, y1, x2, y2, thickness, alpha)
		if not show(object, alpha) then
			return
		end
		local dx, dy = x2 - x1, y2 - y1
		place(object, (x1 + x2) / 2, (y1 + y2) / 2, sqrt(dx * dx + dy * dy) + thickness * 1.3, thickness, STREAK, math.atan2(dy, dx))
	end

	-- Tracks hold one value for every 1/30 second. A curve through four of them keeps the speed even.
	local function curve(p, a, b, n, mix)
		return a + 0.5 * mix * (b - p + mix * (2 * p - 5 * a + 4 * b - n + mix * (3 * (a - b) + n - p)))
	end

	local function at(track, t)
		local position = clamp(t * 30, 0, #track - 1.001)
		local index = floor(position)
		local a, b, mix = track[index + 1], track[index + 2], position - index
		local before, after = track[index] or a, track[index + 3] or b
		if type(a) == "number" then
			return curve(before, a, b, after, mix)
		end
		local result = table.create(#a)
		for key = 1, #a do
			result[key] = curve(before[key], a[key], b[key], after[key], mix)
		end
		return result
	end

	-- A body that is behind the camera has no size. Nothing may be mixed with such a value.
	local function bodyAt(track, t)
		local index = floor(clamp(t * 30, 0, #track - 1.001))
		for near = index, index + 3 do
			local value = track[near]
			if value and value[3] == 0 then
				return { 0, 0, 0 }
			end
		end
		return at(track, t)
	end

	local function wide(name, zIndex)
		local corner = Vector2.zero
		return { image(name .. "0", zIndex, { AnchorPoint = corner }), image(name .. "1", zIndex, { AnchorPoint = corner }) }
	end

	local function drawWide(pair, x, y, width, height, alpha)
		for side = 1, 2 do
			if show(pair[side], alpha) then
				placeExact(pair[side], x - width / 2 + (side - 1) * width / 2, y - height / 2, width / 2, height, 0, 0, 1024, 1024)
			end
		end
	end

	-- Far to near: deep field, galaxy, sky, bodies, star tunnel, title.
	local deep = wide("deep", 1)
	local galaxies = {}
	for index, info in ipairs(tracks.gal) do
		galaxies[index] = { gui = image("galaxies", 2, { ImageRectSize = Vector2.new(256, 256) }), info = info, area = { info[5] % 3 * 341 + 42, info[5] // 3 * 341 + 42, 256, 256 } }
	end
	local plateLabels = {}
	for index = 1, 4 do
		plateLabels[index] = image(nil, 2, { AnchorPoint = Vector2.zero })
	end
	local dust = {}
	for index = 1, 3 do
		dust[index] = { dots = wide("dots", 5), rays = wide("rays", 5) }
		for side = 1, 2 do
			dust[index].rays[side].ImageColor3 = Color3.fromRGB(208, 224, 255)
		end
	end
	local skyDust, haze = wide("dots", 3), image("haze", 3, { AnchorPoint = Vector2.zero, ImageColor3 = Color3.fromRGB(196, 208, 255) })
	local skyStars = {}
	for index, info in ipairs(tracks.sky) do
		skyStars[index] = { gui = image("glow", 3, { ImageColor3 = Color3.new(min(info[5], 1), min(info[6], 1), min(info[7], 1)) }), info = info }
	end
	local tunnel = {}
	for index = 1, STAR_COUNT do
		local angle, radius = rng:NextNumber(0, 6.283), 0.35 + 21 * rng:NextNumber() ^ 0.62
		local cool = rng:NextNumber()
		tunnel[index] = {
			gui = image("streak", 6, { ImageColor3 = cool < 0.6 and Color3.fromRGB(205, 226, 255) or cool < 0.85 and WHITE or Color3.fromRGB(255, 224, 180) }),
			x = math.cos(angle) * radius, y = math.sin(angle) * radius * 0.7, z = rng:NextNumber(0, 60), power = 0.3 + 1.1 * rng:NextNumber() ^ 3,
		}
	end
	local tunnelGlow = image("glow", 5, { ImageColor3 = Color3.fromRGB(165, 195, 255) })

	local sun, sunLine = image("sun", 4, { AnchorPoint = Vector2.zero }), image("glow", 3, { ImageColor3 = Color3.fromRGB(255, 220, 165) })
	local ghosts = {}
	for index, info in ipairs({ { 0.35, 60, 0.1, Color3.fromRGB(255, 160, 90) }, { -0.35, 110, 0.07, Color3.fromRGB(110, 180, 255) }, { -0.75, 190, 0.05, Color3.fromRGB(130, 255, 180) } }) do
		ghosts[index] = { gui = image("glow", 8, { ImageColor3 = info[4] }), info = info }
	end
	local saturn = image("saturn", 4, { AnchorPoint = Vector2.zero })

	local function round(object)
		create("UICorner", object, { CornerRadius = UDim.new(1, 0) })
		return object
	end
	local jupiter, mars = round(image("jupiter", 4)), round(image("mars", 4))
	local air = image("air", 5, { AnchorPoint = Vector2.zero })
	local earths = { round(image("earth00", 4)), round(image("earth00", 4)) }
	local moonGlow, moon = image("glow", 4, { ImageColor3 = Color3.fromRGB(215, 225, 245) }), round(image("moon00", 4))

	-- The word.
	local title, glowBox, letters, titleGlows = tracks.title, tracks.title.g, {}, {}
	for index, rect in ipairs(title.r) do
		for which, name in ipairs({ "titleglow", "title" }) do
			local label = image(name, 8 + which, { AnchorPoint = Vector2.zero });
			(which == 1 and titleGlows or letters)[index] = label
		end
	end
	local wordGlow = image("titleglow", 8, { AnchorPoint = Vector2.zero, ImageColor3 = Color3.fromRGB(170, 200, 255) })
	local meteors, sparks = {}, {}
	for index, info in ipairs(tracks.met) do
		local color = Color3.new(info.c[1], info.c[2], info.c[3])
		local meteor = { info = info, points = info.p, count = #info.p / 2, lines = {}, tail = {} }
		for line = 1, meteor.count - 1 do
			meteor.lines[line] = image("streak", 10, { ImageColor3 = color })
		end
		for part = 1, 12 do
			meteor.tail[part] = image("streak", 11, { ImageColor3 = color:Lerp(WHITE, exp(-part / 4)) })
		end
		meteor.streak = image("meteor", 11, { ImageColor3 = color:Lerp(WHITE, 0.45) })
		meteor.glow = image("glow", 11, { ImageColor3 = color })
		meteor.core = image("glow", 12, { ImageColor3 = WHITE })
		meteors[index] = meteor
		for _ = 1, 16 do
			table.insert(sparks, {
				gui = image("glow", 11, { ImageColor3 = color }), meteor = meteor, start = info.t + tracks.fly * 0.8 + rng:NextNumber() * tracks.trace,
				x = rng:NextNumber(-40, 40), y = rng:NextNumber(-34, 26), life = rng:NextNumber(0.3, 0.85), size = rng:NextNumber(3, 7),
			})
		end
	end

	local function meteorAt(meteor, t)
		local info, points = meteor.info, meteor.points
		local fly = clamp((t - info.t) / tracks.fly, 0, 1)
		if fly < 1 then
			local a, b, c = (1 - fly) ^ 2, 2 * fly * (1 - fly), fly * fly
			return info.a[1] * a + info.b[1] * b + points[1] * c, info.a[2] * a + info.b[2] * b + points[2] * c, 0
		end
		local trace = clamp((t - info.t - tracks.fly) / tracks.trace, 0, 1)
		trace = trace * trace * (3 - 2 * trace) * 0.35 + trace * 0.65
		local position = trace * (meteor.count - 1)
		local index = min(floor(position), meteor.count - 2)
		local mix = position - index
		return points[index * 2 + 1] + (points[index * 2 + 3] - points[index * 2 + 1]) * mix, points[index * 2 + 2] + (points[index * 2 + 4] - points[index * 2 + 2]) * mix, position
	end

	---Register every picture with Roblox up front, a few per frame, so nothing has to stop for it later.
	function scene.prepare(isCancelled)
		local count = 0
		for name in pairs(files) do
			asset(name)
			count += 1
			if count % 6 == 0 then
				task.wait()
				if isCancelled() then
					return
				end
			end
		end
	end

	local held = {}
	---Load what is needed soon and drop what is over. Returns whether everything for this moment is there.
	function scene.load(t)
		local ready, started = true, 0
		for name, file in pairs(files) do
			local label = held[name]
			if t > file.to + 0.3 then
				if label then
					label:Destroy()
					held[name] = nil
				end
			elseif file.from - PRELOAD_TIME <= t then
				if not label and (started < 1 or t <= 0 or file.from <= t) then
					started += 1
					label = create("ImageLabel", loader, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = asset(name) })
					held[name] = label
				end
				if file.from <= t + 0.05 and not (label and label.IsLoaded) then
					ready = false
				end
			end
		end
		return ready
	end

	local function setImage(object, name)
		local id = asset(name)
		if object.Image ~= id then
			object.Image = id
		end
	end

	local function drawPlates(t)
		local fade, current = at(tracks.fb, t), nil
		for index, plate in ipairs(tracks.plates) do
			if plate.t <= t then
				current = index
			end
		end
		for slot = 1, 4 do
			local index = current and current + (slot - 1) // 2
			local side = (slot - 1) % 2
			local plate = index and tracks.plates[index]
			local alpha = 0
			if plate and side < plate.n and fade > 0 then
				-- The next plate fades in over the one that is being zoomed.
				alpha = slot <= 2 and fade or fade * smooth(0, 1, (t - tracks.plates[current].t) / (plate.t - tracks.plates[current].t))
			end
			local label = plateLabels[slot]
			if show(label, alpha) then
				setImage(label, ("mw%02d_%d"):format(index - 1, side))
				label.ZIndex = slot <= 2 and 2 or 3
				local position = clamp(t * 30 - plate.a, 0, #plate.m - 1.001)
				local step = floor(position)
				local a, b, mix = plate.m[step + 1], plate.m[step + 2] or plate.m[step + 1], position - step
				local sx, ox = a[1] + (b[1] - a[1]) * mix, a[2] + (b[2] - a[2]) * mix
				local sy, oy = a[3] + (b[3] - a[3]) * mix, a[4] + (b[4] - a[4]) * mix
				local box = plate.box
				local width = box[3] / plate.n
				placeExact(label, (box[1] + side * width) * sx + ox, box[2] * sy + oy, width * sx, box[4] * sy, 0, 0, 1024, 1024)
			end
		end
	end

	local function drawTunnel(t, moment)
		local strength, z0, z1 = at(tracks.ws, t), at(tracks.zs, t), at(tracks.zs, t + 1 / 30)
		local speed = max(z1 - z0, 0) * 30
		local fast = min(speed * SHUTTER * 1.2, 1)
		for index, layer in ipairs(dust) do
			local phase = (z0 * 0.0125 + index / 3) % 1
			local size = 0.62 / (1 - 0.74 * phase)
			local alpha = strength * math.sin(phase * math.pi) ^ 1.1
			drawWide(layer.dots, 640, 360, 1280 * size * 1.25, 720 * size * 1.25, alpha * (1 - 0.75 * fast))
			drawWide(layer.rays, 640, 360, 1280 * size * 1.25, 720 * size * 1.25, alpha * fast)
		end
		if show(tunnelGlow, strength * fast * (moment < 12 and 0.34 or 0.12)) then
			place(tunnelGlow, 640, 360, 1000, 1000, GLOW)
		end
		local earth, moonBody = bodyAt(tracks.body.earth, t), bodyAt(tracks.body.moon, t)
		for _, star in ipairs(tunnel) do
			local z = (star.z - z0) % 60
			local alpha = strength * star.power * smooth(60, 38, z) * smooth(0.3, 1.4, z) * 1.6 * smooth(8, 170, sqrt(star.x * star.x + star.y * star.y) * FOCAL / max(z, 0.3))
			if alpha > 0.01 and z > 0.3 then
				local near, far = FOCAL / z, FOCAL / (z + speed * SHUTTER)
				local x1, y1 = 640 + star.x * near, 360 - star.y * near
				if moment > 10 and ((x1 - earth[1]) ^ 2 + (y1 - earth[2]) ^ 2 < earth[3] ^ 2 or (x1 - moonBody[1]) ^ 2 + (y1 - moonBody[2]) ^ 2 < moonBody[3] ^ 2) then
					alpha = 0
				end
				streak(star.gui, 640 + star.x * far, 360 - star.y * far, x1, y1, clamp(1.9 + 24 / z * star.power, 1.9, 9), alpha)
			else
				show(star.gui, 0)
			end
		end
	end

	local function drawSystem(t, moment)
		local fade = at(tracks.fc, t)
		local rotation, horizon, body = at(tracks.rot, t), at(tracks.cy, t), {}
		for name, track in pairs(tracks.body) do
			body[name] = bodyAt(track, t)
		end

		local function project(x, y, z)
			local depth = rotation[7] * x + rotation[8] * y + rotation[9] * z
			if depth < 0.05 then
				return nil
			end
			return 640 + (rotation[1] * x + rotation[2] * y + rotation[3] * z) / depth * FOCAL, horizon - (rotation[4] * x + rotation[5] * y + rotation[6] * z) / depth * FOCAL
		end

		local hazeX, hazeY = project(tracks.hazeD[1], tracks.hazeD[2], tracks.hazeD[3])
		if show(haze, hazeX and fade * 0.7 or 0) then
			placeExact(haze, hazeX - (2119) / 2, hazeY - (1060) / 2, 2119, 1060, 0, 0, 1024, 512)
		end
		drawWide(skyDust, hazeX or 640, hazeY or 360, 2900, 1630, fade * 0.3)
		for _, star in ipairs(skyStars) do
			local info = star.info
			local x, y = project(info[1], info[2], info[3])
			local alpha = 0
			if fade > 0 and x and x > -350 and x < 1630 and y > -40 and y < 760 then
				alpha = fade * min(0.5 + info[4], 1)
				for name, spot in pairs(body) do
					if (x - spot[1]) ^ 2 + (y - spot[2]) ^ 2 < (spot[3] * (name == "saturn" and 1.3 or 1) + 1) ^ 2 then
						alpha = 0
					end
				end
			end
			if show(star.gui, alpha) then
				place(star.gui, x, y, 7 + 12 * info[4], 7 + 12 * info[4], GLOW)
			end
		end

		local sunSpot = body.sun
		local sunX, sunY, sunRadius = sunSpot[1], sunSpot[2], sunSpot[3]
		local seen = sunRadius > 0 and moment < 11 and fade * (0.35 + 0.65 * smooth(-420, 60, min(sunX, 1280 - sunX))) or 0
		if show(sun, seen) then
			local size = max(sunRadius, 2.2) / tracks.sunR * 2
			placeExact(sun, sunX - (size) / 2, sunY - (size) / 2, size, size, 0, 0, 1024, 1024)
		end
		if show(sunLine, seen * 0.6) then
			place(sunLine, sunX, sunY, 1300 + sunRadius * 18, 13 + sunRadius * 0.12, GLOW)
		end
		for _, ghost in ipairs(ghosts) do
			local info = ghost.info
			if show(ghost.gui, seen * info[3] * smooth(9.9, 10.4, moment)) then
				place(ghost.gui, 640 + (sunX - 640) * info[1], 360 + (sunY - 360) * info[1], info[2], info[2], GLOW)
			end
		end

		if show(saturn, body.sat[3] > 0 and moment < 10.8 and fade or 0) then
			placeExact(saturn, body.sat[1] - (body.sat[3] * 5) / 2, body.sat[2] - (body.sat[3] * 5) / 2, body.sat[3] * 5, body.sat[3] * 5, 0, 0, 1024, 1024)
		end
		local function disc(object, spot, alpha, size, offsetX, offsetY)
			if show(object, spot[3] > 0 and alpha or 0) then
				-- Never cut off at the screen edge, the round mask follows the whole label.
				local radius = max(spot[3] * scale, 1)
				local across = max(floor(radius / DISC_FILL) * 2 - 2, 2)
				local px, py = centerX + (spot[1] - 640) * scale, centerY + (spot[2] - 360) * scale
				local cx, cy = floor(px + 0.5), floor(py + 0.5)
				local unit = size * DISC_FILL / (radius * 2)
				object.Position, object.Size = UDim2.fromOffset(cx, cy), UDim2.fromOffset(across, across)
				object.ImageRectSize = Vector2.new(across * unit, across * unit)
				object.ImageRectOffset = Vector2.new((offsetX or 0) + size / 2 - (across / 2 + px - cx) * unit, (offsetY or 0) + size / 2 - (across / 2 + py - cy) * unit)
			end
		end
		disc(jupiter, body.jup, moment > 8.6 and moment < 11.3 and fade or 0, 1024)
		disc(mars, body.mars, moment > 8.8 and moment < 12.1 and fade or 0, 512)

		local earth = body.earth
		local showEarth = moment > 10.6 and moment < 14.9 and earth[3] > 0
		if show(air, showEarth and 1 - 0.9 * smooth(13.75, 14.15, moment) or 0) then
			placeExact(air, earth[1] - (earth[3] * 2 / 0.76) / 2, earth[2] - (earth[3] * 2 / 0.76) / 2, earth[3] * 2 / 0.76, earth[3] * 2 / 0.76, 0, 0, 512, 512)
		end
		local first = 1
		for index, time in ipairs(tracks.earthT) do
			if time <= t then
				first = index
			end
		end
		local second = min(first + 1, #tracks.earthT)
		local mix = second > first and clamp((t - tracks.earthT[first]) / (tracks.earthT[second] - tracks.earthT[first]), 0, 1) or 0
		if showEarth then
			setImage(earths[1], ("earth%02d"):format(first - 1))
			setImage(earths[2], ("earth%02d"):format(second - 1))
		end
		disc(earths[1], earth, showEarth and 1 or 0, 1024)
		disc(earths[2], earth, showEarth and mix or 0, 1024)

		local moonSpot = body.moon
		local showMoon = moment > 11.5 and moonSpot[3] > 0
		if showMoon then
			local index = clamp(floor((t - tracks.moonT[1]) * tracks.moonT[2]), 0, tracks.moonT[3] - 1)
			setImage(moon, ("moon%02d"):format(index // 4))
			disc(moon, { moonSpot[1], moonSpot[2], max(moonSpot[3], 1.6) }, 1, 512, index % 2 * 512, index % 4 // 2 * 512)
		else
			show(moon, 0)
		end
		if show(moonGlow, showMoon and 0.3 * smooth(4, 60, moonSpot[3]) or 0) then
			place(moonGlow, moonSpot[1], moonSpot[2], moonSpot[3] * 4.6, moonSpot[3] * 4.6, GLOW)
		end
	end

	local function drawTitle(t)
		local allDone = 0
		for index, rect in ipairs(title.r) do
			local finished = tracks.done[index]
			allDone = max(allDone, finished)
			local alpha = smooth(finished - tracks.trace * 0.75, finished + 0.25, t)
			local flash = t > finished - 0.25 and smooth(finished - 0.25, finished, t) * exp(-max(t - finished, 0) / 0.25) or 0
			if show(letters[index], alpha) then
				placeExact(letters[index], rect[1], title.y, rect[2], title.h, (rect[1] - title.x) * 2, 0, rect[2] * 2, 256)
			end
			if show(titleGlows[index], flash * 0.9) then
				placeExact(titleGlows[index], rect[1], glowBox[2], rect[2], glowBox[4], (rect[1] - glowBox[1]) * glowBox[5] / glowBox[3], 0, rect[2] * glowBox[5] / glowBox[3], glowBox[6])
			end
		end
		if show(wordGlow, 0.62 * smooth(allDone - 1, allDone + 0.4, t)) then
			placeExact(wordGlow, glowBox[1], glowBox[2], glowBox[3], glowBox[4], 0, 0, glowBox[5], glowBox[6])
		end

		for _, meteor in ipairs(meteors) do
			local info = meteor.info
			local age = t - info.t
			local alive = age > 0 and age < tracks.fly + tracks.trace + 0.3
			local fade = 1 - smooth(tracks.fly + tracks.trace, tracks.fly + tracks.trace + 0.3, age)
			local x, y, progress = meteorAt(meteor, t)
			local flying = age < tracks.fly
			if show(meteor.core, alive and fade or 0) then
				place(meteor.core, x, y, 36, 36, GLOW)
			end
			if show(meteor.glow, alive and fade * 0.75 or 0) then
				place(meteor.glow, x, y, 128, 128, GLOW)
			end

			-- In flight it is one long streak, on the letters the tail bends along.
			if show(meteor.streak, alive and (1 - smooth(tracks.fly * 0.92, tracks.fly * 1.18, age)) or 0) then
				local px, py = meteorAt(meteor, t - 0.03)
				local now = flying and t or info.t + tracks.fly
				local hx, hy = meteorAt(meteor, now)
				px, py = meteorAt(meteor, now - 0.03)
				local angle = math.atan2(hy - py, hx - px)
				local length = min(sqrt((hx - px) ^ 2 + (hy - py) ^ 2) * 8, 480)
				place(meteor.streak, hx - math.cos(angle) * length * 0.44, hy - math.sin(angle) * length * 0.44, length, 46, METEOR, angle)
			end
			for part, line in ipairs(meteor.tail) do
				local x1, y1 = meteorAt(meteor, max(t - (part - 1) * 0.014, info.t + tracks.fly))
				local x2, y2 = meteorAt(meteor, max(t - part * 0.014, info.t + tracks.fly))
				streak(line, x2, y2, x1, y1, 7 * exp(-part / 9), alive and not flying and fade * exp(-part / 5) or 0)
			end

			local trace = (age - tracks.fly) / tracks.trace
			local points = meteor.points
			for index, line in ipairs(meteor.lines) do
				local alpha = 0
				if trace > 0 and trace < 2 and index <= progress then
					local since = (progress - index) / meteor.count * tracks.trace + max(trace - 1, 0) * tracks.trace
					alpha = (0.5 + 0.5 * exp(-since / 0.2)) * (1 - smooth(0.9, 1.9, trace))
				end
				if alpha > 0 and not line.Visible then
					streak(line, points[index * 2 - 1], points[index * 2], points[index * 2 + 1], points[index * 2 + 2], 3.4, alpha)
				else
					show(line, alpha)
				end
			end
		end
		for _, spark in ipairs(sparks) do
			local age = t - spark.start
			local alpha = age > 0 and age < spark.life and 1 - age / spark.life or 0
			if show(spark.gui, alpha) then
				local x, y = meteorAt(spark.meteor, spark.start)
				place(spark.gui, x + spark.x * age, y + spark.y * age + 48 * age * age, spark.size, spark.size, GLOW)
			end
		end
	end

	local lastTitle = false
	---Draw one moment of the flight.
	function scene.draw(t)
		screenX, screenY = root.AbsoluteSize.X, root.AbsoluteSize.Y
		-- Fill the screen, but on very wide ones don't crop the Moon.
		scale = max(screenX / 1280, screenY / 720)
		if screenX / screenY > 16 / 9 then
			scale = min(scale, screenY / 720 * 1.06)
		end
		centerX, centerY = screenX / 2, screenY / 2

		local fade, flown = at(tracks.fa, t), at(tracks.za, t)
		local size = 1 + flown * 0.35 / 190
		drawWide(deep, 640, 360, 1420 * size, 799 * size, fade)
		local speed = (at(tracks.za, t + 1 / 30) - flown) * 30
		for _, galaxy in ipairs(galaxies) do
			local info, gui = galaxy.info, galaxy.gui
			local z = (info[3] - flown) % 240
			local alpha = fade * smooth(240, 170, z) * smooth(0.6, 5, z) * (1 - 0.5 * min(speed / 90, 1))
			if alpha > 0.004 then
				local near = FOCAL / z
				local x, y, across = 640 + info[1] * near, 360 - info[2] * near, info[4] * near * 1.5
				if x > -400 and x < 1680 and y > -300 and y < 1020 and show(gui, alpha) then
					-- Motion blur: pulled out along the way it flies.
					local far = FOCAL / (z + speed * SHUTTER)
					local dx, dy = info[1] * (near - far), info[2] * (near - far)
					local blur = sqrt(dx * dx + dy * dy)
					-- The blur takes over bit by bit, a galaxy must not suddenly turn.
					local visible = min(across * scale / 7, 1)
					across = max(across, 7 / scale)
					gui.ImageTransparency = 1 - alpha * visible
					place(gui, x - dx / 2, y + dy / 2, across + blur * 0.6, across, galaxy.area)
				else
					show(gui, 0)
				end
			else
				show(gui, 0)
			end
		end

		drawPlates(t)
		local moment = at(tracks.clock, t)
		drawTunnel(t, moment)
		if moment > 7.9 then
			drawSystem(t, moment)
		end
		if moment > 15.5 or lastTitle then
			lastTitle = true
			drawTitle(t)
		end
	end

	return scene
end

local function isAudio(data)
	local first, second = data:byte(1, 2)
	return data:sub(1, 3) == "ID3" or data:sub(1, 4) == "OggS" or (first == 255 and second ~= nil and second >= 224)
end

---Find the song: the workspace folder, then the copy from an earlier run, then the repo.
---@param file string
---@return string?, string?
local function getMusicPath(file)
	if isfile(file) then
		return file
	end
	local name = file:match("[^/\\]+$") or file
	local cached = MUSIC_FOLDER .. "/" .. name
	if isfile(cached) then
		return cached
	end

	local response = request({ Url = REPO_URL .. httpService:UrlEncode(name) .. "?v=" .. os.time(), Method = "GET" })
	if response.StatusCode ~= 200 or not isAudio(response.Body) then
		return nil, name .. " is not in the repo or the workspace folder (HTTP " .. tostring(response.StatusCode) .. ")"
	end
	for _, folder in ipairs({ "Moonlit", MUSIC_FOLDER }) do
		if not isfolder(folder) then
			makefolder(folder)
		end
	end
	writefile(cached, response.Body)
	return cached
end

---Get the music Moonlit asked for ready in the background. The intro also runs fine without it.
---@param options table
---@return table
local function prepareMusic(options)
	local music = { done = false, sound = nil }
	-- On means the song from the repo. A file name still works for a different song.
	local file = options.Music == true and MUSIC_FILE or options.Music
	if type(file) ~= "string" or file == "" then
		music.done = true
		return music
	end
	task.spawn(function()
		local success, reason = pcall(function()
			local path, problem = getMusicPath(file)
			if not path then
				error(problem, 0)
			end
			if music.cancelled then
				return
			end
			music.sound = create("Sound", game:GetService("SoundService"), { Name = "MoonlitIntroMusic", SoundId = getcustomasset(path), Volume = options.MusicVolume or 1 })
			-- Loaded before the film starts, or the song would come in late.
			local started = os.clock()
			while not music.cancelled and not music.sound.IsLoaded and os.clock() - started < 5 do
				task.wait()
			end
		end)
		if not success then
			warn("[Moonlit intro] No music: " .. tostring(reason))
		end
		music.done = true
	end)
	return music
end

---Play the intro and yield until it is over or skipped.
---@return boolean, string?
function MoonlitIntro.play()
	if MoonlitIntro.playing then
		return false, "already playing"
	end
	MoonlitIntro.playing = true

	local options = getgenv and getgenv().MoonlitIntro
	options = type(options) == "table" and options or {}
	local connections, skipped, music = {}, false, prepareMusic(options)
	local screenGui = create("ScreenGui", gethui and gethui() or playersService.LocalPlayer.PlayerGui, {
		Name = "MoonlitIntro",
		DisplayOrder = 2147483647,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	-- A button, so clicks don't reach the game behind it.
	local backdrop = create("TextButton", screenGui, {
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		Text = "",
	})
	local screen = create("Frame", backdrop, {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 1,
	})
	local cover = create("Frame", backdrop, {
		BackgroundColor3 = Color3.new(),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	})
	local hint = create("TextLabel", backdrop, {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		FontFace = Font.fromEnum(Enum.Font.Montserrat),
		Position = UDim2.new(1, -28, 1, -22),
		Size = UDim2.fromOffset(460, 24),
		Text = "Double click to skip",
		TextColor3 = Color3.fromRGB(225, 232, 245),
		TextSize = 16,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 3,
	})

	local function tween(object, duration, goal)
		local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		local result = tweenService:Create(object, info, goal)
		result:Play()
		return result
	end

	local function setHint(text)
		hint.Text = text and text .. "   |   Double click to skip" or "Double click to skip"
	end

	local function cleanUp()
		options.Playing = false
		music.cancelled = true
		if music.sound then
			music.sound:Destroy()
		end
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		screenGui:Destroy()
		MoonlitIntro.playing = false
	end

	local lastTime, lastPosition = 0, Vector3.zero
	table.insert(connections, userInputService.InputBegan:Connect(function(input)
		local isPress = input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		if not isPress then
			return
		end
		local now = os.clock()
		if now - lastTime <= DOUBLE_CLICK_TIME and (input.Position - lastPosition).Magnitude <= DOUBLE_CLICK_RANGE then
			skipped = true
		end
		lastTime, lastPosition = now, input.Position
	end))

	tween(backdrop, 0.5, { BackgroundTransparency = 0 })
	tween(hint, 1.2, { TextTransparency = 0.35 })

	local function isSkipped()
		return skipped
	end
	local done, manifest, reason = pcall(getManifest, isSkipped, function(progress)
		setHint(("Preparing the intro, only once: %d%%"):format(progress * 100))
	end)
	setHint(nil)
	if not done then
		manifest, reason = nil, manifest
	end

	if manifest and not skipped then
		cover.BackgroundTransparency = 0
		screen.Visible = true
		local scene = createScene(screen, manifest)
		scene.prepare(isSkipped)
		local started, ready = os.clock(), false
		while not skipped and not ready and os.clock() - started < LOAD_TIMEOUT do
			ready = scene.load(0)
			task.wait()
		end

		-- Building the UI freezes the game for moments, so the film starts when Moonlit is done.
		local waitedSince = os.clock()
		setHint(options.IsReady and not options.IsReady() and "Loading Moonlit" or nil)
		while not skipped and options.IsReady and not options.IsReady() and os.clock() - waitedSince < READY_TIMEOUT do
			task.wait()
		end

		while ready and not skipped and not music.done and os.clock() - waitedSince < MUSIC_TIMEOUT do
			task.wait()
		end

		setHint(nil)
		if ready and not skipped then
			local t, lastMoved, step = 0, os.clock(), 1 / 60
			options.Playing = true
			if music.done and music.sound then
				music.sound:Play()
			end
			while not skipped and t < manifest.tracks["end"] do
				-- A late layer pauses the flight instead of leaving a hole.
				local loaded = scene.load(t)
				if loaded then
					scene.draw(t)
					cover.BackgroundTransparency = smooth(0, 0.35, t)
					lastMoved = os.clock()
				elseif os.clock() - lastMoved > STALL_TIMEOUT then
					reason = "the pictures stopped loading"
					break
				end
				local delta = runService.RenderStepped:Wait()
				-- Follow the frame time softly: uneven frames would show as shaking, and a hitch must not skip ahead.
				step += (min(delta, MAX_STEP) - step) * 0.2
				if loaded then
					t += step
				end
			end
		elseif not skipped then
			reason = "the executor or Roblox could not load the pictures"
		end
	end

	-- To black, then reveal the game.
	tween(hint, 0.3, { TextTransparency = 1 })
	if music.sound then
		tween(music.sound, skipped and 0.6 or 1.1, { Volume = 0 })
	end
	tween(cover, skipped and 0.3 or 0.6, { BackgroundTransparency = 0 }).Completed:Wait()
	screen.Visible = false
	tween(cover, 0.5, { BackgroundTransparency = 1 })
	tween(backdrop, 0.5, { BackgroundTransparency = 1 }).Completed:Wait()
	cleanUp()

	if reason then
		warn("[Moonlit intro] " .. tostring(reason))
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Moonlit intro", Text = tostring(reason), Duration = 12 })
		end)
		return false, reason
	end
	return true
end

MoonlitIntro.play()

return MoonlitIntro
