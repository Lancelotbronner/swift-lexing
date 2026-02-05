//
//  State.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

import RegexSupport

extension Graph {
	struct State: Hashable, Sendable {
		/// Describes the conditions for this state to accept an input.
		var accept = Accept()
		public var normal: [Normal] = []
		public var backEdges: [Graph.StateId] = []

		mutating func setNormalEdges(_ edges: [Graph.StateId: ClosedRangeSet<UInt8>]) {
			normal = edges.map { state, byteClass in
				Normal(bytes: byteClass, state: state)
			}
			normal.sort { lhs, rhs in
				lhs.state < rhs.state
			}
		}

		/// Add back edge while maintaining sorted order
		mutating func addBackEdge(to state: Graph.StateId) {
			let insertIndex = backEdges.firstIndex { $0 >= state }
			backEdges.insert(state, at: insertIndex ?? backEdges.count)
		}

		/// Determine if there exists a byte that doesn't have a next state
		func canError() -> Bool {
			let coverRanges = normal.flatMap(\.bytes.ranges)
			let byteClass = ClosedRangeSet(ranges: coverRanges)

			guard !byteClass.isEmpty else {
				return true
			}

			guard byteClass.ranges.count == 1 else {
				return true
			}
			let range = byteClass.ranges[0]
			return range.lowerBound != UInt.min || range.upperBound != UInt.max
		}
	}

	/// Represents a regular transition.
	struct Normal: Hashable, Sendable {
		/// The bytes that trigger this transition.
		let bytes: ClosedRangeSet<UInt8>
		/// The transition's target state.
		let state: Graph.StateId
	}

	/// Describes how a state accepts a leaf.
	public struct Accept: Hashable, Sendable {
		/// match extends from the start offset up to (but not including) the most recently read byte.
		var before: LeafId?
		/// and the match extends from the start offset through the most recently read byte.
		var through: LeafId?

		var throughOrBefore: LeafId? {
			through ?? before
		}
	}
}
