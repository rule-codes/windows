extension Windows {

    @frozen public enum Kernel: Sendable {}
}

#if os(Windows)

    extension Windows.Kernel {

        public typealias Permission = Microsoft.Windows.`32`.Kernel.Permission
    }

    extension Windows.Kernel {

        public typealias Storage = Microsoft.Windows.`32`.Kernel.Storage
    }

#endif
