local function to_lua_table(input_file, output_file)
	local input = io.open(input_file, "r")
	if not input then return print("error: can't open " .. input_file) end

	local output = io.open(output_file, "w")
	if not output then return print("error: can't open " .. output_file) end


	local headers = {}
	local line_idx = 0

	output:write("return {\n")

	for line in input:lines() do
		line_idx = line_idx + 1
		line = line:gsub("\r", "")
		local row = {}
		for value in (line .. "\0"):gmatch("(.-)%z") do
			table.insert(row, value)
		end

		if line_idx == 1 then
			headers = row
		else
			output:write("    { ")
			for i, val in ipairs(row) do
				local key = headers[i]
				output:write(string.format("%s = %q, ", key, val))
			end
			output:write("},\n")
		end
	end

	output:write("}\n")

	input:close()
	output:close()
	print(input_file .. " ==> " .. output_file)
end

local pfile = io.popen('ls *.txt')
if not pfile then return print("error on ls *.txt") end

for f in pfile:lines() do
	to_lua_table(f, f:gsub("%.[^.]*$", ".lua"))
end
