--!nonstrict

local Lexer = require("Core/Lexer")
local NodeTree = require("Core/NodeTree")

----------------------------------------

local expression = "( 18 - (18^2 - 4*3*8 ) ^ 0.5 ) / 6"

----------------------------------------

local tokenList = Lexer(expression)
local expressionTreeHead = NodeTree.CreateTreeFromLexedList(tokenList)

print( NodeTree.Evaluate(expressionTreeHead) )