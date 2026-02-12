//
//  NFA.swift
//  swift-automata
//
//  Created by Christophe Bronner on 2026-02-05.
//

/// A byte-oriented Non-deterministic Finite Automaton built using Thompson's construction.
///
/// This NFA operates on individual bytes, with Unicode characters encoded as UTF-8 sequences.
/// For example, the character 'é' (U+00E9) becomes a two-state sequence matching bytes 0xC3 0xA9.
public struct NFA: Equatable {
	/// All states in the NFA.
	public var states: [State] = []
	/// The starting state of the NFA
	public let start: StateId
}

public extension NFA {
	struct StateId: Hashable, Comparable, ExpressibleByIntegerLiteral, Sendable {
		@usableFromInline
		let rawValue: UInt32
	}

	/// Represents a state in the NFA
	///
	/// Similar to Rust's regex-automata, each state represents an instruction
	/// in a virtual machine that processes input bytes.
	enum State: Equatable, Sendable {
		/// A state with a single byte range transition.
		/// Matches if the current input byte falls within [start, end].
		case contiguous(Transition<StateId>)
		/// A state with multiple non-overlapping byte range transitions.
		/// Used for character classes that span multiple ranges.
		case sparse([Transition<StateId>])
		/// A union of states - tries each alternative in order.
		/// First alternative has priority (for greedy matching).
		case union([StateId])
		/// A union of states in reverse order - tries each alternative in reverse order.
		case binaryUnion(StateId, StateId)
		/// A match/accept state. Reached when the pattern successfully matches.
		case match(PatternId)
		/// A fail/dead state. Represents an impossible transition.
		case fail
	}
}

public extension NFA.StateId {
	static let none = Self(rawValue: .max)

	@inlinable @_transparent
	init(integerLiteral value: UInt32) {
		rawValue = value
	}

	@inlinable @_transparent
	static func < (lhs: Self, rhs: Self) -> Bool {
		lhs.rawValue < rhs.rawValue
	}

	@inlinable @_transparent
	var asIndex: Int {
		Int(rawValue)
	}
}

public extension NFA.State {
	consuming func remapped(_ map: borrowing Span<NFA.StateId>) -> Self {
		switch self {
		case .contiguous(var transition):
			transition.next = map[transition.next.asIndex]
			return .contiguous(transition)
		case .sparse(var transitions):
			for index in 0 ..< transitions.count {
				var transition = transitions[index]
				transition.next = map[transition.next.asIndex]
				transitions[index] = transition
			}
			return .sparse(transitions)
		case var .union(alternatives):
			for index in 0 ..< alternatives.count {
				alternatives[index] = map[alternatives[index].asIndex]
			}
			return .union(alternatives)
		case let .binaryUnion(alt1, alt2):
			return .binaryUnion(
				map[alt1.asIndex],
				map[alt2.asIndex],
			)
		case .match, .fail:
			return self
		}
	}

	@inlinable @_transparent
	mutating func remap(_ map: borrowing Span<NFA.StateId>) {
		self = remapped(map)
	}
}
