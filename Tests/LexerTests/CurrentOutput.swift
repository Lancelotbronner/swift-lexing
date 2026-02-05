import CoreLexer

enum BenchTestToken2 {
	case Identifier
	case String
	case Private
	case Primitive
	case Protected
	case In
	case Instanceof
	case Accessor
	case Ellipsis
	case ParenOpen
	case ParenClose
	case BraceOpen
	case BraceClose
	case OpAddition
	case OpIncrement
	case OpAssign
	case OpEquality
	case OpStrictEquality
	case FatArrow
}

extension BenchTestToken2: LexerProtocol {
	public typealias TokenType = Self
	public typealias RawSource = String

	public static func lex(_ lexer: inout LexerMachine<Self>) throws {
		func jumpTo_48 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Accessor)
		}
		func jumpTo_15 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 118 ... 122:
				try lexer.bump()
				try jumpTo_24(&lexer)
			case 109 ... 115:
				try lexer.bump()
				try jumpTo_30(&lexer)
			case 116 ... 117:
				try lexer.bump()
				try jumpTo_14(&lexer)
			case 65 ... 90, 48 ... 57, 36, 95:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 108:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_1 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_40(&lexer)
				return
			}

			switch scalar {
			case 61:
				try lexer.bump()
				try jumpTo_0(&lexer)
			case 62:
				try lexer.bump()
				try jumpTo_37(&lexer)

			case _:
				try jumpTo_40(&lexer)
			}
		}
		func jumpTo_38 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.OpStrictEquality)
		}
		func jumpTo_30 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 105 ... 122:
				try lexer.bump()
				try jumpTo_29(&lexer)
			case 36, 65 ... 90, 95, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 104:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_46 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.ParenOpen)
		}
		func jumpTo_19 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_52(&lexer)
				return
			}

			switch scalar {
			case 95, 65 ... 90, 48 ... 57, 36, 97 ... 122:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_52(&lexer)
			}
		}
		func jumpTo_26 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 101 ... 122:
				try lexer.bump()
				try jumpTo_25(&lexer)
			case 65 ... 90, 95, 48 ... 57, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 100:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_52 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Primitive)
		}
		func jumpTo_53 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Private)
		}
		func jumpTo_14 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 105 ... 122:
				try lexer.bump()
				try jumpTo_29(&lexer)
			case 97 ... 100:
				try lexer.bump()
				try jumpTo_34(&lexer)
			case 101 ... 104:
				try lexer.bump()
				try jumpTo_13(&lexer)
			case 36, 65 ... 90, 95, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_3 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try jumpTo_42(&lexer)
				return
			}

			if [43] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_41(&lexer)
			} else {
				try jumpTo_42(&lexer)
			}
		}
		func jumpTo_21 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 118 ... 122:
				try lexer.bump()
				try jumpTo_20(&lexer)
			case 48 ... 57, 95, 65 ... 90, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 117:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_45 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.ParenClose)
		}
		func jumpTo_27 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 118 ... 122:
				try lexer.bump()
				try jumpTo_26(&lexer)
			case 65 ... 90, 95, 36, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 117:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_9 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_50(&lexer)
				return
			}

			switch scalar {
			case 95, 65 ... 90, 48 ... 57, 97 ... 122, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_50(&lexer)
			}
		}
		func jumpTo_6 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 7) else {
				try jumpTo_58(&lexer)
				return
			}

			if [116, 97, 110, 99, 101, 111, 102] == scalars {
				try lexer.bump(by: 7)
				try jumpTo_5(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_17 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 97 ... 100:
				try lexer.bump()
				try jumpTo_34(&lexer)
			case 65 ... 90, 36, 95, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 101 ... 122:
				try lexer.bump()
				try jumpTo_16(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_12 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 3) else {
				try jumpTo_58(&lexer)
				return
			}

			if [116, 101, 100] == scalars {
				try lexer.bump(by: 3)
				try jumpTo_11(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_36 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 6) else {
				try jumpTo_58(&lexer)
				return
			}

			if [114, 105, 118, 97, 116, 101] == scalars {
				try lexer.bump(by: 6)
				try jumpTo_35(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_0 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try jumpTo_39(&lexer)
				return
			}

			if [61] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_38(&lexer)
			} else {
				try jumpTo_39(&lexer)
			}
		}
		func jumpTo_50 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.In)
		}
		func jumpTo_56 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try lexer.error()
				return
			}

			if [34] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_57(&lexer)
			} else {
				try lexer.error()
			}
		}
		func jumpTo_11 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_51(&lexer)
				return
			}

			switch scalar {
			case 97 ... 122, 48 ... 57, 65 ... 90, 95, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_51(&lexer)
			}
		}
		func jumpTo_33 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try jumpTo_58(&lexer)
				return
			}

			if [114] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_32(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_60 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.skip()
		}
		func jumpTo_20 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 101 ... 122:
				try lexer.bump()
				try jumpTo_19(&lexer)
			case 48 ... 57, 95, 65 ... 90, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 100:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_4 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 2) else {
				try jumpTo_48(&lexer)
				return
			}

			if [46, 46] == scalars {
				try lexer.bump(by: 2)
				try jumpTo_47(&lexer)
			} else {
				try jumpTo_48(&lexer)
			}
		}
		func jumpTo_13 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 48 ... 57, 36, 95, 97 ... 98, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 99 ... 122:
				try lexer.bump()
				try jumpTo_12(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_40 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.OpAssign)
		}
		func jumpTo_34 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 48 ... 57, 95, 97 ... 122, 65 ... 90, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_16 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_53(&lexer)
				return
			}

			switch scalar {
			case 95, 36, 97 ... 122, 65 ... 90, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_53(&lexer)
			}
		}
		func jumpTo_43 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.BraceClose)
		}
		func jumpTo_28 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 97 ... 104:
				try lexer.bump()
				try jumpTo_34(&lexer)
			case 105 ... 122:
				try lexer.bump()
				try jumpTo_27(&lexer)
			case 36, 95, 48 ... 57, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_41 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.OpIncrement)
		}
		func jumpTo_7 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_50(&lexer)
				return
			}

			switch scalar {
			case 115 ... 122:
				try lexer.bump()
				try jumpTo_6(&lexer)
			case 48 ... 57, 95, 97 ... 114, 65 ... 90, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_50(&lexer)
			}
		}
		func jumpTo_25 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_52(&lexer)
				return
			}

			switch scalar {
			case 97 ... 122, 36, 48 ... 57, 95, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_52(&lexer)
			}
		}
		func jumpTo_18 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 116 ... 122:
				try lexer.bump()
				try jumpTo_17(&lexer)
			case 36, 95, 48 ... 57, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 115:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_57 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.String)
		}
		func jumpTo_58 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 65 ... 90, 97 ... 122, 95, 48 ... 57, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_59 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Identifier)
		}
		func jumpTo_32 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 111 ... 122:
				try lexer.bump()
				try jumpTo_15(&lexer)
			case 36, 95, 97 ... 104, 65 ... 90, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 105 ... 110:
				try lexer.bump()
				try jumpTo_31(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_44 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.BraceOpen)
		}
		func jumpTo_42 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.OpAddition)
		}
		func jumpTo_10 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try jumpTo_58(&lexer)
				return
			}

			if [110] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_9(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_31 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 118 ... 122:
				try lexer.bump()
				try jumpTo_24(&lexer)
			case 109 ... 117:
				try lexer.bump()
				try jumpTo_30(&lexer)
			case 36, 95, 65 ... 90, 48 ... 57:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 108:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_24 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 98 ... 104:
				try lexer.bump()
				try jumpTo_34(&lexer)
			case 97:
				try lexer.bump()
				try jumpTo_18(&lexer)
			case 36, 95, 48 ... 57, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 105 ... 122:
				try lexer.bump()
				try jumpTo_23(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_39 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.OpEquality)
		}
		func jumpTo_2 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try lexer.error()
				return
			}

			switch scalar {
			case 32, 10, 9:
				try lexer.bump()
				try jumpTo_60(&lexer)
			case 40:
				try lexer.bump()
				try jumpTo_46(&lexer)
			case 46:
				try lexer.bump()
				try jumpTo_4(&lexer)
			case 34:
				try lexer.bump()
				try jumpTo_55(&lexer)
			case 106 ... 111:
				try lexer.bump()
				try jumpTo_10(&lexer)
			case 113 ... 122:
				try lexer.bump()
				try jumpTo_36(&lexer)
			case 41:
				try lexer.bump()
				try jumpTo_45(&lexer)
			case 123:
				try lexer.bump()
				try jumpTo_44(&lexer)
			case 112:
				try lexer.bump()
				try jumpTo_33(&lexer)
			case 105:
				try lexer.bump()
				try jumpTo_8(&lexer)
			case 61:
				try lexer.bump()
				try jumpTo_1(&lexer)
			case 43:
				try lexer.bump()
				try jumpTo_3(&lexer)
			case 125:
				try lexer.bump()
				try jumpTo_43(&lexer)
			case 95, 97 ... 104, 36, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try lexer.error()
			}
		}
		func jumpTo_49 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Instanceof)
		}
		func jumpTo_54 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try lexer.error()
				return
			}

			switch scalar {
			case 34, 110, 116:
				try lexer.bump()
				try jumpTo_55(&lexer)

			case _:
				try lexer.error()
			}
		}
		func jumpTo_37 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.FatArrow)
		}
		func jumpTo_55 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_56(&lexer)
				return
			}

			switch scalar {
			case 92:
				try lexer.bump()
				try jumpTo_54(&lexer)
			case 0 ... 33, 35 ... 91, 93 ... 4294967295:
				try lexer.bump()
				try jumpTo_55(&lexer)

			case _:
				try jumpTo_56(&lexer)
			}
		}
		func jumpTo_23 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 116 ... 122:
				try lexer.bump()
				try jumpTo_22(&lexer)
			case 65 ... 90, 48 ... 57, 36, 95:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 115:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_29 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 116 ... 122:
				try lexer.bump()
				try jumpTo_28(&lexer)
			case 65 ... 90, 48 ... 57, 95, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 97 ... 115:
				try lexer.bump()
				try jumpTo_34(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_51 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Protected)
		}
		func jumpTo_35 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_53(&lexer)
				return
			}

			switch scalar {
			case 97 ... 122, 95, 48 ... 57, 36, 65 ... 90:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_53(&lexer)
			}
		}
		func jumpTo_22 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_59(&lexer)
				return
			}

			switch scalar {
			case 97 ... 104:
				try lexer.bump()
				try jumpTo_34(&lexer)
			case 48 ... 57, 65 ... 90, 95, 36:
				try lexer.bump()
				try jumpTo_58(&lexer)
			case 105 ... 122:
				try lexer.bump()
				try jumpTo_21(&lexer)

			case _:
				try jumpTo_59(&lexer)
			}
		}
		func jumpTo_5 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalar = lexer.peak() else {
				try jumpTo_49(&lexer)
				return
			}

			switch scalar {
			case 65 ... 90, 97 ... 122, 48 ... 57, 36, 95:
				try lexer.bump()
				try jumpTo_58(&lexer)

			case _:
				try jumpTo_49(&lexer)
			}
		}
		func jumpTo_8 (_ lexer: inout LexerMachine<Self>) throws {
			guard let scalars = lexer.peak(for: 1) else {
				try jumpTo_58(&lexer)
				return
			}

			if [110] == scalars {
				try lexer.bump(by: 1)
				try jumpTo_7(&lexer)
			} else {
				try jumpTo_58(&lexer)
			}
		}
		func jumpTo_47 (_ lexer: inout LexerMachine<Self>) throws {
			try lexer.setToken(BenchTestToken2.Ellipsis)
		}

		try jumpTo_2(&lexer)
	}

	public static func lexer(source: RawSource) -> LexerMachine<Self> {
		return LexerMachine(raw: source)
	}
}

extension BenchTestToken2: Into {
	public typealias IntoType = TokenResult<BenchTestToken2>
	public func into() -> IntoType {
		return .result(self)
	}
}
