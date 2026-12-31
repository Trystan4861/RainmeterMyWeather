local sharedIcons = {
	{meter = 'MeterMaxIcon', file = 'temperature_max.png'},
	{meter = 'MeterMinIcon', file = 'temperature_min.png'},
	{meter = 'MeterWindIcon', file = 'wind.png'}
}

local function fileExists(path)
	local file, openError, errorCode = io.open(SKIN:MakePathAbsolute(path), 'rb')
	if file then
		file:close()
		return true
	end
	if errorCode ~= 2 then
		print('Unable to inspect weather icon ' .. path .. ': ' .. tostring(openError))
	end
	return false
end

function UpdateSharedIcons()
	local theme = SKIN:GetVariable('WeatherTheme')
	for _, icon in ipairs(sharedIcons) do
		local themePath = '@Resources\\Skins\\' .. theme .. '\\' .. icon.file
		local fallbackPath = '@Resources\\Common\\' .. icon.file
		local imagePath = fileExists(themePath) and themePath or fallbackPath
		if not fileExists(imagePath) then
			print('Unable to find shared weather icon fallback: ' .. fallbackPath)
		else
			SKIN:Bang('!SetOption', icon.meter, 'ImageName', imagePath)
			SKIN:Bang('!UpdateMeter', icon.meter)
		end
	end
	SKIN:Bang('!Redraw')
end

function Initialize()
	UpdateSharedIcons()

	local path = '@Resources\\WeatherLocation.inc'
	local file, openError, errorCode = io.open(SKIN:MakePathAbsolute(path), 'r')
	if file then
		file:close()
		return
	end
	if errorCode ~= 2 then
		print('Unable to check WeatherLocation.inc: ' .. tostring(openError))
		return
	end

	local defaults, readError = SKIN:ReadTextFile('@Resources\\WeatherLocation.default.inc')
	if not defaults then
		print('Unable to read default weather settings: ' .. tostring(readError))
		return
	end

	local success, errorMessage = SKIN:WriteTextFile(path, defaults, 'UTF-8')
	if not success then
		print('Unable to create WeatherLocation.inc: ' .. tostring(errorMessage))
		return
	end

	SKIN:Bang('!Refresh', SKIN:GetVariable('CURRENTCONFIG'))
end
