//
//  Token.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

/// Labels a slice of source with a token kind.
public struct Token<Kind: TokenProtocol> {
	/// The kind of token.
	public var kind: Kind
	/// The source from which this token came.
	public var source: Substring
	
	/// Assigns a kind to a source.
	/// - Parameters:
	///   - kind: The kind of token this is.
	///   - source: The source from which it came.
	public init(_ kind: Kind, from source: Substring) {
		self.kind = kind
		self.source = source
	}
}
