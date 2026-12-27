#if Socket && os(Windows)
    extension Windows.Kernel.Completion.Event {

        public struct Result: Sendable, Equatable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Windows.Kernel.Completion.Event.Result {

        public var isSuccess: Bool { rawValue >= 0 }

        public var value: Int32? {
            isSuccess ? rawValue : nil
        }

        public var failure: Error::Error? {
            guard !isSuccess else { return nil }
            return Error::Error(code: .win32(UInt32(-Int64(rawValue))))
        }
    }

    extension Windows.Kernel.Completion.Event.Result {

        private static let unmapped: Int32 = 317

        package init(bytes: UInt32) {
            precondition(bytes <= UInt32(Int32.max), "A completion moves at most Int32.max bytes")
            self.init(rawValue: Int32(bytes))
        }

        package init(failure code: Error::Error.Code) {
            guard case .win32(let number) = code, number > 0, number <= UInt32(Int32.max) else {
                self.init(rawValue: -Self.unmapped)
                return
            }
            self.init(rawValue: -Int32(number))
        }
    }
#endif
