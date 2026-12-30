function Initialize()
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
