//
//  GraphTests.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-26.
//

import Testing
import CoreLexer
import Lexing
@testable import LexerMacros

@Lexer
enum Token {
	@Token("hello")
	case hello
	@Token("world")
	case world
	@Token(/[a-z]/)
	case lowercase
}

extension Token: TokenProtocol {
	static func lex(_ lex: inout Lexer2<Token>) throws(LexError<Token.Failure>) -> Token? {
		func s0() throws(LexError<Token.Failure>) -> Token {
			guard let c = lex.remainder.first else { throw .eoi }
			return switch c {
			case "h": try s1()
			case "w": try s2()
			default: throw .unexpected(expected: "h or w", got: lex.remainder.prefix(1))
			}
		}
		func s1() throws(LexError<Token.Failure>) -> Token {
			lex.bump(1)
			try lex._expect("ello")
			return .hello
		}
		func s2() throws(LexError<Token.Failure>) -> Token {
			lex.bump(1)
			try lex._expect("orld")
			return .world
		}
		return try s0()
	}

	static let graph = Graph(
		states: [
			State(match: .sequence("hello", .emit(".hello"))),
			State(match: .sequence("world", .emit(".world"))),
			State(match: .ranges([0x61..<0x7B: .emit(".lowercase")]))
		])
}
