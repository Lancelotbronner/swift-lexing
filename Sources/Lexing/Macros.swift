//
//  Macros.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

/// Lexer conformance macro
@attached(extension, conformances: TokenProtocol, names: arbitrary)
public macro Lexer(
	useStateMachineCodegen: Bool = false
) = #externalMacro(module: "LexerMacros", type: "LexerMacro")

/// Skips a literal pattern.
@attached(peer)
public macro Skip(
	_ literal: String,
	priority: UInt? = nil,
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// Skips a regex pattern.
@attached(peer)
public macro Skip<Match>(
	_ regex: Regex<Match>,
	priority: UInt? = nil,
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// Literal token definition, with callback.
@attached(peer)
public macro Token<Token: TokenProtocol>(
	_ literal: String,
	priority: UInt? = nil,
	callback: @escaping TokenCallback<Token>,
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// Literal token definition, without callback.
@attached(peer)
public macro Token(
	_ literal: String,
	priority: UInt? = nil
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// Regex token definition, with callback.
@attached(peer)
public macro Token<Token: TokenProtocol, Match>(
	_ regex: Regex<Match>,
	priority: UInt? = nil,
	callback: @escaping TokenCallback<Token>,
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// Regex token definition, without callbacks.
@attached(peer)
public macro Token<Match>(
	_ regex: Regex<Match>,
	priority: UInt? = nil,
) = #externalMacro(module: "LexerMacros", type: "CaseMacro")

/// - Important: this is intended to be used only in generated code.
@inlinable
public func __apply<each E, R>(_ tuple: (repeat each E), on body: (repeat each E) -> R) -> R {
	body(repeat each tuple)
}
