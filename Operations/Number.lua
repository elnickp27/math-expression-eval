--!nonstrict

local Number = {}

local NumClass = {}
NumClass.__index = NumClass

type NumClass = typeof(setmetatable({Value = ""}, NumClass))

function Number.New(value : string) : NumClass
	
	return setmetatable({ Value = value }, NumClass)
	
end

function NumClass.eval(self : NumClass) : string
	return self.Value
end

return Number