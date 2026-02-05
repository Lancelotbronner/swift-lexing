//
//  DFA+.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

import RegexSupport

extension DFA {
	func getSpanningStates(root: StateId) -> [StateId] {
		var states = Set<StateId>()
		states.insert(root)

		var exploreStack = [StateId]()
		exploreStack.append(root)

		while let next = exploreStack.popLast() {
			let children = childrenStates(from: next)
			for child in children where states.insert(child).inserted {
				exploreStack.append(child)
			}
		}

		return states.sorted()
	}

	func childrenStates(from currentState: StateId) -> [StateId] {
		(0 ... UInt8.max)
			.map { byte in
				nextState(currentState, byte: byte)
			}
		// TODO: integrate EOI when we have look
	}

	func getStateType(
		stateID: StateId,
		leaves: borrowing [Leaf],
	) throws(GraphError) -> Graph.Accept {
		// LeafID are the same as PatternID, since they are inserted in the same order
		let leaves: [(leafID: LeafId, leafPriority: Int)] = self
			.matchingPatterns(stateID)
			.map { patternId in
				(LeafId(rawValue: patternId), leaves[Int(patternId)].priority)
			}

		guard let maxPriorityLeaf = leaves.max(by: { $0.leafPriority < $1.leafPriority }) else {
			return .init()
		}

		let maxPriorityLeaves = leaves.filter { $0.leafPriority == maxPriorityLeaf.leafPriority }
		if maxPriorityLeaves.count > 1 {
			throw GraphError.multipleLeavesWithSamePriority(
				Set(maxPriorityLeaves.map(\.leafID)), priority: maxPriorityLeaf.leafPriority,
			)
		}

		// FIXME: so if landing on this state, does that mean there is a match for all previous, or including current???
		return .init(before: nil, through: maxPriorityLeaf.leafID)
	}
}
