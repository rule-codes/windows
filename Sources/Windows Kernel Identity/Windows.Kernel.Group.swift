#if os(Windows)

    extension Windows.Kernel {

        public enum Group: Sendable {}
    }

    extension Windows.Kernel.Group {

        public typealias ID = Microsoft.Windows32.Kernel.Group.ID
    }

#endif
