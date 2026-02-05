//
//  TokenProtocol.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-14.
//

public protocol TokenProtocol<Extras, Failure> {
	associatedtype Failure: Error = Never
	associatedtype Extras = Void

	static func lex(_ lex: inout Lexer2<Self>) throws(LexError<Failure>) -> Self?
}

public extension TokenProtocol {
	/// Create a new instance of a ``Lexer`` with the provided ``Extras`` that will produce tokens implementing this ``TokenProtocol``.
	func lexer(_ source: Substring, extras: Extras) -> Lexer2<Self> {
		Lexer2(source, extras: extras)
	}
}

public extension TokenProtocol where Extras == Void {
	/// Create a new instance of a ``Lexer`` that will produce tokens implementing this ``TokenProtocol``.
	@inlinable @_transparent
	func lexer(_ source: Substring) -> Lexer2<Self> {
		Lexer2(source, extras: ())
	}
}

public enum LexError<Failure: Error>: Error {
	case eoi
	case unexpected(expected: String, got: Substring)
	case failure(Failure)
}
