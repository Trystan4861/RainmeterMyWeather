local resultCount = 10
local pageSize = 5
local results = {}
local selectedResult = 0
local currentPage = 1
local dropdownOpen = false
local themePageSize = 5
local themePage = 0
local themeCount = 0
local themeNames = {}
local themeDropdownOpen = false

local function getValue(name, fallback)
	return SKIN:GetVariable(name, fallback or '')
end

local function setOption(meter, option, value)
	SKIN:Bang('!SetOption', meter, option, value)
	SKIN:Bang('!UpdateMeter', meter)
end

local function setText(meter, value)
	setOption(meter, 'Text', value or '')
end

local function setMeterVisible(meter, visible)
	SKIN:Bang(visible and '!ShowMeter' or '!HideMeter', meter)
	SKIN:Bang('!UpdateMeter', meter)
end

local function setStatus(key)
	local message = key and getValue(key, '') or ''
	setText('MeterStatus', message)
	setMeterVisible('MeterStatus', message ~= '')
	SKIN:Bang('!Redraw')
end

local function trim(value)
	return (value or ''):match('^%s*(.-)%s*$')
end

local function getMeasureValue(name)
	local measure = SKIN:GetMeasure(name)
	if not measure then
		return ''
	end
	return trim(measure:GetStringValue())
end

local function getSettingsPath()
	return SKIN:MakePathAbsolute('..\\@Resources\\WeatherLocation.inc')
end

local function writeSetting(key, value)
	local path = getSettingsPath()
	local input, readError = io.open(path, 'rb')
	if not input then
		print('Unable to read weather settings: ' .. tostring(readError))
		return false
	end

	local content, contentError = input:read('*a')
	input:close()
	if not content then
		print('Unable to read weather settings: ' .. tostring(contentError))
		return false
	end

	local lineEnding = content:find('\r\n', 1, true) and '\r\n' or '\n'
	local lines = {}
	for line in (content .. '\n'):gmatch('(.-)\r?\n') do
		lines[#lines + 1] = line
	end

	local variablesFound = false
	local variablesEnd = #lines + 1
	local settingFound = false
	for index, line in ipairs(lines) do
		local normalizedLine = line:gsub('^\239\187\191', '')
		if normalizedLine:match('^%s*%[Variables%]%s*$') then
			variablesFound = true
		elseif variablesFound and normalizedLine:match('^%s*%[') then
			variablesEnd = index
			break
		elseif variablesFound and normalizedLine:sub(1, #key + 1) == key .. '=' then
			lines[index] = key .. '=' .. tostring(value)
			settingFound = true
			break
		end
	end

	if not variablesFound then
		print('Weather settings have no [Variables] section: ' .. path)
		return false
	end
	if not settingFound then
		table.insert(lines, variablesEnd, key .. '=' .. tostring(value))
	end

	local output, writeError = io.open(path, 'wb')
	if not output then
		print('Unable to write weather settings: ' .. tostring(writeError))
		return false
	end
	local success, outputError = output:write(table.concat(lines, lineEnding))
	local closeSuccess, closeError = output:close()
	if not success or not closeSuccess then
		print('Unable to write weather settings: ' .. tostring(outputError or closeError))
		return false
	end
	return true
end

local function getMainConfig()
	local config = getValue('MainConfig')
	if config == '' then
		print('Weather configuration is missing MainConfig; open it from the weather widget.')
		return nil
	end
	return config
end

local function getAppVersion()
	local path = SKIN:MakePathAbsolute('..\\Weather.ini')
	local file, openError = io.open(path, 'r')
	if not file then
		print('Unable to read application version from ' .. path .. ': ' .. tostring(openError))
		return nil
	end

	local currentSection
	for line in file:lines() do
		local section = line:match('^%s*%[([^%]]+)%]%s*$')
		if section then
			currentSection = section
		elseif currentSection == 'Metadata' then
			local version = line:match('^%s*Version%s*=%s*(.-)%s*$')
			if version and version ~= '' then
				file:close()
				return version
			end
		end
	end
	file:close()

	print('Unable to find Version in [Metadata] of ' .. path)
	return nil
end

local function setPageControls()
	local pageCount = math.max(1, math.ceil(#results / pageSize))
	local first = (currentPage - 1) * pageSize + 1
	local last = math.min(currentPage * pageSize, #results)
	local visible = dropdownOpen and pageCount > 1

	setText('MeterPageText', string.format('%s %d-%d / %d', getValue('ResultsPage', 'PAGE'), first, last, #results))
	setMeterVisible('MeterResultCount', not visible)
	setMeterVisible('MeterPreviousPage', visible and currentPage > 1)
	setMeterVisible('MeterNextPage', visible and currentPage < pageCount)
	setMeterVisible('MeterPageText', visible)
end

local function setDropdown(open)
	dropdownOpen = open and #results > 0
	setMeterVisible('MeterDropdownPanel', dropdownOpen)

	for slot = 1, pageSize do
		local resultIndex = (currentPage - 1) * pageSize + slot
		local item = results[resultIndex]
		local visible = dropdownOpen and item ~= nil
		local card = 'MeterDropdownCard' .. slot
		local nameMeter = 'MeterDropdownName' .. slot
		local metaMeter = 'MeterDropdownMeta' .. slot

		if visible then
			setText(nameMeter, item.name)
			setText(metaMeter, item.meta)
			local fill = resultIndex == selectedResult and '45,43,39,255' or '34,40,51,255'
			local stroke = resultIndex == selectedResult and '252,145,0,255' or '54,64,79,255'
			setOption(card, 'Shape', 'Rectangle 0,0,326,30,6 | Fill Color ' .. fill .. ' | StrokeWidth 1 | Stroke Color ' .. stroke)
		end

		setMeterVisible(card, visible)
		setMeterVisible(nameMeter, visible)
		setMeterVisible(metaMeter, visible)
	end

	setText('MeterDropdownArrow', dropdownOpen and '^' or 'v')
	setPageControls()
	SKIN:Bang('!Redraw')
end

local function styleLanguageOptions()
	local language = getValue('Language', 'en')
	for code, suffix in pairs({en = 'EN', es = 'ES'}) do
		local selected = language == code
		local fill = selected and '45,43,39,255' or '34,40,51,255'
		local stroke = selected and '252,145,0,255' or '54,64,79,255'
		setOption('MeterLanguageOption' .. suffix, 'Shape', 'Rectangle 0,0,108,23,4 | Fill Color ' .. fill .. ' | StrokeWidth 1 | Stroke Color ' .. stroke)
		setOption('MeterLanguageLabel' .. suffix, 'FontColor', selected and '252,145,0,255' or '238,241,246,255')
	end

	SKIN:Bang('!Redraw')
end

local function renderSelection()
	local item = results[selectedResult]
	if not item then
		setText('MeterDropdownPlaceholder', getValue('SelectLocationPlaceholder', 'Choose a location'))
		setMeterVisible('MeterDropdownPlaceholder', true)
		setMeterVisible('MeterDropdownName', false)
		setMeterVisible('MeterDropdownMeta', false)
		setText('MeterDropdownMeta', '')
		setMeterVisible('MeterSaveButton', false)
		setMeterVisible('MeterSaveArrow', false)
		return
	end

	setMeterVisible('MeterDropdownPlaceholder', false)
	setMeterVisible('MeterDropdownName', true)
	setMeterVisible('MeterDropdownMeta', item.meta ~= '')
	setText('MeterDropdownName', item.name)
	setText('MeterDropdownMeta', item.meta)
	setMeterVisible('MeterSaveButton', true)
	setMeterVisible('MeterSaveArrow', true)
end

local function updateUnitButtons(unit)
	local celsiusFill = unit == 'celsius' and '58,65,78,255' or '34,40,51,255'
	local fahrenheitFill = unit == 'fahrenheit' and '58,65,78,255' or '34,40,51,255'
	local activeStroke = '252,145,0,255'
	local inactiveStroke = '54,64,79,255'
	setOption('MeterCelsiusButton', 'Shape', 'Rectangle 0,0,52,34,6 | Fill Color ' .. celsiusFill .. ' | StrokeWidth 1 | Stroke Color ' .. (unit == 'celsius' and activeStroke or inactiveStroke))
	setOption('MeterFahrenheitButton', 'Shape', 'Rectangle 0,0,54,34,6 | Fill Color ' .. fahrenheitFill .. ' | StrokeWidth 1 | Stroke Color ' .. (unit == 'fahrenheit' and activeStroke or inactiveStroke))
end

local function themePageCount()
	return math.max(1, math.ceil(themeCount / themePageSize))
end

local function updateThemeDropdown(selectedTheme)
	selectedTheme = selectedTheme or getValue('WeatherTheme', 'Tick')
	setText('MeterThemeCurrent', selectedTheme)
	setMeterVisible('MeterThemeDropdownPanel', themeDropdownOpen)

	local activeStroke = '252,145,0,255'
	local inactiveStroke = '54,64,79,255'
	for slot = 1, themePageSize do
		local name = themeNames[slot]
		local button = 'MeterThemeOptionButton' .. slot
		local label = 'MeterThemeOptionLabel' .. slot
		local visible = themeDropdownOpen and name ~= nil
		if name then
			local selected = selectedTheme == name
			local fill = selected and '58,65,78,255' or '34,40,51,255'
			local stroke = selected and activeStroke or inactiveStroke
			setOption(button, 'Shape', 'Rectangle 0,0,154,22,4 | Fill Color ' .. fill .. ' | StrokeWidth 1 | Stroke Color ' .. stroke)
			setText(label, name)
			setOption(label, 'FontColor', selected and '252,145,0,255' or '238,241,246,255')
		else
			setText(label, '')
		end
		setMeterVisible(button, visible)
		setMeterVisible(label, visible)
	end

	local pages = themePageCount()
	setText('MeterThemePage', string.format('%s %d/%d', getValue('ResultsPage', 'PG.'), themePage + 1, pages))
	setMeterVisible('MeterThemePrevious', themeDropdownOpen and themePage > 0)
	setMeterVisible('MeterThemeNext', themeDropdownOpen and themePage + 1 < pages)
	setMeterVisible('MeterThemePage', themeDropdownOpen and pages > 1)
	SKIN:Bang('!Redraw')
end

function LoadThemes()
	local countMeasure = SKIN:GetMeasure('MeasureThemeFolderCount')
	if not countMeasure then
		print('Unable to read the weather theme folder count.')
		themeCount = 0
		themeNames = {}
		themeDropdownOpen = false
		updateThemeDropdown()
		setStatus('StatusThemeListError')
		return
	end

	SKIN:Bang('!UpdateMeasure', 'MeasureThemeFolderCount')
	themeCount = math.max(0, math.floor(countMeasure:GetValue()))
	themePage = math.min(themePage, themePageCount() - 1)
	themeNames = {}
	for slot = 1, themePageSize do
		local measureName = 'MeasureThemeFolder' .. slot
		local index = themePage * themePageSize + slot
		SKIN:Bang('!SetOption', measureName, 'Index', index)
		SKIN:Bang('!UpdateMeasure', measureName)
		local name = getMeasureValue(measureName)
		if name ~= '' then
			themeNames[slot] = name
		end
	end

	if themeCount == 0 then
		themeDropdownOpen = false
		setStatus('StatusThemeListError')
	else
		setStatus(nil)
	end
	updateThemeDropdown()
end

local function setThemeDropdown(open)
	themeDropdownOpen = open and themeCount > 0
	updateThemeDropdown()
end

function ToggleThemeDropdown()
	if themeDropdownOpen then
		setThemeDropdown(false)
		return
	end
	if dropdownOpen then
		setDropdown(false)
	end
	themePage = 0
	themeDropdownOpen = true
	updateThemeDropdown()
	SKIN:Bang('!CommandMeasure', 'MeasureThemeFolders', 'Update')
end

function PreviousThemePage()
	if themePage > 0 then
		themePage = themePage - 1
		LoadThemes()
	end
end

function NextThemePage()
	if themePage + 1 < themePageCount() then
		themePage = themePage + 1
		LoadThemes()
	end
end

function SelectThemeSlot(slot)
	local theme = themeNames[tonumber(slot)]
	if not theme then
		print('Requested weather theme slot is unavailable: ' .. tostring(slot))
		setStatus('StatusThemeUnavailable')
		return
	end
	SetTheme(theme)
end

function Initialize()
	results = {}
	selectedResult = 0
	currentPage = 1
	dropdownOpen = false
	themePage = 0
	themeCount = 0
	themeNames = {}
	themeDropdownOpen = false
	local appVersion = getAppVersion()
	if appVersion then
		setText('MeterHeaderVersion', 'v' .. appVersion)
	end
	renderSelection()
	setDropdown(false)
	styleLanguageOptions()
	updateUnitButtons(getValue('TemperatureUnit', 'celsius'))
	updateThemeDropdown()
	setStatus(nil)
	SKIN:Bang('!CommandMeasure', 'MeasureThemeFolders', 'Update')
end

function BeginSearch()
	results = {}
	selectedResult = 0
	currentPage = 1
	dropdownOpen = false
	renderSelection()
	setDropdown(false)
	setText('MeterResultCount', '')
	setStatus('StatusSearching')
end

function ShowNetworkError()
	results = {}
	selectedResult = 0
	renderSelection()
	setDropdown(false)
	setText('MeterResultCount', '')
	setStatus('StatusNetworkError')
end

function LoadResults()
	results = {}
	selectedResult = 0
	currentPage = 1

	for index = 0, resultCount - 1 do
		local name = getMeasureValue('MeasureGeoName' .. index)
		if name ~= '' then
			local admin = getMeasureValue('MeasureGeoAdmin' .. index)
			local country = getMeasureValue('MeasureGeoCountry' .. index)
			local latitude = getMeasureValue('MeasureGeoLatitude' .. index)
			local longitude = getMeasureValue('MeasureGeoLongitude' .. index)
			local metaParts = {}
			local fullParts = {name}

			if admin ~= '' then
				metaParts[#metaParts + 1] = admin
				fullParts[#fullParts + 1] = admin
			end
			if country ~= '' then
				metaParts[#metaParts + 1] = country
				fullParts[#fullParts + 1] = country
			end

			if latitude ~= '' and longitude ~= '' then
				results[#results + 1] = {
					name = name,
					admin = admin,
					country = country,
					latitude = latitude,
					longitude = longitude,
					meta = table.concat(metaParts, ' - '),
					full = table.concat(fullParts, ', ')
				}
			end
		end
	end

	if #results == 0 then
		renderSelection()
		setDropdown(false)
		setText('MeterResultCount', '0 ' .. getValue('ResultCountPlural', 'matches'))
		setStatus(nil)
		return
	end

	selectedResult = 1
	local countLabel = #results == 1 and getValue('ResultCountSingular', 'match') or getValue('ResultCountPlural', 'matches')
	setText('MeterResultCount', #results .. ' ' .. countLabel)
	renderSelection()
	setDropdown(true)
	setStatus(nil)
end

function ToggleDropdown()
	if themeDropdownOpen then
		setThemeDropdown(false)
	end
	setDropdown(not dropdownOpen)
end

function SelectResult(slot)
	local index = (currentPage - 1) * pageSize + tonumber(slot)
	if not results[index] then
		return
	end

	selectedResult = index
	renderSelection()
	setDropdown(false)
	setStatus(nil)
end

function PreviousPage()
	if currentPage > 1 then
		currentPage = currentPage - 1
		setDropdown(true)
	end
end

function NextPage()
	if currentPage < math.ceil(#results / pageSize) then
		currentPage = currentPage + 1
		setDropdown(true)
	end
end

function SetUnit(unit)
	if unit ~= 'celsius' and unit ~= 'fahrenheit' then
		return
	end

	local mainConfig = getMainConfig()
	if not mainConfig then
		return
	end

	local symbol = unit == 'celsius' and '\194\176C' or '\194\176F'
	local code = unit == 'celsius' and 0 or 1
	if not writeSetting('TemperatureUnit', unit)
		or not writeSetting('TemperatureSymbol', symbol)
		or not writeSetting('TemperatureUnitCode', code) then
		setStatus('StatusSettingsError')
		return
	end
	updateUnitButtons(unit)
	setStatus(nil)
	SKIN:Bang('!Refresh', mainConfig)
end

function SetTheme(theme)
	local isAvailable = false
	for _, availableTheme in pairs(themeNames) do
		if availableTheme == theme then
			isAvailable = true
			break
		end
	end
	if not isAvailable then
		setStatus('StatusThemeUnavailable')
		return
	end

	local mainConfig = getMainConfig()
	if not mainConfig then
		return
	end

	if not writeSetting('WeatherTheme', theme) then
		setStatus('StatusSettingsError')
		return
	end
	themeDropdownOpen = false
	SKIN:Bang('!SetVariable', 'WeatherTheme', theme)
	updateThemeDropdown(theme)
	SKIN:Bang('!SetVariable', 'WeatherTheme', theme, mainConfig)
	SKIN:Bang('!CommandMeasure', 'MeasureWeatherInit', 'UpdateSharedIcons()', mainConfig)
	for _, meter in ipairs({'MeterWeatherIcon', 'MeterMaxIcon', 'MeterMinIcon', 'MeterWindIcon', 'MeterRainIcon'}) do
		SKIN:Bang('!UpdateMeter', meter, mainConfig)
	end
	SKIN:Bang('!Redraw', mainConfig)
	setStatus(nil)
end

function SaveSelectedLocation()
	local item = results[selectedResult]
	if not item then
		setStatus(nil)
		return
	end

	local mainConfig = getMainConfig()
	if not mainConfig then
		return
	end

	if not writeSetting('Latitude', item.latitude)
		or not writeSetting('Longitude', item.longitude)
		or not writeSetting('LocationName', item.full) then
		setStatus('StatusSettingsError')
		return
	end
	SKIN:Bang('!Refresh', mainConfig)
	setStatus('StatusSaved')
end
