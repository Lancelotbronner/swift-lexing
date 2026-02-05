//
//  Misc.swift
//  Kaleidoscope
//
//  Created by Larry Zeng on 1/13/26.
//

@testable import LexerMacros
import MacroTesting
import SwiftSyntaxMacros
import Testing

let macros: [String: Macro.Type] = [
	"Lexer": LexerMacro.self,
	"Token": CaseMacro.self,
	"Skip": CaseMacro.self,
]

@Suite(.macros(macros, record: .failed))
struct `Function Based Macro Tests` {}

@Suite(.macros(macros, record: .failed))
struct `State Based Macro Tests` {}
