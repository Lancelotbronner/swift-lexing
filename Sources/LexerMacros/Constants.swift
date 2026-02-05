import SwiftSyntax

public struct PackageEntity: CustomStringConvertible, Hashable, Sendable {
    public let prefix: String
    public let name: String

    init(prefix: String = Constants.packageName, name: String) {
        self.prefix = prefix
        self.name = name
    }

    public var qualifiedName: String {
        "\(prefix).\(name)"
    }

    public var description: String {
        qualifiedName
    }
}

public enum Constants {
    public static let packageName = "Lexing"

    public enum Macro {
        public static let kaleidoscope = PackageEntity(name: "Lexer")
        public static let regex = PackageEntity(name: "Token")
        public static let token = PackageEntity(name: "Token")
        public static let skip = PackageEntity(name: "Skip")
    }

    public enum MacroArgument {
        public static let priority = "priority"
        public static let callback = "callback"
    }

    public enum Types {
        public static let lexerTokenProtocol = PackageEntity(name: "TokenProtocol")
        public static let lexerMachine = PackageEntity(name: "Lexer")
        public static let callbackResult = PackageEntity(name: "CallbackResult")
        public static let lexerError: TokenSyntax = .identifier("LexerError")
        public static let lexerOutput: TokenSyntax = .identifier("LexerOutput")
    }

    public enum Helpers {
        public static let __convertTupleToEnum: TokenSyntax = .identifier("__apply")
    }

    public enum MacroConfiguration {
        public static let useStateMachineCodegen = "useStateMachineCodegen"
    }
}
