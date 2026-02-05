//
//  KaleidoscopeBuilder.swift
//
//
//  Created by Larry Zeng on 11/26/23.
//

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import MacroToolkit

public struct LexerMacro: ExtensionMacro {
	public static func expansion(
		of _: SwiftSyntax.AttributeSyntax,
		attachedTo declaration: some SwiftSyntax.DeclGroupSyntax,
		providingExtensionsOf type: some SwiftSyntax.TypeSyntaxProtocol,
		conformingTo _: [SwiftSyntax.TypeSyntax],
		in context: some SwiftSyntaxMacros.MacroExpansionContext,
	) throws -> [SwiftSyntax.ExtensionDeclSyntax] {
		guard let enumDecl = declaration.as(EnumDeclSyntax.self) else {
			throw KaleidoscopeError.notAnEnum
		}

		let macroVisitor = KaleidoscopeMacroVisitor(context: context)
		try macroVisitor.walk(enumDecl: enumDecl)

		let graph = try Graph(build: macroVisitor.leaves)
		let type = type.trimmed

		if !graph.errors.isEmpty {
			for error in graph.errors {
				switch error {
				case let .multipleLeavesWithSamePriority(leafIDs, priority: priority):
					let leaves = leafIDs.sorted().map { leafID in
						macroVisitor.leaves[leafID.asIndex].pattern.description
					}
					for leafID in leafIDs {
						let leafSource = macroVisitor.leaves[leafID.asIndex].pattern.source
						context.diagnose(.init(
							node: leafSource,
							message: GraphDiagnostic.multipleLeavesWithSamePriority(leaves, priority: priority),
						))
					}
				}
			}
			throw KaleidoscopeError.graphCompositionError
		}

		#if StateMachineCodegen
			let useStateMachineCodeGenDefault = true
		#else
			let useStateMachineCodeGenDefault = false
		#endif

		let config = Generator.Config(
			useStateMachineCodeGen: macroVisitor.config.useStateMachineCodegen ?? useStateMachineCodeGenDefault,
		)
		var generator = Generator(
			enumType: type,
			config: config,
			graph: graph,
			context: context,
		)

		return try [
			ExtensionDeclSyntax("extension \(type): \(raw: Constants.Types.lexerTokenProtocol)") {
				"public typealias Source = String" // TODO: allow this to be customizable
				"public typealias UserError = Never" // TODO: allow user to customize Error type

				try FunctionDeclSyntax(
					"public static func lex(_ lexer: inout \(raw: Constants.Types.lexerMachine)<\(type)>) -> \(type).\(Constants.Types.lexerOutput)?",
				) {
					try generator.generateLex()
				}
			},
		]
	}
}
