local resultCount = 10
local pageSize = 5
local results = {}
local selectedResult = 0
local currentPage = 1
local dropdownOpen = false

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
	SKIN:Bang('!WriteKeyValue', 'Variables', key, tostring(value), getSettingsPath())
end

local function getMainConfig()
	local config = getValue('MainConfig')
	if config == '' then
		print('Weather configuration is missing MainConfig; open it from the weather widget.')
		return nil
	end
	return config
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

function Initialize()
	results = {}
	selectedResult = 0
	currentPage = 1
	dropdownOpen = false
	renderSelection()
	setDropdown(false)
	styleLanguageOptions()
	updateUnitButtons(getValue('TemperatureUnit', 'celsius'))
	setStatus(nil)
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
	writeSetting('TemperatureUnit', unit)
	writeSetting('TemperatureSymbol', symbol)
	writeSetting('TemperatureUnitCode', code)
	updateUnitButtons(unit)
	SKIN:Bang('!Refresh', mainConfig)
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

	writeSetting('Latitude', item.latitude)
	writeSetting('Longitude', item.longitude)
	writeSetting('LocationName', item.full)
	SKIN:Bang('!Refresh', mainConfig)
	setStatus('StatusSaved')
end
