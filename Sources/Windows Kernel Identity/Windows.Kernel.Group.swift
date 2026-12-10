#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum Group: Sendable {}
    }

    extension Windows.Kernel.Group {

        public typealias ID = Microsoft.Windows.`32`.Kernel.Group.ID
    }

#endif
