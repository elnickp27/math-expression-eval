--!nonstrict

local NodeTree = {}

type BaseNode = {
	["First"] 	: string;
	["Second"] 	: string;
	["eval"] : 	(BaseNode) -> (string)
}


-- Different types of operators --

local Number = require("./Operations/Number")
local Add = require("./Operations/Add")
local Sub = require("./Operations/Subtract")
local Multiply = require("./Operations/Multiply")
local Divide = require("./Operations/Divide")
local Exponent = require("./Operations/Exponent")
local Parenthesis = require("./Operations/Parenthesis")

----------------------------------

local OPERATOR_MODULE_FROM_CHAR = {
	["("] = Parenthesis;
	["*"] = Multiply;
	["+"] = Add;
	["/"] = Divide;
	["-"] = Sub;
	["^"] = Exponent;
}

local BACKWARDS_OPERATORS = {
	"^"
}

local PRECEDENCE_LEVELS = {
	{"^"};		-- E
	{"*", "/"};	-- MD
	{"+", "-"}	-- AS
}

function NodeTree.CreateTreeFromLexedList(lexedList : {string}) : BaseNode
	
	local startNodeList = lexedList
	
	for pos, token in startNodeList do
		if not tonumber(token) then continue end
		startNodeList[pos] = Number.New(token)
	end
	
	-- Evaluate parenthesis separately!! yay
	local pos = 1
	
	while pos < #startNodeList do
		local token = startNodeList[pos]
		
		if type(token) ~= "string" then pos += 1 continue end
		if token ~= "(" then pos += 1 continue end
		
		local posFinish = 0
		local parenthesisDebt = 0

		for i = pos, #startNodeList do
			if startNodeList[i] == "(" then parenthesisDebt += 1 end
			if startNodeList[i] == ")" then parenthesisDebt -= 1 end
			if parenthesisDebt == 0 then posFinish = i break end
		end

		local dPos = posFinish - pos
		local newNode = OPERATOR_MODULE_FROM_CHAR[token].New( NodeTree.CreateTreeFromLexedList(cutTable(startNodeList, pos + 1, posFinish - 1)) )
		
		startNodeList[pos] = newNode
		
		for i = 1, dPos do
			table.remove(startNodeList, pos + 1)
		end
		
		pos += 1
	end
	
	-- Evaluate the rest of PEMDAS
	for _, precedentedChars in PRECEDENCE_LEVELS do
		local pos = 1
		
		if precedentedChars == {"^"} then startNodeList = reverseTable(startNodeList) end
		
		while pos < #startNodeList do
			local token = startNodeList[pos]
			local posLeft = pos - 1
			local posRight = pos + 1
			
			if type(token) ~= "string" then pos += 1 continue end
			if not table.find(precedentedChars, token) then pos += 1 continue end

			local newNode = OPERATOR_MODULE_FROM_CHAR[token].New(startNodeList[posLeft], startNodeList[posRight])

			startNodeList[pos] = newNode
			table.remove(startNodeList, posRight)
			table.remove(startNodeList, posLeft)
			pos -= 2	-- Remove 2 to account for taking out the left and right operants
		end
		
		if precedentedChars == {"^"} then startNodeList = reverseTable(startNodeList) end
	end
	
	--- At the end, it SHOULD end up with an array with only 1 entry, the head of the node! :)
	return startNodeList[1]
end

function NodeTree.Evaluate(head : BaseNode) : number
	return tonumber(head:eval()) :: number
end

function cutTable<T>(table_ : {T}, start : number, end_ : number) : {T}
	local returnTable = {}
	for pos, val in table_ do
		if pos < start then continue end
		if pos > end_ then break end
		table.insert(returnTable, val)
	end
	return returnTable
end

function reverseTable<T>(table : {T}) : {T}
	local returnTable = {}
	for pos, val in table do
		returnTable[#table - pos + 1] = val
	end
	return returnTable
end

return NodeTree