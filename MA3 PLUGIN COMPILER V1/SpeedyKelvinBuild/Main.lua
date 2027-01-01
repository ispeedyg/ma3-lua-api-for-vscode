local function loadComponent(_name)
	error("Run the compiled XML built by build_plugin.py.")
end

local KT = loadComponent("KT")

local function Main()
	function split_string(inputstr, sep) -- i use this function to seperate RGB valiues
		if sep == nil then
			sep = "%s"
		end
		local t = {}
		for part in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
			table.insert(t, part)
		end
		return t
	end

	local kelvinBox = MessageBox({
		title = "Enter a valid hundreths number between 1000 and 12000", -- this is the title of the message box
		titleTextColor = 1.04, -- Supposed to reference the colortheme in the showfile. Toy with it
		backColor = 1.14,
		icon = "arrow_down",
		message = " YOU MUST ENTER A VALID NUMBER \n THAT IS DIVISIBLE BY 100 BETWEEN \n 1000 and 12000",
		messageTextColor = 1.04,
		message_align_h = Enums.AlignmentH["Center"], -- can be .Center
		messageTextSize = "26", -- doesn't do anything
		autoCloseOnInput = false,
		timeout = 10000,
		timeoutResultCancel = true,
		timeoutResultD = 88, -- optional specific value if it times out

		inputs = {
			{
				name = "Kelvin:",
				value = "Between 1000 - 12000 in hundreths",
				whiteFilter = "1234567890",
				vkPlugin = "NumericInput",
				maxTextLength = 5,
			},
		},
		commands = {
			{
				value = 1988,
				name = "OK",
			},
			{
				value = 00,
				name = "Cancel",
			},
		},
	})
	local success = kelvinBox.success
	local result = kelvinBox.result
	local inputs = kelvinBox.inputs
	if result == 1988 then
		for key, value in pairs(inputs) do
			kel = value
		end

		local kelvin = tonumber(kel)
		kel = {}
		if type(kelvin) == "number" and kelvin % 100 == 0 and kelvin >= 1000 and kelvin <= 12000 then
			-- Echo(kelvin) -- For troubleshooting
			local value = KT[kelvin]
			local result2 = split_string(value, "(,)")
			Answer = {}
			for x, value in ipairs(result2) do
				table.insert(Answer, x, value)
			end

			if Answer == nil then
				return Printf("Enter a valid hundreths between 1000 and 12000")
			end
			if Answer ~= nil then
				for i = 1, 3 do
					local x = Answer[i]
					if i == 1 then
						Cmd('Attribute "ColorRGB_R" At Decimal8 ' .. tostring(x)) -- sets R value
					elseif i == 2 then
						Cmd('Attribute "ColorRGB_G" At Decimal8 ' .. tostring(x)) -- sets G value
					elseif i == 3 then
						Cmd('Attribute "ColorRGB_B" At Decimal8 ' .. tostring(x)) -- sets B value
					end
				end
			end
		else
			Echo("Enter a valid hundreths number between 1000 and 12000")
			local returnTable = MessageBox({
				title = "Enter a valid hundreths number between 1000 and 12000", -- this is the title of the message box
				titleTextColor = 1.04,
				backColor = 1.11,
				icon = "arrow_up",
				message = " YOU MUST ENTER A VALID NUMBER \n THAT IS DIVISIBLE BY 100 BETWEEN \n 1000 and 12000",
				messageTextColor = "Global.AlertText",
				message_align_h = Enums.AlignmentH["Center"], -- can be .Center
				autoCloseOnInput = false,
				timeout = 10000,
				timeoutResultCancel = true,
				timeoutResultD = 88, -- optional specific value if it times out
				commands = {
					{
						value = 1988,
						name = "OK",
					},
				},
			})
		end
	else
		Echo("Canceled!!")
	end
end
return Main
