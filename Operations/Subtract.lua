--!nonstrict

local Operator = {}

local OperatorClass = {}
OperatorClass.__index = OperatorClass

type OperatorClass = typeof(setmetatable({}, OperatorClass))

function Operator.New(left, right) : OperatorClass
	return setmetatable({ Left = left, Right = right }, OperatorClass)
end

function OperatorClass.eval(self : OperatorClass) : string
	return tostring( tonumber(self.Left:eval()) :: number - tonumber(self.Right:eval()) :: number )
end

return Operator