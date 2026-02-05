//
//  Lexer.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-14.
//

public struct Lexer<Token: TokenProtocol>: IteratorProtocol, Sequence {
	@usableFromInline var _source: Substring
	@usableFromInline var _start: Substring.Index
	@usableFromInline var _end: Substring.Index

	/// Extras associated with the ``Token``.
	public var extras: Token.Extras
}

public extension Lexer {
	/// Create a new `Lexer`.
		///
		/// Due to type inference, it might be more ergonomic to construct
		/// it by calling [`Token::lexer`](./trait.Logos.html#method.lexer) on any `Token` with derived `Logos`.
	@inlinable
	init(_ source: Substring, extras: Token.Extras) {
		_source = source
		self.extras = extras
		_start = source.startIndex
		_end = source.startIndex
	}

	@inlinable @_transparent
	init(_ source: Substring) where Token.Extras == Void {
		self.init(source, extras: ())
	}

	@inlinable
	init(morphing other: consuming Lexer<some TokenProtocol>, extras: Token.Extras) {
		_source = other._source
		_start = other._start
		_end = other._end
		self.extras = extras
	}

	@inlinable @_transparent
	init<OldToken: TokenProtocol>(morphing other: consuming Lexer<OldToken>) where OldToken.Extras == Token.Extras {
		self.init(morphing: other, extras: other.extras)
	}

	@inlinable @_transparent
	init(morphing other: consuming Lexer) where Token.Extras == Void {
		self.init(morphing: other, extras: ())
	}

	/// Source from which this Lexer is reading tokens.
	@inlinable
	var source: Substring {
		_source
	}

	/// Get the range for the current token within `Source`.
	@inlinable
	var range: ClosedRange<Substring.Index> {
		_start..._end
	}

	/// Get a string slice of the current token.
	var slice: Substring {
		_source[_start..._end]
	}

	/// Get a slice of remaining source, starting at the end of current token.
	var remainder: Substring {
		_source[_end...]
	}

	/// Bumps the end of currently lexed token by n characters.
	///
	/// ### Panics
	/// Panics if adding n to current offset would place the Lexer beyond the last byte, or in the middle of an UTF-8 code point (does not apply when lexing raw &[u8]).
	mutating func bump(_ n: UInt) {
		_end = _source.index(_end, offsetBy: Int(bitPattern: n))
	}

	/// Turn this lexer into a lexer for a new token type.
	///
	/// The new lexer continues to point at the same span as the current lexer, and the current token becomes the error token of the new token type.
	consuming func morph<NewToken: TokenProtocol<Token.Extras, Token.Failure>>() -> Lexer<NewToken> {
		Lexer<NewToken>(morphing: self)
	}

	consuming func morph<NewToken: TokenProtocol>(
		_ extras: NewToken.Extras
	) -> Lexer<NewToken> {
		Lexer<NewToken>(morphing: self, extras: extras)
	}

	consuming func morph<NewToken: TokenProtocol>(
		transform: (Token.Extras) -> NewToken.Extras
	) -> Lexer<NewToken> {
		Lexer<NewToken>(morphing: self, extras: transform(extras))
	}
}

public extension Lexer {
	typealias Error = LexingError<Token.Failure>
	typealias Element = Result<Token, Error>

	@_transparent
	func makeIterator() -> Self {
		self
	}

	mutating func next() -> Element? {
		_start = _end
		do throws(Error) {
			return try Token.lex(&self).map(Element.success)
		} catch {
			return .failure(error)
		}
	}
}

//MARK: - Internals

public extension Lexer {
	@inlinable
	var _offset: UInt {
		UInt(bitPattern: _source.distance(from: _source.startIndex, to: _start))
	}

	/// Read a `Chunk` at current position of the `Lexer`. If end
	/// of the `Source` has been reached, this will return `0`.
	 @inlinable
	func read(_ chunk: Int, at offset: Int) -> Substring {
		let start = remainder.index(remainder.startIndex, offsetBy: offset)
		let end = remainder.index(start, offsetBy: chunk)
		return remainder[start..<end]
	 }

	/// Reset `token_start` to `token_end`.
	@inlinable
	mutating func _trivia() {
		_start = _end
	}

	/// Set the current token to appropriate `#[error]` variant.
	/// Guarantee that `token_end` is at char boundary for `&str`.
	/*
	 @inlinable
	 mutating func end_to_boundary(_ offset: UInt) {
	 self.token_end = self.source.find_boundary(offset);
	 }
	 */

	@inlinable
	mutating func _end(at offset: UInt) {
		_end = _source.index(_source.startIndex, offsetBy: Int(bitPattern: offset))
	}

	@inlinable
	mutating func _expect(_ str: String) throws(LexingError<Token.Failure>) {
		guard remainder.starts(with: str) else {
			throw .unexpected(expected: str, got: remainder.prefix(str.count))
		}
		bump(UInt(str.count))
	}
}
