//import Lexing
//import Testing
//
//@Lexer(useStateMachineCodegen: true)
//private enum SimpleTest: Equatable {
//    @Token(/a/)
//    case a
//
//    @Token(/b/)
//    case b
//}
//
//extension `State Based Tokenizer Tests` {
//    @Test(arguments: [
//        ("a", [.success(.a)]),
//        ("b", [.success(.b)]),
//        ("ab", [.success(.a), .success(.b)]),
//        ("ba", [.success(.b), .success(.a)]),
//        ("c", [.failure(.unexpected(expected: "ab", got: "c"))]),
//        ("acb", [.success(.a), .failure(.unexpected(expected: "ab", got: "c")), .success(.b)]),
//	] as [(String, [Lexer<SimpleTest>.Element])])
//    private func `simple tokenizer`(source: String, expected: [Lexer<SimpleTest>.Element]) {
////        let actual = Array(SimpleTest.lexer(source: source))
////        #expect(actual == expected)
//    }
//}
