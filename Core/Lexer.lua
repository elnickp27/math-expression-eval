--!nonstrict

-------------------
-- Takes an expression string then converts it into a list that's broken the expression into bits
-------------------
return function(expression : string) : {string}
	
	local lexedList = {}
	local segmentedExpression = string.split(string.gsub(expression, " ", ""), "")
	
	local storedLex = ""
	
	for _, char in segmentedExpression do
		
		if tonumber(char) or char == "." then 
			storedLex = storedLex .. char 
		else
			if storedLex ~= "" then table.insert(lexedList, storedLex) end
			table.insert(lexedList, char)
			storedLex = ""
		end		
	end
	
	if storedLex ~= "" then table.insert(lexedList, storedLex) end

	return lexedList
end