//
//  Transition.swift
//  swift-automata
//
//  Created by Christophe Bronner on 2026-02-05.
//

/// A transition from a contiguous range of bytes.
public struct Transition<Next> {
	/// The byte range.
	public let range: ClosedRange<UInt8>
	/// The target state.
	public var next: Next
}

public extension Transition {
	/// Creates a transition for a contiguous range of bytes.
	@inlinable
	init(from range: ClosedRange<UInt8>, to next: Next) {
		self.range = range
		self.next = next
	}

	/// Creates a transition for a contiguous closed range of bytes.
	@inlinable @_transparent
	init(from range: Range<UInt8>, to next: Next) {
		self.init(from: ClosedRange(range), to: next)
	}

	/// Creates a transition for a single byte.
	@inlinable @_transparent
	init(from byte: UInt8, to next: Next) {
		self.init(from: byte...byte, to: next)
	}

	@inlinable @_transparent
	var start: UInt8 {
		range.lowerBound
	}

	@inlinable @_transparent
	var end: UInt8 {
		range.upperBound
	}

	/// Returns true if the given byte matches this transition
	@inlinable @_transparent
	func matches(_ byte: UInt8) -> Bool {
		range.contains(byte)
	}
}

extension Transition: Sendable where Next: Sendable {}
extension Transition: Equatable where Next: Equatable {}
extension Transition: Hashable where Next: Hashable {}
