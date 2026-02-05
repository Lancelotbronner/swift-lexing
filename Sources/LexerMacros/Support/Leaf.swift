//
//  Pattern.swift
//  swift-lexer
//
//  Created by Christophe Bronner on 2026-02-05.
//

import RegexSupport
import SwiftSyntax

struct Leaf: Hashable, Sendable {
	let pattern: Pattern
	let priority: Int
	let kind: LeafKind
	let callback: CallbackKind?
}

enum LeafKind: Hashable, Sendable {
	case unit(name: TokenSyntax)
	case tuple(name: TokenSyntax, parameters: EnumCaseParameterListSyntax)
	case skip
}

enum CallbackKind: Hashable, Sendable {
	case named(callbackName: ExprSyntax)
	case lambda(closure: ClosureExprSyntax)
}


struct LeafId: Hashable, Comparable, Sendable {
	let rawValue: UInt32
}

extension LeafId {
	var asIndex: Int {
		Int(rawValue)
	}

	static func < (lhs: LeafId, rhs: LeafId) -> Bool {
		lhs.rawValue < rhs.rawValue
	}
}

struct Pattern: Hashable, CustomStringConvertible, Sendable {
	let hir: HIRKind
	let source: Syntax

	var description: String {
		"@Token(\(source))"
	}
}

extension Pattern {
	var isLiteral: Bool {
		source.is(StringLiteralExprSyntax.self)
	}

	var isRegex: Bool {
		source.is(RegexLiteralExprSyntax.self)
	}
}

public enum PatternKind: Hashable, Sendable {
	case regex, literal
}
