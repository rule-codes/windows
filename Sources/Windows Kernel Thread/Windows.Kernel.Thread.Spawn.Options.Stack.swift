#if os(Windows)
    public import Cardinal
    public import Windows

    extension Windows.Kernel.Thread.Spawn.Options {

        public struct Stack: Sendable, Equatable, Hashable {

            public var size: Cardinal

            public init(size: Cardinal) {
                self.size = size
            }
        }
    }
#endif
