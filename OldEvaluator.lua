--!nonstrict

type operatorData = {
	["Location"] : number, 
	["Operator"] : string
}

local OPERATORS = {
	"+",
	"*",
	"^",
	"(",
	")",
	"/",
	"-"
}
local DIFF_IN_LOCATION = 2

----------------------------------------------

local expression = "( 5 + (5^2 - 4*3*1)^(1/2) ) / 3"

-----------------------------------------------


function eval(expression : string) : number
	
	local expression = string.gsub(expression, " ", "")
	expression = string.split(expression, "")
	
	---- Format the expression so that each number and operator takes up 1 slot each 
	--   i.e. "12", "+", "6", "*", "100"
	for startLoc, bit in expression do
		if not tonumber(bit) then continue end
		
		local fullNumber, endLoc = getNeighboringNumber(expression, startLoc - 1, true)
		if fullNumber == {bit} then continue end
		if #fullNumber == 1 then continue end
		
		local differenceInLoc = endLoc - startLoc
		expression[startLoc] = tableToNumber(fullNumber)
		
		for loc, bit in expression do
			if loc > startLoc and loc <= endLoc then expression[loc] = nil end
			if loc > endLoc then expression[loc] = nil expression[loc - differenceInLoc] = bit end
		end
	end
	
	-------------------------------------------
	
	---- Setup the operator locations table
	local operatorLocations : {operatorData} = {}
	local parenthesisDebt = 0
	
	for location, bit in expression do
		if not table.find( OPERATORS, bit ) then continue end
		if bit == "(" then
			if parenthesisDebt <= 0 then table.insert(operatorLocations, {["Location"] = location; ["Operator"] = bit}) end
			parenthesisDebt += 1
		elseif bit == ")" then
			parenthesisDebt -= 1
			if parenthesisDebt <= 0 then table.insert(operatorLocations, {["Location"] = location; ["Operator"] = bit}) end
		elseif parenthesisDebt <= 0 then
			table.insert(operatorLocations, {["Location"] = location; ["Operator"] = bit})
		end
	end
	-------------------------------------------
	
	
	---- Evaluating parenthesis in order
	local parenthesisLocations = getExclusiveOperatorTable(operatorLocations, {"(", ")"})
	
	for l, parenthesis : operatorData in parenthesisLocations do
		if parenthesis.Operator == ")" then continue end
		
		local parenthesisDebt = 1
		local startLoc = parenthesis.Location
		local endLoc
		local differenceInLoc
		
		for locationLookingAt, searchedParenthesis in parenthesisLocations do
			if locationLookingAt <= l then continue end
			if searchedParenthesis.Operator == "(" then parenthesisDebt += 1 end
			if searchedParenthesis.Operator == ")" then parenthesisDebt -= 1 end
			if parenthesisDebt == 0 then endLoc = searchedParenthesis.Location break end
		end
		
		if not endLoc then error("Warning! Invalid Expression, missing full matching parenthesis") end
		differenceInLoc = endLoc - startLoc
		
		local limitedExpression = ""
		for expressionLocation, char in expression do
			if expressionLocation > startLoc and expressionLocation < endLoc then limitedExpression = limitedExpression .. char end
		end
		
		print(limitedExpression)
		local insides = eval(limitedExpression)
		
		for loc, bit in expression do
			if loc > startLoc and loc <= endLoc then expression[loc] = nil end
			if loc > endLoc then expression[loc - differenceInLoc] = bit expression[loc] = nil end
		end
		
		expression[startLoc] = insides
		adjustOperatorLocationValues(operatorLocations, differenceInLoc, startLoc)
	end
	-------------------------------------------
	
	---- Evaluating the other expression using PEMDAS (- the P)
	for _, operator : operatorData in reverseTable( getExclusiveOperatorTable(operatorLocations, {"^"}) ) do
		local startLoc = operator.Location - 1
		local endLoc = operator.Location + 1
		local numberLeft = expression[startLoc]
		local numberRight = expression[endLoc]
		
		expression[startLoc] = tostring(numberLeft ^ numberRight)
		
		for loc, bit in expression do
			if loc > startLoc and loc <= endLoc then expression[loc] = nil end
			if loc > endLoc then expression[loc - DIFF_IN_LOCATION] = bit expression[loc] = nil end
		end
		
		adjustOperatorLocationValues(operatorLocations, DIFF_IN_LOCATION, startLoc)
	end
	
	for _, operator : operatorData in getExclusiveOperatorTable(operatorLocations, {"*", "/"}) do
		local startLoc = operator.Location - 1
		local endLoc = operator.Location + 1
		local numberLeft = expression[startLoc]
		local numberRight = expression[endLoc]
		
		if operator.Operator == "*" then
			expression[startLoc] = tostring(numberLeft * numberRight)
		else
			expression[startLoc] = tostring(numberLeft / numberRight)
		end
		
		for loc, bit in expression do
			if loc > startLoc and loc <= endLoc then expression[loc] = nil end
			if loc > endLoc then expression[loc - DIFF_IN_LOCATION] = bit expression[loc] = nil end
		end
		
		adjustOperatorLocationValues(operatorLocations, DIFF_IN_LOCATION, startLoc)
	end
	
	for _, operator : operatorData in getExclusiveOperatorTable(operatorLocations, {"+", "-"}) do
		local startLoc = operator.Location - 1
		local endLoc = operator.Location + 1
		local numberLeft = expression[startLoc]
		local numberRight = expression[endLoc]

		if operator.Operator == "+" then
			expression[startLoc] = tostring(numberLeft + numberRight)
		else
			expression[startLoc] = tostring(numberLeft - numberRight)
		end

		for loc, bit in expression do
			if loc > startLoc and loc <= endLoc then expression[loc] = nil end
			if loc > endLoc then expression[loc - DIFF_IN_LOCATION] = bit expression[loc] = nil end
		end

		adjustOperatorLocationValues(operatorLocations, DIFF_IN_LOCATION, startLoc)
	end
	-------------------------------------------
	
	print(expression[1])
	
	return tonumber(expression[1]) :: number
end

function adjustOperatorLocationValues(operatorLocations : {operatorData}, amount : number, startLocation : number)
	for _, operator : operatorData in operatorLocations do
		if operator.Location <= startLocation then continue end
		operator.Location = operator.Location - amount
	end
end

function getNeighboringNumber(expression : {string}, startLocation : number, direction : boolean) : ({number | "."}, number)
	
	-- If true, then goes right, otherwise go left
	local direction = direction and 1 or -1
	
	local fullNumber : {number} = {}
	local endLocation = startLocation
	
	if not expression[startLocation + direction] then return {}, endLocation end
	if not tonumber(expression[startLocation + direction]) then return {}, endLocation end
	
	-- If going right, add the number first
	if direction == 1 then table.insert(fullNumber, tonumber(expression[startLocation + direction]) :: number) end
	
	for _, number in getNeighboringNumber(expression, startLocation + direction, direction) do
		table.insert(fullNumber, number)
		endLocation += direction
	end
	
	-- If going left, add the number to the end!
	if direction == -1 then table.insert(fullNumber, tonumber(expression[startLocation + direction]) :: number) end
	
	endLocation += direction

	return fullNumber, endLocation
end

function getExclusiveOperatorTable(operatorTable : {operatorData}, exclusiveBit : {string}) : {operatorData}
	
	local returnTable = {}
	
	for _, data : operatorData in operatorTable do
		if not table.find(exclusiveBit, data.Operator) then continue end
		table.insert(returnTable, data)
	end
	
	return returnTable
end

function tableToNumber(table : {number | string}) : number
	
	local number = 0
	
	for power, int in table do
		number += 10^(#table - power) * tonumber(int)
	end
	
	return number
end

function reverseTable<T>(table : {T}) : {T}
	
	local returnTable = {}
	
	for loc, val in table do
		returnTable[#table - loc + 1] = val
	end
	
	return returnTable
end

eval(expression)