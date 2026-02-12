//
//  Thompson.swift
//  kaleidoscope-lexer
//
//  Created by Larry Zeng on 1/15/26.
//

public typealias PatternId = UInt32

/// Builder for constructing NFAs using Thompson's construction algorithm.
///
/// The builder provides a two-phase construction:
/// 1. Add states and transitions, using placeholder StateIDs where needed
/// 2. Patch placeholders and finalize the NFA
struct ThompsonBuilder {
	/// The id of the pattern we are currently building.
	///
	/// Each pattern is referring to a different regex expr.
	private(set) var patternId: PatternId?

	/// The mapping from pattern ID to state start IDs
	///
	/// This indicates the starting state of each individual pattern.
	private(set) var patternStarts: [NFA.StateId] = []

	/// States accumulated during construction
	private var states: [State] = []

	/// Pattern start state (set when building begins)
	private var patternStart = NFA.StateId.none

	init() {}

	// MARK: - Pattern handling

	mutating func startPattern() throws(NFAConstructionError) -> PatternId {
		precondition(
			patternId == nil, "Please finalize the previous pattern before starting a new one.",
		)

		let nextPatternID = patternStarts.count
		if nextPatternID > Int(PatternId.max) {
			throw NFAConstructionError.patternLimitExceeded
		}

		let patternID = PatternId(truncatingIfNeeded: nextPatternID)
		self.patternId = patternID
		patternStarts.append(.none)

		return patternID
	}

	mutating func endPattern(with stateId: NFA.StateId) throws(NFAConstructionError) {
		guard let currentPatternID = patternId else {
			throw .invalidOperation(
				description: "Ending a pattern but no pattern is currently being built.",
			)
		}
		patternStarts[Int(currentPatternID)] = stateId
		patternId = nil
	}

	// MARK: - NFA.State Creation

	/// Allocates a new state ID without adding a state
	private mutating func allocate() throws(NFAConstructionError) -> NFA.StateId {
		if states.count >= Int(UInt32.max) {
			throw .stateLimitExceeded
		}
		return NFA.StateId(rawValue: UInt32(states.count))
	}

	mutating func insert(_ state: State) throws(NFAConstructionError) -> NFA.StateId {
		let id = try allocate()
		states.append(state)
		return id
	}

	/// Adds a union state and returns its ID
	mutating func addUnion(
		_ alternatives: [NFA.StateId] = []
	) throws(NFAConstructionError) -> NFA.StateId {
		try insert(.union(alternatives))
	}

	mutating func addUnionReverse(
		_ alternatives: [NFA.StateId] = [],
	) throws(NFAConstructionError) -> NFA.StateId {
		try insert(.unionReverse(alternatives))
	}

	// MARK: - Patch

	mutating func patch(from: NFA.StateId, to: NFA.StateId) throws(NFAConstructionError) {
		try states[from.asIndex].patch(to: to)
	}

	/// Adds a byte range state and returns its ID
	mutating func addByteRange(
		start: UInt8,
		end: UInt8,
	) throws(NFAConstructionError) -> NFA.StateId {
		try insert(.contiguous(Transition(from: start...end, to: .none)))
	}

	/// Adds a sparse (multiple byte ranges) state and returns its ID
	mutating func addSparse(
		_ transitions: [Transition<NFA.StateId>],
	) throws(NFAConstructionError) -> NFA.StateId {
		try insert(.sparse(transitions))
	}

	/// Adds an epsilon state and returns its ID
	mutating func addEpsilon() throws(NFAConstructionError) -> NFA.StateId {
		try insert(.epsilon(.none))
	}

	/// Adds a match state and returns its ID
	mutating func addMatch() throws(NFAConstructionError) -> NFA.StateId {
		guard let currentPatternID = patternId else {
			throw
			NFAConstructionError
				.invalidOperation(description: "Cannot add match state without an active pattern.")
		}
		return try insert(.match(currentPatternID))
	}

	/// Adds a fail state and returns its ID
	mutating func addFail() throws(NFAConstructionError) -> NFA.StateId {
		try insert(.fail)
	}

	// MARK: - Building

	/// Builds the final NFA from accumulated states
	func build(start: NFA.StateId) throws(NFAConstructionError) -> NFA {
		var epsilons: [(from: NFA.StateId, to: NFA.StateId)] = []
		// from builder's state ID (index) to NFA state ID (value)
		var remap: [NFA.StateId] = .init(repeating: .none, count: states.count)
		var nfaProxy = NFAProxy(
			start: start,
			patternStarts: patternStarts,
		)
		try collectRemapping(
			remap: &remap,
			nfaProxy: &nfaProxy,
			epsilons: &epsilons,
		)

		var remapped: [Bool] = .init(repeating: false, count: states.count)
		markRemapped(remapped: &remapped, remap: &remap, epsilons: epsilons)

		nfaProxy.remap(remap)

		// FIXME: implement final shrinking

		return .init(states: nfaProxy.states, start: nfaProxy.start)
	}

	private func collectRemapping(
		remap: inout [NFA.StateId],
		nfaProxy: inout NFAProxy,
		epsilons: inout [(from: NFA.StateId, to: NFA.StateId)],
	) throws(NFAConstructionError) {
		for (sidIndex, state) in states.enumerated() {
			let sid = NFA.StateId(rawValue: UInt32(sidIndex))

			switch state {
			case let .contiguous(transition):
				remap[sid.asIndex] = nfaProxy.add(state: .contiguous(transition))
			case let .sparse(transitions):
				switch transitions.count {
				case 0: throw .invalidOperation(description: "Sparse state with no transitions.")
				case 1: remap[sid.asIndex] = nfaProxy.add(state: .contiguous(transitions[0]))
				default: remap[sid.asIndex] = nfaProxy.add(state: .sparse(transitions))
				}
			case let .epsilon(next):
				epsilons.append((sid, next))
			case let .union(unions):
				switch unions.count {
				case 0:
					remap[sid.asIndex] = nfaProxy.add(state: .fail)
				case 1:
					epsilons.append((sid, unions[0]))
					remap[sid.asIndex] = unions[0]
				case 2:
					remap[sid.asIndex] = nfaProxy.add(
						state: .binaryUnion(
							unions[0],
							unions[1],
						),
					)
				default:
					remap[sid.asIndex] = nfaProxy.add(
						state: .union(unions),
					)
				}
			case let .unionReverse(unions):
				switch unions.count {
				case 0:
					remap[sid.asIndex] = nfaProxy.add(state: .fail)
				case 1:
					epsilons.append((sid, unions[0]))
					remap[sid.asIndex] = unions[0]
				case 2:
					remap[sid.asIndex] = nfaProxy.add(
						state: .binaryUnion(
							unions[1],
							unions[0],
						),
					)
				default:
					remap[sid.asIndex] = nfaProxy.add(
						state: .union(unions.reversed()),
					)
				}
			case let .match(patternId):
				remap[sid.asIndex] = nfaProxy.add(state: .match(patternId))
			case .fail:
				remap[sid.asIndex] = nfaProxy.add(state: .fail)
			}
		}
	}

	private func markRemapped(
		remapped: inout [Bool],
		remap: inout [NFA.StateId],
		epsilons: [(from: NFA.StateId, to: NFA.StateId)],
	) {
		for (from, to) in epsilons {
			if remapped[from.asIndex] {
				continue
			}

			var new_next = to
			while new_next != .none, let next = states[new_next.asIndex].goTo() {
				new_next = next
			}

			if new_next == .none {
				remap[from.asIndex] = .none
			} else {
				remap[from.asIndex] = remap[new_next.asIndex]
				remapped[from.asIndex] = true
			}

			var next2 = to
			while next2 != .none, let next = states[next2.asIndex].goTo() {
				if new_next == .none {
					remap[next2.asIndex] = .none
				} else {
					remap[next2.asIndex] = remap[new_next.asIndex]
				}
				remapped[next2.asIndex] = true
				next2 = next
			}
		}
	}
}

extension ThompsonBuilder {
	enum State: Equatable, Sendable {
		/// A state with a single byte range transition.
		/// Matches if the current input byte falls within [start, end].
		case contiguous(Transition<NFA.StateId>)

		/// A state with multiple non-overlapping byte range transitions.
		/// Used for character classes that span multiple ranges.
		case sparse([Transition<NFA.StateId>])

		/// An unconditional epsilon transition to another state.
		/// Used internally during construction, typically eliminated in optimization.
		case epsilon(NFA.StateId)

		/// A union of states - tries each alternative in order.
		/// First alternative has priority (for greedy matching).
		case union([NFA.StateId])

		/// A union of states in reverse order - tries each alternative in reverse order.
		case unionReverse([NFA.StateId])

		/// A match/accept state. Reached when the pattern successfully matches.
		case match(PatternId)

		/// A fail/dead state. Represents an impossible transition.
		case fail

		func goTo() -> NFA.StateId? {
			switch self {
			case let .epsilon(next):
				next
			case let .union(unions) where unions.count == 1:
				unions[0]
			case let .unionReverse(unions) where unions.count == 1:
				unions[0]
			case .contiguous, .sparse, .union, .unionReverse, .match, .fail:
				nil
			}
		}

		mutating func patch(to: NFA.StateId) throws(NFAConstructionError) {
			switch consume self {
			case var .contiguous(transition):
				transition.next = to
				self = .contiguous(transition)
			case let .sparse(transitions):
				self = .sparse(transitions)
				throw NFAConstructionError.invalidOperation(
					description: "Cannot patch sparse state directly.",
				)
			case .epsilon:
				self = .epsilon(to)
			case var .union(unions):
				unions.append(to)
				self = .union(unions)
			case var .unionReverse(unions):
				unions.append(to)
				self = .unionReverse(unions)
			case let .match(next):
				self = .match(next)
			case .fail:
				self = .fail
			}
		}
	}
}

// MARK: - NFA Fragment

/// A fragment of an NFA with a single entry point and single exit point.
/// Used during Thompson construction to build larger NFAs from smaller pieces.
struct NFAFragment {
	/// The entry state of this fragment
	let start: NFA.StateId
	/// The exit state of this fragment (to be patched later)
	let end: NFA.StateId
}

// MARK: - NFA Construction Error

public enum NFAConstructionError: Error, Equatable {
	case stateLimitExceeded
	case patternLimitExceeded
	case invalidOperation(description: String)
}

// MARK: - Thompson Builder

struct NFAProxy {
	/// Collected final NFA states
	var states: [NFA.State]

	/// Anchored start
	var start: NFA.StateId

	/// PatternId to StateID mapping
	var patternStarts: [NFA.StateId]

	init(states: [NFA.State] = [], start: NFA.StateId, patternStarts: [NFA.StateId]) {
		self.states = states
		self.start = start
		self.patternStarts = patternStarts
	}

	mutating func add(state: NFA.State) -> NFA.StateId {
		let stateID = NFA.StateId(rawValue: UInt32(states.count))
		states.append(state)
		return stateID
	}

	mutating func remap(_ map: borrowing [NFA.StateId]) {
		for stateIndex in 0 ..< states.count {
			states[stateIndex].remap(map.span)
		}

		start = map[start.asIndex]

		for patternIndex in 0 ..< patternStarts.count {
			patternStarts[patternIndex] = map[patternStarts[patternIndex].asIndex]
		}
	}
}

// MARK: - Thompson Construction

/// Thompson's construction algorithm for converting HIR to byte-based NFA.
struct ThompsonConstruction {
	private var builder: ThompsonBuilder
	private var utf8State: UTF8State

	init() {
		builder = ThompsonBuilder()
		utf8State = UTF8State()
	}

	mutating func build(from hirs: [HIRKind]) throws(NFAConstructionError) -> NFA {
		// assume all HIRs are anchored
		let fragments = try hirs.map { hir throws(NFAConstructionError) in
			_ = try builder.startPattern()
			let fragment = try compile(hir)
			let match = try builder.addMatch()
			try builder.patch(from: fragment.end, to: match)
			try builder.endPattern(with: fragment.start)
			return NFAFragment(start: fragment.start, end: match)
		}

		let finalFragment = try compileFragments(fragments)

		return try builder.build(start: finalFragment.start)
	}

	/// Builds an NFA from the given HIR
	mutating func build(from hir: HIRKind) throws(NFAConstructionError) -> NFA {
		try build(from: [hir])
	}

	// MARK: - HIR Compilation

	private mutating func compileFragments(
		_ fragments: consuming [NFAFragment],
	) throws(NFAConstructionError) -> NFAFragment {
		var fragmentIterator = fragments.makeIterator()

		guard let firstFragment = fragmentIterator.next() else {
			let fail: NFA.StateId = try builder.addFail()
			return NFAFragment(start: fail, end: fail)
		}

		guard let secondFragment = fragmentIterator.next() else {
			return firstFragment
		}

		let union = try builder.addUnion([firstFragment.start, secondFragment.start])
		let end = try builder.addEpsilon()
		try builder.patch(from: firstFragment.end, to: end)
		try builder.patch(from: secondFragment.end, to: end)

		for fragment in fragmentIterator {
			try builder.patch(from: union, to: fragment.start)
			try builder.patch(from: fragment.end, to: end)
		}

		return NFAFragment(start: union, end: end)
	}

	private mutating func compile(_ hir: consuming HIRKind) throws(NFAConstructionError)
	-> NFAFragment {
		switch consume hir {
		case .empty:
			try compileEmpty()
		case let .literal(literal):
			try compileLiteral(literal.scalars)
		case let .class(charClass):
			try compileClass(charClass)
		case let .concat(children):
			try compileConcat(
				children.map { (child: consuming HIRKind) throws(NFAConstructionError) in
					try compile(child)
				},
			)
		case let .alternation(alts):
			try compileAlternation(alts)
		case let .quantification(quant):
			try compileQuantification(quant)
		case let .group(group):
			try compile(group.child)
		}
	}
}

// MARK: - Basic Constructs

extension ThompsonConstruction {
	/// Compiles empty (epsilon) - matches empty string
	private mutating func compileEmpty() throws(NFAConstructionError) -> NFAFragment {
		// Create a placeholder epsilon state that will be patched
		let state = try builder.addEpsilon()
		return NFAFragment(start: state, end: state)
	}
}

extension ThompsonConstruction {
	/// Compiles a literal string by encoding each character as UTF-8 bytes
	private mutating func compileLiteral(
		_ characters: consuming [Char],
	) throws(NFAConstructionError) -> NFAFragment {
		guard !characters.isEmpty else {
			return try compileEmpty()
		}

		do {
			return try compileConcat(
				characters.reduce(into: [NFAFragment]()) { partialResult, char throws(NFAConstructionError) in
					let bytes = char.bytes
					for byte in bytes {
						let stateId = try builder.addByteRange(
							start: byte,
							end: byte,
						)

						partialResult.append(
							.init(start: stateId, end: stateId),
						)
					}
				},
			)
		} catch {
			// it's guaranteed to be NFAConstructionError but compiler can't infer...
			// swiftlint:disable:next force_cast
			throw error as! NFAConstructionError
		}
	}
}

extension ThompsonConstruction {
	/// Compiles a character class to byte range transitions
	private mutating func compileClass(
		_ charClass: consuming CharacterClass,
	) throws(NFAConstructionError) -> NFAFragment {
		if charClass.isAllAscii() {
			try compileASCIIClass(charClass.ranges)
		} else {
			try compileUnicodeClass(charClass.ranges)
		}
	}

	/// Compiles an ASCII-only character class (all single-byte)
	private mutating func compileASCIIClass(
		_ ranges: consuming [ClosedRange<Char>],
	) throws(NFAConstructionError) -> NFAFragment {
		let end = try builder.addEpsilon()
		var transitions: [Transition<NFA.StateId>] = []
		transitions.reserveCapacity(ranges.count)

		for range in ranges {
			guard let startByte = range.lowerBound.asciiValue,
				  let endByte = range.upperBound.asciiValue
			else {
				throw .invalidOperation(
					description: "Non-ASCII character found in ASCII class compilation.",
				)
			}

			transitions.append(Transition<NFA.StateId>(from: startByte...endByte, to: end))
		}

		let state = try builder.addSparse(transitions)
		return NFAFragment(start: state, end: end)
	}

	/// Compiles a Unicode character class using UTF-8 sequences
	private mutating func compileUnicodeClass(
		_ classes: consuming [ClosedRange<Char>],
	) throws(NFAConstructionError) -> NFAFragment {
		// Assuming no reverse and assume shrinked

		// MARK: compilation utility function

		func addEmptyUTF8Node() {
			utf8State.uncompiled.append(.init())
		}

		func findCommonPrefixLength(_ ranges: [UTF8ByteRange]) -> Int {
			let limit = min(ranges.count, utf8State.uncompiled.count)

			for i in 0 ..< limit {
				let range = ranges[i]
				let node = utf8State.uncompiled[i]

				guard let last = node.last,
					  last.start == range.start,
					  last.end == range.end
				else {
					return i
				}
			}

			return limit
		}

		func popFreeze(_ next: NFA.StateId) -> [Transition<NFA.StateId>] {
			var node = utf8State.uncompiled.removeLast()
			node.setLastTransition(next: next)
			return node.trans
		}

		func topLastFreeze(_ next: NFA.StateId) {
			guard !utf8State.uncompiled.isEmpty else { return }
			utf8State.uncompiled[utf8State.uncompiled.count - 1].setLastTransition(next: next)
		}

		func compileNode(_ transitions: [Transition<NFA.StateId>]) throws(NFAConstructionError) -> NFA.StateId {
			let key = UTF8SuffixKey(transitions: transitions)

			if let cached = utf8State.cacheGet(key) {
				return cached
			}

			let id = try builder.addSparse(transitions)
			utf8State.cacheSet(key, id)
			return id
		}

		func compileFrom(_ from: Int) throws(NFAConstructionError) {
			var next = target

			while from + 1 < utf8State.uncompiled.count {
				let transitions = popFreeze(next)
				next = try compileNode(transitions)
			}

			topLastFreeze(next)
		}

		func addSuffix(_ ranges: [UTF8ByteRange]) {
			assert(!ranges.isEmpty)
			assert(utf8State.uncompiled.count > 0)

			let lastUncompiledIndex = utf8State.uncompiled.count - 1

			assert(utf8State.uncompiled[lastUncompiledIndex].last == nil)

			let first = ranges[0]
			utf8State.uncompiled[lastUncompiledIndex].last = UTF8LastTransition(
				start: first.start,
				end: first.end,
			)

			for range in ranges.dropFirst() {
				utf8State.uncompiled.append(
					.init(
						trans: [],
						last: .init(start: range.start, end: range.end),
					),
				)
			}
		}

		func add(_ ranges: [UTF8ByteRange]) throws(NFAConstructionError) {
			let prefixCount = findCommonPrefixLength(ranges)
			assert(prefixCount < ranges.count)
			try compileFrom(prefixCount)
			addSuffix(Array(ranges[prefixCount...]))
		}

		func finish() throws(NFAConstructionError) -> NFA.StateId {
			try compileFrom(0)
			assert(utf8State.uncompiled.count == 1)
			let root = utf8State.uncompiled.removeLast()
			assert(root.last == nil)
			return try compileNode(root.trans)
		}

		// MARK: actual compiling

		let target = try builder.addEpsilon()
		utf8State.clear()
		addEmptyUTF8Node()

		for cls in classes {
			let sequences = UTF8Sequences(range: cls)
			for sequence in sequences {
				try add(sequence.ranges)
			}
		}

		let start = try finish()

		return .init(start: start, end: target)
	}
}

// MARK: - Concat

extension ThompsonConstruction {
	/// Compiles concatenation
	private mutating func compileConcat(
		_ fragments: consuming [NFAFragment],
	) throws(NFAConstructionError) -> NFAFragment {
		guard let firstFragment = fragments.first else {
			return try compileEmpty()
		}

		var end = firstFragment.end

		for fragment in fragments.dropFirst() {
			try builder.patch(from: end, to: fragment.start)
			end = fragment.end
		}

		return .init(
			start: firstFragment.start,
			end: end,
		)
	}
}

// MARK: - Alternation

extension ThompsonConstruction {
	/// Compiles alternation
	private mutating func compileAlternation(
		_ alternatives: consuming [HIRKind],
	) throws(NFAConstructionError) -> NFAFragment {
		// let literalCount = alternatives.count { hir in
		//     switch hir {
		//     case .literal: true
		//     default: false
		//     }
		// }

		// TODO: Currently not doing all literal alternative optimization
		// if literalCount <= 1 || literalCount < alternatives.count {
		try compileFragments(
			alternatives.map { alternative throws(NFAConstructionError) in
				try compile(alternative)
			},
		)
		// }
	}
}

// MARK: - Quantification

extension ThompsonConstruction {
	/// Compiles quantification
	private mutating func compileQuantification(
		_ quant: consuming Quantification,
	) throws(NFAConstructionError) -> NFAFragment {
		let min = quant.min
		let max = quant.max
		let eager = quant.isEager

		switch (min, max) {
		case (0, 1):
			// ? (zero or one)
			return try compileOptional(quant.child, eager: eager)
		case (0, nil):
			// * (zero or more)
			return try compileKleeneStar(quant.child, eager: eager)
		case (1, nil):
			// + (one or more)
			return try compileKleenePlus(quant.child, eager: eager)
		case (let min, nil):
			// {n,} (n or more)
			return try compileAtLeast(quant.child, count: min, eager: eager)
		case let (min, max?) where min == max:
			// {n} (exactly n)
			return try compileExact(quant.child, count: min)
		case let (min, max?):
			// {n,m} (between n and m)
			return try compileRange(quant.child, min: min, max: max, eager: eager)
		}
	}

	/// Compiles optional (?)
	private mutating func compileOptional(_ child: HIRKind, eager: Bool)
	throws(NFAConstructionError) -> NFAFragment {
		let union =
		if eager {
			try builder.addUnion()
		} else {
			try builder.addUnionReverse()
		}

		let inner = try compile(child)
		let empty = try builder.addEpsilon()
		try builder.patch(from: union, to: inner.start)
		try builder.patch(from: union, to: empty)
		try builder.patch(from: inner.end, to: empty)

		return .init(
			start: union,
			end: empty,
		)
	}

	/// Compiles Kleene star (*)
	private mutating func compileKleeneStar(
		_ child: consuming HIRKind,
		eager: Bool,
	) throws(NFAConstructionError) -> NFAFragment {
		// TODO: compute if the child can match empty strings, optimize if it cannot

		// Special treatment for * that can match empty strings
		let inner = try compile(child)
		let plus =
		if eager {
			try builder.addUnion()
		} else {
			try builder.addUnionReverse()
		}

		try builder.patch(from: inner.end, to: plus)
		try builder.patch(from: plus, to: inner.start)

		let question =
		if eager {
			try builder.addUnion()
		} else {
			try builder.addUnionReverse()
		}

		let empty = try builder.addEpsilon()

		try builder.patch(from: question, to: inner.start)
		try builder.patch(from: question, to: empty)
		try builder.patch(from: plus, to: empty)
		return .init(
			start: question,
			end: empty,
		)
	}

	/// Compiles Kleene plus (+)
	private mutating func compileKleenePlus(
		_ child: consuming HIRKind,
		eager: Bool,
	) throws(NFAConstructionError) -> NFAFragment {
		let inner = try compile(child)

		let union: NFA.StateId =
		if eager {
			try builder.addUnion()
		} else {
			try builder.addUnionReverse()
		}

		try builder.patch(from: inner.end, to: union)
		try builder.patch(from: union, to: inner.start)

		return .init(
			start: inner.start,
			end: union,
		)
	}

	/// Compiles exact repetition {n}
	private mutating func compileExact(
		_ child: HIRKind,
		count: UInt32,
	) throws(NFAConstructionError) -> NFAFragment {
		let fragments = try (0 ..< count).map { _ throws(NFAConstructionError) in
			try compile(child)
		}

		return try compileConcat(fragments)
	}

	/// Compiles at-least {n,}
	private mutating func compileAtLeast(
		_ child: HIRKind,
		count: UInt32,
		eager: Bool,
	) throws(NFAConstructionError) -> NFAFragment {
		let prefix = try compileExact(
			child,
			count: count - 1,
		)
		let last = try compile(child)

		let union: NFA.StateId =
		if eager {
			try builder.addUnion()
		} else {
			try builder.addUnionReverse()
		}

		try builder.patch(from: prefix.end, to: last.start)
		try builder.patch(from: last.end, to: union)
		try builder.patch(from: union, to: last.start)

		return .init(
			start: prefix.start,
			end: union,
		)
	}

	/// Compiles range {n,m}
	private mutating func compileRange(
		_ child: HIRKind,
		min: UInt32,
		max: UInt32,
		eager: Bool,
	) throws(NFAConstructionError) -> NFAFragment {
		let prefix = try compileExact(child, count: min)
		if min == max {
			return prefix
		}

		// common end
		let empty = try builder.addEpsilon()
		var previousEnd = prefix.end

		// prefix --> inner --> inner -------|
		//    |         |                    |
		//    |---------|----------------> empty ----->
		for _ in min ..< max {
			let union =
			if eager {
				try builder.addUnion()
			} else {
				try builder.addUnionReverse()
			}

			let inner = try compile(child)

			try builder.patch(from: previousEnd, to: union)
			try builder.patch(from: union, to: inner.start)
			try builder.patch(from: union, to: empty)
			previousEnd = inner.end
		}

		try builder.patch(from: previousEnd, to: empty)

		return .init(
			start: prefix.start,
			end: empty,
		)
	}
}

// MARK: - NFA Convenience

public extension NFA {
	/// Builds an NFA from HIR using Thompson's construction
	static func build(from hir: HIRKind) throws(NFAConstructionError) -> NFA {
		var construction = ThompsonConstruction()
		return try construction.build(from: hir)
	}

	static func build(from hirs: [HIRKind]) throws(NFAConstructionError) -> NFA {
		var construction = ThompsonConstruction()
		return try construction.build(from: hirs)
	}
}
