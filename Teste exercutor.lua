--!nocheck
--[[
  DELTA PURPLEX v3  |  LocalScript único
  - Botão de imagem arrastável (preso à tela, posição salva)
  - Páginas: Home • Executor (com Guia Luau) • Hub (ScriptBlox por ID do jogo) • Config • Console
  - Temas e idiomas (PT / EN / ES)
  Tecla extra: RightShift abre/fecha
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local LogService = game:GetService("LogService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("DeltaPurplex") then playerGui.DeltaPurplex:Destroy() end

------------------------------------------------------------------
-- CONFIGURAÇÃO RÁPIDA
------------------------------------------------------------------
local LOGO_IMAGE = ""   -- ex: "rbxassetid://123456789"  (imagem do botão que abre a GUI)
local BTN_SIZE = 46

------------------------------------------------------------------
-- DADOS SALVOS (arquivo se existir writefile; senão memória da sessão)
------------------------------------------------------------------
local FILE = "DeltaPurplex.json"
shared.DeltaPurplexMem = shared.DeltaPurplexMem or {}
local data = shared.DeltaPurplexMem
pcall(function()
	if isfile and readfile and isfile(FILE) then
		local d = HttpService:JSONDecode(readfile(FILE))
		if type(d) == "table" then for k, v in pairs(d) do data[k] = v end end
	end
end)

local S = {
	notifications = true, antiAfk = true, hidePatched = true, onlyVerified = false, showKey = true,
	robloxConsole = true, deltaConsole = true,
}
for k, v in pairs(type(data.settings) == "table" and data.settings or {}) do if S[k] ~= nil then S[k] = v end end
local langCode = data.lang or "pt"
local themeId = data.theme or "purple"
local btnPos = { x = 0.5, y = 0.03 }
if type(data.btn) == "table" then btnPos.x = tonumber(data.btn.x) or 0.5; btnPos.y = tonumber(data.btn.y) or 0.03 end
local saved = type(data.saved) == "table" and data.saved or {}
local tabs = (type(data.tabs) == "table" and #data.tabs > 0) and data.tabs
	or { { name = "script1.lua", text = "-- Delta Purplex\nprint(\"oii\")" } }
local cur, tabCount = 1, #tabs

local dirty = false
local function persist() dirty = true end
local function flush()
	dirty = false
	data.tabs, data.saved, data.settings, data.lang, data.theme, data.btn = tabs, saved, S, langCode, themeId, btnPos
	if writefile then
		pcall(writefile, FILE, HttpService:JSONEncode({ tabs = tabs, saved = saved, settings = S, lang = langCode, theme = themeId, btn = btnPos }))
	end
end

------------------------------------------------------------------
-- TEMAS
------------------------------------------------------------------
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local THEMES = {
	{ id = "purple", names = { pt = "Roxo Neon", en = "Neon Purple", es = "Morado Neón" },
		bg = rgb(18, 13, 32), panel = rgb(33, 25, 58), panel2 = rgb(48, 38, 82), line = rgb(112, 92, 178),
		text = rgb(255, 255, 255), muted = rgb(198, 190, 228), accent = rgb(168, 85, 247) },
	{ id = "ocean", names = { pt = "Oceano", en = "Ocean", es = "Océano" },
		bg = rgb(9, 19, 34), panel = rgb(17, 35, 60), panel2 = rgb(27, 52, 88), line = rgb(70, 125, 190),
		text = rgb(255, 255, 255), muted = rgb(185, 205, 230), accent = rgb(0, 140, 240) },
	{ id = "matrix", names = { pt = "Matrix", en = "Matrix", es = "Matrix" },
		bg = rgb(6, 18, 12), panel = rgb(13, 34, 24), panel2 = rgb(21, 52, 38), line = rgb(60, 150, 100),
		text = rgb(235, 255, 240), muted = rgb(160, 215, 185), accent = rgb(24, 176, 92) },
	{ id = "sunset", names = { pt = "Pôr do Sol", en = "Sunset", es = "Atardecer" },
		bg = rgb(30, 14, 12), panel = rgb(52, 27, 22), panel2 = rgb(75, 40, 30), line = rgb(180, 105, 70),
		text = rgb(255, 255, 255), muted = rgb(235, 200, 185), accent = rgb(240, 110, 30) },
	{ id = "rose", names = { pt = "Rosa Neon", en = "Neon Pink", es = "Rosa Neón" },
		bg = rgb(30, 10, 24), panel = rgb(54, 20, 44), panel2 = rgb(80, 30, 66), line = rgb(185, 80, 150),
		text = rgb(255, 255, 255), muted = rgb(240, 190, 225), accent = rgb(236, 64, 160) },
	{ id = "amoled", names = { pt = "AMOLED", en = "AMOLED", es = "AMOLED" },
		bg = rgb(0, 0, 0), panel = rgb(14, 14, 18), panel2 = rgb(26, 26, 32), line = rgb(78, 78, 95),
		text = rgb(255, 255, 255), muted = rgb(170, 170, 185), accent = rgb(0, 170, 230) },
	{ id = "light", names = { pt = "Claro", en = "Light", es = "Claro" },
		bg = rgb(236, 232, 250), panel = rgb(250, 248, 255), panel2 = rgb(230, 224, 247), line = rgb(160, 145, 212),
		text = rgb(28, 20, 48), muted = rgb(98, 88, 134), accent = rgb(124, 58, 237),
		ok = rgb(20, 150, 80), warn = rgb(185, 115, 0), err = rgb(210, 40, 70) },
}
for _, t in ipairs(THEMES) do
	t.ok = t.ok or rgb(100, 235, 160); t.warn = t.warn or rgb(255, 205, 100); t.err = t.err or rgb(255, 105, 130)
end
local function findTheme(id) for _, t in ipairs(THEMES) do if t.id == id then return t end end return THEMES[1] end
local theme = findTheme(themeId)

------------------------------------------------------------------
-- IDIOMAS  (para adicionar outro: copie um bloco, mude o código e traduza)
------------------------------------------------------------------
local LANGS = { { "pt", "Português" }, { "en", "English" }, { "es", "Español" } }
local STR = {
	pt = {
		exec_btn = "EXECUTAR", clear_btn = "LIMPAR", clip_btn = "EXECUTAR CLIPBOARD",
		net_title = "Rede", net_sub = "Informações do cliente",
		guide_title = "📚 Guia Luau", guide_sub = "Aprenda e copie exemplos prontos",
		copy = "COPIAR", open_editor = "ABRIR NO EDITOR", save = "SALVAR",
		menu_rename = "✏️  Renomear aba", menu_save = "💾  Salvar na Home", menu_copy = "📋  Copiar script", menu_close_others = "🗑  Fechar outras abas",
		rename_title = "Renomear aba", ph_filename = "Nome do arquivo", save_btn = "Salvar",
		home_search = "🔍  Buscar scripts...", upload = "ADICIONAR", delete = "EXCLUIR",
		home_empty = "Nenhum script salvo ainda.\nToque em ADICIONAR ou salve um pelo Hub/Executor.",
		upload_title = "Inserir detalhes", upload_desc = "Preencha os dados para adicionar seu script",
		ph_title = "Digite o título...", ph_script = "Cole seu script aqui...", add_script = "Adicionar script",
		hub_search = "🔍  Buscar scripts no ScriptBlox...", search_btn = "BUSCAR", verified = "VERIFICADO",
		views = "visualizações", universal_script = "Script Universal", loading = "⏳ Carregando do ScriptBlox...",
		hub_game = "Scripts para este jogo: %s (ID %s)", hub_game_name = "Nenhum script exato para o ID %s. Resultados por nome: %s",
		hub_universal = "Nada específico para este jogo. Mostrando scripts universais", hub_results = 'Resultados para "%s"',
		hub_page = "página %d/%d", hub_nothing = "Nada encontrado 👀",
		hub_fail = "⚠ Sem acesso ao ScriptBlox neste ambiente (HTTP bloqueado).", load_more = "Carregar mais",
		dl = "Baixando script...", dl_fail = "Não foi possível baixar o script",
		set_enabled = "Ativados", set_disabled = "Desativados", set_all = "Todos", set_search = "🔍  Buscar opções",
		opt_antiafk = "Anti AFK", opt_antiafk_d = "Evita ser expulso por inatividade.",
		opt_notif = "Notificações", opt_notif_d = "Mostra avisos rápidos na tela.",
		opt_hidepatched = "Ocultar Patched", opt_hidepatched_d = "Esconde scripts patcheados no Hub.",
		opt_verified = "Só Verificados", opt_verified_d = "Mostra apenas scripts verificados no Hub.",
		opt_key = "Scripts com Key", opt_key_d = "Mostra scripts que exigem sistema de key.",
		opt_lang = "Idioma", opt_lang_d = "Escolha o idioma da interface.",
		opt_theme = "Tema", theme_current = "Tema atual: %s",
		con_roblox_t = "Console do Roblox", con_roblox_d = "Mostra as saídas do console do ROBLOX neste menu.",
		con_delta_t = "Console do Delta", con_delta_d = "Mostra as saídas e entradas da API do Delta Purplex.",
		con_on = "Ativado", con_off = "Console desativado", con_search = "🔍  Filtrar logs...",
		lvl_all = "Tudo", lvl_info = "Info", lvl_warn = "Aviso", lvl_err = "Erro", con_lines = "%d linhas",
		con_clear = "LIMPAR", con_copy = "COPIAR",
		t_saved = "Salvo na Home", t_deleted = "Excluído", t_copied = "Copiado!", t_copy_na = "Copiar indisponível neste ambiente",
		t_empty = "O editor está vazio", t_syntax = "Erro de sintaxe", t_exec = "Executando...",
		t_fill = "Preencha título e script", t_maxtabs = "Máximo de 12 abas", t_theme = "Tema alterado", t_lang = "Idioma alterado",
		t_clip_na = "Clipboard indisponível neste ambiente",
		l_loaded = "Delta Purplex carregado - jogo: %s", l_load_ok = "loadstring disponível: scripts reais serão executados.",
		l_load_no = "Modo simulado: loadstring indisponível (apenas print/warn).", l_exec = "Executando script...",
		l_done = "Script executado com sucesso", l_syntax = "Erro de sintaxe",
		l_sim = "loadstring indisponível aqui. Somente linhas print/warn rodam.",
		rb_path = "Caminho (ex: ReplicatedStorage.RE.NomeDoRemote)", rb_args = 'Argumentos (ex: "Comprar", 5, true)',
		rb_fire = "FireServer (enviar)", rb_invoke = "InvokeServer (resposta)", rb_comment = "Remote gerado pelo Construtor",
	},
	en = {
		exec_btn = "EXECUTE", clear_btn = "CLEAR", clip_btn = "EXECUTE CLIPBOARD",
		net_title = "Network", net_sub = "Client status information",
		guide_title = "📚 Luau Guide", guide_sub = "Learn and copy ready examples",
		copy = "COPY", open_editor = "OPEN IN EDITOR", save = "SAVE",
		menu_rename = "✏️  Rename tab", menu_save = "💾  Save to Home", menu_copy = "📋  Copy script", menu_close_others = "🗑  Close other tabs",
		rename_title = "Rename tab", ph_filename = "File name", save_btn = "Save",
		home_search = "🔍  Search for scripts...", upload = "UPLOAD", delete = "DELETE",
		home_empty = "No saved scripts yet.\nTap UPLOAD or save one from the Hub/Executor.",
		upload_title = "Enter Details", upload_desc = "Fill in the details to add your script",
		ph_title = "Enter your title...", ph_script = "Paste your script here...", add_script = "Add Script",
		hub_search = "🔍  Search scripts on ScriptBlox...", search_btn = "SEARCH", verified = "VERIFIED",
		views = "Views", universal_script = "Universal Script", loading = "⏳ Loading from ScriptBlox...",
		hub_game = "Scripts for this game: %s (ID %s)", hub_game_name = "No exact script for ID %s. Results by name: %s",
		hub_universal = "Nothing specific for this game. Showing universal scripts", hub_results = 'Results for "%s"',
		hub_page = "page %d/%d", hub_nothing = "Nothing found 👀",
		hub_fail = "⚠ Can't reach ScriptBlox in this environment (HTTP blocked).", load_more = "Load more",
		dl = "Downloading script...", dl_fail = "Could not download the script",
		set_enabled = "Enabled", set_disabled = "Disabled", set_all = "All", set_search = "🔍  Search for options",
		opt_antiafk = "Anti AFK", opt_antiafk_d = "Prevents idle timeout kicks.",
		opt_notif = "Notifications", opt_notif_d = "Shows quick popups on screen.",
		opt_hidepatched = "Hide Patched", opt_hidepatched_d = "Hides patched scripts in the Hub.",
		opt_verified = "Verified Only", opt_verified_d = "Shows only verified scripts in the Hub.",
		opt_key = "Key Scripts", opt_key_d = "Shows scripts that require a key system.",
		opt_lang = "Language", opt_lang_d = "Choose the interface language.",
		opt_theme = "Theme", theme_current = "Current theme: %s",
		con_roblox_t = "Roblox Console", con_roblox_d = "Shows outputs from the ROBLOX console in this menu.",
		con_delta_t = "Delta Console", con_delta_d = "Shows output and input from the Delta Purplex API.",
		con_on = "Enabled", con_off = "Console disabled", con_search = "🔍  Filter logs...",
		lvl_all = "All", lvl_info = "Info", lvl_warn = "Warn", lvl_err = "Error", con_lines = "%d lines",
		con_clear = "CLEAR", con_copy = "COPY",
		t_saved = "Saved to Home", t_deleted = "Deleted", t_copied = "Copied!", t_copy_na = "Copy not available here",
		t_empty = "Editor is empty", t_syntax = "Syntax error", t_exec = "Executing...",
		t_fill = "Fill in title and script", t_maxtabs = "Maximum of 12 tabs", t_theme = "Theme changed", t_lang = "Language changed",
		t_clip_na = "Clipboard not available here",
		l_loaded = "Delta Purplex loaded - game: %s", l_load_ok = "loadstring available: real scripts will run.",
		l_load_no = "Simulated mode: loadstring unavailable (print/warn only).", l_exec = "Executing script...",
		l_done = "Script executed successfully", l_syntax = "Syntax error",
		l_sim = "loadstring is unavailable here. Only print/warn lines run.",
		rb_path = "Path (e.g. ReplicatedStorage.RE.RemoteName)", rb_args = 'Arguments (e.g. "Buy", 5, true)',
		rb_fire = "FireServer (send)", rb_invoke = "InvokeServer (reply)", rb_comment = "Remote generated by the Builder",
	},
	es = {
		exec_btn = "EJECUTAR", clear_btn = "LIMPIAR", clip_btn = "EJECUTAR PORTAPAPELES",
		net_title = "Red", net_sub = "Información del cliente",
		guide_title = "📚 Guía de Luau", guide_sub = "Aprende y copia ejemplos listos",
		copy = "COPIAR", open_editor = "ABRIR EN EDITOR", save = "GUARDAR",
		menu_rename = "✏️  Renombrar pestaña", menu_save = "💾  Guardar en Inicio", menu_copy = "📋  Copiar script", menu_close_others = "🗑  Cerrar otras pestañas",
		rename_title = "Renombrar pestaña", ph_filename = "Nombre del archivo", save_btn = "Guardar",
		home_search = "🔍  Buscar scripts...", upload = "AÑADIR", delete = "ELIMINAR",
		home_empty = "Aún no hay scripts guardados.\nToca AÑADIR o guarda uno desde el Hub/Ejecutor.",
		upload_title = "Ingresar detalles", upload_desc = "Completa los datos para añadir tu script",
		ph_title = "Escribe el título...", ph_script = "Pega tu script aquí...", add_script = "Añadir script",
		hub_search = "🔍  Buscar scripts en ScriptBlox...", search_btn = "BUSCAR", verified = "VERIFICADO",
		views = "vistas", universal_script = "Script Universal", loading = "⏳ Cargando desde ScriptBlox...",
		hub_game = "Scripts para este juego: %s (ID %s)", hub_game_name = "Ningún script exacto para el ID %s. Resultados por nombre: %s",
		hub_universal = "Nada específico para este juego. Mostrando scripts universales", hub_results = 'Resultados para "%s"',
		hub_page = "página %d/%d", hub_nothing = "No se encontró nada 👀",
		hub_fail = "⚠ Sin acceso a ScriptBlox en este entorno (HTTP bloqueado).", load_more = "Cargar más",
		dl = "Descargando script...", dl_fail = "No se pudo descargar el script",
		set_enabled = "Activados", set_disabled = "Desactivados", set_all = "Todos", set_search = "🔍  Buscar opciones",
		opt_antiafk = "Anti AFK", opt_antiafk_d = "Evita que te expulsen por inactividad.",
		opt_notif = "Notificaciones", opt_notif_d = "Muestra avisos rápidos en pantalla.",
		opt_hidepatched = "Ocultar Patched", opt_hidepatched_d = "Oculta scripts parcheados en el Hub.",
		opt_verified = "Solo Verificados", opt_verified_d = "Muestra solo scripts verificados en el Hub.",
		opt_key = "Scripts con Key", opt_key_d = "Muestra scripts que requieren sistema de key.",
		opt_lang = "Idioma", opt_lang_d = "Elige el idioma de la interfaz.",
		opt_theme = "Tema", theme_current = "Tema actual: %s",
		con_roblox_t = "Consola de Roblox", con_roblox_d = "Muestra las salidas de la consola de ROBLOX en este menú.",
		con_delta_t = "Consola de Delta", con_delta_d = "Muestra salidas y entradas de la API de Delta Purplex.",
		con_on = "Activado", con_off = "Consola desactivada", con_search = "🔍  Filtrar logs...",
		lvl_all = "Todo", lvl_info = "Info", lvl_warn = "Aviso", lvl_err = "Error", con_lines = "%d líneas",
		con_clear = "LIMPIAR", con_copy = "COPIAR",
		t_saved = "Guardado en Inicio", t_deleted = "Eliminado", t_copied = "¡Copiado!", t_copy_na = "Copiar no disponible aquí",
		t_empty = "El editor está vacío", t_syntax = "Error de sintaxis", t_exec = "Ejecutando...",
		t_fill = "Completa título y script", t_maxtabs = "Máximo de 12 pestañas", t_theme = "Tema cambiado", t_lang = "Idioma cambiado",
		t_clip_na = "Portapapeles no disponible aquí",
		l_loaded = "Delta Purplex cargado - juego: %s", l_load_ok = "loadstring disponible: se ejecutarán scripts reales.",
		l_load_no = "Modo simulado: loadstring no disponible (solo print/warn).", l_exec = "Ejecutando script...",
		l_done = "Script ejecutado con éxito", l_syntax = "Error de sintaxis",
		l_sim = "loadstring no está disponible aquí. Solo se ejecutan líneas print/warn.",
		rb_path = "Ruta (ej: ReplicatedStorage.RE.NombreDelRemote)", rb_args = 'Argumentos (ej: "Comprar", 5, true)',
		rb_fire = "FireServer (enviar)", rb_invoke = "InvokeServer (respuesta)", rb_comment = "Remote generado por el Constructor",
	},
}
local function tr(k, ...)
	local s = (STR[langCode] and STR[langCode][k]) or STR.en[k] or k
	if select("#", ...) > 0 then
		local ok, r = pcall(string.format, s, ...)
		if ok then return r end
	end
	return s
end

------------------------------------------------------------------
-- SISTEMA DE BINDS (tema + idioma) E CRIAÇÃO DE OBJETOS
-- Valores "@chave" = cor do tema | "$chave" = texto traduzido
------------------------------------------------------------------
local themeBinds, themeCallbacks, langBinds, langCallbacks = {}, {}, {}, {}
local function applyTheme(id)
	theme = findTheme(id); themeId = theme.id
	local keep = {}
	for _, b in ipairs(themeBinds) do
		if b[1].Parent then b[1][b[2]] = theme[b[3]]; keep[#keep + 1] = b end
	end
	themeBinds = keep
	for _, f in ipairs(themeCallbacks) do pcall(f) end
end
local function applyLang(code)
	langCode = code
	local keep = {}
	for _, b in ipairs(langBinds) do
		if b[1].Parent then b[1][b[2]] = tr(b[3]); keep[#keep + 1] = b end
	end
	langBinds = keep
	for _, f in ipairs(langCallbacks) do pcall(f) end
end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		if type(v) == "string" and v:sub(1, 1) == "@" and k:find("Color") then
			o[k] = theme[v:sub(2)]; themeBinds[#themeBinds + 1] = { o, k, v:sub(2) }
		elseif type(v) == "string" and v:sub(1, 1) == "$" and (k == "Text" or k == "PlaceholderText") then
			o[k] = tr(v:sub(2)); langBinds[#langBinds + 1] = { o, k, v:sub(2) }
		else
			o[k] = v
		end
	end
	o.Parent = parent
	return o
end
local function corner(o, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, c, t)
	return make("UIStroke", { Color = c or "@line", Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function tween(o, t, p) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), p):Play() end
local function label(parent, text, size, pos, ts, color, font, align)
	return make("TextLabel", {
		Text = text, Size = size, Position = pos, BackgroundTransparency = 1, TextColor3 = color or "@text",
		TextSize = ts or 13, Font = font or Enum.Font.Gotham, TextXAlignment = align or Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end
local function hover(b)
	b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundTransparency = 0.2 }) end)
	b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundTransparency = 0 }) end)
end
-- botão com contorno (kind: nil | "primary" | "danger")
local function obutton(parent, text, size, pos, kind)
	local primary, danger = kind == "primary", kind == "danger"
	local b = make("TextButton", {
		Text = text, Size = size, Position = pos, BackgroundColor3 = primary and "@accent" or "@panel2",
		TextColor3 = primary and Color3.new(1, 1, 1) or (danger and "@err" or "@text"),
		Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, BorderSizePixel = 0,
	}, parent)
	corner(b, 10)
	stroke(b, danger and "@err" or "@accent", 1.5)
	hover(b)
	return b
end
local function input(parent, ph, size, pos)
	local tb = make("TextBox", {
		Size = size, Position = pos, BackgroundColor3 = "@panel2", BorderSizePixel = 0, TextColor3 = "@text",
		PlaceholderText = ph, PlaceholderColor3 = "@muted", Font = Enum.Font.Gotham, TextSize = 13, Text = "",
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	corner(tb, 8); stroke(tb, "@line", 1)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, tb)
	return tb
end
local function makeToggle(parent, initial, onChange, pos)
	local b = make("TextButton", {
		Text = "", Size = UDim2.fromOffset(44, 22), Position = pos or UDim2.new(1, -56, 0.5, -11),
		BackgroundColor3 = theme.line, BorderSizePixel = 0, AutoButtonColor = false,
	}, parent)
	corner(b, 11)
	local k = make("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, b)
	corner(k, 8)
	local on = initial
	local function paint()
		tween(k, 0.15, { Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3) })
		b.BackgroundColor3 = on and theme.accent or theme.line
	end
	paint(); table.insert(themeCallbacks, paint)
	b.MouseButton1Click:Connect(function() on = not on; paint(); onChange(on) end)
	return b
end
-- seletor segmentado (Todos | Info | Aviso ...)
local function segmented(parent, items, size, pos, initial, onSelect)
	local f = make("Frame", { Size = size, Position = pos, BackgroundTransparency = 1 }, parent)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, f)
	local btns, sel = {}, initial
	local function paint()
		for k, b in pairs(btns) do
			local on = k == sel
			b.BackgroundColor3 = on and theme.accent or theme.panel2
			b.TextColor3 = on and Color3.new(1, 1, 1) or theme.text
		end
	end
	local n = #items
	for i, it in ipairs(items) do
		local b = make("TextButton", {
			Text = it[2], Size = UDim2.new(1 / n, -4 * (n - 1) / n, 1, 0), BackgroundColor3 = theme.panel2, TextColor3 = theme.text,
			Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i,
		}, f)
		corner(b, 8)
		btns[it[1]] = b
		b.MouseButton1Click:Connect(function() sel = it[1]; paint(); onSelect(it[1]) end)
	end
	paint(); table.insert(themeCallbacks, paint)
	return f
end
-- ícones desenhados (sem depender de fonte): X e três pontinhos
local function xIcon(parent, size)
	local f = make("Frame", { Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, parent)
	for _, r in ipairs({ 45, -45 }) do
		local bar = make("Frame", { Size = UDim2.new(1.35, 0, 0, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = r, BackgroundColor3 = "@muted", BorderSizePixel = 0 }, f)
		corner(bar, 1)
	end
end
local function closeBtn(parent, size, pos, cb)
	local b = make("TextButton", { Text = "", Size = size, Position = pos, BackgroundTransparency = 1, AutoButtonColor = false }, parent)
	xIcon(b, 10)
	b.MouseButton1Click:Connect(cb)
	return b
end
local function dotsIcon(parent)
	local f = make("Frame", { Size = UDim2.fromOffset(4, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, parent)
	for i = 0, 2 do
		local d = make("Frame", { Size = UDim2.fromOffset(4, 4), Position = UDim2.fromOffset(0, i * 6), BackgroundColor3 = "@text", BorderSizePixel = 0 }, f)
		corner(d, 2)
	end
end

------------------------------------------------------------------
-- CAPACIDADES / JOGO / HTTP / SCRIPTBLOX
------------------------------------------------------------------
local okL, fL = pcall(loadstring, "return true")
local HAS_LOAD = okL and typeof(fL) == "function"
local gameName = game.Name
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)
if gameName == "" or gameName == "Place1" then gameName = "My Game" end
local placeStr, gameIdStr = tostring(game.PlaceId), tostring(game.GameId)

local function httpGet(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 0 then return res end
	local rq = (typeof(request) == "function" and request) or (typeof(http_request) == "function" and http_request)
		or (syn and typeof(syn.request) == "function" and syn.request)
	if rq then
		local ok2, r = pcall(rq, { Url = url, Method = "GET" })
		if ok2 and r and r.Body and (r.StatusCode == 200 or r.Success) then return r.Body end
	end
	local ok3, res3 = pcall(function() return HttpService:GetAsync(url) end)
	if ok3 then return res3 end
	return nil, tostring(res3)
end
local BASE = "https://scriptblox.com/api/script/"
local function api(path, params)
	local q = {}
	for k, v in pairs(params or {}) do table.insert(q, k .. "=" .. HttpService:UrlEncode(tostring(v))) end
	local body, err = httpGet(BASE .. path .. (#q > 0 and ("?" .. table.concat(q, "&")) or ""))
	if not body then return nil, err end
	local ok, d = pcall(HttpService.JSONDecode, HttpService, body)
	if not ok then return nil, "invalid response" end
	return d
end
local function getCode(s)
	if type(s.script) == "string" and #s.script > 0 then return s.script end
	local d = api(s.slug or s._id, {})
	if d then
		local sc = (d.script and (d.script.script or d.script)) or (d.result and d.result.script)
		if type(sc) == "table" then sc = sc.script end
		if type(sc) == "string" then return sc end
	end
end

-- forward declarations
local selectPage, newTab, execute, refreshHome, loadHub, updateGrid, closeModal, openModal, toast, log, copyText

------------------------------------------------------------------
-- GUI BASE (tamanho adaptado à tela de qualquer dispositivo)
------------------------------------------------------------------
local gui = make("ScreenGui", {
	Name = "DeltaPurplex", ResetOnSpawn = false, DisplayOrder = 999, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)
local root = make("Frame", {
	Name = "Root", Size = UDim2.fromScale(0.9, 0.9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1, Visible = false,
}, gui)
local popScale = make("UIScale", { Scale = 0.9 }, root)
local canvas = make("Frame", {
	Name = "Canvas", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
	Size = UDim2.fromOffset(700, 340),
}, root)
local sizeScale = make("UIScale", {}, canvas)
local function updateScale()
	local vp = gui.AbsoluteSize
	local mw, mh = vp.X * 0.9, vp.Y * 0.9
	local sc = math.clamp(math.min(mw / 700, mh / 340), 0.55, 1.5)
	sizeScale.Scale = sc
	canvas.Size = UDim2.fromOffset(mw / sc, mh / sc)
	if updateGrid then updateGrid() end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
updateScale()

local side = make("Frame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0.09, 0), Size = UDim2.new(0, 60, 0.91, 0),
	BackgroundColor3 = "@bg", BorderSizePixel = 0,
}, canvas)
corner(side, 14); stroke(side, "@line", 1.5)
local content = make("Frame", { Position = UDim2.new(0, 6, 0.11, 0), Size = UDim2.new(1, -80, 0.87, 0), BackgroundTransparency = 1 }, canvas)
local pages = {}
for _, n in ipairs({ "home", "exec", "hub", "settings", "console" }) do
	pages[n] = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, content)
end

-- Modal
local modalLayer = make("TextButton", {
	Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 1, Visible = false, BorderSizePixel = 0, ZIndex = 50,
}, canvas)
function closeModal()
	for _, c in ipairs(modalLayer:GetChildren()) do c:Destroy() end
	modalLayer.Visible = false
end
modalLayer.MouseButton1Click:Connect(closeModal)
function openModal(w, h, title)
	closeModal()
	modalLayer.Visible = true; modalLayer.BackgroundTransparency = 1
	tween(modalLayer, 0.2, { BackgroundTransparency = 0.45 })
	local p = make("Frame", {
		Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = "@panel", BorderSizePixel = 0, Active = true,
	}, modalLayer)
	corner(p, 14); stroke(p, "@accent", 1.8)
	local sc = make("UIScale", { Scale = 0.9 }, p); tween(sc, 0.18, { Scale = 1 })
	label(p, title, UDim2.new(1, -60, 0, 24), UDim2.fromOffset(16, 12), 16, "@text", Enum.Font.GothamBold)
	closeBtn(p, UDim2.fromOffset(32, 32), UDim2.new(1, -42, 0, 8), closeModal)
	return p
end

-- Toasts (canto inferior esquerdo)
local toastHolder = make("Frame", {
	Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), BackgroundTransparency = 1, ZIndex = 200,
}, gui)
make("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Left }, toastHolder)
function toast(text, kind)
	if not S.notifications then return end
	local col = kind == "err" and "err" or kind == "warn" and "warn" or kind == "ok" and "ok" or "accent"
	local t = make("Frame", { Size = UDim2.fromOffset(250, 34), BackgroundColor3 = "@panel", BorderSizePixel = 0, BackgroundTransparency = 1 }, toastHolder)
	corner(t, 10)
	local st = stroke(t, theme[col], 1.4); st.Transparency = 1
	local bar = make("Frame", { Size = UDim2.new(0, 3, 1, -12), Position = UDim2.fromOffset(7, 6), BackgroundColor3 = theme[col], BorderSizePixel = 0 }, t)
	corner(bar, 2)
	local l = label(t, text, UDim2.new(1, -26, 1, 0), UDim2.fromOffset(20, 0), 12); l.TextTransparency = 1
	tween(t, 0.2, { BackgroundTransparency = 0 }); tween(st, 0.2, { Transparency = 0 }); tween(l, 0.2, { TextTransparency = 0 })
	task.delay(2.6, function()
		tween(t, 0.25, { BackgroundTransparency = 1 }); tween(st, 0.25, { Transparency = 1 })
		tween(l, 0.25, { TextTransparency = 1 }); tween(bar, 0.25, { BackgroundTransparency = 1 })
		task.wait(0.3); t:Destroy()
	end)
end
function copyText(text)
	if typeof(setclipboard) == "function" then setclipboard(text); toast(tr("t_copied"), "ok")
	else toast(tr("t_copy_na"), "warn") end
end

------------------------------------------------------------------
-- CONSOLES (recriados)
------------------------------------------------------------------
local BADGE = { info = "INFO", ok = "OK", warn = "WARN", err = "ERR" }
local function makeConsole(parent, titleKey, descKey, settingKey, left, dotKey)
	local p = make("Frame", {
		Size = UDim2.new(0.5, -6, 1, 0), Position = left and UDim2.new(0, 0, 0, 0) or UDim2.new(0.5, 6, 0, 0),
		BackgroundColor3 = "@panel", BorderSizePixel = 0,
	}, parent)
	corner(p, 14); stroke(p, "@accent", 1.5)
	local dot = make("Frame", { Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(14, 17), BackgroundColor3 = dotKey, BorderSizePixel = 0 }, p)
	corner(dot, 5)
	label(p, "$" .. titleKey, UDim2.new(1, -170, 0, 22), UDim2.fromOffset(32, 11), 15, "@text", Enum.Font.GothamBold)
	label(p, "$" .. descKey, UDim2.new(1, -24, 0, 14), UDim2.fromOffset(14, 36), 11, "@muted")
	label(p, "$con_on", UDim2.fromOffset(64, 22), UDim2.new(1, -132, 0, 12), 11, "@muted", Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
	local offLbl
	makeToggle(p, S[settingKey], function(v)
		S[settingKey] = v; persist()
		if offLbl then offLbl.Visible = not v end
	end, UDim2.new(1, -62, 0, 12))

	local box = input(p, "$con_search", UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 56)); box.TextSize = 12
	local lvl = "all"
	local entries, n = {}, 0
	local C = {}
	local count = label(p, "", UDim2.new(1, -210, 0, 28), UDim2.new(1, -12, 1, -38), 11, "@muted", Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
	count.AnchorPoint = Vector2.new(1, 0)
	local function updCount() count.Text = tr("con_lines", #entries) end
	table.insert(langCallbacks, updCount)

	local function visible(e)
		local q = box.Text:lower()
		local group = (e.level == "ok") and "info" or e.level
		return (lvl == "all" or lvl == group) and (q == "" or e.lower:find(q, 1, true) ~= nil)
	end
	local function refilter() for _, e in ipairs(entries) do e.frame.Visible = visible(e) end end
	segmented(p, { { "all", "$lvl_all" }, { "info", "$lvl_info" }, { "warn", "$lvl_warn" }, { "err", "$lvl_err" } },
		UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 88), "all", function(k) lvl = k; refilter() end)

	local sc = make("ScrollingFrame", {
		Size = UDim2.new(1, -24, 1, -158), Position = UDim2.fromOffset(12, 120), BackgroundColor3 = "@bg", BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = "@line", AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	}, p)
	corner(sc, 10); stroke(sc, "@line", 1)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, sc)
	make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, sc)
	offLbl = label(p, "$con_off", UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 0, 170), 12, "@muted", Enum.Font.GothamMedium, Enum.TextXAlignment.Center)
	offLbl.Visible = not S[settingKey]

	local clr = obutton(p, "$con_clear", UDim2.fromOffset(84, 28), UDim2.new(0, 12, 1, -38))
	local cp = obutton(p, "$con_copy", UDim2.fromOffset(84, 28), UDim2.new(0, 104, 1, -38))
	function C.add(text, level)
		if not S[settingKey] then return end
		level = level or "info"
		n += 1
		local t = tostring(text)
		local ck = level == "err" and "@err" or level == "warn" and "@warn" or level == "ok" and "@ok" or "@accent"
		local time = os.date("%H:%M:%S")
		local e = make("Frame", { Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = n }, sc)
		label(e, time, UDim2.fromOffset(50, 14), UDim2.fromOffset(0, 1), 10, "@muted", Enum.Font.Code)
		local bd = make("TextLabel", {
			Text = BADGE[level], Size = UDim2.fromOffset(34, 14), Position = UDim2.fromOffset(54, 1), BackgroundColor3 = ck,
			BackgroundTransparency = 0.75, TextColor3 = ck, Font = Enum.Font.GothamBold, TextSize = 9, BorderSizePixel = 0,
		}, e)
		corner(bd, 4)
		make("TextLabel", {
			Text = t, Size = UDim2.new(1, -94, 0, 0), Position = UDim2.fromOffset(92, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, TextColor3 = level == "info" and "@text" or ck, Font = Enum.Font.Code, TextSize = 11,
			TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		}, e)
		local ent = { frame = e, lower = t:lower(), level = level, line = ("[%s] %s %s"):format(time, BADGE[level], t) }
		e.Visible = visible(ent)
		table.insert(entries, ent)
		if #entries > 250 then table.remove(entries, 1).frame:Destroy() end
		updCount()
		task.defer(function() sc.CanvasPosition = Vector2.new(0, 1e6) end)
	end
	function C.clear()
		for _, e in ipairs(entries) do e.frame:Destroy() end
		entries = {}; updCount()
	end
	clr.MouseButton1Click:Connect(C.clear)
	cp.MouseButton1Click:Connect(function()
		local t = {}
		for _, e in ipairs(entries) do t[#t + 1] = e.line end
		copyText(table.concat(t, "\n"))
	end)
	box:GetPropertyChangedSignal("Text"):Connect(refilter)
	updCount()
	return C
end
local robloxCon = makeConsole(pages.console, "con_roblox_t", "con_roblox_d", "robloxConsole", true, "@accent")
local deltaCon = makeConsole(pages.console, "con_delta_t", "con_delta_d", "deltaConsole", false, "@ok")
function log(text, level) deltaCon.add(text, level) end
local function mapType(mt)
	if mt == Enum.MessageType.MessageError then return "err" end
	if mt == Enum.MessageType.MessageWarning then return "warn" end
	return "info"
end
pcall(function()
	local h = LogService:GetLogHistory()
	for i = math.max(1, #h - 40), #h do robloxCon.add(h[i].message, mapType(h[i].messageType)) end
end)
LogService.MessageOut:Connect(function(msg, mt) robloxCon.add(msg, mapType(mt)) end)

------------------------------------------------------------------
-- EXECUÇÃO
------------------------------------------------------------------
function execute(src)
	if src:match("^%s*$") then toast(tr("t_empty"), "warn") return end
	if HAS_LOAD then
		local f, err = loadstring(src)
		if not f then log(tr("l_syntax") .. ": " .. tostring(err), "err"); toast(tr("t_syntax"), "err") return end
		log(tr("l_exec"))
		task.spawn(function()
			local ok, e = pcall(f)
			if ok then log(tr("l_done"), "ok") else log(tostring(e), "err") end
		end)
		toast(tr("t_exec"), "ok")
	else
		local n = 0
		for _, line in ipairs(string.split(src, "\n")) do
			local fn, arg = line:match("^%s*(%a+)%s*%(?%s*[\"']?(.-)[\"']?%s*%)?%s*$")
			if fn == "print" then log(arg); n += 1 elseif fn == "warn" then log(arg, "warn"); n += 1 end
		end
		if n == 0 then log(tr("l_sim"), "warn"); toast(tr("l_sim"), "warn") end
	end
end
local function saveScript(name, code)
	table.insert(saved, { name = name, code = code })
	persist(); if refreshHome then refreshHome() end
	toast(tr("t_saved"), "ok")
end
local function fileName(t)
	local s = tostring(t):gsub("[^%w _%-]", ""):gsub("%s+", "_"):sub(1, 14)
	if s == "" then s = "script" end
	return s .. ".lua"
end
local function withCode(s, fn)
	task.spawn(function()
		toast(tr("dl"))
		local code = getCode(s)
		if code then fn(code) else toast(tr("dl_fail"), "err"); log(tr("dl_fail") .. ": " .. tostring(s.title), "err") end
	end)
end

------------------------------------------------------------------
-- GUIA LUAU
------------------------------------------------------------------
local LESSONS = {
	{ icon = "👋", t = { pt = "Primeiros passos: print", en = "First steps: print", es = "Primeros pasos: print" },
		d = { pt = "Use print() para mostrar mensagens no console e warn() para avisos. É a base para testar qualquer código.",
			en = "Use print() to show messages in the console and warn() for warnings. It is the base for testing any code.",
			es = "Usa print() para mostrar mensajes en la consola y warn() para avisos. Es la base para probar cualquier código." },
		code = [[print("Hello, world!")
warn("This is a warning")
print("2 + 2 =", 2 + 2)]] },
	{ icon = "📦", t = { pt = "Variáveis e tipos", en = "Variables and types", es = "Variables y tipos" },
		d = { pt = "Variáveis guardam valores. Crie com local. Tipos comuns: string, number, boolean, table e Instance.",
			en = "Variables store values. Create them with local. Common types: string, number, boolean, table and Instance.",
			es = "Las variables guardan valores. Créalas con local. Tipos comunes: string, number, boolean, table e Instance." },
		code = [[local name = "Player"
local health = 100
local alive = true
print(name, health, alive)
print(type(health), typeof(Vector3.new(1, 2, 3)))]] },
	{ icon = "🔀", t = { pt = "Condições (if)", en = "Conditions (if)", es = "Condiciones (if)" },
		d = { pt = "if decide qual bloco roda. Use elseif/else para outros casos e operadores como ==, ~=, >, <, and, or, not.",
			en = "if decides which block runs. Use elseif/else for other cases and operators like ==, ~=, >, <, and, or, not.",
			es = "if decide qué bloque se ejecuta. Usa elseif/else para otros casos y operadores como ==, ~=, >, <, and, or, not." },
		code = [[local health = 40
if health > 70 then
	print("Healthy")
elseif health > 20 then
	print("Careful")
else
	print("Critical")
end]] },
	{ icon = "🔁", t = { pt = "Loops", en = "Loops", es = "Bucles" },
		d = { pt = "for repete um número de vezes; while repete enquanto a condição for verdadeira. Use break para sair.",
			en = "for repeats a set number of times; while repeats as long as the condition is true. Use break to exit.",
			es = "for repite un número de veces; while repite mientras la condición sea verdadera. Usa break para salir." },
		code = [[for i = 1, 5 do
	print("Count:", i)
end

local n = 3
while n > 0 do
	print("n =", n)
	n -= 1
end]] },
	{ icon = "🧩", t = { pt = "Funções", en = "Functions", es = "Funciones" },
		d = { pt = "Funções agrupam código reutilizável. Recebem parâmetros e devolvem valores com return.",
			en = "Functions group reusable code. They take parameters and return values with return.",
			es = "Las funciones agrupan código reutilizable. Reciben parámetros y devuelven valores con return." },
		code = [[local function add(a, b)
	return a + b
end

print(add(2, 3))
print(add(10, 5))]] },
	{ icon = "🗂️", t = { pt = "Tabelas", en = "Tables", es = "Tablas" },
		d = { pt = "Tabelas guardam listas (arrays) e dicionários (chave/valor). Use ipairs para listas e pairs para dicionários.",
			en = "Tables store lists (arrays) and dictionaries (key/value). Use ipairs for lists and pairs for dictionaries.",
			es = "Las tablas guardan listas (arrays) y diccionarios (clave/valor). Usa ipairs para listas y pairs para diccionarios." },
		code = [[local fruits = { "apple", "banana", "grape" }
table.insert(fruits, "mango")
for i, fruit in ipairs(fruits) do
	print(i, fruit)
end

local person = { name = "Ana", age = 20 }
print(person.name, person["age"])
for key, value in pairs(person) do
	print(key, value)
end]] },
	{ icon = "🧍", t = { pt = "Jogador e personagem", en = "Player and character", es = "Jugador y personaje" },
		d = { pt = "Players.LocalPlayer é você. O personagem tem Humanoid (vida, velocidade) e HumanoidRootPart (posição).",
			en = "Players.LocalPlayer is you. The character has a Humanoid (health, speed) and HumanoidRootPart (position).",
			es = "Players.LocalPlayer eres tú. El personaje tiene Humanoid (vida, velocidad) y HumanoidRootPart (posición)." },
		code = [[local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

print("Walk speed:", humanoid.WalkSpeed)
humanoid.WalkSpeed = 24]] },
	{ icon = "⚡", t = { pt = "Eventos (Connect)", en = "Events (Connect)", es = "Eventos (Connect)" },
		d = { pt = "Eventos avisam quando algo acontece. Use :Connect(função) para reagir e :Disconnect() para parar.",
			en = "Events tell you when something happens. Use :Connect(function) to react and :Disconnect() to stop.",
			es = "Los eventos avisan cuando algo ocurre. Usa :Connect(función) para reaccionar y :Disconnect() para detener." },
		code = [[local Players = game:GetService("Players")

local connection = Players.PlayerAdded:Connect(function(plr)
	print(plr.Name, "joined the game")
end)

-- connection:Disconnect() stops listening]] },
	{ icon = "📡", t = { pt = "RemoteEvent: chamar o servidor", en = "RemoteEvent: call the server", es = "RemoteEvent: llamar al servidor" },
		d = { pt = "RemoteEvent liga cliente e servidor. O cliente envia com :FireServer(args) e escuta com .OnClientEvent. Ache o remote com :WaitForChild.",
			en = "RemoteEvent links client and server. The client sends with :FireServer(args) and listens with .OnClientEvent. Find the remote with :WaitForChild.",
			es = "RemoteEvent conecta cliente y servidor. El cliente envía con :FireServer(args) y escucha con .OnClientEvent. Encuentra el remote con :WaitForChild." },
		code = [[local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remote = ReplicatedStorage:WaitForChild("MyRemoteEvent", 5)

if remote then
	-- client -> server
	remote:FireServer("Hello", 123)

	-- server -> client (listening)
	remote.OnClientEvent:Connect(function(message)
		print("From server:", message)
	end)
end]] },
	{ icon = "📞", t = { pt = "RemoteFunction: pedir resposta", en = "RemoteFunction: get a reply", es = "RemoteFunction: pedir respuesta" },
		d = { pt = "RemoteFunction espera uma resposta do servidor com :InvokeServer(args). Use pcall para não quebrar se falhar.",
			en = "RemoteFunction waits for a server reply with :InvokeServer(args). Use pcall so it doesn't break if it fails.",
			es = "RemoteFunction espera una respuesta del servidor con :InvokeServer(args). Usa pcall para que no se rompa si falla." },
		code = [[local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rf = ReplicatedStorage:WaitForChild("MyRemoteFunction", 5)

if rf then
	local ok, result = pcall(function()
		return rf:InvokeServer("price", 5)
	end)
	print(ok, result)
end]] },
	{ icon = "🧱", t = { pt = "Criar objetos (Instance.new)", en = "Create objects (Instance.new)", es = "Crear objetos (Instance.new)" },
		d = { pt = "Instance.new cria objetos como Part. Defina as propriedades e, por último, o Parent para aparecer no jogo.",
			en = "Instance.new creates objects like Part. Set the properties and, last, the Parent so it appears in the game.",
			es = "Instance.new crea objetos como Part. Define las propiedades y, al final, el Parent para que aparezca en el juego." },
		code = [[local part = Instance.new("Part")
part.Size = Vector3.new(6, 1, 6)
part.Anchored = true
part.Color = Color3.fromRGB(150, 90, 255)
part.Position = Vector3.new(0, 10, 0)
part.Parent = workspace

task.delay(5, function()
	part:Destroy()
end)]] },
	{ icon = "🖼️", t = { pt = "Criar interface (UI)", en = "Create an interface (UI)", es = "Crear interfaz (UI)" },
		d = { pt = "Crie um ScreenGui, depois Frame/TextButton, e coloque dentro do PlayerGui. UDim2 define tamanho e posição.",
			en = "Create a ScreenGui, then Frame/TextButton, and put it inside PlayerGui. UDim2 sets size and position.",
			es = "Crea un ScreenGui, luego Frame/TextButton, y colócalo dentro de PlayerGui. UDim2 define tamaño y posición." },
		code = [[local player = game:GetService("Players").LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "MyGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(160, 44)
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.Position = UDim2.fromScale(0.5, 0.5)
button.Text = "Click me"
button.Parent = gui

button.MouseButton1Click:Connect(function()
	print("Clicked!")
end)]] },
	{ icon = "🎞️", t = { pt = "Animações com TweenService", en = "Animations with TweenService", es = "Animaciones con TweenService" },
		d = { pt = "TweenService muda propriedades suavemente. Informe o objeto, o TweenInfo (tempo/estilo) e os valores finais.",
			en = "TweenService changes properties smoothly. Provide the object, the TweenInfo (time/style) and the final values.",
			es = "TweenService cambia propiedades suavemente. Indica el objeto, el TweenInfo (tiempo/estilo) y los valores finales." },
		code = [[local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tween = TweenService:Create(camera, info, { FieldOfView = 90 })
tween:Play()
tween.Completed:Wait()
print("Tween finished")]] },
	{ icon = "⏱️", t = { pt = "task e pcall", en = "task and pcall", es = "task y pcall" },
		d = { pt = "task.wait espera, task.spawn roda em paralelo, task.delay agenda. pcall captura erros sem quebrar o script.",
			en = "task.wait waits, task.spawn runs in parallel, task.delay schedules. pcall catches errors without breaking the script.",
			es = "task.wait espera, task.spawn corre en paralelo, task.delay programa. pcall captura errores sin romper el script." },
		code = [[task.spawn(function()
	task.wait(1)
	print("1 second later")
end)

task.delay(2, function()
	print("2 seconds later")
end)

local ok, err = pcall(function()
	error("Something went wrong")
end)
print(ok, err)]] },
	{ icon = "🛠️", builder = true, t = { pt = "Construtor de Remote", en = "Remote Builder", es = "Constructor de Remote" },
		d = { pt = "Digite o caminho do remote e os argumentos. O código pronto aparece abaixo para copiar ou abrir no editor.",
			en = "Type the remote path and arguments. The ready code appears below to copy or open in the editor.",
			es = "Escribe la ruta del remote y los argumentos. El código listo aparece abajo para copiar o abrir en el editor." } },
}

local function codeView(parent, pos, size, text)
	local f = make("ScrollingFrame", {
		Position = pos, Size = size, BackgroundColor3 = "@bg", BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = "@line",
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollingDirection = Enum.ScrollingDirection.XY,
	}, parent)
	corner(f, 10); stroke(f, "@line", 1)
	local tb = make("TextBox", {
		Size = UDim2.fromOffset(100, 0), AutomaticSize = Enum.AutomaticSize.XY, Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1,
		TextColor3 = "@text", Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		MultiLine = true, ClearTextOnFocus = false, TextEditable = false, TextWrapped = false, Text = text,
	}, f)
	make("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) }, tb)
	return tb
end
local function actionRow(p, getText, title)
	local c = obutton(p, "$copy", UDim2.fromOffset(96, 34), UDim2.new(0, 16, 1, -46))
	local o = obutton(p, "$open_editor", UDim2.fromOffset(150, 34), UDim2.new(0, 120, 1, -46))
	local r = obutton(p, "$exec_btn", UDim2.fromOffset(110, 34), UDim2.new(0, 278, 1, -46), "primary")
	c.MouseButton1Click:Connect(function() copyText(getText()) end)
	o.MouseButton1Click:Connect(function() local t = getText(); closeModal(); newTab(title, t); selectPage("exec") end)
	r.MouseButton1Click:Connect(function() local t = getText(); closeModal(); newTab(title, t); selectPage("exec"); execute(t) end)
end
local function modalSize(maxW, maxH)
	local CW, CH = canvas.Size.X.Offset, canvas.Size.Y.Offset
	return math.min(CW - 30, maxW), math.min(CH - 24, maxH)
end

local SERVICES = { ReplicatedStorage = true, Workspace = true, Players = true, Lighting = true, StarterGui = true, StarterPack = true, ReplicatedFirst = true }
local function buildRemote(path, args, kind)
	local segs = {}
	for s in tostring(path):gmatch("[^%./\\>]+") do
		s = s:match("^%s*(.-)%s*$")
		if s ~= "" and s ~= "game" then segs[#segs + 1] = s end
	end
	local expr
	if #segs == 0 then
		expr = 'game:GetService("ReplicatedStorage"):WaitForChild("RemoteName")'
	else
		local first = table.remove(segs, 1)
		expr = SERVICES[first] and ('game:GetService("%s")'):format(first) or ('game:WaitForChild("%s")'):format(first)
		for _, s in ipairs(segs) do expr = expr .. (':WaitForChild("%s")'):format(s) end
	end
	args = (args or ""):match("^%s*(.-)%s*$")
	local lines = { "-- " .. tr("rb_comment"), ("local remote = %s"):format(expr) }
	if kind == "invoke" then
		lines[#lines + 1] = "local ok, result = pcall(function()\n\treturn remote:InvokeServer(" .. args .. ")\nend)"
		lines[#lines + 1] = "print(ok, result)"
	else
		lines[#lines + 1] = "remote:FireServer(" .. args .. ")"
	end
	return table.concat(lines, "\n")
end

local function openBuilder(l)
	local w, h = modalSize(560, 330)
	local p = openModal(w, h, l.icon .. "  " .. (l.t[langCode] or l.t.en))
	local pathIn = input(p, "$rb_path", UDim2.new(1, -32, 0, 30), UDim2.fromOffset(16, 44)); pathIn.TextSize = 12
	local argsIn = input(p, "$rb_args", UDim2.new(1, -32, 0, 30), UDim2.fromOffset(16, 80)); argsIn.TextSize = 12
	local kind = "fire"
	local out
	local function regen() if out then out.Text = buildRemote(pathIn.Text, argsIn.Text, kind) end end
	segmented(p, { { "fire", "$rb_fire" }, { "invoke", "$rb_invoke" } }, UDim2.new(1, -32, 0, 28), UDim2.fromOffset(16, 116), "fire",
		function(k) kind = k; regen() end)
	out = codeView(p, UDim2.fromOffset(16, 150), UDim2.new(1, -32, 1, -150 - 54), buildRemote("", "", "fire"))
	pathIn:GetPropertyChangedSignal("Text"):Connect(regen)
	argsIn:GetPropertyChangedSignal("Text"):Connect(regen)
	actionRow(p, function() return out.Text end, "remote.lua")
end
local function openLesson(l)
	if l.builder then return openBuilder(l) end
	local w, h = modalSize(560, 320)
	local p = openModal(w, h, l.icon .. "  " .. (l.t[langCode] or l.t.en))
	local d = label(p, l.d[langCode] or l.d.en, UDim2.new(1, -32, 0, 44), UDim2.fromOffset(16, 44), 12, "@muted")
	d.TextWrapped = true; d.TextYAlignment = Enum.TextYAlignment.Top; d.TextTruncate = Enum.TextTruncate.None
	codeView(p, UDim2.fromOffset(16, 92), UDim2.new(1, -32, 1, -92 - 54), l.code)
	actionRow(p, function() return l.code end, fileName(l.t.en))
end

------------------------------------------------------------------
-- PÁGINA: EXECUTOR
------------------------------------------------------------------
local pExec = pages.exec
local net = make("Frame", { Size = UDim2.new(0, 190, 0, 84), BackgroundColor3 = "@panel", BorderSizePixel = 0 }, pExec)
corner(net, 14); stroke(net, "@accent", 1.5)
label(net, "$net_title", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 6), 15, "@text", Enum.Font.GothamBold)
label(net, "$net_sub", UDim2.new(1, -24, 0, 14), UDim2.fromOffset(12, 26), 11, "@muted")
local statsF = make("Frame", { Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 46), BackgroundColor3 = "@panel2", BorderSizePixel = 0 }, net)
corner(statsF, 8)
local statLbls = {}
for i = 1, 3 do
	statLbls[i] = make("TextLabel", {
		Size = UDim2.new(1 / 3, 0, 1, 0), Position = UDim2.new((i - 1) / 3, 0, 0, 0), BackgroundTransparency = 1, RichText = true,
		TextColor3 = "@text", Font = Enum.Font.GothamMedium, TextSize = 11, Text = "-",
	}, statsF)
end

local gc = make("Frame", { Size = UDim2.new(0, 190, 1, -92), Position = UDim2.fromOffset(0, 92), BackgroundColor3 = "@panel", BorderSizePixel = 0 }, pExec)
corner(gc, 14); stroke(gc, "@accent", 1.5)
label(gc, "$guide_title", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 6), 14, "@text", Enum.Font.GothamBold)
label(gc, "$guide_sub", UDim2.new(1, -24, 0, 14), UDim2.fromOffset(12, 26), 11, "@muted")
local gl = make("ScrollingFrame", {
	Size = UDim2.new(1, -16, 1, -52), Position = UDim2.fromOffset(8, 46), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 3, ScrollBarImageColor3 = "@line", AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, gc)
make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, gl)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }, gl)
for i, l in ipairs(LESSONS) do
	local b = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = "@panel2", BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = i,
		TextColor3 = "@text", Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
	}, gl)
	corner(b, 8); stroke(b, "@line", 1); hover(b)
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }, b)
	local function setT() b.Text = l.icon .. "  " .. (l.t[langCode] or l.t.en) end
	setT(); table.insert(langCallbacks, setT)
	b.MouseButton1Click:Connect(function() openLesson(l) end)
end

-- painel do editor
local ep = make("Frame", { Size = UDim2.new(1, -198, 1, 0), Position = UDim2.fromOffset(198, 0), BackgroundColor3 = "@panel", BorderSizePixel = 0 }, pExec)
corner(ep, 14); stroke(ep, "@accent", 1.5)
local tabBar = make("ScrollingFrame", {
	Size = UDim2.new(1, -56, 0, 36), Position = UDim2.fromOffset(8, 4), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
	AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.X,
}, ep)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, tabBar)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, tabBar)
local dotsBtn = make("TextButton", { Text = "", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -42, 0, 6), BackgroundTransparency = 1, AutoButtonColor = false }, ep)
dotsIcon(dotsBtn)
make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 44), BackgroundColor3 = "@line", BorderSizePixel = 0 }, ep)

local scroll = make("ScrollingFrame", {
	Size = UDim2.new(1, -16, 1, -98), Position = UDim2.fromOffset(8, 50), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	ScrollBarImageColor3 = "@line", CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollingDirection = Enum.ScrollingDirection.XY,
}, ep)
local lineNums = make("TextLabel", {
	Size = UDim2.fromOffset(26, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(0, 4), BackgroundTransparency = 1,
	TextColor3 = "@muted", Font = Enum.Font.Code, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, Text = "1",
}, scroll)
local editor = make("TextBox", {
	Size = UDim2.fromOffset(420, 0), AutomaticSize = Enum.AutomaticSize.XY, Position = UDim2.fromOffset(34, 4), BackgroundTransparency = 1,
	TextColor3 = "@text", Font = Enum.Font.Code, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	MultiLine = true, ClearTextOnFocus = false, TextWrapped = false, Text = tabs[1].text, PlaceholderText = "-- ...", PlaceholderColor3 = "@muted",
}, scroll)
make("UISizeConstraint", { MinSize = Vector2.new(360, 120) }, editor)
editor:GetPropertyChangedSignal("Text"):Connect(function()
	local n = select(2, editor.Text:gsub("\n", "")) + 1
	local t = table.create(n); for i = 1, n do t[i] = tostring(i) end
	lineNums.Text = table.concat(t, "\n")
	if tabs[cur] then tabs[cur].text = editor.Text; persist() end
end)

local renderTabs
local function switchTab(i) cur = i; editor.Text = tabs[i].text; renderTabs() end
function newTab(name, text)
	if #tabs >= 12 then toast(tr("t_maxtabs"), "warn") return end
	tabCount += 1
	table.insert(tabs, { name = name or ("script%d.lua"):format(tabCount), text = text or "" })
	switchTab(#tabs); persist()
end
local function closeTab(i)
	if #tabs == 1 then tabs[1].name = "script1.lua"; tabs[1].text = ""; switchTab(1); return end
	table.remove(tabs, i)
	if cur > #tabs then cur = #tabs elseif i < cur then cur -= 1 end
	switchTab(cur); persist()
end
function renderTabs()
	for _, c in ipairs(tabBar:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	for i, t in ipairs(tabs) do
		local on = i == cur
		local f = make("Frame", { Size = UDim2.fromOffset(128, 30), BackgroundColor3 = on and theme.panel2 or theme.bg, BorderSizePixel = 0, LayoutOrder = i }, tabBar)
		corner(f, 10); stroke(f, on and theme.accent or theme.line, on and 1.5 or 1)
		local nb = make("TextButton", {
			Text = t.name, Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1, TextColor3 = on and theme.text or theme.muted,
			Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		make("UIPadding", { PaddingLeft = UDim.new(0, 10) }, nb)
		closeBtn(f, UDim2.new(0, 26, 1, 0), UDim2.new(1, -26, 0, 0), function() closeTab(i) end)
		nb.MouseButton1Click:Connect(function() switchTab(i) end)
	end
	local plus = make("TextButton", {
		Text = "+", Size = UDim2.fromOffset(30, 30), BackgroundColor3 = theme.panel2, TextColor3 = theme.accent,
		Font = Enum.Font.GothamBold, TextSize = 20, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = 999,
	}, tabBar)
	corner(plus, 10); stroke(plus, theme.line, 1)
	plus.MouseButton1Click:Connect(function() newTab() end)
end
renderTabs(); table.insert(themeCallbacks, renderTabs)

local execBtn = obutton(ep, "$exec_btn", UDim2.fromOffset(110, 34), UDim2.new(0, 10, 1, -44), "primary")
local clearBtn = obutton(ep, "$clear_btn", UDim2.fromOffset(90, 34), UDim2.new(0, 128, 1, -44))
local clipBtn = obutton(ep, "$clip_btn", UDim2.fromOffset(170, 34), UDim2.new(0, 226, 1, -44))
execBtn.MouseButton1Click:Connect(function() execute(editor.Text) end)
clearBtn.MouseButton1Click:Connect(function() editor.Text = "" end)
clipBtn.MouseButton1Click:Connect(function()
	if typeof(getclipboard) == "function" then
		local ok, txt = pcall(getclipboard)
		if ok and txt then execute(txt) return end
	end
	toast(tr("t_clip_na"), "warn")
end)

-- menu (3 pontinhos)
local menu = make("Frame", {
	Size = UDim2.fromOffset(190, 126), Position = UDim2.new(1, -198, 0, 42), BackgroundColor3 = "@panel2", BorderSizePixel = 0, Visible = false, ZIndex = 20,
}, ep)
corner(menu, 10); stroke(menu, "@accent", 1.5)
make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, menu)
make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, menu)
local function menuItem(key, fn)
	local b = make("TextButton", {
		Text = "$" .. key, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = "@accent", BackgroundTransparency = 1, TextColor3 = "@text",
		Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 21, BorderSizePixel = 0,
	}, menu)
	corner(b, 7); make("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
	b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.7 end)
	b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
	b.MouseButton1Click:Connect(function() menu.Visible = false; fn() end)
end
menuItem("menu_rename", function()
	local p = openModal(320, 150, "$rename_title")
	local tb = input(p, "$ph_filename", UDim2.new(1, -32, 0, 34), UDim2.fromOffset(16, 50)); tb.Text = tabs[cur].name
	local ok = obutton(p, "$save_btn", UDim2.new(1, -32, 0, 34), UDim2.new(0, 16, 1, -50), "primary")
	ok.MouseButton1Click:Connect(function()
		if tb.Text ~= "" then tabs[cur].name = tb.Text:sub(1, 18); renderTabs(); persist() end
		closeModal()
	end)
end)
menuItem("menu_save", function() saveScript(tabs[cur].name, editor.Text) end)
menuItem("menu_copy", function() copyText(editor.Text) end)
menuItem("menu_close_others", function() tabs = { tabs[cur] }; cur = 1; renderTabs(); persist() end)
dotsBtn.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)

------------------------------------------------------------------
-- PÁGINA: HOME
------------------------------------------------------------------
local pHome = pages.home
local homeSearch = input(pHome, "$home_search", UDim2.new(1, -124, 0, 38), UDim2.fromOffset(0, 0))
local uploadBtn = obutton(pHome, "$upload", UDim2.fromOffset(116, 38), UDim2.new(1, -116, 0, 0), "primary")
local homeList = make("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -48), Position = UDim2.fromOffset(0, 48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = "@line", AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, pHome)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, homeList)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 8) }, homeList)
local homeEmpty = label(pHome, "$home_empty", UDim2.new(1, 0, 0, 50), UDim2.fromOffset(0, 110), 13, "@muted", nil, Enum.TextXAlignment.Center)
homeEmpty.TextWrapped = true; homeEmpty.TextTruncate = Enum.TextTruncate.None

function refreshHome()
	for _, c in ipairs(homeList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	local q = homeSearch.Text:lower()
	local n = 0
	for i, s in ipairs(saved) do
		if q == "" or tostring(s.name):lower():find(q, 1, true) then
			n += 1
			local r = make("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = "@panel", BorderSizePixel = 0, LayoutOrder = i }, homeList)
			corner(r, 12); stroke(r, "@accent", 1.5)
			label(r, tostring(s.name), UDim2.new(1, -310, 1, 0), UDim2.fromOffset(14, 0), 14, "@text", Enum.Font.GothamBold)
			local ed = obutton(r, "✏️", UDim2.fromOffset(38, 30), UDim2.new(1, -282, 0.5, -15))
			local del = obutton(r, "$delete", UDim2.fromOffset(84, 30), UDim2.new(1, -238, 0.5, -15), "danger")
			local ex = obutton(r, "$exec_btn", UDim2.fromOffset(96, 30), UDim2.new(1, -146, 0.5, -15), "primary")
			ed.MouseButton1Click:Connect(function() newTab(tostring(s.name):sub(1, 18), s.code); selectPage("exec") end)
			del.MouseButton1Click:Connect(function() table.remove(saved, i); persist(); refreshHome(); toast(tr("t_deleted")) end)
			ex.MouseButton1Click:Connect(function() execute(s.code) end)
		end
	end
	homeEmpty.Visible = n == 0
end
homeSearch:GetPropertyChangedSignal("Text"):Connect(refreshHome)
uploadBtn.MouseButton1Click:Connect(function()
	local w, h = modalSize(420, 290)
	local p = openModal(w, h, "$upload_title")
	local d = label(p, "$upload_desc", UDim2.new(1, -32, 0, 18), UDim2.fromOffset(16, 40), 11, "@muted")
	local t = input(p, "$ph_title", UDim2.new(1, -32, 0, 34), UDim2.fromOffset(16, 66))
	local sc = input(p, "$ph_script", UDim2.new(1, -32, 1, -66 - 34 - 70), UDim2.fromOffset(16, 108))
	sc.MultiLine = true; sc.TextWrapped = true; sc.TextYAlignment = Enum.TextYAlignment.Top; sc.ClipsDescendants = true
	local add = obutton(p, "$add_script", UDim2.new(1, -32, 0, 36), UDim2.new(0, 16, 1, -50), "primary")
	add.MouseButton1Click:Connect(function()
		if t.Text == "" or sc.Text == "" then toast(tr("t_fill"), "warn") return end
		saveScript(t.Text, sc.Text); closeModal()
	end)
end)

------------------------------------------------------------------
-- PÁGINA: HUB (ScriptBlox) - sem botões de filtro
------------------------------------------------------------------
local pHub = pages.hub
local hub = { query = "", page = 1, total = 1, gen = 0, strategy = nil, failed = false, loaded = false }
local hubSearch = input(pHub, "$hub_search", UDim2.new(1, -100, 0, 36), UDim2.fromOffset(0, 0))
local hubGo = obutton(pHub, "$search_btn", UDim2.fromOffset(92, 36), UDim2.new(1, -92, 0, 0), "primary")
local hubMsg = label(pHub, "", UDim2.new(1, -8, 0, 14), UDim2.fromOffset(4, 41), 11, "@muted")
local grid = make("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -62), Position = UDim2.fromOffset(0, 62), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = "@line", AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, pHub)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 10) }, grid)
local gridLayout = make("UIGridLayout", { CellPadding = UDim2.fromOffset(8, 8), CellSize = UDim2.new(1 / 3, -8, 0, 86), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
function updateGrid()
	local CW = canvas.Size.X.Offset
	local cols = (CW - 100) >= 520 and 3 or 2
	gridLayout.CellSize = UDim2.new(1 / cols, -8, 0, 86)
end
updateGrid()

local cardN = 0
local function clearGrid()
	for _, c in ipairs(grid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	cardN = 0
end
local function passes(s)
	if S.hidePatched and s.isPatched then return false end
	if S.onlyVerified and not s.verified then return false end
	if not S.showKey and s.key then return false end
	return true
end
local function isMine(s)
	local g = s.game and s.game.gameId
	return g ~= nil and (tostring(g) == placeStr or tostring(g) == gameIdStr)
end

local function openScriptModal(s)
	local w, h = modalSize(420, 200)
	local p = openModal(w, h, tostring(s.title or "Script"))
	label(p, "🎮 " .. ((s.game and s.game.name) or tr("universal_script")), UDim2.new(1, -32, 0, 20), UDim2.fromOffset(16, 46), 14, "@text", Enum.Font.GothamMedium)
	local tags = {}
	if s.verified then table.insert(tags, "✅ " .. tr("verified")) end
	if s.key then table.insert(tags, "🔑 KEY") end
	if s.isUniversal then table.insert(tags, "🌐") end
	if s.views then table.insert(tags, "👁 " .. tostring(s.views) .. " " .. tr("views")) end
	label(p, table.concat(tags, "   "), UDim2.new(1, -32, 0, 16), UDim2.fromOffset(16, 72), 11, s.verified and "@ok" or "@muted", Enum.Font.GothamBold)
	local run = obutton(p, "$exec_btn", UDim2.fromOffset(110, 36), UDim2.new(0, 16, 1, -52), "primary")
	local ed = obutton(p, "$open_editor", UDim2.fromOffset(140, 36), UDim2.new(0, 134, 1, -52))
	local sv = obutton(p, "$save", UDim2.fromOffset(90, 36), UDim2.new(0, 282, 1, -52))
	run.MouseButton1Click:Connect(function()
		closeModal()
		withCode(s, function(code) newTab(fileName(s.title), code); selectPage("exec"); execute(code) end)
	end)
	ed.MouseButton1Click:Connect(function()
		closeModal()
		withCode(s, function(code) newTab(fileName(s.title), code); selectPage("exec") end)
	end)
	sv.MouseButton1Click:Connect(function()
		closeModal()
		withCode(s, function(code) saveScript(tostring(s.title), code) end)
	end)
end

local function hubCard(s)
	cardN += 1
	local f = make("TextButton", { Text = "", BackgroundColor3 = "@panel", BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = cardN }, grid)
	corner(f, 12)
	local st = stroke(f, theme.accent, 1.5)
	table.insert(themeCallbacks, function() st.Color = theme.accent end)
	local t = label(f, tostring(s.title or "?"), UDim2.new(1, s.verified and -96 or -20, 0, 28), UDim2.fromOffset(10, 6), 11, "@text", Enum.Font.GothamBold)
	t.TextWrapped = true; t.TextYAlignment = Enum.TextYAlignment.Top
	if s.verified then
		local v = make("TextLabel", {
			Text = "$verified", Size = UDim2.fromOffset(76, 18), Position = UDim2.new(1, -84, 0, 7), BackgroundColor3 = "@accent",
			TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 9, BorderSizePixel = 0,
		}, f)
		corner(v, 9)
	end
	local g = label(f, (s.game and s.game.name) or tr("universal_script"), UDim2.new(1, -20, 0, 30), UDim2.fromOffset(10, 36), 13, "@muted", Enum.Font.GothamMedium)
	g.TextWrapped = true; g.TextYAlignment = Enum.TextYAlignment.Top
	local extra = (s.key and "  🔑" or "") .. (s.isUniversal and "  🌐" or "") .. (isMine(s) and "  ⭐" or "")
	label(f, tostring(s.views or 0) .. " " .. tr("views") .. extra, UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 1, -20), 11, "@text", Enum.Font.GothamBold)
	f.MouseButton1Click:Connect(function() openScriptModal(s) end)
end

-- busca principal: 1) pelo ID do jogo, 2) pelo nome (IDs iguais primeiro), 3) universais
local function fetchScripts()
	if hub.query ~= "" then
		local d, err = api("search", { q = hub.query, page = hub.page, max = 20 })
		if not d then return nil, nil, nil, err end
		local r = d.result or {}
		return r.scripts or {}, r.totalPages or 1, tr("hub_results", hub.query)
	end
	if hub.strategy == nil or hub.strategy == "place" then
		local d, err = api("fetch", { placeId = game.PlaceId, page = hub.page, max = 20 })
		if not d then return nil, nil, nil, err end
		local r = d.result or {}
		local mine = {}
		for _, s in ipairs(r.scripts or {}) do if isMine(s) then mine[#mine + 1] = s end end
		if #mine > 0 or hub.strategy == "place" then
			hub.strategy = "place"
			return mine, r.totalPages or 1, tr("hub_game", gameName, placeStr)
		end
	end
	if hub.strategy == nil or hub.strategy == "name" then
		local d, err = api("search", { q = gameName, page = hub.page, max = 20 })
		if not d then return nil, nil, nil, err end
		local r = d.result or {}
		local sc = r.scripts or {}
		if #sc > 0 then
			hub.strategy = "name"
			table.sort(sc, function(a, b) return (isMine(a) and 1 or 0) > (isMine(b) and 1 or 0) end)
			return sc, r.totalPages or 1, tr("hub_game_name", placeStr, gameName)
		end
	end
	hub.strategy = "uni"
	local d, err = api("fetch", { universal = 1, page = hub.page, max = 20 })
	if not d then return nil, nil, nil, err end
	local r = d.result or {}
	return r.scripts or {}, r.totalPages or 1, tr("hub_universal")
end

function loadHub(reset)
	hub.loaded = true; hub.failed = false
	if reset then hub.page = 1; hub.strategy = nil; clearGrid() end
	local more = grid:FindFirstChild("More"); if more then more:Destroy() end
	hub.gen += 1
	local gen = hub.gen
	hubMsg.Text = tr("loading")
	task.spawn(function()
		local list, total, note, err = fetchScripts()
		if gen ~= hub.gen then return end
		if not list then
			hub.failed = true
			hubMsg.Text = tr("hub_fail")
			log(tr("hub_fail") .. " " .. tostring(err), "warn")
			return
		end
		hub.total = total or 1
		local shown = 0
		for _, s in ipairs(list) do if passes(s) then hubCard(s); shown += 1 end end
		hubMsg.Text = ("%s  |  %s"):format(note, tr("hub_page", hub.page, hub.total))
		if shown == 0 and hub.page == 1 then hubMsg.Text = tr("hub_nothing") end
		if hub.page < hub.total then
			local m = make("TextButton", {
				Name = "More", Text = "$load_more", BackgroundColor3 = "@panel", TextColor3 = "@accent", Font = Enum.Font.GothamBold,
				TextSize = 13, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = 1e6,
			}, grid)
			corner(m, 12); stroke(m, "@accent", 1.5)
			m.MouseButton1Click:Connect(function() hub.page += 1; loadHub(false) end)
		end
	end)
end
local function doSearch()
	hub.query = hubSearch.Text:match("^%s*(.-)%s*$")
	loadHub(true)
end
hubGo.MouseButton1Click:Connect(doSearch)
hubSearch.FocusLost:Connect(function(enter) if enter then doSearch() end end)
-- apagou a pesquisa -> volta para os scripts do jogo atual
hubSearch:GetPropertyChangedSignal("Text"):Connect(function()
	if hubSearch.Text:match("^%s*$") and hub.query ~= "" then hub.query = ""; loadHub(true) end
end)

------------------------------------------------------------------
-- PÁGINA: CONFIGURAÇÕES
------------------------------------------------------------------
local pSet = pages.settings
local filter = "all"
local rows = {}
local function refreshSettings()
	local q = setSearchBox and setSearchBox.Text:lower() or ""
	for _, r in ipairs(rows) do
		local m = q == "" or tr(r.nameKey):lower():find(q, 1, true) or (r.descKey and tr(r.descKey):lower():find(q, 1, true))
		local okf
		if r.setting then okf = filter == "all" or (filter == "on" and S[r.setting]) or (filter == "off" and not S[r.setting])
		else okf = filter == "all" end
		r.frame.Visible = (m and okf) and true or false
	end
end
local fbar = make("Frame", { Size = UDim2.fromOffset(250, 38), BackgroundColor3 = "@panel", BorderSizePixel = 0 }, pSet)
corner(fbar, 12); stroke(fbar, "@accent", 1.5)
segmented(fbar, { { "on", "$set_enabled" }, { "off", "$set_disabled" }, { "all", "$set_all" } },
	UDim2.new(1, -12, 1, -10), UDim2.fromOffset(6, 5), "all", function(k) filter = k; refreshSettings() end)
local setSearchBox = input(pSet, "$set_search", UDim2.new(1, -258, 0, 38), UDim2.fromOffset(258, 0))
setSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshSettings)
local setList = make("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -48), Position = UDim2.fromOffset(0, 48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = "@line", AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, pSet)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, setList)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 10) }, setList)

local afkConn
local function setAntiAfk(on)
	if afkConn then afkConn:Disconnect(); afkConn = nil end
	if on then
		afkConn = player.Idled:Connect(function()
			local vu = game:GetService("VirtualUser"); vu:CaptureController(); vu:ClickButton2(Vector2.new())
		end)
	end
end
local function addRow(nameKey, descKey, order, rightW, setting)
	local f = make("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = "@panel", BorderSizePixel = 0, LayoutOrder = order }, setList)
	corner(f, 12); stroke(f, "@accent", 1.5)
	label(f, "$" .. nameKey, UDim2.new(0, 140, 1, 0), UDim2.fromOffset(16, 0), 14, "@text", Enum.Font.GothamBold)
	local d
	if descKey then
		d = label(f, "$" .. descKey, UDim2.new(1, -(176 + rightW), 1, 0), UDim2.fromOffset(160, 0), 11, "@muted")
	else
		d = label(f, "", UDim2.new(1, -(176 + rightW), 1, 0), UDim2.fromOffset(160, 0), 11, "@muted")
	end
	d.TextWrapped = true; d.TextTruncate = Enum.TextTruncate.None
	table.insert(rows, { frame = f, nameKey = nameKey, descKey = descKey, setting = setting })
	return f, d
end
local OPTIONS = {
	{ "antiAfk", "opt_antiafk", "opt_antiafk_d" }, { "notifications", "opt_notif", "opt_notif_d" },
	{ "hidePatched", "opt_hidepatched", "opt_hidepatched_d" }, { "onlyVerified", "opt_verified", "opt_verified_d" },
	{ "showKey", "opt_key", "opt_key_d" },
}
for i, o in ipairs(OPTIONS) do
	local f = addRow(o[2], o[3], i, 60, o[1])
	makeToggle(f, S[o[1]], function(v)
		S[o[1]] = v; persist()
		if o[1] == "antiAfk" then setAntiAfk(v) end
		if o[1] == "hidePatched" or o[1] == "onlyVerified" or o[1] == "showKey" then hub.loaded = false end
		refreshSettings()
	end)
end
-- idioma
do
	local f = addRow("opt_lang", "opt_lang_d", 20, 290)
	segmented(f, LANGS, UDim2.fromOffset(280, 30), UDim2.new(1, -292, 0.5, -15), langCode, function(code)
		applyLang(code); persist(); toast(tr("t_lang"), "ok")
	end)
end
-- tema
do
	local f, d = addRow("opt_theme", nil, 21, 270)
	local function updDesc() d.Text = tr("theme_current", findTheme(themeId).names[langCode] or findTheme(themeId).names.en) end
	updDesc(); table.insert(langCallbacks, updDesc)
	local sw = make("Frame", { Size = UDim2.fromOffset(#THEMES * 36, 30), Position = UDim2.new(1, -(#THEMES * 36 + 8), 0.5, -15), BackgroundTransparency = 1 }, f)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center }, sw)
	local strokes = {}
	local function paintSw() for id, st in pairs(strokes) do st.Transparency = id == themeId and 0 or 1 end end
	for i, t in ipairs(THEMES) do
		local b = make("TextButton", { Text = "", Size = UDim2.fromOffset(30, 30), BackgroundColor3 = t.panel, BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = i }, sw)
		corner(b, 15)
		local st = stroke(b, t.accent, 2.5); strokes[t.id] = st
		local dot = make("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = t.accent, BorderSizePixel = 0 }, b)
		corner(dot, 7)
		b.MouseButton1Click:Connect(function()
			applyTheme(t.id); paintSw(); updDesc(); persist(); toast(tr("t_theme"), "ok")
		end)
	end
	paintSw()
end

------------------------------------------------------------------
-- NAVEGAÇÃO (barra lateral direita)
------------------------------------------------------------------
local PAGES = { { "home", "🏠" }, { "exec", "🎮" }, { "hub", "☁️" }, { "settings", "⚙️" }, { "console", "💻" } }
local sideBtns, currentPage = {}, "exec"
local function paintSide()
	for n, s in pairs(sideBtns) do
		local on = n == currentPage
		s.b.BackgroundColor3 = on and theme.accent or theme.panel2
		s.st.Color = on and Color3.new(1, 1, 1) or theme.line
	end
end
table.insert(themeCallbacks, paintSide)
for i, d in ipairs(PAGES) do
	local b = make("TextButton", {
		Text = d[2], Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(8, 8 + (i - 1) * 48), BackgroundColor3 = theme.panel2,
		TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0,
	}, side)
	corner(b, 12)
	sideBtns[d[1]] = { b = b, st = stroke(b, theme.line, 1.5) }
	b.MouseButton1Click:Connect(function() selectPage(d[1]) end)
end
local exitBtn = make("TextButton", {
	Text = "🚪", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 8, 1, -52), BackgroundColor3 = "@panel2", TextSize = 20,
	Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0,
}, side)
corner(exitBtn, 12); stroke(exitBtn, "@err", 1.5)

function selectPage(name)
	currentPage = name
	for n, p in pairs(pages) do p.Visible = n == name end
	local pg = pages[name]
	pg.Position = UDim2.fromOffset(0, 10); tween(pg, 0.18, { Position = UDim2.fromOffset(0, 0) })
	paintSide()
	menu.Visible = false
	if name == "home" then refreshHome() end
	if name == "hub" and (not hub.loaded or hub.failed) then loadHub(true) end
end

------------------------------------------------------------------
-- BOTÃO FLUTUANTE: imagem com contorno, arrastável, preso à tela, posição salva
------------------------------------------------------------------
local logoBtn = make("ImageButton", {
	Name = "OpenButton", Size = UDim2.fromOffset(BTN_SIZE, BTN_SIZE), BackgroundColor3 = "@panel", Image = LOGO_IMAGE,
	ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 100,
}, gui)
corner(logoBtn, 12); stroke(logoBtn, "@accent", 2.2)
if LOGO_IMAGE == "" then
	label(logoBtn, "D", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), 22, "@accent", Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
end
local function placeButton()
	local vp = gui.AbsoluteSize
	local rx, ry = math.max(vp.X - BTN_SIZE, 1), math.max(vp.Y - BTN_SIZE, 1)
	btnPos.x = math.clamp(btnPos.x, 0, 1); btnPos.y = math.clamp(btnPos.y, 0, 1)
	logoBtn.Position = UDim2.fromOffset(math.floor(btnPos.x * rx), math.floor(btnPos.y * ry))
end
placeButton()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeButton)

local opened = false
local function setOpen(v)
	opened = v
	if v then
		root.Visible = true; popScale.Scale = 0.9
		tween(popScale, 0.2, { Scale = 1 })
		logoBtn.Visible = false
	else
		closeModal(); menu.Visible = false
		tween(popScale, 0.15, { Scale = 0.9 })
		task.delay(0.15, function() if not opened then root.Visible = false end end)
		logoBtn.Visible = true; placeButton()
	end
end
local dragging, moved, dStart, bStart = false, false, Vector2.zero, Vector2.zero
logoBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true; moved = false; dStart = Vector2.new(i.Position.X, i.Position.Y); bStart = logoBtn.AbsolutePosition
	end
end)
UIS.InputChanged:Connect(function(i)
	if not dragging then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local delta = Vector2.new(i.Position.X, i.Position.Y) - dStart
		if delta.Magnitude > 6 then moved = true end
		if moved then
			local vp = gui.AbsoluteSize
			local rx, ry = math.max(vp.X - BTN_SIZE, 1), math.max(vp.Y - BTN_SIZE, 1)
			local nx = math.clamp(bStart.X + delta.X, 0, rx)   -- nunca sai da tela
			local ny = math.clamp(bStart.Y + delta.Y, 0, ry)
			btnPos.x, btnPos.y = nx / rx, ny / ry
			logoBtn.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
		end
	end
end)
UIS.InputEnded:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		dragging = false
		if moved then persist() else setOpen(true) end
	end
end)
exitBtn.MouseButton1Click:Connect(function() setOpen(false) end)
UIS.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.RightShift then setOpen(not opened) end end)

------------------------------------------------------------------
-- LOOPS
------------------------------------------------------------------
local fps = 60
RunService.RenderStepped:Connect(function(dt) fps = fps * 0.92 + (1 / math.max(dt, 1e-3)) * 0.08 end)
task.spawn(function()
	local k = 0
	while gui.Parent do
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		local hex = theme.accent:ToHex()
		statLbls[1].Text = ("<font color='#%s'><b>%d</b></font> FPS"):format(hex, math.floor(fps))
		statLbls[2].Text = ("<font color='#%s'><b>%d</b></font> ms"):format(hex, ping)
		statLbls[3].Text = ("<font color='#%s'><b>%d</b></font> 👥"):format(hex, #Players:GetPlayers())
		k += 1
		if k % 4 == 0 and dirty then flush() end
		task.wait(0.5)
	end
end)

------------------------------------------------------------------
-- INÍCIO
------------------------------------------------------------------
applyTheme(themeId)
refreshHome(); refreshSettings()
selectPage("exec")
setAntiAfk(S.antiAfk)
log(tr("l_loaded", gameName))
log(HAS_LOAD and tr("l_load_ok") or tr("l_load_no"), HAS_LOAD and "ok" or "warn")
task.delay(0.5, function() loadHub(true) end)   -- já carrega os scripts do jogo atual
