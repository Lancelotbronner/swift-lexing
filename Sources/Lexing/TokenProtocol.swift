//
//  TokenProtocol.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-14.
//

public protocol TokenProtocol<Extras, Failure> {
	associatedtype Failure: Error = Never
	associatedtype Extras = Void

	static func lex(_ lex: inout Lexer<Self>) throws(LexingError<Self>) -> Self?
}

public extension TokenProtocol {
	/// Create a new instance of a ``Lexer`` with the provided ``Extras`` that will produce tokens implementing this ``TokenProtocol``.
	static func lexer(_ source: Substring, extras: Extras) -> Lexer<Self> {
		Lexer(source, extras: extras)
	}
}

public extension TokenProtocol where Extras == Void {
	/// Create a new instance of a ``Lexer`` that will produce tokens implementing this ``TokenProtocol``.
	@inlinable @_transparent
	static func lexer(_ source: Substring) -> Lexer<Self> {
		Lexer(source, extras: ())
	}
}

/// Describes an error encountered by a lexer.
public enum LexingError<Token: TokenProtocol>: Error {
	/// Unexpected end of input.
	case eoi
	/// Got unexpected input.
	case unexpected(expected: String, got: Substring)
	/// User-specified failure.
	case failure(Token.Failure)
}

extension LexingError: Equatable where Token.Failure: Equatable {}
