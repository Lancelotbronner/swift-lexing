//import Lexing
//import Testing
//
//@Lexer(useStateMachineCodegen: true)
//private enum PriorityTest: Equatable {
//    @Token("fast")
//    case fast
//
//    @Token("fast", priority: 10)
//    case faaaast
//}
//
//extension `State Based Tokenizer Tests` {
//    @Test
//    func `priority test`() {
//        let actual = Array(PriorityTest.lexer("fast"))
//        #expect(actual == [.success(.faaaast)])
//    }
//}
