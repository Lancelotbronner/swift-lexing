//
//  UTF8CompilerStates.swift
//  kaleidoscope-lexer
//
//  Created by Larry Zeng on 1/19/26.
//

// FIXME: insufficient
/// Key for caching compiled UTF-8 suffixes
struct UTF8SuffixKey: Hashable {
	let transitions: [Transition<NFA.StateId>]
}

/// Represents an uncompiled node in the UTF-8 automaton
struct UTF8Node {
	var trans: [Transition<NFA.StateId>]
	var last: UTF8LastTransition?

	init(trans: [Transition<NFA.StateId>] = [], last: UTF8LastTransition? = nil) {
		self.trans = trans
		self.last = last
	}

	mutating func setLastTransition(next: NFA.StateId) {
		guard let last else { return }

		if let prev = trans.last,
		   prev.next == next,
		   prev.range.upperBound.addingReportingOverflow(1).partialValue == last.start {
			trans[trans.count - 1] = Transition<NFA.StateId>(
				from: prev.range.lowerBound...last.end,
				to: next,
			)
		} else {
			trans.append(
				Transition<NFA.StateId>(from: last.start...last.end, to: next),
			)
		}

		self.last = nil
	}
}

/// Tracks the last transition added to a node (before freezing)
struct UTF8LastTransition {
	let start: UInt8
	let end: UInt8
}

/// State for compiling UTF-8 sequences
struct UTF8State {
	private let cacheLimit: Int
	var compiled: [UTF8SuffixKey: NFA.StateId]
	var uncompiled: [UTF8Node]

	init(
		cacheLimit: Int = 10000,
		compiled: [UTF8SuffixKey: NFA.StateId] = [:],
		uncompiled: [UTF8Node] = [],
	) {
		self.cacheLimit = cacheLimit
		self.compiled = compiled
		self.uncompiled = uncompiled
	}

	mutating func clear() {
		compiled.removeAll(keepingCapacity: true)
		uncompiled.removeAll(keepingCapacity: true)
	}

	mutating func cacheGet(_ key: UTF8SuffixKey) -> NFA.StateId? {
		compiled[key]
	}

	mutating func cacheSet(_ key: consuming UTF8SuffixKey, _ value: NFA.StateId) {
		// Bounded cache - clear if exceeds limit
		if compiled.count >= cacheLimit {
			compiled.removeAll(keepingCapacity: true)
		}
		compiled[key] = value
	}
}
