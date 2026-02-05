//
//  Result.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

/// A callback's decision.
public enum CallbackResult<Token: TokenProtocol> {
	case emit(Token)
	case fail(LexingError<Token.Failure>)
	case skip
}

public typealias TokenCallback<Token: TokenProtocol> = @Sendable (inout Lexer<Token>) -> CallbackResult<Token>
