--!nonstrict

local Operator = {}

local OperatorClass = {}
OperatorClass.__index = OperatorClass

type OperatorClass = typeof(setmetatable({}, OperatorClass))

function Operator.New(value) : OperatorClass
	return setmetatable({ Value = value }, OperatorClass)
end

function OperatorClass.eval(self : OperatorClass) : string
	return self.Value:eval()
end

return Operator