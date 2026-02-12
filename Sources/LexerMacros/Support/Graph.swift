//
//  Graph.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-26.
//

import RegexSupport
import OrderedCollections

struct Graph {
	let leaves: [Leaf]
	let dfa: DFA
	var states: [State] = []
	var root: StateId = 0
	var errors: [GraphError] = []
}

enum GraphError: Error, Hashable, Sendable {
	case multipleLeavesWithSamePriority(Set<LeafId>, priority: Int)
}

enum GraphConstructionError: Error {
	case nfa(NFAConstructionError)
	case dfa(DFAConversionError)
}

extension Graph {
	var indices: Range<StateId> {
		StateId(rawValue: 0)..<StateId(integerLiteral: states.count)
	}

	subscript(id: StateId) -> State {
		_read { yield states[id.asIndex] }
	}
}

extension Graph {
	init(build leaves: [Leaf]) throws(GraphConstructionError) {
		let hirs = leaves.map(\.pattern.hir)

		let nfa: NFA
		let dfa: DFA

		do throws(NFAConstructionError) {
			nfa = try NFA.build(from: hirs)
		} catch {
			throw .nfa(error)
		}

		do throws(DFAConversionError) {
			dfa = try DFA.build(from: nfa)
		} catch {
			throw .dfa(error)
		}

		var graph = Graph(leaves: leaves, dfa: dfa)

		let dfaStartId = dfa.start
		let dfaLookup = OrderedDictionary(
			uniqueKeysWithValues: dfa.getSpanningStates(root: dfa.start)
				.enumerated()
				.map { index, stateID in
					(stateID, StateId(integerLiteral: index))
				},
		)

		graph.root = dfaLookup[dfaStartId]! // start is guaranteed to be present
		graph.states = .init(repeating: .init(), count: dfaLookup.count)

//		graph.constructEdgeAndLeaf(from: dfaLookup)
//		graph.resolveEarlyMatch()
//		graph.pruneUnreachable()

		self = graph
	}

	private mutating func constructEdgeAndLeaf(
		from dfaLookup: consuming OrderedDictionary<DFA.StateId, StateId>,
	) {
		for (dfaStateID, state) in dfaLookup {
			let stateType = Result { () throws(GraphError) in
				try dfa.getStateType(stateID: dfaStateID, leaves: leaves)
			}
			switch stateType {
			case let .success(type):
				states[state.asIndex].accept = type
			case let .failure(error):
				errors.append(error)
			}

			var result: [StateId: ClosedRangeSet<UInt8>] = [:]
			for byte in 0 ... UInt8.max {
				let nextStateID = dfa.nextState(dfaStateID, byte: byte)
				guard nextStateID != 0 else {
					continue
				}

				if let nextState = dfaLookup[nextStateID] {
					// Add transition from `state` to `nextState` on `byte`
					// (Implementation of transitions is not shown in this snippet)
					result[nextState, default: ClosedRangeSet<UInt8>()].addSingle(byte)
				}
			}

			states[state.asIndex].setNormalEdges(result)

			for child in states[state.asIndex].normal.map(\.state) {
				states[child.asIndex].addBackEdge(to: state)
			}
		}
	}

	private mutating func resolveEarlyMatch() {
		// Find early accept state
		for state in indices {
			let data = self[state]

			if !data.canError() {
				let childrenAcceptStates = Set(
					data.normal
						.map(\.state)
						.map { state in
							self[state].accept.before
						},
				)

				if childrenAcceptStates.count == 1,
				   case let .some(acceptCurrent) = childrenAcceptStates.first {
					states[state.asIndex].accept.through = acceptCurrent
				}
			}
		}

		// Remove late matches when all incoming edges contain an early match
		for state in indices {
			let data = self[state]

			if let acceptLeaf = data.accept.before {
				// note: ignoring starting states (backEdges.isEmpty) who also are accepting states
				// since they have no back edges
				if !data.backEdges.isEmpty,
				   data.backEdges.all({ state in
					   self[state].accept.through == acceptLeaf
				   }) {
					states[state.asIndex].accept.before = nil
				}
			}
		}
	}

	private mutating func pruneUnreachable() {
		// prune unreachable states
		var visitStack = indices.filter { state in
			self[state].accept.throughOrBefore != nil
		}
		visitStack.append(root)

		var reachAccept = Set<StateId>(visitStack)

		while let state = visitStack.popLast() {
			let data = self[state]

			for backward in data.backEdges where reachAccept.insert(backward).inserted {
				visitStack.append(backward)
			}
		}

		for state in indices {
			states[state.asIndex].normal =
			states[state.asIndex].normal.filter { normal in
				reachAccept.contains(normal.state)
			}
			states[state.asIndex].backEdges.removeAll()
		}

		retainStates(reachAccept, keep: true)

		// deduplicate states

		while true {
			let graphSize = states.count
			var stateIndexes = OrderedDictionary<State, StateId>()
			var stateLookup = [StateId: StateId]()

			for state in indices {
				let data = self[state]

				if let existing = stateIndexes[data] {
					stateLookup[state] = existing
				} else {
					stateIndexes[data] = state
				}
			}

			rewriteStates(stateLookup)
			retainStates(.init(stateLookup.keys), keep: false)

			if states.count == graphSize {
				break
			}
		}
	}

	private mutating func retainStates(_ statesToRetain: borrowing Set<StateId>, keep: Bool) {
		let rewriteMap = Dictionary(
			uniqueKeysWithValues: indices
				.filter { state in
					statesToRetain.contains(state) == keep
				}
				.enumerated()
				.map { newIndex, oldIndex in
					(oldIndex, StateId(integerLiteral: newIndex))
				},
		)

		var index = 0
		states = states.filter { _ in
			let retain = statesToRetain.contains(StateId(integerLiteral: index)) == keep
			index += 1
			return retain
		}

		rewriteStates(rewriteMap)
	}

	private mutating func rewriteStates(_ rewriteMap: borrowing [StateId: StateId]) {
		for state in indices {
			let data = states[state.asIndex]

			var edgeDedup = [StateId: ClosedRangeSet<UInt8>]()

			for normal in data.normal {
				let nextState = rewriteMap[normal.state] ?? normal.state
				if edgeDedup[nextState] != nil {
					edgeDedup[nextState]?.union(normal.bytes)
				} else {
					edgeDedup[nextState] = normal.bytes
				}
			}

			states[state.asIndex].setNormalEdges(edgeDedup)
		}

		if let newRoot = rewriteMap[root] {
			root = newRoot
		}
	}
}

extension Graph {
	struct StateId: Hashable, Comparable, Strideable, ExpressibleByIntegerLiteral, Sendable {
		public let rawValue: UInt32
	}
}

extension Graph.StateId {
	init(integerLiteral value: Int) {
		rawValue = UInt32(value)
	}

	var asIndex: Int {
		Int(rawValue)
	}

	static func < (lhs: Self, rhs: Self) -> Bool {
		lhs.rawValue < rhs.rawValue
	}

	func distance(to other: Self) -> Int {
		Int(other.rawValue - rawValue)
	}

	func advanced(by length: Int) -> Self {
		Self(rawValue: rawValue + UInt32(length))
	}
}
