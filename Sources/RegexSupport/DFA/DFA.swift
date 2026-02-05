//
//  DFA.swift
//  kaleidoscope-lexer
//
//  Created by Larry Zeng on 1/20/26.
//

import Foundation

/// A deterministic finite automaton built from an NFA
///
/// Optimized for anchored searches only. Matches must begin at the starting position.
public struct DFA: Sendable, Hashable {
	/// All DFA states, indexed by StateId
	public private(set) var states: [State]

	/// Starting state for the automaton
	public private(set) var start: StateId

	/// Pattern IDs supported by this DFA
	public private(set) var patternIDs: [PatternId]

	/// Initialize an empty DFA with just a dead state
	init() {
		// State 0 is always the dead state
		states = [State()]
		start = 0
		patternIDs = []
	}

	/// Initialize a DFA with states and start state
	init(
		states: [State],
		start: StateId,
		patternIDs: [PatternId],
	) {
		self.states = states
		self.start = start
		self.patternIDs = patternIDs
	}

	/// Access a state at the specified id.
	public subscript(_ id: StateId) -> State {
		_read { yield states[id.asIndex] }
		_modify { yield &states[id.asIndex] }
	}

	/// Get next state given current state and input byte
	public func nextState(_ current: StateId, byte: UInt8) -> StateId {
		guard current != 0, current.asIndex < states.count else {
			return 0
		}
		return self[current].transition(for: byte)
	}

	/// Check if state is a match state
	public func isMatch(_ id: StateId) -> Bool {
		guard id != 0, id.asIndex < states.count else {
			return false
		}
		return self[id].isMatch
	}

	/// Get matching pattern IDs for a match state
	public func matchingPatterns(_ id: StateId) -> [PatternId] {
		guard id != 0, id.asIndex < states.count else {
			return []
		}
		return self[id].matchPatternIDs
	}

	/// Add a new state to the DFA and return its ID
	@discardableResult
	mutating func addState(_ state: State) throws(DFAConversionError) -> StateId {
		guard states.count < UInt32.max else {
			throw .stateLimitExceeded
		}

		let id = StateId(rawValue: UInt32(states.count))
		states.append(state)
		return id
	}

	/// Set the start state
	mutating func setStartState(_ state: StateId) {
		start = state
	}

	/// Set the pattern IDs
	mutating func setPatternIDs(_ ids: [PatternId]) {
		patternIDs = ids
	}

	/// Set a transition in a DFA state
	mutating func setTransition(for stateID: StateId, byte: UInt8, to nextState: StateId) {
		guard stateID != 0, stateID.asIndex < states.count else {
			return
		}
		self[stateID].setTransition(for: byte, to: nextState)
	}

	/// Get the number of states
	public var stateCount: Int {
		states.count
	}

	/// Check if the DFA is empty (only dead state)
	public var isEmpty: Bool {
		states.count == 1
	}
}


public extension DFA {
	static func build(from nfa: NFA) throws(DFAConversionError) -> DFA {
		try Determinizer.buildDFA(from: nfa)
	}
}

public enum DFAConversionError: Error, Equatable {
	case stateLimitExceeded
}

public extension DFA {
	// A unique identifier for a DFA state
	struct StateId: Hashable, Comparable,
					CustomStringConvertible,
					ExpressibleByIntegerLiteral, Sendable {
		public let rawValue: UInt32
	}

	/// A single state in the DFA
	struct State: Hashable, CustomStringConvertible, Sendable {
		/// Transitions indexed by byte value (0-255)
		/// Each transition maps a byte to the next DFA state ID
		public internal(set) var transitions: InlineArray<256, StateId>
		/// Pattern IDs that match in this state (empty if not a match state)
		public internal(set) var matchPatternIDs: [PatternId] = []
	}
}

public extension DFA.StateId {
	/// The dead/reject state ID (always 0)
	static let dead = Self(rawValue: 0)

	/// A sentinel value representing an invalid/unset state
	static let none = Self(rawValue: .max)

	@inlinable @_transparent
	init(_ value: Int) {
		rawValue = UInt32(value)
	}

	@inlinable @_transparent
	init(integerLiteral value: UInt32) {
		rawValue = value
	}

	@inlinable
	var description: String {
		switch rawValue {
		case 0: "dead"
		case .max: "none"
		default: "\(rawValue)"
		}
	}

	@inlinable @_transparent
	var asIndex: Int {
		Int(rawValue)
	}

	@inlinable @_transparent
	static func < (lhs: Self, rhs: Self) -> Bool {
		lhs.rawValue < rhs.rawValue
	}
}

public extension DFA.State {
	/// Whether this is a match state
	var isMatch: Bool {
		!matchPatternIDs.isEmpty
	}

	/// Initialize a DFA state with all transitions pointing to the dead state
	init() {
		// Initialize all 256 byte transitions to dead state
		transitions = InlineArray(repeating: 0)
		matchPatternIDs = []
	}

	/// Initialize a DFA state with explicit transitions and pattern IDs
	init(transitions: InlineArray<256, DFA.StateId>, match: [PatternId] = []) {
		self.transitions = transitions
		self.matchPatternIDs = match
	}

	init(deadExcept: [Int: DFA.StateId], matchPatternIDs: [PatternId]) {
		self = .init()
		for (byte, state) in deadExcept {
			transitions[byte] = state
		}
		self.matchPatternIDs = matchPatternIDs
	}

	init(transitions: [Range<Int>: DFA.StateId], matchPatternIDs: [PatternId]) {
		self = .init()
		for (byteRange, state) in transitions {
			assert(byteRange.lowerBound >= 0 && byteRange.upperBound <= 256)
			for byte in byteRange {
				self.transitions[byte] = state
			}
		}
		self.matchPatternIDs = matchPatternIDs
	}

	/// Set the transition for a given byte
	mutating func setTransition(for byte: UInt8, to state: DFA.StateId) {
		transitions[Int(byte)] = state
	}

	/// Get the transition for a given byte
	func transition(for byte: UInt8) -> DFA.StateId {
		transitions[Int(byte)]
	}

	var description: String {
		var previous = (offset: 0, element: transitions[0])
		var results: [String] = []

		func appendResult(nextOffset: Int) {
			results.append("\(previous.offset) ..< \(nextOffset): \(previous.element)")
		}

		let enumeratedTransitions = transitions.indices.map { (offset: $0, element: transitions[$0]) }
		for transitionWithIndex in enumeratedTransitions
		where transitionWithIndex.element != previous.element {
			appendResult(nextOffset: transitionWithIndex.offset)
			previous = transitionWithIndex
		}

		appendResult(nextOffset: transitions.count)

		return
			"State(transitions: [\(results.joined(separator: ", "))], matchPatternIDs: \(matchPatternIDs))"
	}

	func hash(into hasher: inout Hasher) {
		for i in transitions.indices {
			hasher.combine(transitions[i])
		}
		hasher.combine(matchPatternIDs)
	}

		static func == (lhs: Self, rhs: Self) -> Bool {
			guard lhs.matchPatternIDs == rhs.matchPatternIDs else { return false }
			for i in 0..<256 {
				guard lhs.transitions[i] == rhs.transitions[i] else { return false }
			}
			return true
		}
}
