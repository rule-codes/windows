#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum User: Sendable {}
    }

    extension Windows.Kernel.User {

        public typealias ID = Microsoft.Windows32.Kernel.User.ID
    }

#endif
