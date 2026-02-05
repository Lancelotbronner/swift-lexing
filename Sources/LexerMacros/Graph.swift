//
//  Graph.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-01-26.
//

struct Graph {
	var root: [RangeSet<UInt32>: State.Action]
	var states: [State]
}

extension Graph {
	func shake() {
		for state in states {
			switch state.match {
			case .sequence(<#T##String#>, <#T##State.Action#>)
			}
		}
	}
}

struct State: CustomStringConvertible {
	let match: Match

	enum Match: CustomStringConvertible {
		case sequence(String, Action)
		case ranges([Range<UInt32>: Action])
	}

	enum Action: CustomStringConvertible {
		case emit(String)
		case fail(String)
		case transition(Int)
	}
}

extension State.Match {
	var description: String {
		switch self {
		case let .sequence(expected, action):
			return """
			lex.bump(1)
			try lex._expect(\"\(expected)\")
			\(action)
			"""
		case let .ranges(ranges):
			var stmt = """
			guard let c = lex.remainder.utf8.first else { throw .eoi }
			switch c {
			"""
			for (range, action) in ranges {
				stmt += "\ncase \"\(range)\": \(action)"
			}
			let expected = ranges.keys.lazy
				.map(\.description)
				.formatted(.list(type: .or))
			stmt += #"\ndefault: throw .unexpected(expected: "\#(expected)", got: lex.remainder.prefix(1))\n}"#
			return stmt
		}
	}
}

extension State.Action {
	var description: String {
		switch self {
		case let .emit(value):
			"""
			return \(value)
			"""
		case let .fail(failure):
			"""
			throw .failure(\(failure))
			"""
		case let .transition(id):
			"""
			return try s\(id)()
			"""
		}
	}
}

extension State {
	var description: String {
		match.description
	}
}
